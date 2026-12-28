extension AccessibilityVM {
    /// Groups split into two columns with a similar number of rows
    var columns: [[AccessibilityGroup]] {
        var columns: [[AccessibilityGroup]] = [[], []]
        var rowCounts = [0, 0]
        
        for group in groups {
            let index = rowCounts[0] <= rowCounts[1] ? 0 : 1
            columns[index].append(group)
            rowCounts[index] += group.params.count
        }
        
        return columns
    }
}
