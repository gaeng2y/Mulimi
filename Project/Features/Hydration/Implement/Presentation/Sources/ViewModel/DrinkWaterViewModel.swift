//
//  DrinkWaterViewModel.swift
//  HydrationPresentation
//
//  Created by Kyeongmo Yang on 7/19/25.
//  Copyright © 2025 gaeng2y. All rights reserved.
//

import AccountInterface
import AccountModel
import CoreGraphics
import Foundation
import HydrationInterface
import HydrationModel
import LocalizationImplement
import MulimiAnalyticsInterface
import MulimiAnalyticsModel
import MulimiPlatformImplement
import MulimiPlatformInterface
import Observation
import RoutineInterface
import RoutineModel

struct HydrationServingOptionModel: Identifiable, Equatable {
    let id: String
    let title: String
    let volumeML: Int

    var volumeText: String {
        L10n.tr("commonMilliliterFormat", volumeML)
    }
}

enum CustomHydrationAmountValidation: Equatable {
    case empty
    case invalid
    case overLimit(remainingML: Int)
    case valid(volumeML: Int)
}

struct RecentHydrationRecordUndoModel: Equatable {
    let id: UUID
    let title: String
    let description: String
    let actionTitle: String
}

struct HydrationRecordFailureAlertModel: Equatable {
    let title: String
    let message: String
    let showsOpenSettingsAction: Bool
}

public enum HydrationComebackMode: String, Sendable {
    case disabled
    case baseline
    case card
}

@MainActor
@Observable
public final class DrinkWaterViewModel {
    // MARK: - Published State
    private(set) var currentWaterIntakeML: Double
    private(set) var mainIcon: MainIcon
    private(set) var currentDailyLimit: Double
    private(set) var recentRecordUndo: RecentHydrationRecordUndoModel?
    private(set) var undoErrorMessage: String?
    private(set) var recordFailureAlert: HydrationRecordFailureAlertModel?
    private(set) var recordSuccessFeedbackMessage: String?
    private(set) var pendingAppReviewRequestID: UUID?
    private(set) var isRecording = false
    private(set) var isRefreshing = false
    private(set) var hasReadError = false
    private var lastLoadedDate: Date?
    private var pendingUndoDate: Date?

    var hasCurrentIntake: Bool {
        lastLoadedDate.map { calendar.isDate($0, inSameDayAs: nowProvider()) } ?? false
    }
    private(set) var comebackOpportunityDate: Date?
    private var hasTrackedComebackPresentation = false

    private let waterUseCase: DrinkWaterUseCase
    private let userPreferencesUseCase: UserPreferencesUseCase
    private let nextActionGuideUseCase: HydrationNextActionGuideUseCase
    private let progressUseCase: HydrationProgressUseCase?
    private let comebackRepository: HydrationComebackRepository?
    private let comebackMode: HydrationComebackMode
    private let widgetTimelineReloader: any WidgetTimelineReloading
    private let analyticsUseCase: AnalyticsUseCase
    private let appReviewRequestUseCase: AppReviewRequestUseCase
    private let appInfoProvider: any AppInfoProviding
    private let calendar: Calendar
    private let nowProvider: @Sendable () -> Date
    private(set) var hasRoutineReadError = false
    private(set) var nextActionGuide: HydrationNextActionGuide

    var mililiters: String {
        L10n.tr("commonMilliliterFormat", Int(currentWaterIntakeML.rounded()))
    }

    var drinkWaterCount: Int {
        HydrationServing.glassCount(for: currentWaterIntakeML)
    }

    var dailyLimit: Double {
        currentDailyLimit
    }

    var isLimitReached: Bool {
        currentWaterIntakeML.rounded() >= dailyLimit.rounded()
    }

    var servingOptions: [HydrationServingOptionModel] {
        HydrationServing.additionalPresets.map { preset in
            HydrationServingOptionModel(
                id: preset.id,
                title: servingTitle(for: preset),
                volumeML: preset.volumeML
            )
        }
    }

    var progress: CGFloat {
        guard currentDailyLimit > 0 else {
            return 0
        }

        return min(CGFloat(currentWaterIntakeML / currentDailyLimit), 1.0)
    }

    var nextActionBadgeText: String {
        L10n.tr(isComebackCardVisible ? "drinkWaterComebackBadge" : "drinkWaterNextActionBadge")
    }

    var isComebackCardVisible: Bool {
        comebackMode == .card && comebackOpportunityDate != nil
    }

    var isFirstRecordGuideActive: Bool {
        !hasRoutineReadError && nextActionGuide.state == .readyToDrink && nextActionGuide.currentIntakeML == 0
    }

    var nextActionHeadline: String {
        if isComebackCardVisible {
            return L10n.tr("drinkWaterComebackHeadline")
        }

        switch nextActionGuide.state {
        case .readyToDrink:
            return isFirstRecordGuideActive
                ? L10n.tr("drinkWaterNextActionFirstRecordHeadline")
                : L10n.tr("drinkWaterNextActionReadyHeadline")
        case .approachingRoutine:
            guard let nextRoutine = nextActionGuide.nextRoutine else {
                return L10n.tr("drinkWaterNextActionReadyHeadline")
            }

            return L10n.tr(
                "drinkWaterNextActionApproachingRoutineHeadlineFormat",
                relativeTimeText(for: nextRoutine.minutesUntil)
            )
        case .goalReached:
            return L10n.tr("drinkWaterNextActionGoalReachedHeadline")
        case .needsGoal:
            return L10n.tr("drinkWaterNextActionNeedsGoalHeadline")
        }
    }

    var nextActionDescription: String {
        if isComebackCardVisible {
            return L10n.tr("drinkWaterComebackDescriptionFormat", L10n.tr("drinkWaterButtonTitle"))
        }

        switch nextActionGuide.state {
        case .goalReached:
            return L10n.tr("drinkWaterNextActionGoalReachedDescription")
        case .needsGoal:
            return L10n.tr("drinkWaterNextActionNeedsGoalDescription")
        case .readyToDrink, .approachingRoutine:
            if isFirstRecordGuideActive {
                return L10n.tr(
                    "drinkWaterNextActionFirstRecordDescriptionFormat",
                    L10n.tr("drinkWaterButtonTitle"),
                    L10n.tr("commonMilliliterFormat", HydrationServing.defaultGlassVolumeML)
                )
            }

            let remainingText = L10n.tr("commonMilliliterFormat", nextActionGuide.remainingML)

            if let nextRoutine = nextActionGuide.nextRoutine {
                return L10n.tr(
                    "drinkWaterNextActionRoutineDescriptionFormat",
                    nextRoutine.timeText,
                    relativeTimeText(for: nextRoutine.minutesUntil),
                    remainingText,
                    nextActionGuide.remainingGlassCount
                )
            }

            return L10n.tr(
                "drinkWaterNextActionRemainingDescriptionFormat",
                remainingText,
                nextActionGuide.remainingGlassCount
            )
        }
    }

    public init(
        waterUseCase: DrinkWaterUseCase,
        userPreferencesUseCase: UserPreferencesUseCase,
        nextActionGuideUseCase: HydrationNextActionGuideUseCase,
        widgetTimelineReloader: any WidgetTimelineReloading,
        analyticsUseCase: AnalyticsUseCase = NoOpAnalyticsUseCase(),
        appReviewRequestUseCase: AppReviewRequestUseCase = NoOpAppReviewRequestUseCase(),
        appInfoProvider: any AppInfoProviding = StaticAppInfoProvider(
            appVersion: "-",
            appBuildNumber: "-"
        ),
        progressUseCase: HydrationProgressUseCase? = nil,
        comebackRepository: HydrationComebackRepository? = nil,
        comebackMode: HydrationComebackMode = .disabled,
        calendar: Calendar = .current,
        nowProvider: @escaping @Sendable () -> Date = { .now }
    ) {
        self.waterUseCase = waterUseCase
        self.userPreferencesUseCase = userPreferencesUseCase
        self.nextActionGuideUseCase = nextActionGuideUseCase
        self.progressUseCase = progressUseCase
        self.comebackRepository = comebackRepository
        self.comebackMode = comebackMode
        self.widgetTimelineReloader = widgetTimelineReloader
        self.analyticsUseCase = analyticsUseCase
        self.appReviewRequestUseCase = appReviewRequestUseCase
        self.appInfoProvider = appInfoProvider
        self.calendar = calendar
        self.nowProvider = nowProvider
        let initialWaterIntakeML = 0.0
        let initialDailyLimit = userPreferencesUseCase.getDailyWaterLimit()

        self.currentWaterIntakeML = initialWaterIntakeML
        self.mainIcon = userPreferencesUseCase.getMainIcon()
        self.currentDailyLimit = initialDailyLimit
        self.nextActionGuide = HydrationNextActionGuide.make(
            currentIntakeML: initialWaterIntakeML,
            dailyGoalML: initialDailyLimit,
            calendar: calendar
        )
    }

    private func updateMainIcon() {
        let newIcon = userPreferencesUseCase.getMainIcon()
        if mainIcon != newIcon {
            mainIcon = newIcon
        }
    }

    private func updateDailyLimit() {
        let newLimit = userPreferencesUseCase.getDailyWaterLimit()
        if currentDailyLimit != newLimit {
            currentDailyLimit = newLimit
        }
    }

    public func loadInitialState() async {
        await waterUseCase.migrateLegacyDataIfNeeded()
        await refreshState()
    }

    public func prepareComebackIfNeeded() async -> Bool {
        guard comebackMode != .disabled, let progressUseCase, let comebackRepository,
              comebackOpportunityDate == nil, !isRecording else {
            return false
        }

        let referenceDate = nowProvider()
        guard let snapshot = try? await progressUseCase.progressSnapshot(referenceDate: referenceDate, calendar: calendar),
              let currentIntake = try? await waterUseCase.currentWaterIntakeML else {
            return false
        }
        guard !Task.isCancelled, !isRecording, comebackOpportunityDate == nil,
              calendar.isDate(referenceDate, inSameDayAs: nowProvider()),
              currentIntake == 0, snapshot.dailyGoalML >= Double(HydrationServing.defaultGlassVolumeML),
              snapshot.comebackGapDays(referenceDate: referenceDate, calendar: calendar) != nil,
              let recentRecordDate = snapshot.recentRecordDate,
              (comebackRepository.fetchLastHandledDate() ?? .distantPast) < recentRecordDate else {
            return false
        }

        currentWaterIntakeML = currentIntake
        updateDailyLimit()
        comebackOpportunityDate = referenceDate
        return true
    }

    func trackComebackPresentation() {
        guard let comebackOpportunityDate, !hasTrackedComebackPresentation else {
            return
        }
        guard calendar.isDate(comebackOpportunityDate, inSameDayAs: nowProvider()),
              currentWaterIntakeML == 0, !isRecording else {
            endComebackPresentation()
            return
        }

        comebackRepository?.saveLastHandledDate(comebackOpportunityDate)
        hasTrackedComebackPresentation = true
        trackComebackEvent("hydration_comeback_eligible")
        if isComebackCardVisible {
            trackComebackEvent("hydration_comeback_viewed")
        }
    }

    public func endComebackPresentation() {
        comebackOpportunityDate = nil
        hasTrackedComebackPresentation = false
    }

    func dismissComeback() {
        trackComebackPresentation()
        if isComebackCardVisible && hasTrackedComebackPresentation {
            trackComebackEvent("hydration_comeback_dismissed")
        }
        endComebackPresentation()
    }

    private func trackComebackEvent(_ name: String, status: String? = nil) {
        var parameters: [String: AnalyticsParameterValue] = [
            "source": .string("drink_water_main"),
            "context": .string("comeback_\(comebackMode.rawValue)")
        ]
        if let status {
            parameters["status"] = .string(status)
        }
        analyticsUseCase.track(ProductAnalyticsEvent(name: name, parameters: parameters))
    }

    @discardableResult
    func drinkWater() async -> Bool {
        guard !isRecording else {
            return false
        }
        // A button interaction also confirms exposure if the view task has not run yet.
        trackComebackPresentation()
        let isComebackAttempt = isComebackCardVisible && hasTrackedComebackPresentation
        if isComebackAttempt {
            trackComebackEvent("hydration_comeback_cta_tapped")
        }
        let didRecord = await recordWater(
            volumeML: HydrationServing.defaultGlassVolumeML,
            servingType: "default_glass",
            preset: nil
        )
        if isComebackAttempt {
            trackComebackEvent("hydration_comeback_record_result", status: didRecord ? "success" : "failed")
        }
        return didRecord
    }

    @discardableResult
    func recordWater(volumeML: Int) async -> Bool {
        await recordWater(
            volumeML: volumeML,
            servingType: inferredServingType(for: volumeML),
            preset: presetID(for: volumeML)
        )
    }

    @discardableResult
    func recordPresetWater(volumeML: Int) async -> Bool {
        await recordWater(
            volumeML: volumeML,
            servingType: "preset",
            preset: presetID(for: volumeML)
        )
    }

    @discardableResult
    private func recordWater(
        volumeML: Int,
        servingType: String,
        preset: String?
    ) async -> Bool {
        guard !isRecording, !isRefreshing, volumeML > 0 else {
            return false
        }

        recordSuccessFeedbackMessage = nil
        cancelPendingAppReviewRequest()

        isRecording = true
        defer {
            isRecording = false
        }

        do {
            let referenceDate = nowProvider()
            let intake = try await waterUseCase.waterIntakeForLogging()
            guard calendar.isDate(referenceDate, inSameDayAs: nowProvider()) else {
                hasReadError = true
                return false
            }
            currentWaterIntakeML = intake
            lastLoadedDate = referenceDate
            hasReadError = false
            updateDailyLimit()
        } catch {
            hasReadError = true
            endComebackPresentation()
            return false
        }
        guard isRecordable(volumeML: volumeML) else { return false }
        let previousIntakeML = currentWaterIntakeML
        let writeResult = await waterUseCase.drinkWater(volumeML: volumeML)
        guard writeResult.isSuccess else {
            recordFailureAlert = makeRecordFailureAlert(
                reason: writeResult.failureReason ?? .systemError
            )
            trackWaterLogFailed(
                volumeML: volumeML,
                servingType: servingType,
                failureReason: writeResult.analyticsFailureReason,
                dailyGoalML: Int(dailyLimit.rounded())
            )
            return false
        }

        recordFailureAlert = nil
        recentRecordUndo = nil
        pendingUndoDate = nowProvider()
        await reloadState()
        recordSuccessFeedbackMessage = L10n.tr("drinkWaterRecordSuccessFeedbackTitle")
        widgetTimelineReloader.reloadAllTimelines()
        trackWaterLogged(
            volumeML: volumeML,
            servingType: servingType,
            preset: preset
        )
        if !hasReadError {
            await prepareAppReviewRequest(
                previousIntakeML: previousIntakeML,
                currentIntakeML: currentWaterIntakeML
            )
        }
        return true
    }

    func isRecordable(volumeML: Int) -> Bool {
        guard volumeML > 0, !hasReadError else {
            return false
        }

        let nextIntake = currentWaterIntakeML + Double(volumeML)
        return nextIntake.rounded() <= dailyLimit.rounded()
    }

    func customAmountValidation(for text: String) -> CustomHydrationAmountValidation {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedText.isEmpty else {
            return .empty
        }

        guard let volumeML = Int(trimmedText), volumeML > 0 else {
            return .invalid
        }

        guard isRecordable(volumeML: volumeML) else {
            return .overLimit(remainingML: remainingRecordableVolumeML)
        }

        return .valid(volumeML: volumeML)
    }

    func canRecordCustomAmount(_ text: String) -> Bool {
        if case .valid = customAmountValidation(for: text) {
            return true
        }

        return false
    }

    func customAmountErrorMessage(for text: String) -> String? {
        if hasReadError { return L10n.tr("hydrationReadFailureDescription") }
        switch customAmountValidation(for: text) {
        case .empty, .valid:
            return nil
        case .invalid:
            return L10n.tr("drinkWaterCustomAmountInvalidDescription")
        case .overLimit(remainingML: let remainingML):
            return L10n.tr("drinkWaterCustomAmountOverLimitDescriptionFormat", remainingML)
        }
    }

    @discardableResult
    func recordCustomAmount(_ text: String) async -> Bool {
        guard case .valid(volumeML: let volumeML) = customAmountValidation(for: text) else {
            return false
        }

        return await recordWater(
            volumeML: volumeML,
            servingType: "custom",
            preset: nil
        )
    }

    func reset() async {
        guard !isRecording, !isRefreshing else { return }
        isRecording = true
        defer { isRecording = false }
        cancelPendingAppReviewRequest()
        let writeResult = await waterUseCase.reset()
        guard writeResult.isSuccess else {
            recordFailureAlert = makeResetFailureAlert(
                reason: writeResult.failureReason ?? .systemError
            )
            return
        }

        recordFailureAlert = nil
        recentRecordUndo = nil
        pendingUndoDate = nil
        undoErrorMessage = nil
        recordSuccessFeedbackMessage = nil
        await reloadState()
        widgetTimelineReloader.reloadAllTimelines()
    }

    @discardableResult
    func undoRecentRecord() async -> Bool {
        guard !isRecording, !isRefreshing else { return false }
        isRecording = true
        defer { isRecording = false }
        cancelPendingAppReviewRequest()
        guard let recentRecordUndo else {
            return false
        }

        let didDelete = await waterUseCase.deleteHydrationEvent(id: recentRecordUndo.id)
        guard didDelete else {
            undoErrorMessage = L10n.tr("drinkWaterUndoRecordFailureDescription")
            return false
        }

        self.recentRecordUndo = nil
        pendingUndoDate = nil
        undoErrorMessage = nil
        recordSuccessFeedbackMessage = nil
        await reloadState()
        widgetTimelineReloader.reloadAllTimelines()
        return true
    }

    func clearUndoErrorMessage() {
        undoErrorMessage = nil
    }

    func clearRecordFailureAlert() {
        recordFailureAlert = nil
    }

    func clearRecordSuccessFeedback() {
        recordSuccessFeedbackMessage = nil
    }

    func consumePendingAppReviewRequest(id: UUID) -> Bool {
        guard pendingAppReviewRequestID == id else {
            return false
        }

        pendingAppReviewRequestID = nil
        appReviewRequestUseCase.recordRequestAttempt(
            marketingVersion: appInfoProvider.appVersion,
            referenceDate: nowProvider(),
            calendar: calendar
        )
        analyticsUseCase.track(
            .appReviewRequestAttempted(
                source: "drink_water_main",
                context: "sustained_goal_achievement"
            )
        )
        return true
    }

    func cancelPendingAppReviewRequest(id: UUID? = nil) {
        guard id == nil || pendingAppReviewRequestID == id else {
            return
        }

        pendingAppReviewRequestID = nil
    }

    public func refreshState() async {
        guard !isRecording, !isRefreshing else { return }
        await reloadState()
    }

    private func reloadState() async {
        isRefreshing = true
        defer { isRefreshing = false }
        let referenceDate = nowProvider()
        updateMainIcon()
        updateDailyLimit()
        if !hasCurrentIntake { recentRecordUndo = nil }
        do {
            let intake = try await waterUseCase.currentWaterIntakeML
            let guide: HydrationNextActionGuide?
            do {
                guide = try await nextActionGuideUseCase.guide(referenceDate: referenceDate, calendar: calendar)
            } catch is RoutineStorageError {
                // 루틴 안내를 읽지 못해도 HealthKit 기록은 계속 사용할 수 있다.
                guide = nil
            }
            let shouldRefreshUndo = pendingUndoDate.map { calendar.isDate($0, inSameDayAs: referenceDate) } ?? false
            let events = shouldRefreshUndo ? try await waterUseCase.hydrationEvents(on: referenceDate) : []
            guard !Task.isCancelled else { return }
            guard calendar.isDate(referenceDate, inSameDayAs: nowProvider()) else {
                hasReadError = true
                return
            }
            currentWaterIntakeML = intake
            hasRoutineReadError = guide == nil
            if let guide { nextActionGuide = guide }
            if shouldRefreshUndo { updateRecentRecordUndo(events: events) }
            pendingUndoDate = nil
            lastLoadedDate = referenceDate
            hasReadError = false
            if currentWaterIntakeML > 0 { endComebackPresentation() }
        } catch {
            hasReadError = true
            cancelPendingAppReviewRequest()
            endComebackPresentation()
        }
    }

    private var remainingRecordableVolumeML: Int {
        max(Int(dailyLimit.rounded() - currentWaterIntakeML.rounded()), 0)
    }

    private func updateRecentRecordUndo(events: [HydrationEvent]) {
        let latestOwnedEvent = events
            .filter(\.isOwnedByCurrentApp)
            .max { lhs, rhs in lhs.consumedAt < rhs.consumedAt }

        guard let latestOwnedEvent else {
            recentRecordUndo = nil
            return
        }

        recentRecordUndo = RecentHydrationRecordUndoModel(
            id: latestOwnedEvent.id,
            title: L10n.tr("drinkWaterUndoRecordTitle"),
            description: L10n.tr(
                "drinkWaterUndoRecordDescriptionFormat",
                volumeText(latestOwnedEvent.volumeML),
                latestOwnedEvent.consumedAt.formatted(.dateTime.hour().minute())
            ),
            actionTitle: L10n.tr("drinkWaterUndoRecordActionTitle")
        )
    }

    private func prepareAppReviewRequest(
        previousIntakeML: Double,
        currentIntakeML: Double
    ) async {
        guard previousIntakeML.rounded() < dailyLimit.rounded(),
              currentIntakeML.rounded() >= dailyLimit.rounded(),
              pendingAppReviewRequestID == nil else {
            return
        }

        let shouldRequest = await appReviewRequestUseCase
            .shouldRequestAfterSuccessfulHydrationRecord(
                previousIntakeML: previousIntakeML,
                currentIntakeML: currentIntakeML,
                marketingVersion: appInfoProvider.appVersion,
                referenceDate: nowProvider(),
                calendar: calendar
            )

        if shouldRequest,
           currentWaterIntakeML.rounded() == currentIntakeML.rounded(),
           isLimitReached,
           recordFailureAlert == nil {
            pendingAppReviewRequestID = UUID()
        }
    }

    private func servingTitle(for preset: HydrationServingPreset) -> String {
        switch preset {
        case .bottle:
            return L10n.tr("drinkWaterPresetBottleTitle")
        case .tumbler:
            return L10n.tr("drinkWaterPresetTumblerTitle")
        }
    }

    private func trackWaterLogged(
        volumeML: Int,
        servingType: String,
        preset: String?
    ) {
        analyticsUseCase.track(
            .waterLogged(
                source: "drink_water_main",
                servingType: servingType,
                volumeML: volumeML,
                dailyGoalML: Int(dailyLimit.rounded())
            )
        )

        guard let preset else {
            return
        }

        analyticsUseCase.track(
            .waterPresetLogged(
                source: "drink_water_main",
                preset: preset,
                volumeML: volumeML
            )
        )
    }

    private func trackWaterLogFailed(
        volumeML: Int,
        servingType: String,
        failureReason: String,
        dailyGoalML: Int
    ) {
        analyticsUseCase.track(
            .waterLogFailed(
                source: "drink_water_main",
                servingType: servingType,
                failureReason: failureReason,
                volumeML: volumeML,
                dailyGoalML: dailyGoalML
            )
        )
    }

    private func makeRecordFailureAlert(
        reason: HydrationWriteFailureReason
    ) -> HydrationRecordFailureAlertModel {
        HydrationRecordFailureAlertModel(
            title: L10n.tr("drinkWaterRecordFailureTitle"),
            message: recordFailureMessage(for: reason),
            showsOpenSettingsAction: reason == .permissionDenied
        )
    }

    private func makeResetFailureAlert(
        reason: HydrationWriteFailureReason
    ) -> HydrationRecordFailureAlertModel {
        HydrationRecordFailureAlertModel(
            title: L10n.tr("drinkWaterResetFailureTitle"),
            message: resetFailureMessage(for: reason),
            showsOpenSettingsAction: reason == .permissionDenied
        )
    }

    private func recordFailureMessage(
        for reason: HydrationWriteFailureReason
    ) -> String {
        switch reason {
        case .permissionDenied:
            return L10n.tr("drinkWaterRecordPermissionFailureDescription")
        case .invalidObjectType, .systemError:
            return L10n.tr("drinkWaterRecordFailureDescription")
        }
    }

    private func resetFailureMessage(
        for reason: HydrationWriteFailureReason
    ) -> String {
        switch reason {
        case .permissionDenied:
            return L10n.tr("drinkWaterResetPermissionFailureDescription")
        case .invalidObjectType, .systemError:
            return L10n.tr("drinkWaterResetFailureDescription")
        }
    }

    private func inferredServingType(for volumeML: Int) -> String {
        if volumeML == HydrationServing.defaultGlassVolumeML {
            return "default_glass"
        }

        if presetID(for: volumeML) != nil {
            return "preset"
        }

        return "custom"
    }

    private func presetID(for volumeML: Int) -> String? {
        HydrationServingPreset.allCases
            .first { $0.volumeML == volumeML }?
            .rawValue
    }

    private func relativeTimeText(for minutes: Int) -> String {
        if minutes < 60 {
            return L10n.tr("drinkWaterNextActionMinutesFormat", minutes)
        }

        let hours = minutes / 60
        let remainingMinutes = minutes % 60

        guard remainingMinutes > 0 else {
            return L10n.tr("drinkWaterNextActionHoursFormat", hours)
        }

        return L10n.tr("drinkWaterNextActionHoursMinutesFormat", hours, remainingMinutes)
    }

    private func volumeText(_ volumeML: Int) -> String {
        L10n.tr("commonMilliliterFormat", volumeML)
    }
}

private extension HydrationWriteResult {
    var analyticsFailureReason: String {
        switch failureReason ?? .systemError {
        case .permissionDenied:
            return "healthkit_permission_required"
        case .invalidObjectType, .systemError:
            return "healthkit_write_failed"
        }
    }
}
