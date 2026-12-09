import LocalizationImplement
import SwiftUI

struct HydrationStarterPlanCard: View {
    let viewModel: HydrationStarterPlanViewModel
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HydrationBanner(
                title: L10n.tr("starterPlanTitle"),
                message: nextStepText,
                systemImage: "checklist",
                status: progressText,
                progress: CGFloat(viewModel.completedStepCount) / 3,
                glass: .regular.interactive()
            ) {
                HydrationBannerAccessory(systemImage: "chevron.forward")
                    .accessibilityHidden(true)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L10n.tr("starterPlanTitle"))
        .accessibilityValue("\(progressText), \(nextStepText)")
        .accessibilityHint(L10n.tr("starterPlanOpenAccessibilityHint"))
    }

    private var progressText: String {
        L10n.tr("starterPlanProgressFormat", viewModel.dayNumber ?? 1, viewModel.completedStepCount)
    }

    private var nextStepText: String {
        switch viewModel.nextStep {
        case .recordWater: L10n.tr("starterPlanNextRecord")
        case .saveRoutine: L10n.tr("starterPlanNextRoutine")
        case .chooseMethod: L10n.tr("starterPlanNextMethod")
        case .finish: L10n.tr("starterPlanNextFinish")
        case nil: ""
        }
    }
}
