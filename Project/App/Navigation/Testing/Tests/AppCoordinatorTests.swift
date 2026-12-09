import Foundation
@testable import MulimiNavigationImplement
@testable import MulimiNavigationModel
import Testing

@Suite("AppCoordinator Tests")
struct AppCoordinatorTests {
    @Test("스타터 플랜 시트는 루트 스택을 유지하고 닫은 뒤 루틴 화면으로 이동한다")
    func starterPlanRoute() {
        let coordinator = AppCoordinator()
        coordinator.push(.profileRoutineAction(.edit(UUID())))
        coordinator.presentSheet(.hydrationStarterPlan)
        #expect(AppRoute.hydrationStarterPlan.id == "hydration_starter_plan")
        #expect(AppRoute.hydrationStarterPlan.presentationStyle == .sheet)
        #expect(coordinator.presentedRoute == .hydrationStarterPlan)
        #expect(coordinator.path.count == 1)
        coordinator.dismissSheet(thenPush: .profileRoutineAction(.create))
        #expect(coordinator.presentedRoute == nil)
        #expect(coordinator.path.count == 1)
        coordinator.sheetDidDismiss()
        coordinator.sheetDidDismiss()
        #expect(AppRoute.profileRoutineAction(.create).presentationStyle == .push)
        #expect(coordinator.path.count == 2)
        coordinator.resetPath()
        #expect(coordinator.path.isEmpty)
    }

    @Test("수분 기록 딥링크를 반복해도 기록 화면을 push하지 않는다")
    func hydrationLoggingDeepLink() throws {
        let coordinator = AppCoordinator()
        let url = try #require(URL(string: "mulimi://hydration/record"))
        coordinator.selectedTab = .profile
        coordinator.push(.profileRoutineAction(.create))
        coordinator.presentSheet(.hydrationStarterPlan)

        coordinator.handleDeepLink(url)
        coordinator.handleDeepLink(url)

        #expect(coordinator.selectedTab == .drink)
        #expect(coordinator.path.isEmpty)
        #expect(coordinator.presentedRoute == nil)
    }

    @Test("시트가 닫히는 도중 기록 딥링크가 열리면 예약된 루틴 이동을 취소한다")
    func hydrationLinkDuringSheetDismissal() throws {
        let coordinator = AppCoordinator()
        coordinator.presentSheet(.hydrationStarterPlan)
        coordinator.dismissSheet(thenPush: .profileRoutineAction(.create))

        coordinator.handleDeepLink(try #require(URL(string: "mulimi://hydration/record")))
        coordinator.sheetDidDismiss()

        #expect(coordinator.selectedTab == .drink)
        #expect(coordinator.path.isEmpty)
    }

    @Test("지원하지 않는 딥링크는 무시한다")
    func unsupportedDeepLink() throws {
        let coordinator = AppCoordinator()
        let url = try #require(URL(string: "mulimi://hydration/unknown"))
        coordinator.selectedTab = .history
        coordinator.push(.profileRoutineAction(.create))
        coordinator.presentSheet(.hydrationStarterPlan)

        coordinator.handleDeepLink(url)

        #expect(coordinator.selectedTab == .history)
        #expect(coordinator.path.count == 1)
        #expect(coordinator.presentedRoute == .hydrationStarterPlan)
    }
}
