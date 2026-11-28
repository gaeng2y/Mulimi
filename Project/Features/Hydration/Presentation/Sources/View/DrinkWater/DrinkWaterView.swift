//
//  DrinkWaterView.swift
//  DrinkWater
//
//  Created by Kyeongmo Yang on 8/30/24.
//

import MulimiUISystem
import AccountDomain
import MulimiAnalytics
import HydrationDomain
import RoutineDomain
import Localization
import StoreKit
import SwiftUI
import UIKit

public struct DrinkWaterView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Environment(\.scenePhase) private var scenePhase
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

    private var usesExpandedVerticalLayout: Bool {
        dynamicTypeSize.isAccessibilitySize
    }

    private var isComebackBannerVisible: Bool {
        viewModel.hasCurrentIntake && !viewModel.hasReadError && viewModel.isComebackCardVisible
    }

    private func hydrationLayout(in size: CGSize) -> some View {
        let bannerHeight = min(size.height * 0.30, 200)
        let dropSize = max(1, min(size.width * 0.88, max(size.height * 0.56, 260), 420))

        return ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                if viewModel.hasReadError {
                    HydrationReadFailureView(
                        showsPreviousData: viewModel.hasCurrentIntake,
                        isLoading: viewModel.isRefreshing,
                        retry: { await viewModel.refreshState() }
                    )
                    .padding(.horizontal, 24)
                }

                if viewModel.hasCurrentIntake {
                    WaterDropView(
                        appearance: viewModel.mainIcon,
                        progress: viewModel.progress,
                        reduceMotion: reduceMotion,
                        action: recordControl
                    )
                    .frame(width: dropSize, height: dropSize)

                    progressSummary
                        .padding(.horizontal, 24)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(progressAccessibilityLabel)
                } else if !viewModel.hasReadError {
                    ProgressView()
                }
            }
            .frame(maxWidth: .infinity)
            // Keep the drop at the same position as banners come and go.
            .padding(.top, bannerHeight + 24)
            .padding(.bottom, 24)
            .frame(minHeight: size.height, alignment: .top)
        }
        .scrollBounceBehavior(.basedOnSize)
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
                .padding(.top, 8)
                .accessibilitySortPriority(1)
            }
        }
    }

    private var hydrationBanners: some View {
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

    private var progressSummary: some View {
        VStack(spacing: 8) {
            if usesExpandedVerticalLayout {
                VStack(spacing: 4) {
                    Text(L10n.tr("drinkWaterGlassCountFormat", viewModel.drinkWaterCount))
                        .font(.title)
                    Text(viewModel.mililiters)
                        .font(.callout)
                }
            } else {
                HStack(alignment: .firstTextBaseline) {
                    Text(L10n.tr("drinkWaterGlassCountFormat", viewModel.drinkWaterCount))
                        .font(.title)
                    Text(viewModel.mililiters)
                        .font(.callout)
                }
            }

            if usesExpandedVerticalLayout {
                VStack(spacing: 4) {
                    goalText
                    completionText
                }
            } else {
                HStack(alignment: .firstTextBaseline) {
                    goalText
                    completionText
                }
            }
        }
    }

    private var goalText: some View {
        Text(L10n.tr("drinkWaterGoalFormat", Int(viewModel.dailyLimit.rounded())))
            .font(.caption)
            .foregroundColor(.secondary)
    }

    @ViewBuilder
    private var completionText: some View {
        if viewModel.isLimitReached {
            Text(L10n.tr("drinkWaterCompleteLabel"))
                .font(.caption)
                .foregroundColor(.green)
                .fontWeight(.semibold)
        }
    }

    private var comebackBanner: some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 3) {
                Label(viewModel.nextActionBadgeText, systemImage: "drop.circle.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.accent)
                Text(viewModel.nextActionHeadline)
                    .font(.subheadline.weight(.semibold))
                Text(viewModel.nextActionDescription)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                viewModel.dismissComeback()
            } label: {
                Image(systemName: "xmark")
                    .font(.subheadline.weight(.semibold))
                    .frame(width: 44, height: 44)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L10n.tr("drinkWaterComebackDismissTitle"))
        }
        .padding(.leading, 14)
        .padding(.trailing, 4)
        .padding(.vertical, 10)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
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
        recordControlContent
            .font(.headline.weight(.bold))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(minHeight: 48)
            .foregroundStyle(.primary)
            .background(.regularMaterial, in: Capsule())
            .overlay {
                Capsule()
                    .strokeBorder(Color.accent.opacity(0.55), lineWidth: 1)
                    .allowsHitTesting(false)
            }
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
            Text(L10n.tr("drinkWaterButtonReachedTitle"))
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

private struct WaterDropView<Action: View>: View {
    let appearance: MainIcon
    let progress: CGFloat
    let reduceMotion: Bool
    let action: Action

    var body: some View {
        GeometryReader { proxy in
            TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: reduceMotion)) { context in
                let time = reduceMotion ?
                    0 :
                    context.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 10_000)

                ZStack {
                    dropBackground
                    waterSurface(time: time, size: proxy.size)
                    dropHighlights
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
            }
            .accessibilityHidden(true)
            .allowsHitTesting(false)
            .overlay {
                action
                    .frame(maxWidth: proxy.size.width * 0.66)
                    .offset(y: appearance == .drop ? proxy.size.height * 0.15 : 0)
            }
        }
    }

    private var dropBackground: some View {
        Image(systemName: appearance.fillSystemImage)
            .resizable()
            .renderingMode(.template)
            .aspectRatio(contentMode: .fit)
            .foregroundColor(.white)
            .scaleEffect(x: 1.1, y: 1.1)
            .offset(y: -1)
    }

    private var dropHighlights: some View {
        ZStack {
            dropSymbol
                .foregroundColor(.white.opacity(0.16))
                .scaleEffect(1.015)

            LinearGradient(
                colors: [
                    Color.white.opacity(0.45),
                    Color.white.opacity(0.03),
                    Color.clear
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .mask {
                dropSymbol
            }
            .blendMode(.screen)
            .opacity(0.55)
        }
    }

    private var dropSymbol: some View {
        Image(systemName: appearance.fillSystemImage)
            .resizable()
            .renderingMode(.template)
            .aspectRatio(contentMode: .fit)
    }

    private func waterSurface(time: TimeInterval, size: CGSize) -> some View {
        let library = ShaderLibrary.bundle(Bundle(for: HydrationPresentationShaderBundleToken.self))
        let shaderTime = Float(time)
        let shaderProgress = Float(progress)
        let wavePhase = CGFloat(time * 58)

        return ZStack {
            WaterWaveView(
                progress: progress,
                waveHeight: 0.055,
                offset: wavePhase
            )
            .fill(
                LinearGradient(
                    colors: [
                        Color.cyan.opacity(0.9),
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
            .mask {
                Image(systemName: appearance.fillSystemImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            }

            WaterWaveView(
                progress: progress,
                waveHeight: 0.025,
                offset: -wavePhase * 0.62 + 140
            )
            .fill(Color.white.opacity(0.28))
            .distortionEffect(
                library.mulimiWaterDistortion(
                    .float(shaderTime + 3.7),
                    .float(shaderProgress),
                    .float2(size)
                ),
                maxSampleOffset: CGSize(width: 8, height: 5)
            )
            .mask {
                Image(systemName: appearance.fillSystemImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            }
        }
        .compositingGroup()
        .waterDropGlareEffect()
    }
}

private final class HydrationPresentationShaderBundleToken {}
