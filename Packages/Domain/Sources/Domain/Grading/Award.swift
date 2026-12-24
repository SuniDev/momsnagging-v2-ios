/// 상장. 지금까지 받은 `수`의 개수로 정한다. (R11)
public enum Award: Int, CaseIterable, Codable, Sendable {
    case neighborhood = 5
    case nation = 10
    case earth = 30
    case universe = 50

    public var requiredGradeCount: Int { rawValue }

    static func earned(byGradeCount count: Int) -> [Award] {
        allCases.filter { $0.requiredGradeCount <= count }
    }
}
