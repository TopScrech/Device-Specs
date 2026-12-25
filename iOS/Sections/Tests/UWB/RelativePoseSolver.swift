import simd

/// Finds the relative pose that explains the measured distances best
struct RelativePoseSolver {
    struct Solution {
        var pose: RelativePose
        
        /// Sum of squared errors compared to the expected noise, outliers count less
        var cost: Double
        
        /// Uncertainty of yaw and x, y, z of the position
        var covariance: simd_double4x4
    }
    
    let observations: [RangeObservation]
    let path: Double
    
    /// Current positions in their own worlds
    let own: SIMD3<Double>
    let peer: SIMD3<Double>
    
    /// Difference between the worlds according to the compasses
    let compassYaw: Double?
    let hint: PositionHint?
    
    /// Expected error of the compasses, in radians
    var compassDeviation = 0.45
    
    private let rangeDeviation = 0.12
    private let driftPerMeter = 0.02
    private let heightDeviation = 1.0
    
    // MARK: - Search
    
    /// Improves a known pose
    func refine(_ pose: RelativePose, iterations: Int = 8) -> Solution {
        var pose = pose.moved(to: peer)
        var (cost, information, gradient) = linearize(pose)
        var damping = 1e-3
        
        for _ in 0..<iterations {
            var damped = information
            
            for index in 0..<4 {
                damped[index][index] += damping * max(information[index][index], 1)
            }
            
            let step = damped.inverse * -gradient
            var candidate = pose
            candidate.yaw = RelativePose.wrapped(pose.yaw + step.x)
            candidate.position += SIMD3(step.y, step.z, step.w)
            
            let next = linearize(candidate)
            
            guard next.cost < cost else {
                damping *= 10
                continue
            }
            
            let isDone = cost - next.cost < 1e-4
            pose = candidate
            (cost, information, gradient) = next
            damping = max(damping / 5, 1e-6)
            
            if isDone {
                break
            }
        }
        
        return Solution(pose: pose, cost: cost, covariance: information.inverse)
    }
    
    /// Looks in all directions, several places can explain the same distances
    func search() -> [Solution] {
        guard let distance = observations.last?.distance else {
            return []
        }
        
        let yaws = compassYaw.map { [$0, $0 + 1, $0 - 1] } ?? [0, .pi / 2, .pi, -.pi / 2]
        var solutions: [Solution] = []
        
        for yaw in yaws {
            for step in 0..<8 {
                let bearing = Double(step) * .pi / 4
                
                for slope in [-0.3, 0.3] {
                    let offset = SIMD3(sin(bearing), slope, -cos(bearing)) * distance
                    solutions.append(refine(RelativePose(yaw: yaw, reference: peer, position: own + offset)))
                }
            }
        }
        
        return solutions.sorted { $0.cost < $1.cost }
    }
    
    // MARK: - Errors
    
    private func linearize(
        _ pose: RelativePose
    ) -> (cost: Double, information: simd_double4x4, gradient: SIMD4<Double>) {
        var cost = 0.0
        var information = simd_double4x4()
        var gradient = SIMD4<Double>.zero
        
        /// Outliers above the limit barely pull the result
        func add(_ error: Double, _ jacobian: SIMD4<Double>, limit: Double?) {
            var weight = 1.0
            
            if let limit {
                let ratio = error * error / (limit * limit)
                weight = 1 / (1 + ratio)
                cost += limit * limit * log1p(ratio)
            } else {
                cost += error * error
            }
            
            let weighted = jacobian * weight
            gradient += weighted * error
            
            information += simd_double4x4(
                columns: (weighted * jacobian.x, weighted * jacobian.y, weighted * jacobian.z, weighted * jacobian.w)
            )
        }
        
        let c = cos(pose.yaw)
        let s = sin(pose.yaw)
        
        func place(_ point: SIMD3<Double>) -> (position: SIMD3<Double>, yawSlope: SIMD3<Double>) {
            let offset = point - pose.reference
            let turned = SIMD3(offset.x * c + offset.z * s, offset.y, offset.z * c - offset.x * s)
            
            return (pose.position + turned, [turned.z, 0, -turned.x])
        }
        
        for observation in observations {
            let (position, yawSlope) = place(observation.peer)
            let offset = position - observation.own
            let length = max(simd_length(offset), 0.01)
            let direction = offset / length
            let drift = driftPerMeter * (path - observation.path)
            let deviation = (rangeDeviation * rangeDeviation + drift * drift).squareRoot()
            
            add(
                (length - observation.distance) / deviation,
                SIMD4(simd_dot(direction, yawSlope), direction.x, direction.y, direction.z) / deviation,
                limit: 2
            )
        }
        
        if let compassYaw {
            add(
                RelativePose.wrapped(pose.yaw - compassYaw) / compassDeviation,
                [1 / compassDeviation, 0, 0, 0],
                limit: 4
            )
        }
        
        if let hint {
            let (position, yawSlope) = place(hint.peerWorld)
            let error = (position - hint.ownWorld) / hint.deviation
            
            for axis in 0..<3 {
                var jacobian = SIMD4<Double>(yawSlope[axis], 0, 0, 0)
                jacobian[axis + 1] = 1
                add(error[axis], jacobian / hint.deviation, limit: 2)
            }
        }
        
        // Both iPhones are usually held at a similar height
        let current = place(peer).position
        add((current.y - own.y) / heightDeviation, [0, 0, 1 / heightDeviation, 0], limit: nil)
        
        return (cost, information, gradient)
    }
}
