import MulimiUISystemImplement
import SwiftUI

struct HydrationBanner<Accessory: View>: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    let title: String
    let message: String
    let systemImage: String
    var status: String? = nil
    var progress: CGFloat? = nil
    var glass: Glass = .regular
    @ViewBuilder var accessory: Accessory

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 22)

        HStack(alignment: dynamicTypeSize.isAccessibilitySize ? .top : .center, spacing: 12) {
            if !dynamicTypeSize.isAccessibilitySize {
                badge
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.semibold))

                if let status {
                    Text(status)
                        .font(.caption.weight(.medium))
                        .monospacedDigit()
                }

                Text(message)
                    .font(.caption)
                    .foregroundStyle(.primary.opacity(0.72))
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            accessory
        }
        .foregroundStyle(.primary)
        .fixedSize(horizontal: false, vertical: true)
        .padding(12)
        .glassEffect(glass, in: shape)
        .contentShape(shape)
    }

    private var badge: some View {
        ZStack {
            Circle()
                .fill(Color.accent.opacity(0.14))

            if let progress {
                Circle()
                    .strokeBorder(Color.accent.opacity(0.24), lineWidth: 2)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Color.accent, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .padding(1)
            }

            Image(systemName: systemImage)
                .font(.system(size: 15, weight: .semibold))
        }
        .frame(width: 38, height: 38)
        .accessibilityHidden(true)
    }
}

struct HydrationBannerAccessory: View {
    let systemImage: String

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(.primary.opacity(0.72))
            .frame(width: 28, height: 28)
            .background(.primary.opacity(0.08), in: Circle())
            .frame(width: 44, height: 44)
            .contentShape(.rect)
    }
}
