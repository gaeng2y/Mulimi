@testable import MulimiUISystemImplement
import SwiftUI
import Testing
import UIKit

@MainActor
struct MulimiUISystemTests {
    @Test("테마 색상은 호스트 앱과 다른 framework 번들에 존재한다")
    func resourceBundle() throws {
        let bundle = MulimiUIResources.bundle
        #expect(bundle.bundleIdentifier == "gaeng2y.DrinkWater.MulimiUISystem")
        #expect(bundle.bundleURL != Bundle.main.bundleURL)
        for name in ["AccentColor", "BackgroundColor"] {
            _ = try #require(UIColor(named: name, in: bundle, compatibleWith: nil))
        }
    }

    @Test("라이트·다크 테마와 기존 Color API가 동일한 색상을 반환한다", arguments: [false, true])
    func semanticColors(dark: Bool) throws {
        let traits = UITraitCollection(userInterfaceStyle: dark ? .dark : .light)
        let background = try #require(UIColor(
            named: "BackgroundColor", in: MulimiUIResources.bundle, compatibleWith: traits
        )).resolvedColor(with: traits)
        let expected = dark ? UIColor.black : UIColor(red: 235 / 255, green: 234 / 255, blue: 230 / 255, alpha: 1)
        expectSameColor(background, expected)
        expectSameColor(UIColor(MulimiTheme.background).resolvedColor(with: traits), background)
        expectSameColor(UIColor(Color.background).resolvedColor(with: traits), background)
        expectSameColor(UIColor(MulimiTheme.accent).resolvedColor(with: traits), UIColor.systemTeal.resolvedColor(with: traits))
        expectSameColor(UIColor(Color.accent).resolvedColor(with: traits), UIColor(MulimiTheme.accent).resolvedColor(with: traits))
    }

    @Test("물방울 반사 효과는 라이트·다크에서 렌더링된다", arguments: [false, true])
    func renderWaterDropGlare(dark: Bool) throws {
        let content = Circle()
            .fill(MulimiTheme.accent)
            .frame(width: 180, height: 180)
            .waterDropGlareEffect()
            .background(MulimiTheme.background)
            .environment(\.colorScheme, dark ? .dark : .light)
        let renderer = ImageRenderer(content: content)
        let image = try #require(renderer.uiImage)
        #expect(image.size == CGSize(width: 180, height: 180))
    }

    private func expectSameColor(_ actual: UIColor, _ expected: UIColor) {
        func components(_ color: UIColor) -> [CGFloat] {
            var red: CGFloat = 0
            var green: CGFloat = 0
            var blue: CGFloat = 0
            var alpha: CGFloat = 0
            #expect(color.getRed(&red, green: &green, blue: &blue, alpha: &alpha))
            return [red, green, blue, alpha]
        }
        for (actual, expected) in zip(components(actual), components(expected)) {
            #expect(abs(actual - expected) < 0.00001)
        }
    }

}
