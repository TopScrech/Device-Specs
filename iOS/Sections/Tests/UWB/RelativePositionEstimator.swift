import Foundation
import simd

/// Locates the other iPhone from UWB distances and the movement of both iPhones
///
/// It does not matter where the tracking started or which of the iPhones moves
struct RelativePositionEstimator {
    private(set) var pose: RelativePose?
    
    // Whether only one answer fits the measurements
    private(set) var isDirectionKnown = false
    
    /// Weaker than known, mostly when the direction depends on the compasses
    private(set) var isDirectionLikely = false
    private(set) var isHeightKnown = false
    private(set) var isYawKnown = false
    
    private var observations: [RangeObservation] = []
    private var hint: PositionHint?
    private var path = 0.0
    private var lastOwn: SIMD3<Double>?
    private var lastPeer: SIMD3<Double>?
    private var lastSolveTime = -Double.infinity
    private var lastSearchTime = -Double.infinity
    
    // Place where the other iPhone has been standing
    private var peerStop: SIMD3<Double>?
    private var peerStopTime = 0.0
    
    private let maxObservations = 100
    private let minMovement = 0.08
    
    mutating func reset() {
        self = RelativePositionEstimator()
    }
    
    /// - Parameters:
    ///   - own: Position of this iPhone in its world
    ///   - peer: Position of the other iPhone in its own world
    ///   - compassYaw: Turn from the world of the other iPhone to this one according to the compasses
    ///   - nearbyPosition: Position of the other iPhone found by Nearby Interaction in the world of this iPhone
    mutating func add(
        distance: Double,
        own: SIMD3<Double>,
        peer: SIMD3<Double>,
        compassYaw: Double?,
        nearbyPosition: SIMD3<Double>?,
        time: Double
    ) {
        updatePath(own: own, peer: peer)
        store(distance: distance, own: own, peer: peer)
        updateHint(nearbyPosition, peer: peer, distance: distance, time: time)
        
        guard time - lastSolveTime >= 0.2 else {
            return
        }
        
        lastSolveTime = time
        
        let solver = RelativePoseSolver(
            observations: observations,
            path: path,
            own: own,
            peer: peer,
            compassYaw: compassYaw,
            hint: hint
        )
        
        // Checking all directions again is slower, but it notices when another answer fits better
        if time - lastSearchTime >= 1 || pose == nil {
            lastSearchTime = time
            choose(from: solver)
        } else if let pose {
            self.pose = solver.refine(pose).pose
        }
    }
    
    /// Offset of the other iPhone from this one in the world of this iPhone
    func offset(own: SIMD3<Double>, peer: SIMD3<Double>) -> SIMD3<Double>? {
        guard isDirectionLikely, let pose else {
            return nil
        }
        
        var offset = pose.ownWorldPosition(of: peer) - own
        
        if !isHeightKnown {
            offset.y = 0
        }
        
        return offset
    }
    
    // MARK: - Measurements
    
    private mutating func updatePath(own: SIMD3<Double>, peer: SIMD3<Double>) {
        // Small shakes do not add up
        for (last, position) in [(\Self.lastOwn, own), (\Self.lastPeer, peer)] {
            guard let previous = self[keyPath: last] else {
                self[keyPath: last] = position
                continue
            }
            
            let movement = simd_distance(previous, position)
            
            if movement > 0.05 {
                path += movement
                self[keyPath: last] = position
            }
        }
    }
    
    private mutating func store(distance: Double, own: SIMD3<Double>, peer: SIMD3<Double>) {
        if var last = observations.last,
           simd_distance(last.own, own) < minMovement,
           simd_distance(last.peer, peer) < minMovement {
            last.count = min(last.count + 1, 10)
            last.distance += (distance - last.distance) / last.count
            last.own += (own - last.own) / last.count
            last.peer += (peer - last.peer) / last.count
            observations[observations.count - 1] = last
            return
        }
        
        observations.append(RangeObservation(own: own, peer: peer, distance: distance, path: path))
        
        if observations.count > maxObservations {
            observations.removeFirst()
        }
    }
    
    private mutating func updateHint(
        _ nearbyPosition: SIMD3<Double>?,
        peer: SIMD3<Double>,
        distance: Double,
        time: Double
    ) {
        if let peerStop, simd_distance(peerStop, peer) < 0.2 {
            // Nearby Interaction only finds an iPhone that has been still for a while
            if time - peerStopTime > 4, let nearbyPosition {
                hint = PositionHint(ownWorld: nearbyPosition, peerWorld: peer, deviation: 0.3 + 0.2 * distance)
            }
        } else {
            peerStop = peer
            peerStopTime = time
        }
    }
    
    // MARK: - Solution
    
    private mutating func choose(from solver: RelativePoseSolver) {
        var solutions = solver.search()
        
        if let pose {
            solutions.append(solver.refine(pose))
            solutions.sort { $0.cost < $1.cost }
        }
        
        guard let best = solutions.first else {
            return
        }
        
        pose = best.pose
        
        /// How much worse the best different answer is
        func margin(where isDifferent: (RelativePose) -> Bool) -> Double {
            solutions.first { isDifferent($0.pose) }.map { $0.cost - best.cost } ?? .infinity
        }
        
        let offset = best.pose.position - solver.own
        let horizontal = SIMD2(offset.x, offset.z)
        let range = max(simd_length(horizontal), 0.1)
        let covariance = best.covariance
        
        /// Uncertainty of the direction, in radians
        func bearingDeviation(_ covariance: simd_double4x4) -> Double {
            // Only the error across the line of sight matters
            let side = SIMD2(-horizontal.y, horizontal.x) / range
            let variance = side.x * side.x * covariance[1][1]
                + 2 * side.x * side.y * covariance[1][3]
                + side.y * side.y * covariance[3][3]
            
            return max(variance, 0).squareRoot() / range
        }
        
        func bearingDifference(_ pose: RelativePose) -> Double {
            let other = pose.position - solver.own
            return abs(RelativePose.wrapped(atan2(other.x, -other.z) - atan2(offset.x, -offset.z)))
        }
        
        let bearingMargin = margin { bearingDifference($0) > 0.6 }
        
        // The distances have to confirm the direction on their own, compasses are often wrong indoors
        var measuredSolver = solver
        measuredSolver.compassDeviation = 3
        
        let measured = measuredSolver.refine(best.pose)
        let isConfirmed = bearingDifference(measured.pose) < 0.35
            && bearingDeviation(measured.covariance) < (isDirectionKnown ? 0.4 : 0.35)
        
        // A bad fit means that the tracking slipped or the distances are disturbed
        let isFitting = best.cost < 0.5 * Double(observations.count) + 5
        
        let heightMargin = margin {
            abs($0.position.y - best.pose.position.y) > 0.4
        }
        
        let yawMargin = margin {
            abs(RelativePose.wrapped($0.yaw - best.pose.yaw)) > 0.6
        }
        
        // Easier to keep than to get, so that the direction does not flicker
        isDirectionKnown = isConfirmed
            && isFitting
            && bearingMargin > (isDirectionKnown ? 3 : 8)
        
        isDirectionLikely = isDirectionKnown
            || bearingDeviation(covariance) < (isDirectionLikely ? 0.8 : 0.6) && bearingMargin > (isDirectionLikely ? 2 : 5)
        
        isHeightKnown = isDirectionKnown
            && max(covariance[2][2], 0).squareRoot() < 0.35
            && heightMargin > (isHeightKnown ? 3 : 8)
        
        isYawKnown = max(covariance[0][0], 0).squareRoot() < 0.3 && yawMargin > (isYawKnown ? 3 : 8)
    }
}
