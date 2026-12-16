//
//  DrinkWaterView.swift
//  DrinkWater
//
//  Created by Kyeongmo Yang on 8/30/24.
//

import AccountModel
import HydrationModel
import LocalizationImplement
import MulimiUISystemImplement
import StoreKit
import SwiftUI
import UIKit

public struct DrinkWaterView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Environment(\.scenePhase) private var scenePhase
    @ScaledMetric(relativeTo: .largeTitle) private var glassCountSize = 46.0
    private var viewModel: DrinkWaterViewModel
    private let starterPlanViewModel: HydrationStarterPlanViewModel?
    private let onStarterPlanAction: () -> Void
    private let onRecordAttemptFinished: () async -> Void
    @State private var isResetConfirmationPresented = false

    private struct AppReviewRequestTaskID: Equatable {
        let requestID: UUID?
        let isSuccessFeedbackVisible: Bool
        let isBlocked: Bool
    }

    public init(
        viewModel: DrinkWaterViewModel,
        starterPlanViewModel: HydrationStarterPlanViewModel? = nil,
        onStarterPlanAction: @escaping () -> Void = {},
        onRecordAttemptFinished: @escaping () async -> Void = {}
    ) {
        self.viewModel = viewModel
        self.starterPlanViewModel = starterPlanViewModel
        self.onStarterPlanAction = onStarterPlanAction
        self.onRecordAttemptFinished = onRecordAttemptFinished
    }

    public var body: some View {
        ZStack {
            Color.background
                .overlay {
                    RadialGradient(
                        colors: [Color.accent.opacity(colorScheme == .dark ? 0.16 : 0.07), .clear],
                        center: UnitPoint(x: 0.5, y: 0.56),
                        startRadius: 32,
                        endRadius: 460
                    )
                }
                .ignoresSafeArea()

            GeometryReader { proxy in
                hydrationLayout(in: proxy.size)
            }
        }
        .task {
            // Refresh data when view appears to catch any Widget changes.
            await viewModel.loadInitialState()
        }
        .task(id: scenePhase == .active ? viewModel.comebackOpportunityDate : nil) {
            guard scenePhase == .active else {
                return
            }
            viewModel.trackComebackPresentation()
        }
        .task(id: viewModel.recordSuccessFeedbackMessage) {
            guard viewModel.recordSuccessFeedbackMessage != nil else {
                return
            }

            try? await Task.sleep(nanoseconds: 1_400_000_000)
            viewModel.clearRecordSuccessFeedback()
        }
        .task(id: appReviewRequestTaskID) {
            await requestAppReviewIfReady()
        }
        .alert(
            L10n.tr("drinkWaterResetConfirmationTitle"),
            isPresented: $isResetConfirmationPresented
        ) {
            Button(
                L10n.tr("drinkWaterResetConfirmationActionTitle"),
                role: .destructive
            ) {
                Task {
                    await viewModel.reset()
                }
            }

            Button(L10n.tr("commonCancelTitle"), role: .cancel) {}
        } message: {
            Text(L10n.tr("drinkWaterResetConfirmationMessage"))
        }
        .alert(
            viewModel.recordFailureAlert?.title ?? "",
            isPresented: Binding(
                get: { viewModel.recordFailureAlert != nil },
                set: { isPresented in
                    if !isPresented {
                        viewModel.clearRecordFailureAlert()
                    }
                }
            )
        ) {
            if viewModel.recordFailureAlert?.showsOpenSettingsAction == true {
                Button(L10n.tr("healthKitPermissionOpenSettingsTitle")) {
                    openSettings()
                    viewModel.clearRecordFailureAlert()
                }
            }

            Button(L10n.tr("commonConfirmTitle"), role: .cancel) {
                viewModel.clearRecordFailureAlert()
            }
        } message: {
            Text(viewModel.recordFailureAlert?.message ?? "")
        }
        .alert(
            L10n.tr("drinkWaterUndoRecordFailureTitle"),
            isPresented: Binding(
                get: { viewModel.undoErrorMessage != nil },
                set: { isPresented in
                    if !isPresented {
                        viewModel.clearUndoErrorMessage()
                    }
                }
            )
        ) {
            Button(L10n.tr("commonConfirmTitle"), role: .cancel) {
                viewModel.clearUndoErrorMessage()
            }
        } message: {
            Text(viewModel.undoErrorMessage ?? "")
        }
        .onDisappear {
            viewModel.cancelPendingAppReviewRequest()
            viewModel.endComebackPresentation()
        }
    }

    private var isStarterPlanVisible: Bool {
        starterPlanViewModel?.isAvailable == true
    }

    private var appReviewRequestTaskID: AppReviewRequestTaskID {
        AppReviewRequestTaskID(
            requestID: viewModel.pendingAppReviewRequestID,
            isSuccessFeedbackVisible: viewModel.recordSuccessFeedbackMessage != nil,
            isBlocked: isAppReviewRequestBlocked
        )
    }

    private var isAppReviewRequestBlocked: Bool {
        scenePhase != .active ||
        isResetConfirmationPresented ||
        viewModel.recordFailureAlert != nil ||
        viewModel.undoErrorMessage != nil
    }

    private func requestAppReviewIfReady() async {
        let taskID = appReviewRequestTaskID
        guard let requestID = taskID.requestID else {
            return
        }

        guard !taskID.isBlocked else {
            viewModel.cancelPendingAppReviewRequest(id: requestID)
            return
        }

        guard !taskID.isSuccessFeedbackVisible else {
            return
        }

        do {
            try await Task.sleep(for: .seconds(2))
        } catch {
            return
        }

        guard !isAppReviewRequestBlocked,
              viewModel.recordSuccessFeedbackMessage == nil else {
            viewModel.cancelPendingAppReviewRequest(id: requestID)
            return
        }

        guard viewModel.consumePendingAppReviewRequest(id: requestID) else {
            return
        }

        requestReview()
    }

    private var progressAccessibilityLabel: String {
        L10n.tr(
            "drinkWaterProgressAccessibilityLabelFormat",
            viewModel.mililiters,
            L10n.tr("commonMilliliterFormat", Int(viewModel.dailyLimit.rounded())),
            Int((viewModel.progress * 100).rounded())
        )
    }

    private var isComebackBannerVisible: Bool {
        viewModel.hasCurrentIntake && !viewModel.hasReadError && viewModel.isComebackCardVisible
    }

    private func hydrationLayout(in size: CGSize) -> some View {
        let bannerHeight = min(size.height * 0.30, 200)
        // The heart and cloud need room for their wider outlines.
        let widthLimit = size.width * (viewModel.mainIcon == .drop ? 1.0 : 0.90)
        let heightLimit = max(size.height * 0.61, 260)
        let dropSize = max(1, min(widthLimit, heightLimit, 460))
        let dropHeight = viewModel.mainIcon == .drop && !dynamicTypeSize.isAccessibilitySize
            ? min(heightLimit, dropSize * 1.12)
            : dropSize
        // The overlay can cover the top of the artwork while leaving its controls reachable.
        let bannerClearance = max(0, bannerHeight - dropHeight * 0.28)

        return ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                if viewModel.hasReadError {
                    HydrationReadFailureView(
                        showsPreviousData: viewModel.hasCurrentIntake,
                        isLoading: viewModel.isRefreshing,
                        retry: { await viewModel.refreshState() }
                    )
                    .padding(.horizontal, 24)
                } else if viewModel.hasRoutineReadError || starterPlanViewModel?.hasRoutineReadError == true {
                    VStack {
                        Label(L10n.tr("routineReadFailureTitle"), systemImage: "exclamationmark.triangle")
                        Button(L10n.tr("routineReadRetry")) {
                            Task {
                                await viewModel.refreshState()
                                await starterPlanViewModel?.refresh()
                            }
                        }
                        .disabled(viewModel.isRefreshing)
                    }
                    .padding(.horizontal, 24)
                }

                if viewModel.hasCurrentIntake {
                    progressSummary
                        .padding(.horizontal, 24)
                }

                VStack(spacing: 0) {
                    Spacer(minLength: bannerClearance)

                    if viewModel.hasCurrentIntake {
                        WaterDropView(
                            appearance: viewModel.mainIcon,
                            progress: viewModel.progress,
                            reduceMotion: reduceMotion,
                            controls: dropControls
                        )
                        .frame(width: dropSize, height: dropHeight)

                        if dynamicTypeSize.isAccessibilitySize {
                            glassCount.padding(.top, 12)
                        }
                    } else if !viewModel.hasReadError {
                        ProgressView()
                    }

                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity)
                .overlay(alignment: .top) {
                    if isStarterPlanVisible || isComebackBannerVisible {
                        ViewThatFits(in: .vertical) {
                            hydrationBanners
                            ScrollView {
                                hydrationBanners
                            }
                        }
                        .frame(maxWidth: 500)
                        .frame(maxHeight: bannerHeight, alignment: .top)
                        .padding(.horizontal, 16)
                        .accessibilitySortPriority(1)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .frame(minHeight: size.height, alignment: .top)
        }
        .scrollBounceBehavior(.basedOnSize)
        .clipped()
    }

    private var hydrationBanners: some View {
        GlassEffectContainer(spacing: 6) {
            VStack(spacing: 8) {
                if let starterPlanViewModel, starterPlanViewModel.isAvailable {
                    HydrationStarterPlanCard(viewModel: starterPlanViewModel) {
                        viewModel.cancelPendingAppReviewRequest()
                        onStarterPlanAction()
                    }
                }

                if isComebackBannerVisible {
                    comebackBanner
                }
            }
        }
    }

    private var dropControls: some View {
        VStack(spacing: 12) {
            if !dynamicTypeSize.isAccessibilitySize {
                glassCount
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            recordControl
        }
    }

    private var glassCount: some View {
        Text(L10n.tr("drinkWaterGlassCountFormat", viewModel.drinkWaterCount))
            .font(.system(size: glassCountSize, weight: .semibold, design: .rounded))
            .monospacedDigit()
            .multilineTextAlignment(.center)
    }

    private var progressSummary: some View {
        let amounts = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))

        return VStack(alignment: .leading, spacing: 4) {
            Text(L10n.tr("drinkWaterTodayIntakeTitle"))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)

            amounts {
                Text(viewModel.mililiters)
                    .font(.largeTitle.weight(.semibold))

                Text(L10n.tr("drinkWaterGoalFormat", Int(viewModel.dailyLimit.rounded())))
                    .font(.body.weight(.medium))
                    .foregroundStyle(.primary.opacity(0.72))
            }
            .monospacedDigit()
        }
        .frame(maxWidth: 500, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(progressAccessibilityLabel)
    }

    private var comebackBanner: some View {
        HydrationBanner(
            title: viewModel.nextActionHeadline,
            message: viewModel.nextActionDescription,
            systemImage: "drop.fill"
        ) {
            Button {
                viewModel.dismissComeback()
            } label: {
                HydrationBannerAccessory(systemImage: "xmark")
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L10n.tr("drinkWaterComebackDismissTitle"))
        }
        .accessibilityElement(children: .contain)
    }

    private var canManageRecords: Bool {
        viewModel.hasCurrentIntake && !viewModel.hasReadError && !viewModel.isRefreshing && !viewModel.isRecording
    }

    private var recordControl: some View {
        // The goal disables recording while the enclosing control can still present its menu.
        ZStack {
            if viewModel.isLimitReached {
                recordControlLabel
            } else {
                Button {
                    Task {
                        guard canManageRecords, !viewModel.isLimitReached else { return }
                        await viewModel.drinkWater()
                        await onRecordAttemptFinished()
                    }
                } label: {
                    recordControlLabel
                }
                .buttonStyle(.plain)
                .disabled(!canManageRecords)
            }
        }
        .contentShape(Capsule())
        .contextMenu {
            if canManageRecords {
                if let recentRecord = viewModel.recentRecordUndo {
                    Section(recentRecord.description) {
                        undoButton(for: recentRecord)
                    }
                }
                resetButton
            }
        }
        .accessibilityLabel(recordControlAccessibilityLabel)
        .accessibilityHint(recordControlAccessibilityHint)
        .accessibilityActions {
            if canManageRecords {
                if let recentRecord = viewModel.recentRecordUndo {
                    undoButton(for: recentRecord)
                }
                resetButton
            }
        }
    }

    private var recordControlLabel: some View {
        let glass: Glass = canManageRecords && !viewModel.isLimitReached
            ? .regular.tint(Color.accent.opacity(0.22)).interactive()
            : .regular

        return recordControlContent
            .font(.headline.weight(.semibold))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .frame(minHeight: 48)
            .foregroundStyle(.primary)
            .glassEffect(glass, in: Capsule())
            .contentShape(Capsule())
    }

    @ViewBuilder
    private var recordControlContent: some View {
        if viewModel.isRecording {
            HStack(spacing: 8) {
                ProgressView()
                    .controlSize(.small)
                    .accessibilityHidden(true)
                Text(L10n.tr("drinkWaterRecordingTitle"))
            }
        } else if let feedbackMessage = viewModel.recordSuccessFeedbackMessage {
            recordLabel(feedbackMessage, systemImage: "checkmark.circle.fill")
        } else if viewModel.isLimitReached {
            recordLabel(L10n.tr("drinkWaterButtonReachedTitle"), systemImage: "checkmark")
        } else {
            recordLabel(L10n.tr("drinkWaterButtonTitle"), systemImage: "plus")
        }
    }

    private func recordLabel(_ title: String, systemImage: String) -> some View {
        ViewThatFits(in: .horizontal) {
            Label(title, systemImage: systemImage)
                .fixedSize(horizontal: true, vertical: false)
            Text(title)
        }
    }

    private var recordControlAccessibilityLabel: String {
        if viewModel.isRecording {
            return L10n.tr("drinkWaterRecordingAccessibilityLabel")
        }

        if viewModel.recordSuccessFeedbackMessage != nil {
            return L10n.tr("drinkWaterRecordSuccessAccessibilityLabel")
        }

        if viewModel.isLimitReached {
            return L10n.tr("drinkWaterButtonReachedTitle")
        }

        return L10n.tr(
            "drinkWaterDefaultRecordAccessibilityLabelFormat",
            L10n.tr("commonMilliliterFormat", HydrationServing.defaultGlassVolumeML)
        )
    }

    private var recordControlAccessibilityHint: String {
        guard canManageRecords else { return "" }
        let managementHint = L10n.tr("drinkWaterMoreActionsAccessibilityHint")
        if viewModel.isLimitReached {
            return managementHint
        }
        return "\(L10n.tr("drinkWaterDefaultRecordAccessibilityHint")) \(managementHint)"
    }

    private func undoButton(for recentRecord: RecentHydrationRecordUndoModel) -> some View {
        Button {
            Task {
                guard canManageRecords, viewModel.recentRecordUndo?.id == recentRecord.id else { return }
                await viewModel.undoRecentRecord()
            }
        } label: {
            Label(recentRecord.actionTitle, systemImage: "arrow.uturn.backward")
        }
    }

    private var resetButton: some View {
        Button(role: .destructive) {
            guard canManageRecords else { return }
            isResetConfirmationPresented = true
        } label: {
            Label(L10n.tr("commonResetTitle"), systemImage: "trash")
        }
    }

    private func openSettings() {
        guard let settingsURL = URL(string: UIApplication.openSettingsURLString) else {
            return
        }

        openURL(settingsURL)
    }
}

private struct WaterDropView<Controls: View>: View {
    let appearance: MainIcon
    let progress: CGFloat
    let reduceMotion: Bool
    let controls: Controls

    var body: some View {
        GeometryReader { proxy in
            WaterDropArtwork(
                appearance: appearance,
                progress: progress,
                reduceMotion: reduceMotion,
                size: proxy.size
            )
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.65), value: progress)
            .accessibilityHidden(true)
            .allowsHitTesting(false)
            .overlay {
                controls
                    .frame(maxWidth: proxy.size.width * 0.66)
                    .offset(y: appearance == .drop ? proxy.size.height * 0.12 : 0)
            }
        }
    }
}

private struct WaterDropArtwork: View, Animatable {
    @Environment(\.colorScheme) private var colorScheme

    let appearance: MainIcon
    nonisolated var progress: CGFloat
    let reduceMotion: Bool
    let size: CGSize

    nonisolated var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: reduceMotion || progress == 0)) { context in
            let time = reduceMotion ?
                0 :
                context.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 10_000)

            ZStack {
                Color(uiColor: .secondarySystemGroupedBackground)
                LinearGradient(
                    colors: [Color.accent.opacity(0.05), Color.accent.opacity(0.20)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                if progress > 0 {
                    waterSurface(time: time)
                        .opacity(colorScheme == .dark ? 0.36 : 0.62)
                        .transition(.identity)
                }
            }
            .frame(width: size.width, height: size.height)
            .mask {
                Image(systemName: appearance.fillSystemImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            }
            .shadow(color: Color.accent.opacity(0.12), radius: 18, y: 10)
        }
    }

    private func waterSurface(time: TimeInterval) -> some View {
        let library = ShaderLibrary.bundle(Bundle(for: HydrationPresentationShaderBundleToken.self))
        let shaderTime = Float(time)
        let shaderProgress = Float(progress)
        let wavePhase = CGFloat(time * 58)

        return ZStack {
            WaterWaveView(
                progress: progress,
                waveHeight: 0.035,
                offset: wavePhase
            )
            .fill(
                LinearGradient(
                    colors: [
                        Color.accent,
                        Color.teal
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .distortionEffect(
                library.mulimiWaterDistortion(
                    .float(shaderTime),
                    .float(shaderProgress),
                    .float2(size)
                ),
                maxSampleOffset: CGSize(width: 12, height: 8)
            )
            .colorEffect(
                library.mulimiWaterLighting(
                    .float(shaderTime),
                    .float(shaderProgress),
                    .float2(size)
                )
            )

            WaterWaveView(
                progress: progress,
                waveHeight: 0.018,
                offset: -wavePhase * 0.62 + 140
            )
            .fill(Color.white.opacity(0.16))
            .distortionEffect(
                library.mulimiWaterDistortion(
                    .float(shaderTime + 3.7),
                    .float(shaderProgress),
                    .float2(size)
                ),
                maxSampleOffset: CGSize(width: 8, height: 5)
            )
        }
        .compositingGroup()
    }
}

private final class HydrationPresentationShaderBundleToken {}
