import MulimiUISystem
import Localization
import SwiftUI

struct HydrationStarterPlanCard: View {
    let viewModel: HydrationStarterPlanViewModel
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "checklist")
                    .font(.headline)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    .foregroundStyle(Color.accent)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 3) {
                    Text(L10n.tr("starterPlanTitle"))
                        .font(.subheadline.weight(.semibold))
                    Text(progressText)
                        .font(.caption)
                    Text(nextStepText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(.primary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
            .contentShape(RoundedRectangle(cornerRadius: 16))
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
