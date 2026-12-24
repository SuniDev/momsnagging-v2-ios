import Domain
import Observation

/// 화면 밖에서 온 요청(알림을 누름)으로 옮겨 갈 곳
@Observable
final class AppNavigation {
    /// 홈에서 보여줄 날짜. `nil`이면 오늘이다.
    struct HomeRequest: Equatable {
        let day: CalendarDay?
    }

    var tab = AppTab.home
    /// 홈이 받아서 옮겨 가면 `nil`로 되돌린다.
    private(set) var homeRequest: HomeRequest?

    func openHome(on day: CalendarDay?) {
        tab = .home
        homeRequest = HomeRequest(day: day)
    }

    func takeHomeRequest() -> HomeRequest? {
        defer { homeRequest = nil }
        return homeRequest
    }
}
