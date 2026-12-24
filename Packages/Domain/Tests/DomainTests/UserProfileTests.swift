import Testing
@testable import Domain

@Suite("프로필")
struct UserProfileTests {
    private let profile = UserProfile(installedDay: thisWeek.monday, nickname: .son)

    private func resolution(_ input: String, from old: String? = "먼저 쓴 각오") -> (isSaved: Bool, resolution: String?) {
        var profile = UserProfile(installedDay: thisWeek.monday, nickname: .son, resolution: old)
        let isSaved = profile.setResolution(LimitedText(input, limit: UserProfile.resolutionLimit))
        return (isSaved, profile.resolution)
    }

    @Test("각오 한마디는 30자까지 쓰고, 비우면 지워진다")
    func resolution() {
        #expect(resolution(" 일찍 자자! ") == (true, "일찍 자자!"))
        let longest = String(repeating: "가", count: 30)
        #expect(resolution(longest) == (true, longest))
        #expect(resolution(longest + "나") == (false, "먼저 쓴 각오"))
        #expect(resolution("  ") == (true, nil))
    }

    @Test("별점은 설치하고 3일이 지난 뒤부터 부탁한다")
    func review() {
        #expect(!profile.canAskForReview(on: thisWeek[.wednesday]))
        #expect(profile.canAskForReview(on: thisWeek[.thursday]))
        #expect(profile.canAskForReview(on: thisWeek.sunday))
    }
}
