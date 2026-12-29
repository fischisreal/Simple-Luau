local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local PathfindingService = game:GetService("PathfindingService")
local Workspace = game:GetService("Workspace")

local localPlayer = Players.LocalPlayer

local environment = _G

if type(getgenv) == "function" then
    local ok, result = pcall(getgenv)
    if ok and type(result) == "table" then
        environment = result
    end
end

for _, name in ipairs({"SaitamaAIv29_11_19", "SaitamaAIv29_11_18", "SaitamaAIv29_11_17", "SaitamaAIv29_11_16", "SaitamaAIv29_11_15", "SaitamaAIv29_11_14", "SaitamaAIv29_11_13", "SaitamaAIv29_11_12", "SaitamaAIv29_11_11", "SaitamaAIv29_11_10", "SaitamaAIv29_11_9", "SaitamaAIv29_11_8", "SaitamaAIv29_11_7", "SaitamaAIv29_11_6", "SaitamaAIv29_11_5", "SaitamaAIv29_11_4", "SaitamaAIv29_11_3", "SaitamaAIv29_11_2", "SaitamaAIv29_11_1", "SaitamaAIv29_11_0", "SaitamaAIv29_10_24", "SaitamaAIv29_10_22", "SaitamaAIv29_10_21", "SaitamaAIv29_10_20", "SaitamaAIv29_10_17", "SaitamaAIv29_10_15", "SaitamaAIv29_10_14", "SaitamaAIv29_10_12", "SaitamaAIv29_10_11", "SaitamaAIv29_10_10", "SaitamaAIv29_10_9", "SaitamaAIv29_10_7", "SaitamaAIv29_10_4", "SaitamaAIv29_10_3", "SaitamaAIv29_10_2", "SaitamaAIv29_10_1", "SaitamaAIv29_10_0", "SaitamaAIv29_9_9", "SaitamaAIv29_9_6", "SaitamaAIv29_9_5", "SaitamaAIv29_9_4", "SaitamaAIv29_9_3", "SaitamaAIv29_9_2", "SaitamaAIv29_9", "SaitamaAIv29_8", "SaitamaAIv29_7", "SaitamaAIv29_6", "SaitamaAIv29_5", "SaitamaAIv29_4", "SaitamaAIv29_1", "SaitamaAIv29", "SaitamaAIv28", "SaitamaAIv27", "SaitamaAIv26", "SaitamaAIv25_2", "SaitamaAIv25_1", "SaitamaAIv20", "SaitamaAIv21", "SaitamaAIv22", "SaitamaAIv22_1", "SaitamaAIv23", "SaitamaAIv23_1", "SaitamaAIv24", "SaitamaAIv24_1", "SaitamaAIv24_2", "SaitamaAIv24_3", "SaitamaAIv24_4", "SaitamaAIv24_5", "SaitamaAIv25"}) do
    local previous = environment[name]
    if type(previous) == "table" and type(previous.Destroy) == "function" then
        pcall(previous.Destroy)
    end
end

local animationDetection
local animationModuleVersion = "29.11.6"
local animationModuleUrl = "https://raw.githubusercontent.com/fischisreal/Simple-Luau/main/SimpleLuau/SaitamaAI/AnimationDetection.lua"

do
    local animationModule = environment.SaitamaAIAnimationDetectionModule
    if type(animationModule) ~= "table" or animationModule.Version ~= animationModuleVersion or type(animationModule.new) ~= "function" then
        local moduleScript
        if script and script.Parent then
            moduleScript = script:FindFirstChild("AnimationDetection") or script.Parent:FindFirstChild("AnimationDetection")
        end

        if moduleScript and moduleScript:IsA("ModuleScript") then
            animationModule = require(moduleScript)
        else
            local moduleUrl = type(environment.SaitamaAIAnimationDetectionUrl) == "string"
                and environment.SaitamaAIAnimationDetectionUrl ~= ""
                and environment.SaitamaAIAnimationDetectionUrl
                or animationModuleUrl
            local requestSuccess, moduleSource = pcall(function()
                return game:HttpGet(moduleUrl)
            end)
            if not requestSuccess or type(moduleSource) ~= "string" then
                error("SaitamaAI could not download AnimationDetection.lua. Check the public GitHub file URL and HTTP access.")
            end

            local compiler = loadstring or load
            if type(compiler) ~= "function" then
                error("SaitamaAI needs loadstring support to load AnimationDetection.lua from GitHub.")
            end

            local chunk, compileError = compiler(moduleSource)
            if not chunk then error("AnimationDetection.lua compile failed: " .. tostring(compileError)) end

            local moduleSuccess, moduleResult = pcall(chunk)
            if not moduleSuccess or type(moduleResult) ~= "table" then
                error("AnimationDetection.lua did not return its module table: " .. tostring(moduleResult))
            end
            animationModule = moduleResult
        end

        if type(animationModule) ~= "table" or animationModule.Version ~= animationModuleVersion or type(animationModule.new) ~= "function" then
            error("AnimationDetection.lua version mismatch. Expected " .. animationModuleVersion .. ".")
        end
        environment.SaitamaAIAnimationDetectionModule = animationModule
    end

    animationDetection = animationModule.new()
end

local config = {
    providedRunId = 7815618175,
    ollamaEnabled = true,
    ollamaUrl = "http://127.0.0.1:11434/api/chat",
    ollamaModel = "gemma3:1b",
    ollamaUpdateInterval = 3.5,
    ollamaDecisionLifetime = 5.5,
    ollamaActionCooldown = 1.65,
    webhookUrl = type(environment.SaitamaAIWebhookUrl) == "string" and environment.SaitamaAIWebhookUrl or (function()
        if type(readfile) ~= "function" then return "" end
        local ok, saved = pcall(readfile, "SaitamaAI_DiscordWebhook.txt")
        return ok and type(saved) == "string" and saved or ""
    end)(),
    webhookFile = "SaitamaAI_DiscordWebhook.txt",
    webhookEnabled = false,
    webhookLossReportsOnly = true,
    webhookFlushInterval = 3,

    saveFile = "SaitamaAIv29_LossAnalysis_learned_combos.json",
    behaviorSaveFile = "SaitamaAIv29_SaitamaBehaviorProfiles.json",
    behaviorLearningMinimumDamagePercent = 0.13,
    behaviorAutoUseMinimumDamagePercent = 0.13,
    damageThreatSaveFile = "DamageThreatAnimations.json",
    githubTokenFile = "SaitamaAI_GitHubToken.txt",
    githubOwner = "fischisreal",
    githubRepository = "Simple-Luau",
    githubBranch = "main",
    githubDataFolder = "SimpleLuau/SaitamaAI/Data",
    githubPermissionProbe = "SimpleLuau/SaitamaAI/MainBrain.lua",
    githubSyncDebounce = 3,
    githubSyncMinimumInterval = 30,
    githubSyncIdleRetry = 3,
    githubCombatQuietPeriod = 8,
    githubSyncRetryDelay = 30,
    githubSyncStateFile = "SaitamaAI_GitHubSyncState.json",
    legacyFiles = {
        "SaitamaAIv27_AdaptiveLab_learned_combos.json",
        "SaitamaAIv26_ComboLab_learned_combos.json",
        "SaitamaAIv25_AdaptiveLearning_learned_combos.json",
        "SaitamaAIv25_2_ComboRules_learned_combos.json",
        "SaitamaAIv24_5_AutoHitFeedback_learned_combos.json",
        "SaitamaAIv24_4_UppercutDownslam_learned_combos.json",
        "SaitamaAIv24_3_UppercutDownslam_learned_combos.json",
        "SaitamaAIv24_TacticalCombat_learned_combos.json",
        "SaitamaAIv23_NPCTraining_learned_combos.json",
        "SaitamaAIv23_learned_combos.json",
        "SaitamaAIv22_1_learned_combos.json",
        "SaitamaAIv22_learned_combos.json",
        "SaitamaAIv21_learned_combos.json",
        "SaitamaAIv20_learned_combos.json",
        "SaitamaAIv19_learned_combos.json",
    },

    autoStart = true,
    cameraLockDefault = true,
    autoBlock = true,
    autoBlockMode = "STRICT",
    respectPlayerMovement = true,
    manualMovementGrace = 0.45,
    manualCameraGrace = 0.85,
    gamepadMoveDeadzone = 0.16,
    includeNPCs = false,
    comboLabEnabled = false,
    comboLabNpcOnly = true,
    comboLabGenerateInterval = 5,
    comboLabSeedOnStartup = 10,
    comboLabMinimumUntested = 4,
    playerDamagePenalty = 5,
    playerDamagePenaltyWindow = 0.60,
    lossWallCheckDistance = 4.5,
    wallComboEnabled = true,
    wallComboMinRange = 4.25,
    wallComboMaxRange = 9.25,
    wallComboSurfaceDistance = 7.5,
    wallComboScanInterval = 0.16,
    wallComboDashDelay = 0.20,
    wallComboCooldown = 5.8,
    trashCanEnabled = true,
    trashCanSearchRadius = 16,
    trashCanSetupRange = 14,
    trashCanStandOff = 4.8,
    trashCanSetupInterval = 0.42,
    trashCanPickupRange = 6.2,
    trashCanPickupTargetMinimumDistance = 11.5,
    trashCanThrowMaximumRange = 30,
    trashCanThrowHealthPercent = 0.42,
    trashCanPickupCooldown = 5,
    trashCanThrowCooldown = 2.2,
    observedSequenceRetireAttempts = 5,
    observedSequenceRetireDuration = 120,
    learnedComboRetireDuration = 120,
    criticalHealthPercent = 0.18,
    lowHealthThreatPercent = 0.35,
    lowHealthRetreatRange = 9.5,
    lowHealthRetreatCooldown = 1.25,
    lowHealthRetreatDistance = 7,
    finishHealthPercent = 0.22,
    finishMinimumOwnHealth = 0.30,
    lossRecentMissWindow = 1.15,
    lossRecentAttackWindow = 0.75,
    lossEventRetention = 120,
    uiUpdateInterval = 0.16,
    autoRun = false,
    sprintTapDuration = 0.075,
    sprintTapGap = 0.085,
    autoRunStopDistance = 7.2,
    aggressionLevel = 0.72,
    personalityMode = "COMPETITIVE",
    combatPersonality = "COMPETITIVE",
    baitingEnabled = true,
    baitInterval = 4.5,
    baitMinimumAttackFrequency = 0.78,
    baitRange = 8.5,
    aggressiveEngageBonus = 3.0,
    autoUltimate = true,
    ultimateKey = "G",
    ultimateMinimumCharge = 99,
    ultimateRange = 24,
    ultimateRetryDelay = 10,
    ultimateScanInterval = 0.50,
    m1FollowupGap = 0.16,
    skillFollowupGap = 0.16,
    comboSkillFollowupMax = 0.28,
    comboSkillFollowupConfirmed = 0.07,
    m1MinimumInterval = 0.18,
    m1FallbackInterval = 0.23,
    stunComboGap = 0.035,
    stunChainWindow = 0.72,
    guardRecoveryWindow = 0.72,
    guardBreakHoldThreshold = 0.62,
    counterScanInterval = 0.075,
    counterMaxDuration = 10,
    counterRetreatDistance = 5.5,
    counterRetreatInterval = 0.45,
    deathCounterRunInterval = 0.20,
    deathCounterEscapeDashRange = 13,
    deathCounterBaitDuration = 1.25,
    deathCounterBaitIdealRange = 6.5,
    deathCounterBaitMaxRange = 10.5,
    deathCounterResolvedLock = 0.48,
    preysPerilPunishDelay = 0.85,
    preysPerilPunishWindow = 2.75,
    enemyMoveMinimumCooldown = 10,
    enemyEvasiveMemory = 30,
    specialMoveResponseWindow = 0.85,
    m1PreferredDistance = 0.5,
    m1CloseTolerance = 1.05,
    m1CloseApproachWindow = 0.42,
    m1FinisherFollowupWindow = 0.65,
    m1ThirdHitExtensionWait = 0.09,
    m1ThirdHitExtensionHitGrace = 0.72,
    dashHitComboFollowupWindow = 2.25,
    blockM1MaxHold = 1.05,
    blockM1ThirdHitDuration = 0.18,
    blockM1PostReleaseWindow = 0.55,
    saitamaUltimateFallbackDuration = 45,
    recentHitStunGrace = 0.36,
    comboCommitGrace = 0.92,
    comboContinuationGrace = 0.88,
    comboChainDuration = 7.0,
    comboChainRecentHitGrace = 1.10,
    comboChainMaxSequences = 8,
    stunCacheInterval = 0.10,
    dashEvasiveCooldown = 30,
    dashEvasiveInputDuration = 0.18,
    sideDashInputDuration = 0.22,
    dashEvasiveThreatRange = 18,
    attackImpactDefaultFraction = 0.52,
    attackCueStaleWindow = 0.24,
    attackProfileAlpha = 0.22,
    blockLeadDefault = 0.13,
    blockLeadMin = 0.06,
    blockLeadMax = 0.28,
    strategyUpdateInterval = 0.14,
    dodgeSideRange = 7,
    dodgeMinClearance = 4.0,
    teamThreatRange = 26,
    teamScanInterval = 0.20,
    teamDodgePressure = 1.15,
    teamDodgeMinimumCount = 2,
    dodgePredictionTime = 0.28,
    dodgeTravelDistance = 5.0,
    dodgeFloorDropLimit = 5.5,
    comboLabMaxGenerated = 24,
    comboLabSequenceGap = 0.16,
    comboLabMaxSkillWait = 0.35,
    npcScanInterval = 2,
    npcTrainingSaveInterval = 20,
    aiUpdateInterval = 1 / 30,
    trackingInterval = 1 / 30,
    trackingSmoothing = 0.11,
    cameraTrackSpeed = 30,
    dashCameraTrackSpeed = 52,
    dashCameraLeadTime = 0.035,
    dashAimLeadDefault = 0.035,
    dashAimLeadMin = 0.01,
    dashAimLeadMax = 0.15,
    attackAimLeadTime = 0.018,
    dashAimCalibrationDistance = 4.5,
    dashCameraFocusDuration = 0.52,
    guardFlankCameraPause = 0.72,
    surpriseFlankCooldown = 5.5,
    comboChaseSideDashMinRange = 7.5,
    comboChaseSideDashMaxRange = 24,
    comboChaseSideDashLateralSpeed = 3.4,
    trackingVelocityLimit = 65,
    trackingAccelerationLimit = 95,
    trackingMaxLeadDistance = 7,
    trackingPredictionMin = 0.08,
    trackingPredictionMax = 0.36,
    trackingSwitchDistanceMargin = 16,
    trackingSwitchDistanceRatio = 1.4,
    trackingProfileAlpha = 0.075,
    adaptiveStateScoreWeight = 0.22,
    m1ReadyTimeout = 0.9,
    m1ReadyPollInterval = 0.01,
    visibilityCacheTime = 0.12,
    victimStateCacheTime = 0.24,

    maxSearch = 1200,
    maxChaseDistance = 1200,
    engageDistance = 8.5,
    attackRange = 8.5,
    maxComboDistance = 160,
    chaseStopDistance = 4.2,
    pursuitLeadTime = 0.22,
    maxPursuitLead = 5.5,
    directMoveInterval = 0.18,
    directMoveRefreshInterval = 0.38,
    directMoveGoalThreshold = 1.15,
    combatFootworkInterval = 0.16,
    combatFootworkAngle = 0.46,
    combatFootworkSwitchInterval = 1.05,
    combatFootworkRadius = 2.0,
    minimumM1BeforeComboSkill = 2,
    manualComboCaptureGap = 1.35,
    busyWatchdogTimeout = 14,
    guardFlankMinimumRange = 3.2,
    guardFlankMaximumRange = 18,
    guardFlankSideDistance = 5.2,
    guardFlankRearDistance = 2.5,
    guardFlankRearArcDot = 0.16,
    guardFlankRouteTimeout = 3.2,
    guardFlankMoveInterval = 0.12,
    comboFootworkRadius = 1.25,

    dashMin = 10,
    dashMax = 55,
    dashCooldown = 1.75,
    dashHitStunCheckWindow = 0.95,
    dashHitMinimumDamage = 0.1,
    dashHitStunGrace = 0.82,
    dashHitComboRange = 14,
    maxRecordDuration = 25,
    maxRecordEvents = 400,

    m1DuplicateWindow = 0.08,
    skillDuplicateWindow = 0.30,
    dashDuplicateWindow = 1.5,
    allowSideDashes = true,
    autoUseAvailableSkills = true,
    skillDefaultMaxRanges = {
        [1] = 18,
        [2] = 7.5,
        [3] = 18,
        [4] = 18,
    },
    skillMaxRanges = {
        [2] = 7.5,
    },
    skillUseInterval = 0.46,
    skillRetryDelay = 0.22,
    skillExploration = 0.20,
    skillRangeWaitTime = 0.45,
    groundedComboEnabled = true,
    groundedComboRange = 8.5,

    skillCooldowns = {
        [1] = 20,
        [2] = 15,
        [3] = 10,
        [4] = 20,
    },
    skillFollowupDelays = {
        SAITAMA = {[1] = 0.60, [2] = 1.80, [3] = 0.35, [4] = 0.85},
        HUNTER = {[1] = 0.75, [2] = 0.75, [3] = 0.50},
        CYBORG = {[1] = 1.80, [2] = 0.90, [3] = 0.95, [4] = 0.95},
        SONIC = {[1] = 1.00, [2] = 0.65, [3] = 2.00, [4] = 1.00},
    },

    blockRange = 14,
    blockThreatGrace = 0.16,
    blockMaxHold = 0.52,
    blockRearmDelay = 0.045,
    blockMaxReactRange = 14,
    blockPointBlankRange = 6.2,
    blockMaxCueAge = 0.32,
    blockTimingSlack = 0.14,
    blockMinimumConfidence = 0.62,
    blockBreakerRetry = 0.75,
    predictiveBlockRange = 7.5,
    closingBlockRange = 7.5,
    closingSpeed = 4.5,
    threatBlockThreshold = 0.72,
    recentDamageThreatBoost = 0.18,
    damageThreatMinimumHits = 1,
    damageThreatDodgeRange = 18,
    damageThreatDodgeConfidence = 0.86,
    sideDodgePreferredRange = 15,
    sideDodgePreferenceBonus = 0.12,
    sideDodgeBackPenalty = 0.35,
    pressureSideDashInterval = 5.0,
    pressureSideDashMinRange = 6.5,
    pressureSideDashMaxRange = 13.5,
    pressureSideDashLateralSpeed = 2.3,
    pathTransparentPassThrough = 0.95,
    ultimateMovementSettleTime = 0.70,
    genosJumpCooldown = 1.15,
    missCloseDistance = 4.8,
    missCloseDuration = 1.35,
    emergencyDodgeThreshold = 0.78,
    emergencyDodgeHealth = 0.28,
    emergencyDodgeRange = 10,
    manualOffensePauseOnRetreat = true,

    hitCheckDelay = 0.85,
    skillHitCheckDelay = 0.95,
    statusInterval = 3,
    threatScanInterval = 0.06,
    targetSelectionInterval = 0.18,
    movementInterval = 0.14,
    basicAttackDelay = 0.18,
    basicComboEndDelay = 0.08,
    comboEndCooldown = 0.045,
    rangeWaitTime = 0.6,
    downslamEnabled = true,
    downslamM1Count = 3,
    downslamWaitTimeout = 0.8,
    inputTapTime = 0.075,
    inputMaxHoldTime = 0.07,
    basicFinisher = "AUTO",
    comboPlaybackTimeScale = 0.88,
    comboMaxActionGap = 0.24,
    comboMinM1Gap = 0.16,
    lowHealthPercent = 0.25,
    explorationChance = 0.18,
    explorationUcb = 0.62,
    comboChoiceVariation = 0.82,
    comboChoiceWindow = 0.42,
    comboRepeatWindow = 38,
    comboRepeatPenalty = 0.36,
    contextPrior = 2,
    adaptiveTimingStep = 0.025,
    adaptiveTimingMin = 0.70,
    adaptiveTimingMax = 1.15,
    comboEvolutionInterval = 4,
    comboEvolutionCooldown = 10,
    maxGeneratedCombos = 18,
    counterWindow = 0.9,
    defenseEvaluationWindow = 0.55,

    pathRecomputeInterval = 0.70,
    pathTargetMoveThreshold = 4.5,
    pathWaypointReachDistance = 2.8,
    pathAgentRadius = 1.6,
    pathAgentHeight = 5,
    pathAgentJumpHeight = 9,
    pathAgentCanJump = true,
    pathAgentMaxSlope = 48,
    pathJumpCooldown = 1.20,
    pathJumpRetryCooldown = 1.85,
    directObstacleJumpDistance = 4,
    stuckCheckInterval = 1.25,
    stuckDistanceThreshold = 0.35,
    noPathRetry = 1.5,
    noPathRetryMax = 6,
    pathFailureLogInterval = 8,
    pathFailureGoalResetDistance = 10,
}

local keyCodes = {
    W = 0x57,
    A = 0x41,
    S = 0x53,
    D = 0x44,
    F = 0x46,
    Q = 0x51,
    Space = 0x20,
    One = 0x31,
    Two = 0x32,
    Three = 0x33,
    Four = 0x34,
    G = 0x47,
}

local movementKeys = {
    W = true,
    A = true,
    S = true,
    D = true,
}

local skillSlots = {
    One = 1,
    Two = 2,
    Three = 3,
    Four = 4,
}

local state = {
    enabled = config.autoStart,
    destroyed = false,
    githubToken = nil,
    githubSyncBusy = false,
    githubBuildingDocuments = false,
    githubSyncScheduled = false,
    githubSyncDirty = false,
    githubSyncGeneration = 0,
    githubSyncManualRequested = false,
    githubSyncRetryAt = 0,
    githubSyncDetail = "No queued changes",
    githubLastSyncAt = 0,
    githubUploadedContents = {},
    githubContentFingerprints = {},
    githubFingerprintLoaded = false,
    githubSyncStatus = "Saved",
    githubLastSyncText = "Never",
    githubStatusLabel = nil,
    webhookButton = nil,
    webhookSettingsFrame = nil,
    webhookStatusLabel = nil,
    githubSyncButton = nil,
    githubSettingsFrame = nil,
    recording = false,
    cameraLock = config.cameraLockDefault,

    target = nil,
    cachedTarget = nil,
    nextTargetScanAt = 0,
    lockedTarget = nil,
    aggroTarget = nil,
    targetStateCacheTarget = nil,
    targetStateCacheCharacter = nil,
    targetStateCacheUntil = 0,
    targetStateCacheValue = "standing",
    lastM1InputAt = -math.huge,
    comboTarget = nil,
    npcTargets = {},
    npcTargetingBeforeLab = false,
    lastNPCScan = 0,
    lastNPCCount = -1,
    lastNPCTrainingSave = 0,
    busy = false,
    busySince = nil,
    m1CloseTarget = nil,
    approaching = false,
    blockHeld = false,
    blockToken = 0,
    blockUntil = 0,
    blockStartedAt = 0,
    blockAttackKey = nil,
    blockM1Target = nil,
    blockM1ThirdSeen = false,
    blockM1ThirdAt = 0,
    blockM1LastStage = 0,
    blockM1ReleasedTarget = nil,
    blockM1ReleasedUntil = 0,
    lastBlockedAttackKey = nil,
    lastBlockReleasedAt = 0,
    lastBlockReason = "not evaluated",
    aiAccumulator = 0,
    trackingAccumulator = 0,
    targetTracking = nil,
    opponentProfiles = {},
    targetAttackInfo = nil,
    targetDodging = false,
    targetDodgeUntil = 0,
    attackCueUntil = 0,
    counterTarget = nil,
    counterTargetCharacter = nil,
    counterActiveUntil = 0,
    counterScanAt = 0,
    counterWasActive = false,
    counterSignalLatched = false,
    counterSignalPresent = false,
    counterStartedAt = 0,
    counterLockUntil = 0,
    counterRetreatAt = 0,
    counterReason = "none",
    counterType = "NONE",
    preysPerilPunishTarget = nil,
    preysPerilPunishUntil = 0,
    ultimateLastUsedAt = -math.huge,
    ultimateScanAt = 0,
    ultimateCharge = nil,
    ultimateModeActiveUntil = 0,
    lastUltimateObservedCharge = nil,
    ultimateMoveUsedSlots = {},
    deathCounterBaitTarget = nil,
    deathCounterBaitCharacter = nil,
    deathCounterBaitStartedAt = 0,
    deathCounterBaitUntil = 0,
    deathCounterBaitOwnHealth = nil,
    deathCounterBaitTargetHealth = nil,
    deathCounterResolvedTarget = nil,
    deathCounterResolvedUntil = 0,
    enemyMoveCooldowns = {},
    targetSpecialMoveInfo = nil,
    targetEvasiveUsedAt = 0,
    targetEvasiveCharacter = nil,
    targetEvasiveName = nil,
    sonicDragPunishTarget = nil,
    sonicDragPunishAt = 0,
    attackEventConnection = nil,
    attackEventAnimator = nil,
    attackEventTarget = nil,
    attackAnimationProfiles = {},
    damageThreatAnimations = {},
    recentThreatAnimationByPlayer = {},
    damageThreatSaveScheduled = false,
    pressureSideDashReadyAt = 0,
    lastGenosJumpAt = -math.huge,
    ultimateMovementPauseUntil = 0,
    ignoredAnimationIds = animationDetection.ignoredAnimationIds,
    knownAnimationTimings = animationDetection.knownAnimationTimings,
    blockBypassSlots = animationDetection.blockBypassSlots,
    knownMoveSequences = animationDetection.knownMoveSequences,

    attackRecognition = {
        detected = 0,
        animationCues = 0,
        attributeCues = 0,
        genericCues = 0,
        localHitsDuringCue = 0,
        lastCue = "none",
    },
    defenseTiming = {
        leadTime = config.blockLeadDefault,
        confirmedBlocks = 0,
        lateBlocks = 0,
        unconfirmedBlocks = 0,
    },
    opponentStrategy = "PRESSURE",
    opponentStrategyReason = "awaiting opponent profile",
    lastStrategyUpdate = 0,
    targetSwitchCount = 0,
    lastTargetSwitchAt = 0,
    teamScanAt = 0,
    teamThreats = {},
    teamThreatCount = 0,
    teamPressure = 0,
    teamNearestDistance = math.huge,
    visibilityAt = 0,
    visibilityTarget = nil,
    visibilityValue = false,

    comboToken = 0,
    blockReadyAt = 0,
    blockBreakerReadyAt = 0,
    dashReadyAt = 0,
    dashSequence = 0,
    dashIntent = nil,
    dashTarget = nil,
    dashDirection = nil,
    dashTrackingUntil = 0,
    dashHitPending = false,
    dashHitTarget = nil,
    dashHitCharacter = nil,
    dashHitStartHealth = nil,
    dashHitStartedAt = 0,
    dashHitCheckUntil = 0,
    dashHitAimLeadTime = config.dashAimLeadDefault,
    dashHitClosestDistance = math.huge,
    dashHitClosestLateralOffset = 0,
    dashHitStartDirection = Vector3.zero,
    cameraLockPauseUntil = 0,
    cameraLockPauseTarget = nil,
    cameraLockPauseReason = nil,
    dashHitStunCharacter = nil,
    dashHitStunUntil = 0,
    lastDashHitComboName = nil,
    dashHitComboTarget = nil,
    dashHitComboUntil = 0,
    m1CloseTarget = nil,
    m1FinisherFollowupTarget = nil,
    m1FinisherFollowupCharacter = nil,
    m1FinisherFollowupUntil = 0,
    m1FinisherFollowupDashSent = false,
    nextComboAllowedAt = 0,
    emergencyDodgeReadyAt = 0,
    comboCommitTarget = nil,
    comboCommitUntil = 0,
    comboChainTarget = nil,
    comboChainStartedAt = 0,
    comboChainUntil = 0,
    comboChainCount = 0,
    comboCameraYawTarget = nil,
    comboCameraYawOffset = 0,
    nextComboCameraYawOffset = 1,
    evasiveReadyAt = 0,
    evasiveUsedAt = 0,
    evasiveTarget = nil,
    evasiveReassessUntil = 0,
    localRagdollCacheCharacter = nil,
    localRagdollCacheAt = 0,
    localRagdollCacheValue = false,
    localRagdollCacheReason = "not ragdolled",
    localRagdollWasActive = false,
    localRagdollRecoveryUntil = 0,
    localRagdollControlPaused = false,
    localRecoveryPunishPending = false,
    localRecoveryPunishUntil = 0,
    lastAnySkillAt = -math.huge,
    lastSkillAttemptAt = -math.huge,
    lastStandaloneSkillSlot = nil,
    nextSkillSlot = 1,
    skillUseCounts = {[1] = 0, [2] = 0, [3] = 0, [4] = 0},

    cooldowns = {
        [1] = 0,
        [2] = 0,
        [3] = 0,
        [4] = 0,
    },

    movementHeld = {},
    physicalKeys = {},
    manualMovementKeys = {},
    manualMovementUntil = 0,
    manualCameraUntil = 0,
    gamepadMoveVector = Vector2.zero,
    manualMovementActive = false,
    lastAIKeyAt = {},
    sprintToken = 0,
    sprintStarting = false,
    sprintHeld = false,
    sprintPrimed = false,
    sprintLastActivated = 0,
    recordedSpace = false,
    recordedActions = {},
    recordingStart = nil,
    manualComboCapture = {actions = {}, startedAt = nil, lastActionAt = 0, target = nil, token = 0},
    lastRecordedDash = -math.huge,
    hardTraining = {
        recording = false,
        playing = false,
        events = {},
        startedAt = nil,
        startCameraLock = false,
        token = 0,
        heldMovement = {},
        moveConnection = nil,
        mode = "EMPTY",
    },

    learnedCombos = {},
    learnedIndex = 0,
    comboSelectionIndex = {source = nil, count = -1, learnedIndex = -1, generatedIndex = -1, style = nil, entries = {}},
    comboSelectionCache = nil,
    generatedIndex = 0,
    comboLab = {
        enabled = config.comboLabEnabled,
        generatedCount = 0,
        attempts = 0,
        hits = 0,
        lastGeneratedAt = 0,
        nextTemplate = 1,
        seenFingerprints = {},
        lastResult = "not started",
        mutations = 0,
        rewardTotal = 0,
        playerDamagePenalties = 0,
        bestName = "none",
        bestReward = 0,
        leaderboard = {},
    },
    comboAttemptsTotal = 0,
    lastComboEvolution = 0,
    attackStats = {},
    playerAttackStats = {},
    npcAttackStats = {},
    labAttackStats = {},
    comboStats = {},
    defenseStats = {
        BLOCK = {attempts = 0, successes = 0, failures = 0},
        DODGE = {attempts = 0, successes = 0, failures = 0},
        COUNTER = {attempts = 0, successes = 0, failures = 0},
    },
    dodgeDirectionStats = {
        Left = {attempts = 0, successes = 0, failures = 0},
        Right = {attempts = 0, successes = 0, failures = 0},
        Back = {attempts = 0, successes = 0, failures = 0},
    },
    lossLearning = {
        damageEvents = 0,
        deaths = 0,
        totalDamage = 0,
        lastCause = "NONE",
        lastConfidence = 0,
        lastReport = "No defeat analyzed yet",
        causes = {
            BAD_SPACING = {count = 0, damage = 0},
            BAD_POSITIONING = {count = 0, damage = 0},
            PUNISHED_MISS = {count = 0, damage = 0},
            FAILED_DEFENSE = {count = 0, damage = 0},
            COUNTER_PUNISH = {count = 0, damage = 0},
            WALL_TRAP = {count = 0, damage = 0},
            COMBO_OVERCOMMIT = {count = 0, damage = 0},
            ENVIRONMENT = {count = 0, damage = 0},
            UNKNOWN = {count = 0, damage = 0},
            ENEMY_COMBO_HIT = {count = 0, damage = 0},
            KNOWN_ABILITY_HIT = {count = 0, damage = 0},
            OUTNUMBERED = {count = 0, damage = 0},
        },
        policies = {
            closerEngagement = 0,
            defenseCaution = 0,
            shortenCombos = 0,
            wallAvoidance = 0,
            repositionBias = 0,
            combatPolicy = {
                version = 1,
                samples = 0,
                actionWeights = {
                    ATTACK = 0,
                    PUNISH = 0,
                    DEFEND = 0,
                    DASH = 0,
                    REPOSITION = 0,
                },
                actionCounts = {
                    ATTACK = 0,
                    PUNISH = 0,
                    DEFEND = 0,
                    DASH = 0,
                    REPOSITION = 0,
                },
                valueWeights = {
                    bias = 0,
                    selfHealth = 0.16,
                    enemyLowHealth = 0.12,
                    distanceAdvantage = 0.08,
                    targetVulnerable = 0.24,
                    incomingThreat = -0.28,
                    enemyAggression = -0.08,
                    enemyBlocking = -0.04,
                    enemyDashing = 0.03,
                    ownDashReady = 0.04,
                    ownSkillReady = 0.05,
                    lineOfSight = 0.06,
                    closing = 0.08,
                    selfSpeed = 0.02,
                    enemySpeed = -0.02,
                    targetFacingUs = 0.05,
                    targetDodging = -0.04,
                    localComboStage = 0.03,
                    targetComboStage = 0.02,
                    lastActionAge = -0.015,
                },
            },
        },
        lifeDamage = 0,
        lifeEventCount = 0,
        lifeCauses = {},
        lifeEvents = {},
        recentEvents = {},
        lifeStartedAt = 0,
        lastFatalEvent = nil,
        lastDeathAt = 0,
    },
    combatEmotion = {
        arousal = 0.28,
        confidence = 0.50,
        aggression = 0.50,
        caution = 0.50,
        frustration = 0,
        flow = 0.35,
        lastUpdate = 0,
    },
    currentPolicyAction = "ATTACK",
    currentPolicyScores = {},
    currentPolicyReason = "balanced neutral play",
    currentPolicyFeatures = nil,
    ollamaBusy = false,
    ollamaStatus = "CONNECTING",
    ollamaTransport = "NONE",
    ollamaAction = nil,
    ollamaReason = "waiting for model decision",
    ollamaTargetId = nil,
    ollamaDecisionExpiresAt = 0,
    ollamaLastRequestAt = -math.huge,
    ollamaLastResponseAt = 0,
    ollamaLastExecutedAt = 0,
    ollamaRequestId = 0,
    ollamaRequests = 0,
    ollamaFailures = 0,
    ollamaLastError = "",
    ollamaWarned = false,
    shiftLockEnabled = false,
    shiftLockRestore = nil,
    lastAttackMissAt = 0,
    lastAttackMissTarget = nil,
    lastAttackMissDistance = 0,
    lastAttackMissAction = "NONE",
    lastMissResponseAt = 0,
    lastAttackActionAt = 0,
    lastAttackAction = "NONE",
    activeComboAttempt = nil,
    activeDefenseAttempt = nil,
    lastSuccessfulBlockAt = 0,
    counterOpportunityUntil = 0,
    lastTargetAttacking = false,
    nextComboIndex = 1,
    lastComboName = nil,

    lastFeedbackCombo = nil,
    lastFeedbackLabel = nil,
    lastFeedbackAt = 0,
    lastFeedbackUsed = false,
    feedbackStats = {
        good = 0,
        bad = 0,
    },
    pendingAttackChecks = {},
    hitWatchers = {},
    hitDetection = {
        healthLosses = 0,
        matchedHealthLosses = 0,
        unmatchedHealthLosses = 0,
        stampMatches = 0,
        ambiguousMatches = 0,
    },
    damageConnections = {},
    characterAddedConn = nil,
    lastDamageDoneValue = nil,
    feedbackSaveScheduled = false,
    behaviorLearningActive = false,
    behaviorLearningStatus = "OFF",
    behaviorProfiles = {},
    behaviorConnections = {},
    behaviorObservers = {},
    behaviorScanToken = 0,
    behaviorButton = nil,
    observedReplayButton = nil,
    observedAutoButton = nil,
    observedAutoUse = true,
    observedPlayback = {playing = false, token = 0, moveConnection = nil, automatic = false, nextAutoAt = 0, nextAutoScanAt = 0, lastAutoSequenceKey = nil, activeAttempt = nil},
    behaviorAnchorConnection = nil,
    behaviorAnchorPosition = Vector3.new(0, 5000, 0),
    lastTacticalSaveAt = 0,
    baitReadyAt = 0,
    baitingUntil = 0,
    combatState = "IDLE",
    personalityButton = nil,
    aggressionButton = nil,
    autoBlockButton = nil,
    autoRunButton = nil,
    decisionLabel = nil,
    statsLabel = nil,
    currentUiPage = "COMBAT",
    uiPages = {},
    uiTabButtons = {},
    uiTabIndicators = {},
    personalitySwitchAt = 0,
    personalitySwitchReason = "initial adaptive mode",
    observedBehaviorTempo = 1,
    lastObservedBehaviorProfile = nil,
    lastObservedTempoScanAt = 0,

    targetBlocking = nil,
    targetAttacking = nil,
    guardFlankTarget = nil,
    guardFlankAt = 0,
    guardFlankSide = 0,
    guardFlankPhase = "NONE",
    guardFlankMode = "NONE",
    guardFlankStartedAt = 0,
    guardFlankMoveAt = 0,
    guardFlankDashDirection = nil,
    manualBlockHeld = false,
    manualBlockReleaseAt = 0,
    targetStunCacheTarget = nil,
    targetStunCacheAt = 0,
    targetStunCacheValue = false,
    targetStunCacheReason = "unknown",
    lastConfirmedDamageCharacter = nil,
    lastConfirmedDamageAt = 0,
    blockLabel = "UNKNOWN",
    lastHitResult = "none",
    lastCombatScan = 0,
    lastScannedTarget = nil,
    combatSignalCache = setmetatable({}, {__mode = "k"}),
    counterSignalCache = setmetatable({}, {__mode = "k"}),
    lastOpponentProfileUpdateAt = 0,
    lastPerfWarningAt = 0,
    threatConfidence = 0,
    threatReason = "no threat cue",
    combatMode = "IDLE",
    movementIntent = "AUTO",
    lastMovementIntent = "AUTO",
    navigationMode = "NONE",
    lastDecision = "waiting for target",
    previousTargetDistance = nil,
    previousTargetDistanceAt = 0,
    targetClosingSpeed = 0,
    lastOwnHealth = nil,
    localHealthPercent = 100,
    targetHealthPercent = 100,
    healthMode = "NORMAL",
    healthRetreatAt = 0,
    wallComboReadyAt = 0,
    wallComboScanAt = 0,
    wallComboScanTarget = nil,
    wallComboSurfaceCache = nil,
    trashCanScanAt = 0,
    trashCanScanTarget = nil,
    trashCanCache = nil,
    trashCanSetupAt = 0,
    trashCanSetupStartedAt = 0,
    trashCanSetupFailedUntil = 0,
    trashCanSetupTarget = nil,
    trashCanPickupAt = 0,
    trashCanThrowAt = 0,
    trashCanLastCarryMoveAt = 0,
    trashCanHeldSince = 0,
    trashCanActionBusy = false,
    trashCanHeldPart = nil,
    wallComboFourthInputAt = 0,
    wallComboHitConfirmed = false,
    wallComboConfirmUntil = 0,
    localDamageCounter = 0,
    lastLocalDamageAt = 0,
    lastLocalDamageAmount = 0,
    lastCombatActivityAt = 0,
    recentDamageUntil = 0,
    lastDodgeDirection = "Back",
    lastUIUpdate = 0,
    lastLeaderboardUpdate = -math.huge,
    comboStateWeights = {
        physical = 0.32,
        guard = 0.20,
        movement = 0.18,
        range = 0.13,
        combat = 0.10,
        dodge = 0.07,
    },
    currentComboRange = nil,
    closeAfterMissTarget = nil,
    closeAfterMissUntil = 0,

    lastStatusLog = 0,
    lastBasicAttack = 0,
    lastComboEnd = 0,

    injectedKeys = {},
    injectedKeyBackend = {},
    injectedMouseDown = false,
    injectedMouseBackend = nil,
    mouseClickFallback = false,
    lastAIMouseAt = -math.huge,

    logBuffer = {},
    lastFlush = 0,
    webhookSending = false,
    webhookWarned = false,
    webhookSentCount = 0,
    webhookFailedCount = 0,
    webhookRetryCount = 0,
    webhookRetryAt = 0,
    webhookLastError = "",
    webhookLastStatus = nil,
    webhookTransport = "NONE",
    webhookErrorLastSent = {},
    webhookErrorSuppressed = {},

    unreachableTargets = {},
    pathfindingPassThroughModifiers = {},
    pathfindingPassThroughConnection = nil,
    pathfindingPassThroughScanning = false,
    pathfindingPassThroughPrepared = false,
    navigation = {
        path = nil,
        blockedConnection = nil,
        waypoints = {},
        waypointIndex = 1,
        computing = false,
        token = 0,
        blocked = false,
        forcePath = false,
        lastCompute = -math.huge,
        lastGoal = nil,
        targetUserId = nil,
        lastMoveCommand = 0,
        lastMoveGoal = nil,
        lastProgressCheck = 0,
        lastProgressPosition = nil,
        failedUntil = 0,
        pathFailureCount = 0,
        failedTargetId = nil,
        lastFailedGoal = nil,
        lastFailureLogAt = -math.huge,
        lastJumpIndex = nil,
        lastJumpAt = -math.huge,
    },
    footworkTargetId = nil,
    footworkDirection = 1,
    footworkAngle = 0.46,
    footworkRadius = 2,
    footworkSwitchAt = 0,
    footworkMode = "NONE",
    footworkPattern = "ORBIT",
    footworkObservedMovement = "UNKNOWN",
    footworkObservedAttack = false,

    gui = nil,
    guiPanel = nil,
    guiBody = nil,
    guiExpanded = true,
    feedbackLabel = nil,
    targetLabel = nil,
    debugLabel = nil,
    leaderboardLabel = nil,
    statusLabel = nil,
    statusIndicator = nil,
    sideDashButton = nil,
    labButton = nil,
    guiConnections = {},

    conn = nil,
    inputConn = nil,
    inputEndedConn = nil,
    inputChangedConn = nil,
    cameraBound = false,
}

local virtualInputManager
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.IgnoreWater = true

pcall(function()
    virtualInputManager = game:GetService("VirtualInputManager")
end)

local saveLearnedCombos
local scheduleFeedbackSave
local updateFeedbackUI
local tryGenerateCombo
local generateComboLabCandidate
local getDefenseRate
local handleLocalDamageStampChanged
local chooseDodgeDirection

function state.log(message)
    message = tostring(message)
    print("[Saitama v29.11.19] " .. message)

    local upperMessage = string.upper(message)
    local isError = upperMessage:match("%f[%w]ERROR%f[%W]") ~= nil
        or upperMessage:match("%f[%w]FAILED%f[%W]") ~= nil

    if config.webhookEnabled and isError then
        if state.queueWebhookError then state.queueWebhookError(message) end
    elseif config.webhookEnabled and not config.webhookLossReportsOnly then
        table.insert(state.logBuffer, message)
        while #state.logBuffer > 60 do
            table.remove(state.logBuffer, 1)
        end
    end
end

local function getRequestFunction()
    if type(request) == "function" then
        return request, "request"
    end

    if type(http_request) == "function" then
        return http_request, "http_request"
    end

    if type(syn) == "table" and type(syn.request) == "function" then
        return syn.request, "syn.request"
    end

    if type(http) == "table" and type(http.request) == "function" then
        return http.request, "http.request"
    end

    if type(fluxus) == "table" and type(fluxus.request) == "function" then
        return fluxus.request, "fluxus.request"
    end

    return nil, "NONE"
end

local function getOllamaStatus()
    local active = config.ollamaEnabled
        and state.ollamaAction ~= nil
        and os.clock() <= state.ollamaDecisionExpiresAt

    return {
        enabled = config.ollamaEnabled,
        model = config.ollamaModel,
        url = config.ollamaUrl,
        status = state.ollamaStatus,
        transport = state.ollamaTransport,
        busy = state.ollamaBusy,
        action = active and state.ollamaAction or nil,
        reason = active and state.ollamaReason or nil,
        requests = state.ollamaRequests,
        failures = state.ollamaFailures,
        lastError = state.ollamaLastError,
    }
end

local function getWebhookStatus()
    local requestFunction, requestName = getRequestFunction()

    return {
        enabled = config.webhookEnabled,
        urlConfigured = config.webhookUrl ~= "",
        transportAvailable = requestFunction ~= nil,
        transport = requestName,
        pending = #state.logBuffer,
        sending = state.webhookSending,
        sent = state.webhookSentCount,
        failed = state.webhookFailedCount,
        lastStatus = state.webhookLastStatus,
        lastError = state.webhookLastError,
    }
end

local function printWebhookStatus()
    local status = getWebhookStatus()

    print(string.format(
        "[Saitama v29.11.19] WEBHOOK | enabled=%s | configured=%s | transport=%s | pending=%d | sent=%d | failed=%d",
        tostring(status.enabled),
        tostring(status.urlConfigured),
        status.transport,
        status.pending,
        status.sent,
        status.failed
    ))

    if status.lastStatus then
        print("[Saitama v29.11.19] WEBHOOK HTTP STATUS | " .. tostring(status.lastStatus))
    end

    if status.lastError ~= "" then
        print("[Saitama v29.11.19] WEBHOOK LAST ERROR | " .. status.lastError)
    end

    if not status.transportAvailable then
        print("[Saitama v29.11.19] WEBHOOK BLOCKED | this executor exposes no request/http_request API. HttpService:RequestAsync cannot be used from a Roblox client script.")
    end

    return status
end

local function sendWebhookPayload(payload)
    local requestFunction, requestName = getRequestFunction()

    if not requestFunction then
        return false, "No executor HTTP request function is available. JJSploit must expose request or http_request for direct Discord delivery.", nil
    end

    state.webhookTransport = requestName

    local requestData = {
        Url = config.webhookUrl,
        Method = "POST",
        Headers = {
            ["Content-Type"] = "application/json",
        },
        Body = payload,
    }

    local callSuccess, response = pcall(requestFunction, requestData)

    if not callSuccess then
        return false, requestName .. " failed: " .. tostring(response), nil
    end

    if type(response) ~= "table" then
        if response == nil then
            return false, requestName .. " returned no HTTP response.", nil
        end

        return false, requestName .. " returned an unreadable response: " .. tostring(response), nil
    end

    local statusCode = tonumber(response.StatusCode or response.Status or response.status_code)
    local responseBody = tostring(response.Body or response.body or "")

    if response.Success == false or (statusCode and (statusCode < 200 or statusCode >= 300)) then
        local detail = responseBody
        if detail == "" then
            detail = tostring(response.StatusMessage or response.statusMessage or "request rejected")
        end

        if #detail > 350 then
            detail = detail:sub(1, 350)
        end

        return false, "Discord HTTP " .. tostring(statusCode or "error") .. ": " .. detail, statusCode
    end

    if not statusCode and response.Success ~= true then
        return false, requestName .. " did not provide a success status.", nil
    end

    return true, "HTTP " .. tostring(statusCode or "accepted"), statusCode
end

local function flushWebhook()
    if not config.webhookEnabled or #state.logBuffer == 0 or state.webhookSending then
        return false
    end

    if config.webhookUrl == "" then
        state.webhookLastError = "Webhook URL is not configured."
        if not state.webhookWarned then
            state.webhookWarned = true
            print("[Saitama v29.11.19] WEBHOOK NOT SENT | configure a Discord webhook URL first.")
        end
        return false
    end

    if os.clock() < state.webhookRetryAt then
        return false
    end

    local requestFunction = getRequestFunction()
    if not requestFunction then
        state.webhookLastError = "No executor HTTP request function is available. HttpService:RequestAsync is server-only and is not a valid LocalScript fallback."
        if not state.webhookWarned then
            state.webhookWarned = true
            print("[Saitama v29.11.19] WEBHOOK NOT SENT | this JJSploit build does not expose request/http_request. Check webhook support in the executor.")
        end
        return false
    end

    local batch = state.logBuffer
    state.logBuffer = {}
    state.webhookSending = true

    local message = table.concat(batch, "\n")
    if #message > 1750 then
        message = message:sub(1, 1750) .. "\n...truncated"
    end

    local payloadSuccess, payload = pcall(function()
        return HttpService:JSONEncode({
            username = "Saitama Combat v29.11.19",
            content = message,
            allowed_mentions = {parse = {}},
        })
    end)

    if not payloadSuccess then
        state.webhookSending = false
        state.webhookFailedCount += 1
        state.webhookLastError = "JSON encoding failed: " .. tostring(payload)
        for index = #batch, 1, -1 do
            table.insert(state.logBuffer, 1, batch[index])
        end
        print("[Saitama v29.11.19] WEBHOOK ERROR | " .. state.webhookLastError)
        return false
    end

    task.spawn(function()
        local success, result, statusCode = sendWebhookPayload(payload)
        state.webhookSending = false

        if success then
            state.webhookSentCount += 1
            state.webhookRetryCount = 0
            state.webhookRetryAt = 0
            state.webhookLastError = ""
            state.webhookLastStatus = result
            print("[Saitama v29.11.19] DISCORD DELIVERED | " .. result)
            return
        end

        state.webhookFailedCount += 1
        state.webhookRetryCount += 1
        state.webhookLastError = tostring(result)
        state.webhookLastStatus = statusCode
        state.webhookRetryAt = os.clock() + math.min(30, 2 ^ math.min(state.webhookRetryCount, 5))

        if config.webhookEnabled then
            for index = #batch, 1, -1 do
                table.insert(state.logBuffer, 1, batch[index])
            end

            while #state.logBuffer > 60 do
                table.remove(state.logBuffer)
            end
        end

        print("[Saitama v29.11.19] DISCORD DELIVERY FAILED | " .. state.webhookLastError)
    end)

    return true
end

local function queueWebhookReport(title, report)
    if not config.webhookEnabled or config.webhookUrl == "" then
        return false
    end

    local message = string.format("%s\n%s", tostring(title or "LOSS REPORT"), tostring(report or "No report details available."))
    table.insert(state.logBuffer, message)

    while #state.logBuffer > 60 do
        table.remove(state.logBuffer, 1)
    end

    flushWebhook()
    return true
end

state.queueWebhookError = function(message)
    if not config.webhookEnabled or config.webhookUrl == "" then return false end

    message = tostring(message or "Unknown AI error")
    local function redactSecret(secret)
        if type(secret) ~= "string" or secret == "" then return end
        local startAt, endAt = message:find(secret, 1, true)
        while startAt do
            message = message:sub(1, startAt - 1) .. "[REDACTED]" .. message:sub(endAt + 1)
            startAt, endAt = message:find(secret, startAt + 10, true)
        end
    end

    redactSecret(config.webhookUrl)
    redactSecret(state.githubToken)

    local signature = message:match("AI ERROR:\n([^\n]+)") or message:match("([^\n]+)") or message
    signature = signature:gsub(":%d+:", ":#:"):sub(1, 260)
    local now = os.clock()
    local previous = state.webhookErrorLastSent[signature]
    if previous and now - previous < 10 then
        state.webhookErrorSuppressed[signature] = (state.webhookErrorSuppressed[signature] or 0) + 1
        return false
    end

    local repeated = state.webhookErrorSuppressed[signature] or 0
    state.webhookErrorSuppressed[signature] = nil
    state.webhookErrorLastSent[signature] = now

    if repeated > 0 then
        message ..= "\nRepeated " .. tostring(repeated) .. " more time(s) in the last 10 seconds."
    end

    local report = string.format("AI RUNTIME ERROR | version=29.11.19 | placeId=%s | time=%s\n%s",
        tostring(game.PlaceId), os.date("!%Y-%m-%d %H:%M:%S UTC"), message)
    if #report > 1650 then report = report:sub(1, 1650) .. "\n...truncated" end
    return queueWebhookReport("SAITAMA AI ERROR", report)
end

local function configureWebhook(url)
    url = tostring(url or ""):match("^%s*(.-)%s*$")

    local validDiscordUrl = url:match("^https://discord%.com/api/webhooks/%d+/%S+$")
        or url:match("^https://discordapp%.com/api/webhooks/%d+/%S+$")

    if not validDiscordUrl then
        return false, "Provide a full Discord webhook URL beginning with https://discord.com/api/webhooks/."
    end

    config.webhookUrl = url
    config.webhookEnabled = true
    environment.SaitamaAIWebhookUrl = url
    local persisted = false
    if type(writefile) == "function" then
        persisted = pcall(writefile, config.webhookFile, url)
    end
    state.webhookWarned = false
    state.webhookLastError = ""
    state.webhookRetryAt = 0
    if state.webhookButton then state.webhookButton.Text = "DISCORD: ON" end
    if updateFeedbackUI then updateFeedbackUI() end
    if persisted then
        return true, "Webhook configured and saved locally. Run TEST to verify delivery."
    end
    return true, "Webhook configured for this session only; executor writefile is unavailable, so it could not be saved."
end

local function disableWebhook()
    config.webhookEnabled = false
    config.webhookUrl = ""
    environment.SaitamaAIWebhookUrl = nil
    state.logBuffer = {}
    if type(delfile) == "function" then
        pcall(function()
            if type(isfile) ~= "function" or isfile(config.webhookFile) then delfile(config.webhookFile) end
        end)
    elseif type(writefile) == "function" then
        pcall(writefile, config.webhookFile, "")
    end
    if state.webhookButton then state.webhookButton.Text = "DISCORD: OFF" end
    state.webhookLastError = "Webhook disabled."
    if updateFeedbackUI then updateFeedbackUI() end
    return true
end

function state.getRoot(character)
    if not character then return nil end
    return character:FindFirstChild("HumanoidRootPart")
        or character.PrimaryPart
        or character:FindFirstChild("Torso")
        or character:FindFirstChild("UpperTorso")
end

function state.isBehindGuard(target)
    local root = state.getRoot(localPlayer.Character)
    local targetRoot = target and state.getRoot(target.Character)
    if not root or not targetRoot then return false end

    local offset = Vector3.new(root.Position.X - targetRoot.Position.X, 0, root.Position.Z - targetRoot.Position.Z)
    local targetLook = Vector3.new(targetRoot.CFrame.LookVector.X, 0, targetRoot.CFrame.LookVector.Z)
    if offset.Magnitude < 0.05 or targetLook.Magnitude < 0.05 then return false end

    return offset.Unit:Dot(targetLook.Unit) <= config.guardFlankRearArcDot
end

function state.getHumanoid(character)
    return character and character:FindFirstChildOfClass("Humanoid")
end

function state.getHealth(target)
    local humanoid = target and state.getHumanoid(target.Character)
    return humanoid and humanoid.Health
end

function state.getLocalAttribute(name)
    local character = localPlayer.Character
    local value = character and character:GetAttribute(name)

    if value == nil and character then
        local valueObject = character:FindFirstChild(name)
        if valueObject and valueObject:IsA("ValueBase") then
            value = valueObject.Value
        end
    end

    if value == nil then
        value = localPlayer:GetAttribute(name)
    end

    return value
end

function state.getCharacterCombatStats(character)
    if not character then return nil end

    local now = Workspace:GetServerTimeNow()
    local blockTime = tonumber(character:GetAttribute("BlockTime"))
    local stoppedBlocking = tonumber(character:GetAttribute("StoppedBlocking"))
    local comboTimer = tonumber(character:GetAttribute("ComboTimer"))
    local lastDamageDone = tonumber(character:GetAttribute("LastDamageDone"))
    local comboStage = tonumber(character:GetAttribute("Combo")) or 0
    local blocking = character:GetAttribute("Blocking") == true
    local blockDuration = blocking and blockTime and math.clamp(now - blockTime, 0, 30) or 0
    local comboAge = comboTimer and now - comboTimer or math.huge
    local stoppedBlockingAge = stoppedBlocking and now - stoppedBlocking or math.huge
    local lastDamageAge = lastDamageDone and now - lastDamageDone or math.huge

    return {
        character = character:GetAttribute("Character"),
        blocking = blocking,
        blockDuration = blockDuration,
        guardRecovery = not blocking and stoppedBlockingAge >= 0 and stoppedBlockingAge <= config.guardRecoveryWindow,
        comboStage = comboStage,
        comboActive = comboStage > 0 and comboAge >= 0 and comboAge <= 0.85,
        holdingM1 = character:GetAttribute("HoldingM1") == true,
        holdingSpace = character:GetAttribute("HoldingSpace") == true,
        didDamage = character:GetAttribute("DidDamage") == true,
        damageRecent = lastDamageAge >= 0 and lastDamageAge <= 0.75,
        finished = character:GetAttribute("Finished") == true,
        m1Ready = character:GetAttribute("M1Ready"),
        ultimateName = tostring(character:GetAttribute("UltimateName") or ""),
    }
end

function state.getLocalComboStage()
    return tonumber(state.getLocalAttribute("Combo"))
end

function state.getLocalCharacterStyle()
    local value = tostring(state.getLocalAttribute("Character") or ""):lower():gsub("[^%a]", "")

    if value == "bald" or value == "saitama" then
        return "SAITAMA"
    elseif value == "hunter" or value == "herohunter" then
        return "HUNTER"
    elseif value == "cyborg" then
        return "CYBORG"
    elseif value == "ninja" or value == "sonic" then
        return "SONIC"
    elseif value == "metalbat" then
        return "METAL_BAT"
    elseif value == "blademaster" or value == "atomicsamurai" then
        return "BLADE_MASTER"
    end

    return nil
end

state.getTargetCharacterStyle = function(target)
    local character = target and target.Character
    if not character then return nil end

    local value = tostring(character:GetAttribute("Character") or ""):lower():gsub("[^%a]", "")
    if value == "bald" or value == "saitama" then
        return "SAITAMA"
    elseif value == "hunter" or value == "herohunter" or value == "garou" then
        return "HUNTER"
    elseif value == "cyborg" or value == "genos" then
        return "CYBORG"
    elseif value == "ninja" or value == "sonic" then
        return "SONIC"
    elseif value == "metalbat" then
        return "METAL_BAT"
    elseif value == "blademaster" or value == "atomicsamurai" then
        return "BLADE_MASTER"
    end

    return nil
end

function state.isCharacterSkillAllowed(slot, counterUse)
    slot = tonumber(slot)
    if not slot or slot < 1 or slot > 4 then return false end

    local style = state.getLocalCharacterStyle()
    if style == "HUNTER" then
        return counterUse == true and slot == 4 or counterUse ~= true and slot <= 3
    end

    return true
end

function state.isLocalRagdolled()
    local character = localPlayer.Character
    if not character then return false, "no character" end

    local now = os.clock()
    if state.localRagdollCacheCharacter == character and now - state.localRagdollCacheAt <= 0.12 then
        return state.localRagdollCacheValue, state.localRagdollCacheReason
    end

    local humanoid = state.getHumanoid(character)
    if humanoid then
        local humanoidState = humanoid:GetState()
        if humanoid.PlatformStand or humanoidState == Enum.HumanoidStateType.Physics
            or humanoidState == Enum.HumanoidStateType.Ragdoll
            or humanoidState == Enum.HumanoidStateType.FallingDown then
            state.localRagdollWasActive = true
            state.localRagdollCacheCharacter = character
            state.localRagdollCacheAt = now
            state.localRagdollCacheValue = true
            state.localRagdollCacheReason = humanoidState.Name
            return true, humanoidState.Name
        end
    end

    local function active(value)
        if value == true then return true end
        if type(value) == "number" then return value > 0 end
        if type(value) == "string" then
            local lowered = value:lower()
            return lowered == "true" or lowered == "1" or lowered == "active" or lowered == "downed" or lowered == "ragdolled"
        end
        return false
    end

    for name, value in pairs(character:GetAttributes()) do
        local lowered = tostring(name):lower()
        if (lowered:find("ragdoll", 1, true) or lowered:find("knocked", 1, true) or lowered:find("downed", 1, true)) and active(value) then
            state.localRagdollWasActive = true
            state.localRagdollCacheCharacter = character
            state.localRagdollCacheAt = now
            state.localRagdollCacheValue = true
            state.localRagdollCacheReason = name
            return true, name
        end
    end

    for _, object in ipairs(character:GetDescendants()) do
        local lowered = object.Name:lower()
        if (lowered:find("ragdoll", 1, true) or lowered:find("knocked", 1, true) or lowered:find("downed", 1, true))
            and (object:IsA("BoolValue") or object:IsA("NumberValue") or object:IsA("IntValue") or object:IsA("StringValue"))
            and active(object.Value) then
            state.localRagdollWasActive = true
            state.localRagdollCacheCharacter = character
            state.localRagdollCacheAt = now
            state.localRagdollCacheValue = true
            state.localRagdollCacheReason = object.Name
            return true, object.Name
        end
    end

    if state.localRagdollWasActive then
        state.localRagdollWasActive = false
        state.localRagdollRecoveryUntil = now + 0.18
    end

    state.localRagdollCacheCharacter = character
    state.localRagdollCacheAt = now
    state.localRagdollCacheValue = false
    state.localRagdollCacheReason = "not ragdolled"
    return false, "not ragdolled"
end

function state.isLocalRagdollRecovering()
    local character = localPlayer.Character
    local humanoid = state.getHumanoid(character)
    if not humanoid then return false end

    local now = os.clock()
    if humanoid:GetState() == Enum.HumanoidStateType.GettingUp then
        state.localRagdollRecoveryUntil = now + 0.18
        return true
    end

    if state.localRagdollRecoveryUntil <= 0 then return false end
    if now < state.localRagdollRecoveryUntil then return true end

    local root = state.getRoot(character)
    if humanoid.FloorMaterial == Enum.Material.Air or root and root.CFrame.UpVector.Y < 0.75 then
        return true
    end

    state.localRagdollRecoveryUntil = 0
    return false
end

function state.getLocalM1Ready()
    local value = state.getLocalAttribute("M1Ready")
    if type(value) == "boolean" then
        return value
    end
    return nil
end

function state.getSkillMaxRange(slot)
    local configured = tonumber(config.skillMaxRanges[slot])
    if configured ~= nil then
        if configured <= 0 then return math.huge end
        return configured
    end

    return tonumber(config.skillDefaultMaxRanges[slot]) or 18
end

function state.getLocalHoldingM1()
    local value = state.getLocalAttribute("HoldingM1")
    if type(value) == "boolean" then
        return value
    end
    return nil
end

function state.isNPCTarget(target)
    return type(target) == "table" and target.IsNPC == true
end

function state.getTargetId(target)
    if not target then return nil end
    if state.isNPCTarget(target) then return target.Character end
    return target.UserId
end

function state.getTargetType(target)
    if not target then return "UNKNOWN" end
    return state.isNPCTarget(target) and "NPC" or "PLAYER"
end

function state.getTargetProfileKey(target)
    if not target then return nil end
    if state.isNPCTarget(target) then
        return "NPC:" .. string.lower(tostring(target.Name or "unknown"))
    end

    local userId = tostring(target.UserId or 0)
    local hash = 0
    for index = 1, #userId do
        hash = (hash * 131 + string.byte(userId, index)) % 2147483647
    end

    local profileKey = "PLAYER_HASH:" .. string.format("%08x", hash)
    local legacyKey = "PLAYER:" .. userId
    if state.opponentProfiles[legacyKey] and not state.opponentProfiles[profileKey] then
        state.opponentProfiles[profileKey] = state.opponentProfiles[legacyKey]
        state.opponentProfiles[legacyKey] = nil
    end
    return profileKey
end

function state.targetAlive(target)
    local character = target and target.Character
    local humanoid = state.getHumanoid(character)
    return character ~= nil and character.Parent ~= nil and humanoid ~= nil and humanoid.Health > 0 and state.getRoot(character) ~= nil
end

function state.distTo(target)
    local myRoot = state.getRoot(localPlayer.Character)
    local targetRoot = target and state.getRoot(target.Character)

    if not myRoot or not targetRoot then
        return math.huge
    end

    return (myRoot.Position - targetRoot.Position).Magnitude
end

function state.limitVector(vector, maximum)
    local magnitude = vector.Magnitude
    if magnitude > maximum and magnitude > 0 then
        return vector.Unit * maximum
    end
    return vector
end

function state.targetIsAirborne(target)
    local humanoid = target and state.getHumanoid(target.Character)
    if not humanoid then return false end

    local currentState = humanoid:GetState()
    return currentState == Enum.HumanoidStateType.Jumping
        or currentState == Enum.HumanoidStateType.Freefall
end

function state.getTargetTracking(target)
    local tracking = state.targetTracking
    if not tracking or tracking.target ~= target or tracking.character ~= (target and target.Character) then
        return nil
    end

    if os.clock() - tracking.updatedAt > 0.28 then
        return nil
    end

    return tracking
end

function state.updateTargetTracking(target, elapsed)
    if not state.targetAlive(target) then
        state.targetTracking = nil
        return nil
    end

    local targetRoot = state.getRoot(target.Character)
    local myRoot = state.getRoot(localPlayer.Character)
    if not targetRoot or not myRoot then return nil end

    local now = os.clock()
    local rawVelocity = targetRoot.AssemblyLinearVelocity
    local rawHorizontalVelocity = state.limitVector(Vector3.new(rawVelocity.X, 0, rawVelocity.Z), config.trackingVelocityLimit)
    local rawVerticalVelocity = math.clamp(rawVelocity.Y, -55, 55)
    local tracking = state.getTargetTracking(target)

    if not tracking then
        tracking = {
            target = target,
            character = target.Character,
            position = targetRoot.Position,
            velocity = rawHorizontalVelocity,
            acceleration = Vector3.zero,
            verticalVelocity = rawVerticalVelocity,
            horizontalSpeed = rawHorizontalVelocity.Magnitude,
            radialSpeed = 0,
            lateralSpeed = 0,
            movement = "STATIONARY",
            confidence = 0.18,
            samples = 1,
            updatedAt = now,
            direction = Vector3.zero,
            predictedPosition = targetRoot.Position,
        }
        state.targetTracking = tracking
    else
        local dt = math.clamp(now - tracking.updatedAt, 1 / 120, 0.16)
        local alpha = 1 - math.exp(-dt / config.trackingSmoothing)
        local previousVelocity = tracking.velocity
        local smoothedVelocity = previousVelocity:Lerp(rawHorizontalVelocity, alpha)
        local rawAcceleration = state.limitVector((smoothedVelocity - previousVelocity) / dt, config.trackingAccelerationLimit)
        tracking.acceleration = tracking.acceleration:Lerp(rawAcceleration, alpha)
        tracking.velocity = smoothedVelocity
        tracking.verticalVelocity += (rawVerticalVelocity - tracking.verticalVelocity) * alpha
        tracking.position = targetRoot.Position
        tracking.horizontalSpeed = smoothedVelocity.Magnitude
        tracking.samples = math.min((tracking.samples or 0) + 1, 1000)

        local speed = smoothedVelocity.Magnitude
        local direction = speed >= 2.2 and smoothedVelocity.Unit or Vector3.zero
        local directionConsistency = 0.5

        if direction.Magnitude > 0 and tracking.direction.Magnitude > 0 then
            directionConsistency = math.clamp((direction:Dot(tracking.direction) + 1) * 0.5, 0, 1)
        elseif direction.Magnitude == 0 then
            directionConsistency = 0.72
        end

        local accelerationNoise = math.clamp(tracking.acceleration.Magnitude / 75, 0, 1)
        local sampleConfidence = math.min(tracking.samples / 12, 1)
        local nextConfidence = sampleConfidence * 0.45 + directionConsistency * 0.4 + (1 - accelerationNoise) * 0.15
        tracking.confidence += (nextConfidence - tracking.confidence) * 0.22
        tracking.direction = direction
        tracking.updatedAt = now
    end

    local away = Vector3.new(targetRoot.Position.X - myRoot.Position.X, 0, targetRoot.Position.Z - myRoot.Position.Z)
    if away.Magnitude > 0.05 then
        local awayUnit = away.Unit
        tracking.radialSpeed = tracking.velocity:Dot(awayUnit)
        local radialVelocity = awayUnit * tracking.radialSpeed
        tracking.lateralSpeed = (tracking.velocity - radialVelocity).Magnitude

        if tracking.radialSpeed >= 2.4 then
            tracking.movement = "RETREATING"
        elseif tracking.radialSpeed <= -2.4 then
            tracking.movement = "APPROACHING"
        elseif tracking.lateralSpeed >= 2.8 then
            local right = Vector3.new(-awayUnit.Z, 0, awayUnit.X)
            tracking.movement = tracking.velocity:Dot(right) >= 0 and "STRAFING RIGHT" or "STRAFING LEFT"
        else
            tracking.movement = "STATIONARY"
        end
    else
        tracking.radialSpeed = 0
        tracking.lateralSpeed = tracking.velocity.Magnitude
        tracking.movement = tracking.lateralSpeed >= 2.8 and "STRAFING" or "STATIONARY"
    end

    local profile = state.opponentProfiles[state.getTargetProfileKey(target)]
    local retreatBias = tonumber(profile and profile.retreating) or 0
    local strafeBias = tonumber(profile and profile.strafing) or 0
    local reversalRate = tonumber(profile and profile.movementReversalRate) or 0
    local leadTime = config.pursuitLeadTime
        + math.min(0.08, retreatBias * 0.08)
        + math.min(0.07, strafeBias * 0.07)
        + math.min(0.04, tracking.horizontalSpeed * 0.0015)
        - math.min(0.055, reversalRate * 0.055)

    leadTime *= 0.72 + tracking.confidence * 0.28
    tracking.predictionTime = math.clamp(leadTime, config.trackingPredictionMin, config.trackingPredictionMax)
    local prediction = tracking.velocity * tracking.predictionTime
        + tracking.acceleration * (0.5 * tracking.predictionTime * tracking.predictionTime)
    prediction = state.limitVector(prediction, config.trackingMaxLeadDistance)
    tracking.predictedPosition = targetRoot.Position + prediction

    return tracking
end

function state.getPredictedTargetPosition(target, horizon, includeVertical)
    local targetRoot = target and state.getRoot(target.Character)
    if not targetRoot then return nil end

    local tracking = state.getTargetTracking(target)
    if not tracking then return targetRoot.Position end
    local myRoot = state.getRoot(localPlayer.Character)

    local predictionTime = tonumber(horizon) or tracking.predictionTime or config.pursuitLeadTime
    if horizon ~= nil then
        predictionTime *= 0.72 + tracking.confidence * 0.28
    end
    predictionTime = math.clamp(predictionTime, 0, config.trackingPredictionMax)

    local prediction = tracking.velocity * predictionTime
        + tracking.acceleration * (0.5 * predictionTime * predictionTime)
    prediction = state.limitVector(prediction, config.trackingMaxLeadDistance)

    local profile = state.opponentProfiles[state.getTargetProfileKey(target)]
    local predictedMovement = profile and profile.predictedMovementState
    local movementConfidence = tonumber(profile and profile.movementPredictionConfidence) or 0
    local movementPredictionAge = os.clock() - (tonumber(profile and profile.movementPredictionAt) or 0)
    if myRoot and profile and profile.movementPredictionFrom == profile.movementLastState
        and movementPredictionAge >= 0 and movementPredictionAge <= 0.45
        and movementConfidence >= 0.54 then
        local away = Vector3.new(
            targetRoot.Position.X - myRoot.Position.X,
            0,
            targetRoot.Position.Z - myRoot.Position.Z
        )
        if away.Magnitude > 0.05 then
            local awayUnit = away.Unit
            local right = Vector3.new(-awayUnit.Z, 0, awayUnit.X)
            local expectedSpeed = math.clamp(2.4 + tracking.horizontalSpeed * 0.2, 2.4, 4.8)
            local expectedVelocity

            if predictedMovement == "RETREATING" then
                expectedVelocity = awayUnit * expectedSpeed
            elseif predictedMovement == "APPROACHING" then
                expectedVelocity = -awayUnit * expectedSpeed
            elseif predictedMovement == "STRAFE_LEFT" then
                expectedVelocity = -right * expectedSpeed
            elseif predictedMovement == "STRAFE_RIGHT" then
                expectedVelocity = right * expectedSpeed
            elseif predictedMovement == "STATIONARY" then
                expectedVelocity = Vector3.zero
            end

            if expectedVelocity then
                local correction = (expectedVelocity - tracking.velocity) * predictionTime * movementConfidence * 0.38
                prediction += state.limitVector(correction, 1.1)
            end
        end
    end

    local verticalOffset = 0
    if includeVertical and state.targetIsAirborne(target) then
        verticalOffset = math.clamp(tracking.verticalVelocity * math.min(predictionTime, 0.12), -2.5, 2.5)
    end

    return targetRoot.Position + prediction + Vector3.new(0, verticalOffset, 0)
end

local function getOpponentMovementState(tracking)
    if not tracking then return "UNKNOWN" end
    if tracking.movement == "RETREATING" then return "RETREATING" end
    if tracking.movement == "APPROACHING" then return "APPROACHING" end
    if tracking.movement == "STRAFING LEFT" then return "STRAFE_LEFT" end
    if tracking.movement == "STRAFING RIGHT" then return "STRAFE_RIGHT" end
    if tracking.movement == "STRAFING" then return "STRAFE" end
    return "STATIONARY"
end

local function getOpponentMovementRange(distance)
    if distance <= 6 then return "CLOSE" end
    if distance <= 14 then return "MID" end
    return "FAR"
end

local function getOpponentFacingState(target)
    local targetRoot = target and state.getRoot(target.Character)
    local myRoot = state.getRoot(localPlayer.Character)
    if not targetRoot or not myRoot then return "UNKNOWN" end

    local towardUs = Vector3.new(
        myRoot.Position.X - targetRoot.Position.X,
        0,
        myRoot.Position.Z - targetRoot.Position.Z
    )
    if towardUs.Magnitude < 0.05 then return "UNKNOWN" end

    local facing = targetRoot.CFrame.LookVector:Dot(towardUs.Unit)
    if facing >= 0.42 then return "FACING_US" end
    if facing <= -0.42 then return "FACING_AWAY" end
    return "SIDE_ON"
end

local function opponentMovementSuppressed(target, now)
    if not target or not target.Character then return true end
    if state.targetState(target) == "downed" then return true end
    if state.lastConfirmedDamageCharacter == target.Character
        and now - (tonumber(state.lastConfirmedDamageAt) or 0) <= config.recentHitStunGrace then
        return true
    end
    if state.dashHitStunCharacter == target.Character and now <= state.dashHitStunUntil then
        return true
    end
    return false
end

function state.getTargetMovementState(target)
    if opponentMovementSuppressed(target, os.clock()) then return "UNKNOWN" end
    local tracking = state.getTargetTracking(target)
    return getOpponentMovementState(tracking)
end

function state.getPredictedOpponentMovement(target)
    local key = state.getTargetProfileKey(target)
    local profile = key and state.opponentProfiles[key]
    if not profile then return nil, 0, 0 end

    local currentState = profile.movementLastState
    local range = profile.movementLastRange or "ALL"
    if type(currentState) ~= "string" then return nil, 0, 0 end

    local transitions = type(profile.movementTransitions) == "table" and profile.movementTransitions or {}
    local patternTransitions = type(profile.movementPatternTransitions) == "table" and profile.movementPatternTransitions or {}
    local now = os.time()

    local function getBest(bucketName, transitionKey, source)
        local bucket = source[bucketName]
        local nextStates = type(bucket) == "table" and bucket[transitionKey] or nil
        if type(nextStates) ~= "table" then return nil, 0, 0 end

        local total = 0
        local bestState
        local bestWeight = 0
        for nextState, entry in pairs(nextStates) do
            if type(entry) == "table" then
                local count = math.max(0, tonumber(entry.count) or 0)
                local age = math.max(0, now - (tonumber(entry.lastSeen) or now))
                local weight = count * math.exp(-age / 120)
                total += weight
                if weight > bestWeight then
                    bestWeight = weight
                    bestState = nextState
                end
            end
        end

        return bestState, bestWeight / math.max(total, 0.001), total
    end

    local sequence = type(profile.movementSequence) == "table" and profile.movementSequence or {}
    local predictedState, confidence, samples
    local usedPatternPrediction = false
    if #sequence >= 2 then
        local patternKey = tostring(sequence[#sequence - 1].state) .. ">" .. tostring(sequence[#sequence].state)
        predictedState, confidence, samples = getBest(range, patternKey, patternTransitions)
        if samples < 1.8 then
            predictedState, confidence, samples = getBest("ALL", patternKey, patternTransitions)
        end
        if samples < 1.8 or confidence < 0.50 then
            predictedState, confidence, samples = nil, 0, 0
        else
            usedPatternPrediction = predictedState ~= nil
        end
    end

    if not predictedState then
        predictedState, confidence, samples = getBest(range, currentState, transitions)
        if samples < 2.4 then
            predictedState, confidence, samples = getBest("ALL", currentState, transitions)
        end
    end

    local minimumSamples = usedPatternPrediction and 1.8 or 2.4
    local minimumConfidence = usedPatternPrediction and 0.50 or 0.42
    if samples < minimumSamples or confidence < minimumConfidence then
        return nil, confidence, samples
    end

    return predictedState, confidence, samples
end

function state.updateOpponentProfile(target)
    local tracking = state.getTargetTracking(target)
    if not tracking then
        local targetRoot = target and state.getRoot(target.Character)
        if not targetRoot then return end
        tracking = {movement = "STATIONARY"}
    end

    local key = state.getTargetProfileKey(target)
    if not key then return end

    local profile = state.opponentProfiles[key]
    if not profile then
        profile = {
            samples = 0,
            retreating = 0,
            strafing = 0,
            airborne = 0,
            blocking = 0,
            attacking = 0,
            dodging = 0,
            approaching = 0,
            leftStrafe = 0,
            rightStrafe = 0,
            closeRange = 0,
            engageRange = 0,
            extendedRange = 0,
            attackCount = 0,
            attackFrequency = 0,
            averageAttackInterval = 0,
            lastAttackAt = 0,
            preferredAttackRange = 0,
            attackSignatures = {},
            attackSequence = {},
            attackTransitions = {},
            lastAttackSignature = nil,
            repeatAttackCount = 0,
            repeatAttackRate = 0,
            comboOutcomes = {},
            recentCombos = {},
            recentComboResults = {},
            recentM1Lengths = {},
            m1LengthStats = {},
            recentDodgeDirections = {},
            recentSkillSlots = {},
            actionStats = {},
            defenseStats = {},
            dodgeDirectionStats = {
                Left = {attempts = 0, successes = 0, failures = 0},
                Right = {attempts = 0, successes = 0, failures = 0},
                Back = {attempts = 0, successes = 0, failures = 0},
            },
            movementSamples = 0,
            movementStateStats = {},
            movementTransitions = {},
            movementPatternTransitions = {},
            movementSequence = {},
            movementFacingStats = {},
            movementLastState = nil,
            movementLastRange = nil,
            movementLastAt = 0,
            movementLastFacing = "UNKNOWN",
            movementLastAirborne = false,
            movementReversalCount = 0,
            movementChangeCount = 0,
            movementReversalRate = 0,
            movementStopStartCount = 0,
            movementJumpCount = 0,
            movementLandingCount = 0,
            movementJumpInterval = 0,
            movementLastJumpAt = 0,
            predictedMovementState = "UNKNOWN",
            movementPredictionConfidence = 0,
            movementPredictionSamples = 0,
            movementPredictionAt = 0,
            movementPredictionFrom = nil,
            dashAimLeadTime = config.dashAimLeadDefault,
            dashAimAttempts = 0,
            dashAimHits = 0,
            dashAimMisses = 0,
            lastGuardFlankSide = 0,
            lastSurpriseFlankAt = 0,
            blockLeadTime = config.blockLeadDefault,
            lastSeen = os.clock(),
        }
        state.opponentProfiles[key] = profile
    end

    profile.comboOutcomes = type(profile.comboOutcomes) == "table" and profile.comboOutcomes or {}
    profile.recentCombos = type(profile.recentCombos) == "table" and profile.recentCombos or {}
    profile.recentComboResults = type(profile.recentComboResults) == "table" and profile.recentComboResults or {}
    profile.recentM1Lengths = type(profile.recentM1Lengths) == "table" and profile.recentM1Lengths or {}
    profile.m1LengthStats = type(profile.m1LengthStats) == "table" and profile.m1LengthStats or {}
    profile.recentDodgeDirections = type(profile.recentDodgeDirections) == "table" and profile.recentDodgeDirections or {}
    profile.recentSkillSlots = type(profile.recentSkillSlots) == "table" and profile.recentSkillSlots or {}
    profile.actionStats = type(profile.actionStats) == "table" and profile.actionStats or {}
    profile.defenseStats = type(profile.defenseStats) == "table" and profile.defenseStats or {}
    profile.dodgeDirectionStats = type(profile.dodgeDirectionStats) == "table" and profile.dodgeDirectionStats or {
        Left = {attempts = 0, successes = 0, failures = 0},
        Right = {attempts = 0, successes = 0, failures = 0},
        Back = {attempts = 0, successes = 0, failures = 0},
    }
    profile.movementStateStats = type(profile.movementStateStats) == "table" and profile.movementStateStats or {}
    profile.movementTransitions = type(profile.movementTransitions) == "table" and profile.movementTransitions or {}
    profile.movementPatternTransitions = type(profile.movementPatternTransitions) == "table" and profile.movementPatternTransitions or {}
    profile.movementSequence = type(profile.movementSequence) == "table" and profile.movementSequence or {}
    profile.movementFacingStats = type(profile.movementFacingStats) == "table" and profile.movementFacingStats or {}
    profile.movementSamples = math.max(0, tonumber(profile.movementSamples) or 0)
    profile.movementReversalRate = math.clamp(tonumber(profile.movementReversalRate) or 0, 0, 1)
    profile.dashAimLeadTime = math.clamp(tonumber(profile.dashAimLeadTime) or config.dashAimLeadDefault, config.dashAimLeadMin, config.dashAimLeadMax)
    profile.dashAimAttempts = math.max(0, tonumber(profile.dashAimAttempts) or 0)
    profile.dashAimHits = math.max(0, tonumber(profile.dashAimHits) or 0)
    profile.dashAimMisses = math.max(0, tonumber(profile.dashAimMisses) or 0)
    profile.lastGuardFlankSide = math.clamp(tonumber(profile.lastGuardFlankSide) or 0, -1, 1)
    profile.lastSurpriseFlankAt = math.max(0, tonumber(profile.lastSurpriseFlankAt) or 0)

    local alpha = config.trackingProfileAlpha
    local function update(name, value)
        profile[name] = (tonumber(profile[name]) or 0) + (value - (tonumber(profile[name]) or 0)) * alpha
    end

    local distance = state.distTo(target)
    local range = getOpponentMovementRange(distance)
    local now = os.clock()
    local wallNow = os.time()
    local movementState = state.getTargetMovementState(target)
    local facingState = getOpponentFacingState(target)
    local airborne = state.targetIsAirborne(target)
    if movementState ~= "UNKNOWN" then
        update("retreating", movementState == "RETREATING" and 1 or 0)
        update("approaching", movementState == "APPROACHING" and 1 or 0)
        update("strafing", (movementState == "STRAFE" or movementState == "STRAFE_LEFT" or movementState == "STRAFE_RIGHT") and 1 or 0)
        update("leftStrafe", movementState == "STRAFE_LEFT" and 1 or 0)
        update("rightStrafe", movementState == "STRAFE_RIGHT" and 1 or 0)
        profile.movementSamples = math.min(profile.movementSamples + 1, 20000)
        profile.movementStateStats[movementState] = math.min((tonumber(profile.movementStateStats[movementState]) or 0) + 1, 20000)
        profile.movementFacingStats[facingState] = math.min((tonumber(profile.movementFacingStats[facingState]) or 0) + 1, 20000)
        profile.movementFacing = facingState

        local previousState = profile.movementLastState
        if previousState and previousState ~= movementState and now - (tonumber(profile.movementLastAt) or 0) >= 0.10 then
            profile.movementChangeCount = (tonumber(profile.movementChangeCount) or 0) + 1
            local reversed = previousState == "STRAFE_LEFT" and movementState == "STRAFE_RIGHT"
                or previousState == "STRAFE_RIGHT" and movementState == "STRAFE_LEFT"
                or previousState == "APPROACHING" and movementState == "RETREATING"
                or previousState == "RETREATING" and movementState == "APPROACHING"
            local stopStart = previousState == "STATIONARY" and movementState ~= "STATIONARY"
                or previousState ~= "STATIONARY" and movementState == "STATIONARY"
            if reversed then
                profile.movementReversalCount = (tonumber(profile.movementReversalCount) or 0) + 1
            end
            if stopStart then
                profile.movementStopStartCount = (tonumber(profile.movementStopStartCount) or 0) + 1
            end
            profile.movementReversalRate = (tonumber(profile.movementReversalRate) or 0) * 0.82 + (reversed and 0.18 or 0)

            profile.movementTransitions["ALL"] = type(profile.movementTransitions["ALL"]) == "table" and profile.movementTransitions["ALL"] or {}
            profile.movementTransitions[range] = type(profile.movementTransitions[range]) == "table" and profile.movementTransitions[range] or {}
            local previousSequenceEntry = profile.movementSequence[#profile.movementSequence]
            local previousPreviousEntry = profile.movementSequence[#profile.movementSequence - 1]
            local previousSequenceAge = previousSequenceEntry and wallNow - (tonumber(previousSequenceEntry.time) or 0) or math.huge
            local previousPreviousAge = previousPreviousEntry and wallNow - (tonumber(previousPreviousEntry.time) or 0) or math.huge
            if previousSequenceEntry and previousPreviousEntry and previousSequenceAge <= 12 and previousPreviousAge <= 12 then
                local patternKey = tostring(previousPreviousEntry.state) .. ">" .. tostring(previousSequenceEntry.state)
                profile.movementPatternTransitions["ALL"] = type(profile.movementPatternTransitions["ALL"]) == "table" and profile.movementPatternTransitions["ALL"] or {}
                profile.movementPatternTransitions[range] = type(profile.movementPatternTransitions[range]) == "table" and profile.movementPatternTransitions[range] or {}
                for _, rangeKey in ipairs({"ALL", range}) do
                    local rangePatterns = profile.movementPatternTransitions[rangeKey]
                    rangePatterns[patternKey] = type(rangePatterns[patternKey]) == "table" and rangePatterns[patternKey] or {}
                    local patternTransition = rangePatterns[patternKey][movementState]
                    if type(patternTransition) ~= "table" then
                        patternTransition = {count = 0, lastSeen = wallNow}
                        rangePatterns[patternKey][movementState] = patternTransition
                    end
                    patternTransition.count = math.min((tonumber(patternTransition.count) or 0) + 1, 10000)
                    patternTransition.lastSeen = wallNow
                end
            end

            for _, rangeKey in ipairs({"ALL", range}) do
                local rangeTransitions = profile.movementTransitions[rangeKey]
                rangeTransitions[previousState] = type(rangeTransitions[previousState]) == "table" and rangeTransitions[previousState] or {}
                local transition = rangeTransitions[previousState][movementState]
                if type(transition) ~= "table" then
                    transition = {count = 0, lastSeen = wallNow}
                    rangeTransitions[previousState][movementState] = transition
                end
                transition.count = math.min((tonumber(transition.count) or 0) + 1, 10000)
                transition.lastSeen = wallNow
            end

            table.insert(profile.movementSequence, {
                state = movementState,
                from = previousState,
                range = range,
                facing = facingState,
                time = wallNow,
            })
            while #profile.movementSequence > 18 do
                table.remove(profile.movementSequence, 1)
            end
        elseif not previousState then
            table.insert(profile.movementSequence, {
                state = movementState,
                from = "NONE",
                range = range,
                facing = facingState,
                time = wallNow,
            })
        end

        if not previousState or previousState == movementState or now - (tonumber(profile.movementLastAt) or 0) >= 0.10 then
            profile.movementLastState = movementState
            profile.movementLastRange = range
            profile.movementLastAt = now
            profile.movementLastFacing = facingState
        end

        update("airborne", airborne and 1 or 0)
        if previousState and airborne and not profile.movementLastAirborne then
            profile.movementJumpCount = (tonumber(profile.movementJumpCount) or 0) + 1
            local previousJumpAt = tonumber(profile.movementLastJumpAt) or 0
            if previousJumpAt > 0 then
                local jumpInterval = math.clamp(now - previousJumpAt, 0.15, 20)
                local oldInterval = tonumber(profile.movementJumpInterval) or jumpInterval
                profile.movementJumpInterval = oldInterval * 0.75 + jumpInterval * 0.25
            end
            profile.movementLastJumpAt = now
        elseif previousState and not airborne and profile.movementLastAirborne then
            profile.movementLandingCount = (tonumber(profile.movementLandingCount) or 0) + 1
        end
        profile.movementLastAirborne = airborne
    else
        profile.movementLastState = nil
        profile.movementLastRange = nil
        profile.movementLastAt = 0
        profile.movementSequence = {}
        profile.movementLastAirborne = airborne
    end

    update("closeRange", distance <= 5 and 1 or 0)
    update("engageRange", distance > 5 and distance <= config.engageDistance + 2 and 1 or 0)
    update("extendedRange", distance > config.engageDistance + 2 and 1 or 0)
    local preferredRange = tonumber(profile.preferredAttackRange) or distance
    profile.preferredAttackRange = preferredRange + (distance - preferredRange) * alpha

    if state.targetBlocking ~= nil then
        update("blocking", state.targetBlocking and 1 or 0)
    end
    if state.targetAttacking ~= nil then
        update("attacking", state.targetAttacking and 1 or 0)
    end
    update("dodging", state.targetDodging and os.clock() <= state.targetDodgeUntil and 1 or 0)

    if movementState ~= "UNKNOWN" then
        local predictedMovement, movementConfidence, movementSamplesSeen = state.getPredictedOpponentMovement(target)
        profile.predictedMovementState = predictedMovement or "UNKNOWN"
        profile.movementPredictionConfidence = movementConfidence or 0
        profile.movementPredictionSamples = movementSamplesSeen or 0
        profile.movementPredictionAt = now
        profile.movementPredictionFrom = movementState
    else
        profile.predictedMovementState = "UNKNOWN"
        profile.movementPredictionConfidence = 0
        profile.movementPredictionSamples = 0
        profile.movementPredictionAt = 0
        profile.movementPredictionFrom = nil
    end

    profile.samples += 1
    profile.lastSeen = os.clock()
    if profile.samples > 12000 then
        profile.samples = 12000
    end
end
function state.recordOpponentAttack(target, attackInfo, distance)
    local key = state.getTargetProfileKey(target)
    if not key then return end

    local profile = state.opponentProfiles[key]
    if not profile then
        state.updateOpponentProfile(target)
        profile = state.opponentProfiles[key]
    end
    if not profile then return end

    local now = os.clock()
    local previousAt = tonumber(profile.lastAttackAt) or 0
    if previousAt > 0 then
        local interval = math.clamp(now - previousAt, 0.08, 12)
        local oldInterval = tonumber(profile.averageAttackInterval) or interval
        profile.averageAttackInterval = oldInterval * 0.72 + interval * 0.28
        profile.attackFrequency = math.clamp(0.72 / math.max(profile.averageAttackInterval, 0.12), 0, 1)
    end

    profile.attackCount = (tonumber(profile.attackCount) or 0) + 1
    profile.lastAttackAt = now
    local oldRange = tonumber(profile.preferredAttackRange) or distance
    profile.preferredAttackRange = oldRange * 0.82 + distance * 0.18

    profile.attackSignatures = type(profile.attackSignatures) == "table" and profile.attackSignatures or {}
    local signature = tostring(attackInfo and attackInfo.identifier or "UNKNOWN_ATTACK")
    local signatureStats = profile.attackSignatures[signature]
    if not signatureStats then
        local signatureCount = 0
        for _ in pairs(profile.attackSignatures) do
            signatureCount += 1
        end
        if signatureCount >= 12 then
            local oldestName
            local oldestAt = math.huge
            for name, value in pairs(profile.attackSignatures) do
                local seenAt = tonumber(value.lastSeen) or 0
                if seenAt < oldestAt then
                    oldestAt = seenAt
                    oldestName = name
                end
            end
            if oldestName then
                profile.attackSignatures[oldestName] = nil
            end
        end
        signatureStats = {count = 0, lastSeen = now}
        profile.attackSignatures[signature] = signatureStats
    end

    signatureStats.count = (tonumber(signatureStats.count) or 0) + 1
    signatureStats.lastSeen = now

    local animationKind = tostring(attackInfo and attackInfo.animationKind or "UNKNOWN")
    signatureStats.animationKind = animationKind
    signatureStats.animationId = tostring(attackInfo and attackInfo.animationId or "")
    signatureStats.moveName = tostring(attackInfo and attackInfo.animationMoveName or attackInfo and attackInfo.animationName or "Unknown move")
    signatureStats.style = tostring(attackInfo and attackInfo.animationStyle or "UNKNOWN")
    profile.attackKinds = type(profile.attackKinds) == "table" and profile.attackKinds or {}
    profile.attackKinds[animationKind] = (tonumber(profile.attackKinds[animationKind]) or 0) + 1

    profile.attackSequence = type(profile.attackSequence) == "table" and profile.attackSequence or {}
    profile.attackTransitions = type(profile.attackTransitions) == "table" and profile.attackTransitions or {}
    local previousSignature = profile.lastAttackSignature
    if previousSignature then
        local transitionKey = previousSignature .. "->" .. signature
        local transition = profile.attackTransitions[transitionKey] or {count = 0, lastSeen = now}
        transition.count = (tonumber(transition.count) or 0) + 1
        transition.lastSeen = now
        profile.attackTransitions[transitionKey] = transition

        if previousSignature == signature then
            profile.repeatAttackCount = (tonumber(profile.repeatAttackCount) or 0) + 1
            profile.repeatAttackRate = (tonumber(profile.repeatAttackRate) or 0) * 0.72 + 0.28
        else
            profile.repeatAttackCount = 0
            profile.repeatAttackRate = (tonumber(profile.repeatAttackRate) or 0) * 0.72
        end
    end

    table.insert(profile.attackSequence, {signature = signature, time = now})
    while #profile.attackSequence > 10 do
        table.remove(profile.attackSequence, 1)
    end
    profile.lastAttackSignature = signature

    local transitionCount = 0
    for _ in pairs(profile.attackTransitions) do
        transitionCount += 1
    end
    if transitionCount > 24 then
        local oldestKey
        local oldestAt = math.huge
        for keyName, transition in pairs(profile.attackTransitions) do
            local seenAt = tonumber(transition.lastSeen) or 0
            if seenAt < oldestAt then
                oldestAt = seenAt
                oldestKey = keyName
            end
        end
        if oldestKey then profile.attackTransitions[oldestKey] = nil end
    end

    state.attackRecognition.detected += 1
    state.attackRecognition.lastCue = signature

    if attackInfo and attackInfo.source == "ANIMATION" then
        state.attackRecognition.animationCues += 1
    else
        state.attackRecognition.attributeCues += 1
    end

    if attackInfo and attackInfo.confidence and attackInfo.confidence < 0.6 then
        state.attackRecognition.genericCues += 1
    end
end

function state.getPredictedOpponentAttack(target)
    local profile = state.opponentProfiles[state.getTargetProfileKey(target)]
    local previousSignature = profile and profile.lastAttackSignature
    local transitions = profile and profile.attackTransitions
    local lastAttackAt = tonumber(profile and profile.lastAttackAt) or 0
    local now = os.clock()
    if not previousSignature or type(transitions) ~= "table" or now < lastAttackAt or now - lastAttackAt > 2.2 then
        return nil, 0, nil, 0
    end

    local prefix = previousSignature .. "->"
    local total = 0
    local bestCount = 0
    local bestSignature

    for transitionKey, transition in pairs(transitions) do
        if type(transitionKey) == "string" and type(transition) == "table"
            and string.sub(transitionKey, 1, #prefix) == prefix then
            local age = now - (tonumber(transition.lastSeen) or now)
            local count = math.max(0, tonumber(transition.count) or 0) * math.exp(-math.max(age, 0) / 90)
            total += count
            if count > bestCount then
                bestCount = count
                bestSignature = string.sub(transitionKey, #prefix + 1)
            end
        end
    end

    if total < 2.5 or not bestSignature then
        return nil, 0, nil, total
    end

    local confidence = bestCount / total
    local signatureInfo = profile.attackSignatures and profile.attackSignatures[bestSignature]
    return bestSignature, confidence, signatureInfo, total
end

function state.chooseOpponentStrategy(target, distance)
    local profile = state.opponentProfiles[state.getTargetProfileKey(target)]
    if not profile then
        return "PRESSURE", "no established opponent tendencies"
    end

    local blocking = state.targetBlocking == true or (tonumber(profile.blocking) or 0) >= 0.62
    local attacking = state.targetAttacking == true
    local dodging = state.targetDodging or (tonumber(profile.dodging) or 0) >= 0.35
    local retreating = tonumber(profile.retreating) or 0
    local strafing = tonumber(profile.strafing) or 0
    local predictedMovement = tostring(profile.predictedMovementState or "UNKNOWN")
    local movementConfidence = tonumber(profile.movementPredictionConfidence) or 0
    local movementReversalRate = tonumber(profile.movementReversalRate) or 0
    local movementFacingStats = type(profile.movementFacingStats) == "table" and profile.movementFacingStats or {}
    local movementFacingTotal = 0
    for _, count in pairs(movementFacingStats) do
        movementFacingTotal += math.max(0, tonumber(count) or 0)
    end
    local facingAwayRate = (tonumber(movementFacingStats.FACING_AWAY) or 0) / math.max(movementFacingTotal, 1)
    local sideOnRate = (tonumber(movementFacingStats.SIDE_ON) or 0) / math.max(movementFacingTotal, 1)
    local movementSamples = tonumber(profile.movementSamples) or 0
    local attackFrequency = tonumber(profile.attackFrequency) or 0
    local preferredRange = tonumber(profile.preferredAttackRange) or distance
    local predictedSignature, predictedConfidence, predictedInfo, transitionSamples = state.getPredictedOpponentAttack(target)
    local predictedKind = string.upper(tostring(predictedInfo and predictedInfo.animationKind or "UNKNOWN"))
    local dominantAttackShare = 0
    local attackCount = tonumber(profile.attackCount) or 0

    for _, signature in pairs(profile.attackSignatures or {}) do
        dominantAttackShare = math.max(dominantAttackShare, (tonumber(signature.count) or 0) / math.max(attackCount, 1))
    end

    local attackSequence = profile.attackSequence or {}
    local repeatedSequence = #attackSequence >= 4
        and attackSequence[#attackSequence].signature == attackSequence[#attackSequence - 1].signature
        and attackSequence[#attackSequence - 1].signature == attackSequence[#attackSequence - 2].signature
    local predictableAttack = attackCount >= 4
        and (dominantAttackShare >= 0.44 or repeatedSequence or (tonumber(profile.repeatAttackRate) or 0) >= 0.3)

    if blocking and distance <= config.skillDefaultMaxRanges[4] then
        return "GUARD_BREAK", "opponent frequently blocks"
    end

    if attacking and distance <= config.blockRange then
        return "DEFEND_AND_COUNTER", "incoming attack pattern detected"
    end

    if predictedSignature and transitionSamples >= 3 and predictedConfidence >= 0.64 then
        if predictedKind == "M1" then
            return "PREDICT_M1_CHAIN", string.format("next attack is %.0f%% likely from the learned sequence", predictedConfidence * 100)
        elseif predictedKind ~= "UNKNOWN" then
            return "PREDICT_SPECIAL", string.format("next move is %.0f%% likely from the learned sequence", predictedConfidence * 100)
        end
    end

    if movementSamples >= 18 and facingAwayRate >= 0.48 and distance <= config.maxChaseDistance then
        return "INTERCEPT", "movement history shows frequent back-turning; close the escape angle"
    end

    if movementSamples >= 18 and sideOnRate >= 0.58 and strafing >= 0.36 and distance <= config.maxChaseDistance then
        return "LEAD_STRAFER", "opponent frequently repositions side-on; lead their movement lane"
    end

    if movementConfidence >= 0.56 and predictedMovement == "STRAFE_LEFT" and distance <= config.maxChaseDistance then
        return "LEAD_STRAFER", "movement history predicts a left strafe"
    elseif movementConfidence >= 0.56 and predictedMovement == "STRAFE_RIGHT" and distance <= config.maxChaseDistance then
        return "LEAD_STRAFER", "movement history predicts a right strafe"
    elseif movementConfidence >= 0.60 and predictedMovement == "APPROACHING" and distance <= config.blockRange + 3 then
        return "COUNTER_APPROACH", "movement history predicts an approach; prepare to intercept"
    elseif movementConfidence >= 0.56 and predictedMovement == "RETREATING" and distance > config.attackRange then
        return "INTERCEPT", "movement history predicts a retreat"
    elseif movementConfidence >= 0.62 and predictedMovement == "STATIONARY" and movementReversalRate >= 0.28 then
        return "PRESSURE_FEINT", "opponent often stops after changing direction"
    end

    if dodging and distance > 5 then
        return "INTERCEPT", "opponent is using evasive dashes"
    end

    if retreating >= 0.52 and distance > config.attackRange then
        return "INTERCEPT", "opponent frequently retreats"
    end

    if strafing >= 0.48 and distance <= config.maxChaseDistance then
        return "LEAD_STRAFER", "opponent frequently changes lateral direction"
    end

    if predictableAttack and attackFrequency >= 0.24 then
        return "PUNISH_PATTERN", "opponent repeats a dominant attack or sequence"
    end

    if attackFrequency >= 0.48 and distance <= config.blockRange + 2 then
        return "COUNTER_READY", "opponent has a high attack cadence"
    end

    if preferredRange <= 5 and distance > 6.5 then
        return "CLOSE_PRESSURE", "opponent prefers close-range exchanges"
    end

    return "PRESSURE", "standard pressure based on current range"
end

local function manualMovementActive()
    if not config.respectPlayerMovement then
        state.manualMovementActive = false
        return false
    end

    local active = os.clock() < state.manualMovementUntil
        or state.gamepadMoveVector.Magnitude >= config.gamepadMoveDeadzone

    if not active then
        for _ in pairs(state.manualMovementKeys) do
            active = true
            break
        end
    end

    state.manualMovementActive = active
    return active
end

function state.getMovementIntent()
    local x = (state.manualMovementKeys.D and 1 or 0) - (state.manualMovementKeys.A and 1 or 0)
    local z = (state.manualMovementKeys.W and 1 or 0) - (state.manualMovementKeys.S and 1 or 0)

    if state.gamepadMoveVector.Magnitude >= config.gamepadMoveDeadzone then
        x = state.gamepadMoveVector.X
        z = state.gamepadMoveVector.Y
    end

    if math.abs(x) < 0.12 and math.abs(z) < 0.12 then
        if os.clock() < state.manualMovementUntil then
            return state.lastMovementIntent or "AUTO"
        end
        return "AUTO"
    end

    local intent

    if math.abs(z) >= math.abs(x) then
        intent = z > 0 and "PRESSURE" or "RETREAT"
    elseif x < 0 then
        intent = "STRAFE LEFT"
    else
        intent = "STRAFE RIGHT"
    end

    state.lastMovementIntent = intent
    return intent
end

function state.getRangeBucket(distance)
    if distance <= 5 then
        return "CLOSE"
    elseif distance <= config.engageDistance + 2 then
        return "ENGAGE"
    end
    return "EXTENDED"
end

function state.createMetricBucket(source)
    source = type(source) == "table" and source or {}
    return {
        attempts = tonumber(source.attempts) or 0,
        hits = tonumber(source.hits) or tonumber(source.successes) or 0,
        misses = tonumber(source.misses) or tonumber(source.failures) or 0,
        damage = tonumber(source.damage) or 0,
    }
end

function state.getMetricRate(stats)
    if not stats then return 0.5 end
    local attempts = tonumber(stats.attempts) or 0
    local hits = tonumber(stats.hits) or 0
    return (hits + 1) / (attempts + 2)
end

getDefenseRate = function(stats)
    if not stats then return 0.5 end
    local attempts = tonumber(stats.attempts) or 0
    local successes = tonumber(stats.successes) or 0
    return (successes + 1) / (attempts + 2)
end

function state.targetState(target)
    if not state.targetAlive(target) then return "dead" end

    local character = target.Character
    local now = os.clock()
    if state.targetStateCacheTarget == target
        and state.targetStateCacheCharacter == character
        and now < state.targetStateCacheUntil then
        return state.targetStateCacheValue
    end

    local humanoid = state.getHumanoid(character)
    local root = state.getRoot(character)
    local downed = false

    for name, value in pairs(character:GetAttributes()) do
        local lowerName = tostring(name):lower()
        if lowerName:find("ragdoll", 1, true) or lowerName:find("knocked", 1, true) or lowerName:find("downed", 1, true) then
            if value == true
                or type(value) == "number" and value > 0
                or type(value) == "string" and (value:lower() == "true" or value:lower() == "1" or value:lower() == "active" or value:lower() == "downed" or value:lower() == "ragdolled") then
                downed = true
                break
            end
        end
    end

    if not downed then
        for _, object in ipairs(character:GetDescendants()) do
            local name = object.Name:lower()
            if (name:find("ragdoll", 1, true) or name:find("knocked", 1, true) or name:find("downed", 1, true))
                and (object:IsA("BoolValue") or object:IsA("NumberValue") or object:IsA("IntValue") or object:IsA("StringValue")) then
                local value = object.Value
                if value == true
                    or type(value) == "number" and value > 0
                    or type(value) == "string" and (value:lower() == "true" or value:lower() == "1" or value:lower() == "active" or value:lower() == "downed" or value:lower() == "ragdolled") then
                    downed = true
                    break
                end
            end
        end
    end

    local result
    if downed or humanoid.PlatformStand or humanoid:GetState() == Enum.HumanoidStateType.Physics or root.CFrame.UpVector.Y < 0.5 then
        result = "downed"
    else
        local humanoidState = humanoid:GetState()
        if humanoidState == Enum.HumanoidStateType.Jumping or humanoidState == Enum.HumanoidStateType.Freefall then
            result = "airborne"
        else
            result = "standing"
        end
    end

    state.targetStateCacheTarget = target
    state.targetStateCacheCharacter = character
    state.targetStateCacheUntil = now + 0.13
    state.targetStateCacheValue = result
    return result
end

function state.getLearningContext(target)
    local mechanics = state.getCharacterCombatStats(target and target.Character)
    if state.targetDodging and os.clock() <= state.targetDodgeUntil then
        return "DODGING"
    end

    if state.targetBlocking == true or mechanics and mechanics.blocking then
        return "BLOCKING"
    end

    if mechanics and mechanics.guardRecovery then
        return "GUARD_RECOVERY"
    end

    if target and state.lastConfirmedDamageCharacter == target.Character
        and os.clock() - (tonumber(state.lastConfirmedDamageAt) or 0) <= config.recentHitStunGrace then
        return "STUNNED"
    end

    if os.clock() <= state.counterOpportunityUntil then
        return "RECOVERY"
    end

    local targetMode = state.targetState(target)
    if targetMode == "airborne" then
        return "AIRBORNE"
    elseif targetMode == "downed" then
        return "DOWNED"
    end

    local tracking = state.getTargetTracking(target)
    if tracking then
        if tracking.movement == "RETREATING" then
            return "RETREATING"
        elseif tracking.movement == "APPROACHING" then
            return "APPROACHING"
        elseif tracking.movement == "STRAFING" or tracking.movement == "STRAFING LEFT" or tracking.movement == "STRAFING RIGHT" then
            return "STRAFING"
        end
    end

    return "GROUNDED"
end

function state.getOpponentCombatState(target, distance)
    if not state.targetAlive(target) then return "UNAVAILABLE" end
    if state.counterTarget == target and os.clock() <= state.counterActiveUntil then return "COUNTERING" end

    local character = target.Character
    local mechanics = state.getCharacterCombatStats(character)
    local physicalState = state.targetState(target)
    if physicalState == "downed" then return "DOWNED" end
    if physicalState == "airborne" then return "AIRBORNE" end
    if state.targetDodging and os.clock() <= state.targetDodgeUntil then return "DODGING" end
    if state.targetBlocking == true or mechanics and mechanics.blocking then return "BLOCKING" end
    if mechanics and mechanics.guardRecovery then return "GUARD_RECOVERY" end
    if character == state.lastConfirmedDamageCharacter
        and os.clock() - (tonumber(state.lastConfirmedDamageAt) or 0) <= config.recentHitStunGrace then
        return "STUNNED"
    end
    if state.targetAttacking == true or mechanics and (mechanics.comboActive or mechanics.holdingM1 or mechanics.damageRecent and mechanics.didDamage) then
        return "ATTACKING"
    end
    if os.clock() <= state.counterOpportunityUntil then return "RECOVERING" end

    local tracking = state.getTargetTracking(target)
    if tracking then
        if tracking.movement == "RETREATING" then return "RETREATING" end
        if tracking.movement == "STRAFING" or tracking.movement == "STRAFING LEFT" or tracking.movement == "STRAFING RIGHT" then
            return "STRAFING"
        end
        if tracking.movement == "APPROACHING" then return "APPROACHING" end
    end

    return "NEUTRAL"
end

function state.refreshNPCTargets()
    if not config.includeNPCs or os.clock() - state.lastNPCScan < config.npcScanInterval then
        return
    end

    state.lastNPCScan = os.clock()

    local refreshed = {}
    local count = 0
    local scanFolders = {}

    for _, folderName in ipairs({"Live", "NPCs", "Npcs", "NPC", "Dummies", "Enemies", "TrainingDummies"}) do
        local folder = Workspace:FindFirstChild(folderName)
        if folder then
            table.insert(scanFolders, folder)
        end
    end

    if #scanFolders == 0 then
        table.insert(scanFolders, Workspace)
    end

    for _, folder in ipairs(scanFolders) do
        for _, object in ipairs(folder:GetChildren()) do
            if object:IsA("Model")
                and object ~= localPlayer.Character
                and not Players:GetPlayerFromCharacter(object) then

                local humanoid = state.getHumanoid(object)
                local root = state.getRoot(object)

                if humanoid and humanoid.Health > 0 and root then
                    local target = state.npcTargets[object]

                    if not target then
                        target = {
                            Name = object.Name,
                            Character = object,
                            UserId = object,
                            IsNPC = true,
                        }
                    end

                    target.Name = object.Name
                    refreshed[object] = target
                    count += 1
                end
            end
        end
    end

    state.npcTargets = refreshed

    if count ~= state.lastNPCCount then
        state.lastNPCCount = count
        state.log("NPC SCAN | available=" .. count)
    end
end

function state.findTarget()
    local myRoot = state.getRoot(localPlayer.Character)
    if not myRoot then return nil, math.huge end

    local currentTarget = state.target
    local labOnly = config.comboLabEnabled and state.comboLab.enabled and config.comboLabNpcOnly
    local now = os.clock()

    local function targetAvailable(target)
        if not state.targetAlive(target) then return false end

        local targetId = state.getTargetId(target)
        local unreachableUntil = state.unreachableTargets[targetId] or 0
        return now >= unreachableUntil
    end

    local function nearestTarget(candidates, maxDistance)
        local bestTarget
        local bestDistance = maxDistance

        for _, candidate in pairs(candidates) do
            if targetAvailable(candidate) then
                local distance = state.distTo(candidate)
                if distance < bestDistance then
                    bestTarget = candidate
                    bestDistance = distance
                end
            end
        end

        return bestTarget, bestDistance
    end

    if labOnly then
        if targetAvailable(currentTarget) and state.isNPCTarget(currentTarget) then
            local currentDistance = state.distTo(currentTarget)
            if currentDistance <= config.maxChaseDistance then
                return currentTarget, currentDistance
            end
        end

        state.refreshNPCTargets()
        if not config.includeNPCs then return nil, math.huge end

        local npcList = {}
        for _, npc in pairs(state.npcTargets) do
            table.insert(npcList, npc)
        end

        local npcTarget, npcDistance = nearestTarget(npcList, config.maxSearch)
        if npcTarget then
            state.lockedTarget = npcTarget
        end
        return npcTarget, npcDistance
    end

    if targetAvailable(state.aggroTarget) and state.distTo(state.aggroTarget) <= config.maxChaseDistance then
        return state.aggroTarget, state.distTo(state.aggroTarget)
    end
    if state.aggroTarget and not state.targetAlive(state.aggroTarget) then
        state.aggroTarget = nil
    end

    if targetAvailable(state.lockedTarget) and state.distTo(state.lockedTarget) <= config.maxChaseDistance then
        return state.lockedTarget, state.distTo(state.lockedTarget)
    end
    if state.lockedTarget and not state.targetAlive(state.lockedTarget) then
        state.lockedTarget = nil
    end

    local lockedPlayer
    local lockedPlayerDistance = math.huge
    if targetAvailable(currentTarget) and not state.isNPCTarget(currentTarget) then
        local currentDistance = state.distTo(currentTarget)
        if currentDistance <= config.maxChaseDistance then
            lockedPlayer = currentTarget
            lockedPlayerDistance = currentDistance
        end
    end

    local playerCandidates = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= localPlayer and not (localPlayer.Team and player.Team == localPlayer.Team) then
            table.insert(playerCandidates, player)
        end
    end

    local playerTarget, playerDistance = nearestTarget(playerCandidates, config.maxSearch)
    local priorityThreat
    for _, threat in ipairs(state.teamThreats) do
        if threat.attacking and targetAvailable(threat.player) then
            priorityThreat = threat
            break
        end
    end

    if priorityThreat and not (lockedPlayer == state.target and state.targetAttacking == true) then
        playerTarget = priorityThreat.player
        playerDistance = priorityThreat.distance
    end

    if lockedPlayer then
        if not playerTarget or playerTarget == lockedPlayer then
            return lockedPlayer, lockedPlayerDistance
        end

        local keepsLock = lockedPlayerDistance <= playerDistance + config.trackingSwitchDistanceMargin
            or lockedPlayerDistance <= playerDistance * config.trackingSwitchDistanceRatio
        local switchingToAttacker = priorityThreat and priorityThreat.player == playerTarget
            and not (lockedPlayer == state.target and state.targetAttacking == true)
            and playerDistance <= lockedPlayerDistance + 8

        if keepsLock and not switchingToAttacker then
            return lockedPlayer, lockedPlayerDistance
        end

        state.targetSwitchCount += 1
        state.lastTargetSwitchAt = now
        state.targetTracking = nil
        state.log(string.format("TARGET SWITCH | old=%s %.1f studs | new=%s %.1f studs", lockedPlayer.Name, lockedPlayerDistance, playerTarget.Name, playerDistance))
        return playerTarget, playerDistance
    end

    if playerTarget then
        return playerTarget, playerDistance
    end

    if not config.includeNPCs then
        return nil, math.huge
    end

    if targetAvailable(currentTarget) and state.isNPCTarget(currentTarget) then
        local currentDistance = state.distTo(currentTarget)
        if currentDistance <= config.maxChaseDistance then
            return currentTarget, currentDistance
        end
    end

    state.refreshNPCTargets()

    local npcList = {}
    for _, npc in pairs(state.npcTargets) do
        table.insert(npcList, npc)
    end

    return nearestTarget(npcList, config.maxSearch)
end

function state.hasLineOfSight(target)
    local now = os.clock()

    if state.visibilityTarget == target and now - state.visibilityAt < config.visibilityCacheTime then
        return state.visibilityValue
    end

    local myCharacter = localPlayer.Character
    local targetCharacter = target and target.Character
    local myRoot = state.getRoot(myCharacter)
    local targetRoot = state.getRoot(targetCharacter)

    if not myRoot or not targetRoot then
        state.visibilityTarget = target
        state.visibilityAt = now
        state.visibilityValue = false
        return false
    end

    local myHead = myCharacter:FindFirstChild("Head") or myRoot
    local targetHead = targetCharacter:FindFirstChild("Head") or targetRoot
    local exclusions = {myCharacter, targetCharacter}
    local direction = targetHead.Position - myHead.Position
    local result

    for _ = 1, 5 do
        raycastParams.FilterDescendantsInstances = exclusions
        result = Workspace:Raycast(myHead.Position, direction, raycastParams)
        if not result then break end

        local hit = result.Instance
        if hit:IsA("BasePart") and (not hit.CanCollide or hit.Transparency >= config.pathTransparentPassThrough) then
            table.insert(exclusions, hit)
        else
            break
        end
    end

    state.visibilityTarget = target
    state.visibilityAt = now
    state.visibilityValue = result == nil
    raycastParams.FilterDescendantsInstances = {myCharacter, targetCharacter}

    return state.visibilityValue
end

state.raycastCollidable = function(origin, direction, target)
    local exclusions = {localPlayer.Character, target and target.Character}

    for _ = 1, 12 do
        raycastParams.FilterDescendantsInstances = exclusions
        local result = Workspace:Raycast(origin, direction, raycastParams)
        if not result then
            raycastParams.FilterDescendantsInstances = {localPlayer.Character, target and target.Character}
            return nil
        end

        local hit = result.Instance
        if hit:IsA("BasePart") and (not hit.CanCollide or hit.Transparency >= config.pathTransparentPassThrough) then
            table.insert(exclusions, hit)
        else
            raycastParams.FilterDescendantsInstances = {localPlayer.Character, target and target.Character}
            return result
        end
    end

    raycastParams.FilterDescendantsInstances = {localPlayer.Character, target and target.Character}
    return nil
end

local function inspectSideDashPath(root, direction, target)
    local sideAxis = Vector3.new(-direction.Z, 0, direction.X)
    local clearance = config.dodgeTravelDistance
    local originOffset = Vector3.new(0, 1, 0)

    for _, offset in ipairs({-0.8, 0, 0.8}) do
        local origin = root.Position + originOffset + sideAxis * offset
        local obstacle = state.raycastCollidable(origin, direction * config.dodgeTravelDistance, target)
        if obstacle then
            clearance = math.min(clearance, (obstacle.Position - origin).Magnitude)
        end
    end

    local destination = root.Position + direction * config.dodgeTravelDistance
    local safeFloor = true
    local lowestFloorY = math.huge

    for _, offset in ipairs({-0.8, 0, 0.8}) do
        local floorHit = state.raycastCollidable(
            destination + sideAxis * offset + Vector3.new(0, 3.5, 0),
            Vector3.new(0, -9, 0),
            target
        )
        if not floorHit or floorHit.Position.Y < root.Position.Y - config.dodgeFloorDropLimit then
            safeFloor = false
            break
        end
        lowestFloorY = math.min(lowestFloorY, floorHit.Position.Y)
    end

    return clearance >= config.dodgeMinClearance and safeFloor, clearance, lowestFloorY
end

local function getAttackAimLeadTime(target)
    local distance = state.distTo(target)
    local tracking = state.getTargetTracking(target)
    local profileKey = target and state.getTargetProfileKey(target)
    local profile = profileKey and state.opponentProfiles[profileKey]
    local leadTime = config.attackAimLeadTime

    if distance > 5.5 then
        leadTime = tracking and math.clamp(0.035 + tracking.horizontalSpeed * 0.0009, 0.035, 0.075) or 0.035
    end

    local reversalRate = tonumber(profile and profile.movementReversalRate) or 0
    leadTime *= 1 - math.clamp(reversalRate * 0.55, 0, 0.45)
    return math.clamp(leadTime, 0.008, 0.075)
end

local function cameraLockPausedFor(target)
    return os.clock() < state.cameraLockPauseUntil
        and (not state.cameraLockPauseTarget or state.cameraLockPauseTarget == target)
end

local function suspendCameraLock(target, duration, reason)
    state.cameraLockPauseTarget = target
    state.cameraLockPauseReason = reason or "reposition"
    state.cameraLockPauseUntil = math.max(state.cameraLockPauseUntil, os.clock() + (duration or config.guardFlankCameraPause))
end

local function restoreCameraLock(target)
    if target and state.cameraLockPauseTarget ~= target then return end
    state.cameraLockPauseUntil = 0
    state.cameraLockPauseTarget = nil
    state.cameraLockPauseReason = nil
end

function state.faceTarget(target, requestedLeadTime)
    if manualMovementActive() or cameraLockPausedFor(target) or state.isLocalRagdolled() or state.isLocalRagdollRecovering() then return end

    local myRoot = state.getRoot(localPlayer.Character)
    local targetRoot = target and state.getRoot(target.Character)
    if not myRoot or not targetRoot then return end

    if state.shiftLockEnabled and state.comboCameraYawTarget == target then
        local camera = Workspace.CurrentCamera
        local look = camera and Vector3.new(camera.CFrame.LookVector.X, 0, camera.CFrame.LookVector.Z)
        if look and look.Magnitude > 0.05 then
            myRoot.CFrame = CFrame.lookAt(myRoot.Position, myRoot.Position + look.Unit)
            return
        end
    end

    local predictionTime = tonumber(requestedLeadTime)
    if predictionTime == nil then
        predictionTime = getAttackAimLeadTime(target)
    end

    local predicted = predictionTime <= 0 and targetRoot.Position
        or state.getPredictedTargetPosition(target, predictionTime, false) or targetRoot.Position
    local position = Vector3.new(predicted.X, myRoot.Position.Y, predicted.Z)
    if (position - myRoot.Position).Magnitude > 0.001 then
        myRoot.CFrame = CFrame.lookAt(myRoot.Position, position)
    end
end

function state.nameMatches(name, terms)
    name = tostring(name):lower()

    for _, term in ipairs(terms) do
        if name:find(term, 1, true) then
            return true
        end
    end

    return false
end

function state.parseFlag(value)
    if type(value) == "boolean" then
        return value, true
    end

    if type(value) == "number" then
        return value > 0, true
    end

    if type(value) == "string" then
        local text = value:lower()

        if text == "true" or text == "1" or text == "active" then
            return true, true
        end

        if text == "false" or text == "0" or text == "inactive" then
            return false, true
        end
    end

    return nil, false
end

function state.inspectCharacterSignal(character, terms)
    if not character then return nil, false end

    for name, value in pairs(character:GetAttributes()) do
        if state.nameMatches(name, terms) then
            local result, valid = state.parseFlag(value)
            if valid then return result, true end
        end
    end

    for _, folderName in ipairs({"State", "States", "Status", "Values"}) do
        local folder = character:FindFirstChild(folderName)

        if folder then
            for _, object in ipairs(folder:GetChildren()) do
                if state.nameMatches(object.Name, terms)
                    and (object:IsA("BoolValue") or object:IsA("NumberValue") or object:IsA("IntValue") or object:IsA("StringValue")) then
                    local result, valid = state.parseFlag(object.Value)
                    if valid then return result, true end
                end
            end
        end
    end

    for _, object in ipairs(character:GetChildren()) do
        if state.nameMatches(object.Name, terms)
            and (object:IsA("BoolValue") or object:IsA("NumberValue") or object:IsA("IntValue") or object:IsA("StringValue")) then
            local result, valid = state.parseFlag(object.Value)
            if valid then return result, true end
        end
    end

    return nil, false
end

local function targetIsStunned(target)
    if not state.targetAlive(target) then
        return false, "target unavailable"
    end

    local now = os.clock()
    local character = target.Character

    if state.dashHitStunCharacter == character and now <= state.dashHitStunUntil then
        state.targetStunCacheTarget = target
        state.targetStunCacheAt = now
        state.targetStunCacheValue = true
        state.targetStunCacheReason = "confirmed forward dash hit"
        return true, state.targetStunCacheReason
    end

    if state.lastConfirmedDamageCharacter == character
        and now - (tonumber(state.lastConfirmedDamageAt) or 0) <= config.recentHitStunGrace then
        state.targetStunCacheTarget = target
        state.targetStunCacheAt = now
        state.targetStunCacheValue = true
        state.targetStunCacheReason = "recent confirmed hit"
        return true, state.targetStunCacheReason
    end

    if state.targetStunCacheTarget == target
        and now - state.targetStunCacheAt < config.stunCacheInterval then
        return state.targetStunCacheValue, state.targetStunCacheReason
    end

    local stunned = state.targetState(target) == "downed"
    local reason = stunned and "downed" or "no stun cue"

    if not stunned then
        local value, found = state.inspectCharacterSignal(character, {
            "stunned", "isstunned", "hitstun", "hitstunned", "stagger", "staggered", "incapacitated"
        })

        if found and value then
            stunned = true
            reason = "character stun flag"
        end
    end

    if not stunned then
        local humanoid = state.getHumanoid(character)
        local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
        if animator then
            local success, tracks = pcall(function()
                return animator:GetPlayingAnimationTracks()
            end)

            if success then
                for _, track in ipairs(tracks) do
                    local animationName = tostring(track.Name or "")
                    pcall(function()
                        if track.Animation then
                            animationName ..= " " .. tostring(track.Animation.Name)
                        end
                    end)

                    if state.nameMatches(animationName, {"stun", "stagger", "hitreact", "gettinghit", "damaged", "knockback", "hit reaction"}) then
                        stunned = true
                        reason = "stun reaction animation"
                        break
                    end
                end
            end
        end
    end

    state.targetStunCacheTarget = target
    state.targetStunCacheAt = now
    state.targetStunCacheValue = stunned
    state.targetStunCacheReason = reason
    return stunned, reason
end

function state.isComboCommitted(target)
    if state.comboCommitTarget ~= target or os.clock() > state.comboCommitUntil then
        return false
    end

    local attempt = state.activeComboAttempt
    return state.busy and attempt ~= nil and attempt.target == target and (tonumber(attempt.hits) or 0) > 0
end

function state.shouldContinueComboAfterMiss(target, attempt)
    if not attempt or (tonumber(attempt.misses) or 0) <= 0 then return true end

    local now = os.clock()
    local lastHitAt = tonumber(attempt.lastConfirmedHitAt) or 0
    local recentHit = lastHitAt > 0 and now - lastHitAt <= config.comboContinuationGrace
    local opponentState = state.getOpponentCombatState(target, state.distTo(target))

    if targetIsStunned(target) then return true end
    if opponentState == "DOWNED" or opponentState == "AIRBORNE" or opponentState == "STUNNED"
        or opponentState == "RECOVERING" or opponentState == "GUARD_RECOVERY" then
        return true
    end

    return recentHit
end

state.targetIsCountering = function(target)
    local character = target and target.Character
    if not character then return false, "no character" end

    local counterTerms = {"counter", "parry", "preysperil", "preys peril", "peril"}
    local ignoredTerms = {"cooldown", "remaining", "timer", "duration"}

    for name, value in pairs(character:GetAttributes()) do
        local lowerName = tostring(name):lower()
        local valueNamesCounter = type(value) == "string"
            and state.nameMatches(value, {"death counter", "deathcounter", "preys peril", "preysperil", "prey peril", "peril"})
        if (state.nameMatches(lowerName, counterTerms) and not state.nameMatches(lowerName, ignoredTerms)) or valueNamesCounter then
            local active, valid = state.parseFlag(value)
            if valid and active or valueNamesCounter then
                return true, tostring(name) .. (valueNamesCounter and " " .. tostring(value) or "")
            end
        end
    end

    for _, object in ipairs(character:GetDescendants()) do
        local lowerName = object.Name:lower()
        local supportedValue = object:IsA("BoolValue") or object:IsA("NumberValue") or object:IsA("IntValue") or object:IsA("StringValue")
        if supportedValue then
            local valueNamesCounter = object:IsA("StringValue")
                and state.nameMatches(object.Value, {"death counter", "deathcounter", "preys peril", "preysperil", "prey peril", "peril"})
            if (state.nameMatches(lowerName, counterTerms) and not state.nameMatches(lowerName, ignoredTerms)) or valueNamesCounter then
                local active, valid = state.parseFlag(object.Value)
                if valid and active or valueNamesCounter then
                    return true, object.Name .. (valueNamesCounter and " " .. tostring(object.Value) or "")
                end
            end
        end
    end

    local humanoid = state.getHumanoid(character)
    local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
    if animator then
        local success, tracks = pcall(function()
            return animator:GetPlayingAnimationTracks()
        end)

        if success then
            for _, track in ipairs(tracks) do
                if track.IsPlaying and (tonumber(track.WeightCurrent) or 1) > 0.05 then
                    local animationName = tostring(track.Name or "")
                    local animationId = ""
                    pcall(function()
                        if track.Animation then
                            animationName ..= " " .. tostring(track.Animation.Name)
                            animationId = tostring(track.Animation.AnimationId or "")
                        end
                    end)

                    local numericAnimationId = string.match(animationId, "%d+")
                    local knownTiming = numericAnimationId and state.knownAnimationTimings[numericAnimationId]
                    if knownTiming and knownTiming.kind == "COUNTER" then
                        return true, knownTiming.moveName or "known counter animation " .. numericAnimationId
                    end

                    if state.nameMatches(animationName, counterTerms) and not state.nameMatches(animationName, ignoredTerms) then
                        return true, animationName
                    end
                end
            end
        end
    end

    return false, "no counter signal"
end

state._targetIsCounteringUncached = state.targetIsCountering
state.targetIsCountering = function(target)
    local character = target and target.Character
    if not character then
        return state._targetIsCounteringUncached(target)
    end

    local now = os.clock()
    local cached = state.counterSignalCache[character]
    if cached and now - cached.at <= 0.10 then
        return cached.active, cached.reason
    end

    local active, reason = state._targetIsCounteringUncached(target)
    state.counterSignalCache[character] = {
        at = now,
        active = active == true,
        reason = reason,
    }
    return active, reason
end

state.getCounterType = function(reason, target)
    local normalized = tostring(reason or ""):lower():gsub("[^%w]", "")
    local characterStyle = state.getTargetCharacterStyle(target)

    if normalized:find("deathcounter", 1, true)
        or characterStyle == "SAITAMA" and normalized:find("counter", 1, true) then
        return "DEATH_COUNTER"
    end

    if normalized:find("preysperil", 1, true)
        or normalized:find("preyperil", 1, true)
        or normalized:find("peril", 1, true)
        or normalized:find("12351854556", 1, true)
        or normalized:find("herohuntercounter", 1, true)
        or normalized:find("blademastercounter", 1, true)
        or characterStyle == "HUNTER" and normalized:find("counter", 1, true)
        or characterStyle == "BLADE_MASTER" and normalized:find("counter", 1, true) then
        return "PREYS_PERIL"
    end

    return "GENERIC_COUNTER"
end

local function inspectAnimationSignals(character)
    return animationDetection:Inspect(
        character,
        state.getHumanoid,
        state.nameMatches,
        state.attackAnimationProfiles,
        config.attackImpactDefaultFraction
    )
end

local function recentGameTimestamp(character, attributeName, window)
    local stamp = tonumber(character:GetAttribute(attributeName))
    if not stamp then return false end

    local now = Workspace:GetServerTimeNow()
    return stamp <= now and now - stamp <= window
end

local function inspectCombatAttributes(character)
    if not character then return nil, false, nil, false end

    local blockingValue
    local blockingFound = false
    local attackingValue
    local attackingFound = false

    local blockingAttribute = character:GetAttribute("Blocking")
    if type(blockingAttribute) == "boolean" then
        blockingValue = blockingAttribute
        blockingFound = true
    end

    local comboStage = tonumber(character:GetAttribute("Combo")) or 0
    local comboActive = comboStage > 0 and recentGameTimestamp(character, "ComboTimer", 0.85)
    local recentDamage = character:GetAttribute("DidDamage") == true
        and recentGameTimestamp(character, "LastDamageDone", 0.75)

    if character:GetAttribute("HoldingM1") == true or comboActive or recentDamage then
        attackingValue = true
        attackingFound = true
    elseif recentGameTimestamp(character, "LastSkill", 0.65)
        or recentGameTimestamp(character, "LastDashSwing", 0.45)
        or recentGameTimestamp(character, "SpecialPressed", 0.45) then
        attackingValue = true
        attackingFound = true
    end

    for name, value in pairs(character:GetAttributes()) do
        if not blockingFound and state.nameMatches(name, {"blocking", "isblocking", "blockstate", "guarding", "isguarding"}) then
            local result, valid = state.parseFlag(value)
            if valid then
                blockingValue = result
                blockingFound = true
            end
        end

        if not attackingFound and state.nameMatches(name, {"attacking", "attackstate", "swinging", "isattacking"}) then
            local result, valid = state.parseFlag(value)
            if valid then
                attackingValue = result
                attackingFound = true
            end
        end
    end

    for _, object in ipairs(character:GetChildren()) do
        if object:IsA("BoolValue") or object:IsA("NumberValue") or object:IsA("IntValue") or object:IsA("StringValue") then
            if not blockingFound and state.nameMatches(object.Name, {"blocking", "isblocking", "blockstate", "guarding", "isguarding"}) then
                local result, valid = state.parseFlag(object.Value)
                if valid then
                    blockingValue = result
                    blockingFound = true
                end
            end

            if not attackingFound and state.nameMatches(object.Name, {"attacking", "attackstate", "swinging", "isattacking"}) then
                local result, valid = state.parseFlag(object.Value)
                if valid then
                    attackingValue = result
                    attackingFound = true
                end
            end
        end

        if blockingFound and attackingFound then
            break
        end
    end

    return blockingValue, blockingFound, attackingValue, attackingFound
end

local function getAttributeAttackInfo(character, attackingFound, attackingValue)
    if not character or attackingValue ~= true then return nil end

    local now = os.clock()
    local identifier = "ATTACK_STATE"
    local source = "ATTRIBUTE"
    local confidence = 0.82

    local comboStage = tonumber(character:GetAttribute("Combo")) or 0
    local comboActive = comboStage > 0 and recentGameTimestamp(character, "ComboTimer", 0.85)
    local recentDamage = character:GetAttribute("DidDamage") == true
        and recentGameTimestamp(character, "LastDamageDone", 0.75)

    if comboActive then
        identifier = "M1_COMBO_STAGE_" .. tostring(math.clamp(math.floor(comboStage), 1, 4))
        source = "TIMESTAMP"
        confidence = 0.94
    elseif character:GetAttribute("HoldingM1") == true then
        identifier = "HoldingM1"
        confidence = 0.90
    elseif recentDamage then
        identifier = "DAMAGE_CONFIRMED"
        source = "TIMESTAMP"
        confidence = 0.92
    else
        local stamps = {
            {"LastM1", 0.38},
            {"LastAttack", 0.45},
            {"LastPunch", 0.45},
            {"LastSkill", 0.65},
            {"LastDashSwing", 0.45},
            {"SpecialPressed", 0.45},
        }

        for _, entry in ipairs(stamps) do
            if recentGameTimestamp(character, entry[1], entry[2]) then
                identifier = entry[1]
                source = "TIMESTAMP"
                confidence = 0.88
                break
            end
        end
    end

    return {
        source = source,
        identifier = identifier,
        animationId = "",
        animationName = identifier,
        confidence = confidence,
        startedAt = now,
        lastSeen = now,
        timePosition = 0,
        length = 0,
        speed = 1,
        normalizedTime = 0,
        timeToImpact = nil,
        sampledAt = now,
    }
end

local function scanCombatSignals(target)
    local character = target and target.Character
    if not character then return nil, nil, nil end

    local now = os.clock()
    local primaryTarget = target == state.target or target == state.comboTarget
    local cacheDuration = primaryTarget and 0.055 or 0.14
    local cached = state.combatSignalCache[character]
    if cached and now - cached.at <= cacheDuration then
        return cached.blocking, cached.attacking, cached.attackInfo, cached.dodging
    end

    local blocking, blockingFound, attacking, attackingFound = inspectCombatAttributes(character)
    local animationBlocking, animationAttacking, animationInfo, animationDodging = inspectAnimationSignals(character)

    if not blockingFound and animationBlocking then
        blocking = true
    end

    local attackInfo
    if animationAttacking then
        attacking = true
        attackInfo = animationInfo
    elseif attacking == true then
        attackInfo = getAttributeAttackInfo(character, attackingFound, attacking)
    end

    state.combatSignalCache[character] = {
        at = now,
        blocking = blocking,
        attacking = attacking,
        attackInfo = attackInfo,
        dodging = animationDodging == true,
    }

    return blocking, attacking, attackInfo, animationDodging == true
end

local function getAnimationId(attackInfo)
    if not attackInfo or attackInfo.source ~= "ANIMATION" then return nil end
    local animationId = tostring(attackInfo.animationId or attackInfo.identifier or ""):match("%d+")
    if not animationId or animationDetection.ignoredAnimationIds[animationId] then return nil end
    return animationId
end

local function saveDamageThreatAnimations()
    if type(writefile) ~= "function" then return false end

    local profiles = {}
    for animationId, profile in pairs(state.damageThreatAnimations) do
        if type(profile) == "table" then
            profiles[tostring(animationId)] = {
                observations = math.max(0, tonumber(profile.observations) or 0),
                hitInstances = math.max(0, tonumber(profile.hitInstances) or 0),
                damageEvents = math.max(0, tonumber(profile.damageEvents) or 0),
                totalDamage = math.max(0, tonumber(profile.totalDamage) or 0),
                lastDamage = math.max(0, tonumber(profile.lastDamage) or 0),
                lastSeenAt = tonumber(profile.lastSeenAt) or 0,
                lastDamageAt = tonumber(profile.lastDamageAt) or 0,
                style = tostring(profile.style or "UNKNOWN"),
                moveName = tostring(profile.moveName or "Unknown move"),
                animationName = tostring(profile.animationName or ""),
                animationKind = tostring(profile.animationKind or "UNKNOWN"),
                lastDamagedInstance = tostring(profile.lastDamagedInstance or ""),
            }
        end
    end

    local success, contents = pcall(function()
        return HttpService:JSONEncode({
            version = 1,
            profiles = profiles,
        })
    end)
    if not success then
        state.log("DAMAGE THREAT SAVE FAILED | JSON encoding failed")
        return false
    end

    local written, result = pcall(writefile, config.damageThreatSaveFile, contents)
    if not written or result == false then
        state.log("DAMAGE THREAT SAVE FAILED | executor filesystem rejected file")
        return false
    end
    if state.scheduleGitHubSync then state.scheduleGitHubSync() end
    return true
end

local function scheduleDamageThreatSave()
    if state.damageThreatSaveScheduled then return end
    state.damageThreatSaveScheduled = true

    task.delay(1.0, function()
        state.damageThreatSaveScheduled = false
        if not state.destroyed then
            saveDamageThreatAnimations()
        end
    end)
end

local function loadDamageThreatAnimations()
    if type(readfile) ~= "function" then return false end

    local success, contents = pcall(readfile, config.damageThreatSaveFile)
    if not success or type(contents) ~= "string" then return false end

    local decodedOk, decoded = pcall(function()
        return HttpService:JSONDecode(contents)
    end)
    if not decodedOk or type(decoded) ~= "table" or type(decoded.profiles) ~= "table" then
        state.log("DAMAGE THREAT LOAD FAILED | invalid JSON profile file")
        return false
    end

    local loaded = 0
    for animationId, sourceProfile in pairs(decoded.profiles) do
        local numericId = tostring(animationId):match("%d+")
        if numericId and not animationDetection.ignoredAnimationIds[numericId] and type(sourceProfile) == "table" then
            state.damageThreatAnimations[numericId] = {
                observations = math.max(0, tonumber(sourceProfile.observations) or 0),
                hitInstances = math.max(0, tonumber(sourceProfile.hitInstances) or 0),
                damageEvents = math.max(0, tonumber(sourceProfile.damageEvents) or 0),
                totalDamage = math.max(0, tonumber(sourceProfile.totalDamage) or 0),
                lastDamage = math.max(0, tonumber(sourceProfile.lastDamage) or 0),
                lastSeenAt = tonumber(sourceProfile.lastSeenAt) or 0,
                lastDamageAt = tonumber(sourceProfile.lastDamageAt) or 0,
                style = tostring(sourceProfile.style or "UNKNOWN"),
                moveName = tostring(sourceProfile.moveName or "Unknown move"),
                animationName = tostring(sourceProfile.animationName or ""),
                animationKind = tostring(sourceProfile.animationKind or "UNKNOWN"),
                lastDamagedInstance = tostring(sourceProfile.lastDamagedInstance or ""),
            }
            loaded += 1
        end
    end

    state.log(string.format("DAMAGE THREAT PROFILES LOADED | %d animations | %s", loaded, config.damageThreatSaveFile))
    return true
end

local function recordThreatAnimationSeen(target, attackInfo)
    local animationId = getAnimationId(attackInfo)
    if not animationId or not target then return false end

    local playerKey = tostring(target.UserId or target.Name)
    local startedAt = tonumber(attackInfo.startedAt) or tonumber(attackInfo.eventAt) or os.clock()
    local instanceKey = animationId .. ":" .. string.format("%.3f", startedAt)
    local recent = state.recentThreatAnimationByPlayer[playerKey]
    local now = os.clock()

    if not recent or recent.instanceKey ~= instanceKey then
        local profile = state.damageThreatAnimations[animationId]
        if not profile then
            profile = {
                observations = 0,
                hitInstances = 0,
                damageEvents = 0,
                totalDamage = 0,
                lastDamage = 0,
                lastSeenAt = 0,
                lastDamageAt = 0,
                style = "UNKNOWN",
                moveName = "Unknown move",
                animationName = "",
                animationKind = "UNKNOWN",
                lastDamagedInstance = "",
            }
            state.damageThreatAnimations[animationId] = profile
        end

        profile.observations = (tonumber(profile.observations) or 0) + 1
        profile.lastSeenAt = os.time()
        profile.style = tostring(attackInfo.animationStyle or profile.style or "UNKNOWN")
        profile.moveName = tostring(attackInfo.animationMoveName or profile.moveName or "Unknown move")
        profile.animationName = tostring(attackInfo.animationName or profile.animationName or "")
        profile.animationKind = tostring(attackInfo.animationKind or profile.animationKind or "UNKNOWN")
    end

    state.recentThreatAnimationByPlayer[playerKey] = {
        instanceKey = instanceKey,
        animationId = animationId,
        startedAt = startedAt,
        seenAt = now,
        info = {
            source = "ANIMATION",
            identifier = tostring(attackInfo.identifier or animationId),
            animationId = animationId,
            animationName = tostring(attackInfo.animationName or ""),
            animationKind = tostring(attackInfo.animationKind or "UNKNOWN"),
            animationStyle = tostring(attackInfo.animationStyle or "UNKNOWN"),
            animationMoveName = tostring(attackInfo.animationMoveName or "Unknown move"),
            startedAt = startedAt,
            timePosition = tonumber(attackInfo.timePosition) or 0,
            normalizedTime = tonumber(attackInfo.normalizedTime) or 0,
        },
    }
    return true
end

local function getDamageThreatProfile(attackInfo)
    local animationId = getAnimationId(attackInfo)
    if not animationId then return nil, 0 end

    local profile = state.damageThreatAnimations[animationId]
    if type(profile) ~= "table" then return nil, 0 end

    local hitInstances = tonumber(profile.hitInstances) or 0
    if hitInstances < config.damageThreatMinimumHits then return nil, 0 end

    local observations = math.max(tonumber(profile.observations) or 0, hitInstances, 1)
    local hitRate = math.clamp(hitInstances / observations, 0, 1)
    local risk = math.clamp(0.72 + hitRate * 0.12 + math.min(0.12, (hitInstances - 1) * 0.035), 0, 0.96)
    return profile, risk
end

local function learnDamageThreatAnimation(target, damage)
    if not target or not tonumber(damage) or damage <= 0 then return false end

    local playerKey = tostring(target.UserId or target.Name)
    local _, attacking, attackInfo = scanCombatSignals(target)
    local recent = state.recentThreatAnimationByPlayer[playerKey]
    local now = os.clock()

    if (not attacking or not attackInfo or attackInfo.source ~= "ANIMATION")
        and recent and now - (tonumber(recent.seenAt) or 0) <= 0.85 then
        attackInfo = recent.info
    end

    if (not attackInfo or attackInfo.source ~= "ANIMATION") and target == state.target
        and state.targetAttackInfo and now - (tonumber(state.targetAttackInfo.lastSeen) or 0) <= 0.85 then
        attackInfo = state.targetAttackInfo
    end

    local animationId = getAnimationId(attackInfo)
    if not animationId then return false end

    local profile = state.damageThreatAnimations[animationId]
    if not profile then
        profile = {
            observations = 0,
            hitInstances = 0,
            damageEvents = 0,
            totalDamage = 0,
            lastDamage = 0,
            lastSeenAt = 0,
            lastDamageAt = 0,
            style = "UNKNOWN",
            moveName = "Unknown move",
            animationName = "",
            animationKind = "UNKNOWN",
            lastDamagedInstance = "",
        }
        state.damageThreatAnimations[animationId] = profile
    end

    local startedAt = tonumber(attackInfo.startedAt) or tonumber(attackInfo.eventAt) or now
    local instanceKey = animationId .. ":" .. string.format("%.3f", startedAt)
    if profile.lastDamagedInstance ~= instanceKey then
        profile.hitInstances = (tonumber(profile.hitInstances) or 0) + 1
        profile.lastDamagedInstance = instanceKey
    end

    profile.observations = math.max(tonumber(profile.observations) or 0, 1)
    profile.damageEvents = (tonumber(profile.damageEvents) or 0) + 1
    profile.totalDamage = (tonumber(profile.totalDamage) or 0) + damage
    profile.lastDamage = damage
    profile.lastDamageAt = os.time()
    profile.style = tostring(attackInfo.animationStyle or profile.style or "UNKNOWN")
    profile.moveName = tostring(attackInfo.animationMoveName or profile.moveName or "Unknown move")
    profile.animationName = tostring(attackInfo.animationName or profile.animationName or "")
    profile.animationKind = tostring(attackInfo.animationKind or profile.animationKind or "UNKNOWN")

    state.log(string.format("DAMAGE ANIMATION LEARNED | %s | id=%s | hits=%d | damage=%.1f | observations=%d",
        profile.moveName,
        animationId,
        tonumber(profile.hitInstances) or 0,
        damage,
        tonumber(profile.observations) or 0
    ))
    scheduleDamageThreatSave()
    return true
end

local function bindTargetAttackEvents(target)
    local humanoid = target and state.getHumanoid(target.Character)
    local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")

    if state.attackEventTarget == target and state.attackEventAnimator == animator then
        return
    end

    if state.attackEventConnection then
        state.attackEventConnection:Disconnect()
        state.attackEventConnection = nil
    end

    state.attackEventTarget = target
    state.attackEventAnimator = animator

    if not animator then
        return
    end

    state.attackEventConnection = animator.AnimationPlayed:Connect(function()
        if state.destroyed or state.target ~= target then
            return
        end

        task.defer(function()
            if state.destroyed or state.target ~= target then
                return
            end

            local blocking, attacking, attackInfo, dodging = scanCombatSignals(target)
            if dodging and state.target == target then
                state.targetDodging = true
                state.targetDodgeUntil = os.clock() + 0.14
            end
            if not attacking or not attackInfo or attackInfo.source ~= "ANIMATION" then
                return
            end

            local now = os.clock()
            local previous = state.targetAttackInfo
            local sameIdentifier = previous and previous.identifier == attackInfo.identifier
            local restarted = sameIdentifier
                and math.abs((tonumber(attackInfo.startedAt) or now) - (tonumber(previous.startedAt) or now)) > 0.06
            if sameIdentifier and not restarted
                and now - (tonumber(previous.eventAt) or tonumber(previous.startedAt) or 0) < 0.14 then
                return
            end

            attackInfo.eventAt = now
            attackInfo.sampledAt = now
            attackInfo.eventDriven = true
            state.targetBlocking = blocking
            state.targetAttacking = true
            state.targetAttackInfo = attackInfo
            state.attackCueUntil = now + config.attackCueStaleWindow
            state.recordOpponentAttack(target, attackInfo, state.distTo(target))
        end)
    end)
end

local function getLocalBlockingState()
    local character = localPlayer.Character
    if not character then return nil end

    local value, found = state.inspectCharacterSignal(character, {"blocking", "isblocking", "blockstate", "guarding", "isguarding"})
    if found then return value end
    return nil
end

local function learnAttackImpactFromDamage()
    local info = state.targetAttackInfo
    if not info or info.source ~= "ANIMATION" or not info.animationId or info.animationId == "" then
        return
    end

    if os.clock() - (info.lastSeen or 0) > config.attackCueStaleWindow then
        return
    end

    local distance = state.target and state.distTo(state.target) or math.huge
    local myRoot = state.getRoot(localPlayer.Character)
    local targetRoot = state.target and state.getRoot(state.target.Character)
    if distance > config.blockRange + 3 or not myRoot or not targetRoot then
        return
    end

    local towardUs = Vector3.new(myRoot.Position.X - targetRoot.Position.X, 0, myRoot.Position.Z - targetRoot.Position.Z)
    local facing = Vector3.new(targetRoot.CFrame.LookVector.X, 0, targetRoot.CFrame.LookVector.Z)
    if towardUs.Magnitude < 0.05 or facing.Magnitude < 0.05 or facing.Unit:Dot(towardUs.Unit) <= 0.1 then
        return
    end

    local fraction = tonumber(info.normalizedTime)
    if not fraction then return end

    local profile = state.attackAnimationProfiles[info.animationId]
    if not profile then
        profile = {observations = 0, impactFraction = config.attackImpactDefaultFraction, damageEvents = 0}
        state.attackAnimationProfiles[info.animationId] = profile
    end

    local alpha = config.attackProfileAlpha
    profile.impactFraction = math.clamp(
        (tonumber(profile.impactFraction) or config.attackImpactDefaultFraction) * (1 - alpha) + fraction * alpha,
        0.20,
        0.90
    )
    profile.observations = (tonumber(profile.observations) or 0) + 1
    profile.damageEvents = (tonumber(profile.damageEvents) or 0) + 1
    state.attackRecognition.localHitsDuringCue += 1
end

local function targetFacingUs(target)
    local myRoot = state.getRoot(localPlayer.Character)
    local targetRoot = target and state.getRoot(target.Character)

    if not myRoot or not targetRoot then return false end

    local offset = Vector3.new(
        myRoot.Position.X - targetRoot.Position.X,
        0,
        myRoot.Position.Z - targetRoot.Position.Z
    )

    if offset.Magnitude < 0.01 then return false end

    local look = Vector3.new(targetRoot.CFrame.LookVector.X, 0, targetRoot.CFrame.LookVector.Z)
    if look.Magnitude < 0.01 then return false end

    return look.Unit:Dot(offset.Unit) > 0.15
end

local function targetClosingOnUs(target)
    local myRoot = state.getRoot(localPlayer.Character)
    local targetRoot = target and state.getRoot(target.Character)

    if not myRoot or not targetRoot then return false end

    local offset = Vector3.new(
        myRoot.Position.X - targetRoot.Position.X,
        0,
        myRoot.Position.Z - targetRoot.Position.Z
    )

    if offset.Magnitude < 0.01 then return false end

    local tracking = state.getTargetTracking(target)
    local velocity = tracking and tracking.velocity or targetRoot.AssemblyLinearVelocity
    local horizontalVelocity = tracking and velocity or Vector3.new(velocity.X, 0, velocity.Z)
    local closingThreshold = offset.Magnitude <= config.closingBlockRange and 2.8 or config.closingSpeed

    return horizontalVelocity:Dot(offset.Unit) >= closingThreshold
end

local function scanNearbyThreats()
    local myRoot = state.getRoot(localPlayer.Character)
    if not myRoot then
        state.teamThreats = {}
        state.teamThreatCount = 0
        state.teamPressure = 0
        state.teamNearestDistance = math.huge
        return
    end

    local now = os.clock()
    if now - state.teamScanAt < config.teamScanInterval then return end
    state.teamScanAt = now

    local threats = {}
    local pressure = 0
    local nearestDistance = math.huge

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= localPlayer and not (localPlayer.Team and player.Team == localPlayer.Team) and state.targetAlive(player) then
            local targetRoot = state.getRoot(player.Character)
            local offset = targetRoot and Vector3.new(myRoot.Position.X - targetRoot.Position.X, 0, myRoot.Position.Z - targetRoot.Position.Z)
            local distance = offset and offset.Magnitude or math.huge

            if distance <= config.teamThreatRange then
                local facing = targetFacingUs(player)
                local closing = targetClosingOnUs(player)
                local _, attacking, attackInfo = scanCombatSignals(player)
                local velocity = targetRoot.AssemblyLinearVelocity
                local horizontalVelocity = Vector3.new(velocity.X, 0, velocity.Z)
                local attackConfidence = attacking == true and tonumber(attackInfo and attackInfo.confidence) or 0
                local score = math.clamp((config.teamThreatRange - distance) / config.teamThreatRange, 0, 1)
                score += facing and 0.28 or 0
                score += closing and 0.24 or 0
                score += attacking == true and 0.62 + attackConfidence * 0.18 or 0

                if facing or closing or attacking == true then
                    table.insert(threats, {
                        player = player,
                        root = targetRoot,
                        distance = distance,
                        velocity = horizontalVelocity,
                        facing = facing,
                        closing = closing,
                        attacking = attacking == true,
                        attackInfo = attackInfo,
                        score = score,
                    })
                    pressure += score
                    nearestDistance = math.min(nearestDistance, distance)
                end
            end
        end
    end

    table.sort(threats, function(a, b)
        return a.score > b.score
    end)

    state.teamThreats = threats
    state.teamThreatCount = #threats
    state.teamPressure = pressure
    state.teamNearestDistance = nearestDistance
end

state.findRecentAggressor = function()
    local bestPlayer
    local bestScore = 0

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= localPlayer and not (localPlayer.Team and player.Team == localPlayer.Team) and state.targetAlive(player) then
            local distance = state.distTo(player)
            local mechanics = state.getCharacterCombatStats(player.Character)
            local recentDamage = mechanics and mechanics.didDamage and mechanics.damageRecent
            if distance <= 32 or recentDamage then
                local _, attacking, attackInfo = scanCombatSignals(player)
                local facing = targetFacingUs(player)
                local closing = targetClosingOnUs(player)
                local score = 0

                if recentDamage then score += 7 end
                if attacking == true then
                    score += 4 + (tonumber(attackInfo and attackInfo.confidence) or 0)
                end
                if facing then score += 1.25 end
                if closing then score += 1.25 end
                if distance <= 8 then score += 0.6 end
                if state.target == player then score += 0.5 end

                if (recentDamage or attacking == true or facing and closing) and score > bestScore then
                    bestScore = score
                    bestPlayer = player
                end
            end
        end
    end

    return bestScore >= 2.5 and bestPlayer or nil
end

local lossRecommendations = {
    BAD_SPACING = "Approach closer before using short-range attacks.",
    BAD_POSITIONING = "Turn toward the opponent and reposition instead of staying in a predictable lane.",
    PUNISHED_MISS = "Stop extending strings after misses; recover or reposition first.",
    FAILED_DEFENSE = "Give blocking and evasive movement more priority when an attack cue is present.",
    COUNTER_PUNISH = "Stop attacking into active counters; bait the stance, retreat, and punish its recovery.",
    WALL_TRAP = "Reposition away from the wall and favor a computed path.",
    COMBO_OVERCOMMIT = "Prefer shorter strings and cancel sooner when pressure rises.",
    ENVIRONMENT = "Check footing and avoid committing near ledges or during a fall.",
    ENEMY_COMBO_HIT = "The opponent's M1 chain was the likely damage source. Evade the chain or interrupt before committing to a long combo.",
    KNOWN_ABILITY_HIT = "A recognized ability likely connected. Learn its active window and dodge or punish its recovery instead of trading into it.",
    OUTNUMBERED = "Multiple nearby opponents were applying pressure. Break line of sight, reposition, and avoid long committed strings.",
    UNKNOWN = "Not enough reliable evidence to name the cause yet. Review the final-hit context and recent damage timeline.",
}

local function inspectWallBehindPlayer(target)
    local root = state.getRoot(localPlayer.Character)
    local targetRoot = target and state.getRoot(target.Character)
    if not root or not targetRoot then return nil end

    local toward = Vector3.new(targetRoot.Position.X - root.Position.X, 0, targetRoot.Position.Z - root.Position.Z)
    if toward.Magnitude < 0.05 then return nil end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {localPlayer.Character, target.Character}
    params.IgnoreWater = true

    local origin = root.Position + Vector3.new(0, 1.2, 0)
    local hit = Workspace:Raycast(origin, -toward.Unit * config.lossWallCheckDistance, params)
    if not hit then return nil end
    return (hit.Position - origin).Magnitude
end

local function classifyLossEvent(target, distance, visible, damage, attackerCertain)
    local now = os.clock()
    local humanoid = state.getHumanoid(localPlayer.Character)
    local root = state.getRoot(localPlayer.Character)
    local targetRoot = target and state.getRoot(target.Character)
    local targetBlocking, targetAttacking, attackInfo = nil, false, nil
    local targetDodging = false
    local targetMechanics = target and state.getCharacterCombatStats(target.Character)
    local targetCountering, counterReason = false, "not checked"

    if target then
        targetBlocking, targetAttacking, attackInfo, targetDodging = scanCombatSignals(target)
        targetCountering, counterReason = state.targetIsCountering(target)
    end

    if not attackInfo and target == state.target and state.targetAttackInfo
        and now - (tonumber(state.targetAttackInfo.lastSeen) or 0) <= 1.1 then
        attackInfo = state.targetAttackInfo
    end

    local attackCue = targetAttacking == true
        or target == state.target and state.targetAttacking == true
            and now <= (tonumber(state.attackCueUntil) or 0)
    local facingUs = target ~= nil and targetFacingUs(target)
    local closing = target ~= nil and targetClosingOnUs(target)
    local speed = root and root.AssemblyLinearVelocity.Magnitude or 0
    local targetBehind = false
    if root and targetRoot then
        local offset = Vector3.new(targetRoot.Position.X - root.Position.X, 0, targetRoot.Position.Z - root.Position.Z)
        local look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
        if offset.Magnitude > 0.05 and look.Magnitude > 0.05 then
            targetBehind = look.Unit:Dot(offset.Unit) < -0.15
        end
    end

    local wallBehind = inspectWallBehindPlayer(target)
    local activeCombo = state.activeComboAttempt
    local sameMissTarget = target ~= nil and (state.lastAttackMissTarget == target or state.lastAttackMissTarget == nil)
    local missAge = now - (tonumber(state.lastAttackMissAt) or 0)
    local attackAge = now - (tonumber(state.lastAttackActionAt) or 0)
    local stateName = humanoid and humanoid:GetState() or nil
    local localBlocking = getLocalBlockingState() == true or state.blockHeld == true
    local attackerCounterActive = targetCountering == true
        or state.counterTarget == target and now <= (tonumber(state.counterActiveUntil) or 0)
    local animationId = tostring(attackInfo and attackInfo.animationId or ""):match("%d+") or ""
    local knownTiming = animationId ~= "" and state.knownAnimationTimings[animationId] or nil
    local attackKind = attackInfo and attackInfo.animationKind or knownTiming and knownTiming.kind or "UNKNOWN"
    local attackName = attackInfo and attackInfo.animationMoveName or knownTiming and knownTiming.moveName
    if not attackName and attackKind == "M1" then
        attackName = string.format("%s M1 %s", tostring(attackInfo and attackInfo.animationStyle or targetMechanics and targetMechanics.character or "Opponent"), tostring(attackInfo and attackInfo.animationChainIndex or targetMechanics and targetMechanics.comboStage or "chain"))
    end
    if not attackName and attackInfo then
        attackName = attackInfo.animationName or attackInfo.identifier or "Unidentified attack"
    end
    if not attackName and targetMechanics and targetMechanics.damageRecent and targetMechanics.didDamage then
        attackName = "Recent confirmed damage signal"
        attackKind = "ATTRIBUTE_DAMAGE"
    end
    attackName = attackName or "Unknown attack"

    local candidates = {}
    local function add(cause, confidence, detail)
        table.insert(candidates, {cause = cause, confidence = confidence, detail = detail})
    end

    if attackerCounterActive then
        add("COUNTER_PUNISH", 0.99, "damage was taken while the opponent's counter was active: " .. tostring(counterReason))
    end

    if attackCue and targetMechanics and (targetMechanics.comboActive or targetMechanics.holdingM1) then
        local comboDetail = string.format("%s was using an M1 chain at combo stage %d", tostring(target and target.Name or "Opponent"), tonumber(targetMechanics.comboStage) or 0)
        add("ENEMY_COMBO_HIT", attackerCertain and 0.96 or 0.82, comboDetail)
    elseif attackCue and (attackKind == "ABILITY" or attackKind == "BARRAGE") then
        add("KNOWN_ABILITY_HIT", attackerCertain and 0.95 or 0.80, string.format("%s landed damage with %s (%s)", tostring(target and target.Name or "Opponent"), attackName, animationId ~= "" and animationId or "attribute signal"))
    end

    if wallBehind and wallBehind <= 2.8 and distance and distance <= 10 then
        add("WALL_TRAP", 0.92, string.format("wall behind you at %.1f studs", wallBehind))
    end

    if missAge >= 0 and missAge <= config.lossRecentMissWindow and sameMissTarget then
        local confidence = missAge <= 0.65 and 0.92 or 0.78
        add("PUNISHED_MISS", confidence, string.format("%s missed %.2fs before taking damage", state.lastAttackMissAction, missAge))
    end

    if targetBehind and distance and distance <= 8 then
        add("BAD_POSITIONING", 0.84, "opponent was behind your facing direction at close range")
    elseif speed < 1.25 and closing and distance and distance <= 7 and not attackCue then
        add("BAD_POSITIONING", 0.68, "you remained nearly stationary while the opponent closed in")
    end

    if attackCue and distance and distance <= config.blockRange then
        if localBlocking then
            add("FAILED_DEFENSE", 0.84, "damage landed while your block input or Blocking state was active; the hit may have arrived late or bypassed guard")
        elseif not (state.activeDefenseAttempt and state.activeDefenseAttempt.action == "DODGE") then
            add("FAILED_DEFENSE", facingUs and 0.92 or closing and 0.84 or 0.74, string.format("%s was attacking within %.1f studs while no successful defense was active", tostring(target and target.Name or "Opponent"), distance))
        else
            add("FAILED_DEFENSE", 0.78, "damage landed during an evasive attempt")
        end
    end

    if (tonumber(state.teamThreatCount) or 0) >= 2 then
        add("OUTNUMBERED", 0.86, string.format("%d nearby opponents were applying pressure when damage was taken", tonumber(state.teamThreatCount) or 0))
    end

    if target and distance and (distance > config.attackRange + 2 or visible == false) then
        add("BAD_SPACING", visible == false and 0.86 or distance > config.blockRange and 0.82 or 0.68,
            visible == false and "line of sight was obstructed" or string.format("target was %.1f studs away", distance))
    end

    if activeCombo and not activeCombo.finalized then
        local comboAge = now - (tonumber(activeCombo.startedAt) or now)
        local recentAttack = attackAge >= 0 and attackAge <= config.lossRecentAttackWindow
        if comboAge >= 0.75 and (recentAttack or (tonumber(activeCombo.misses) or 0) > 0) then
            add("COMBO_OVERCOMMIT", 0.74, string.format("taking damage during %s after %.1fs of offense", activeCombo.comboName or "combo", comboAge))
        end
    elseif state.busy and attackAge >= 0 and attackAge <= config.lossRecentAttackWindow then
        add("COMBO_OVERCOMMIT", 0.62, "damage arrived during an active attack sequence")
    end

    if stateName == Enum.HumanoidStateType.Freefall and (not target or not distance or distance > config.blockRange) then
        add("ENVIRONMENT", 0.82, "damage occurred while falling without a nearby tracked opponent")
    end

    table.sort(candidates, function(a, b)
        return a.confidence > b.confidence
    end)

    local primary = candidates[1]
    if not primary or primary.confidence < 0.60 then
        primary = {
            cause = "UNKNOWN",
            confidence = 0.25,
            detail = attackerCertain and "the attacker was identified, but the available combat signals did not identify the failure" or "the damage source or cause could not be confirmed from available signals",
        }
    end

    local secondary = candidates[2]
    if secondary and secondary.confidence < primary.confidence - 0.18 then
        secondary = nil
    end

    local localCharacter = localPlayer.Character
    local localRoot = root
    local localHealth = humanoid and humanoid.Health or 0
    local localMaxHealth = humanoid and humanoid.MaxHealth or 0
    local localStateName = stateName and stateName.Name or "UNKNOWN"
    local localComboName = activeCombo and activeCombo.comboName or "NONE"
    local attackerCharacter = target and target.Character
    local attackerType = attackerCharacter and tostring(attackerCharacter:GetAttribute("Character") or "Unknown") or "Unknown"

    return primary, secondary, {
        target = target and target.Name or "Unknown attacker",
        targetType = state.getTargetType(target),
        attackerCharacter = attackerType,
        attackerCertain = attackerCertain == true,
        attackerConfidence = attackerCertain and 0.90 or target and 0.50 or 0,
        attackerBlocking = targetBlocking == true,
        attackerAttacking = attackCue,
        attackerDodging = targetDodging == true,
        attackerCountering = attackerCounterActive,
        attackerCounterReason = tostring(counterReason or "none"),
        attackerComboStage = targetMechanics and targetMechanics.comboStage or 0,
        attackerHoldingM1 = targetMechanics and targetMechanics.holdingM1 or false,
        attackerUltimate = targetMechanics and targetMechanics.ultimateName or "",
        attackName = attackName,
        attackKind = attackKind,
        attackAnimationId = animationId,
        attackStyle = attackInfo and attackInfo.animationStyle or knownTiming and knownTiming.style or "UNKNOWN",
        attackMoveSlot = attackInfo and attackInfo.animationMoveSlot or knownTiming and knownTiming.moveSlot or 0,
        attackPhase = attackInfo and attackInfo.animationMovePhase or knownTiming and knownTiming.phase or "",
        attackConfidence = tonumber(attackInfo and attackInfo.confidence) or 0,
        distance = distance,
        visible = visible,
        attackCue = attackCue,
        facingUs = facingUs,
        targetBehind = targetBehind,
        closing = closing,
        playerSpeed = speed,
        wallBehind = wallBehind,
        comboName = localComboName,
        action = state.lastAttackAction,
        movement = state.movementIntent,
        dashIntent = tostring(state.dashIntent or "NONE"),
        decision = tostring(state.lastDecision or "NONE"),
        combatMode = tostring(state.combatMode or "UNKNOWN"),
        localBlocking = localBlocking,
        localBlockingAttribute = localCharacter and localCharacter:GetAttribute("Blocking") == true or false,
        localHoldingM1 = localCharacter and localCharacter:GetAttribute("HoldingM1") == true or false,
        localM1Ready = tostring(localCharacter and localCharacter:GetAttribute("M1Ready")),
        localComboStage = tonumber(localCharacter and localCharacter:GetAttribute("Combo")) or 0,
        localState = localStateName,
        localHealth = localHealth,
        localMaxHealth = localMaxHealth,
        localHealthPercent = localMaxHealth > 0 and localHealth / localMaxHealth * 100 or 0,
        localSpeed = localRoot and Vector3.new(localRoot.AssemblyLinearVelocity.X, 0, localRoot.AssemblyLinearVelocity.Z).Magnitude or 0,
        damage = damage,
    }
end

local function applyLossAdaptation(cause, event)
    local policy = state.lossLearning.policies

    if cause == "BAD_SPACING" then
        policy.closerEngagement = math.clamp((tonumber(policy.closerEngagement) or 0) + 1, 0, 8)
    elseif cause == "PUNISHED_MISS" then
        policy.shortenCombos = math.clamp((tonumber(policy.shortenCombos) or 0) + 1, 0, 8)
    elseif cause == "FAILED_DEFENSE" then
        policy.defenseCaution = math.clamp((tonumber(policy.defenseCaution) or 0) + 1, 0, 8)
    elseif cause == "COUNTER_PUNISH" then
        policy.shortenCombos = math.clamp((tonumber(policy.shortenCombos) or 0) + 1, 0, 8)
        policy.defenseCaution = math.clamp((tonumber(policy.defenseCaution) or 0) + 1, 0, 8)
    elseif cause == "BAD_POSITIONING" then
        policy.repositionBias = math.clamp((tonumber(policy.repositionBias) or 0) + 1, 0, 8)
    elseif cause == "WALL_TRAP" then
        policy.wallAvoidance = math.clamp((tonumber(policy.wallAvoidance) or 0) + 1, 0, 8)
        state.navigation.forcePath = true
        state.navigation.lastCompute = -math.huge
    elseif cause == "COMBO_OVERCOMMIT" then
        policy.shortenCombos = math.clamp((tonumber(policy.shortenCombos) or 0) + 1, 0, 8)
    elseif cause == "ENEMY_COMBO_HIT" or cause == "KNOWN_ABILITY_HIT" or cause == "OUTNUMBERED" then
        policy.defenseCaution = math.clamp((tonumber(policy.defenseCaution) or 0) + 1, 0, 8)
        policy.repositionBias = math.clamp((tonumber(policy.repositionBias) or 0) + (cause == "OUTNUMBERED" and 1 or 0), 0, 8)
    end

    if cause == "FAILED_DEFENSE" then
        config.threatBlockThreshold = math.max(0.62, config.threatBlockThreshold - 0.015)
    elseif cause == "COUNTER_PUNISH" then
        state.lastDecision = "loss analysis: bait counters and punish their recovery"
    elseif cause == "BAD_SPACING" then
        state.lastDecision = "loss analysis: close distance before attacking"
    elseif cause == "PUNISHED_MISS" or cause == "COMBO_OVERCOMMIT" then
        state.lastDecision = "loss analysis: reduce attack commitment"
    elseif cause == "WALL_TRAP" then
        state.lastDecision = "loss analysis: navigate away from walls"
    end
end

local function recordLossDamage(damage, attacker, attackerCertain)
    local now = os.clock()
    local loss = state.lossLearning
    if (tonumber(loss.lifeStartedAt) or 0) <= 0 then
        loss.lifeStartedAt = now
    end

    local target = attacker
    if not target or not state.targetAlive(target) then
        target = state.comboTarget and state.targetAlive(state.comboTarget) and state.comboTarget or state.target
        attackerCertain = false
    end

    if target and not state.targetAlive(target) then
        target = nil
        attackerCertain = false
    end

    local distance = target and state.distTo(target) or nil
    local visible = target and state.hasLineOfSight(target) or false
    local primary, secondary, snapshot = classifyLossEvent(target, distance, visible, damage, attackerCertain)
    local cause = primary.cause
    local stats = loss.causes[cause]

    if not stats then
        stats = {count = 0, damage = 0}
        loss.causes[cause] = stats
    end

    stats.count = (tonumber(stats.count) or 0) + 1
    stats.damage = (tonumber(stats.damage) or 0) + damage
    loss.damageEvents += 1
    loss.totalDamage += damage
    loss.lifeDamage += damage
    if state.updateCombatEmotion then state.updateCombatEmotion("DAMAGE_TAKEN") end
    if state.updateCombatPolicy then
        local previousState = state.currentPolicyFeatures
        local nextState = state.getCombatStateVector(target, distance, state.threatConfidence or 0)
        state.updateCombatPolicy("DEFEND", -5, previousState, nextState)
    end
    loss.lastCause = cause
    loss.lastConfidence = primary.confidence

    local event = {
        at = now,
        elapsed = math.max(0, now - loss.lifeStartedAt),
        cause = cause,
        confidence = primary.confidence,
        detail = primary.detail,
        secondaryCause = secondary and secondary.cause or nil,
        target = snapshot.target,
        targetType = snapshot.targetType,
        attackerCharacter = snapshot.attackerCharacter,
        attackerCertain = snapshot.attackerCertain,
        attackerConfidence = snapshot.attackerConfidence,
        attackerBlocking = snapshot.attackerBlocking,
        attackerAttacking = snapshot.attackerAttacking,
        attackerDodging = snapshot.attackerDodging,
        attackerCountering = snapshot.attackerCountering,
        attackerCounterReason = snapshot.attackerCounterReason,
        attackerComboStage = snapshot.attackerComboStage,
        attackerHoldingM1 = snapshot.attackerHoldingM1,
        attackerUltimate = snapshot.attackerUltimate,
        attackName = snapshot.attackName,
        attackKind = snapshot.attackKind,
        attackAnimationId = snapshot.attackAnimationId,
        attackStyle = snapshot.attackStyle,
        attackMoveSlot = snapshot.attackMoveSlot,
        attackPhase = snapshot.attackPhase,
        attackConfidence = snapshot.attackConfidence,
        distance = snapshot.distance,
        visible = snapshot.visible,
        attackCue = snapshot.attackCue,
        facingUs = snapshot.facingUs,
        targetBehind = snapshot.targetBehind,
        closing = snapshot.closing,
        playerSpeed = snapshot.playerSpeed,
        wallBehind = snapshot.wallBehind,
        comboName = snapshot.comboName,
        action = snapshot.action,
        movement = snapshot.movement,
        dashIntent = snapshot.dashIntent,
        decision = snapshot.decision,
        combatMode = snapshot.combatMode,
        localBlocking = snapshot.localBlocking,
        localBlockingAttribute = snapshot.localBlockingAttribute,
        localHoldingM1 = snapshot.localHoldingM1,
        localM1Ready = snapshot.localM1Ready,
        localComboStage = snapshot.localComboStage,
        localState = snapshot.localState,
        localHealth = snapshot.localHealth,
        localMaxHealth = snapshot.localMaxHealth,
        localHealthPercent = snapshot.localHealthPercent,
        localSpeed = snapshot.localSpeed,
        damage = damage,
    }

    table.insert(loss.lifeEvents, event)
    table.insert(loss.recentEvents, event)
    loss.lifeEventCount = (tonumber(loss.lifeEventCount) or 0) + 1
    loss.lifeCauses = loss.lifeCauses or {}

    local lifeCause = loss.lifeCauses[cause]
    if not lifeCause then
        lifeCause = {count = 0, damage = 0}
        loss.lifeCauses[cause] = lifeCause
    end
    lifeCause.count += 1
    lifeCause.damage += damage

    while #loss.lifeEvents > config.lossEventRetention do
        table.remove(loss.lifeEvents, 1)
    end
    while #loss.recentEvents > config.lossEventRetention do
        table.remove(loss.recentEvents, 1)
    end

    applyLossAdaptation(cause, event)

    local report = string.format("%s (%.0f%% confidence): %s | -%.1f HP", cause, primary.confidence * 100, primary.detail, damage)
    loss.lastReport = report
    state.log("LOSS ANALYSIS | " .. report)
    if target then
        state.log(string.format("DAMAGE SOURCE | %s (%s) | move=%s | animation=%s | certain=%s",
            snapshot.target, snapshot.attackerCharacter, snapshot.attackName, snapshot.attackAnimationId ~= "" and snapshot.attackAnimationId or "unknown", tostring(snapshot.attackerCertain)))
    else
        state.log("DAMAGE SOURCE | unknown; no live opponent could be matched")
    end
    if secondary then
        state.log("LOSS CONTRIBUTOR | " .. secondary.cause .. " (" .. math.floor(secondary.confidence * 100) .. "%)")
    end
    state.log("LOSS ADVICE | " .. (lossRecommendations[cause] or lossRecommendations.UNKNOWN))

    state.lastUIUpdate = 0
    updateFeedbackUI()
    scheduleFeedbackSave()
end

local function buildLifeLossReport(reason)
    local loss = state.lossLearning
    local ranked = {}
    loss.lifeCauses = loss.lifeCauses or {}
    loss.lifeEventCount = tonumber(loss.lifeEventCount) or #loss.lifeEvents

    for cause, entry in pairs(loss.lifeCauses) do
        table.insert(ranked, {
            cause = cause,
            count = tonumber(entry.count) or 0,
            damage = tonumber(entry.damage) or 0,
        })
    end

    table.sort(ranked, function(a, b)
        if a.damage == b.damage then return a.count > b.count end
        return a.damage > b.damage
    end)

    if reason == "DEFEAT" then
        loss.deaths += 1
        if state.updateCombatEmotion then state.updateCombatEmotion("PUNISHED") end
        if state.updateCombatPolicy then
            state.updateCombatPolicy("DEFEND", -30, state.currentPolicyFeatures, state.currentPolicyFeatures)
        end
    end

    local fatalEvent = loss.lifeEvents[#loss.lifeEvents]
    loss.lastFatalEvent = fatalEvent
    loss.lastDeathAt = os.clock()
    local lifeDuration = loss.lifeStartedAt > 0 and math.max(0, loss.lastDeathAt - loss.lifeStartedAt) or 0
    local lines = {
        string.format("%s ANALYSIS | life=%.1fs | damage taken=%.1f | damage events=%d", tostring(reason or "DEFEAT"), lifeDuration, loss.lifeDamage, loss.lifeEventCount),
    }

    if fatalEvent then
        local sourceLabel = fatalEvent.attackerCertain and "matched attacker" or "probable attacker"
        table.insert(lines, string.format("%s | -%.1f HP from %s (%s) using %s | animation=%s | source=%s %.0f%%",
            reason == "DEFEAT" and "FINAL DAMAGE" or "LAST DAMAGE BEFORE RESPAWN",
            tonumber(fatalEvent.damage) or 0,
            tostring(fatalEvent.target or "unknown"),
            tostring(fatalEvent.attackerCharacter or "Unknown character"),
            tostring(fatalEvent.attackName or "unknown move"),
            tostring(fatalEvent.attackAnimationId ~= "" and fatalEvent.attackAnimationId or "unknown"),
            sourceLabel,
            (tonumber(fatalEvent.attackerConfidence) or 0) * 100))
        table.insert(lines, string.format("FATAL CAUSE | %s (%.0f%%): %s",
            tostring(fatalEvent.cause or "UNKNOWN"),
            (tonumber(fatalEvent.confidence) or 0) * 100,
            tostring(fatalEvent.detail or "No reliable explanation")))
        table.insert(lines, string.format("AI AT FATAL HIT | mode=%s | action=%s | combo=%s | movement=%s | dash=%s | block=%s | state=%s | health=%.1f%%",
            tostring(fatalEvent.combatMode or "UNKNOWN"),
            tostring(fatalEvent.action or "NONE"),
            tostring(fatalEvent.comboName or "NONE"),
            tostring(fatalEvent.movement or "NONE"),
            tostring(fatalEvent.dashIntent or "NONE"),
            tostring(fatalEvent.localBlocking),
            tostring(fatalEvent.localState or "UNKNOWN"),
            tonumber(fatalEvent.localHealthPercent) or 0))
        table.insert(lines, string.format("OPPONENT STATE | character=%s | combo=%s | holdingM1=%s | counter=%s | ultimate=%s | distance=%s",
            tostring(fatalEvent.attackerCharacter or "Unknown"),
            tostring(fatalEvent.attackerComboStage or 0),
            tostring(fatalEvent.attackerHoldingM1),
            tostring(fatalEvent.attackerCountering),
            tostring(fatalEvent.attackerUltimate or ""),
            fatalEvent.distance and string.format("%.1f studs", fatalEvent.distance) or "unknown"))
    else
        local lastAttacker = state.findRecentAggressor()
        local lastInfo
        if lastAttacker then
            local _, _, currentInfo = scanCombatSignals(lastAttacker)
            lastInfo = currentInfo
        end
        table.insert(lines, "FINAL DAMAGE | no HealthChanged damage event was captured before death.")
        if lastAttacker then
            table.insert(lines, string.format("LAST OBSERVED THREAT | %s | move=%s | animation=%s | this is context, not confirmed damage attribution",
                lastAttacker.Name,
                tostring(lastInfo and (lastInfo.animationMoveName or lastInfo.animationName or lastInfo.identifier) or "unknown"),
                tostring(lastInfo and lastInfo.animationId or "unknown")))
        else
            table.insert(lines, "LAST OBSERVED THREAT | no attacker could be matched; cause remains unknown.")
        end
    end

    for index = 1, math.min(3, #ranked) do
        local entry = ranked[index]
        table.insert(lines, string.format("LARGEST CONTRIBUTOR %d | %s | %d events | %.1f damage", index, entry.cause, entry.count, entry.damage))
        table.insert(lines, "   " .. (lossRecommendations[entry.cause] or lossRecommendations.UNKNOWN))
    end

    if #loss.lifeEvents > 0 then
        table.insert(lines, "RECENT DAMAGE TIMELINE")
        for index = math.max(1, #loss.lifeEvents - 4), #loss.lifeEvents do
            local event = loss.lifeEvents[index]
            table.insert(lines, string.format("+%.1fs | -%.1f HP | %s | %s | %s | AI=%s/%s",
                tonumber(event.elapsed) or 0,
                tonumber(event.damage) or 0,
                tostring(event.target or "unknown source"),
                tostring(event.attackName or "unknown move"),
                tostring(event.cause or "UNKNOWN"),
                tostring(event.combatMode or "UNKNOWN"),
                tostring(event.action or "NONE")))
        end
    else
        table.insert(lines, "No reliable damage events were captured; cause remains unknown.")
    end

    loss.lastReport = table.concat(lines, "\n")
    loss.lastCause = fatalEvent and fatalEvent.cause or ranked[1] and ranked[1].cause or "UNKNOWN"
    loss.lastConfidence = fatalEvent and (tonumber(fatalEvent.confidence) or 0) or 0

    for _, line in ipairs(lines) do
        state.log(line)
    end

    queueWebhookReport(tostring(reason or "DEFEAT") .. " LOSS ANALYSIS", loss.lastReport)

    loss.lifeDamage = 0
    loss.lifeEvents = {}
    loss.lifeEventCount = 0
    loss.lifeCauses = {}
    loss.lifeStartedAt = os.clock()
    scheduleFeedbackSave()
    state.lastUIUpdate = 0
    updateFeedbackUI()

    return loss.lastReport
end

local function getLossReport()
    local causes = {}
    for name, stats in pairs(state.lossLearning.causes) do
        table.insert(causes, {
            name = name,
            count = tonumber(stats.count) or 0,
            damage = tonumber(stats.damage) or 0,
            recommendation = lossRecommendations[name] or lossRecommendations.UNKNOWN,
        })
    end
    table.sort(causes, function(a, b)
        if a.damage == b.damage then return a.count > b.count end
        return a.damage > b.damage
    end)

    local recent = {}
    for index = math.max(1, #state.lossLearning.recentEvents - 9), #state.lossLearning.recentEvents do
        local event = state.lossLearning.recentEvents[index]
        table.insert(recent, event)
    end

    return {
        damageEvents = state.lossLearning.damageEvents,
        deaths = state.lossLearning.deaths,
        totalDamage = state.lossLearning.totalDamage,
        lifeDamage = state.lossLearning.lifeDamage,
        lastCause = state.lossLearning.lastCause,
        lastConfidence = state.lossLearning.lastConfidence,
        lastReport = state.lossLearning.lastReport,
        lastFatalEvent = state.lossLearning.lastFatalEvent,
        causes = causes,
        recentEvents = recent,
        policies = state.lossLearning.policies,
    }
end

local function printLossReport()
    local report = getLossReport()
    state.log(string.format("LOSS SUMMARY | deaths=%d | damageEvents=%d | totalDamage=%.1f | currentLife=%.1f",
        report.deaths, report.damageEvents, report.totalDamage, report.lifeDamage))

    for index, cause in ipairs(report.causes) do
        if cause.count > 0 then
            state.log(string.format("CAUSE #%d | %s | %d events | %.1f damage | %s",
                index, cause.name, cause.count, cause.damage, cause.recommendation))
        end
    end

    state.log("LAST LOSS REPORT | " .. tostring(report.lastReport))
    return report
end

local function sendCurrentLossReport()
    local report = getLossReport()
    local lines = {
        string.format("Deaths: %d | Damage events: %d | Total damage: %.1f | Current life damage: %.1f",
            report.deaths, report.damageEvents, report.totalDamage, report.lifeDamage),
        "Last diagnosis:",
        tostring(report.lastReport or "No loss report recorded yet."),
        "Top causes:",
    }

    for index = 1, math.min(5, #report.causes) do
        local cause = report.causes[index]
        table.insert(lines, string.format("%d. %s | %d events | %.1f damage | %s",
            index, cause.name, cause.count, cause.damage, cause.recommendation))
    end

    if not config.webhookEnabled or config.webhookUrl == "" then
        return false, "Webhook is not configured."
    end

    local requestFunction = getRequestFunction()
    if not requestFunction then
        local message = "No executor request/http_request API is available."
        state.webhookLastError = message
        return false, message
    end

    local queued = queueWebhookReport("CURRENT LOSS LEARNING REPORT", table.concat(lines, "\n"))
    return queued, queued and "Loss report queued. Check the console for DISCORD DELIVERED or DELIVERY FAILED." or "Unable to queue the report."
end

local function testWebhook()
    if not config.webhookEnabled or config.webhookUrl == "" then
        return false, "Webhook is not configured. Run ConfigureWebhook(url) first."
    end

    local requestFunction = getRequestFunction()
    if not requestFunction then
        local message = "No executor request/http_request API is available. Direct Discord webhook delivery is unavailable in this executor build."
        state.webhookLastError = message
        print("[Saitama v29.11.19] " .. message)
        return false, message
    end

    local queued = queueWebhookReport("WEBHOOK TEST", "Saitama AI v29.2 webhook test. If you can read this, delivery works.")
    return queued, queued and "Test queued. Check the console for DISCORD DELIVERED or DELIVERY FAILED." or "Unable to queue the test."
end

local function getCurrentAttackCueKey()
    local attackInfo = state.targetAttackInfo
    if not attackInfo then return nil end

    local source = tostring(attackInfo.source or "UNKNOWN")
    local identifier = tostring(attackInfo.identifier or "UNKNOWN_ATTACK")
    local startedAt = tonumber(attackInfo.startedAt) or tonumber(attackInfo.eventAt)

    if not startedAt then return nil end

    return source .. "|" .. identifier .. "|" .. string.format("%.3f", startedAt)
end

local function evaluateThreat(target, distance)
    if not state.targetAlive(target) then
        return 0, "target unavailable"
    end

    local stunned, stunReason = targetIsStunned(target)
    if stunned then
        return 0, "victim stunned: " .. stunReason
    end

    if type(distance) ~= "number" or distance > config.blockMaxReactRange then
        return 0, "attack cue outside defensive range"
    end

    local attackInfo = state.targetAttackInfo
    if state.targetAttacking ~= true or not attackInfo then
        return 0, "no confirmed attack cue; remain ready to attack"
    end

    local source = tostring(attackInfo.source or "UNKNOWN")
    local identifier = tostring(attackInfo.identifier or "UNKNOWN_ATTACK")
    local confidence = tonumber(attackInfo.confidence) or 0
    local now = os.clock()
    local cueAt = tonumber(attackInfo.eventAt) or tonumber(attackInfo.startedAt) or now
    local cueAge = now - cueAt

    if cueAge < -0.02 or cueAge > config.blockMaxCueAge then
        return 0, "attack cue is stale"
    end

    local recognized = false

    if source == "ANIMATION" then
        recognized = confidence >= config.blockMinimumConfidence
    elseif source == "ATTRIBUTE" or source == "TIMESTAMP" then
        recognized = confidence >= config.blockMinimumConfidence
    end

    if not recognized then
        return 0, "attack cue is not reliable enough"
    end

    local myRoot = state.getRoot(localPlayer.Character)
    local targetRoot = state.getRoot(target.Character)
    if not myRoot or not targetRoot then
        return 0, "missing combat root"
    end

    local facingUs = targetFacingUs(target)
    local pointBlank = distance <= config.blockPointBlankRange

    if not facingUs and not pointBlank then
        return 0, "opponent is not facing you"
    end

    local timeToImpact = tonumber(attackInfo.timeToImpact)
    if timeToImpact ~= nil then
        local sampledAt = tonumber(attackInfo.sampledAt) or now
        timeToImpact = math.max(0, timeToImpact - math.max(0, now - sampledAt))
        local opponentProfile = state.opponentProfiles[state.getTargetProfileKey(target)]
        local personalLead = tonumber(opponentProfile and opponentProfile.blockLeadTime) or config.blockLeadDefault
        local learnedLead = math.clamp(personalLead, config.blockLeadMin, config.blockLeadMax)

        if timeToImpact > learnedLead + config.blockTimingSlack then
            return 0, string.format("attack is too early to block (%.2fs to impact)", timeToImpact)
        end
    elseif source == "ANIMATION" then
        if cueAge > 0.14 or distance > 8.5 or not facingUs then
            return 0, "animation cue is too early or outside close-range block window"
        end
    elseif identifier == "HoldingM1" and distance > 7.5 then
        return 0, "held M1 has no impact timing and target is not close enough"
    elseif identifier ~= "HoldingM1" and distance > config.blockPointBlankRange then
        return 0, "attack timestamp has no impact timing"
    elseif cueAge > 0.11 then
        return 0, "untimed attack cue is too old"
    end

    local reason = string.format(
        "confirmed %s cue (%s), confidence %.0f%%, range %.1f",
        source,
        identifier,
        confidence * 100,
        distance
    )

    return math.max(config.threatBlockThreshold, confidence), reason
end

local function getLabAttackTotals()
    local attempts = 0
    local hits = 0
    local damage = 0

    for _, combo in ipairs(state.learnedCombos) do
        if combo.labCandidate and type(combo.labActionStats) == "table" then
            for _, metric in pairs(combo.labActionStats) do
                attempts += tonumber(metric.attempts) or 0
                hits += tonumber(metric.hits) or 0
                damage += tonumber(metric.damage) or 0
            end
        end
    end

    return attempts, hits, damage
end

updateFeedbackUI = function()
    local now = os.clock()
    if now - state.lastUIUpdate < config.uiUpdateInterval then return end
    state.lastUIUpdate = now

    local palette = state.uiPalette
    if state.feedbackLabel then
        local action = state.lastFeedbackLabel or "No recent action"
        local blockState = state.blockLabel and tostring(state.blockLabel) or "GUARD READY"
        state.feedbackLabel.Text = action .. "   /   " .. blockState
    end

    if state.decisionLabel then
        local ollamaText = "OFF"
        if config.ollamaEnabled then
            local active = state.ollamaAction ~= nil and now <= state.ollamaDecisionExpiresAt
                and state.ollamaTargetId == (state.target and state.getTargetId(state.target))
            ollamaText = tostring(state.ollamaStatus) .. " · " .. (active and state.ollamaAction or "RULE FALLBACK")
        end
        state.decisionLabel.Text = (state.lastDecision or "Waiting for a combat decision") .. "\nOLLAMA " .. ollamaText
    end

    if state.statusLabel then
        state.statusLabel.Text = state.enabled and "ACTIVE" or "PAUSED"
        state.statusLabel.BackgroundColor3 = state.enabled and (palette and palette.green or Color3.fromRGB(34, 65, 55)) or (palette and palette.amber or Color3.fromRGB(75, 53, 35))
        state.statusLabel.TextColor3 = state.enabled and (palette and palette.greenText or Color3.fromRGB(199, 235, 217)) or (palette and palette.accent or Color3.fromRGB(235, 143, 88))
        if state.statusIndicator then
            state.statusIndicator.BackgroundColor3 = state.enabled and (palette and palette.greenText or Color3.fromRGB(199, 235, 217)) or (palette and palette.accent or Color3.fromRGB(235, 143, 88))
        end
    end

    if state.targetLabel then
        local targetName = state.target and state.target.Name or "No target"
        local distanceText = state.target and string.format("%.1f studs", state.distTo(state.target)) or "--"
        local combatMode = string.lower(tostring(state.combatMode or "idle"))
        combatMode = string.upper(string.sub(combatMode, 1, 1)) .. string.sub(combatMode, 2)
        state.targetLabel.Text = targetName .. "   /   " .. distanceText .. "   /   " .. combatMode
    end

    if state.targetHealthBar then
        local targetHumanoid = state.target and state.getHumanoid(state.target.Character)
        local healthRatio = targetHumanoid and targetHumanoid.MaxHealth > 0
            and math.clamp(targetHumanoid.Health / targetHumanoid.MaxHealth, 0, 1) or 0
        state.targetHealthBar.Size = UDim2.new(healthRatio, 0, 1, 0)
        state.targetHealthBar.BackgroundColor3 = healthRatio <= 0.25 and (palette and palette.accent or Color3.fromRGB(190, 105, 82))
            or (palette and palette.greenText or Color3.fromRGB(190, 218, 192))
    end

    if state.sideDashButton then
        state.sideDashButton.Text = "Side dash  ·  " .. (config.allowSideDashes and "ON" or "OFF")
        state.sideDashButton.BackgroundColor3 = config.allowSideDashes and (palette and palette.accentSoft or Color3.fromRGB(66, 42, 31)) or (palette and palette.surfaceRaised or Color3.fromRGB(31, 37, 44))
    end

    if state.autoBlockButton then
        state.autoBlockButton.Text = "Auto block  ·  " .. (config.autoBlock and "ON" or "OFF")
        state.autoBlockButton.BackgroundColor3 = config.autoBlock and (palette and palette.green or Color3.fromRGB(34, 65, 55)) or (palette and palette.surfaceRaised or Color3.fromRGB(31, 37, 44))
    end

    if state.autoRunButton then
        state.autoRunButton.Text = "Auto run  ·  " .. (config.autoRun and "ON" or "OFF")
        state.autoRunButton.BackgroundColor3 = config.autoRun and (palette and palette.green or Color3.fromRGB(34, 65, 55)) or (palette and palette.surfaceRaised or Color3.fromRGB(31, 37, 44))
    end

    if state.labButton then
        state.labButton.Text = "Combo Lab  ·  " .. (state.comboLab.enabled and "ON" or "OFF")
        state.labButton.BackgroundColor3 = state.comboLab.enabled and (palette and palette.accentSoft or Color3.fromRGB(66, 42, 31)) or (palette and palette.surfaceRaised or Color3.fromRGB(31, 37, 44))
    end

    if state.githubSyncButton then
        local githubStatus = tostring(state.githubSyncStatus or "Saved")
        if githubStatus == "Saved" then
            state.githubSyncButton.Text = "GitHub  ·  Saved"
            state.githubSyncButton.BackgroundColor3 = palette and palette.green or Color3.fromRGB(34, 65, 55)
        elseif githubStatus == "Saving" then
            state.githubSyncButton.Text = "GitHub  ·  Saving"
            state.githubSyncButton.BackgroundColor3 = palette and palette.surfaceRaised or Color3.fromRGB(31, 37, 44)
        elseif githubStatus == "Failed" then
            state.githubSyncButton.Text = "GitHub  ·  Failed"
            state.githubSyncButton.BackgroundColor3 = Color3.fromRGB(82, 48, 48)
        else
            state.githubSyncButton.Text = "GitHub  ·  Pending"
            state.githubSyncButton.BackgroundColor3 = palette and palette.amber or Color3.fromRGB(75, 53, 35)
        end
    end

    if state.webhookButton then
        state.webhookButton.Text = config.webhookEnabled and "Discord  ·  ON" or "Discord  ·  OFF"
        state.webhookButton.BackgroundColor3 = config.webhookEnabled and (palette and palette.green or Color3.fromRGB(34, 65, 55)) or (palette and palette.surfaceRaised or Color3.fromRGB(31, 37, 44))
    end

    if state.behaviorButton then
        local learningText = state.behaviorLearningActive and state.behaviorLearningStatus or "OFF"
        state.behaviorButton.Text = "Player data  ·  " .. string.upper(tostring(learningText))
        state.behaviorButton.BackgroundColor3 = state.behaviorLearningActive and (palette and palette.green or Color3.fromRGB(34, 65, 55)) or (palette and palette.surfaceRaised or Color3.fromRGB(31, 37, 44))
    end

    if state.observedReplayButton then
        state.observedReplayButton.Text = state.observedPlayback.playing and "Stop observed combo" or "Replay learned combo"
        state.observedReplayButton.BackgroundColor3 = state.observedPlayback.playing and (palette and palette.accentSoft or Color3.fromRGB(66, 42, 31)) or (palette and palette.surfaceRaised or Color3.fromRGB(31, 37, 44))
    end

    if state.observedAutoButton then
        state.observedAutoButton.Text = "Auto learned combos  ·  " .. (state.observedAutoUse and "ON" or "OFF")
        state.observedAutoButton.BackgroundColor3 = state.observedAutoUse and (palette and palette.green or Color3.fromRGB(34, 65, 55)) or (palette and palette.surfaceRaised or Color3.fromRGB(31, 37, 44))
    end

    if state.personalityButton then
        local styleText = config.personalityMode == "AUTO" and ("Auto / " .. config.combatPersonality) or config.combatPersonality
        styleText = string.lower(styleText)
        styleText = string.upper(string.sub(styleText, 1, 1)) .. string.sub(styleText, 2)
        state.personalityButton.Text = "Style  ·  " .. string.upper(styleText)
    end

    if state.aggressionButton then
        state.aggressionButton.Text = string.format("Aggression  ·  %.0f%%", config.aggressionLevel * 100)
    end

    if state.leaderboardLabel and now - state.lastLeaderboardUpdate >= 0.8 then
        state.lastLeaderboardUpdate = now
        local ranked = {}
        for _, combo in ipairs(state.learnedCombos) do
            local attempts = tonumber(combo.labAttempts) or 0
            if combo.labCandidate and attempts > 0 then
                local total = tonumber(combo.labRewardTotal) or 0
                local penalties = tonumber(combo.labPlayerDamagePenalties) or 0
                local reward = math.clamp(total / attempts - (penalties / attempts) * 0.35, 0, 1)
                table.insert(ranked, {name = combo.name, attempts = attempts, reward = reward})
            end
        end
        table.sort(ranked, function(a, b) return a.reward > b.reward end)
        local entries = {}
        for index = 1, math.min(2, #ranked) do
            local entry = ranked[index]
            table.insert(entries, string.format("%s  %d%%", entry.name, math.floor(entry.reward * 100 + 0.5)))
        end
        state.leaderboardLabel.Text = #entries > 0 and ("Top Lab route  ·  " .. table.concat(entries, "   /   ")) or "No tested combos yet"
    end

    if state.debugLabel then
        local threat = math.floor((state.threatConfidence or 0) * 100 + 0.5)
        local playerComboAttempts = 0
        local playerComboHits = 0
        local observedSequenceCount = 0
        for _, profile in pairs(state.behaviorProfiles) do
            if type(profile) == "table" then
                observedSequenceCount += #(profile.sequences or {})
            end
        end
        local playerActionAttempts = 0
        local playerActionHits = 0
        local playerActionDamage = 0
        for _, combo in ipairs(state.learnedCombos) do
            playerComboAttempts += tonumber(combo.playerAttempts) or 0
            playerComboHits += tonumber(combo.playerHits) or 0
        end
        for _, metric in pairs(state.playerAttackStats) do
            playerActionAttempts += tonumber(metric.attempts) or 0
            playerActionHits += tonumber(metric.hits) or 0
            playerActionDamage += tonumber(metric.damage) or 0
        end

        local playerComboRate = playerComboHits / math.max(playerComboAttempts, 1) * 100
        local attackHitRate = playerActionHits / math.max(playerActionAttempts, 1) * 100
        local damageTaken = tonumber(state.lossLearning.totalDamage) or 0
        local punishCount = tonumber(state.defenseStats.COUNTER and state.defenseStats.COUNTER.successes) or 0
        local tracking = state.getTargetTracking(state.target)
        local targetProfile = state.target and state.opponentProfiles[state.getTargetProfileKey(state.target)]
        local movementRead = targetProfile and tostring(targetProfile.predictedMovementState or "UNKNOWN") or "UNKNOWN"
        local movementConfidence = tonumber(targetProfile and targetProfile.movementPredictionConfidence) or 0
        local prediction, predictionConfidence = state.getPredictedOpponentAttack(state.target)
        local predictionText = prediction and string.format("READ %.0f%%", predictionConfidence * 100) or "NO READ"
        local decisionText = tostring(state.lastDecision or "waiting"):upper()
        if #decisionText > 32 then decisionText = string.sub(decisionText, 1, 29) .. "..." end
        local targetStateText = state.target and state.getOpponentCombatState(state.target, state.distTo(state.target)) or "NO TARGET"

        state.debugLabel.Text = string.format(
            "COMBOS %d / %.0f%%  |  OBS %d  |  PUNISHES %d\nACTIONS %.0f%%  |  DEALT %.0f  |  TAKEN %.0f\nSTYLE %s  |  STRATEGY %s\nTARGET %s  |  MOVE %s > %s  %.0f%%\nNEXT %s  |  %s  |  SAVE %s",
            playerComboAttempts,
            playerComboRate,
            observedSequenceCount,
            punishCount,
            attackHitRate,
            playerActionDamage,
            damageTaken,
            config.combatPersonality,
            state.opponentStrategy,
            targetStateText,
            tracking and tracking.movement or "UNKNOWN",
            movementRead,
            movementConfidence * 100,
            decisionText,
            predictionText,
            tostring(state.githubSyncStatus or "Saved")
        )
        if state.metricThreatValue then state.metricThreatValue.Text = string.format("%d%%", threat) end
        if state.metricPlayerValue then state.metricPlayerValue.Text = string.format("%.0f%%", playerComboRate) end
        if state.metricLabValue then state.metricLabValue.Text = tostring(state.comboLab.attempts) end
    end
end

local function setFeedbackTarget(label, comboName)
    state.lastFeedbackLabel = label
    state.lastFeedbackCombo = comboName
    state.lastFeedbackScope = state.target and state.getTargetType(state.target) or "PLAYER"
    if state.lastFeedbackScope == "NPC" and comboName and config.comboLabEnabled and state.comboLab.enabled then
        for _, combo in ipairs(state.learnedCombos) do
            if combo.name == comboName then
                if combo.labCandidate then state.lastFeedbackScope = "LAB" end
                break
            end
        end
    end
    state.lastFeedbackAt = os.clock()
    state.lastFeedbackUsed = false
    updateFeedbackUI()
end

local function sendKey(name, down, force)
    local key = Enum.KeyCode[name]
    if not key then
        state.lastInputError = "unknown key " .. tostring(name)
        return false
    end

    local currentlyDown = state.injectedKeys[name] == true
    if currentlyDown == down and not force then
        return true
    end

    state.lastAIKeyAt[name] = os.clock()
    local code = keyCodes[name]
    local backend = not down and state.injectedKeyBackend[name] or nil

    if not down and backend == "VIM" and virtualInputManager then
        local success = pcall(function()
            virtualInputManager:SendKeyEvent(false, key, false, game)
        end)
        if success then
            state.injectedKeys[name] = nil
            state.injectedKeyBackend[name] = nil
            return true
        end
    elseif not down and backend == "KEYDOWN" and code and keyup then
        local success = pcall(keyup, code)
        if success then
            state.injectedKeys[name] = nil
            state.injectedKeyBackend[name] = nil
            return true
        end
    elseif not down and backend == "KEYPRESS" and code and keyrelease then
        local success = pcall(keyrelease, code)
        if success then
            state.injectedKeys[name] = nil
            state.injectedKeyBackend[name] = nil
            return true
        end
    end

    if virtualInputManager and (down or backend ~= "VIM") then
        local success = pcall(function()
            virtualInputManager:SendKeyEvent(down, key, false, game)
        end)
        if success then
            state.injectedKeys[name] = down or nil
            state.injectedKeyBackend[name] = down and "VIM" or nil
            return true
        end
    end

    if code and keydown and keyup and (down or backend ~= "KEYDOWN") then
        local success = pcall(function()
            if down then keydown(code) else keyup(code) end
        end)
        if success then
            state.injectedKeys[name] = down or nil
            state.injectedKeyBackend[name] = down and "KEYDOWN" or nil
            return true
        end
    end

    if code and keypress and keyrelease and (down or backend ~= "KEYPRESS") then
        local success = pcall(function()
            if down then keypress(code) else keyrelease(code) end
        end)
        if success then
            state.injectedKeys[name] = down or nil
            state.injectedKeyBackend[name] = down and "KEYPRESS" or nil
            return true
        end
    end

    state.lastInputError = (down and "no supported key input method for " or "could not release key ") .. tostring(name)
    return false
end

local function stopAutoRun(resetSprint)
    state.sprintToken += 1
    state.sprintStarting = false

    if state.sprintHeld or state.injectedKeys.W then
        sendKey("W", false)
    end

    state.sprintHeld = false

    if resetSprint == true then
        state.sprintPrimed = false
    end
end

local function startAutoRun()
    if not config.autoRun or state.sprintHeld or state.sprintStarting or manualMovementActive() then
        return false
    end

    if state.sprintPrimed then
        if sendKey("W", true) then
            state.sprintHeld = true
            state.sprintLastActivated = os.clock()
            return true
        end
        return false
    end

    state.sprintStarting = true
    state.sprintToken += 1
    local token = state.sprintToken

    task.spawn(function()
        if not sendKey("W", true) then
            state.sprintStarting = false
            return
        end

        task.wait(config.sprintTapDuration)

        if token ~= state.sprintToken or state.destroyed or not config.autoRun or manualMovementActive() then
            if state.injectedKeys.W then
                sendKey("W", false)
            end
            state.sprintStarting = false
            return
        end

        sendKey("W", false)
        task.wait(config.sprintTapGap)

        if token ~= state.sprintToken or state.destroyed or not config.autoRun or manualMovementActive() then
            state.sprintStarting = false
            return
        end

        if sendKey("W", true) then
            state.sprintHeld = true
            state.sprintPrimed = true
            state.sprintLastActivated = os.clock()
            state.log("AUTO RUN | double tap registered; sprint held for pursuit")
        end

        state.sprintStarting = false
    end)

    return true
end

local function tapKey(name)
    state.lastInputError = nil
    if not sendKey(name, true) then
        return false
    end

    task.wait(config.inputTapTime)
    if not sendKey(name, false, true) then
        state.lastInputError = state.lastInputError or ("could not release " .. tostring(name))
        return false
    end
    return true
end

local function sendMouse(down)
    local mouse = localPlayer:GetMouse()
    if down then state.lastAIMouseAt = os.clock() end

    if not down and state.mouseClickFallback then
        state.mouseClickFallback = false
        state.injectedMouseBackend = nil
        return true
    end

    local backend = not down and state.injectedMouseBackend or nil
    if not down and backend == "VIM" and virtualInputManager then
        local success = pcall(function()
            virtualInputManager:SendMouseButtonEvent(mouse.X, mouse.Y, 0, false, game, 0)
        end)
        if success then
            state.injectedMouseDown = false
            state.injectedMouseBackend = nil
            return true
        end
    elseif not down and backend == "PRESS" and mouse1release then
        local success = pcall(mouse1release)
        if success then
            state.injectedMouseDown = false
            state.injectedMouseBackend = nil
            return true
        end
    end

    if virtualInputManager and (down or backend ~= "VIM") then
        local success = pcall(function()
            virtualInputManager:SendMouseButtonEvent(mouse.X, mouse.Y, 0, down, game, 0)
        end)
        if success then
            state.injectedMouseDown = down
            state.injectedMouseBackend = down and "VIM" or nil
            state.mouseClickFallback = false
            return true
        end
    end

    if down and mouse1press then
        local success = pcall(mouse1press)
        if success then
            state.injectedMouseDown = true
            state.injectedMouseBackend = "PRESS"
            return true
        end
    end

    if not down and mouse1release and state.injectedMouseDown and backend ~= "PRESS" then
        local success = pcall(mouse1release)
        if success then
            state.injectedMouseDown = false
            state.injectedMouseBackend = nil
            return true
        end
    end

    if down and mouse1click then
        local success = pcall(mouse1click)
        if success then
            state.mouseClickFallback = true
            state.injectedMouseBackend = "CLICK"
            return true
        end
    end

    state.lastInputError = down and "no supported mouse input method" or "could not release mouse input"
    return false
end

local function tapMouse()
    state.lastInputError = nil
    if not sendMouse(true) then return false end

    local releaseAt = os.clock() + config.inputTapTime
    local timeoutAt = releaseAt + config.inputMaxHoldTime
    local holding = state.getLocalHoldingM1()

    if holding ~= nil then
        repeat
            task.wait()
            holding = state.getLocalHoldingM1()
        until os.clock() >= releaseAt and holding == true or os.clock() >= timeoutAt
    else
        task.wait(config.inputTapTime)
    end

    if not sendMouse(false) then
        state.lastInputError = state.lastInputError or "could not release mouse input"
        return false
    end
    return true
end

local function releaseInjected()
    state.blockToken += 1

    local preserveSprint = config.autoRun and state.sprintHeld
        and state.approaching and not manualMovementActive()

    if not preserveSprint then
        stopAutoRun()
    end

    local keys = {}

    for name in pairs(state.injectedKeys) do
        if name ~= "W" or not preserveSprint then
            table.insert(keys, name)
        end
    end

    for _, name in ipairs(keys) do
        sendKey(name, false, true)
    end

    if state.injectedMouseDown or state.mouseClickFallback then
        sendMouse(false)
    end

    state.blockHeld = false
    state.blockUntil = 0
end

local function clearPath()
    local navigation = state.navigation

    if navigation.blockedConnection then
        navigation.blockedConnection:Disconnect()
        navigation.blockedConnection = nil
    end

    if navigation.path then
        pcall(function()
            navigation.path:Destroy()
        end)
    end

    navigation.path = nil
    navigation.waypoints = {}
    navigation.waypointIndex = 1
    navigation.blocked = false
    navigation.lastGoal = nil
    navigation.targetUserId = nil
    navigation.lastProgressPosition = nil
    navigation.lastJumpIndex = nil
    navigation.lastMoveGoal = nil
end

local function yieldToPlayerMovement()
    if not config.respectPlayerMovement then return end

    state.manualMovementUntil = os.clock() + config.manualMovementGrace
    stopAutoRun(true)

    local navigation = state.navigation
    local wasApproaching = state.approaching or navigation.path ~= nil or navigation.computing
    if not wasApproaching then return end

    navigation.token += 1
    navigation.computing = false
    clearPath()
    navigation.forcePath = false
    navigation.lastMoveCommand = 0
    state.approaching = false

    local root = state.getRoot(localPlayer.Character)
    local humanoid = state.getHumanoid(localPlayer.Character)
    if root and humanoid then
        humanoid:MoveTo(root.Position)
    end
end

local function stopApproaching()
    stopAutoRun()
    local navigation = state.navigation
    local wasApproaching = state.approaching or navigation.path ~= nil or navigation.computing

    navigation.token += 1
    navigation.computing = false
    clearPath()
    navigation.forcePath = false

    if wasApproaching then
        local root = state.getRoot(localPlayer.Character)
        local humanoid = state.getHumanoid(localPlayer.Character)

        if root and humanoid and not manualMovementActive() then
            humanoid:MoveTo(root.Position)
        end
    end

    state.approaching = false
    state.navigationMode = "NONE"
    navigation.lastMoveCommand = 0
end

local function cancelAutomation()
    state.comboToken += 1
    state.busy = false
    state.busySince = nil
    state.dashing = false
    state.dashSequence += 1
    state.dashIntent = nil
    state.dashTarget = nil
    state.dashDirection = nil
    state.dashTrackingUntil = 0
    restoreCameraLock()
    state.comboTarget = nil
    state.comboChainTarget = nil
    state.comboChainStartedAt = 0
    state.comboChainUntil = 0
    state.comboChainCount = 0
    state.comboCameraYawTarget = nil
    state.comboCameraYawOffset = 0
    if state.setShiftLock then state.setShiftLock(false) end

    releaseInjected()
    stopApproaching()
end

local function desiredPathGoal(target, myRoot, targetRoot)
    local tracking = state.getTargetTracking(target)
    local predictedPosition = state.getPredictedTargetPosition(target) or targetRoot.Position

    if tracking and tracking.confidence >= 0.35 and tracking.lateralSpeed >= 2.8 then
        local awayFromUs = Vector3.new(
            targetRoot.Position.X - myRoot.Position.X,
            0,
            targetRoot.Position.Z - myRoot.Position.Z
        )
        if awayFromUs.Magnitude > 0.05 then
            local radialVelocity = awayFromUs.Unit * tracking.radialSpeed
            local lateralVelocity = tracking.velocity - radialVelocity
            predictedPosition += lateralVelocity * 0.10
        end
    end

    local offset = Vector3.new(
        myRoot.Position.X - predictedPosition.X,
        0,
        myRoot.Position.Z - predictedPosition.Z
    )

    if offset.Magnitude < 0.1 then
        local look = targetRoot.CFrame.LookVector
        offset = Vector3.new(-look.X, 0, -look.Z)
    end

    if offset.Magnitude < 0.1 then
        offset = Vector3.new(0, 0, 1)
    end

    local opponentProfile = state.opponentProfiles[state.getTargetProfileKey(target)]
    local preferredRange = tonumber(opponentProfile and opponentProfile.preferredAttackRange)
    local spacing = state.m1CloseTarget == target and config.m1PreferredDistance or config.chaseStopDistance
    if state.m1CloseTarget ~= target and preferredRange and preferredRange > 0 then
        spacing += math.clamp((preferredRange - config.attackRange) * 0.12, -0.65, 0.85)
    end

    return predictedPosition + offset.Unit * spacing
end

local function applyPathfindingPassThrough(instance)
    if state.destroyed or not instance:IsA("BasePart") then return end
    if not instance:IsDescendantOf(Workspace) then return end
    local localCharacter = localPlayer.Character
    if localCharacter and instance:IsDescendantOf(localCharacter) then return end

    local model = instance:FindFirstAncestorOfClass("Model")
    if model and model:FindFirstChildOfClass("Humanoid") then return end
    if not instance.CanCollide or instance.Transparency < config.pathTransparentPassThrough then return end
    if instance:FindFirstChild("SaitamaAIPathPassThrough") then return end

    local modifier = Instance.new("PathfindingModifier")
    modifier.Name = "SaitamaAIPathPassThrough"
    modifier.PassThrough = true
    modifier.Parent = instance
    state.pathfindingPassThroughModifiers[modifier] = true
end

local function preparePathfindingPassThrough()
    if state.pathfindingPassThroughPrepared or state.pathfindingPassThroughScanning then return end

    if not state.pathfindingPassThroughConnection then
        state.pathfindingPassThroughConnection = Workspace.DescendantAdded:Connect(function(instance)
            if instance:IsA("BasePart") then
                task.defer(applyPathfindingPassThrough, instance)
            end
        end)
    end

    state.pathfindingPassThroughScanning = true
    task.spawn(function()
        local descendants = Workspace:GetDescendants()
        for index, instance in ipairs(descendants) do
            if state.destroyed then
                state.pathfindingPassThroughScanning = false
                return
            end
            if instance:IsA("BasePart") then
                applyPathfindingPassThrough(instance)
            end
            if index % 120 == 0 then
                task.wait()
            end
        end
        state.pathfindingPassThroughScanning = false
        state.pathfindingPassThroughPrepared = true
        state.log("PATH PASS-THROUGH READY | non-collidable and nearly invisible parts ignored")
    end)
end

preparePathfindingPassThrough()

local function requestPath(target)
    local navigation = state.navigation
    local now = os.clock()
    local myRoot = state.getRoot(localPlayer.Character)
    local targetRoot = target and state.getRoot(target.Character)
    local humanoid = state.getHumanoid(localPlayer.Character)

    if not myRoot or not targetRoot or not humanoid or navigation.computing then
        return false
    end

    local goal = desiredPathGoal(target, myRoot, targetRoot)
    local targetId = state.getTargetId(target)
    if navigation.failedTargetId == targetId and now < navigation.failedUntil then
        if not navigation.lastFailedGoal or (goal - navigation.lastFailedGoal).Magnitude < config.pathFailureGoalResetDistance then
            return false
        end
    end

    if now - navigation.lastCompute < config.pathRecomputeInterval then
        return false
    end

    navigation.lastCompute = now
    navigation.token += 1
    navigation.computing = true
    navigation.blocked = false

    local token = navigation.token
    local startPosition = myRoot.Position

    clearPath()
    navigation.token = token
    navigation.computing = true
    navigation.lastCompute = now
    navigation.lastGoal = goal
    navigation.targetUserId = state.getTargetId(target)
    state.approaching = true
    state.navigationMode = "COMPUTING"

    task.spawn(function()
        while state.pathfindingPassThroughScanning and not state.destroyed do
            task.wait()
        end
        if state.destroyed then
            navigation.computing = false
            return
        end

        local createSuccess, path = pcall(function()
            return PathfindingService:CreatePath({
                AgentRadius = config.pathAgentRadius,
                AgentHeight = config.pathAgentHeight,
                AgentCanJump = config.pathAgentCanJump,
                AgentJumpHeight = config.pathAgentJumpHeight,
                AgentMaxSlope = config.pathAgentMaxSlope,
                WaypointSpacing = 4,
            })
        end)

        if not createSuccess or not path then
            if token == navigation.token then
                navigation.computing = false
                if navigation.failedTargetId ~= navigation.targetUserId then navigation.pathFailureCount = 0 end
                navigation.failedTargetId = navigation.targetUserId
                navigation.lastFailedGoal = goal
                navigation.pathFailureCount = math.min((navigation.pathFailureCount or 0) + 1, 5)
                local retryDelay = math.min(config.noPathRetry * (2 ^ math.min(navigation.pathFailureCount - 1, 3)), config.noPathRetryMax)
                navigation.failedUntil = os.clock() + retryDelay
                navigation.blocked = false
                if os.clock() - (navigation.lastFailureLogAt or -math.huge) >= config.pathFailureLogInterval then
                    navigation.lastFailureLogAt = os.clock()
                    state.log("PATH FAILED | could not create path | retry in " .. string.format("%.1f", retryDelay) .. "s")
                end
            end
            return
        end

        local computeSuccess = pcall(function()
            path:ComputeAsync(startPosition, goal)
        end)

        if token ~= navigation.token or state.destroyed then
            pcall(function()
                path:Destroy()
            end)
            return
        end

        navigation.computing = false

        if not computeSuccess or path.Status ~= Enum.PathStatus.Success then
            pcall(function()
                path:Destroy()
            end)

            if navigation.failedTargetId ~= navigation.targetUserId then navigation.pathFailureCount = 0 end
            navigation.failedTargetId = navigation.targetUserId
            navigation.lastFailedGoal = goal
            navigation.pathFailureCount = math.min((navigation.pathFailureCount or 0) + 1, 5)
            local retryDelay = math.min(config.noPathRetry * (2 ^ math.min(navigation.pathFailureCount - 1, 3)), config.noPathRetryMax)
            navigation.failedUntil = os.clock() + retryDelay
            navigation.blocked = false

            if state.hasLineOfSight(target) then
                navigation.forcePath = false
            else
                state.unreachableTargets[state.getTargetId(target)] = os.clock() + math.max(2.5, retryDelay)
            end

            if os.clock() - (navigation.lastFailureLogAt or -math.huge) >= config.pathFailureLogInterval then
                navigation.lastFailureLogAt = os.clock()
                state.log("PATH FAILED | no walkable route to " .. target.Name .. " | retry in " .. string.format("%.1f", retryDelay) .. "s")
            end
            return
        end

        local waypoints = path:GetWaypoints()

        if #waypoints == 0 then
            pcall(function()
                path:Destroy()
            end)
            if navigation.failedTargetId ~= navigation.targetUserId then navigation.pathFailureCount = 0 end
            navigation.failedTargetId = navigation.targetUserId
            navigation.lastFailedGoal = goal
            navigation.pathFailureCount = math.min((navigation.pathFailureCount or 0) + 1, 5)
            local retryDelay = math.min(config.noPathRetry * (2 ^ math.min(navigation.pathFailureCount - 1, 3)), config.noPathRetryMax)
            navigation.failedUntil = os.clock() + retryDelay
            navigation.blocked = false
            if state.hasLineOfSight(target) then navigation.forcePath = false end
            if os.clock() - (navigation.lastFailureLogAt or -math.huge) >= config.pathFailureLogInterval then
                navigation.lastFailureLogAt = os.clock()
                state.log("PATH FAILED | empty waypoint result | retry in " .. string.format("%.1f", retryDelay) .. "s")
            end
            return
        end

        navigation.path = path
        state.navigationMode = "PATHFINDING"
        navigation.waypoints = waypoints
        navigation.waypointIndex = math.min(2, #waypoints)
        navigation.blocked = false
        navigation.forcePath = false
        navigation.failedUntil = 0
        navigation.pathFailureCount = 0
        navigation.failedTargetId = nil
        navigation.lastFailedGoal = nil
        navigation.lastProgressCheck = os.clock()
        navigation.lastProgressPosition = myRoot.Position
        navigation.lastMoveCommand = 0
        navigation.lastJumpIndex = nil
        state.unreachableTargets[state.getTargetId(target)] = nil

        navigation.blockedConnection = path.Blocked:Connect(function(blockedWaypointIndex)
            if token == navigation.token and blockedWaypointIndex >= navigation.waypointIndex then
                navigation.blocked = true
            end
        end)
    end)

    return true
end

local function requestNavigationJump(humanoid, now, jumpKey)
    local navigation = state.navigation
    if not humanoid or state.busy or state.dashing or now < state.ultimateMovementPauseUntil then
        return false
    end

    if humanoid.FloorMaterial == Enum.Material.Air then return false end
    local humanoidState = humanoid:GetState()
    if humanoidState == Enum.HumanoidStateType.Jumping or humanoidState == Enum.HumanoidStateType.Freefall
        or humanoidState == Enum.HumanoidStateType.Seated then
        return false
    end

    if now - navigation.lastJumpAt < config.pathJumpCooldown then return false end
    if jumpKey and navigation.lastJumpIndex == jumpKey
        and now - navigation.lastJumpAt < config.pathJumpRetryCooldown then return false end

    humanoid.Jump = true
    navigation.lastJumpAt = now
    navigation.lastJumpIndex = jumpKey or "NAVIGATION"
    return true
end

local function walkToward(target)
    if manualMovementActive() then
        stopAutoRun(true)
        return
    end

    local navigation = state.navigation
    local humanoid = state.getHumanoid(localPlayer.Character)
    local myRoot = state.getRoot(localPlayer.Character)
    local targetRoot = target and state.getRoot(target.Character)

    if not humanoid or not myRoot or not targetRoot then
        stopAutoRun(true)
        return
    end

    local now = os.clock()
    local targetDistance = (targetRoot.Position - myRoot.Position).Magnitude
    local targetId = state.getTargetId(target)
    local goal = desiredPathGoal(target, myRoot, targetRoot)
    local targetChanged = navigation.targetUserId ~= nil and navigation.targetUserId ~= targetId

    if targetChanged then
        navigation.token += 1
        navigation.computing = false
        clearPath()
        navigation.forcePath = false
        navigation.failedUntil = 0
        navigation.pathFailureCount = 0
        navigation.failedTargetId = nil
        navigation.lastFailedGoal = nil
    end

    if state.hasLineOfSight(target) and not navigation.forcePath then
        if navigation.path or navigation.computing then
            navigation.token += 1
            navigation.computing = false
            clearPath()
        end

        navigation.targetUserId = targetId
        navigation.lastGoal = goal
        navigation.blocked = false
        state.approaching = true
        state.navigationMode = "DIRECT"
        if targetDistance > config.autoRunStopDistance then
            startAutoRun()
        elseif state.sprintHeld then
            stopAutoRun()
        end

        local moveGoalChanged = not navigation.lastMoveGoal
            or (goal - navigation.lastMoveGoal).Magnitude >= config.directMoveGoalThreshold
        local moveCommandExpired = now - navigation.lastMoveCommand >= config.directMoveRefreshInterval
        if now - navigation.lastMoveCommand >= config.directMoveInterval and (moveGoalChanged or moveCommandExpired) then
            humanoid:MoveTo(goal)
            navigation.lastMoveCommand = now
            navigation.lastMoveGoal = goal
        end

        if targetDistance > config.attackRange + 1 and now - navigation.lastJumpAt >= config.pathJumpCooldown then
            local direction = Vector3.new(goal.X - myRoot.Position.X, 0, goal.Z - myRoot.Position.Z)
            if direction.Magnitude > 0.1 then
                local lowOrigin = myRoot.Position + Vector3.new(0, 1.1, 0)
                local lookDirection = direction.Unit * math.min(config.directObstacleJumpDistance, direction.Magnitude)
                local lowHit = state.raycastCollidable(lowOrigin, lookDirection, target)
                local highHit = state.raycastCollidable(lowOrigin + Vector3.new(0, 3.2, 0), lookDirection, target)
                if lowHit and not highHit then
                    requestNavigationJump(humanoid, now, "DIRECT_OBSTACLE")
                elseif not lowHit then
                    navigation.lastJumpIndex = nil
                end
            end
        end

        if now - navigation.lastProgressCheck >= config.stuckCheckInterval then
            local previousPosition = navigation.lastProgressPosition or myRoot.Position
            local moved = (myRoot.Position - previousPosition).Magnitude

            if moved < config.stuckDistanceThreshold and state.distTo(target) > config.attackRange + 2 then
                requestNavigationJump(humanoid, now, "DIRECT_STUCK")
                navigation.forcePath = true
                navigation.blocked = true
                navigation.lastGoal = nil
                navigation.failedUntil = 0
                navigation.lastCompute = -math.huge
                state.log("DIRECT PURSUIT STUCK | jumping and switching to pathfinding")
            end

            navigation.lastProgressPosition = myRoot.Position
            navigation.lastProgressCheck = now
        end

        return
    end

    local goalMoved = navigation.lastGoal and (goal - navigation.lastGoal).Magnitude >= config.pathTargetMoveThreshold

    if navigation.blocked or goalMoved or not navigation.path and not navigation.computing and now >= navigation.failedUntil then
        requestPath(target)
    end

    local waypoint = navigation.waypoints[navigation.waypointIndex]

    if not navigation.path or navigation.computing or not waypoint or navigation.blocked then
        if not navigation.path and not navigation.computing and now < navigation.failedUntil then
            local direction = Vector3.new(goal.X - myRoot.Position.X, 0, goal.Z - myRoot.Position.Z)
            if direction.Magnitude > 0.1 and targetDistance > config.autoRunStopDistance then
                local moveDirection = direction.Unit
                local origin = myRoot.Position + Vector3.new(0, 1.1, 0)
                local obstacle = state.raycastCollidable(origin, moveDirection * math.min(4.5, direction.Magnitude), target)
                if obstacle then
                    local side = Vector3.new(-moveDirection.Z, 0, moveDirection.X)
                    local leftBlocked = state.raycastCollidable(origin, -side * 3.5, target) ~= nil
                    local rightBlocked = state.raycastCollidable(origin, side * 3.5, target) ~= nil
                    if not leftBlocked then
                        moveDirection = -side
                    elseif not rightBlocked then
                        moveDirection = side
                    end
                end
                humanoid:Move(moveDirection, false)
                startAutoRun()
                state.approaching = true
                state.navigationMode = "DIRECT FALLBACK"
                state.lastDecision = "path unavailable; moving directly while pathfinding retries"
            else
                humanoid:Move(Vector3.zero, false)
                stopAutoRun()
                state.navigationMode = "PATH RETRY"
                state.lastDecision = "inside approach range; waiting for a viable route"
            end
            return
        end

        if navigation.computing and targetDistance > config.autoRunStopDistance then
            startAutoRun()
        elseif state.sprintHeld and targetDistance <= config.autoRunStopDistance then
            stopAutoRun()
        end

        if navigation.blocked and not navigation.computing then
            requestPath(target)
            if navigation.computing and targetDistance > config.autoRunStopDistance then
                startAutoRun()
            end
        end
        return
    end

    if (myRoot.Position - waypoint.Position).Magnitude <= config.pathWaypointReachDistance then
        navigation.waypointIndex += 1
        waypoint = navigation.waypoints[navigation.waypointIndex]

        if not waypoint then
            stopAutoRun()
            clearPath()
            state.approaching = false
            state.navigationMode = "NONE"
            return
        end
    end

    state.approaching = true
    if targetDistance > config.autoRunStopDistance then
        startAutoRun()
    elseif state.sprintHeld then
        stopAutoRun()
    end

    if waypoint.Action == Enum.PathWaypointAction.Jump then
        requestNavigationJump(humanoid, now, navigation.waypointIndex)
    end

    local waypointChanged = not navigation.lastMoveGoal
        or (waypoint.Position - navigation.lastMoveGoal).Magnitude >= 0.8
    local waypointCommandExpired = now - navigation.lastMoveCommand >= 0.34
    if now - navigation.lastMoveCommand >= config.movementInterval and (waypointChanged or waypointCommandExpired) then
        humanoid:MoveTo(waypoint.Position)
        navigation.lastMoveCommand = now
        navigation.lastMoveGoal = waypoint.Position
    end

    if now - navigation.lastProgressCheck >= config.stuckCheckInterval then
        local previousPosition = navigation.lastProgressPosition or myRoot.Position
        local moved = (myRoot.Position - previousPosition).Magnitude
        local waypointDistance = (myRoot.Position - waypoint.Position).Magnitude

        if moved < config.stuckDistanceThreshold and waypointDistance > config.pathWaypointReachDistance + 1 then
            requestNavigationJump(humanoid, now, "PATH_STUCK_" .. tostring(navigation.waypointIndex))
            navigation.blocked = true
            navigation.forcePath = true
            navigation.lastCompute = -math.huge
            state.log("NAVIGATION STUCK | jumping and recalculating route")
        end

        navigation.lastProgressPosition = myRoot.Position
        navigation.lastProgressCheck = now
    end
end

state.maintainCombatFootwork = function(target, distance, committed)
    if not target or state.dashing or manualMovementActive() then
        return false
    end

    local character = localPlayer.Character
    local humanoid = state.getHumanoid(character)
    local root = state.getRoot(character)
    local targetRoot = state.getRoot(target.Character)
    if not humanoid or not root or not targetRoot or humanoid.Health <= 0 then
        return false
    end

    if state.targetBlocking == true and state.isBehindGuard(target) then
        local navigation = state.navigation
        if navigation.path or navigation.computing then
            navigation.token += 1
            navigation.computing = false
            clearPath()
            navigation.forcePath = false
        end
        humanoid:MoveTo(root.Position)
        state.approaching = false
        state.navigationMode = "GUARD REAR HOLD"
        state.faceTarget(target)
        state.footworkMode = "GUARD REAR HOLD"
        return true
    end

    distance = (targetRoot.Position - root.Position).Magnitude
    if distance > config.attackRange + 0.75 or not state.hasLineOfSight(target) then
        walkToward(target)
        state.footworkMode = "APPROACH"
        return true
    end

    local navigation = state.navigation
    if navigation.path or navigation.computing then
        navigation.token += 1
        navigation.computing = false
        clearPath()
        navigation.forcePath = false
    end

    local now = os.clock()
    local targetId = state.getTargetId(target)
    local profile = state.opponentProfiles[state.getTargetProfileKey(target)]
    local tracking = state.getTargetTracking(target)
    local targetMovement = tracking and tracking.movement or "UNKNOWN"
    local targetAttacking = state.targetAttacking == true
    local targetVelocity = targetRoot.AssemblyLinearVelocity
    local targetRight = targetRoot.CFrame.RightVector
    local lateralSpeed = targetVelocity:Dot(targetRight)
    local targetChanged = state.footworkTargetId ~= targetId
    local movementChanged = state.footworkObservedMovement ~= targetMovement
    local attackChanged = state.footworkObservedAttack ~= targetAttacking
    local refreshPattern = targetChanged or movementChanged or attackChanged or now >= state.footworkSwitchAt

    if targetChanged then
        state.footworkTargetId = targetId
        state.footworkDirection = math.random(0, 1) == 0 and -1 or 1
    elseif now >= state.footworkSwitchAt or movementChanged or attackChanged then
        if math.random() < 0.64 then
            state.footworkDirection = -state.footworkDirection
        elseif math.random() < 0.38 then
            state.footworkDirection = math.random(0, 1) == 0 and -1 or 1
        end
        refreshPattern = true
    end

    if refreshPattern then
        local attackFrequency = tonumber(profile and profile.attackFrequency) or 0
        local blocking = tonumber(profile and profile.blocking) or 0
        local strafing = tonumber(profile and profile.strafing) or 0
        local retreating = tonumber(profile and profile.retreating) or 0
        local radius = config.combatFootworkRadius
        local roll = math.random()

        if math.abs(lateralSpeed) >= 3.2 then
            state.footworkDirection = lateralSpeed > 0 and -1 or 1
        elseif (tonumber(profile and profile.rightStrafe) or 0) > 0.58 then
            state.footworkDirection = -1
        elseif (tonumber(profile and profile.leftStrafe) or 0) > 0.58 then
            state.footworkDirection = 1
        elseif math.random() < 0.42 then
            state.footworkDirection = -state.footworkDirection
        end

        local predictedMovement = tostring(profile and profile.predictedMovementState or "UNKNOWN")
        local movementConfidence = tonumber(profile and profile.movementPredictionConfidence) or 0
        local movementReversalRate = tonumber(profile and profile.movementReversalRate) or 0
        local movementFacingStats = type(profile and profile.movementFacingStats) == "table" and profile.movementFacingStats or {}
        local movementFacingTotal = 0
        for _, count in pairs(movementFacingStats) do
            movementFacingTotal += math.max(0, tonumber(count) or 0)
        end
        local facingAwayRate = (tonumber(movementFacingStats.FACING_AWAY) or 0) / math.max(movementFacingTotal, 1)
        local sideOnRate = (tonumber(movementFacingStats.SIDE_ON) or 0) / math.max(movementFacingTotal, 1)
        local movementSamples = tonumber(profile and profile.movementSamples) or 0
        local jumpCount = tonumber(profile and profile.movementJumpCount) or 0
        local jumpInterval = tonumber(profile and profile.movementJumpInterval) or 0
        local lastJumpAt = tonumber(profile and profile.movementLastJumpAt) or 0
        local airborneTendency = tonumber(profile and profile.airborne) or 0

        if targetAttacking then
            state.footworkPattern = roll < 0.62 and "ATTACK SLIP" or "ANGLE CHANGE"
            radius += 0.45
        elseif blocking >= 0.48 then
            state.footworkPattern = roll < 0.58 and "CLOSE FEINT" or "WIDE ORBIT"
            radius += roll < 0.58 and -0.5 or 0.45
        elseif attackFrequency >= 0.5 then
            state.footworkPattern = roll < 0.62 and "BAIT" or "ANGLE CHANGE"
            radius += roll < 0.62 and 0.55 or 0.15
        elseif strafing >= 0.42 or targetMovement == "STRAFING LEFT" or targetMovement == "STRAFING RIGHT" then
            state.footworkPattern = "INTERCEPT"
            radius += 0.25
        elseif retreating >= 0.42 then
            state.footworkPattern = "PRESSURE"
            radius -= 0.25
        else
            state.footworkPattern = roll < 0.28 and "CLOSE FEINT" or roll < 0.56 and "WIDE ORBIT" or roll < 0.80 and "ANGLE CHANGE" or "BAIT"
            radius += roll < 0.28 and -0.3 or roll < 0.56 and 0.4 or roll < 0.80 and 0.1 or 0.5
        end

        if movementConfidence >= 0.56 then
            if predictedMovement == "STRAFE_LEFT" then
                state.footworkPattern = "INTERCEPT"
                state.footworkDirection = 1
                radius += 0.2
            elseif predictedMovement == "STRAFE_RIGHT" then
                state.footworkPattern = "INTERCEPT"
                state.footworkDirection = -1
                radius += 0.2
            elseif predictedMovement == "RETREATING" then
                state.footworkPattern = "PRESSURE"
                radius -= 0.35
            elseif predictedMovement == "APPROACHING" then
                state.footworkPattern = "ATTACK SLIP"
                radius += 0.25
            elseif predictedMovement == "STATIONARY" and movementReversalRate >= 0.28 then
                state.footworkPattern = "CLOSE FEINT"
            end
        end

        if movementSamples >= 18 and facingAwayRate >= 0.48 and not targetAttacking then
            state.footworkPattern = "PRESSURE"
            radius -= 0.28
        elseif movementSamples >= 18 and sideOnRate >= 0.52 and not targetAttacking then
            state.footworkPattern = "ANGLE CHANGE"
            radius += 0.12
        end

        local timeUntilExpectedJump = lastJumpAt > 0 and jumpInterval > 0 and lastJumpAt + jumpInterval - now or math.huge
        if jumpCount >= 4 and airborneTendency >= 0.18 and not state.targetIsAirborne(target)
            and timeUntilExpectedJump >= 0 and timeUntilExpectedJump <= 0.38 then
            state.footworkPattern = "INTERCEPT"
            radius -= 0.28
        elseif jumpCount >= 3 and airborneTendency >= 0.18 and not state.targetIsAirborne(target) then
            state.footworkPattern = "INTERCEPT"
            radius -= 0.18
        end

        state.footworkRadius = math.clamp(radius + math.random(-55, 55) / 100, 1.05, 3.55)
        state.footworkAngle = config.combatFootworkAngle * math.random(52, 164) / 100
        state.footworkSwitchAt = now + math.random(30, 106) / 100
        state.footworkObservedMovement = targetMovement
        state.footworkObservedAttack = targetAttacking
    end

    local predicted = state.getPredictedTargetPosition(target, 0.12, false) or targetRoot.Position
    local offset = Vector3.new(root.Position.X - predicted.X, 0, root.Position.Z - predicted.Z)
    if offset.Magnitude < 0.05 then
        local right = targetRoot.CFrame.RightVector
        offset = Vector3.new(right.X, 0, right.Z)
    end
    if offset.Magnitude < 0.05 then
        offset = Vector3.new(0, 0, 1)
    end

    local radius = committed and math.max(config.m1PreferredDistance, 0.9) or state.footworkRadius
    local direction = offset.Unit
    if state.footworkPattern == "ATTACK SLIP" then
        radius = math.max(radius, 2.35)
    elseif state.footworkPattern == "INTERCEPT" then
        radius = math.min(radius, 1.55)
    elseif state.footworkPattern == "PRESSURE" then
        radius = math.min(radius, 1.45)
    end
    if distance <= radius + 1 then
        local angleScale = state.footworkPattern == "ANGLE CHANGE" and 1.35
            or state.footworkPattern == "WIDE ORBIT" and 1.18
            or state.footworkPattern == "INTERCEPT" and 0.48
            or state.footworkPattern == "PRESSURE" and 0.62
            or state.footworkPattern == "ATTACK SLIP" and 1.45
            or 0.82
        local angle = state.footworkAngle * angleScale * state.footworkDirection
        local cosine = math.cos(angle)
        local sine = math.sin(angle)
        direction = Vector3.new(
            direction.X * cosine - direction.Z * sine,
            0,
            direction.X * sine + direction.Z * cosine
        )
    end

    local goal = Vector3.new(predicted.X, root.Position.Y, predicted.Z) + direction * radius
    local moveOffset = Vector3.new(goal.X - root.Position.X, 0, goal.Z - root.Position.Z)
    local obstacle = moveOffset.Magnitude > 0.5
        and state.raycastCollidable(root.Position + Vector3.new(0, 1.1, 0), moveOffset, target)
    if obstacle and obstacle.Distance < moveOffset.Magnitude - 0.65 then
        local side = Vector3.new(-moveOffset.Unit.Z, 0, moveOffset.Unit.X)
        local origin = root.Position + Vector3.new(0, 1.1, 0)
        local leftHit = state.raycastCollidable(origin, -side * 4.2, target)
        local rightHit = state.raycastCollidable(origin, side * 4.2, target)
        local leftClearance = leftHit and leftHit.Distance or 4.2
        local rightClearance = rightHit and rightHit.Distance or 4.2
        local chosenSide = leftClearance >= rightClearance and -side or side
        local clearance = math.max(leftClearance, rightClearance)
        if clearance >= 1.8 then
            goal = root.Position + chosenSide * math.min(3.2, clearance * 0.72) + moveOffset.Unit * 1.1
            state.footworkPattern = "OBSTACLE AVOIDANCE"
            state.lastDecision = "taking the clearer side around an obstacle during combat footwork"
        else
            walkToward(target)
            state.navigationMode = "PATHFINDING"
            state.footworkMode = "PATHFINDING"
            return true
        end
    end

    state.approaching = true
    state.navigationMode = "COMBAT FOOTWORK"
    navigation.targetUserId = targetId
    state.faceTarget(target)

    if now - navigation.lastMoveCommand >= config.combatFootworkInterval then
        humanoid:MoveTo(goal)
        navigation.lastMoveCommand = now
        navigation.lastMoveGoal = goal
        navigation.lastGoal = goal
    end

    if state.sprintHeld then
        stopAutoRun()
    end

    state.footworkMode = committed and "COMBO PRESSURE" or "ACTIVE PRESSURE"
    return true
end

local function getDashAimLeadTime(target)
    local profileKey = target and state.getTargetProfileKey(target)
    local profile = profileKey and state.opponentProfiles[profileKey]
    local tracking = target and state.getTargetTracking(target)
    local leadTime = tonumber(profile and profile.dashAimLeadTime) or config.dashAimLeadDefault

    if tracking then
        leadTime += math.min(0.015, tracking.lateralSpeed * 0.0012) * math.clamp(tracking.confidence, 0, 1)
    end

    local reversalRate = tonumber(profile and profile.movementReversalRate) or 0
    leadTime -= math.min(0.025, reversalRate * 0.03)
    return math.clamp(leadTime, config.dashAimLeadMin, config.dashAimLeadMax)
end

local function learnDashAimOutcome(target, hit)
    local profileKey = target and state.getTargetProfileKey(target)
    local profile = profileKey and state.opponentProfiles[profileKey]
    if not profile then return end

    profile.dashAimAttempts = (tonumber(profile.dashAimAttempts) or 0) + 1
    local currentLead = math.clamp(tonumber(profile.dashAimLeadTime) or config.dashAimLeadDefault, config.dashAimLeadMin, config.dashAimLeadMax)

    if hit then
        profile.dashAimHits = (tonumber(profile.dashAimHits) or 0) + 1
        profile.dashAimLeadTime = currentLead + (config.dashAimLeadDefault - currentLead) * 0.06
        return
    end

    profile.dashAimMisses = (tonumber(profile.dashAimMisses) or 0) + 1
    if state.dashHitClosestDistance > config.dashAimCalibrationDistance
        or state.targetBlocking == true or state.targetDodging then return end

    local direction = state.dashHitStartDirection
    if direction.Magnitude < 0.05 then return end

    local lateralAxis = Vector3.new(-direction.Z, 0, direction.X)
    local tracking = state.getTargetTracking(target)
    local lateralSpeed = tracking and tracking.velocity:Dot(lateralAxis) or 0
    local lateralOffset = tonumber(state.dashHitClosestLateralOffset) or 0
    if math.abs(lateralSpeed) < 2.5 or math.abs(lateralOffset) < 0.3 then return end

    local timingError = lateralOffset / lateralSpeed
    local adjustment = math.clamp(timingError * 0.16, -0.035, 0.035)
    profile.dashAimLeadTime = math.clamp(currentLead + adjustment, config.dashAimLeadMin, config.dashAimLeadMax)
    state.log(string.format("DASH AIM LEARNING | target=%s | nearest=%.2f | lateral=%.2f | lead=%.3fs", target.Name, state.dashHitClosestDistance, lateralOffset, profile.dashAimLeadTime))
end

local function sendDash(direction, target, intent)
    if manualMovementActive() then return false end
    if os.clock() < state.dashReadyAt then return false end

    local distance = state.distTo(target)
    if distance > config.maxChaseDistance then return false end

    if state.sprintHeld then
        stopAutoRun()
    end

    if direction == "Left" or direction == "Right" then
        if not config.allowSideDashes then return false end
    elseif direction == "Forward" and distance < 4 then
        return false
    elseif direction ~= "Forward" and direction ~= "Back" then
        direction = "Forward"
        if distance < 4 then return false end
    end

    local dashIntent = intent or (direction == "Back" and "RETREAT" or direction == "Forward" and "PURSUIT" or "REPOSITION")
    local dashAimLeadTime = direction == "Forward" and (dashIntent == "PURSUIT" or dashIntent == "COMBO_CHASE")
        and getDashAimLeadTime(target) or getAttackAimLeadTime(target)

    local flankDash = dashIntent == "GUARD_FLANK" or dashIntent == "COMBO_FLANK"
    if flankDash then
        if not cameraLockPausedFor(target) then
            state.faceTarget(target, 0)
        end
        suspendCameraLock(target, config.guardFlankCameraPause, dashIntent == "COMBO_FLANK" and "combo flank" or "guard flank")
    else
        state.faceTarget(target, dashAimLeadTime)
    end

    local directionKey = "W"
    if direction == "Left" then
        directionKey = "A"
    elseif direction == "Right" then
        directionKey = "D"
    elseif direction == "Back" then
        directionKey = "S"
    end

    if direction == "Left" or direction == "Right" then
        local root = state.getRoot(localPlayer.Character)
        local targetRoot = target and state.getRoot(target.Character)
        if not root or not targetRoot then return false end

        local facing = CFrame.lookAt(root.Position, targetRoot.Position)
        local right = Vector3.new(facing.RightVector.X, 0, facing.RightVector.Z).Unit
        local dashVector = direction == "Left" and -right or right
        local safePath = inspectSideDashPath(root, dashVector, target)
        if not safePath then
            state.log("SIDE DASH BLOCKED | insufficient clearance or no safe landing surface")
            return false
        end
    end

    if not sendKey(directionKey, true) then
        state.log("DASH FAILED | directional key unavailable")
        return false
    end

    if not sendKey("Q", true) then
        sendKey(directionKey, false)
        return false
    end

    state.dashSequence += 1
    local dashSequence = state.dashSequence
    state.dashIntent = dashIntent
    state.dashTarget = target
    state.dashDirection = direction
    state.dashAimLeadTime = dashAimLeadTime
    state.dashTrackingUntil = flankDash and 0 or os.clock() + config.dashCameraFocusDuration
    state.dashReadyAt = os.clock() + config.dashCooldown
    state.dashing = true
    state.noteCombatActivity()

    if direction == "Forward" and (dashIntent == "PURSUIT" or dashIntent == "COMBO_CHASE") and not state.busy then
        local root = state.getRoot(localPlayer.Character)
        local targetRoot = target and state.getRoot(target.Character)
        local look = root and Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z) or Vector3.zero
        state.dashHitPending = true
        state.dashHitTarget = target
        state.dashHitCharacter = target and target.Character
        state.dashHitStartHealth = state.getHealth(target)
        state.dashHitStartedAt = os.clock()
        state.dashHitCheckUntil = state.dashHitStartedAt + config.dashHitStunCheckWindow
        state.dashHitAimLeadTime = dashAimLeadTime
        state.dashHitClosestDistance = root and targetRoot and (targetRoot.Position - root.Position).Magnitude or distance
        state.dashHitClosestLateralOffset = 0
        state.dashHitStartDirection = look.Magnitude > 0.05 and look.Unit or Vector3.zero
    end

    if flankDash then
        suspendCameraLock(target, config.guardFlankCameraPause, dashIntent == "COMBO_FLANK" and "combo flank" or "guard flank")
    end

    local dashInputDuration = 0.18
    if direction == "Left" or direction == "Right" then
        dashInputDuration = config.sideDashInputDuration
    end

    task.delay(dashInputDuration, function()
        if not state.destroyed and dashSequence == state.dashSequence then
            sendKey("Q", false)
            sendKey(directionKey, false)
        end
    end)

    task.delay(math.max(0.32, dashInputDuration + 0.12), function()
        if dashSequence == state.dashSequence then
            state.dashing = false
        end
    end)

    task.delay(config.dashCameraFocusDuration, function()
        if dashSequence == state.dashSequence then
            state.dashIntent = nil
            state.dashTarget = nil
            state.dashDirection = nil
            state.dashTrackingUntil = 0
        end
    end)

    state.log("DASH INPUT | " .. direction .. " | intent=" .. dashIntent)
    return true
end

local function startApproachDash(target)
    if state.dashing or os.clock() < state.dashReadyAt or not state.hasLineOfSight(target) then
        return false
    end

    stopApproaching()
    return sendDash("Forward", target, "PURSUIT")
end

local function getComboByName(name)
    if not name then return nil end

    for _, combo in ipairs(state.learnedCombos) do
        if combo.name == name then
            return combo
        end
    end

    return nil
end

local function getOrCreateMetric(container, key)
    local stats = container[key]
    if not stats then
        stats = {
            attempts = 0,
            hits = 0,
            misses = 0,
            damage = 0,
            timingScale = 1,
            timingGood = 0,
            timingBad = 0,
            contexts = {},
        }
        container[key] = stats
    end
    return stats
end

local function recordDefenseOutcome(action, success, reason, context, target)
    local stats = state.defenseStats[action]
    if not stats then
        stats = {attempts = 0, successes = 0, failures = 0, contexts = {}}
        state.defenseStats[action] = stats
    end

    stats.attempts = (tonumber(stats.attempts) or 0) + 1

    if success then
        stats.successes = (tonumber(stats.successes) or 0) + 1
    else
        stats.failures = (tonumber(stats.failures) or 0) + 1
    end

    stats.contexts = type(stats.contexts) == "table" and stats.contexts or {}
    local contextStats = stats.contexts[context or "UNKNOWN"]

    if not contextStats then
        contextStats = {attempts = 0, successes = 0, failures = 0}
        stats.contexts[context or "UNKNOWN"] = contextStats
    end

    contextStats.attempts += 1

    if success then
        contextStats.successes += 1
    else
        contextStats.failures += 1
    end

    local profileKey = target and state.getTargetProfileKey(target)
    local profile = profileKey and state.opponentProfiles[profileKey]
    if profile then
        profile.defenseStats = type(profile.defenseStats) == "table" and profile.defenseStats or {}
        local targetStats = profile.defenseStats[action]
        if type(targetStats) ~= "table" then
            targetStats = {attempts = 0, successes = 0, failures = 0, contexts = {}}
            profile.defenseStats[action] = targetStats
        end
        targetStats.attempts = (tonumber(targetStats.attempts) or 0) + 1
        targetStats.successes = (tonumber(targetStats.successes) or 0) + (success and 1 or 0)
        targetStats.failures = (tonumber(targetStats.failures) or 0) + (success and 0 or 1)
        targetStats.contexts = type(targetStats.contexts) == "table" and targetStats.contexts or {}
        local targetContext = targetStats.contexts[context or "UNKNOWN"]
        if type(targetContext) ~= "table" then
            targetContext = {attempts = 0, successes = 0, failures = 0}
            targetStats.contexts[context or "UNKNOWN"] = targetContext
        end
        targetContext.attempts += 1
        targetContext.successes += success and 1 or 0
        targetContext.failures += success and 0 or 1
    end

    state.log(string.format("DEFENSE TRAINING | %s | %s | context=%s | reason=%s | rate=%.0f%%",
        action,
        success and "GOOD" or "BAD",
        context or "UNKNOWN",
        reason or "observed outcome",
        (stats.successes / math.max(stats.attempts, 1)) * 100
    ))

    scheduleFeedbackSave()
end

local function beginDefenseAttempt(action, target)
    local humanoid = state.getHumanoid(localPlayer.Character)
    local root = state.getRoot(localPlayer.Character)
    if not humanoid or not root then return nil end

    local attempt = {
        action = action,
        target = target,
        health = humanoid.Health,
        position = root.Position,
        distance = state.distTo(target),
        context = state.getLearningContext(target),
        policyState = state.getCombatStateVector and state.getCombatStateVector(target, state.distTo(target), state.threatConfidence or 0) or nil,
        startedAt = os.clock(),
        sawAttack = state.targetAttacking == true,
        attackIdentifier = state.targetAttackInfo and state.targetAttackInfo.identifier or nil,
        attackTimeToImpact = state.targetAttackInfo and state.targetAttackInfo.timeToImpact or nil,
        blockStateConfirmed = false,
        resolved = false,
    }

    state.activeDefenseAttempt = attempt
    return attempt
end

local function finishDefenseAttempt(attempt, success, reason)
    if not attempt or attempt.resolved then return end
    attempt.resolved = true

    if state.activeDefenseAttempt == attempt then
        state.activeDefenseAttempt = nil
    end

    if success == nil then
        if attempt.action == "BLOCK" then
            state.defenseTiming.unconfirmedBlocks += 1
        end
        state.log("DEFENSE UNCONFIRMED | " .. attempt.action .. " | " .. (reason or "no reliable outcome"))
        return
    end

    if attempt.action == "BLOCK" then
        if success and attempt.blockStateConfirmed then
            state.lastSuccessfulBlockAt = os.clock()
            state.defenseTiming.confirmedBlocks += 1
            state.defenseTiming.leadTime = math.clamp(
                state.defenseTiming.leadTime - 0.004,
                config.blockLeadMin,
                config.blockLeadMax
            )
        elseif not success then
            state.defenseTiming.lateBlocks += 1
            state.defenseTiming.leadTime = math.clamp(
                state.defenseTiming.leadTime + 0.018,
                config.blockLeadMin,
                config.blockLeadMax
            )
        end

        local profileKey = state.getTargetProfileKey(attempt.target)
        local opponentProfile = profileKey and state.opponentProfiles[profileKey]
        if opponentProfile then
            local personalLead = tonumber(opponentProfile.blockLeadTime) or config.blockLeadDefault
            if success and attempt.blockStateConfirmed then
                personalLead -= 0.004
            elseif not success then
                personalLead += 0.018
            end
            opponentProfile.blockLeadTime = math.clamp(personalLead, config.blockLeadMin, config.blockLeadMax)
        end
    end

    if attempt.action == "DODGE" and state.dodgeDirectionStats[attempt.dodgeDirection] then
        local directionStats = state.dodgeDirectionStats[attempt.dodgeDirection]
        directionStats.attempts += 1
        if success then
            directionStats.successes += 1
        else
            directionStats.failures += 1
        end

        state.updateOpponentProfile(attempt.target)
        local profileKey = state.getTargetProfileKey(attempt.target)
        local profile = profileKey and state.opponentProfiles[profileKey]
        if profile then
            profile.dodgeDirectionStats = type(profile.dodgeDirectionStats) == "table" and profile.dodgeDirectionStats or {}
            local targetDirectionStats = profile.dodgeDirectionStats[attempt.dodgeDirection]
            if type(targetDirectionStats) ~= "table" then
                targetDirectionStats = {attempts = 0, successes = 0, failures = 0}
                profile.dodgeDirectionStats[attempt.dodgeDirection] = targetDirectionStats
            end
            targetDirectionStats.attempts = (tonumber(targetDirectionStats.attempts) or 0) + 1
            targetDirectionStats.successes = (tonumber(targetDirectionStats.successes) or 0) + (success and 1 or 0)
            targetDirectionStats.failures = (tonumber(targetDirectionStats.failures) or 0) + (success and 0 or 1)
            profile.recentDodgeDirections = type(profile.recentDodgeDirections) == "table" and profile.recentDodgeDirections or {}
            table.insert(profile.recentDodgeDirections, {
                direction = attempt.dodgeDirection,
                success = success,
                time = os.time(),
            })
            while #profile.recentDodgeDirections > 8 do
                table.remove(profile.recentDodgeDirections, 1)
            end
        end
    end

    recordDefenseOutcome(attempt.action, success, reason, attempt.context, attempt.target)
    if state.updateCombatEmotion then
        state.updateCombatEmotion(attempt.action == "BLOCK" and (success and "BLOCK_SUCCESS" or "BLOCK_FAILED")
            or (success and "DODGE_SUCCESS" or "DODGE_FAILED"))
    end
    if state.updateCombatPolicy then
        local action = attempt.action == "BLOCK" and "DEFEND" or "DASH"
        local reward = success and (attempt.action == "BLOCK" and 2 or 4) or -5
        local nextState = state.getCombatStateVector(attempt.target, state.distTo(attempt.target), state.threatConfidence or 0)
        state.updateCombatPolicy(action, reward, attempt.policyState, nextState)
    end
end

local function seedRewardTotal(stats)
    local rewardTotal = tonumber(stats and stats.rewardTotal)
    if rewardTotal ~= nil then return rewardTotal end

    local attempts = tonumber(stats and stats.attempts) or 0
    if attempts <= 0 then return 0 end

    local hits = tonumber(stats and stats.hits) or 0
    return ((hits + 1) / (attempts + 2)) * attempts
end

local function finalizeComboAttempt(comboAttempt)
    if not comboAttempt or comboAttempt.finalized or comboAttempt.pending > 0 or not comboAttempt.closed then
        return
    end

    comboAttempt.finalized = true

    local rawAttempted = tonumber(comboAttempt.attempted) or 0
    if rawAttempted <= 0 then
        state.log("COMBO UNRATED | no attack input was successfully sent")
        return
    end

    local hits = tonumber(comboAttempt.hits) or 0
    local misses = tonumber(comboAttempt.misses) or 0
    local damage = tonumber(comboAttempt.damage) or 0
    local startHealth = tonumber(comboAttempt.startTargetHealth)
    local endHealth = state.getHealth(comboAttempt.target)

    if startHealth and endHealth then
        local observedDamage = math.max(0, startHealth - endHealth)
        if observedDamage > damage then
            damage = observedDamage
        end

        if observedDamage > 0.1 and hits == 0 then
            hits = 1
            misses = math.max(0, misses - 1)
            state.log(string.format("COMBO HIT FALLBACK | %s | target health decreased by %.1f", comboAttempt.comboName or "Unknown", observedDamage))
        end
    end

    local attempted = hits + misses
    if attempted <= 0 then
        state.log("COMBO UNRATED | no reliable hit or miss confirmation; keeping existing score")
        return
    end

    local anyHit = hits > 0
    local cleanHit = anyHit and misses == 0
    local partial = anyHit and misses > 0
    local hitRate = hits / math.max(attempted, 1)

    local targetHumanoid = state.getHumanoid(comboAttempt.target and comboAttempt.target.Character)
    local targetMaxHealth = targetHumanoid and targetHumanoid.MaxHealth or startHealth or 1
    local damageRatio = math.clamp(damage / math.max(targetMaxHealth, 1), 0, 1)
    local stunChainRate = math.clamp((tonumber(comboAttempt.maxStunChain) or 0) / math.max(attempted, 1), 0, 1)

    local playerDamaged = comboAttempt.playerDamaged == true
    local damageAt = tonumber(state.lastLocalDamageAt) or 0
    local attemptStart = tonumber(comboAttempt.startedAt) or 0
    local attemptEnd = tonumber(comboAttempt.closedAt) or os.clock()
    local damageCounterStart = tonumber(comboAttempt.playerDamageCounterStart) or 0

    if not playerDamaged and state.localDamageCounter > damageCounterStart
        and damageAt >= attemptStart
        and damageAt <= attemptEnd + config.playerDamagePenaltyWindow then
        playerDamaged = true
        comboAttempt.playerDamaged = true
    end

    local localHumanoid = state.getHumanoid(localPlayer.Character)
    local startPlayerHealth = tonumber(comboAttempt.startPlayerHealth)
    local observedPlayerDamage = startPlayerHealth and localHumanoid
        and math.max(0, startPlayerHealth - localHumanoid.Health) or 0
    local playerDamageAmount = math.max(tonumber(comboAttempt.playerDamageAmount) or 0, observedPlayerDamage)
    local playerHealthBasis = startPlayerHealth or localHumanoid and localHumanoid.MaxHealth or 1
    local playerDamageRatio = math.clamp(playerDamageAmount / math.max(playerHealthBasis, 1), 0, 1)

    local expectedActions = math.max(tonumber(comboAttempt.plannedAttackCount) or attempted, 1)
    local completionRate = math.clamp(attempted / expectedActions, 0, 1)
    local opponentBlocked = comboAttempt.opponentBlocked == true
    local opponentDodged = comboAttempt.opponentDodged == true
    local opponentRetaliated = comboAttempt.opponentRetaliated == true
    local quality = hitRate * 0.42 + damageRatio * 0.28 + stunChainRate * 0.15 + completionRate * 0.15
    local incompletePenalty = math.clamp((1 - completionRate) * 0.18, 0, 0.18)
    local punishmentPenalty = math.clamp(playerDamageRatio * 2.0, 0, 0.65) + incompletePenalty
    local readPenalty = 0
    if opponentBlocked and (not cleanHit or completionRate < 0.95) then readPenalty += 0.10 end
    if opponentDodged and (not cleanHit or completionRate < 0.95) then readPenalty += 0.10 end
    if opponentRetaliated and not playerDamaged then readPenalty += 0.05 end
    if playerDamaged and playerDamageAmount <= 0.1 then
        punishmentPenalty = math.max(punishmentPenalty, 0.08)
    end
    quality = math.clamp(quality - punishmentPenalty - readPenalty, 0, 1)

    local policyReward = anyHit and 10 or -5
    if completionRate >= 0.95 and cleanHit then
        policyReward += 20
    end
    policyReward += math.clamp(damageRatio * 10, 0, 10)
    if playerDamaged then
        policyReward -= 15
    end
    if endHealth and endHealth <= 0 then
        policyReward += 50
    end
    if comboAttempt.policyAction == "PUNISH"
        and os.clock() - (tonumber(state.lastSuccessfulBlockAt) or -math.huge) <= 2.5 then
        policyReward += 8
    end
    if state.updateCombatEmotion then
        state.updateCombatEmotion(playerDamaged and "PUNISHED" or cleanHit and "COMBO_SUCCESS" or anyHit and "HIT" or "COMBO_DROP")
    end
    if state.updateCombatPolicy then
        local nextState = state.getCombatStateVector(comboAttempt.target, state.distTo(comboAttempt.target), state.threatConfidence or 0)
        state.updateCombatPolicy(comboAttempt.policyAction or "ATTACK", policyReward, comboAttempt.policyState, nextState)
    end

    local combo = comboAttempt.combo
    local targetIsNPC = state.isNPCTarget(comboAttempt.target)
    local targetIsLab = targetIsNPC and combo and combo.labCandidate and config.comboLabEnabled and state.comboLab.enabled
    local opponentScopeKey = targetIsLab and "LAB" or targetIsNPC and "NPC" or "PLAYER"
    local context = comboAttempt.context or "UNKNOWN"
    local comboKey = comboAttempt.comboName or "Unknown Combo"
    local opponentKey = state.getTargetProfileKey(comboAttempt.target)
    local opponentProfile = opponentKey and state.opponentProfiles[opponentKey]
    if opponentProfile then
        if comboAttempt.combo == nil and comboAttempt.comboName == "Basic M1" then
            opponentProfile.m1LengthStats = type(opponentProfile.m1LengthStats) == "table" and opponentProfile.m1LengthStats or {}
            local m1Length = math.clamp(math.floor(tonumber(comboAttempt.plannedAttackCount) or 4), 1, 4)
            local lengthKey = tostring(m1Length)
            local lengthStats = opponentProfile.m1LengthStats[lengthKey]
            if type(lengthStats) ~= "table" then
                lengthStats = {attempts = 0, hits = 0, misses = 0, rewardTotal = 0, punished = 0, completionTotal = 0, contexts = {}}
                opponentProfile.m1LengthStats[lengthKey] = lengthStats
            end
            lengthStats.attempts = (tonumber(lengthStats.attempts) or 0) + 1
            lengthStats.hits = (tonumber(lengthStats.hits) or 0) + (anyHit and 1 or 0)
            lengthStats.misses = (tonumber(lengthStats.misses) or 0) + (anyHit and 0 or 1)
            lengthStats.rewardTotal = (tonumber(lengthStats.rewardTotal) or 0) + quality
            lengthStats.punished = (tonumber(lengthStats.punished) or 0) + (playerDamaged and 1 or 0)
            lengthStats.completionTotal = (tonumber(lengthStats.completionTotal) or 0) + completionRate
            lengthStats.contexts = type(lengthStats.contexts) == "table" and lengthStats.contexts or {}
            local lengthContext = lengthStats.contexts[context]
            if type(lengthContext) ~= "table" then
                lengthContext = {attempts = 0, hits = 0, rewardTotal = 0, punished = 0, completionTotal = 0}
                lengthStats.contexts[context] = lengthContext
            end
            lengthContext.attempts = (tonumber(lengthContext.attempts) or 0) + 1
            lengthContext.hits = (tonumber(lengthContext.hits) or 0) + (anyHit and 1 or 0)
            lengthContext.rewardTotal = (tonumber(lengthContext.rewardTotal) or 0) + quality
            lengthContext.punished = (tonumber(lengthContext.punished) or 0) + (playerDamaged and 1 or 0)
            lengthContext.completionTotal = (tonumber(lengthContext.completionTotal) or 0) + completionRate
            lengthContext.averageReward = lengthContext.rewardTotal / math.max(lengthContext.attempts, 1)
            lengthStats.averageReward = lengthStats.rewardTotal / math.max(lengthStats.attempts, 1)
        end

        opponentProfile.comboOutcomes = type(opponentProfile.comboOutcomes) == "table" and opponentProfile.comboOutcomes or {}
        local outcome = opponentProfile.comboOutcomes[comboKey]
        if not outcome then
            outcome = {attempts = 0, hits = 0, misses = 0, rewardTotal = 0, damage = 0, playerDamage = 0, punished = 0, contexts = {}}
            opponentProfile.comboOutcomes[comboKey] = outcome
        end
        outcome.attempts = (tonumber(outcome.attempts) or 0) + 1
        outcome.hits = (tonumber(outcome.hits) or 0) + (anyHit and 1 or 0)
        outcome.misses = (tonumber(outcome.misses) or 0) + (anyHit and 0 or 1)
        outcome.rewardTotal = (tonumber(outcome.rewardTotal) or 0) + quality
        outcome.damage = (tonumber(outcome.damage) or 0) + damage
        outcome.playerDamage = (tonumber(outcome.playerDamage) or 0) + playerDamageAmount
        outcome.punished = (tonumber(outcome.punished) or 0) + (playerDamaged and 1 or 0)
        outcome.blocked = (tonumber(outcome.blocked) or 0) + (opponentBlocked and 1 or 0)
        outcome.dodged = (tonumber(outcome.dodged) or 0) + (opponentDodged and 1 or 0)
        outcome.retaliated = (tonumber(outcome.retaliated) or 0) + (opponentRetaliated and 1 or 0)
        outcome.contexts = type(outcome.contexts) == "table" and outcome.contexts or {}
        local contextOutcome = outcome.contexts[context]
        if type(contextOutcome) ~= "table" then
            contextOutcome = {attempts = 0, hits = 0, rewardTotal = 0, damage = 0, playerDamage = 0, punished = 0}
            outcome.contexts[context] = contextOutcome
        end
        contextOutcome.attempts = (tonumber(contextOutcome.attempts) or 0) + 1
        contextOutcome.hits = (tonumber(contextOutcome.hits) or 0) + (anyHit and 1 or 0)
        contextOutcome.rewardTotal = (tonumber(contextOutcome.rewardTotal) or 0) + quality
        contextOutcome.damage = (tonumber(contextOutcome.damage) or 0) + damage
        contextOutcome.playerDamage = (tonumber(contextOutcome.playerDamage) or 0) + playerDamageAmount
        contextOutcome.punished = (tonumber(contextOutcome.punished) or 0) + (playerDamaged and 1 or 0)
        contextOutcome.blocked = (tonumber(contextOutcome.blocked) or 0) + (opponentBlocked and 1 or 0)
        contextOutcome.dodged = (tonumber(contextOutcome.dodged) or 0) + (opponentDodged and 1 or 0)
        contextOutcome.retaliated = (tonumber(contextOutcome.retaliated) or 0) + (opponentRetaliated and 1 or 0)
        contextOutcome.averageReward = contextOutcome.rewardTotal / math.max(contextOutcome.attempts, 1)

        outcome.scopes = type(outcome.scopes) == "table" and outcome.scopes or {}
        local scopedOutcome = outcome.scopes[opponentScopeKey]
        if type(scopedOutcome) ~= "table" then
            scopedOutcome = {attempts = 0, hits = 0, misses = 0, rewardTotal = 0, damage = 0, playerDamage = 0, punished = 0, contexts = {}}
            outcome.scopes[opponentScopeKey] = scopedOutcome
        end
        scopedOutcome.attempts = (tonumber(scopedOutcome.attempts) or 0) + 1
        scopedOutcome.hits = (tonumber(scopedOutcome.hits) or 0) + (anyHit and 1 or 0)
        scopedOutcome.misses = (tonumber(scopedOutcome.misses) or 0) + (anyHit and 0 or 1)
        scopedOutcome.rewardTotal = (tonumber(scopedOutcome.rewardTotal) or 0) + quality
        scopedOutcome.damage = (tonumber(scopedOutcome.damage) or 0) + damage
        scopedOutcome.playerDamage = (tonumber(scopedOutcome.playerDamage) or 0) + playerDamageAmount
        scopedOutcome.punished = (tonumber(scopedOutcome.punished) or 0) + (playerDamaged and 1 or 0)
        scopedOutcome.blocked = (tonumber(scopedOutcome.blocked) or 0) + (opponentBlocked and 1 or 0)
        scopedOutcome.dodged = (tonumber(scopedOutcome.dodged) or 0) + (opponentDodged and 1 or 0)
        scopedOutcome.retaliated = (tonumber(scopedOutcome.retaliated) or 0) + (opponentRetaliated and 1 or 0)
        scopedOutcome.contexts = type(scopedOutcome.contexts) == "table" and scopedOutcome.contexts or {}
        local scopedContext = scopedOutcome.contexts[context]
        if type(scopedContext) ~= "table" then
            scopedContext = {attempts = 0, hits = 0, rewardTotal = 0, damage = 0, playerDamage = 0, punished = 0}
            scopedOutcome.contexts[context] = scopedContext
        end
        scopedContext.attempts = (tonumber(scopedContext.attempts) or 0) + 1
        scopedContext.hits = (tonumber(scopedContext.hits) or 0) + (anyHit and 1 or 0)
        scopedContext.rewardTotal = (tonumber(scopedContext.rewardTotal) or 0) + quality
        scopedContext.damage = (tonumber(scopedContext.damage) or 0) + damage
        scopedContext.playerDamage = (tonumber(scopedContext.playerDamage) or 0) + playerDamageAmount
        scopedContext.punished = (tonumber(scopedContext.punished) or 0) + (playerDamaged and 1 or 0)
        scopedContext.blocked = (tonumber(scopedContext.blocked) or 0) + (opponentBlocked and 1 or 0)
        scopedContext.dodged = (tonumber(scopedContext.dodged) or 0) + (opponentDodged and 1 or 0)
        scopedContext.retaliated = (tonumber(scopedContext.retaliated) or 0) + (opponentRetaliated and 1 or 0)
        scopedContext.averageReward = scopedContext.rewardTotal / math.max(scopedContext.attempts, 1)
        scopedOutcome.averageReward = scopedOutcome.rewardTotal / math.max(scopedOutcome.attempts, 1)

        outcome.movementContexts = type(outcome.movementContexts) == "table" and outcome.movementContexts or {}
        local movementSamples = type(comboAttempt.movementStateSamples) == "table" and comboAttempt.movementStateSamples or {}
        local movementSampleTotal = 0
        for _, sampleCount in pairs(movementSamples) do
            movementSampleTotal += math.max(0, tonumber(sampleCount) or 0)
        end
        if movementSampleTotal > 0 then
            for movementState, sampleCount in pairs(movementSamples) do
                local weight = math.max(0, tonumber(sampleCount) or 0) / movementSampleTotal
                if weight > 0 then
                    local movementOutcome = outcome.movementContexts[movementState]
                    if type(movementOutcome) ~= "table" then
                        movementOutcome = {attempts = 0, hits = 0, rewardTotal = 0, punished = 0, blocked = 0, dodged = 0, retaliated = 0}
                        outcome.movementContexts[movementState] = movementOutcome
                    end
                    movementOutcome.attempts = (tonumber(movementOutcome.attempts) or 0) + weight
                    movementOutcome.hits = (tonumber(movementOutcome.hits) or 0) + (anyHit and weight or 0)
                    movementOutcome.rewardTotal = (tonumber(movementOutcome.rewardTotal) or 0) + quality * weight
                    movementOutcome.punished = (tonumber(movementOutcome.punished) or 0) + (playerDamaged and weight or 0)
                    movementOutcome.blocked = (tonumber(movementOutcome.blocked) or 0) + (opponentBlocked and weight or 0)
                    movementOutcome.dodged = (tonumber(movementOutcome.dodged) or 0) + (opponentDodged and weight or 0)
                    movementOutcome.retaliated = (tonumber(movementOutcome.retaliated) or 0) + (opponentRetaliated and weight or 0)
                end
            end
        end
        outcome.lastResultAt = os.clock()
        outcome.averageReward = outcome.rewardTotal / math.max(outcome.attempts, 1)
        opponentProfile.recentComboResults = type(opponentProfile.recentComboResults) == "table" and opponentProfile.recentComboResults or {}
        table.insert(opponentProfile.recentComboResults, {
            name = comboKey,
            reward = quality,
            context = context,
            scope = opponentScopeKey,
            punished = playerDamaged == true,
            blocked = opponentBlocked,
            dodged = opponentDodged,
            retaliated = opponentRetaliated,
            time = os.time(),
        })
        while #opponentProfile.recentComboResults > 48 do
            table.remove(opponentProfile.recentComboResults, 1)
        end
        opponentProfile.lastComboResult = comboKey
        opponentProfile.lastComboResultAt = outcome.lastResultAt
    end
    local overallStats = state.comboStats[comboKey]

    if not overallStats then
        overallStats = {attempts = 0, hits = 0, misses = 0, partial = 0, cleanHits = 0, damage = 0, rewardTotal = 0, contexts = {}}
        state.comboStats[comboKey] = overallStats
    end

    local overallRewardTotal = seedRewardTotal(overallStats)
    overallStats.attempts += 1
    overallStats.hits += anyHit and 1 or 0
    overallStats.misses += anyHit and 0 or 1
    overallStats.partial = (tonumber(overallStats.partial) or 0) + (partial and 1 or 0)
    overallStats.cleanHits = (tonumber(overallStats.cleanHits) or 0) + (cleanHit and 1 or 0)
    overallStats.damage += damage
    overallStats.playerDamagePenalties = (tonumber(overallStats.playerDamagePenalties) or 0) + (playerDamaged and 1 or 0)
    overallStats.rewardTotal = overallRewardTotal + quality
    overallStats.averageReward = overallStats.rewardTotal / math.max(overallStats.attempts, 1)
    overallStats.contexts = type(overallStats.contexts) == "table" and overallStats.contexts or {}

    local overallContext = overallStats.contexts[context]
    if not overallContext then
        overallContext = {attempts = 0, hits = 0, misses = 0, partial = 0, damage = 0, rewardTotal = 0}
        overallStats.contexts[context] = overallContext
    end
    local overallContextRewardTotal = seedRewardTotal(overallContext)
    overallContext.attempts += 1
    overallContext.hits += anyHit and 1 or 0
    overallContext.misses += anyHit and 0 or 1
    overallContext.partial = (tonumber(overallContext.partial) or 0) + (partial and 1 or 0)
    overallContext.damage += damage
    overallContext.rewardTotal = overallContextRewardTotal + quality
    overallContext.averageReward = overallContext.rewardTotal / math.max(overallContext.attempts, 1)

    if combo then
        local recentOutcome = {
            reward = quality,
            context = context,
            punished = playerDamaged,
            blocked = opponentBlocked,
            dodged = opponentDodged,
            retaliated = opponentRetaliated,
            time = os.time(),
        }
        local recentOutcomeKey = targetIsLab and "labRecentOutcomes"
            or targetIsNPC and "npcRecentOutcomes"
            or "playerRecentOutcomes"
        combo[recentOutcomeKey] = type(combo[recentOutcomeKey]) == "table" and combo[recentOutcomeKey] or {}
        table.insert(combo[recentOutcomeKey], recentOutcome)
        while #combo[recentOutcomeKey] > 24 do
            table.remove(combo[recentOutcomeKey], 1)
        end

        if not targetIsNPC and #combo[recentOutcomeKey] >= 5 then
            local recentReward = 0
            local poorResults = 0
            local resultCount = 0
            for resultIndex = #combo[recentOutcomeKey], math.max(1, #combo[recentOutcomeKey] - 4), -1 do
                local result = combo[recentOutcomeKey][resultIndex]
                if type(result) == "table" then
                    local resultReward = tonumber(result.reward) or 0
                    recentReward += resultReward
                    resultCount += 1
                    if resultReward < 0.22 or result.punished == true then
                        poorResults += 1
                    end
                end
            end

            local averageRecentReward = recentReward / math.max(resultCount, 1)
            if resultCount >= 5 and poorResults >= 4 and averageRecentReward < 0.24 then
                combo.retiredUntil = os.time() + config.learnedComboRetireDuration
                combo.retirementCount = (tonumber(combo.retirementCount) or 0) + 1
                state.log(string.format("COMBO TEMPORARILY RETIRED | %s | recent reward=%.2f | poor results=%d/5", combo.name, averageRecentReward, poorResults))
            elseif resultCount >= 3 and averageRecentReward >= 0.58 then
                combo.retiredUntil = 0
            end
        end

        local chainSamples = (tonumber(combo.stunChainSamples) or 0) + 1
        local previousChainRate = tonumber(combo.averageStunChain) or 0
        combo.stunChainSamples = chainSamples
        combo.averageStunChain = previousChainRate + (stunChainRate - previousChainRate) / chainSamples
        combo.bestStunChain = math.max(tonumber(combo.bestStunChain) or 0, stunChainRate)
        local chainSamplesKey = targetIsLab and "labStunChainSamples"
            or targetIsNPC and "npcStunChainSamples"
            or "playerStunChainSamples"
        local chainAverageKey = targetIsLab and "labAverageStunChain"
            or targetIsNPC and "npcAverageStunChain"
            or "playerAverageStunChain"
        local scopedChainSamples = (tonumber(combo[chainSamplesKey]) or 0) + 1
        local scopedChainAverage = tonumber(combo[chainAverageKey]) or 0
        combo[chainSamplesKey] = scopedChainSamples
        combo[chainAverageKey] = scopedChainAverage + (stunChainRate - scopedChainAverage) / scopedChainSamples

        local comboRewardTotal = seedRewardTotal(combo)
        local labRewardTotal = seedRewardTotal({
            rewardTotal = combo.labRewardTotal,
            attempts = combo.labAttempts,
            hits = combo.labHits,
        })
        combo.attempts = (tonumber(combo.attempts) or 0) + 1
        combo.hits = (tonumber(combo.hits) or 0) + (anyHit and 1 or 0)
        combo.misses = (tonumber(combo.misses) or 0) + (anyHit and 0 or 1)
        combo.partial = (tonumber(combo.partial) or 0) + (partial and 1 or 0)
        combo.cleanHits = (tonumber(combo.cleanHits) or 0) + (cleanHit and 1 or 0)
        combo.damage = (tonumber(combo.damage) or 0) + damage
        combo.playerDamagePenalties = (tonumber(combo.playerDamagePenalties) or 0) + (playerDamaged and 1 or 0)
        combo.good = (tonumber(combo.good) or 0) + (anyHit and not playerDamaged and 1 or 0)
        combo.bad = (tonumber(combo.bad) or 0) + ((not anyHit or playerDamaged) and 1 or 0)
        combo.rewardTotal = comboRewardTotal + quality
        combo.averageReward = combo.rewardTotal / math.max(combo.attempts, 1)
        combo.contextStats = type(combo.contextStats) == "table" and combo.contextStats or {}

        local stats = combo.contextStats[context]
        if not stats then
            stats = {attempts = 0, hits = 0, misses = 0, partial = 0, damage = 0, rewardTotal = 0}
            combo.contextStats[context] = stats
        end

        local contextRewardTotal = seedRewardTotal(stats)
        stats.attempts += 1
        stats.hits += anyHit and 1 or 0
        stats.misses += anyHit and 0 or 1
        stats.partial = (tonumber(stats.partial) or 0) + (partial and 1 or 0)
        stats.damage += damage
        stats.playerDamagePenalties = (tonumber(stats.playerDamagePenalties) or 0) + (playerDamaged and 1 or 0)
        stats.rewardTotal = contextRewardTotal + quality
        stats.averageReward = stats.rewardTotal / math.max(stats.attempts, 1)
        local scoreKey = targetIsLab and "labScore" or targetIsNPC and "npcScore" or "playerScore"
        local scoreChange = playerDamaged
            and -math.clamp(1.0 + playerDamageRatio * 12, 1.0, config.playerDamagePenalty)
            or (quality - 0.5) * 2
        combo[scoreKey] = (tonumber(combo[scoreKey]) or 0) + scoreChange
        combo.score = (tonumber(combo.score) or 0) + scoreChange

        local bucket = state.getRangeBucket(comboAttempt.startDistance or math.huge)
        combo.rangeStats = type(combo.rangeStats) == "table" and combo.rangeStats or {}
        local rangeStats = combo.rangeStats[bucket]
        if not rangeStats then
            rangeStats = {attempts = 0, hits = 0, damage = 0, rewardTotal = 0}
            combo.rangeStats[bucket] = rangeStats
        end

        local rangeRewardTotal = seedRewardTotal(rangeStats)
        rangeStats.attempts += 1
        rangeStats.hits += anyHit and 1 or 0
        rangeStats.damage += damage
        rangeStats.rewardTotal = rangeRewardTotal + quality
        rangeStats.averageReward = rangeStats.rewardTotal / math.max(rangeStats.attempts, 1)

        local isNPCTarget = targetIsNPC
        if isNPCTarget and not targetIsLab then
            local previousAttempts = tonumber(combo.npcAttempts) or 0
            local previousHits = tonumber(combo.npcHits) or 0
            combo.npcAttempts = previousAttempts + 1
            combo.npcHits = previousHits + (anyHit and 1 or 0)
            combo.npcDamage = (tonumber(combo.npcDamage) or 0) + damage
            combo.npcPlayerDamagePenalties = (tonumber(combo.npcPlayerDamagePenalties) or 0) + (playerDamaged and 1 or 0)
            local previousReward = tonumber(combo.npcRewardTotal)
            if previousReward == nil then
                previousReward = seedRewardTotal({attempts = previousAttempts, hits = previousHits})
            end
            combo.npcRewardTotal = previousReward + quality
            combo.npcAverageReward = combo.npcRewardTotal / math.max(combo.npcAttempts, 1)
            combo.npcContextStats = type(combo.npcContextStats) == "table" and combo.npcContextStats or {}
            local npcContext = combo.npcContextStats[context]
            if not npcContext then
                npcContext = {attempts = 0, hits = 0, misses = 0, partial = 0, damage = 0, rewardTotal = 0}
                combo.npcContextStats[context] = npcContext
            end
            npcContext.rewardTotal = seedRewardTotal(npcContext) + quality
            npcContext.attempts += 1
            npcContext.hits += anyHit and 1 or 0
            npcContext.misses += anyHit and 0 or 1
            npcContext.partial = (tonumber(npcContext.partial) or 0) + (partial and 1 or 0)
            npcContext.damage += damage
            npcContext.averageReward = npcContext.rewardTotal / math.max(npcContext.attempts, 1)
        elseif not isNPCTarget then
            combo.playerAttempts = (tonumber(combo.playerAttempts) or 0) + 1
            combo.playerHits = (tonumber(combo.playerHits) or 0) + (anyHit and 1 or 0)
            combo.playerDamage = (tonumber(combo.playerDamage) or 0) + damage
            combo.playerRewardTotal = (tonumber(combo.playerRewardTotal) or 0) + quality
            combo.playerAverageReward = combo.playerRewardTotal / math.max(combo.playerAttempts, 1)
            combo.playerContextStats = type(combo.playerContextStats) == "table" and combo.playerContextStats or {}
            local playerContext = combo.playerContextStats[context]
            if not playerContext then
                playerContext = {attempts = 0, hits = 0, misses = 0, partial = 0, damage = 0, rewardTotal = 0}
                combo.playerContextStats[context] = playerContext
            end
            local playerContextRewardTotal = seedRewardTotal(playerContext)
            playerContext.attempts += 1
            playerContext.hits += anyHit and 1 or 0
            playerContext.misses += anyHit and 0 or 1
            playerContext.partial += partial and 1 or 0
            playerContext.damage += damage
            playerContext.rewardTotal = playerContextRewardTotal + quality
            playerContext.averageReward = playerContext.rewardTotal / math.max(playerContext.attempts, 1)
        end

        local targetRangeKey = targetIsLab and "labRangeStats"
            or isNPCTarget and "npcRangeStats"
            or "playerRangeStats"
        combo[targetRangeKey] = type(combo[targetRangeKey]) == "table" and combo[targetRangeKey] or {}
        local targetRange = combo[targetRangeKey][bucket]
        if not targetRange then
            targetRange = {attempts = 0, hits = 0, damage = 0, rewardTotal = 0}
            combo[targetRangeKey][bucket] = targetRange
        end
        local targetRangeRewardTotal = seedRewardTotal(targetRange)
        targetRange.attempts += 1
        targetRange.hits += anyHit and 1 or 0
        targetRange.damage += damage
        targetRange.rewardTotal = targetRangeRewardTotal + quality
        targetRange.averageReward = targetRange.rewardTotal / math.max(targetRange.attempts, 1)

        if targetIsLab then
            local previousLabAttempts = tonumber(combo.labAttempts) or 0
            combo.labAttempts = previousLabAttempts + 1
            combo.labHits = (tonumber(combo.labHits) or 0) + (anyHit and 1 or 0)
            combo.labDamage = (tonumber(combo.labDamage) or 0) + damage
            combo.labPlayerDamagePenalties = (tonumber(combo.labPlayerDamagePenalties) or 0) + (playerDamaged and 1 or 0)
            combo.labRewardTotal = labRewardTotal + quality
            combo.labAverageReward = combo.labRewardTotal / math.max(combo.labAttempts, 1)
            if playerDamaged then
                state.comboLab.playerDamagePenalties = (tonumber(state.comboLab.playerDamagePenalties) or 0) + 1
            end

            combo.labContextStats = type(combo.labContextStats) == "table" and combo.labContextStats or {}
            local labContext = combo.labContextStats[context]
            if not labContext then
                labContext = {attempts = 0, hits = 0, misses = 0, partial = 0, damage = 0, rewardTotal = 0}
                combo.labContextStats[context] = labContext
            end
            local labContextReward = seedRewardTotal(labContext)
            labContext.attempts += 1
            labContext.hits += anyHit and 1 or 0
            labContext.misses += anyHit and 0 or 1
            labContext.partial = (tonumber(labContext.partial) or 0) + (partial and 1 or 0)
            labContext.damage += damage
            labContext.rewardTotal = labContextReward + quality
            labContext.averageReward = labContext.rewardTotal / math.max(labContext.attempts, 1)

            local previousLabTotal = seedRewardTotal(state.comboLab)
            state.comboLab.attempts += 1
            state.comboLab.hits += anyHit and 1 or 0
            state.comboLab.rewardTotal = previousLabTotal + quality
            local resultLabel = playerDamaged and "PUNISHED"
                or cleanHit and "CLEAN"
                or partial and "PARTIAL"
                or "MISS"
            state.comboLab.lastResult = string.format("%s %s | reward=%.2f | damage=%.1f", combo.name, resultLabel, quality, damage)
            state.log("COMBO LAB RESULT | " .. state.comboLab.lastResult)
        end

        state.log(string.format("COMBO TRAINING | %s | %s | context=%s | actionHitRate=%.0f%% | reward=%.2f | attempts=%d | damage=%.1f | taken=%.1f",
            combo.name,
            playerDamaged and "PUNISHED" or cleanHit and "CLEAN" or partial and "PARTIAL" or "MISS",
            context,
            hitRate * 100,
            quality,
            combo.attempts,
            combo.damage,
            playerDamageAmount
        ))

        if combo.labCandidate then
            local bestName = "none"
            local bestReward = 0

            for _, candidate in ipairs(state.learnedCombos) do
                if candidate.labCandidate then
                    local candidateAttempts = tonumber(candidate.labAttempts) or 0
                    local candidateTotal = tonumber(candidate.labRewardTotal) or 0
                    local candidatePenaltyRate = (tonumber(candidate.labPlayerDamagePenalties) or 0) / math.max(candidateAttempts, 1)
                    local candidateReward = candidateAttempts > 0 and math.clamp(candidateTotal / candidateAttempts - candidatePenaltyRate * 0.35, 0, 1) or 0
                    if candidateReward > bestReward then
                        bestReward = candidateReward
                        bestName = candidate.name
                    end
                end
            end

            state.comboLab.bestName = bestName
            state.comboLab.bestReward = bestReward
        end
    end

    state.log(string.format("FULL COMBO RESULT | %s | %s | %s | actionHitRate=%.0f%% | reward=%.2f | attempts=%d | partial=%s | damage=%.1f",
        comboKey,
        playerDamaged and "PLAYER HIT -5 / NO REWARD" or cleanHit and "CLEAN" or partial and "PARTIAL" or "MISS",
        context,
        hitRate * 100,
        quality,
        overallStats.attempts,
        tostring(partial),
        damage
    ))

    state.comboAttemptsTotal += 1
    scheduleFeedbackSave()

    if state.comboLab.enabled and config.comboLabEnabled then
        if state.comboLab.attempts > 0 and state.comboLab.attempts % 3 == 0
            and os.clock() - state.comboLab.lastGeneratedAt >= config.comboLabGenerateInterval then
            task.defer(generateComboLabCandidate)
        end
    elseif state.comboAttemptsTotal % config.comboEvolutionInterval == 0 then
        task.defer(tryGenerateCombo)
    end
end

local function closeComboAttempt(comboAttempt)
    if not comboAttempt or comboAttempt.closed then return end
    comboAttempt.closed = true
    comboAttempt.closedAt = os.clock()
    finalizeComboAttempt(comboAttempt)

    if state.comboCommitTarget == comboAttempt.target and os.clock() > state.comboCommitUntil then
        state.comboCommitTarget = nil
        state.comboCommitUntil = 0
    end
end

local function removeAttackCheck(attempt)
    for index = #state.pendingAttackChecks, 1, -1 do
        if state.pendingAttackChecks[index] == attempt then
            table.remove(state.pendingAttackChecks, index)
            return
        end
    end
end

scheduleFeedbackSave = function()
    if state.feedbackSaveScheduled or not saveLearnedCombos then return end

    state.feedbackSaveScheduled = true
    local scheduledAt = os.clock()

    local function saveWhenSafe()
        if state.destroyed then
            state.feedbackSaveScheduled = false
            return
        end

        local now = os.clock()
        local recentCombat = state.busy or state.dashing
            or now - (tonumber(state.lastComboEnd) or 0) < 2.5
            or now - (tonumber(state.lastLocalDamageAt) or 0) < 2.5

        if recentCombat and now - scheduledAt < 45 then
            task.delay(2, saveWhenSafe)
            return
        end

        state.feedbackSaveScheduled = false
        if saveLearnedCombos then
            saveLearnedCombos()
        end
    end

    task.delay(6, saveWhenSafe)
end

local function recordVictimStateMetrics(metric, attempt, hit, damage)
    local snapshot = attempt.victimStates
    if type(snapshot) ~= "table" then return end

    metric.victimStates = type(metric.victimStates) == "table" and metric.victimStates or {}

    for dimension, stateName in pairs(snapshot) do
        if type(stateName) ~= "string" then continue end

        local dimensionStats = metric.victimStates[dimension]
        if type(dimensionStats) ~= "table" then
            dimensionStats = {}
            metric.victimStates[dimension] = dimensionStats
        end

        local bucket = dimensionStats[stateName]
        if type(bucket) ~= "table" then
            bucket = {attempts = 0, hits = 0, misses = 0, damage = 0}
            dimensionStats[stateName] = bucket
        end

        bucket.attempts = (tonumber(bucket.attempts) or 0) + 1
        bucket.hits = (tonumber(bucket.hits) or 0) + (hit and 1 or 0)
        bucket.misses = (tonumber(bucket.misses) or 0) + (hit and 0 or 1)
        bucket.damage = (tonumber(bucket.damage) or 0) + (tonumber(damage) or 0)
        bucket.hitRate = bucket.hits / math.max(bucket.attempts, 1)
        bucket.averageDamage = bucket.damage / math.max(bucket.attempts, 1)
    end

    metric.lastVictimState = attempt.victimStateLabel or "UNKNOWN"
end

local function updateAttackLearning(attempt, hit, damage, reason)
    local stats = getOrCreateMetric(state.attackStats, attempt.actionKey or attempt.action or "UNKNOWN")
    stats.attempts += 1
    stats.hits += hit and 1 or 0
    stats.misses += hit and 0 or 1
    stats.damage += tonumber(damage) or 0
    recordVictimStateMetrics(stats, attempt, hit, damage)
    stats.contexts = type(stats.contexts) == "table" and stats.contexts or {}

    local contextStats = stats.contexts[attempt.context or "UNKNOWN"]
    if not contextStats then
        contextStats = {attempts = 0, hits = 0, misses = 0, damage = 0}
        stats.contexts[attempt.context or "UNKNOWN"] = contextStats
    end

    contextStats.attempts += 1
    contextStats.hits += hit and 1 or 0
    contextStats.misses += hit and 0 or 1
    contextStats.damage += tonumber(damage) or 0

    local scopedAttackStats
    if state.isNPCTarget(attempt.target) then
        if attempt.combo and attempt.combo.labCandidate and config.comboLabEnabled and state.comboLab.enabled then
            scopedAttackStats = state.labAttackStats
        else
            scopedAttackStats = state.npcAttackStats
        end
    else
        scopedAttackStats = state.playerAttackStats
    end

    local scopedMetric = getOrCreateMetric(scopedAttackStats, attempt.actionKey or attempt.action or "UNKNOWN")
    scopedMetric.attempts += 1
    scopedMetric.hits += hit and 1 or 0
    scopedMetric.misses += hit and 0 or 1
    scopedMetric.damage += tonumber(damage) or 0
    recordVictimStateMetrics(scopedMetric, attempt, hit, damage)
    scopedMetric.contexts = type(scopedMetric.contexts) == "table" and scopedMetric.contexts or {}

    local scopedContext = scopedMetric.contexts[attempt.context or "UNKNOWN"]
    if not scopedContext then
        scopedContext = {attempts = 0, hits = 0, misses = 0, damage = 0}
        scopedMetric.contexts[attempt.context or "UNKNOWN"] = scopedContext
    end

    scopedContext.attempts += 1
    scopedContext.hits += hit and 1 or 0
    scopedContext.misses += hit and 0 or 1
    scopedContext.damage += tonumber(damage) or 0

    state.updateOpponentProfile(attempt.target)
    local opponentProfileKey = state.getTargetProfileKey(attempt.target)
    local opponentProfile = opponentProfileKey and state.opponentProfiles[opponentProfileKey]
    if opponentProfile then
        opponentProfile.actionStats = type(opponentProfile.actionStats) == "table" and opponentProfile.actionStats or {}
        local opponentMetric = getOrCreateMetric(opponentProfile.actionStats, attempt.actionKey or attempt.action or "UNKNOWN")
        opponentMetric.attempts += 1
        opponentMetric.hits += hit and 1 or 0
        opponentMetric.misses += hit and 0 or 1
        opponentMetric.damage += tonumber(damage) or 0
        recordVictimStateMetrics(opponentMetric, attempt, hit, damage)
        opponentMetric.contexts = type(opponentMetric.contexts) == "table" and opponentMetric.contexts or {}
        local opponentContext = opponentMetric.contexts[attempt.context or "UNKNOWN"]
        if not opponentContext then
            opponentContext = {attempts = 0, hits = 0, misses = 0, damage = 0}
            opponentMetric.contexts[attempt.context or "UNKNOWN"] = opponentContext
        end
        opponentContext.attempts += 1
        opponentContext.hits += hit and 1 or 0
        opponentContext.misses += hit and 0 or 1
        opponentContext.damage += tonumber(damage) or 0

        if attempt.timingEligible ~= false then
            local personalContextScale = tonumber(opponentContext.timingScale) or 1
            local personalActionScale = tonumber(opponentMetric.timingScale) or 1
            if hit then
                personalContextScale += (1 - personalContextScale) * 0.06
                personalActionScale += (1 - personalActionScale) * 0.08
                opponentMetric.timingGood = (tonumber(opponentMetric.timingGood) or 0) + 1
            elseif attempt.context == "RETREATING" or attempt.context == "STRAFING" or attempt.context == "APPROACHING" then
                personalContextScale -= config.adaptiveTimingStep * 0.65
                personalActionScale -= config.adaptiveTimingStep
                opponentMetric.timingBad = (tonumber(opponentMetric.timingBad) or 0) + 1
            else
                personalContextScale += config.adaptiveTimingStep * 0.65
                personalActionScale += config.adaptiveTimingStep
                opponentMetric.timingBad = (tonumber(opponentMetric.timingBad) or 0) + 1
            end
            opponentContext.timingScale = math.clamp(personalContextScale, config.adaptiveTimingMin, config.adaptiveTimingMax)
            opponentMetric.timingScale = math.clamp(personalActionScale, config.adaptiveTimingMin, config.adaptiveTimingMax)
        end
    end

    if attempt.timingEligible ~= false then
        local scopedContextScale = tonumber(scopedContext.timingScale) or 1
        if hit then
            scopedContextScale += (1 - scopedContextScale) * 0.06
        elseif attempt.context == "RETREATING" or attempt.context == "STRAFING" or attempt.context == "APPROACHING" then
            scopedContextScale -= config.adaptiveTimingStep * 0.65
        else
            scopedContextScale += config.adaptiveTimingStep * 0.65
        end
        scopedContext.timingScale = math.clamp(scopedContextScale, config.adaptiveTimingMin, config.adaptiveTimingMax)

        local scopedTimingScale = tonumber(scopedMetric.timingScale) or 1
        if hit then
            scopedTimingScale += (1 - scopedTimingScale) * 0.08
        elseif attempt.context == "RETREATING" or attempt.context == "STRAFING" or attempt.context == "APPROACHING" then
            scopedTimingScale -= config.adaptiveTimingStep
        else
            scopedTimingScale += config.adaptiveTimingStep
        end
        scopedMetric.timingScale = math.clamp(scopedTimingScale, config.adaptiveTimingMin, config.adaptiveTimingMax)
    end

    if attempt.timingEligible ~= false and (attempt.actionKey == "M1" or attempt.actionKey == "UPPERCUT" or attempt.actionKey == "DOWNSLAM"
        or tostring(attempt.actionKey):match("^SKILL_")) then
        local contextTimingScale = tonumber(contextStats.timingScale) or 1
        if hit then
            contextTimingScale += (1 - contextTimingScale) * 0.06
        elseif attempt.context == "RETREATING" or attempt.context == "STRAFING" then
            contextTimingScale -= config.adaptiveTimingStep * 0.65
        else
            contextTimingScale += config.adaptiveTimingStep * 0.65
        end
        contextStats.timingScale = math.clamp(contextTimingScale, config.adaptiveTimingMin, config.adaptiveTimingMax)
        contextStats.timingSamples = (tonumber(contextStats.timingSamples) or 0) + 1
    end

    if attempt.timingEligible ~= false and (attempt.actionKey == "M1" or attempt.actionKey == "UPPERCUT" or attempt.actionKey == "DOWNSLAM"
        or tostring(attempt.actionKey):match("^SKILL_")) then
        local actionTimingScale = tonumber(stats.timingScale) or 1

        if hit then
            actionTimingScale += (1 - actionTimingScale) * 0.08
            stats.timingGood = (tonumber(stats.timingGood) or 0) + 1
        else
            if attempt.context == "RETREATING" or attempt.context == "STRAFING" or attempt.context == "APPROACHING" then
                actionTimingScale -= config.adaptiveTimingStep
            else
                actionTimingScale += config.adaptiveTimingStep
            end
            stats.timingBad = (tonumber(stats.timingBad) or 0) + 1
        end

        stats.timingScale = math.clamp(actionTimingScale, config.adaptiveTimingMin, config.adaptiveTimingMax)
    end

    if attempt.combo then
        attempt.combo.actionStats = type(attempt.combo.actionStats) == "table" and attempt.combo.actionStats or {}
        local comboStats = getOrCreateMetric(attempt.combo.actionStats, attempt.actionKey or attempt.action or "UNKNOWN")
        comboStats.attempts += 1
        comboStats.hits += hit and 1 or 0
        comboStats.misses += hit and 0 or 1
        comboStats.damage += tonumber(damage) or 0
        recordVictimStateMetrics(comboStats, attempt, hit, damage)
        comboStats.contexts = type(comboStats.contexts) == "table" and comboStats.contexts or {}

        local comboContextStats = comboStats.contexts[attempt.context or "UNKNOWN"]
        if not comboContextStats then
            comboContextStats = {attempts = 0, hits = 0, misses = 0, damage = 0}
            comboStats.contexts[attempt.context or "UNKNOWN"] = comboContextStats
        end
        comboContextStats.attempts += 1
        comboContextStats.hits += hit and 1 or 0
        comboContextStats.misses += hit and 0 or 1
        comboContextStats.damage += tonumber(damage) or 0

        if attempt.timingEligible ~= false and (attempt.actionKey == "M1" or attempt.actionKey == "UPPERCUT" or attempt.actionKey == "DOWNSLAM"
            or tostring(attempt.actionKey):match("^SKILL_")) then
            local contextTimingScale = tonumber(comboContextStats.timingScale) or 1
            if hit then
                contextTimingScale += (1 - contextTimingScale) * 0.06
            elseif attempt.context == "RETREATING" or attempt.context == "STRAFING" then
                contextTimingScale -= config.adaptiveTimingStep * 0.65
            else
                contextTimingScale += config.adaptiveTimingStep * 0.65
            end
            comboContextStats.timingScale = math.clamp(contextTimingScale, config.adaptiveTimingMin, config.adaptiveTimingMax)
            comboContextStats.timingSamples = (tonumber(comboContextStats.timingSamples) or 0) + 1
        end

        if attempt.timingEligible ~= false and (attempt.actionKey == "M1" or attempt.actionKey == "UPPERCUT" or attempt.actionKey == "DOWNSLAM"
            or tostring(attempt.actionKey):match("^SKILL_")) then
            local timingScale = tonumber(comboStats.timingScale) or 1
            if hit then
                timingScale += (1 - timingScale) * 0.08
                comboStats.timingGood = (tonumber(comboStats.timingGood) or 0) + 1
                attempt.combo.timingGood = (tonumber(attempt.combo.timingGood) or 0) + 1
            else
                if attempt.context == "RETREATING" or attempt.context == "STRAFING" or attempt.context == "APPROACHING" then
                    timingScale -= config.adaptiveTimingStep
                else
                    timingScale += config.adaptiveTimingStep
                end
                comboStats.timingBad = (tonumber(comboStats.timingBad) or 0) + 1
                attempt.combo.timingBad = (tonumber(attempt.combo.timingBad) or 0) + 1
            end
            comboStats.timingScale = math.clamp(timingScale, config.adaptiveTimingMin, config.adaptiveTimingMax)
            attempt.combo.timingSamples = (tonumber(attempt.combo.timingSamples) or 0) + 1
        end

        local targetIsNPC = state.isNPCTarget(attempt.target)
        local metricContainer
        if targetIsNPC then
            if attempt.combo.labCandidate and config.comboLabEnabled and state.comboLab.enabled then
                attempt.combo.labActionStats = type(attempt.combo.labActionStats) == "table" and attempt.combo.labActionStats or {}
                metricContainer = attempt.combo.labActionStats
            else
                attempt.combo.npcActionStats = type(attempt.combo.npcActionStats) == "table" and attempt.combo.npcActionStats or {}
                metricContainer = attempt.combo.npcActionStats
            end
        else
            attempt.combo.playerActionStats = type(attempt.combo.playerActionStats) == "table" and attempt.combo.playerActionStats or {}
            metricContainer = attempt.combo.playerActionStats
        end

        local targetMetric = getOrCreateMetric(metricContainer, attempt.actionKey or attempt.action or "UNKNOWN")
        targetMetric.attempts += 1
        targetMetric.hits += hit and 1 or 0
        targetMetric.misses += hit and 0 or 1
        targetMetric.damage += tonumber(damage) or 0
        recordVictimStateMetrics(targetMetric, attempt, hit, damage)
        targetMetric.contexts = type(targetMetric.contexts) == "table" and targetMetric.contexts or {}

        local targetContext = targetMetric.contexts[attempt.context or "UNKNOWN"]
        if not targetContext then
            targetContext = {attempts = 0, hits = 0, misses = 0, damage = 0}
            targetMetric.contexts[attempt.context or "UNKNOWN"] = targetContext
        end
        targetContext.attempts += 1
        targetContext.hits += hit and 1 or 0
        targetContext.misses += hit and 0 or 1
        targetContext.damage += tonumber(damage) or 0

        if attempt.timingEligible ~= false then
            local contextTimingScale = tonumber(targetContext.timingScale) or 1
            if hit then
                contextTimingScale += (1 - contextTimingScale) * 0.06
            elseif attempt.context == "RETREATING" or attempt.context == "STRAFING" or attempt.context == "APPROACHING" then
                contextTimingScale -= config.adaptiveTimingStep * 0.65
            else
                contextTimingScale += config.adaptiveTimingStep * 0.65
            end
            targetContext.timingScale = math.clamp(contextTimingScale, config.adaptiveTimingMin, config.adaptiveTimingMax)

            local actionTimingScale = tonumber(targetMetric.timingScale) or 1
            if hit then
                actionTimingScale += (1 - actionTimingScale) * 0.08
            elseif attempt.context == "RETREATING" or attempt.context == "STRAFING" or attempt.context == "APPROACHING" then
                actionTimingScale -= config.adaptiveTimingStep
            else
                actionTimingScale += config.adaptiveTimingStep
            end
            targetMetric.timingScale = math.clamp(actionTimingScale, config.adaptiveTimingMin, config.adaptiveTimingMax)
        end
    end

    if attempt.counterOpportunity then
        recordDefenseOutcome("COUNTER", hit, hit and "attack hit during recovery window" or "counter attempt missed", attempt.context, attempt.target)
    end

    state.log(string.format("ATTACK TRAINING | move=%s | result=%s | victim=%s | range=%s | hitRate=%.0f%% | damage=%.1f | reason=%s",
        attempt.actionKey or attempt.action,
        hit and "GOOD" or "BAD",
        attempt.victimStateLabel or "UNKNOWN",
        attempt.victimStates and attempt.victimStates.range or "UNKNOWN",
        state.getMetricRate(stats) * 100,
        tonumber(damage) or 0,
        reason or "hit check"
    ))
end

local function resolveAttackCheck(attempt, hit, damage, reason)
    if attempt.resolved then return end
    attempt.resolved = true
    removeAttackCheck(attempt)

    local amount = tonumber(damage) or 0

    if hit then
        state.lastConfirmedDamageCharacter = attempt.character
        state.lastConfirmedDamageAt = os.clock()
        state.targetStunCacheTarget = attempt.target
        state.targetStunCacheAt = 0
        state.targetStunCacheValue = true
        state.targetStunCacheReason = "recent confirmed hit"

        if attempt.isM1Finisher then
            state.m1FinisherFollowupTarget = attempt.target
            state.m1FinisherFollowupCharacter = attempt.character
            state.m1FinisherFollowupUntil = os.clock() + config.m1FinisherFollowupWindow
            state.m1FinisherFollowupDashSent = false
            state.log("M1 FINISHER CONFIRMED | opening available for a dash and combo")
        end
    end

    local reliableOutcome = hit or attempt.confirmedMiss == true
    if reliableOutcome then
        updateAttackLearning(attempt, hit, amount, reason)
    else
        state.log("ATTACK OUTCOME UNCONFIRMED | " .. tostring(attempt.actionKey or attempt.action) .. " | no reliable miss signal; not penalizing learned data")
    end

    if hit then
        state.lastAttackMissAt = 0
        state.lastAttackMissTarget = nil
        state.lastAttackMissDistance = 0
        state.lastAttackMissAction = "NONE"
    elseif reliableOutcome then
        state.lastAttackMissAt = os.clock()
        state.lastAttackMissTarget = attempt.target
        state.lastAttackMissDistance = tonumber(attempt.distanceAtAttack) or 0
        state.lastAttackMissAction = attempt.actionKey or attempt.action or "UNKNOWN"
    end

    if reliableOutcome and not hit and state.targetAlive(attempt.target) and not attempt.targetBlockingAtAttack and state.targetBlocking ~= true and not manualMovementActive() then
        local missDistance = state.distTo(attempt.target)

        if missDistance > config.missCloseDistance and missDistance <= config.maxChaseDistance then
            state.closeAfterMissTarget = attempt.target
            state.closeAfterMissUntil = os.clock() + config.missCloseDuration
            state.log(string.format("MISS RESPONSE | %s missed at %.1f studs | closing to %.1f", attempt.actionKey or attempt.action, missDistance, config.missCloseDistance))
        end
    end

    local comboAttempt = attempt.comboAttempt
    if comboAttempt then
        comboAttempt.pending = math.max(0, comboAttempt.pending - 1)
        if hit then
            local hitAt = os.clock()
            if hitAt - (tonumber(comboAttempt.lastConfirmedHitAt) or 0) <= config.stunChainWindow then
                comboAttempt.currentStunChain = (tonumber(comboAttempt.currentStunChain) or 0) + 1
            else
                comboAttempt.currentStunChain = 1
            end
            comboAttempt.maxStunChain = math.max(tonumber(comboAttempt.maxStunChain) or 0, comboAttempt.currentStunChain)
            comboAttempt.lastConfirmedHitAt = hitAt
            state.comboCommitTarget = attempt.target
            state.comboCommitUntil = hitAt + config.comboCommitGrace
            comboAttempt.hits += 1
            comboAttempt.damage += amount
        elseif attempt.confirmedMiss == true then
            comboAttempt.currentStunChain = 0
            comboAttempt.misses += 1
        else
            comboAttempt.unconfirmed = (tonumber(comboAttempt.unconfirmed) or 0) + 1
        end
        finalizeComboAttempt(comboAttempt)
    end

    if reliableOutcome then
        local result = hit and "GOOD" or "BAD"
        local feedbackKey = hit and "good" or "bad"
        state.feedbackStats[feedbackKey] = (tonumber(state.feedbackStats[feedbackKey]) or 0) + 1
        state.lastHitResult = result
        state.lastFeedbackLabel = (attempt.actionKey or attempt.action) .. " " .. result
        state.lastFeedbackCombo = attempt.comboName
        state.lastFeedbackAt = os.clock()
        state.lastFeedbackUsed = true
        scheduleFeedbackSave()
    end

    updateFeedbackUI()
end

local function findPendingAttackForHealthLoss(character, now)
    local candidate
    local bestDifference = math.huge
    local secondBestDifference = math.huge

    for _, attempt in ipairs(state.pendingAttackChecks) do
        if not attempt.resolved and attempt.character == character
            and now >= attempt.startedAt - 0.08
            and now <= attempt.expiresAt + 0.12 then
            local difference = math.abs(now - attempt.expectedImpactAt)
            if difference < bestDifference then
                secondBestDifference = bestDifference
                bestDifference = difference
                candidate = attempt
            elseif difference < secondBestDifference then
                secondBestDifference = difference
            end
        end
    end

    if candidate and bestDifference <= 0.62 then
        if secondBestDifference < math.huge and secondBestDifference - bestDifference < 0.07 then
            state.hitDetection.ambiguousMatches += 1
        end
        return candidate, bestDifference
    end

    return nil, bestDifference
end

local function watchTargetHealth(target)
    local character = target and target.Character
    local humanoid = state.getHumanoid(character)
    if not character or not humanoid then return end

    local existing = state.hitWatchers[character]
    if existing and existing.humanoid == humanoid then return end
    if existing and existing.connection then
        existing.connection:Disconnect()
    end

    local watcher = {humanoid = humanoid, health = humanoid.Health}
    watcher.connection = humanoid.HealthChanged:Connect(function(newHealth)
        local oldHealth = watcher.health
        watcher.health = newHealth
        if newHealth >= oldHealth then return end

        state.hitDetection.healthLosses += 1

        local candidate = findPendingAttackForHealthLoss(character, os.clock())
        if candidate then
            state.hitDetection.matchedHealthLosses += 1
            resolveAttackCheck(candidate, true, oldHealth - newHealth, "target HealthChanged confirmed damage")
            state.log(string.format("HIT CONFIRMED | %s | target=%s | damage=%.1f", candidate.actionKey or candidate.action, target.Name, oldHealth - newHealth))
        else
            state.hitDetection.unmatchedHealthLosses += 1
            state.log(string.format("UNMATCHED HEALTH LOSS | target=%s | damage=%.1f | pending=%d", target.Name, oldHealth - newHealth, #state.pendingAttackChecks))
        end

        updateFeedbackUI()
    end)

    state.hitWatchers[character] = watcher
end

local function getVictimStateSnapshot(target)
    local now = os.clock()
    local physicalState = string.upper(state.targetState(target))

    if physicalState == "STANDING" then
        physicalState = "GROUNDED"
    end

    local blocking
    local attacking
    local dodging

    if state.lastScannedTarget == target and now - state.lastCombatScan <= config.victimStateCacheTime then
        blocking = state.targetBlocking
        attacking = state.targetAttacking
        dodging = state.targetDodging and now <= state.targetDodgeUntil
    else
        local attackInfo
        blocking, attacking, attackInfo, dodging = scanCombatSignals(target)
    end

    local guardState = "UNKNOWN"
    if blocking == true then
        guardState = "BLOCKING"
    elseif blocking == false then
        guardState = "NOT_BLOCKING"
    end

    local movementState = "UNKNOWN"
    local tracking = state.getTargetTracking(target)

    if tracking then
        movementState = tracking.movement
    else
        local myRoot = state.getRoot(localPlayer.Character)
        local targetRoot = state.getRoot(target.Character)

        if myRoot and targetRoot then
            local away = Vector3.new(
                targetRoot.Position.X - myRoot.Position.X,
                0,
                targetRoot.Position.Z - myRoot.Position.Z
            )

            if away.Magnitude > 0.1 then
                local velocity = Vector3.new(
                    targetRoot.AssemblyLinearVelocity.X,
                    0,
                    targetRoot.AssemblyLinearVelocity.Z
                )
                local awaySpeed = velocity:Dot(away.Unit)

                if awaySpeed >= 2.5 then
                    movementState = "RETREATING"
                elseif awaySpeed <= -2.5 then
                    movementState = "APPROACHING"
                else
                    movementState = "STATIONARY"
                end
            else
                movementState = "STATIONARY"
            end
        end
    end

    local combatState = state.getOpponentCombatState(target, state.distTo(target))
    if combatState == "NEUTRAL" and attacking == true then
        combatState = "ATTACKING"
    elseif combatState == "NEUTRAL" and attacking == false then
        combatState = "IDLE"
    end

    local mechanics = state.getCharacterCombatStats(target.Character)
    local distance = state.distTo(target)

    return {
        physical = physicalState,
        guard = guardState,
        movement = movementState,
        combat = combatState,
        dodge = dodging and "DODGING" or "NOT_DODGING",
        comboStage = mechanics and tostring(mechanics.comboStage) or "UNKNOWN",
        comboActive = mechanics and mechanics.comboActive and "ACTIVE" or "INACTIVE",
        guardDuration = mechanics and string.format("%.2f", mechanics.blockDuration) or "UNKNOWN",
        guardRecovery = mechanics and mechanics.guardRecovery and "ACTIVE" or "INACTIVE",
        finished = mechanics and mechanics.finished and "TRUE" or "FALSE",
        ultimate = mechanics and mechanics.ultimateName or "UNKNOWN",
        range = state.getRangeBucket(distance),
        targetType = state.getTargetType(target),
    }
end

local function getVictimStateLabel(snapshot)
    if type(snapshot) ~= "table" then return "UNKNOWN" end

    return table.concat({
        snapshot.physical or "UNKNOWN",
        snapshot.guard or "UNKNOWN",
        snapshot.movement or "UNKNOWN",
        snapshot.combat or "UNKNOWN",
    }, " | ")
end

local function beginAttackCheck(target, beforeHealth, action, comboName, timeout, actionKey, isM1Finisher)
    if not target or not target.Character then return nil end

    local now = os.clock()
    local combo = getComboByName(comboName)
    local comboAttempt = state.activeComboAttempt

    if comboAttempt and comboName and comboAttempt.comboName ~= comboName then
        comboAttempt = nil
    end

    state.lastAttackActionAt = now
    state.lastAttackAction = actionKey or action

    local victimStates = getVictimStateSnapshot(target)
    local victimContext = victimStates.guard == "BLOCKING" and "BLOCKING"
        or victimStates.combat == "GUARD_RECOVERY" and "GUARD_RECOVERY"
        or victimStates.combat == "STUNNED" and "STUNNED"
        or victimStates.combat == "RECOVERING" and "RECOVERY"
        or victimStates.physical == "AIRBORNE" and "AIRBORNE"
        or victimStates.physical == "DOWNED" and "DOWNED"
        or victimStates.movement == "RETREATING" and "RETREATING"
        or victimStates.movement == "APPROACHING" and "APPROACHING"
        or (victimStates.movement == "STRAFING" or victimStates.movement == "STRAFING LEFT" or victimStates.movement == "STRAFING RIGHT") and "STRAFING"
        or "GROUNDED"

    local attempt = {
        target = target,
        character = target.Character,
        victimStates = victimStates,
        victimStateLabel = getVictimStateLabel(victimStates),
        beforeHealth = beforeHealth,
        action = action,
        actionKey = actionKey or action,
        isM1Finisher = isM1Finisher == true,
        comboName = comboName,
        combo = combo,
        comboAttempt = comboAttempt,
        context = victimContext,
        targetBlockingAtAttack = victimStates.guard == "BLOCKING",
        distanceAtAttack = state.distTo(target),
        visibleAtAttack = state.hasLineOfSight(target),
        startedAt = now,
        expectedImpactAt = now + ((actionKey == "M1" or actionKey == "UPPERCUT" or actionKey == "DOWNSLAM") and 0.14 or 0.22),
        startedWallTime = tick(),
        expiresAt = now + (timeout or config.hitCheckDelay),
        expiresWallTime = tick() + (timeout or config.hitCheckDelay),
        localDamageStampBefore = state.getLocalAttribute("LastDamageDone"),
        counterOpportunity = now <= state.counterOpportunityUntil,
        resolved = false,
    }

    local effectiveRange = config.attackRange
    local skillSlot = tostring(attempt.actionKey):match("^SKILL_(%d+)$")
    if skillSlot then
        local skillRange = state.getSkillMaxRange(tonumber(skillSlot))
        if skillRange < math.huge then
            effectiveRange = skillRange
        end
    end
    attempt.timingEligible = attempt.visibleAtAttack and attempt.distanceAtAttack <= effectiveRange + 0.5

    if comboAttempt then
        comboAttempt.pending += 1
        comboAttempt.attempted = (tonumber(comboAttempt.attempted) or 0) + 1
    end

    table.insert(state.pendingAttackChecks, attempt)
    watchTargetHealth(target)

    task.delay(timeout or config.hitCheckDelay, function()
        if state.destroyed or attempt.resolved then return end

        local localStamp = state.getLocalAttribute("LastDamageDone")

        if localStamp ~= nil and localStamp ~= state.lastDamageDoneValue then
            handleLocalDamageStampChanged()
            if attempt.resolved then return end
        end

        if attempt.beforeHealth then
            local afterHealth = state.getHealth(target)
            if afterHealth and afterHealth < attempt.beforeHealth then
                local candidate = findPendingAttackForHealthLoss(attempt.character, os.clock())
                if candidate then
                    resolveAttackCheck(candidate, true, attempt.beforeHealth - afterHealth, "target health snapshot confirmed damage")
                    if attempt.resolved then return end
                end
            end
        end

        local currentDistance = state.distTo(target)
        local currentBlocking = state.target == target and state.targetBlocking == true
        local currentlyDodging = state.target == target and state.targetDodging == true
            and os.clock() <= (tonumber(state.targetDodgeUntil) or 0)
        local effectiveRange = config.attackRange
        local skillSlot = tostring(attempt.actionKey):match("^SKILL_(%d+)$")
        if skillSlot then
            local skillRange = state.getSkillMaxRange(tonumber(skillSlot))
            if skillRange < math.huge then
                effectiveRange = skillRange
            end
        end
        attempt.confirmedMiss = attempt.timingEligible == true
            and not attempt.targetBlockingAtAttack
            and not currentBlocking
            and (currentlyDodging or currentDistance > effectiveRange + 2 or not state.hasLineOfSight(target))

        resolveAttackCheck(attempt, false, nil, attempt.confirmedMiss and "target evaded or left attack window" or "no reliable miss signal before timeout")
    end)

    return attempt
end

local function cancelAttackCheck(attempt)
    if not attempt or attempt.resolved then return end
    attempt.resolved = true
    removeAttackCheck(attempt)

    if attempt.comboAttempt then
        attempt.comboAttempt.pending = math.max(0, attempt.comboAttempt.pending - 1)
        attempt.comboAttempt.attempted = math.max(0, (tonumber(attempt.comboAttempt.attempted) or 0) - 1)
        finalizeComboAttempt(attempt.comboAttempt)
    end
end

handleLocalDamageStampChanged = function()
    local currentValue = state.getLocalAttribute("LastDamageDone")

    if currentValue == nil or currentValue == state.lastDamageDoneValue then
        return
    end

    state.lastDamageDoneValue = currentValue

    local now = os.clock()
    local wallNow = tick()
    local stamp = tonumber(currentValue)
    local candidate
    local bestDifference = math.huge
    local secondBestDifference = math.huge

    for _, attempt in ipairs(state.pendingAttackChecks) do
        if not attempt.resolved and now <= attempt.expiresAt then
            local difference = math.abs(now - attempt.expectedImpactAt)

            if stamp and stamp > 1000000000 then
                if stamp < attempt.startedWallTime - 0.15 or stamp > attempt.expiresWallTime + 0.25 then
                    continue
                end

                local expectedWallImpact = attempt.startedWallTime + (attempt.expectedImpactAt - attempt.startedAt)
                difference = math.abs(expectedWallImpact - stamp)
            end

            if difference < bestDifference then
                secondBestDifference = bestDifference
                bestDifference = difference
                candidate = attempt
            elseif difference < secondBestDifference then
                secondBestDifference = difference
            end
        end
    end

    if candidate and bestDifference <= 0.48 and not candidate.stampConfirmationPending then
        if secondBestDifference < math.huge and secondBestDifference - bestDifference < 0.07 then
            state.hitDetection.ambiguousMatches += 1
        end
        state.hitDetection.stampMatches += 1
        candidate.stampConfirmationPending = true

        task.delay(0.15, function()
            if state.destroyed or candidate.resolved then return end

            local currentHealth = state.getHealth(candidate.target)
            local beforeHealth = tonumber(candidate.beforeHealth)
            local observedDamage = beforeHealth and currentHealth and math.max(0, beforeHealth - currentHealth) or 0
            resolveAttackCheck(candidate, true, observedDamage, "LastDamageDone confirmed hit; damage checked after health replication")
        end)
    end
end

local function bindLocalDamageSignals(character)
    for _, connection in ipairs(state.damageConnections) do
        connection:Disconnect()
    end

    state.damageConnections = {}
    state.lastDamageDoneValue = state.getLocalAttribute("LastDamageDone")

    if state.lossLearning.lifeDamage > 0 and state.lossLearning.lifeEventCount > 0 then
        buildLifeLossReport("RESPAWN")
    end

    local humanoid = state.getHumanoid(character)
    if humanoid then
        state.lastOwnHealth = humanoid.Health
        state.lossLearning.lifeStartedAt = state.lossLearning.lifeStartedAt > 0 and state.lossLearning.lifeStartedAt or os.clock()
        table.insert(state.damageConnections, humanoid.Died:Connect(function()
            if state.lossLearning.lifeDamage > 0 or state.lossLearning.lifeEventCount > 0 then
                buildLifeLossReport("DEFEAT")
            else
                state.lossLearning.deaths += 1
                state.lossLearning.lastCause = "UNKNOWN"
                local lastAttacker = state.findRecentAggressor()
                local lastInfo
                if lastAttacker then
                    local _, _, currentInfo = scanCombatSignals(lastAttacker)
                    lastInfo = currentInfo
                end
                state.lossLearning.lastDeathAt = os.clock()
                state.lossLearning.lastFatalEvent = nil
                state.lossLearning.lastReport = lastAttacker
                    and string.format("DEFEAT ANALYSIS | no incoming damage event was captured. Last observed threat: %s | move=%s | animation=%s. This is not confirmed damage attribution.", lastAttacker.Name, tostring(lastInfo and (lastInfo.animationMoveName or lastInfo.animationName or lastInfo.identifier) or "unknown"), tostring(lastInfo and lastInfo.animationId or "unknown"))
                    or "DEFEAT ANALYSIS | no incoming damage events or identifiable attacker were captured; cause remains UNKNOWN."
                state.lossLearning.lifeDamage = 0
                state.lossLearning.lifeEvents = {}
                state.lossLearning.lifeEventCount = 0
                state.lossLearning.lifeCauses = {}
                state.lossLearning.lifeStartedAt = os.clock()
                state.log(state.lossLearning.lastReport)
                queueWebhookReport("DEFEAT LOSS ANALYSIS", state.lossLearning.lastReport)
                scheduleFeedbackSave()
                state.lastUIUpdate = 0
                updateFeedbackUI()
            end
        end))
        table.insert(state.damageConnections, humanoid.HealthChanged:Connect(function(newHealth)
            local previousHealth = tonumber(state.lastOwnHealth) or newHealth
            state.lastOwnHealth = newHealth
            if newHealth >= previousHealth - 0.1 then return end

            local damage = previousHealth - newHealth
            local now = os.clock()
            state.localDamageCounter += 1
            state.lastLocalDamageAt = now
            state.lastLocalDamageAmount = damage
            state.recentDamageUntil = now + 0.7
            local aggressor = state.findRecentAggressor()
            local damageTarget = aggressor
                or state.comboTarget and state.targetAlive(state.comboTarget) and state.comboTarget
                or state.target and state.targetAlive(state.target) and state.target
            learnAttackImpactFromDamage()
            if aggressor then
                learnDamageThreatAnimation(aggressor, damage)
            elseif damageTarget then
                learnDamageThreatAnimation(damageTarget, damage)
            end
            recordLossDamage(damage, damageTarget, aggressor ~= nil)

            if aggressor then
                state.aggroTarget = aggressor
                state.lockedTarget = aggressor
                if state.target ~= aggressor then
                    cancelAutomation()
                    state.target = aggressor
                    state.targetTracking = nil
                    state.targetStunCacheTarget = nil
                    state.targetStunCacheAt = 0
                    state.targetAttackInfo = nil
                    state.targetDodging = false
                    state.targetDodgeUntil = 0
                    state.attackCueUntil = 0
                    state.lastScannedTarget = nil
                end
                state.lastDecision = "retaliating against " .. aggressor.Name
                state.log("RETALIATION LOCK | attacker=" .. aggressor.Name .. " | pursuing until defeated")
            end

            local marked = {}
            local function markDamagedAttempt(comboAttempt)
                if not comboAttempt or comboAttempt.finalized or comboAttempt.playerDamaged then return end
                local startedAt = tonumber(comboAttempt.startedAt) or now
                local closedAt = tonumber(comboAttempt.closedAt)
                if now < startedAt then return end
                if closedAt and now > closedAt + config.playerDamagePenaltyWindow then return end

                comboAttempt.playerDamaged = true
                comboAttempt.playerDamageAmount = (tonumber(comboAttempt.playerDamageAmount) or 0) + damage
                comboAttempt.playerDamageAt = now
                marked[comboAttempt] = true
            end

            markDamagedAttempt(state.activeComboAttempt)

            for _, attackAttempt in ipairs(state.pendingAttackChecks) do
                if not attackAttempt.resolved then
                    markDamagedAttempt(attackAttempt.comboAttempt)
                end
            end

            if state.activeDefenseAttempt then
                state.activeDefenseAttempt.tookDamage = true
                if state.activeDefenseAttempt.action == "BLOCK" then
                    state.activeDefenseAttempt.tookDamage = true
                end
            end

            if next(marked) then
                for comboAttempt in pairs(marked) do
                    state.log(string.format("PLAYER DAMAGE PENALTY PENDING | %s | damage=%.1f | combo will lose %d points and receive no reward", comboAttempt.comboName or "Basic M1", damage, config.playerDamagePenalty))
                end
            else
                state.log(string.format("PLAYER DAMAGE | %.1f | no active combo to penalize", damage))
            end

            state.lastUIUpdate = 0
            updateFeedbackUI()
        end))
    end

    if character then
        table.insert(
            state.damageConnections,
            character:GetAttributeChangedSignal("LastDamageDone"):Connect(handleLocalDamageStampChanged)
        )
    end

    table.insert(
        state.damageConnections,
        localPlayer:GetAttributeChangedSignal("LastDamageDone"):Connect(handleLocalDamageStampChanged)
    )
end

local function applyFeedback(good)
    if not state.lastFeedbackLabel then
        state.log("FEEDBACK IGNORED | no recent AI action")
        return
    end

    if os.clock() - state.lastFeedbackAt > 60 then
        state.log("FEEDBACK IGNORED | action expired")
        return
    end

    if state.lastFeedbackUsed then
        state.log("FEEDBACK IGNORED | this action has already been rated")
        return
    end

    local combo = getComboByName(state.lastFeedbackCombo)

    if good then
        state.feedbackStats.good += 1

        if combo then
            combo.good = (tonumber(combo.good) or 0) + 1
            combo.score = (tonumber(combo.score) or 0) + 1
            local scoreKey = state.lastFeedbackScope == "LAB" and "labScore"
                or state.lastFeedbackScope == "NPC" and "npcScore"
                or "playerScore"
            combo[scoreKey] = (tonumber(combo[scoreKey]) or 0) + 1
        end
    else
        state.feedbackStats.bad += 1

        if combo then
            combo.bad = (tonumber(combo.bad) or 0) + 1
            combo.score = (tonumber(combo.score) or 0) - 1
            local scoreKey = state.lastFeedbackScope == "LAB" and "labScore"
                or state.lastFeedbackScope == "NPC" and "npcScore"
                or "playerScore"
            combo[scoreKey] = (tonumber(combo[scoreKey]) or 0) - 1
        end
    end

    state.lastFeedbackUsed = true

    if combo then
        state.log(string.format(
            "%s | %s | score=%d | good=%d | bad=%d",
            good and "GOOD REWARD" or "BAD PENALTY",
            combo.name,
            math.floor(tonumber(combo.score) or 0),
            combo.good,
            combo.bad
        ))
    else
        state.log(good and "GOOD REWARD | basic action" or "BAD PENALTY | basic action")
    end

    updateFeedbackUI()

    if saveLearnedCombos then
        saveLearnedCombos()
    end
end

local function createHudLabel(parent, name, size, position, text, color, textSize, font, xAlignment, yAlignment)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Size = size
    label.Position = position
    label.BackgroundTransparency = 1
    label.Text = text or ""
    label.TextColor3 = color or Color3.fromRGB(228, 231, 236)
    label.TextSize = textSize or 11
    label.Font = font or Enum.Font.Gotham
    label.TextXAlignment = xAlignment or Enum.TextXAlignment.Left
    label.TextYAlignment = yAlignment or Enum.TextYAlignment.Center
    label.Parent = parent
    return label
end

local function createFeedbackButton(parent, text, color, position, callback, size)
    local button = Instance.new("TextButton")
    button.Name = text .. "Button"
    button.Size = size or UDim2.new(0, 105, 0, 40)
    button.Position = position
    button.BackgroundColor3 = color
    button.BorderSizePixel = 0
    button.Text = text
    button.TextColor3 = Color3.fromRGB(239, 241, 244)
    button.TextSize = size and 10 or 12
    button.Font = Enum.Font.GothamMedium
    button.AutoButtonColor = true
    button.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 2)
    corner.Parent = button

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(88, 94, 103)
    stroke.Transparency = 0.78
    stroke.Thickness = 1
    stroke.Parent = button

    table.insert(state.guiConnections, button.Activated:Connect(callback))
    return button
end

local function saveBehaviorProfiles()
    if type(writefile) ~= "function" then
        state.log("LOCAL BEHAVIOR SAVE UNAVAILABLE | GitHub backup will be used when configured")
        if state.scheduleGitHubSync then state.scheduleGitHubSync() end
        return false
    end

    local success, contents = pcall(function()
        return HttpService:JSONEncode({version = 1, profiles = state.behaviorProfiles})
    end)
    if not success then return false end

    local written, result = pcall(writefile, config.behaviorSaveFile, contents)
    if not written or result == false then return false end
    if state.scheduleGitHubSync then state.scheduleGitHubSync() end
    return true
end

local function loadBehaviorProfiles()
    if type(readfile) ~= "function" then return end
    local ok, contents = pcall(readfile, config.behaviorSaveFile)
    if not ok or type(contents) ~= "string" then return end
    local decodedOk, decoded = pcall(function()
        return HttpService:JSONDecode(contents)
    end)
    if decodedOk and type(decoded) == "table" and type(decoded.profiles) == "table" then
        state.behaviorProfiles = decoded.profiles
    end
end

state.getObservedTempoScale = function()
    local now = os.clock()
    if now - state.lastObservedTempoScanAt < 5 then
        return state.observedBehaviorTempo or 1
    end
    state.lastObservedTempoScanAt = now

    local bestProfile
    local bestScore = -math.huge

    for _, profile in pairs(state.behaviorProfiles) do
        if type(profile) == "table" and (tonumber(profile.qualifiedFights) or 0) > 0 then
            local averageDamage = (tonumber(profile.totalQualifiedDamagePercent) or 0) / math.max(tonumber(profile.qualifiedFights) or 1, 1)
            local score = averageDamage + math.min(0.10, (tonumber(profile.qualifiedFights) or 0) * 0.01)
            if score > bestScore then
                bestScore = score
                bestProfile = profile
            end
        end
    end

    if not bestProfile then
        state.lastObservedBehaviorProfile = nil
        state.observedBehaviorTempo = 1
        return 1
    end

    local averageGap = tonumber(bestProfile.averageAnimationGap) or 0.18
    local tempo = math.clamp(0.18 / math.max(averageGap, 0.08), 0.88, 1.12)
    state.lastObservedBehaviorProfile = bestProfile.playerName
    state.observedBehaviorTempo = tempo
    return tempo
end

state.sampleObservedBehavior = function(player, observer)
    if not state.behaviorLearningActive or not observer.root or not observer.root.Parent then return end

    local now = os.clock()
    if now - observer.lastSampleAt < 0.12 then return end

    local root = observer.root
    local humanoid = observer.humanoid
    local character = player.Character
    if character ~= observer.character or not humanoid then return end
    local position = root.Position
    local elapsed = math.max(now - observer.lastSampleAt, 0.01)
    local velocity = (position - observer.lastSamplePosition) / elapsed
    local horizontalVelocity = Vector3.new(velocity.X, 0, velocity.Z)
    local speed = horizontalVelocity.Magnitude
    local facing = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
    if facing.Magnitude > 0.05 then
        facing = facing.Unit
    else
        facing = Vector3.new(0, 0, -1)
    end

    for opponent in pairs(observer.watchedOpponents) do
        local opponentRoot = state.getRoot(opponent.Character)
        if opponentRoot then
            local toOpponent = Vector3.new(opponentRoot.Position.X - position.X, 0, opponentRoot.Position.Z - position.Z)
            if toOpponent.Magnitude > 0.1 and toOpponent.Magnitude <= 65 then
                local toward = toOpponent.Unit
                local right = Vector3.new(-toward.Z, 0, toward.X)
                local forwardAmount = math.clamp(horizontalVelocity:Dot(toward) / 16, -1, 1)
                local rightAmount = math.clamp(horizontalVelocity:Dot(right) / 16, -1, 1)
                local bodyRight = Vector3.new(-facing.Z, 0, facing.X)
                local bodyForwardAmount = math.clamp(horizontalVelocity:Dot(facing) / 16, -1, 1)
                local bodyRightAmount = math.clamp(horizontalVelocity:Dot(bodyRight) / 16, -1, 1)
                local inputGuess = "NONE"
                if bodyForwardAmount > 0.16 then
                    inputGuess = "W"
                elseif bodyForwardAmount < -0.16 then
                    inputGuess = "S"
                end
                if bodyRightAmount > 0.16 then
                    inputGuess = inputGuess == "NONE" and "D" or inputGuess .. "+D"
                elseif bodyRightAmount < -0.16 then
                    inputGuess = inputGuess == "NONE" and "A" or inputGuess .. "+A"
                end
                local moveDirection = speed > 1 and horizontalVelocity.Unit or Vector3.zero
                local facingMoveDot = moveDirection.Magnitude > 0 and facing:Dot(moveDirection) or 1
                local shiftLockEstimate = "UNKNOWN"
                if speed >= 3 then
                    if facingMoveDot <= 0.48 then
                        shiftLockEstimate = "LIKELY_ON"
                    elseif facingMoveDot >= 0.82 then
                        shiftLockEstimate = "LIKELY_OFF"
                    else
                        shiftLockEstimate = "UNCERTAIN"
                    end
                end

                local airborne = humanoid.FloorMaterial == Enum.Material.Air
                local blocking = character:GetAttribute("Blocking") == true
                    or character:GetAttribute("IsBlocking") == true
                    or character:GetAttribute("BlockHeld") == true
                    or character:GetAttribute("Guarding") == true
                local lastDashAt = observer.lastDashAt[opponent] or -math.huge
                local isDashing = character:GetAttribute("Dashing") == true
                    or character:GetAttribute("IsDashing") == true
                    or character:GetAttribute("Dash") == true
                local dash = (isDashing or speed >= 44 and observer.lastObservedSpeed < 32) and not airborne and now - lastDashAt >= 0.55
                local dashDirection
                if dash then
                    observer.lastDashAt[opponent] = now
                    if math.abs(rightAmount) > math.abs(forwardAmount) then
                        dashDirection = rightAmount >= 0 and "Right" or "Left"
                    elseif forwardAmount < -0.25 then
                        dashDirection = "Back"
                    else
                        dashDirection = "Forward"
                    end
                end

                local frames = observer.movementFrames[opponent]
                if not frames then
                    frames = {}
                    observer.movementFrames[opponent] = frames
                end

                table.insert(frames, {
                    time = now,
                    forward = forwardAmount,
                    right = rightAmount,
                    bodyForward = bodyForwardAmount,
                    bodyRight = bodyRightAmount,
                    inputGuess = inputGuess,
                    speed = speed,
                    verticalSpeed = velocity.Y,
                    airborne = airborne,
                    blocking = blocking,
                    dash = dash,
                    dashDirection = dashDirection,
                    bodyYawOffset = math.atan2(facing:Dot(right), facing:Dot(toward)),
                    shiftLockEstimate = shiftLockEstimate,
                })
                while #frames > 240 do
                    table.remove(frames, 1)
                end
            end
        end
    end

    observer.lastSamplePosition = position
    observer.lastSampleAt = now
    observer.lastObservedSpeed = speed
end

state.buildObservedSequenceTimeline = function(observer, opponent, startTime, endTime)
    local timeline = {}
    local frames = observer.movementFrames[opponent] or {}
    local previousAirborne = false
    local previousBlocking = false
    local movementSamples = 0
    local dashCount = 0
    local jumpCount = 0
    local shiftLockOnSamples = 0
    local shiftLockOffSamples = 0

    for _, frame in ipairs(frames) do
        if frame.time >= startTime and frame.time <= endTime then
            local at = frame.time - startTime
            movementSamples += 1
            if frame.shiftLockEstimate == "LIKELY_ON" then shiftLockOnSamples += 1 end
            if frame.shiftLockEstimate == "LIKELY_OFF" then shiftLockOffSamples += 1 end
            table.insert(timeline, {
                at = at,
                action = "MOVE",
                forward = frame.forward,
                right = frame.right,
                inputGuess = frame.inputGuess,
                bodyYawOffset = frame.bodyYawOffset,
                shiftLockEstimate = frame.shiftLockEstimate,
            })

            if frame.airborne and not previousAirborne then
                table.insert(timeline, {at = at, action = "JUMP_DOWN", inputGuess = "Space"})
                jumpCount += 1
            elseif not frame.airborne and previousAirborne then
                table.insert(timeline, {at = at, action = "JUMP_UP", inputGuess = "Space"})
            end
            previousAirborne = frame.airborne

            if frame.blocking and not previousBlocking then
                table.insert(timeline, {at = at, action = "BLOCK_DOWN", inputGuess = "F"})
            elseif not frame.blocking and previousBlocking then
                table.insert(timeline, {at = at, action = "BLOCK_UP", inputGuess = "F"})
            end
            previousBlocking = frame.blocking

            if frame.dash then
                table.insert(timeline, {
                    at = at,
                    action = "DASH",
                    direction = frame.dashDirection or "Forward",
                    inputGuess = "Q plus " .. tostring(frame.dashDirection or "Forward"),
                    inferred = true,
                })
                dashCount += 1
            end
        end
    end

    for _, entry in ipairs(observer.animations) do
        if entry.time >= startTime and entry.time <= endTime and entry.action then
            local at = entry.time - startTime
            local nearObservedDash = false
            local airborne = false
            for _, frame in ipairs(frames) do
                if math.abs(frame.time - entry.time) <= 0.18 then
                    airborne = frame.airborne == true
                    if frame.dash then nearObservedDash = true end
                end
            end

            if entry.action ~= "DASH" or not nearObservedDash then
                table.insert(timeline, {
                    at = at,
                    action = entry.action,
                    slot = entry.moveSlot,
                    moveName = entry.moveName,
                    style = entry.style,
                    inputGuess = entry.inputGuess,
                    airborne = airborne,
                    direction = entry.action == "DASH" and "AdaptiveSide" or nil,
                })
                if entry.action == "DASH" then dashCount += 1 end
            end
        end
    end

    table.sort(timeline, function(a, b)
        if a.at == b.at then
            return a.action == "MOVE" and b.action ~= "MOVE"
        end
        return a.at < b.at
    end)

    while #timeline > 320 do
        table.remove(timeline, #timeline)
    end

    local shiftLockEstimate = "UNKNOWN"
    if shiftLockOnSamples + shiftLockOffSamples >= 5 then
        shiftLockEstimate = shiftLockOnSamples > shiftLockOffSamples and "LIKELY_ON" or "LIKELY_OFF"
    end

    return timeline, {
        movementSamples = movementSamples,
        dashCount = dashCount,
        jumpCount = jumpCount,
        shiftLockEstimate = shiftLockEstimate,
        shiftLockOnSamples = shiftLockOnSamples,
        shiftLockOffSamples = shiftLockOffSamples,
        cameraOrientation = "NOT_REPLICATED; BODY_FACING_PROXY_ONLY",
    }
end

state.getBestObservedSequence = function(target, excludedKey, minimumDamagePercent)
    local bestSequence
    local bestProfile
    local bestSequenceKey
    local bestScore = -math.huge
    local now = os.clock()
    local characterStyle = state.getLocalCharacterStyle()

    for profileKey, profile in pairs(state.behaviorProfiles) do
        if type(profile) == "table" then
            for sequenceIndex, sequence in ipairs(profile.sequences or {}) do
                local timeline = sequence.timeline
                if type(timeline) == "table" and #timeline >= 2 then
                    local firstAttackAt
                    for _, event in ipairs(timeline) do
                        if event.action == "M1" or event.action == "SKILL" then
                            firstAttackAt = tonumber(event.at)
                            break
                        end
                    end

                    if firstAttackAt then
                        local windowStart = math.max(0, firstAttackAt - 0.35)
                        local windowEnd = windowStart + 6.0
                        local selectedEvents = {}
                        local attackCount = 0
                        local movementCount = 0
                        local styleCompatible = true

                        for _, event in ipairs(timeline) do
                            local eventAt = tonumber(event.at)
                            if eventAt and eventAt >= windowStart and eventAt <= windowEnd then
                                local copiedEvent = table.clone(event)
                                copiedEvent.at = eventAt - windowStart
                                table.insert(selectedEvents, copiedEvent)

                                if event.action == "M1" or event.action == "SKILL" then
                                    attackCount += 1
                                elseif event.action == "MOVE" then
                                    movementCount += 1
                                end

                                if event.style and event.style ~= "SHARED" and characterStyle and event.style ~= characterStyle then
                                    styleCompatible = false
                                end

                                if event.action == "SKILL" then
                                    local slot = tonumber(event.slot)
                                    if not slot or slot < 1 or slot > 4 or not state.isCharacterSkillAllowed(slot, false) then
                                        copiedEvent.action = "M1"
                                        copiedEvent.slot = nil
                                        copiedEvent.cooldownFallback = true
                                    elseif now + copiedEvent.at + 0.15 < (tonumber(state.cooldowns[slot]) or 0) then
                                        copiedEvent.cooldownFallback = true
                                    end
                                end
                            end
                        end

                        local sequenceKey = tostring(profileKey) .. ":" .. tostring(sequence.recordedAt or sequenceIndex)
                        local sequenceDamagePercent = tonumber(sequence.damagePercent) or 0
                        local performance = type(sequence.performance) == "table" and sequence.performance or {}
                        local performanceAttempts = tonumber(performance.attempts) or 0
                        local performanceReward = performanceAttempts > 0
                            and (tonumber(performance.rewardTotal) or 0) / performanceAttempts or 0.5
                        local punishedRate = performanceAttempts > 0
                            and (tonumber(performance.punished) or 0) / performanceAttempts or 0
                        local blockedRate = performanceAttempts > 0
                            and (tonumber(performance.blocked) or 0) / performanceAttempts or 0
                        local dodgedRate = performanceAttempts > 0
                            and (tonumber(performance.dodged) or 0) / performanceAttempts or 0
                        local retaliatedRate = performanceAttempts > 0
                            and (tonumber(performance.retaliated) or 0) / performanceAttempts or 0
                        local confidence = performanceAttempts / (performanceAttempts + 3)
                        local sequenceRetired = (tonumber(sequence.retiredUntil) or 0) > os.time()

                        if sequenceKey ~= excludedKey and not sequenceRetired and attackCount >= 2
                            and #selectedEvents >= 2 and styleCompatible
                            and (not minimumDamagePercent or sequenceDamagePercent >= minimumDamagePercent) then
                            local score = sequenceDamagePercent
                                + math.min(0.20, attackCount * 0.02)
                                + math.min(0.05, movementCount * 0.0003)
                            if performanceAttempts > 0 then
                                score += (performanceReward - 0.5) * 0.58 * confidence
                                score -= (punishedRate * 0.34 + blockedRate * 0.12 + dodgedRate * 0.16 + retaliatedRate * 0.18) * confidence
                            end

                            local targetProfileKey = state.getTargetProfileKey(target)
                            local opponentResults = type(sequence.opponentResults) == "table" and sequence.opponentResults or {}
                            local opponentResult = targetProfileKey and opponentResults[targetProfileKey]
                            local opponentAttempts = tonumber(opponentResult and opponentResult.attempts) or 0
                            if opponentAttempts >= 2 then
                                local opponentConfidence = opponentAttempts / (opponentAttempts + 3)
                                local opponentReward = (tonumber(opponentResult.rewardTotal) or 0) / opponentAttempts
                                local opponentPunished = (tonumber(opponentResult.punished) or 0) / opponentAttempts
                                score += (opponentReward - performanceReward) * 0.34 * opponentConfidence
                                score -= opponentPunished * 0.22 * opponentConfidence
                            end

                            if performanceAttempts >= config.observedSequenceRetireAttempts
                                and performanceReward < 0.16 and punishedRate >= 0.45 then
                                sequence.retiredUntil = os.time() + config.observedSequenceRetireDuration
                                sequence.retireCount = (tonumber(sequence.retireCount) or 0) + 1
                                sequenceRetired = true
                            end

                            if not sequenceRetired and score > bestScore then
                                local selectedSequence = table.clone(sequence)
                                selectedSequence.timeline = selectedEvents
                                selectedSequence.duration = selectedEvents[#selectedEvents].at
                                bestScore = score
                                bestSequence = selectedSequence
                                bestProfile = profile
                                bestSequenceKey = sequenceKey
                            end
                        end
                    end
                end
            end
        end
    end

    return bestSequence, bestProfile, bestSequenceKey
end

local function getSaitamaCharacterValue(character)
    if not character then return false end

    local value = character:GetAttribute("Character")
    if type(value) == "string" then
        local normalized = string.lower(value)
        if normalized == "bald" or normalized == "saitama" then
            return true
        end
    end

    local characterValue = character:FindFirstChild("Character")
    if not characterValue then
        characterValue = character:WaitForChild("Character", 0.15)
    end

    return characterValue and characterValue:IsA("StringValue")
        and (string.lower(characterValue.Value) == "bald" or string.lower(characterValue.Value) == "saitama")
end

local function disconnectBehaviorObserver(player)
    local observer = state.behaviorObservers[player]
    if not observer then return end
    for _, connection in ipairs(observer.connections) do
        connection:Disconnect()
    end
    state.behaviorObservers[player] = nil
end

local function observeSaitamaPlayer(player)
    if player == localPlayer then return end
    local character = player.Character
    if not getSaitamaCharacterValue(character) then return end

    local existing = state.behaviorObservers[player]
    if existing and existing.character == character then return end
    if existing then disconnectBehaviorObserver(player) end

    local humanoid = state.getHumanoid(character)
    local root = state.getRoot(character)
    if not humanoid or not root then return end

    local observer = {
        character = character,
        humanoid = humanoid,
        root = root,
        connections = {},
        animations = {},
        movementFrames = {},
        lastAnimationAt = 0,
        lastSampleAt = os.clock(),
        lastSamplePosition = root.Position,
        lastObservedSpeed = 0,
        lastDashAt = {},
        lastDamageStamp = tonumber(character:GetAttribute("LastDamageDone")),
        lastDamageSignalAt = 0,
        lastDamageConfirmed = false,
        watchedOpponents = {},
        opponentProgress = {},
    }
    state.behaviorObservers[player] = observer

    local function updateObservedDamageSignal()
        local stamp = tonumber(character:GetAttribute("LastDamageDone"))
        if stamp and stamp ~= observer.lastDamageStamp then
            observer.lastDamageStamp = stamp
            observer.lastDamageSignalAt = os.clock()
            observer.lastDamageConfirmed = character:GetAttribute("DidDamage") == true
        elseif character:GetAttribute("DidDamage") == true and stamp then
            observer.lastDamageSignalAt = os.clock()
            observer.lastDamageConfirmed = true
        end
    end

    table.insert(observer.connections, character:GetAttributeChangedSignal("LastDamageDone"):Connect(updateObservedDamageSignal))
    table.insert(observer.connections, character:GetAttributeChangedSignal("DidDamage"):Connect(updateObservedDamageSignal))

    local animator = humanoid:FindFirstChildOfClass("Animator")
    if animator then
        table.insert(observer.connections, animator.AnimationPlayed:Connect(function(track)
            if not state.behaviorLearningActive then return end
            local animation = track and track.Animation
            local animationId = animation and animation.AnimationId
            if type(animationId) ~= "string" or animationId == "" then return end
            local now = os.clock()
            local numericAnimationId = string.match(animationId, "%d+")
            if numericAnimationId and state.ignoredAnimationIds[numericAnimationId] then return end
            local animationInfo = numericAnimationId and state.knownAnimationTimings[numericAnimationId]
            local replayAction
            local inputGuess
            if animationInfo and animationInfo.kind == "M1" then
                replayAction = "M1"
                inputGuess = "MouseButton1"
            elseif animationInfo and (animationInfo.kind == "ABILITY" or animationInfo.kind == "BARRAGE" or animationInfo.kind == "COUNTER") and animationInfo.moveSlot and animationInfo.phase ~= "FOLLOWUP" then
                replayAction = "SKILL"
                inputGuess = ( {"One", "Two", "Three", "Four"} )[animationInfo.moveSlot]
            elseif animationInfo and animationInfo.kind == "DODGE" then
                replayAction = "DASH"
                inputGuess = "Q plus direction"
            end
            observer.lastAnimationAt = now
            if replayAction then state.noteCombatActivity() end
            table.insert(observer.animations, {
                id = animationId,
                time = now,
                action = replayAction,
                inputGuess = inputGuess,
                kind = animationInfo and animationInfo.kind or "UNKNOWN",
                style = animationInfo and animationInfo.style or nil,
                moveName = animationInfo and animationInfo.moveName or nil,
                moveSlot = animationInfo and animationInfo.moveSlot or nil,
                phase = animationInfo and animationInfo.phase or nil,
                chainIndex = animationInfo and animationInfo.chainIndex or nil,
            })
            while #observer.animations > 100 do
                table.remove(observer.animations, 1)
            end
        end))
    end

    table.insert(observer.connections, RunService.Heartbeat:Connect(function()
        state.sampleObservedBehavior(player, observer)
    end))

    local function watchOpponent(opponent)
        if opponent == player or opponent == localPlayer or observer.watchedOpponents[opponent] then return end
        observer.watchedOpponents[opponent] = true

        local function bindOpponentCharacter(opponentCharacter)
            local opponentHumanoid = opponentCharacter:FindFirstChildOfClass("Humanoid")
                or opponentCharacter:WaitForChild("Humanoid", 3)
            if not opponentHumanoid then return end

            observer.opponentProgress[opponent] = nil
            observer.movementFrames[opponent] = {}
            local lastHealth = opponentHumanoid.Health
            table.insert(observer.connections, opponentHumanoid.HealthChanged:Connect(function(newHealth)
                if not state.behaviorLearningActive then
                    lastHealth = newHealth
                    return
                end

                local previousHealth = lastHealth
                lastHealth = newHealth
                if newHealth >= previousHealth or previousHealth <= 0 then return end
                state.noteCombatActivity()

                local function recordQualifiedDamage()
                    if not state.behaviorLearningActive then return end
                    local now = os.clock()
                    if not observer.lastDamageConfirmed or now - observer.lastDamageSignalAt > 0.85 then return end

                    local opponentRoot = state.getRoot(opponent.Character)
                    local saitamaRoot = state.getRoot(player.Character)
                    if not opponentRoot or not saitamaRoot then return end
                    if (opponentRoot.Position - saitamaRoot.Position).Magnitude > 45 then return end

                    local progress = observer.opponentProgress[opponent]
                    if progress and now - (progress.lastDamageAt or now) > 18 then
                        progress = nil
                    end
                    if not progress then
                        progress = {
                            startHealth = math.max(opponentHumanoid.MaxHealth, previousHealth, 1),
                            damage = 0,
                            startedAt = math.max(0, now - 1.6),
                            lastDamageAt = now,
                            saved = false,
                        }
                        observer.opponentProgress[opponent] = progress
                    end

                    progress.lastDamageAt = now
                    progress.damage += previousHealth - newHealth
                    local damagePercent = progress.damage / math.max(progress.startHealth, 1)
                if damagePercent < config.behaviorLearningMinimumDamagePercent or progress.saved then return end

                local profileKey = tostring(player.UserId)
                local profile = state.behaviorProfiles[profileKey] or {
                    playerName = player.Name,
                    userId = player.UserId,
                    qualifiedFights = 0,
                    totalQualifiedDamagePercent = 0,
                    animationCounts = {},
                    animationKindCounts = {},
                    animationStyleCounts = {},
                    moveCounts = {},
                    sequences = {},
                    averageAnimationGap = 0.18,
                    averageSequenceLength = 0,
                    animationIntervals = 0,
                    movementSamples = 0,
                    observedDashes = 0,
                    observedJumps = 0,
                    shiftLockLikelyOnSamples = 0,
                    shiftLockLikelyOffSamples = 0,
                }
                local timeline, movementSummary = state.buildObservedSequenceTimeline(observer, opponent, progress.startedAt, now)
                local sequence = {}
                local moveDetails = {}
                local previousAnimationTime
                local totalGap = 0
                local gapCount = 0
                for _, entry in ipairs(observer.animations) do
                    if entry.time >= progress.startedAt then
                        table.insert(sequence, entry.id)
                        profile.animationCounts[entry.id] = (tonumber(profile.animationCounts[entry.id]) or 0) + 1
                        profile.animationKindCounts = type(profile.animationKindCounts) == "table" and profile.animationKindCounts or {}
                        profile.animationStyleCounts = type(profile.animationStyleCounts) == "table" and profile.animationStyleCounts or {}
                        local animationKind = tostring(entry.kind or "UNKNOWN")
                        profile.animationKindCounts[animationKind] = (tonumber(profile.animationKindCounts[animationKind]) or 0) + 1
                        if entry.style then
                            profile.animationStyleCounts[entry.style] = (tonumber(profile.animationStyleCounts[entry.style]) or 0) + 1
                        end
                        if entry.moveName then
                            profile.moveCounts = type(profile.moveCounts) == "table" and profile.moveCounts or {}
                            profile.moveCounts[entry.moveName] = (tonumber(profile.moveCounts[entry.moveName]) or 0) + 1
                        end
                        table.insert(moveDetails, {
                            id = entry.id,
                            kind = entry.kind,
                            style = entry.style,
                            moveName = entry.moveName,
                            moveSlot = entry.moveSlot,
                            phase = entry.phase,
                            chainIndex = entry.chainIndex,
                        })
                        if previousAnimationTime then
                            local gap = entry.time - previousAnimationTime
                            if gap >= 0.04 and gap <= 1.2 then
                                totalGap += gap
                                gapCount += 1
                            end
                        end
                        previousAnimationTime = entry.time
                    end
                end

                if gapCount > 0 then
                    local measuredGap = totalGap / gapCount
                    local samples = tonumber(profile.animationIntervals) or 0
                    local oldGap = tonumber(profile.averageAnimationGap) or measuredGap
                    profile.averageAnimationGap = (oldGap * samples + measuredGap * gapCount) / (samples + gapCount)
                    profile.animationIntervals = samples + gapCount
                end

                profile.sequences = type(profile.sequences) == "table" and profile.sequences or {}
                profile.qualifiedFights = (tonumber(profile.qualifiedFights) or 0) + 1
                profile.totalQualifiedDamagePercent = (tonumber(profile.totalQualifiedDamagePercent) or 0) + damagePercent
                profile.movementSamples = (tonumber(profile.movementSamples) or 0) + movementSummary.movementSamples
                profile.observedDashes = (tonumber(profile.observedDashes) or 0) + movementSummary.dashCount
                profile.observedJumps = (tonumber(profile.observedJumps) or 0) + movementSummary.jumpCount
                profile.shiftLockLikelyOnSamples = (tonumber(profile.shiftLockLikelyOnSamples) or 0) + movementSummary.shiftLockOnSamples
                profile.shiftLockLikelyOffSamples = (tonumber(profile.shiftLockLikelyOffSamples) or 0) + movementSummary.shiftLockOffSamples
                local oldLength = tonumber(profile.averageSequenceLength) or 0
                profile.averageSequenceLength = oldLength + (#sequence - oldLength) / profile.qualifiedFights
                table.insert(profile.sequences, {
                    opponent = opponent.Name,
                    damagePercent = damagePercent,
                    animations = sequence,
                    moveDetails = moveDetails,
                    timeline = timeline,
                    movementSummary = movementSummary,
                    recordedAt = os.time(),
                })
                while #profile.sequences > 30 do
                    table.remove(profile.sequences, 1)
                end

                    state.behaviorProfiles[profileKey] = profile
                    progress.saved = true
                    saveBehaviorProfiles()
                    state.lastObservedTempoScanAt = 0
                    state.getObservedTempoScale()
                    state.behaviorLearningStatus = string.format("SAVED %s %.0f%%", player.Name, damagePercent * 100)
                    state.log(string.format("SAITAMA BEHAVIOR QUALIFIED | %s | damage=%.1f%% | opponent=%s | animations=%d | movement=%d | dashes=%d", player.Name, damagePercent * 100, opponent.Name, #sequence, movementSummary.movementSamples, movementSummary.dashCount))
                end

                task.delay(0.08, recordQualifiedDamage)
            end))
        end

        table.insert(observer.connections, opponent.CharacterAdded:Connect(bindOpponentCharacter))
        if opponent.Character then bindOpponentCharacter(opponent.Character) end
    end

    for _, opponent in ipairs(Players:GetPlayers()) do
        watchOpponent(opponent)
    end
    table.insert(observer.connections, Players.PlayerAdded:Connect(watchOpponent))
end

local function toggleBehaviorLearning()
    state.behaviorLearningActive = not state.behaviorLearningActive
    state.behaviorScanToken += 1
    local token = state.behaviorScanToken

    if not state.behaviorLearningActive then
        if state.behaviorAnchorConnection then
            state.behaviorAnchorConnection:Disconnect()
            state.behaviorAnchorConnection = nil
        end
        for player in pairs(state.behaviorObservers) do
            disconnectBehaviorObserver(player)
        end
        state.behaviorLearningStatus = "OFF"
        if state.behaviorButton then state.behaviorButton.Text = "LEARN OFF" end
        state.log("SAITAMA BEHAVIOR LEARNING DISABLED")
        return false
    end

    cancelAutomation()
    stopAutoRun(true)
    releaseInjected()

    local function keepObserverAtPoint()
        if not state.behaviorLearningActive or state.destroyed then return end
        local root = state.getRoot(localPlayer.Character)
        if not root then return end
        local rotation = root.CFrame - root.Position
        root.CFrame = CFrame.new(state.behaviorAnchorPosition) * rotation
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        local humanoid = state.getHumanoid(localPlayer.Character)
        if humanoid then humanoid:Move(Vector3.zero, false) end
    end

    keepObserverAtPoint()
    if state.behaviorAnchorConnection then
        state.behaviorAnchorConnection:Disconnect()
    end
    state.behaviorAnchorConnection = RunService.Heartbeat:Connect(keepObserverAtPoint)

    state.behaviorLearningStatus = "SCANNING"
    if state.behaviorButton then state.behaviorButton.Text = "LEARNING ON" end
    state.log("SAITAMA BEHAVIOR LEARNING ENABLED | teleporting to observation point")

    task.spawn(function()
        while state.behaviorLearningActive and state.behaviorScanToken == token and not state.destroyed do
            keepObserverAtPoint()
            for _, player in ipairs(Players:GetPlayers()) do
                if getSaitamaCharacterValue(player.Character) then
                    observeSaitamaPlayer(player)
                elseif state.behaviorObservers[player] then
                    disconnectBehaviorObserver(player)
                end
            end
            for player in pairs(state.behaviorObservers) do
                if not player.Parent then disconnectBehaviorObserver(player) end
            end
            if state.behaviorLearningStatus == "SCANNING" then
                local count = 0
                for _ in pairs(state.behaviorObservers) do count += 1 end
                state.behaviorLearningStatus = count > 0 and ("OBSERVING " .. count) or "NO SAITAMA FOUND"
            end
            task.wait(0.75)
        end
    end)
    return true
end

local function createFeedbackUI()
    local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui") or localPlayer:WaitForChild("PlayerGui")
    local oldGui = playerGui:FindFirstChild("SaitamaCombatHUD")
        or playerGui:FindFirstChild("SaitamaAIv27Feedback")
        or playerGui:FindFirstChild("SaitamaAIv26Feedback")
        or playerGui:FindFirstChild("SaitamaAIv25Feedback")

    if oldGui then oldGui:Destroy() end

    local palette = {
        background = Color3.fromRGB(17, 18, 19),
        header = Color3.fromRGB(23, 24, 25),
        surface = Color3.fromRGB(27, 29, 30),
        surfaceRaised = Color3.fromRGB(37, 39, 40),
        line = Color3.fromRGB(58, 60, 61),
        text = Color3.fromRGB(239, 235, 226),
        muted = Color3.fromRGB(150, 150, 144),
        accent = Color3.fromRGB(190, 105, 82),
        accentSoft = Color3.fromRGB(57, 38, 34),
        green = Color3.fromRGB(34, 47, 39),
        amber = Color3.fromRGB(58, 43, 35),
        greenText = Color3.fromRGB(190, 218, 192),
    }
    state.uiPalette = palette
    state.uiTabButtons = {}
    state.uiTabIndicators = {}
    state.uiPages = {}

    local gui = Instance.new("ScreenGui")
    gui.Name = "SaitamaCombatHUD"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 20
    gui.Parent = playerGui
    state.gui = gui

    local frame = Instance.new("Frame")
    frame.Name = "CombatPanel"
    frame.Size = UDim2.new(0, 390, 0, 490)
    frame.AnchorPoint = Vector2.new(1, 1)
    frame.Position = UDim2.new(1, -18, 1, -18)
    frame.BackgroundColor3 = palette.background
    frame.BorderSizePixel = 0
    frame.Parent = gui
    state.guiPanel = frame

    local panelCorner = Instance.new("UICorner")
    panelCorner.CornerRadius = UDim.new(0, 5)
    panelCorner.Parent = frame

    local outline = Instance.new("UIStroke")
    outline.Color = palette.line
    outline.Transparency = 0.30
    outline.Thickness = 1
    outline.Parent = frame

    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 56)
    header.BackgroundColor3 = palette.header
    header.BorderSizePixel = 0
    header.Parent = frame
    local headerCorner = Instance.new("UICorner")
    headerCorner.CornerRadius = UDim.new(0, 5)
    headerCorner.Parent = header

    local headerRule = Instance.new("Frame")
    headerRule.Size = UDim2.new(1, -24, 0, 1)
    headerRule.Position = UDim2.new(0, 12, 1, -1)
    headerRule.BackgroundColor3 = palette.line
    headerRule.BackgroundTransparency = 0.35
    headerRule.BorderSizePixel = 0
    headerRule.Parent = header

    local headerAccent = Instance.new("Frame")
    headerAccent.Size = UDim2.new(0, 3, 0, 31)
    headerAccent.Position = UDim2.new(0, 12, 0, 12)
    headerAccent.BackgroundColor3 = palette.accent
    headerAccent.BorderSizePixel = 0
    headerAccent.Parent = header

    local dragHandle = Instance.new("Frame")
    dragHandle.Name = "DragHandle"
    dragHandle.Size = UDim2.new(1, -118, 1, 0)
    dragHandle.BackgroundTransparency = 1
    dragHandle.Active = true
    dragHandle.Parent = header

    createHudLabel(dragHandle, "Title", UDim2.new(1, -18, 0, 22), UDim2.new(0, 23, 0, 6), "Saitama", palette.text, 16, Enum.Font.GothamBold)
    createHudLabel(dragHandle, "Version", UDim2.new(1, -18, 0, 13), UDim2.new(0, 24, 0, 30), "COMBAT HUD  /  29.11.19", palette.muted, 8, Enum.Font.RobotoMono)

    local status = Instance.new("TextButton")
    status.Name = "Status"
    status.Size = UDim2.new(0, 69, 0, 25)
    status.Position = UDim2.new(1, -105, 0, 15)
    status.BackgroundColor3 = palette.green
    status.BorderSizePixel = 0
    status.Text = "ACTIVE"
    status.TextColor3 = palette.greenText
    status.TextSize = 9
    status.Font = Enum.Font.GothamBold
    status.AutoButtonColor = true
    status.Parent = header
    local statusCorner = Instance.new("UICorner")
    statusCorner.CornerRadius = UDim.new(0, 4)
    statusCorner.Parent = status

    local statusIndicator = Instance.new("Frame")
    statusIndicator.Size = UDim2.new(0, 5, 0, 5)
    statusIndicator.Position = UDim2.new(0, 8, 0.5, -2)
    statusIndicator.BackgroundColor3 = palette.greenText
    statusIndicator.BorderSizePixel = 0
    statusIndicator.Parent = status
    local statusIndicatorCorner = Instance.new("UICorner")
    statusIndicatorCorner.CornerRadius = UDim.new(1, 0)
    statusIndicatorCorner.Parent = statusIndicator
    state.statusIndicator = statusIndicator
    state.statusLabel = status

    local minimizeButton = Instance.new("TextButton")
    minimizeButton.Name = "Minimize"
    minimizeButton.Size = UDim2.new(0, 25, 0, 25)
    minimizeButton.Position = UDim2.new(1, -29, 0, 15)
    minimizeButton.BackgroundColor3 = palette.surfaceRaised
    minimizeButton.BorderSizePixel = 0
    minimizeButton.Text = "−"
    minimizeButton.TextColor3 = palette.text
    minimizeButton.TextSize = 15
    minimizeButton.Font = Enum.Font.GothamMedium
    minimizeButton.AutoButtonColor = true
    minimizeButton.Parent = header
    local minimizeCorner = Instance.new("UICorner")
    minimizeCorner.CornerRadius = UDim.new(0, 4)
    minimizeCorner.Parent = minimizeButton

    local body = Instance.new("Frame")
    body.Name = "Content"
    body.Size = UDim2.new(1, -24, 1, -68)
    body.Position = UDim2.new(0, 12, 0, 64)
    body.BackgroundTransparency = 1
    body.Parent = frame
    state.guiBody = body
    state.guiExpanded = true

    local targetBand = Instance.new("Frame")
    targetBand.Name = "Target"
    targetBand.Size = UDim2.new(1, 0, 0, 48)
    targetBand.BackgroundColor3 = palette.surface
    targetBand.BorderSizePixel = 0
    targetBand.Parent = body
    local targetCorner = Instance.new("UICorner")
    targetCorner.CornerRadius = UDim.new(0, 4)
    targetCorner.Parent = targetBand
    createHudLabel(targetBand, "TargetCaption", UDim2.new(1, -20, 0, 11), UDim2.new(0, 11, 0, 5), "TARGET", palette.accent, 8, Enum.Font.GothamBold)
    state.targetLabel = createHudLabel(targetBand, "TargetInfo", UDim2.new(1, -22, 0, 20), UDim2.new(0, 11, 0, 18), "No target", palette.text, 10, Enum.Font.GothamMedium)

    local healthTrack = Instance.new("Frame")
    healthTrack.Name = "HealthTrack"
    healthTrack.Size = UDim2.new(1, -22, 0, 2)
    healthTrack.Position = UDim2.new(0, 11, 1, -5)
    healthTrack.BackgroundColor3 = palette.line
    healthTrack.BorderSizePixel = 0
    healthTrack.Parent = targetBand
    state.targetHealthBar = Instance.new("Frame")
    state.targetHealthBar.Name = "Health"
    state.targetHealthBar.Size = UDim2.new(0, 0, 1, 0)
    state.targetHealthBar.BackgroundColor3 = palette.accent
    state.targetHealthBar.BorderSizePixel = 0
    state.targetHealthBar.Parent = healthTrack

    local decisionBand = Instance.new("Frame")
    decisionBand.Name = "Decision"
    decisionBand.Size = UDim2.new(1, 0, 0, 61)
    decisionBand.Position = UDim2.new(0, 0, 0, 55)
    decisionBand.BackgroundColor3 = palette.surface
    decisionBand.BorderSizePixel = 0
    decisionBand.Parent = body
    local decisionCorner = Instance.new("UICorner")
    decisionCorner.CornerRadius = UDim.new(0, 4)
    decisionCorner.Parent = decisionBand

    local decisionMark = Instance.new("Frame")
    decisionMark.Size = UDim2.new(0, 2, 1, -16)
    decisionMark.Position = UDim2.new(0, 0, 0, 8)
    decisionMark.BackgroundColor3 = palette.accent
    decisionMark.BorderSizePixel = 0
    decisionMark.Parent = decisionBand
    createHudLabel(decisionBand, "DecisionCaption", UDim2.new(1, -20, 0, 10), UDim2.new(0, 11, 0, 6), "CURRENT READ", palette.muted, 8, Enum.Font.GothamBold)
    state.decisionLabel = createHudLabel(decisionBand, "DecisionInfo", UDim2.new(1, -22, 0, 34), UDim2.new(0, 11, 0, 21), "Waiting for target", palette.text, 10, Enum.Font.Gotham, Enum.TextXAlignment.Left, Enum.TextYAlignment.Top)
    state.decisionLabel.TextWrapped = true

    state.feedbackLabel = createHudLabel(body, "LastAction", UDim2.new(1, 0, 0, 13), UDim2.new(0, 0, 0, 121), "Ready  /  Guard ready", palette.muted, 8, Enum.Font.Gotham)

    local function createMetricCard(name, label, x)
        local card = Instance.new("Frame")
        card.Name = name
        card.Size = UDim2.new(0, 116, 0, 32)
        card.Position = UDim2.new(0, x, 0, 142)
        card.BackgroundColor3 = palette.surface
        card.BorderSizePixel = 0
        card.Parent = body
        local cardCorner = Instance.new("UICorner")
        cardCorner.CornerRadius = UDim.new(0, 4)
        cardCorner.Parent = card
        local cardStroke = Instance.new("UIStroke")
        cardStroke.Color = palette.line
        cardStroke.Transparency = 0.55
        cardStroke.Thickness = 1
        cardStroke.Parent = card
        createHudLabel(card, "Label", UDim2.new(1, -14, 0, 9), UDim2.new(0, 7, 0, 3), label, palette.muted, 7, Enum.Font.GothamBold)
        local value = createHudLabel(card, "Value", UDim2.new(1, -14, 0, 15), UDim2.new(0, 7, 0, 14), "--", palette.text, 11, Enum.Font.RobotoMono)
        return value
    end

    state.metricThreatValue = createMetricCard("ThreatMetric", "THREAT", 0)
    state.metricPlayerValue = createMetricCard("PlayerMetric", "PVP HIT RATE", 125)
    state.metricLabValue = createMetricCard("LabMetric", "LAB RUNS", 250)

    local divider = Instance.new("Frame")
    divider.Size = UDim2.new(1, 0, 0, 1)
    divider.Position = UDim2.new(0, 0, 0, 181)
    divider.BackgroundColor3 = palette.line
    divider.BackgroundTransparency = 0.3
    divider.BorderSizePixel = 0
    divider.Parent = body

    local tabs = Instance.new("Frame")
    tabs.Name = "Tabs"
    tabs.Size = UDim2.new(1, 0, 0, 29)
    tabs.Position = UDim2.new(0, 0, 0, 190)
    tabs.BackgroundTransparency = 1
    tabs.Parent = body

    local function makeTab(name, index)
        local button = Instance.new("TextButton")
        button.Name = name .. "Tab"
        button.Size = UDim2.new(0, 112, 1, 0)
        button.Position = UDim2.new(0, (index - 1) * 118, 0, 0)
        button.BackgroundColor3 = palette.surface
        button.BackgroundTransparency = 1
        button.BorderSizePixel = 0
        button.Text = name == "COMBAT" and "Combat" or name == "TRAINING" and "Learning" or "Settings"
        button.TextColor3 = palette.muted
        button.TextSize = 10
        button.Font = Enum.Font.GothamMedium
        button.AutoButtonColor = false
        button.Parent = tabs
        local indicator = Instance.new("Frame")
        indicator.Name = "SelectedRule"
        indicator.Size = UDim2.new(1, -24, 0, 2)
        indicator.Position = UDim2.new(0, 12, 1, -2)
        indicator.BackgroundColor3 = palette.accent
        indicator.BorderSizePixel = 0
        indicator.Visible = false
        indicator.Parent = button
        state.uiTabIndicators[name] = indicator
        state.uiTabButtons[name] = button
        return button
    end

    local combatTab = makeTab("COMBAT", 1)
    local trainingTab = makeTab("TRAINING", 2)
    local settingsTab = makeTab("SETTINGS", 3)

    local pageHost = Instance.new("Frame")
    pageHost.Name = "Pages"
    pageHost.Size = UDim2.new(1, 0, 1, -226)
    pageHost.Position = UDim2.new(0, 0, 0, 226)
    pageHost.BackgroundTransparency = 1
    pageHost.Parent = body

    local function makePage(name)
        local page = Instance.new("Frame")
        page.Name = name .. "Page"
        page.Size = UDim2.new(1, 0, 1, 0)
        page.BackgroundTransparency = 1
        page.Visible = false
        page.Parent = pageHost
        state.uiPages[name] = page
        return page
    end

    local function makePageButton(parent, text, x, y, width, callback)
        local button = createFeedbackButton(parent, text, palette.surfaceRaised, UDim2.new(0, x, 0, y), callback, UDim2.new(0, width, 0, 36))
        button.Name = text:gsub("[^%w]", "") .. "Button"
        button.TextSize = 10
        button.Font = Enum.Font.GothamMedium
        button.TextColor3 = palette.text
        button.TextXAlignment = Enum.TextXAlignment.Left
        local padding = Instance.new("UIPadding")
        padding.PaddingLeft = UDim.new(0, 10)
        padding.PaddingRight = UDim.new(0, 8)
        padding.Parent = button
        local corner = button:FindFirstChildOfClass("UICorner")
        if corner then corner.CornerRadius = UDim.new(0, 4) end
        local buttonStroke = button:FindFirstChildOfClass("UIStroke")
        if buttonStroke then
            buttonStroke.Color = palette.line
            buttonStroke.Transparency = 0.86
        end
        return button
    end

    local columnWidth = 174
    local rightColumn = 184
    local combatPage = makePage("COMBAT")
    createHudLabel(combatPage, "CombatSection", UDim2.new(1, 0, 0, 13), UDim2.new(0, 0, 0, 0), "Combat", palette.muted, 8, Enum.Font.GothamMedium)

    state.sideDashButton = makePageButton(combatPage, "Side dash  /  On", 0, 18, columnWidth, function()
        config.allowSideDashes = not config.allowSideDashes
        state.log(config.allowSideDashes and "SIDE DASHES ENABLED" or "SIDE DASHES DISABLED")
        saveLearnedCombos()
        state.lastUIUpdate = 0
        updateFeedbackUI()
    end)

    state.autoBlockButton = makePageButton(combatPage, "Auto block  /  On", rightColumn, 18, columnWidth, function()
        config.autoBlock = not config.autoBlock
        if not config.autoBlock then releaseBlock("manual UI toggle") end
        state.log(config.autoBlock and "AUTO BLOCK ENABLED" or "AUTO BLOCK DISABLED")
        saveLearnedCombos()
        state.lastUIUpdate = 0
        updateFeedbackUI()
    end)

    local personalities = {"COMPETITIVE", "AUTO", "ADAPTIVE", "AGGRESSIVE", "TACTICAL", "PUNISHER"}
    state.personalityButton = makePageButton(combatPage, "Style  /  Auto", 0, 61, columnWidth, function()
        local currentIndex = table.find(personalities, config.personalityMode) or 1
        config.personalityMode = personalities[currentIndex % #personalities + 1]
        if config.personalityMode ~= "AUTO" then
            config.combatPersonality = config.personalityMode
        else
            state.personalitySwitchAt = 0
        end
        state.log("PERSONALITY MODE | " .. config.personalityMode)
        saveLearnedCombos()
        state.lastUIUpdate = 0
        updateFeedbackUI()
    end)

    local aggressionLevels = {0.45, 0.65, 0.80, 0.99}
    state.aggressionButton = makePageButton(combatPage, "Aggression  /  80%", rightColumn, 61, columnWidth, function()
        local currentIndex = 1
        for index, value in ipairs(aggressionLevels) do
            if math.abs(config.aggressionLevel - value) < 0.025 then
                currentIndex = index
                break
            end
        end
        config.aggressionLevel = aggressionLevels[currentIndex % #aggressionLevels + 1]
        state.log(string.format("AGGRESSION | %.0f%%", config.aggressionLevel * 100))
        saveLearnedCombos()
        state.lastUIUpdate = 0
        updateFeedbackUI()
    end)

    createHudLabel(combatPage, "FeedbackSection", UDim2.new(1, 0, 0, 13), UDim2.new(0, 0, 0, 108), "Rate the last decision", palette.muted, 8, Enum.Font.GothamMedium)
    makePageButton(combatPage, "Worked", 0, 126, columnWidth, function() applyFeedback(true) end)
    makePageButton(combatPage, "Missed", rightColumn, 126, columnWidth, function() applyFeedback(false) end)
    createHudLabel(combatPage, "CombatHint", UDim2.new(1, 0, 0, 15), UDim2.new(0, 0, 0, 171), "RightShift hides the HUD  /  M toggles combat", palette.muted, 8, Enum.Font.Gotham)

    local trainingPage = makePage("TRAINING")
    createHudLabel(trainingPage, "TrainingSection", UDim2.new(1, 0, 0, 13), UDim2.new(0, 0, 0, 0), "Training sources", palette.muted, 8, Enum.Font.GothamMedium)
    state.labButton = makePageButton(trainingPage, "Combo Lab  /  Off", 0, 18, columnWidth, function()
        local api = environment.SaitamaAIv29
        if api and type(api.ToggleComboLab) == "function" then api.ToggleComboLab() end
        state.lastUIUpdate = 0
        updateFeedbackUI()
    end)
    state.behaviorButton = makePageButton(trainingPage, "Player data  /  Off", rightColumn, 18, columnWidth, function()
        toggleBehaviorLearning()
    end)
    state.observedReplayButton = makePageButton(trainingPage, "Replay learned combo", 0, 61, columnWidth, function()
        if state.observedPlayback.playing then
            state.stopObservedBehaviorPlayback()
        else
            state.playObservedBehaviorCombo()
        end
        state.lastUIUpdate = 0
        updateFeedbackUI()
    end)
    state.observedAutoButton = makePageButton(trainingPage, "Auto learned combos  ·  ON", rightColumn, 61, columnWidth, function()
        state.observedAutoUse = not state.observedAutoUse
        state.log(state.observedAutoUse and "AUTO OBSERVED COMBOS ENABLED" or "AUTO OBSERVED COMBOS DISABLED")
        state.lastUIUpdate = 0
        updateFeedbackUI()
    end)

    local leaderboardLabel = createHudLabel(trainingPage, "BestCombos", UDim2.new(1, 0, 0, 27), UDim2.new(0, 0, 0, 104), "No tested combos yet", palette.accent, 9, Enum.Font.GothamMedium, Enum.TextXAlignment.Left, Enum.TextYAlignment.Top)
    leaderboardLabel.TextWrapped = true
    state.leaderboardLabel = leaderboardLabel

    local debugLabel = createHudLabel(trainingPage, "TrainingInfo", UDim2.new(1, 0, 0, 70), UDim2.new(0, 0, 0, 137), "No training data yet", palette.text, 8, Enum.Font.RobotoMono, Enum.TextXAlignment.Left, Enum.TextYAlignment.Top)
    debugLabel.TextWrapped = true
    state.debugLabel = debugLabel
    createHudLabel(trainingPage, "TrainingNote", UDim2.new(1, 0, 0, 14), UDim2.new(0, 0, 0, 210), "Remote camera/shiftlock is inferred from body facing", palette.muted, 8, Enum.Font.Gotham)

    local settingsPage = makePage("SETTINGS")
    createHudLabel(settingsPage, "SettingsSection", UDim2.new(1, 0, 0, 13), UDim2.new(0, 0, 0, 0), "Connections and controls", palette.muted, 8, Enum.Font.GothamMedium)
    state.githubSyncButton = makePageButton(settingsPage, "GitHub settings", 0, 18, columnWidth, function()
        if state.openGitHubSettings then state.openGitHubSettings() end
    end)
    state.webhookButton = makePageButton(settingsPage, "Discord settings", rightColumn, 18, columnWidth, function()
        if state.openWebhookSettings then state.openWebhookSettings() end
    end)
    state.autoRunButton = makePageButton(settingsPage, "Auto run  /  Off", 0, 61, columnWidth, function()
        config.autoRun = not config.autoRun
        if config.autoRun then startAutoRun() else stopAutoRun(true) end
        state.log(config.autoRun and "AUTO RUN ENABLED" or "AUTO RUN DISABLED")
        saveLearnedCombos()
        state.lastUIUpdate = 0
        updateFeedbackUI()
    end)
    createHudLabel(settingsPage, "KeybindInfo", UDim2.new(1, 0, 0, 75), UDim2.new(0, 0, 0, 116), "M      Combat on / off\nR       Record combo\nY       Camera lock\nL       Combo Lab\nO      Unload", palette.muted, 9, Enum.Font.RobotoMono, Enum.TextXAlignment.Left, Enum.TextYAlignment.Top)

    local function setPage(name)
        state.currentUiPage = name
        for pageName, page in pairs(state.uiPages) do
            page.Visible = pageName == name
        end
        for tabName, button in pairs(state.uiTabButtons) do
            local selected = tabName == name
            button.TextColor3 = selected and palette.text or palette.muted
            button.BackgroundTransparency = selected and 0 or 1
            local indicator = state.uiTabIndicators[tabName]
            if indicator then indicator.Visible = selected end
        end
    end

    table.insert(state.guiConnections, combatTab.Activated:Connect(function() setPage("COMBAT") end))
    table.insert(state.guiConnections, trainingTab.Activated:Connect(function() setPage("TRAINING") end))
    table.insert(state.guiConnections, settingsTab.Activated:Connect(function() setPage("SETTINGS") end))

    table.insert(state.guiConnections, status.Activated:Connect(function()
        state.enabled = not state.enabled
        if not state.enabled then
            cancelAutomation()
            stopAutoRun(true)
        end
        state.log(state.enabled and "AI ENABLED" or "AI DISABLED")
        state.lastUIUpdate = 0
        updateFeedbackUI()
    end))

    local dragging = false
    local dragInput
    local dragStart
    local startPosition

    table.insert(state.guiConnections, dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
        dragging = true
        dragStart = input.Position
        startPosition = frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end))

    table.insert(state.guiConnections, dragHandle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end))

    table.insert(state.guiConnections, UserInputService.InputChanged:Connect(function(input)
        if not dragging or input ~= dragInput then return end
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end))

    table.insert(state.guiConnections, minimizeButton.Activated:Connect(function()
        state.guiExpanded = not state.guiExpanded
        body.Visible = state.guiExpanded
        frame.Size = state.guiExpanded and UDim2.new(0, 390, 0, 490) or UDim2.new(0, 390, 0, 56)
        minimizeButton.Text = state.guiExpanded and "−" or "+"
    end))

    setPage("COMBAT")
    updateFeedbackUI()
end

state.base64Encode = function(data)
    local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local output = {}
    for index = 1, #data, 3 do
        local first = string.byte(data, index) or 0
        local second = string.byte(data, index + 1)
        local third = string.byte(data, index + 2)
        local value = first * 65536 + (second or 0) * 256 + (third or 0)
        local a = math.floor(value / 262144) % 64 + 1
        local b = math.floor(value / 4096) % 64 + 1
        local c = math.floor(value / 64) % 64 + 1
        local d = value % 64 + 1
        output[#output + 1] = string.sub(alphabet, a, a)
        output[#output + 1] = string.sub(alphabet, b, b)
        output[#output + 1] = second and string.sub(alphabet, c, c) or "="
        output[#output + 1] = third and string.sub(alphabet, d, d) or "="
    end
    return table.concat(output)
end

state.base64Decode = function(data)
    local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local lookup = {}
    for index = 1, #alphabet do
        lookup[string.sub(alphabet, index, index)] = index - 1
    end
    data = tostring(data or ""):gsub("[^%w%+/%=]", "")
    local output = {}
    for index = 1, #data, 4 do
        local a = lookup[string.sub(data, index, index)] or 0
        local b = lookup[string.sub(data, index + 1, index + 1)] or 0
        local cChar = string.sub(data, index + 2, index + 2)
        local dChar = string.sub(data, index + 3, index + 3)
        local c = lookup[cChar] or 0
        local d = lookup[dChar] or 0
        local value = a * 262144 + b * 4096 + c * 64 + d
        output[#output + 1] = string.char(math.floor(value / 65536) % 256)
        if cChar ~= "=" and cChar ~= "" then
            output[#output + 1] = string.char(math.floor(value / 256) % 256)
        end
        if dChar ~= "=" and dChar ~= "" then
            output[#output + 1] = string.char(value % 256)
        end
    end
    return table.concat(output)
end

state.githubRequest = function(method, path, body)
    if type(state.githubToken) ~= "string" or state.githubToken == "" then
        return nil, 0, "GitHub token is not configured"
    end
    local requestFunction, requestName = getRequestFunction()
    if not requestFunction then
        return nil, 0, "Executor does not expose request/http_request"
    end

    local headers = {
        ["Authorization"] = "Bearer " .. state.githubToken,
        ["Accept"] = "application/vnd.github+json",
        ["X-GitHub-Api-Version"] = "2022-11-28",
        ["User-Agent"] = "SaitamaAI-Combat-Learning",
    }
    if body then headers["Content-Type"] = "application/json" end

    local requestOptions = {
        Url = "https://api.github.com" .. path,
        Method = method,
        Headers = headers,
    }
    if body then requestOptions.Body = HttpService:JSONEncode(body) end

    local requestOk, response = pcall(requestFunction, requestOptions)
    if not requestOk or type(response) ~= "table" then
        return nil, 0, tostring(response or requestName .. " failed")
    end

    local statusCode = tonumber(response.StatusCode or response.Status or response.status_code) or 0
    local responseBody = response.Body or response.body or ""
    local responseHeaders = response.Headers or response.headers or {}
    local acceptedPermissions
    if type(responseHeaders) == "table" then
        for key, value in pairs(responseHeaders) do
            if tostring(key):lower() == "x-accepted-github-permissions" then
                acceptedPermissions = tostring(value)
                break
            end
        end
    end
    local decoded
    if type(responseBody) == "string" and responseBody ~= "" then
        local decodeOk, result = pcall(function() return HttpService:JSONDecode(responseBody) end)
        if decodeOk then decoded = result end
    end

    if statusCode < 200 or statusCode >= 300 then
        local message = type(decoded) == "table" and tostring(decoded.message or decoded.error or "GitHub request failed") or "GitHub request failed"
        if acceptedPermissions and acceptedPermissions ~= "" then
            message ..= " | required GitHub permission: " .. acceptedPermissions
        end
        return decoded, statusCode, message .. " (HTTP " .. tostring(statusCode) .. ")"
    end
    return decoded, statusCode, nil
end

state.isGitHubPermissionError = function(message)
    message = tostring(message or ""):lower()
    return string.find(message, "resource not accessible by personal access token", 1, true) ~= nil
        or (string.find(message, "http 403", 1, true) ~= nil and string.find(message, "permission", 1, true) ~= nil)
end

state.githubPermissionHelp = function(message, operation)
    local lowerMessage = tostring(message or ""):lower()
    if string.find(lowerMessage, "contents=read", 1, true) then
        return "GitHub denied CONTENTS READ. Create a new fine-grained token for ONLY fischisreal/Simple-Luau and set Repository permissions > Contents to Read and write. Then paste the new token and press SAVE TOKEN."
    end
    if string.find(lowerMessage, "contents=write", 1, true) then
        return "GitHub denied CONTENTS WRITE. Create a new fine-grained token for ONLY fischisreal/Simple-Luau and set Repository permissions > Contents to Read and write. Then paste the new token and press SAVE TOKEN."
    end
    if operation == "read" then
        return "The token can see repository metadata but cannot read repository files. Its fine-grained permissions must include Repository contents: Read and write for fischisreal/Simple-Luau. Create a replacement token and press SAVE TOKEN."
    end
    if operation == "write" then
        return "The token can read repository files but GitHub denied the write. Its fine-grained permissions must include Repository contents: Read and write for fischisreal/Simple-Luau. Create a replacement token and press SAVE TOKEN."
    end
    return "The token lacks permission to read or write repository contents. Create a fine-grained token for ONLY fischisreal/Simple-Luau with Repository permissions > Contents: Read and write, then replace the saved token using SAVE TOKEN."
end

state.verifyGitHubContentsRead = function()
    local probePath = "/repos/" .. config.githubOwner .. "/" .. config.githubRepository .. "/contents/" .. config.githubPermissionProbe .. "?ref=" .. config.githubBranch
    local result, status, message = state.githubRequest("GET", probePath)
    if status == 200 and type(result) == "table" then
        return true, "CONTENTS READ VERIFIED"
    end
    if status == 403 or state.isGitHubPermissionError(message) then
        return false, state.githubPermissionHelp(message, "read")
    end
    if status == 404 then
        return false, "GitHub could not find " .. config.githubPermissionProbe .. " on branch " .. config.githubBranch .. ". Check that MainBrain.lua is uploaded to the configured repository path."
    end
    return false, message or "Could not verify GitHub contents access."
end

state.loadGitHubToken = function()
    if type(readfile) ~= "function" then return false end
    local ok, token = pcall(readfile, config.githubTokenFile)
    if not ok or type(token) ~= "string" then return false end
    token = token:gsub("^%s+", ""):gsub("%s+$", "")
    if token == "" then return false end
    state.githubToken = token
    state.githubSyncStatus = "Pending"
    state.githubSyncDetail = "GitHub token loaded; pending local changes will sync when idle"
    return true
end

state.saveGitHubToken = function(token)
    token = tostring(token or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if #token < 20 or token:find("%s") then
        return false, "That does not look like a GitHub token. Use a fine-grained token."
    end
    if type(writefile) ~= "function" then
        return false, "Executor writefile is unavailable; the token cannot be saved locally."
    end

    local previousToken = state.githubToken
    state.githubToken = token
    local requestFunction = getRequestFunction()
    if not requestFunction then
        state.githubToken = previousToken
        return false, "This executor does not expose request/http_request, which GitHub API sync requires."
    end

    local repository, repositoryStatus, repositoryError = state.githubRequest("GET", "/repos/" .. config.githubOwner .. "/" .. config.githubRepository)
    if repositoryStatus ~= 200 or type(repository) ~= "table" then
        state.githubToken = previousToken
        return false, repositoryError or "The token cannot access the configured repository."
    end

    local contentsOk, contentsMessage = state.verifyGitHubContentsRead()
    if not contentsOk then
        state.githubToken = previousToken
        state.githubSyncStatus = "Failed"
        state.githubSyncDetail = tostring(contentsMessage)
        if updateFeedbackUI then updateFeedbackUI() end
        return false, contentsMessage
    end

    local writeOk, writeResult = pcall(writefile, config.githubTokenFile, token)
    if not writeOk or writeResult == false then
        state.githubToken = previousToken
        return false, "GitHub verified repository contents read access, but the executor could not save the token."
    end

    state.githubSyncStatus = "Pending"
    state.githubSyncDetail = "Token verified; waiting for a queued save"
    state.log("GITHUB TOKEN VERIFIED | repository=" .. config.githubOwner .. "/" .. config.githubRepository .. " | contents read confirmed")
    return true, state.githubSyncStatus
end

state.buildGitHubDocuments = function()
    local wasBusy = state.githubSyncBusy
    state.githubBuildingDocuments = true
    state.githubSyncBusy = true
    saveDamageThreatAnimations()
    saveBehaviorProfiles()
    saveLearnedCombos()
    state.githubSyncBusy = wasBusy
    state.githubBuildingDocuments = false

    local function readLocal(path, fallback)
        if type(readfile) == "function" then
            local ok, contents = pcall(readfile, path)
            if ok and type(contents) == "string" and contents ~= "" then return contents end
        end
        return HttpService:JSONEncode(fallback)
    end

    local anonymousBehaviorProfiles = {}
    local behaviorIndex = 0
    for _, profile in pairs(state.behaviorProfiles) do
        if type(profile) == "table" then
            behaviorIndex += 1
            local safeProfile = {}
            for key, value in pairs(profile) do
                if key ~= "playerName" and key ~= "userId" and key ~= "sequences" then
                    safeProfile[key] = value
                end
            end
            safeProfile.sequences = {}
            for _, sequence in ipairs(profile.sequences or {}) do
                if type(sequence) == "table" then
                    table.insert(safeProfile.sequences, {
                        damagePercent = sequence.damagePercent,
                        animations = sequence.animations,
                        moveDetails = sequence.moveDetails,
                        timeline = sequence.timeline,
                        movementSummary = sequence.movementSummary,
                        performance = sequence.performance,
                        recentResults = sequence.recentResults,
                        opponentResults = sequence.opponentResults,
                        retiredUntil = sequence.retiredUntil,
                        retireCount = sequence.retireCount,
                        recordedAt = sequence.recordedAt,
                    })
                end
            end
            anonymousBehaviorProfiles["SaitamaProfile_" .. behaviorIndex] = safeProfile
        end
    end

    local anonymousOpponentProfiles = {}
    local opponentIndex = 0
    for profileKey, profile in pairs(state.opponentProfiles) do
        if type(profile) == "table" then
            opponentIndex += 1
            local safeProfile = {}
            for key, value in pairs(profile) do
                if key ~= "userId" and key ~= "playerName" and key ~= "username" and key ~= "displayName" and key ~= "name" then
                    safeProfile[key] = value
                end
            end
            local savedKey = tostring(profileKey)
            if savedKey:match("^PLAYER_HASH:%x+$") or savedKey:match("^NPC:") then
                anonymousOpponentProfiles[savedKey] = safeProfile
            else
                anonymousOpponentProfiles["OpponentProfile_" .. opponentIndex] = safeProfile
            end
        end
    end

    local safeLossLearning = {
        damageEvents = state.lossLearning.damageEvents,
        deaths = state.lossLearning.deaths,
        totalDamage = state.lossLearning.totalDamage,
        lastCause = state.lossLearning.lastCause,
        lastConfidence = state.lossLearning.lastConfidence,
        causes = state.lossLearning.causes,
        policies = state.lossLearning.policies,
    }

    local comboFallback = {
        version = 47,
        combos = state.learnedCombos,
        feedback = state.feedbackStats,
        attackStats = state.attackStats,
        playerAttackStats = state.playerAttackStats,
        npcAttackStats = state.npcAttackStats,
        labAttackStats = state.labAttackStats,
        comboStats = state.comboStats,
        opponentProfiles = anonymousOpponentProfiles,
        attackAnimationProfiles = state.attackAnimationProfiles,
        defenseTiming = state.defenseTiming,
        defenseStats = state.defenseStats,
        dodgeDirectionStats = state.dodgeDirectionStats,
        lossLearning = safeLossLearning,
        comboAttemptsTotal = state.comboAttemptsTotal,
        generatedIndex = state.generatedIndex,
    }

    local learnedCombosDocument = readLocal(config.saveFile, comboFallback)
    local comboDocumentOk, comboDocument = pcall(function() return HttpService:JSONDecode(learnedCombosDocument) end)
    if comboDocumentOk and type(comboDocument) == "table" then
        comboDocument.opponentProfiles = anonymousOpponentProfiles
        comboDocument.lossLearning = safeLossLearning
        comboDocument.playerAttackStats = state.playerAttackStats
        comboDocument.npcAttackStats = state.npcAttackStats
        comboDocument.labAttackStats = state.labAttackStats
        learnedCombosDocument = HttpService:JSONEncode(comboDocument)
    else
        learnedCombosDocument = HttpService:JSONEncode(comboFallback)
    end

    return {
        ["DamageThreatAnimations.json"] = readLocal(config.damageThreatSaveFile, {version = 1, profiles = state.damageThreatAnimations}),
        ["BehaviorProfiles.json"] = HttpService:JSONEncode({version = 1, profiles = anonymousBehaviorProfiles}),
        ["LearnedCombos.json"] = learnedCombosDocument,
        ["ComboStatistics.json"] = HttpService:JSONEncode({
            version = 1,
            comboStats = state.comboStats,
            attackStats = state.attackStats,
            playerAttackStats = state.playerAttackStats,
            npcAttackStats = state.npcAttackStats,
            labAttackStats = state.labAttackStats,
            feedbackStats = state.feedbackStats,
            comboAttemptsTotal = state.comboAttemptsTotal,
        }),
        ["OpponentProfiles.json"] = HttpService:JSONEncode({version = 1, profiles = anonymousOpponentProfiles}),
        ["DefenseStatistics.json"] = HttpService:JSONEncode({
            version = 1,
            defenseStats = state.defenseStats,
            dodgeDirectionStats = state.dodgeDirectionStats,
            defenseTiming = state.defenseTiming,
        }),
        ["DeathAnalysis.json"] = HttpService:JSONEncode({version = 1, lossLearning = safeLossLearning}),
    }
end

state.noteCombatActivity = function()
    state.lastCombatActivityAt = os.clock()
end

state.isCombatActive = function()
    local now = os.clock()
    if state.busy or state.dashing or state.approaching or state.blockHeld
        or state.trashCanActionBusy or state.recording
        or state.hardTraining.recording or state.hardTraining.playing
        or state.observedPlayback.playing then
        return true
    end

    local quietPeriod = config.githubCombatQuietPeriod
    local lastActivityAt = math.max(
        tonumber(state.lastCombatActivityAt) or 0,
        tonumber(state.lastLocalDamageAt) or 0,
        tonumber(state.lastComboEnd) or 0
    )
    if now - lastActivityAt < quietPeriod then return true end

    local attackInfo = state.targetAttackInfo
    if type(attackInfo) == "table"
        and now - (tonumber(attackInfo.lastSeen) or 0) <= 1.1 then
        return true
    end
    if state.targetDodging and now <= (tonumber(state.targetDodgeUntil) or 0) then
        return true
    end
    return false
end

state.refreshGitHubStatus = function()
    if updateFeedbackUI then updateFeedbackUI() end
    if state.githubStatusLabel then
        local detail = tostring(state.githubSyncDetail or "")
        state.githubStatusLabel.Text = tostring(state.githubSyncStatus or "Saved")
            .. (detail ~= "" and " | " .. detail or "")
            .. " | last success " .. tostring(state.githubLastSyncText or "Never")
    end
end

state.hashGitHubContent = function(contents)
    local hash = 2166136261
    for index = 1, #contents do
        hash = (hash * 257 + string.byte(contents, index)) % 4294967291
    end
    return string.format("%.0f:%d", hash, #contents)
end

state.loadGitHubFingerprints = function()
    if state.githubFingerprintLoaded then return end
    state.githubFingerprintLoaded = true
    if type(readfile) ~= "function" then return end
    local ok, contents = pcall(readfile, config.githubSyncStateFile)
    if not ok or type(contents) ~= "string" or contents == "" then return end
    local decoded, data = pcall(function() return HttpService:JSONDecode(contents) end)
    if decoded and type(data) == "table" and type(data.fingerprints) == "table" then
        state.githubContentFingerprints = data.fingerprints
    end
end

state.commitGitHubDocuments = function(documents)
    local changed = {}
    local fingerprints = {}
    for fileName, contents in pairs(documents) do
        local fingerprint = state.hashGitHubContent(contents)
        fingerprints[fileName] = fingerprint
        if state.githubContentFingerprints[fileName] ~= fingerprint then
            table.insert(changed, {
                path = config.githubDataFolder .. "/" .. fileName,
                fileName = fileName,
                content = contents,
                fingerprint = fingerprint,
            })
        end
    end

    if #changed == 0 then
        return true, 0, "No learning data changes to upload."
    end

    if state.isCombatActive() then
        return false, "Combat resumed before the GitHub batch started.", "combat"
    end

    local repositoryPath = "/repos/" .. config.githubOwner .. "/" .. config.githubRepository
    local reference, referenceStatus, referenceError = state.githubRequest(
        "GET",
        repositoryPath .. "/git/ref/heads/" .. config.githubBranch
    )
    if referenceStatus ~= 200 or type(reference) ~= "table" or type(reference.object) ~= "table"
        or type(reference.object.sha) ~= "string" then
        return false, referenceError or "Could not read the GitHub branch reference.", "read"
    end

    if state.isCombatActive() then
        return false, "Combat resumed; the remaining GitHub batch was paused.", "combat"
    end

    local parentSha = reference.object.sha
    local parentCommit, commitStatus, commitError = state.githubRequest(
        "GET",
        repositoryPath .. "/git/commits/" .. parentSha
    )
    if commitStatus ~= 200 or type(parentCommit) ~= "table" or type(parentCommit.tree) ~= "table"
        or type(parentCommit.tree.sha) ~= "string" then
        return false, commitError or "Could not read the current GitHub tree.", "read"
    end

    if state.isCombatActive() then
        return false, "Combat resumed; the remaining GitHub batch was paused.", "combat"
    end

    local treeEntries = {}
    for _, entry in ipairs(changed) do
        table.insert(treeEntries, {
            path = entry.path,
            mode = "100644",
            type = "blob",
            content = entry.content,
        })
    end

    local treeResult, treeStatus, treeError = state.githubRequest("POST", repositoryPath .. "/git/trees", {
        base_tree = parentCommit.tree.sha,
        tree = treeEntries,
    })
    if treeStatus ~= 201 or type(treeResult) ~= "table" or type(treeResult.sha) ~= "string" then
        return false, treeError or "GitHub could not create the batched learning tree.", "write"
    end

    if state.isCombatActive() then
        return false, "Combat resumed; the remaining GitHub batch was paused.", "combat"
    end

    local commitResult, createCommitStatus, createCommitError = state.githubRequest("POST", repositoryPath .. "/git/commits", {
        message = "SaitamaAI learning sync (" .. tostring(#changed) .. " files)",
        tree = treeResult.sha,
        parents = {parentSha},
    })
    if createCommitStatus ~= 201 or type(commitResult) ~= "table" or type(commitResult.sha) ~= "string" then
        return false, createCommitError or "GitHub could not create the learning commit.", "write"
    end

    if state.isCombatActive() then
        return false, "Combat resumed; the GitHub branch was not updated.", "combat"
    end

    local _, updateStatus, updateError = state.githubRequest(
        "PATCH",
        repositoryPath .. "/git/refs/heads/" .. config.githubBranch,
        {
            sha = commitResult.sha,
            force = false,
        }
    )
    if updateStatus ~= 200 then
        return false, updateError or "GitHub could not update the learning branch.", "write"
    end

    for _, entry in ipairs(changed) do
        state.githubUploadedContents[entry.fileName] = entry.content
    end
    state.githubContentFingerprints = fingerprints

    if type(writefile) == "function" then
        pcall(writefile, config.githubSyncStateFile, HttpService:JSONEncode({
            version = 1,
            fingerprints = fingerprints,
            commit = commitResult.sha,
            savedAt = os.time(),
        }))
    end

    return true, #changed, commitResult.sha
end

state.syncGitHubData = function(manual)
    if state.githubSyncBusy then return false, "A GitHub save is already running." end

    if state.isCombatActive() then
        state.githubSyncDirty = true
        state.githubSyncManualRequested = state.githubSyncManualRequested or manual == true
        state.githubSyncStatus = "Pending"
        state.githubSyncDetail = "Queued locally; waiting for combat to end"
        state.refreshGitHubStatus()
        state.scheduleGitHubSync(manual)
        return false, "Pending: save queued until combat ends."
    end

    if type(state.githubToken) ~= "string" or state.githubToken == "" then
        state.githubSyncDirty = true
        state.githubSyncStatus = "Pending"
        state.githubSyncDetail = "Local files kept; configure a GitHub token"
        state.refreshGitHubStatus()
        return false, "Pending: local save kept; configure a GitHub token."
    end

    state.githubSyncBusy = true
    state.githubSyncDirty = false
    state.githubSyncStatus = "Saving"
    state.githubSyncDetail = "Preparing one batched GitHub commit"
    local generation = state.githubSyncGeneration
    state.refreshGitHubStatus()

    local buildOk, documents = pcall(state.buildGitHubDocuments)
    if not buildOk or type(documents) ~= "table" then
        state.githubSyncBusy = false
        state.githubSyncDirty = true
        state.githubSyncStatus = "Failed"
        state.githubSyncDetail = "Could not prepare local learning files: " .. tostring(documents)
        state.githubSyncRetryAt = os.clock() + config.githubSyncRetryDelay
        state.log("GITHUB SAVE FAILED | " .. state.githubSyncDetail)
        state.refreshGitHubStatus()
        state.scheduleGitHubSync()
        return false, state.githubSyncDetail
    end

    state.loadGitHubFingerprints()
    local callOk, committed, uploadedOrError, failureOperation = pcall(state.commitGitHubDocuments, documents)
    state.githubSyncBusy = false

    if not callOk then
        uploadedOrError = tostring(committed)
        committed = false
        failureOperation = "write"
    end

    if committed then
        state.githubLastSyncAt = os.clock()
        state.githubLastSyncText = os.date("%H:%M:%S")
        state.githubSyncRetryAt = 0
        if state.githubSyncGeneration == generation then
            state.githubSyncDirty = false
            state.githubSyncManualRequested = false
            state.githubSyncStatus = "Saved"
            state.githubSyncDetail = type(uploadedOrError) == "number" and uploadedOrError > 0
                and (uploadedOrError .. " files committed in one batch")
                or "Already up to date"
        else
            state.githubSyncDirty = true
            state.githubSyncStatus = "Pending"
            state.githubSyncDetail = "New learning changes queued for the next batch"
        end
        state.log("GITHUB LEARNING SAVE COMPLETE | " .. tostring(state.githubSyncDetail))
        state.refreshGitHubStatus()
        if state.githubSyncDirty then state.scheduleGitHubSync() end
        return true, state.githubSyncDetail
    end

    if failureOperation == "combat" then
        state.githubSyncDirty = true
        state.githubSyncStatus = "Pending"
        state.githubSyncDetail = tostring(uploadedOrError or "Combat resumed; save paused")
        state.githubSyncRetryAt = os.clock() + config.githubSyncIdleRetry
        state.refreshGitHubStatus()
        state.scheduleGitHubSync()
        return false, state.githubSyncDetail
    end

    state.githubSyncDirty = true
    state.githubSyncStatus = "Failed"
    state.githubSyncDetail = tostring(uploadedOrError or "GitHub request failed")
    state.githubSyncRetryAt = os.clock() + config.githubSyncRetryDelay
    state.log("GITHUB SAVE FAILED | " .. state.githubSyncDetail)
    state.refreshGitHubStatus()
    state.scheduleGitHubSync()
    return false, state.githubSyncDetail
end

state.scheduleGitHubSync = function(manual)
    if state.destroyed or state.githubBuildingDocuments then return end

    state.githubSyncDirty = true
    state.githubSyncGeneration += 1
    if manual then state.githubSyncManualRequested = true end
    if state.githubSyncStatus ~= "Failed" then
        state.githubSyncStatus = "Pending"
        state.githubSyncDetail = state.isCombatActive()
            and "Queued locally; waiting for combat to end"
            or "Queued locally; waiting to save"
    end
    state.refreshGitHubStatus()

    if not state.githubToken then return end
    if state.githubSyncBusy or state.githubSyncScheduled then return end
    state.githubSyncScheduled = true

    local function runWhenIdle()
        if state.destroyed or not state.githubSyncDirty or not state.githubToken then
            state.githubSyncScheduled = false
            return
        end

        if state.githubSyncRetryAt > os.clock() then
            task.delay(state.githubSyncRetryAt - os.clock(), runWhenIdle)
            return
        end

        if state.isCombatActive() then
            state.githubSyncStatus = "Pending"
            state.githubSyncDetail = "Queued locally; waiting for combat to end"
            state.refreshGitHubStatus()
            task.delay(config.githubSyncIdleRetry, runWhenIdle)
            return
        end

        local elapsed = os.clock() - state.githubLastSyncAt
        local isManual = state.githubSyncManualRequested
        if not isManual and elapsed < config.githubSyncMinimumInterval then
            task.delay(config.githubSyncMinimumInterval - elapsed, runWhenIdle)
            return
        end

        state.githubSyncScheduled = false
        task.spawn(function()
            state.syncGitHubData(isManual)
        end)
    end

    task.delay(config.githubSyncDebounce, runWhenIdle)
end

state.requestGitHubSave = function()
    if type(saveDamageThreatAnimations) == "function" then pcall(saveDamageThreatAnimations) end
    if type(saveBehaviorProfiles) == "function" then pcall(saveBehaviorProfiles) end
    if type(saveLearnedCombos) == "function" then pcall(saveLearnedCombos) end

    state.githubSyncManualRequested = true
    state.scheduleGitHubSync(true)
    if state.isCombatActive() then
        state.githubSyncDetail = "Manual save queued; upload starts after combat"
        state.githubSyncStatus = "Pending"
        state.refreshGitHubStatus()
        return false, "Pending: manual save queued until combat ends."
    end
    return true, "Save queued."
end

local function styleSettingsPanel(panel)
    panel.BackgroundColor3 = Color3.fromRGB(23, 26, 31)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = panel
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(76, 82, 91)
    stroke.Transparency = 0.4
    stroke.Thickness = 1
    stroke.Parent = panel
end

local function styleSettingsInput(input)
    input.BackgroundColor3 = Color3.fromRGB(32, 36, 42)
    input.BorderSizePixel = 0
    input.TextColor3 = Color3.fromRGB(235, 238, 242)
    input.PlaceholderColor3 = Color3.fromRGB(135, 144, 156)
    input.Font = Enum.Font.Gotham
    input.TextSize = 11
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = input
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(76, 82, 91)
    stroke.Transparency = 0.55
    stroke.Thickness = 1
    stroke.Parent = input
end

local function styleSettingsButton(button, color)
    button.BackgroundColor3 = color
    button.BorderSizePixel = 0
    button.TextColor3 = Color3.fromRGB(239, 241, 244)
    button.TextSize = 10
    button.Font = Enum.Font.GothamMedium
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = button
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(88, 94, 103)
    stroke.Transparency = 0.62
    stroke.Thickness = 1
    stroke.Parent = button
end

state.openGitHubSettings = function()
    if not state.gui then return end
    if state.githubSettingsFrame then
        state.githubSettingsFrame:Destroy()
        state.githubSettingsFrame = nil
    end

    local overlay = Instance.new("Frame")
    overlay.Name = "GitHubSettings"
    overlay.Size = UDim2.new(0, 390, 0, 226)
    overlay.AnchorPoint = Vector2.new(0.5, 0.5)
    overlay.Position = UDim2.new(0.5, 0, 0.5, 0)
    overlay.BorderSizePixel = 0
    overlay.ZIndex = 30
    overlay.Parent = state.gui
    state.githubSettingsFrame = overlay
    styleSettingsPanel(overlay)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -24, 0, 26)
    title.Position = UDim2.new(0, 12, 0, 10)
    title.BackgroundTransparency = 1
    title.Text = "GITHUB LEARNING SYNC"
    title.TextColor3 = Color3.fromRGB(240, 242, 245)
    title.TextSize = 14
    title.Font = Enum.Font.GothamBold
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.ZIndex = 31
    title.Parent = overlay

    local description = Instance.new("TextLabel")
    description.Size = UDim2.new(1, -24, 0, 50)
    description.Position = UDim2.new(0, 12, 0, 39)
    description.BackgroundTransparency = 1
    description.Text = "Token required for cloud backup. Select ONLY fischisreal/Simple-Luau and Contents: Read and write. Learning data restores at startup and auto-uploads after new combos are saved. Token is stored locally as plaintext; never share it."
    description.TextWrapped = true
    description.TextColor3 = Color3.fromRGB(166, 175, 187)
    description.TextSize = 10
    description.Font = Enum.Font.Gotham
    description.TextXAlignment = Enum.TextXAlignment.Left
    description.ZIndex = 31
    description.Parent = overlay

    local tokenBox = Instance.new("TextBox")
    tokenBox.Size = UDim2.new(1, -24, 0, 34)
    tokenBox.Position = UDim2.new(0, 12, 0, 96)
    tokenBox.BackgroundColor3 = Color3.fromRGB(32, 36, 42)
    tokenBox.BorderSizePixel = 0
    tokenBox.TextColor3 = Color3.fromRGB(235, 238, 242)
    tokenBox.PlaceholderColor3 = Color3.fromRGB(135, 144, 156)
    tokenBox.PlaceholderText = state.githubToken and "Enter a replacement token" or "Paste fine-grained GitHub token here"
    tokenBox.Text = ""
    tokenBox.ClearTextOnFocus = false
    tokenBox.TextSize = 11
    tokenBox.Font = Enum.Font.Gotham
    tokenBox.ZIndex = 31
    tokenBox.Parent = overlay
    styleSettingsInput(tokenBox)

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -24, 0, 25)
    status.Position = UDim2.new(0, 12, 0, 137)
    status.BackgroundTransparency = 1
    status.Text = tostring(state.githubSyncStatus or "Saved") .. " | " .. tostring(state.githubSyncDetail or "") .. " | last success " .. tostring(state.githubLastSyncText or "Never")
    state.githubStatusLabel = status
    status.TextColor3 = Color3.fromRGB(176, 190, 210)
    status.TextSize = 9
    status.Font = Enum.Font.Gotham
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.ZIndex = 31
    status.Parent = overlay

    local saveButton = Instance.new("TextButton")
    saveButton.Size = UDim2.new(0, 112, 0, 32)
    saveButton.Position = UDim2.new(0, 12, 1, -44)
    saveButton.BackgroundColor3 = Color3.fromRGB(49, 78, 58)
    saveButton.Text = "SAVE TOKEN"
    saveButton.TextColor3 = Color3.new(1, 1, 1)
    saveButton.TextSize = 10
    saveButton.Font = Enum.Font.GothamMedium
    saveButton.ZIndex = 31
    saveButton.Parent = overlay
    styleSettingsButton(saveButton, Color3.fromRGB(49, 78, 58))

    local syncButton = Instance.new("TextButton")
    syncButton.Size = UDim2.new(0, 112, 0, 32)
    syncButton.Position = UDim2.new(0, 132, 1, -44)
    syncButton.BackgroundColor3 = Color3.fromRGB(48, 64, 84)
    syncButton.Text = "SAVE NOW"
    syncButton.TextColor3 = Color3.new(1, 1, 1)
    syncButton.TextSize = 10
    syncButton.Font = Enum.Font.GothamMedium
    syncButton.ZIndex = 31
    syncButton.Parent = overlay
    styleSettingsButton(syncButton, Color3.fromRGB(48, 64, 84))

    local closeButton = Instance.new("TextButton")
    closeButton.Size = UDim2.new(0, 112, 0, 32)
    closeButton.Position = UDim2.new(1, -124, 1, -44)
    closeButton.BackgroundColor3 = Color3.fromRGB(49, 53, 60)
    closeButton.Text = "CLOSE"
    closeButton.TextColor3 = Color3.new(1, 1, 1)
    closeButton.TextSize = 10
    closeButton.Font = Enum.Font.GothamMedium
    closeButton.ZIndex = 31
    closeButton.Parent = overlay
    styleSettingsButton(closeButton, Color3.fromRGB(49, 53, 60))

    table.insert(state.guiConnections, saveButton.Activated:Connect(function()
        status.Text = "VERIFYING TOKEN..."
        saveButton.Active = false
        task.spawn(function()
            local ok, message = state.saveGitHubToken(tokenBox.Text)
            status.Text = message
            saveButton.Active = true
            if ok then
                tokenBox.Text = ""
                task.spawn(function()
                    local loaded, loadMessage = state.loadGitHubLearningData()
                    if loaded then
                        status.Text = tostring(loadMessage)
                    end
                    state.scheduleGitHubSync()
                end)
            end
        end)
    end))

    table.insert(state.guiConnections, syncButton.Activated:Connect(function()
        local ok, message = state.requestGitHubSave()
        status.Text = tostring(state.githubSyncStatus or "Pending") .. " | " .. tostring(state.githubSyncDetail or message)
    end))

    table.insert(state.guiConnections, closeButton.Activated:Connect(function()
        overlay:Destroy()
        state.githubSettingsFrame = nil
        state.githubStatusLabel = nil
    end))
end

state.openWebhookSettings = function()
    if not state.gui then return end
    if state.webhookSettingsFrame then
        state.webhookSettingsFrame:Destroy()
        state.webhookSettingsFrame = nil
    end

    local overlay = Instance.new("Frame")
    overlay.Name = "DiscordWebhookSettings"
    overlay.Size = UDim2.new(0, 390, 0, 222)
    overlay.AnchorPoint = Vector2.new(0.5, 0.5)
    overlay.Position = UDim2.new(0.5, 0, 0.5, 0)
    overlay.BorderSizePixel = 0
    overlay.ZIndex = 35
    overlay.Parent = state.gui
    state.webhookSettingsFrame = overlay
    styleSettingsPanel(overlay)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -24, 0, 26)
    title.Position = UDim2.new(0, 12, 0, 10)
    title.BackgroundTransparency = 1
    title.Text = "DISCORD ERROR REPORTING"
    title.TextColor3 = Color3.fromRGB(240, 242, 245)
    title.TextSize = 14
    title.Font = Enum.Font.GothamBold
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.ZIndex = 36
    title.Parent = overlay

    local description = Instance.new("TextLabel")
    description.Size = UDim2.new(1, -24, 0, 42)
    description.Position = UDim2.new(0, 12, 0, 39)
    description.BackgroundTransparency = 1
    description.Text = "AI runtime errors and GitHub sync failures are sent to this webhook. The URL is saved locally as plaintext and is never uploaded to GitHub."
    description.TextWrapped = true
    description.TextColor3 = Color3.fromRGB(166, 175, 187)
    description.TextSize = 10
    description.Font = Enum.Font.Gotham
    description.TextXAlignment = Enum.TextXAlignment.Left
    description.ZIndex = 36
    description.Parent = overlay

    local urlBox = Instance.new("TextBox")
    urlBox.Size = UDim2.new(1, -24, 0, 34)
    urlBox.Position = UDim2.new(0, 12, 0, 88)
    urlBox.BackgroundColor3 = Color3.fromRGB(32, 36, 42)
    urlBox.BorderSizePixel = 0
    urlBox.TextColor3 = Color3.fromRGB(235, 238, 242)
    urlBox.PlaceholderColor3 = Color3.fromRGB(135, 144, 156)
    urlBox.PlaceholderText = config.webhookEnabled and "Webhook configured — paste replacement URL" or "Paste Discord webhook URL here"
    urlBox.Text = ""
    urlBox.ClearTextOnFocus = false
    urlBox.TextSize = 10
    urlBox.Font = Enum.Font.Gotham
    urlBox.ZIndex = 36
    urlBox.Parent = overlay
    styleSettingsInput(urlBox)

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -24, 0, 24)
    status.Position = UDim2.new(0, 12, 0, 128)
    status.BackgroundTransparency = 1
    status.Text = config.webhookEnabled and "WEBHOOK ENABLED | sent=" .. tostring(state.webhookSentCount) .. " failed=" .. tostring(state.webhookFailedCount) or "WEBHOOK NOT CONFIGURED"
    status.TextColor3 = config.webhookEnabled and Color3.fromRGB(143, 213, 160) or Color3.fromRGB(210, 170, 125)
    status.TextSize = 9
    status.Font = Enum.Font.Gotham
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.ZIndex = 36
    status.Parent = overlay
    state.webhookStatusLabel = status

    local function makeButton(text, x, width, color, callback)
        local button = Instance.new("TextButton")
        button.Size = UDim2.new(0, width, 0, 30)
        button.Position = UDim2.new(0, x, 1, -42)
        button.BackgroundColor3 = color
        button.BorderSizePixel = 0
        button.Text = text
        button.TextColor3 = Color3.new(1, 1, 1)
        button.TextSize = 10
        button.Font = Enum.Font.GothamMedium
        button.ZIndex = 36
        button.Parent = overlay
        styleSettingsButton(button, color)
        table.insert(state.guiConnections, button.Activated:Connect(callback))
        return button
    end

    makeButton("SAVE", 12, 82, Color3.fromRGB(49, 78, 58), function()
        local ok, message = configureWebhook(urlBox.Text)
        status.Text = message
        status.TextColor3 = ok and Color3.fromRGB(143, 213, 160) or Color3.fromRGB(230, 145, 135)
        if ok then
            urlBox.Text = ""
            if state.webhookButton then state.webhookButton.Text = "DISCORD: ON" end
        end
    end)
    makeButton("TEST", 102, 82, Color3.fromRGB(48, 64, 84), function()
        local ok, message = testWebhook()
        status.Text = message
        status.TextColor3 = ok and Color3.fromRGB(143, 213, 160) or Color3.fromRGB(230, 145, 135)
    end)
    makeButton("DISABLE", 192, 82, Color3.fromRGB(83, 52, 52), function()
        disableWebhook()
        status.Text = "WEBHOOK DISABLED"
        status.TextColor3 = Color3.fromRGB(210, 170, 125)
        if state.webhookButton then state.webhookButton.Text = "DISCORD: OFF" end
    end)
    makeButton("CLOSE", 282, 96, Color3.fromRGB(49, 53, 60), function()
        overlay:Destroy()
        state.webhookSettingsFrame = nil
        state.webhookStatusLabel = nil
    end)
end

state.verifySavedGitHubToken = function()
    if not state.loadGitHubToken() then
        state.githubSyncStatus = "Pending"
        state.githubSyncDetail = "GitHub token required; local learning remains saved"
        if updateFeedbackUI then updateFeedbackUI() end
        return false
    end
    if not getRequestFunction() then
        state.githubSyncStatus = "Failed"
        state.githubSyncDetail = "Executor HTTP request API is unavailable"
        if updateFeedbackUI then updateFeedbackUI() end
        return false
    end
    local repository, repositoryStatus, repositoryError = state.githubRequest("GET", "/repos/" .. config.githubOwner .. "/" .. config.githubRepository)
    if repositoryStatus ~= 200 or type(repository) ~= "table" then
        state.githubSyncStatus = "Failed"
        state.githubSyncDetail = tostring(repositoryError or "GitHub repository access failed")
        if updateFeedbackUI then updateFeedbackUI() end
        state.log("GITHUB TOKEN CHECK FAILED | " .. tostring(repositoryError or "Repository metadata access failed"))
        return false
    end

    local contentsOk, contentsMessage = state.verifyGitHubContentsRead()
    if not contentsOk then
        state.githubSyncStatus = "Failed"
        state.githubSyncDetail = tostring(contentsMessage)
        if updateFeedbackUI then updateFeedbackUI() end
        state.log("GITHUB TOKEN CONTENTS CHECK FAILED | " .. tostring(contentsMessage))
        return false
    end

    state.githubSyncStatus = "Pending"
    state.githubSyncDetail = "GitHub token verified; waiting for changes to save"
    if updateFeedbackUI then updateFeedbackUI() end
    task.spawn(function()
        if state.destroyed or not state.githubToken then return end
        local loaded, message = state.loadGitHubLearningData()
        if loaded then
            state.log("GITHUB RESTORE COMPLETE | " .. tostring(message))
        end
        state.scheduleGitHubSync()
    end)
    return true
end

local function detectRecordedFinisher(actions)
    local m1Count = 0
    local fourthM1
    local explicitFinisher
    local jumpDownAfterThree = false
    local jumpUpAfterThree = false
    local jumpDownM1Count = nil

    for _, action in ipairs(actions) do
        if action.action == "M1" and action.finisher and action.finisher ~= "NORMAL" then
            explicitFinisher = explicitFinisher or action.finisher
        end
        if action.action == "JumpDown" and jumpDownM1Count == nil then
            jumpDownM1Count = m1Count
            if m1Count >= config.downslamM1Count then
                jumpDownAfterThree = true
            end
        elseif action.action == "JumpUp" and jumpDownM1Count ~= nil then
            if jumpDownAfterThree and m1Count >= config.downslamM1Count then
                jumpUpAfterThree = true
            end
        elseif action.action == "M1" then
            m1Count += 1
            if m1Count == config.downslamM1Count + 1 then
                fourthM1 = action
                break
            end
        end
    end

    if explicitFinisher then
        return explicitFinisher
    end

    if not fourthM1 then
        return "NORMAL"
    end

    if fourthM1.airborne then
        return "DOWNSLAM"
    end

    if jumpDownAfterThree and jumpUpAfterThree then
        return "DOWNSLAM"
    end

    if jumpDownM1Count ~= nil and jumpDownM1Count >= config.downslamM1Count then
        return "UPPERCUT"
    end

    if fourthM1.spaceHeld then
        return "UPPERCUT"
    end

    return "NORMAL"
end

local function cleanActions(source)
    if type(source) ~= "table" then return nil end

    local entries = {}

    for index, action in ipairs(source) do
        if type(action) ~= "table" then
            continue
        end

        local time = tonumber(action.at)
        if not time or time < 0 or time > config.maxRecordDuration then
            continue
        end

        local name = action.action

        if name == "M1Down" then
            name = "M1"
        elseif name == "M1Up" then
            continue
        end

        if name ~= "M1" and name ~= "JumpDown" and name ~= "JumpUp" and name ~= "Skill" and name ~= "Dash" then
            continue
        end

        local normalized = {
            at = time,
            action = name,
            order = index,
        }

        if name == "M1" then
            normalized.spaceHeld = action.spaceHeld == true
            normalized.airborne = action.airborne == true
            local finisher = type(action.finisher) == "string" and action.finisher:upper() or nil
            if finisher == "NORMAL" or finisher == "DOWNSLAM" or finisher == "UPPERCUT" then
                normalized.finisher = finisher
            end
            normalized.forceFinisher = action.forceFinisher == true
        elseif name == "Skill" then
            local slot = tonumber(action.slot)
            if not slot or slot < 1 or slot > 4 then
                continue
            end
            normalized.slot = slot
        elseif name == "Dash" then
            local direction = action.direction
            if direction ~= "Forward" and direction ~= "Back" and direction ~= "Left" and direction ~= "Right" and direction ~= "AdaptiveSide" then
                direction = "Forward"
            end
            normalized.direction = direction
        end

        local maxRange = tonumber(action.maxRange)
        if maxRange then
            normalized.maxRange = math.clamp(maxRange, 0, 200)
        end
        local onlyIfRangeAbove = tonumber(action.onlyIfRangeAbove)
        if onlyIfRangeAbove then
            normalized.onlyIfRangeAbove = math.clamp(onlyIfRangeAbove, 0, 200)
        end
        local avoidTargetState = type(action.avoidTargetState) == "string" and action.avoidTargetState:lower() or nil
        if avoidTargetState == "standing" or avoidTargetState == "airborne" or avoidTargetState == "downed" then
            normalized.avoidTargetState = avoidTargetState
        end
        normalized.resetM1Chain = action.resetM1Chain == true
        normalized.fastFollowup = action.fastFollowup == true
        normalized.disabled = action.disabled == true

        table.insert(entries, normalized)
    end

    table.sort(entries, function(a, b)
        if a.at == b.at then
            return a.order < b.order
        end
        return a.at < b.at
    end)

    local actions = {}
    local lastSkill = {}
    local lastDashByDirection = {}
    local lastM1 = -math.huge
    local jumpHeld = false

    for _, action in ipairs(entries) do
        local keep = true

        if action.action == "M1" then
            if action.at - lastM1 < config.m1DuplicateWindow then
                keep = false
            else
                lastM1 = action.at
            end
        elseif action.action == "Skill" then
            local previous = lastSkill[action.slot] or -math.huge
            if action.at - previous < config.skillDuplicateWindow then
                keep = false
            else
                lastSkill[action.slot] = action.at
            end
        elseif action.action == "Dash" then
            local previous = lastDashByDirection[action.direction] or -math.huge
            if action.at - previous < config.dashDuplicateWindow then
                keep = false
            else
                lastDashByDirection[action.direction] = action.at
            end
        elseif action.action == "JumpDown" then
            if jumpHeld then
                keep = false
            else
                jumpHeld = true
            end
        elseif action.action == "JumpUp" then
            if not jumpHeld then
                keep = false
            else
                jumpHeld = false
            end
        end

        if keep then
            table.insert(actions, {
                at = action.at,
                action = action.action,
                slot = action.slot,
                direction = action.direction,
                spaceHeld = action.spaceHeld,
                airborne = action.airborne,
                finisher = action.finisher,
                forceFinisher = action.forceFinisher,
                resetM1Chain = action.resetM1Chain,
                fastFollowup = action.fastFollowup,
                onlyIfRangeAbove = action.onlyIfRangeAbove,
                avoidTargetState = action.avoidTargetState,
                maxRange = action.maxRange,
                disabled = action.disabled,
            })
        end
    end

    if jumpHeld and #actions > 0 then
        table.insert(actions, {
            at = actions[#actions].at + 0.08,
            action = "JumpUp",
        })
    end

    local attacks = 0

    for _, action in ipairs(actions) do
        if action.action == "M1" or action.action == "Skill" then
            attacks += 1
        end
    end

    if attacks < 3 then return nil end
    return actions
end

local function convertLegacyEvents(events)
    if type(events) ~= "table" then return nil end

    local ordered = {}

    for index, event in ipairs(events) do
        if type(event) == "table" then
            table.insert(ordered, {
                event = event,
                order = index,
            })
        end
    end

    table.sort(ordered, function(a, b)
        local atA = tonumber(a.event.t) or 0
        local atB = tonumber(b.event.t) or 0

        if atA == atB then
            return a.order < b.order
        end
        return atA < atB
    end)

    local actions = {}
    local movementHeld = {}

    for _, entry in ipairs(ordered) do
        local event = entry.event
        local time = tonumber(event.t)

        if not time or time < 0 or time > config.maxRecordDuration then
            continue
        end

        if event.kind == "mouse" and event.name == "MouseButton1" then
            if event.down then
                table.insert(actions, {
                    at = time,
                    action = "M1",
                })
            end
        elseif event.kind == "key" then
            local name = event.name

            if movementKeys[name] then
                movementHeld[name] = event.down or nil
            elseif name == "Space" then
                table.insert(actions, {
                    at = time,
                    action = event.down and "JumpDown" or "JumpUp",
                })
            elseif skillSlots[name] and event.down then
                table.insert(actions, {
                    at = time,
                    action = "Skill",
                    slot = skillSlots[name],
                })
            elseif name == "Q" and event.down then
                local direction = "Forward"

                if movementHeld.A then
                    direction = "Left"
                elseif movementHeld.D then
                    direction = "Right"
                elseif movementHeld.S then
                    direction = "Back"
                end

                table.insert(actions, {
                    at = time,
                    action = "Dash",
                    direction = direction,
                })
            end
        end
    end

    return actions
end

local function normalizeCombos(data)
    local combos = {}
    if type(data) ~= "table" then return combos end

    local source = data.combos or data
    if type(source) ~= "table" then return combos end

    local discarded = 0

    if type(data.feedback) == "table" then
        state.feedbackStats.good = tonumber(data.feedback.good) or 0
        state.feedbackStats.bad = tonumber(data.feedback.bad) or 0
    end

    for _, combo in ipairs(source) do
        if type(combo) ~= "table" or type(combo.name) ~= "string" then
            discarded += 1
            continue
        end

        local actions

        if type(combo.actions) == "table" then
            actions = cleanActions(combo.actions)
        elseif type(combo.events) == "table" then
            actions = cleanActions(convertLegacyEvents(combo.events))
        end

        if actions then
            table.insert(combos, {
                name = combo.name,
                actions = actions,
                manualRecorded = combo.manualRecorded == true,
                retiredUntil = tonumber(combo.retiredUntil) or 0,
                retirementCount = tonumber(combo.retirementCount) or 0,
                tacticalRole = type(combo.tacticalRole) == "string" and combo.tacticalRole or nil,
                characterStyle = type(combo.characterStyle) == "string" and combo.characterStyle or nil,
                dashHitRoute = combo.dashHitRoute == true,
                ultimateOnly = combo.ultimateOnly == true,
                requiresEnemyEvasive = combo.requiresEnemyEvasive == true,
                ultimateSlot = tonumber(combo.ultimateSlot),
                score = tonumber(combo.score) or 0,
                playerScore = tonumber(combo.playerScore) or 0,
                npcScore = combo.labCandidate == true and 0 or tonumber(combo.npcScore) or 0,
                playerAverageStunChain = tonumber(combo.playerAverageStunChain) or 0,
                playerStunChainSamples = tonumber(combo.playerStunChainSamples) or 0,
                npcAverageStunChain = combo.labCandidate == true and 0 or tonumber(combo.npcAverageStunChain) or 0,
                npcStunChainSamples = combo.labCandidate == true and 0 or tonumber(combo.npcStunChainSamples) or 0,
                labAverageStunChain = tonumber(combo.labAverageStunChain) or 0,
                labStunChainSamples = tonumber(combo.labStunChainSamples) or 0,
                good = tonumber(combo.good) or 0,
                bad = tonumber(combo.bad) or 0,
                attempts = tonumber(combo.attempts) or 0,
                hits = tonumber(combo.hits) or 0,
                misses = tonumber(combo.misses) or 0,
                partial = tonumber(combo.partial) or 0,
                damage = tonumber(combo.damage) or 0,
                timingScale = math.clamp(tonumber(combo.timingScale) or 1, config.adaptiveTimingMin, config.adaptiveTimingMax),
                timingSamples = tonumber(combo.timingSamples) or 0,
                timingGood = tonumber(combo.timingGood) or 0,
                timingBad = tonumber(combo.timingBad) or 0,
                generated = combo.generated == true,
                labCandidate = combo.labCandidate == true,
                groundedOnly = combo.groundedOnly == true,
                finisherType = type(combo.finisherType) == "string" and combo.finisherType or detectRecordedFinisher(actions),
                downslamCombo = combo.downslamCombo == true or detectRecordedFinisher(actions) == "DOWNSLAM",
                labTemplate = tonumber(combo.labTemplate) or 0,
                candidateFingerprint = type(combo.candidateFingerprint) == "string" and combo.candidateFingerprint or nil,
                labAttempts = tonumber(combo.labAttempts) or 0,
                labHits = tonumber(combo.labHits) or 0,
                labDamage = tonumber(combo.labDamage) or 0,
                rewardTotal = tonumber(combo.rewardTotal),
                averageReward = tonumber(combo.averageReward),
                playerDamagePenalties = tonumber(combo.playerDamagePenalties) or 0,
                labPlayerDamagePenalties = tonumber(combo.labPlayerDamagePenalties) or 0,
                npcPlayerDamagePenalties = combo.labCandidate == true and 0 or tonumber(combo.npcPlayerDamagePenalties) or 0,
                cleanHits = tonumber(combo.cleanHits) or 0,
                labRewardTotal = tonumber(combo.labRewardTotal),
                labAverageReward = tonumber(combo.labAverageReward),
                evolutionType = type(combo.evolutionType) == "string" and combo.evolutionType or "",
                parents = type(combo.parents) == "table" and combo.parents or {},
                actionStats = type(combo.actionStats) == "table" and combo.actionStats or {},
                playerActionStats = type(combo.playerActionStats) == "table" and combo.playerActionStats or {},
                npcActionStats = combo.labCandidate == true and {} or type(combo.npcActionStats) == "table" and combo.npcActionStats or {},
                labActionStats = type(combo.labActionStats) == "table" and combo.labActionStats or {},
                contextStats = type(combo.contextStats) == "table" and combo.contextStats or {},
                playerContextStats = type(combo.playerContextStats) == "table" and combo.playerContextStats or {},
                labContextStats = type(combo.labContextStats) == "table" and combo.labContextStats or {},
                labScore = tonumber(combo.labScore) or 0,
                labRangeStats = type(combo.labRangeStats) == "table" and combo.labRangeStats or {},
                trainedAgainst = type(combo.trainedAgainst) == "string" and combo.trainedAgainst or "UNKNOWN",
                trainingTarget = type(combo.trainingTarget) == "string" and combo.trainingTarget or "Unknown",
                npcAttempts = combo.labCandidate == true and 0 or tonumber(combo.npcAttempts) or 0,
                npcHits = combo.labCandidate == true and 0 or tonumber(combo.npcHits) or 0,
                npcDamage = combo.labCandidate == true and 0 or tonumber(combo.npcDamage) or 0,
                npcRewardTotal = combo.labCandidate == true and 0 or tonumber(combo.npcRewardTotal),
                npcAverageReward = combo.labCandidate == true and 0.42 or tonumber(combo.npcAverageReward),
                npcContextStats = combo.labCandidate == true and {} or type(combo.npcContextStats) == "table" and combo.npcContextStats or {},
                npcRecentOutcomes = combo.labCandidate == true and {} or type(combo.npcRecentOutcomes) == "table" and combo.npcRecentOutcomes or {},
                playerRecentOutcomes = type(combo.playerRecentOutcomes) == "table" and combo.playerRecentOutcomes or {},
                labRecentOutcomes = type(combo.labRecentOutcomes) == "table" and combo.labRecentOutcomes or {},
                playerAttempts = tonumber(combo.playerAttempts) or 0,
                playerHits = tonumber(combo.playerHits) or 0,
                playerDamage = tonumber(combo.playerDamage) or 0,
                playerRewardTotal = tonumber(combo.playerRewardTotal) or 0,
                playerAverageReward = tonumber(combo.playerAverageReward) or 0,
                playerRangeStats = type(combo.playerRangeStats) == "table" and combo.playerRangeStats or {},
                npcRangeStats = combo.labCandidate == true and {} or type(combo.npcRangeStats) == "table" and combo.npcRangeStats or {},
                inheritedTimingFrom = type(combo.inheritedTimingFrom) == "string" and combo.inheritedTimingFrom or "",
                rangeStats = {
                    CLOSE = {
                        attempts = tonumber(combo.rangeStats and combo.rangeStats.CLOSE and combo.rangeStats.CLOSE.attempts) or 0,
                        hits = tonumber(combo.rangeStats and combo.rangeStats.CLOSE and combo.rangeStats.CLOSE.hits) or 0,
                        damage = tonumber(combo.rangeStats and combo.rangeStats.CLOSE and combo.rangeStats.CLOSE.damage) or 0,
                        rewardTotal = tonumber(combo.rangeStats and combo.rangeStats.CLOSE and combo.rangeStats.CLOSE.rewardTotal),
                        averageReward = tonumber(combo.rangeStats and combo.rangeStats.CLOSE and combo.rangeStats.CLOSE.averageReward),
                    },
                    ENGAGE = {
                        attempts = tonumber(combo.rangeStats and combo.rangeStats.ENGAGE and combo.rangeStats.ENGAGE.attempts) or 0,
                        hits = tonumber(combo.rangeStats and combo.rangeStats.ENGAGE and combo.rangeStats.ENGAGE.hits) or 0,
                        damage = tonumber(combo.rangeStats and combo.rangeStats.ENGAGE and combo.rangeStats.ENGAGE.damage) or 0,
                        rewardTotal = tonumber(combo.rangeStats and combo.rangeStats.ENGAGE and combo.rangeStats.ENGAGE.rewardTotal),
                        averageReward = tonumber(combo.rangeStats and combo.rangeStats.ENGAGE and combo.rangeStats.ENGAGE.averageReward),
                    },
                    EXTENDED = {
                        attempts = tonumber(combo.rangeStats and combo.rangeStats.EXTENDED and combo.rangeStats.EXTENDED.attempts) or 0,
                        hits = tonumber(combo.rangeStats and combo.rangeStats.EXTENDED and combo.rangeStats.EXTENDED.hits) or 0,
                        damage = tonumber(combo.rangeStats and combo.rangeStats.EXTENDED and combo.rangeStats.EXTENDED.damage) or 0,
                        rewardTotal = tonumber(combo.rangeStats and combo.rangeStats.EXTENDED and combo.rangeStats.EXTENDED.rewardTotal),
                        averageReward = tonumber(combo.rangeStats and combo.rangeStats.EXTENDED and combo.rangeStats.EXTENDED.averageReward),
                    },
                },
            })
        else
            discarded += 1
        end
    end

    state.log(string.format("IMPORT COMPLETE | valid=%d | discarded=%d", #combos, discarded))
    return combos
end

local function readComboFile(path)
    if type(readfile) ~= "function" then return nil end

    local success, contents = pcall(readfile, path)
    if not success or type(contents) ~= "string" then return nil end

    local decodeSuccess, decoded = pcall(function()
        return HttpService:JSONDecode(contents)
    end)

    if not decodeSuccess then
        state.log("INVALID JSON | " .. path)
        return nil
    end

    return decoded
end

local function detectLearnedIndex()
    local highest = 0
    local highestGenerated = 0
    local highestLab = 0

    for _, combo in ipairs(state.learnedCombos) do
        local number = tonumber(combo.name:match("^Learned_(%d+)$"))
        if number then
            highest = math.max(highest, number)
        end

        local generatedNumber = tonumber(combo.name:match("^Evolved_(%d+)$"))
        if generatedNumber then
            highestGenerated = math.max(highestGenerated, generatedNumber)
        end

        local labNumber = tonumber(combo.name:match("^Lab_(%d+)$"))
        if labNumber then
            highestLab = math.max(highestLab, labNumber)
        end

        if combo.labCandidate and combo.candidateFingerprint then
            state.comboLab.seenFingerprints[combo.candidateFingerprint] = true
        end
    end

    state.learnedIndex = highest
    state.generatedIndex = math.max(state.generatedIndex, highestGenerated)
    state.comboLab.generatedCount = math.max(state.comboLab.generatedCount, highestLab)

    local bestName = "none"
    local bestReward = 0

    for _, combo in ipairs(state.learnedCombos) do
        if combo.labCandidate then
            local attempts = tonumber(combo.labAttempts) or 0
            local rewardTotal = tonumber(combo.labRewardTotal)
            local reward = attempts > 0 and rewardTotal and rewardTotal / attempts
                or attempts > 0 and ((tonumber(combo.labHits) or 0) + 1) / (attempts + 2)
                or 0
            reward = math.clamp(reward - (tonumber(combo.labPlayerDamagePenalties) or 0) / math.max(attempts, 1) * 0.35, 0, 1)

            if reward > bestReward then
                bestName = combo.name
                bestReward = reward
            end
        end
    end

    state.comboLab.bestName = bestName
    state.comboLab.bestReward = bestReward
end

saveLearnedCombos = function()
    if type(writefile) ~= "function" then
        state.log("LOCAL COMBO SAVE UNAVAILABLE | GitHub backup will be used when configured")
        if state.scheduleGitHubSync then state.scheduleGitHubSync() end
        return false
    end

    local success, contents = pcall(function()
        return HttpService:JSONEncode({
            version = 47,
            combos = state.learnedCombos,
            feedback = state.feedbackStats,
            attackStats = state.attackStats,
            playerAttackStats = state.playerAttackStats,
            npcAttackStats = state.npcAttackStats,
            labAttackStats = state.labAttackStats,
            comboStats = state.comboStats,
            opponentProfiles = state.opponentProfiles,
            attackAnimationProfiles = state.attackAnimationProfiles,
            defenseTiming = state.defenseTiming,
            defenseStats = state.defenseStats,
            dodgeDirectionStats = state.dodgeDirectionStats,
            lossLearning = state.lossLearning,
            comboAttemptsTotal = state.comboAttemptsTotal,
            generatedIndex = state.generatedIndex,
            comboLab = {
                enabled = state.comboLab.enabled,
                generatedCount = state.comboLab.generatedCount,
                attempts = state.comboLab.attempts,
                hits = state.comboLab.hits,
                nextTemplate = state.comboLab.nextTemplate,
                mutations = state.comboLab.mutations,
                rewardTotal = state.comboLab.rewardTotal,
                playerDamagePenalties = state.comboLab.playerDamagePenalties,
                bestName = state.comboLab.bestName,
                bestReward = state.comboLab.bestReward,
            },
            rules = {
                allowSideDashes = config.allowSideDashes,
                skillMaxRanges = config.skillMaxRanges,
                comboLabEnabled = state.comboLab.enabled,
                explorationChance = config.explorationChance,
                groundedComboEnabled = config.groundedComboEnabled,
                groundedComboRange = config.groundedComboRange,
                playerDamagePenalty = config.playerDamagePenalty,
                autoUseAvailableSkills = config.autoUseAvailableSkills,
                autoRun = config.autoRun,
                skillCooldowns = config.skillCooldowns,
                combatPersonality = config.combatPersonality,
                personalityMode = config.personalityMode,
                aggressionLevel = config.aggressionLevel,
            },
        })
    end)

    if not success then
        state.log("SAVE FAILED | JSON encoding failed")
        return false
    end

    local writeSuccess, result = pcall(writefile, config.saveFile, contents)

    if not writeSuccess or result == false then
        state.log("SAVE FAILED | executor filesystem rejected file")
        return false
    end

    state.log(string.format("SAVED %d COMBOS | %s", #state.learnedCombos, config.saveFile))
    if state.scheduleGitHubSync then state.scheduleGitHubSync() end
    return true
end

local function loadLearnedCombos()
    local files = {config.saveFile}

    for _, path in ipairs(config.legacyFiles) do
        table.insert(files, path)
    end

    for _, path in ipairs(files) do
        local data = readComboFile(path)

        if data then
            local combos = normalizeCombos(data)

            if type(data.rules) == "table" then
                local savedVersion = tonumber(data.version) or 0
                if savedVersion >= 41 and tonumber(data.rules.explorationChance) then
                    config.explorationChance = math.clamp(tonumber(data.rules.explorationChance), 0, 0.8)
                end
                if savedVersion >= 28 and type(data.rules.allowSideDashes) == "boolean" then
                    config.allowSideDashes = data.rules.allowSideDashes
                end
                if tonumber(data.rules.playerDamagePenalty) then
                    config.playerDamagePenalty = math.clamp(tonumber(data.rules.playerDamagePenalty), 1, 20)
                end
                if type(data.rules.autoUseAvailableSkills) == "boolean" then
                    config.autoUseAvailableSkills = data.rules.autoUseAvailableSkills
                end
                if type(data.rules.skillCooldowns) == "table" then
                    for slot = 1, 4 do
                        local cooldown = tonumber(data.rules.skillCooldowns[slot] or data.rules.skillCooldowns[tostring(slot)])
                        if cooldown then
                            config.skillCooldowns[slot] = math.clamp(cooldown, 1, 120)
                        end
                    end
                end

                if type(data.rules.skillMaxRanges) == "table" then
                    for slot = 1, 4 do
                        local range = tonumber(data.rules.skillMaxRanges[slot] or data.rules.skillMaxRanges[tostring(slot)])
                        if range then
                            config.skillMaxRanges[slot] = math.clamp(range, 0, 200)
                        end
                    end
                end
                if type(data.rules.groundedComboEnabled) == "boolean" then
                    config.groundedComboEnabled = data.rules.groundedComboEnabled
                end
                if tonumber(data.rules.groundedComboRange) then
                    config.groundedComboRange = math.clamp(tonumber(data.rules.groundedComboRange), 3, 20)
                end
                if (tonumber(data.version) or 0) >= 47 then
                    if type(data.rules.combatPersonality) == "string" then
                        local personality = data.rules.combatPersonality:upper()
                        if personality == "COMPETITIVE" or personality == "ADAPTIVE" or personality == "AGGRESSIVE" or personality == "TACTICAL" or personality == "PUNISHER" then
                            config.combatPersonality = personality
                        end
                    end
                    if type(data.rules.personalityMode) == "string" then
                        local mode = data.rules.personalityMode:upper()
                        if mode == "COMPETITIVE" or mode == "AUTO" or mode == "ADAPTIVE" or mode == "AGGRESSIVE" or mode == "TACTICAL" or mode == "PUNISHER" then
                            config.personalityMode = mode
                        end
                    elseif config.combatPersonality ~= "ADAPTIVE" then
                        config.personalityMode = config.combatPersonality
                    end
                    if config.personalityMode == "COMPETITIVE" then
                        config.combatPersonality = "COMPETITIVE"
                        config.aggressionLevel = 0.72
                    elseif tonumber(data.rules.aggressionLevel) then
                        config.aggressionLevel = math.clamp(tonumber(data.rules.aggressionLevel), 0.3, 1)
                    end
                end
            end

            if type(data.attackStats) == "table" then
                state.attackStats = data.attackStats
            end
            if type(data.playerAttackStats) == "table" then
                state.playerAttackStats = data.playerAttackStats
            end
            if type(data.npcAttackStats) == "table" then
                state.npcAttackStats = data.npcAttackStats
            end
            if type(data.labAttackStats) == "table" then
                state.labAttackStats = data.labAttackStats
            end

            if type(data.comboStats) == "table" then
                state.comboStats = data.comboStats
            end

            if type(data.opponentProfiles) == "table" then
                state.opponentProfiles = {}
                local profileCount = 0
                for key, source in pairs(data.opponentProfiles) do
                    if type(key) == "string" and type(source) == "table" then
                        state.opponentProfiles[key] = {
                            samples = math.max(0, tonumber(source.samples) or 0),
                            retreating = math.clamp(tonumber(source.retreating) or 0, 0, 1),
                            strafing = math.clamp(tonumber(source.strafing) or 0, 0, 1),
                            airborne = math.clamp(tonumber(source.airborne) or 0, 0, 1),
                            blocking = math.clamp(tonumber(source.blocking) or 0, 0, 1),
                            attacking = math.clamp(tonumber(source.attacking) or 0, 0, 1),
                            approaching = math.clamp(tonumber(source.approaching) or 0, 0, 1),
                            leftStrafe = math.clamp(tonumber(source.leftStrafe) or 0, 0, 1),
                            rightStrafe = math.clamp(tonumber(source.rightStrafe) or 0, 0, 1),
                            closeRange = math.clamp(tonumber(source.closeRange) or 0, 0, 1),
                            engageRange = math.clamp(tonumber(source.engageRange) or 0, 0, 1),
                            extendedRange = math.clamp(tonumber(source.extendedRange) or 0, 0, 1),
                            attackCount = math.max(0, tonumber(source.attackCount) or 0),
                            attackFrequency = math.clamp(tonumber(source.attackFrequency) or 0, 0, 1),
                            averageAttackInterval = math.max(0, tonumber(source.averageAttackInterval) or 0),
                            lastAttackAt = tonumber(source.lastAttackAt) or 0,
                            preferredAttackRange = math.max(0, tonumber(source.preferredAttackRange) or 0),
                            attackSignatures = type(source.attackSignatures) == "table" and source.attackSignatures or {},
                            attackSequence = type(source.attackSequence) == "table" and source.attackSequence or {},
                            attackTransitions = type(source.attackTransitions) == "table" and source.attackTransitions or {},
                            lastAttackSignature = type(source.lastAttackSignature) == "string" and source.lastAttackSignature or nil,
                            repeatAttackCount = math.max(0, tonumber(source.repeatAttackCount) or 0),
                            repeatAttackRate = math.clamp(tonumber(source.repeatAttackRate) or 0, 0, 1),
                            comboOutcomes = type(source.comboOutcomes) == "table" and source.comboOutcomes or {},
                            recentCombos = type(source.recentCombos) == "table" and source.recentCombos or {},
                            recentComboResults = type(source.recentComboResults) == "table" and source.recentComboResults or {},
                            recentM1Lengths = type(source.recentM1Lengths) == "table" and source.recentM1Lengths or {},
                            m1LengthStats = type(source.m1LengthStats) == "table" and source.m1LengthStats or {},
                            recentDodgeDirections = type(source.recentDodgeDirections) == "table" and source.recentDodgeDirections or {},
                            recentSkillSlots = type(source.recentSkillSlots) == "table" and source.recentSkillSlots or {},
                            actionStats = type(source.actionStats) == "table" and source.actionStats or {},
                            defenseStats = type(source.defenseStats) == "table" and source.defenseStats or {},
                            dodgeDirectionStats = type(source.dodgeDirectionStats) == "table" and source.dodgeDirectionStats or {},
                            movementSamples = math.max(0, tonumber(source.movementSamples) or 0),
                            movementStateStats = type(source.movementStateStats) == "table" and source.movementStateStats or {},
                            movementTransitions = type(source.movementTransitions) == "table" and source.movementTransitions or {},
                            movementPatternTransitions = type(source.movementPatternTransitions) == "table" and source.movementPatternTransitions or {},
                            movementSequence = {},
                            movementFacingStats = type(source.movementFacingStats) == "table" and source.movementFacingStats or {},
                            movementLastState = nil,
                            movementLastRange = nil,
                            movementLastAt = 0,
                            movementLastFacing = tostring(source.movementLastFacing or "UNKNOWN"),
                            movementLastAirborne = source.movementLastAirborne == true,
                            movementReversalCount = math.max(0, tonumber(source.movementReversalCount) or 0),
                            movementChangeCount = math.max(0, tonumber(source.movementChangeCount) or 0),
                            movementReversalRate = math.clamp(tonumber(source.movementReversalRate) or 0, 0, 1),
                            movementStopStartCount = math.max(0, tonumber(source.movementStopStartCount) or 0),
                            movementJumpCount = math.max(0, tonumber(source.movementJumpCount) or 0),
                            movementLandingCount = math.max(0, tonumber(source.movementLandingCount) or 0),
                            movementJumpInterval = math.max(0, tonumber(source.movementJumpInterval) or 0),
                            movementLastJumpAt = 0,
                            predictedMovementState = "UNKNOWN",
                            movementPredictionConfidence = 0,
                            movementPredictionSamples = 0,
                            movementPredictionAt = 0,
                            movementPredictionFrom = nil,
                            dashAimLeadTime = math.clamp(tonumber(source.dashAimLeadTime) or config.dashAimLeadDefault, config.dashAimLeadMin, config.dashAimLeadMax),
                            dashAimAttempts = math.max(0, tonumber(source.dashAimAttempts) or 0),
                            dashAimHits = math.max(0, tonumber(source.dashAimHits) or 0),
                            dashAimMisses = math.max(0, tonumber(source.dashAimMisses) or 0),
                            lastGuardFlankSide = math.clamp(tonumber(source.lastGuardFlankSide) or 0, -1, 1),
                            lastSurpriseFlankAt = math.max(0, tonumber(source.lastSurpriseFlankAt) or 0),
                            blockLeadTime = math.clamp(tonumber(source.blockLeadTime) or config.blockLeadDefault, config.blockLeadMin, config.blockLeadMax),
                            lastSeen = tonumber(source.lastSeen) or 0,
                        }
                        profileCount += 1
                    end
                end
                state.log("OPPONENT TENDENCIES LOADED | " .. profileCount .. " profiles")
            end

            if type(data.attackAnimationProfiles) == "table" then
                state.attackAnimationProfiles = {}
                for animationId, source in pairs(data.attackAnimationProfiles) do
                    if type(animationId) == "string" and type(source) == "table" then
                        state.attackAnimationProfiles[animationId] = {
                            observations = math.max(0, tonumber(source.observations) or 0),
                            impactFraction = math.clamp(tonumber(source.impactFraction) or config.attackImpactDefaultFraction, 0.20, 0.90),
                            damageEvents = math.max(0, tonumber(source.damageEvents) or 0),
                        }
                    end
                end
            end

            if type(data.defenseTiming) == "table" then
                state.defenseTiming.leadTime = math.clamp(
                    tonumber(data.defenseTiming.leadTime) or config.blockLeadDefault,
                    config.blockLeadMin,
                    config.blockLeadMax
                )
                state.defenseTiming.confirmedBlocks = math.max(0, tonumber(data.defenseTiming.confirmedBlocks) or 0)
                state.defenseTiming.lateBlocks = math.max(0, tonumber(data.defenseTiming.lateBlocks) or 0)
                state.defenseTiming.unconfirmedBlocks = math.max(0, tonumber(data.defenseTiming.unconfirmedBlocks) or 0)
            end

            if type(data.defenseStats) == "table" then
                for _, name in ipairs({"BLOCK", "DODGE", "COUNTER"}) do
                    local source = data.defenseStats[name]
                    if type(source) == "table" then
                        state.defenseStats[name] = {
                            attempts = tonumber(source.attempts) or 0,
                            successes = tonumber(source.successes) or 0,
                            failures = tonumber(source.failures) or 0,
                            contexts = type(source.contexts) == "table" and source.contexts or {},
                        }
                    end
                end
            end

            if type(data.dodgeDirectionStats) == "table" then
                for _, direction in ipairs({"Left", "Right", "Back"}) do
                    local source = data.dodgeDirectionStats[direction]
                    if type(source) == "table" then
                        state.dodgeDirectionStats[direction] = {
                            attempts = tonumber(source.attempts) or 0,
                            successes = tonumber(source.successes) or 0,
                            failures = tonumber(source.failures) or 0,
                        }
                    end
                end
            end

            if type(data.lossLearning) == "table" then
                local savedLoss = data.lossLearning
                state.lossLearning.damageEvents = tonumber(savedLoss.damageEvents) or 0
                state.lossLearning.deaths = tonumber(savedLoss.deaths) or 0
                state.lossLearning.totalDamage = tonumber(savedLoss.totalDamage) or 0
                state.lossLearning.lastCause = type(savedLoss.lastCause) == "string" and savedLoss.lastCause or "NONE"
                state.lossLearning.lastConfidence = tonumber(savedLoss.lastConfidence) or 0
                state.lossLearning.lastReport = type(savedLoss.lastReport) == "string" and savedLoss.lastReport or "No defeat analyzed yet"
                state.lossLearning.lastFatalEvent = type(savedLoss.lastFatalEvent) == "table" and savedLoss.lastFatalEvent or nil
                state.lossLearning.lastDeathAt = tonumber(savedLoss.lastDeathAt) or 0
                state.lossLearning.recentEvents = type(savedLoss.recentEvents) == "table" and savedLoss.recentEvents or {}
                state.lossLearning.lifeDamage = 0
                state.lossLearning.lifeEvents = {}
                state.lossLearning.lifeEventCount = 0
                state.lossLearning.lifeCauses = {}

                if type(savedLoss.causes) == "table" then
                    for name, defaults in pairs(state.lossLearning.causes) do
                        local source = savedLoss.causes[name]
                        if type(source) == "table" then
                            defaults.count = tonumber(source.count) or 0
                            defaults.damage = tonumber(source.damage) or 0
                        end
                    end
                end

                if type(savedLoss.policies) == "table" then
                    for name, value in pairs(state.lossLearning.policies) do
                        if type(value) == "number" then
                            state.lossLearning.policies[name] = math.clamp(tonumber(savedLoss.policies[name]) or value, 0, 8)
                        end
                    end

                    local savedPolicy = savedLoss.policies.combatPolicy
                    local policy = state.lossLearning.policies.combatPolicy
                    if type(savedPolicy) == "table" and type(policy) == "table" then
                        policy.samples = math.max(0, tonumber(savedPolicy.samples) or 0)
                        local savedActionWeights = type(savedPolicy.actionWeights) == "table" and savedPolicy.actionWeights or {}
                        local savedActionCounts = type(savedPolicy.actionCounts) == "table" and savedPolicy.actionCounts or {}
                        local savedValueWeights = type(savedPolicy.valueWeights) == "table" and savedPolicy.valueWeights or {}
                        for name, value in pairs(policy.actionWeights) do
                            policy.actionWeights[name] = math.clamp(tonumber(savedActionWeights[name]) or value, -2, 2)
                        end
                        for name, value in pairs(policy.actionCounts) do
                            policy.actionCounts[name] = math.max(0, tonumber(savedActionCounts[name]) or value)
                        end
                        for name, value in pairs(policy.valueWeights) do
                            policy.valueWeights[name] = math.clamp(tonumber(savedValueWeights[name]) or value, -2, 2)
                        end
                    end
                end
            end

            state.comboAttemptsTotal = tonumber(data.comboAttemptsTotal) or 0
            state.generatedIndex = tonumber(data.generatedIndex) or 0

            if type(data.comboLab) == "table" then
                state.comboLab.generatedCount = tonumber(data.comboLab.generatedCount) or 0
                state.comboLab.attempts = tonumber(data.comboLab.attempts) or 0
                state.comboLab.hits = tonumber(data.comboLab.hits) or 0
                state.comboLab.nextTemplate = math.clamp(tonumber(data.comboLab.nextTemplate) or 1, 1, 8)
                state.comboLab.mutations = tonumber(data.comboLab.mutations) or 0
                state.comboLab.rewardTotal = tonumber(data.comboLab.rewardTotal)
                if state.comboLab.rewardTotal == nil then
                    state.comboLab.rewardTotal = seedRewardTotal(state.comboLab)
                end
                state.comboLab.playerDamagePenalties = tonumber(data.comboLab.playerDamagePenalties) or 0
                state.comboLab.bestName = tostring(data.comboLab.bestName or "none")
                state.comboLab.bestReward = tonumber(data.comboLab.bestReward) or 0
            end

            state.comboLab.enabled = false
            config.comboLabEnabled = false

            if #combos > 0 then
                state.learnedCombos = combos
                detectLearnedIndex()
                state.log("LOADED COMBOS FROM " .. path)

                if path ~= config.saveFile then
                    saveLearnedCombos()
                end

                return true
            end
        end
    end

    state.log("NO VALID SAVED COMBOS FOUND")
    return false
end

state.getObservedSequenceFingerprint = function(sequence)
    local success, fingerprint = pcall(function()
        return HttpService:JSONEncode({
            recordedAt = sequence.recordedAt,
            damagePercent = sequence.damagePercent,
            animations = sequence.animations,
            timeline = sequence.timeline,
            movementSummary = sequence.movementSummary,
        })
    end)
    if success then return fingerprint end
    return tostring(sequence.recordedAt or "") .. "|" .. table.concat(sequence.animations or {}, ",")
end

state.getComboPersistenceFingerprint = function(combo)
    local success, fingerprint = pcall(function()
        return HttpService:JSONEncode(combo.actions or {})
    end)
    if success then return fingerprint end
    return tostring(combo.name)
end

state.loadGitHubLearningData = function()
    if type(state.githubToken) ~= "string" or state.githubToken == "" then
        return false, "GitHub token is not configured"
    end
    if state.githubSyncBusy then return false, "GitHub is already syncing" end

    state.githubSyncBusy = true
    local importedSequences = 0
    local importedCombos = 0
    local failures = {}

    local function readDocument(fileName)
        local filePath = config.githubDataFolder .. "/" .. fileName
        local encodedPath = filePath:gsub(" ", "%%20")
        local remote, status, message = state.githubRequest(
            "GET",
            "/repos/" .. config.githubOwner .. "/" .. config.githubRepository .. "/contents/" .. encodedPath .. "?ref=" .. config.githubBranch
        )
        if status == 404 then return nil end
        if status ~= 200 or type(remote) ~= "table" or type(remote.content) ~= "string" then
            return nil, message or (fileName .. " could not be read from GitHub")
        end

        local decodeSuccess, contents = pcall(state.base64Decode, remote.content)
        if not decodeSuccess then return nil, "Could not decode " .. fileName end
        local jsonSuccess, document = pcall(function()
            return HttpService:JSONDecode(contents)
        end)
        if not jsonSuccess or type(document) ~= "table" then
            return nil, "Invalid JSON in " .. fileName
        end
        return document
    end

    local behaviorDocument, behaviorError = readDocument("BehaviorProfiles.json")
    if behaviorError then table.insert(failures, behaviorError) end
    if type(behaviorDocument) == "table" and type(behaviorDocument.profiles) == "table" then
        local knownSequences = {}
        for _, profile in pairs(state.behaviorProfiles) do
            if type(profile) == "table" and type(profile.sequences) == "table" then
                for _, sequence in ipairs(profile.sequences) do
                    if type(sequence) == "table" then
                        knownSequences[state.getObservedSequenceFingerprint(sequence)] = true
                    end
                end
            end
        end

        for sourceKey, sourceProfile in pairs(behaviorDocument.profiles) do
            if type(sourceProfile) == "table" and type(sourceProfile.sequences) == "table" then
                local profileKey = "GITHUB:" .. tostring(sourceKey)
                local profile = state.behaviorProfiles[profileKey]

                for _, sequence in ipairs(sourceProfile.sequences) do
                    if type(sequence) == "table" and type(sequence.timeline) == "table" and type(sequence.animations) == "table" then
                        local fingerprint = state.getObservedSequenceFingerprint(sequence)
                        if not knownSequences[fingerprint] then
                            knownSequences[fingerprint] = true
                            if type(profile) ~= "table" then
                                profile = {
                                    playerName = "GitHub shared profile",
                                    qualifiedFights = 0,
                                    totalQualifiedDamagePercent = 0,
                                    animationCounts = {},
                                    animationKindCounts = {},
                                    animationStyleCounts = {},
                                    moveCounts = {},
                                    sequences = {},
                                    averageAnimationGap = math.max(0.04, tonumber(sourceProfile.averageAnimationGap) or 0.18),
                                    averageSequenceLength = 0,
                                    animationIntervals = 0,
                                    movementSamples = 0,
                                    observedDashes = 0,
                                    observedJumps = 0,
                                    shiftLockLikelyOnSamples = 0,
                                    shiftLockLikelyOffSamples = 0,
                                }
                                state.behaviorProfiles[profileKey] = profile
                            end

                            profile.sequences = type(profile.sequences) == "table" and profile.sequences or {}
                            profile.qualifiedFights = (tonumber(profile.qualifiedFights) or 0) + 1
                            profile.totalQualifiedDamagePercent = (tonumber(profile.totalQualifiedDamagePercent) or 0) + math.max(0, tonumber(sequence.damagePercent) or 0)
                            profile.averageSequenceLength = tonumber(profile.averageSequenceLength) or 0
                            profile.averageSequenceLength += (#sequence.animations - profile.averageSequenceLength) / profile.qualifiedFights
                            local movementSummary = type(sequence.movementSummary) == "table" and sequence.movementSummary or {}
                            profile.movementSamples = (tonumber(profile.movementSamples) or 0) + math.max(0, tonumber(movementSummary.movementSamples) or 0)
                            profile.observedDashes = (tonumber(profile.observedDashes) or 0) + math.max(0, tonumber(movementSummary.dashCount) or 0)
                            profile.observedJumps = (tonumber(profile.observedJumps) or 0) + math.max(0, tonumber(movementSummary.jumpCount) or 0)
                            profile.shiftLockLikelyOnSamples = (tonumber(profile.shiftLockLikelyOnSamples) or 0) + math.max(0, tonumber(movementSummary.shiftLockOnSamples) or 0)
                            profile.shiftLockLikelyOffSamples = (tonumber(profile.shiftLockLikelyOffSamples) or 0) + math.max(0, tonumber(movementSummary.shiftLockOffSamples) or 0)
                            local savedSequence = table.clone(sequence)
                            savedSequence.opponent = nil
                            table.insert(profile.sequences, savedSequence)
                            importedSequences += 1
                        end
                    end
                end

                if type(profile) == "table" then
                    while #profile.sequences > 30 do
                        table.remove(profile.sequences, 1)
                    end
                end
            end
        end
    end

    local comboDocument, comboError = readDocument("LearnedCombos.json")
    if comboError then table.insert(failures, comboError) end
    if type(comboDocument) == "table" then
        local previousGood = state.feedbackStats.good
        local previousBad = state.feedbackStats.bad
        local remoteCombos = normalizeCombos(comboDocument)
        state.feedbackStats.good = math.max(previousGood, tonumber(comboDocument.feedback and comboDocument.feedback.good) or 0)
        state.feedbackStats.bad = math.max(previousBad, tonumber(comboDocument.feedback and comboDocument.feedback.bad) or 0)

        local knownCombos = {}
        for _, combo in ipairs(state.learnedCombos) do
            knownCombos[state.getComboPersistenceFingerprint(combo)] = true
        end

        for _, combo in ipairs(remoteCombos) do
            local fingerprint = state.getComboPersistenceFingerprint(combo)
            if not knownCombos[fingerprint] then
                knownCombos[fingerprint] = true
                local baseName = combo.name
                if getComboByName(combo.name) then
                    local suffix = 2
                    combo.name = "GitHub_" .. baseName .. "_" .. suffix
                    while getComboByName(combo.name) do
                        suffix += 1
                        combo.name = "GitHub_" .. baseName .. "_" .. suffix
                    end
                end
                table.insert(state.learnedCombos, combo)
                importedCombos += 1
            end
        end

        if importedCombos > 0 then detectLearnedIndex() end
    end

    state.githubSyncBusy = false

    if importedSequences > 0 then
        saveBehaviorProfiles()
        state.log("GITHUB LEARNING RESTORE | imported " .. importedSequences .. " observed sequences")
    end
    if importedCombos > 0 then
        saveLearnedCombos()
        state.log("GITHUB COMBO RESTORE | imported " .. importedCombos .. " combos")
    end

    if #failures > 0 then
        state.log("GITHUB RESTORE WARNING | " .. table.concat(failures, " | "))
    end

    return true, string.format("Restored %d observed sequences and %d combos", importedSequences, importedCombos)
end

local function copyLearnedCombos()
    local success, contents = pcall(function()
        return HttpService:JSONEncode({
            version = 47,
            combos = state.learnedCombos,
            feedback = state.feedbackStats,
            attackStats = state.attackStats,
            playerAttackStats = state.playerAttackStats,
            npcAttackStats = state.npcAttackStats,
            labAttackStats = state.labAttackStats,
            comboStats = state.comboStats,
            opponentProfiles = state.opponentProfiles,
            attackAnimationProfiles = state.attackAnimationProfiles,
            defenseTiming = state.defenseTiming,
            defenseStats = state.defenseStats,
            dodgeDirectionStats = state.dodgeDirectionStats,
            lossLearning = state.lossLearning,
            comboAttemptsTotal = state.comboAttemptsTotal,
            generatedIndex = state.generatedIndex,
            comboLab = {
                enabled = state.comboLab.enabled,
                generatedCount = state.comboLab.generatedCount,
                attempts = state.comboLab.attempts,
                hits = state.comboLab.hits,
                nextTemplate = state.comboLab.nextTemplate,
                mutations = state.comboLab.mutations,
                rewardTotal = state.comboLab.rewardTotal,
                playerDamagePenalties = state.comboLab.playerDamagePenalties,
                bestName = state.comboLab.bestName,
                bestReward = state.comboLab.bestReward,
            },
            rules = {
                allowSideDashes = config.allowSideDashes,
                skillMaxRanges = config.skillMaxRanges,
                comboLabEnabled = state.comboLab.enabled,
                explorationChance = config.explorationChance,
                groundedComboEnabled = config.groundedComboEnabled,
                groundedComboRange = config.groundedComboRange,
                playerDamagePenalty = config.playerDamagePenalty,
                autoUseAvailableSkills = config.autoUseAvailableSkills,
                autoRun = config.autoRun,
                skillCooldowns = config.skillCooldowns,
                combatPersonality = config.combatPersonality,
                personalityMode = config.personalityMode,
                aggressionLevel = config.aggressionLevel,
            },
        })
    end)

    if not success then
        state.log("CLIPBOARD EXPORT FAILED")
        return false
    end

    local clipboard = setclipboard or toclipboard
    if not clipboard then
        state.log("CLIPBOARD API UNAVAILABLE")
        return false
    end

    local copied = pcall(clipboard, contents)

    if copied then
        state.log("COMBO JSON COPIED | paste into your save file")
        return true
    end

    state.log("CLIPBOARD EXPORT FAILED")
    return false
end

local function recordAction(action, extra)
    if not state.recording then return end

    if #state.recordedActions >= config.maxRecordEvents then
        state.log("RECORDING LIMIT REACHED")
        return
    end

    local now = os.clock()

    if not state.recordingStart then
        state.recordingStart = now
    end

    local at = now - state.recordingStart

    if at > config.maxRecordDuration then
        state.log("RECORDING TIME LIMIT REACHED")
        return
    end

    local event = {
        at = at,
        action = action,
    }

    if extra then
        for key, value in pairs(extra) do
            event[key] = value
        end
    end

    table.insert(state.recordedActions, event)
end

local function finishRecording()
    if #state.recordedActions == 0 then
        state.log("RECORDING EMPTY")
        return
    end

    local actions = cleanActions(state.recordedActions)

    if not actions then
        state.log("RECORDING DISCARDED | fewer than three usable attacks")
        state.recordedActions = {}
        state.recordingStart = nil
        return
    end

    state.learnedIndex += 1

    local trainingTarget = state.target

    table.insert(state.learnedCombos, {
        name = "Learned_" .. state.learnedIndex,
        actions = actions,
        characterStyle = state.getLocalCharacterStyle(),
        score = 0,
        playerScore = 0,
        npcScore = 0,
        playerAverageStunChain = 0,
        playerStunChainSamples = 0,
        npcAverageStunChain = 0,
        npcStunChainSamples = 0,
        labAverageStunChain = 0,
        labStunChainSamples = 0,
        good = 0,
        bad = 0,
        attempts = 0,
        hits = 0,
        misses = 0,
        partial = 0,
        damage = 0,
        timingScale = 1,
        timingSamples = 0,
        timingGood = 0,
        timingBad = 0,
        generated = false,
        finisherType = detectRecordedFinisher(actions),
        downslamCombo = detectRecordedFinisher(actions) == "DOWNSLAM",
        parents = {},
        actionStats = {},
        playerActionStats = {},
        npcActionStats = {},
        labActionStats = {},
        contextStats = {},
        trainedAgainst = state.getTargetType(trainingTarget),
        trainingTarget = trainingTarget and trainingTarget.Name or "Unknown",
        npcAttempts = 0,
        npcHits = 0,
        npcDamage = 0,
        rangeStats = {
            CLOSE = {attempts = 0, hits = 0, damage = 0},
            ENGAGE = {attempts = 0, hits = 0, damage = 0},
            EXTENDED = {attempts = 0, hits = 0, damage = 0},
        },
    })

    state.log(string.format(
        "COMBO SAVED | Learned_%d | actions=%d | finisher=%s | trainedAgainst=%s | target=%s",
        state.learnedIndex,
        #actions,
        detectRecordedFinisher(actions),
        state.getTargetType(trainingTarget),
        trainingTarget and trainingTarget.Name or "Unknown"
    ))

    state.recordedActions = {}
    state.recordingStart = nil
    saveLearnedCombos()
end

state.finishManualComboCapture = function()
    local capture = state.manualComboCapture
    capture.token += 1
    local source = capture.actions
    local trainingTarget = capture.target
    capture.actions = {}
    capture.startedAt = nil
    capture.lastActionAt = 0
    capture.target = nil

    local actions = cleanActions(source)
    if not actions then return end

    state.learnedIndex += 1
    local finisherType = detectRecordedFinisher(actions)

    table.insert(state.learnedCombos, {
        name = "Learned_" .. state.learnedIndex,
        actions = actions,
        manualRecorded = true,
        characterStyle = state.getLocalCharacterStyle(),
        score = 0,
        playerScore = 0,
        npcScore = 0,
        playerAverageStunChain = 0,
        playerStunChainSamples = 0,
        npcAverageStunChain = 0,
        npcStunChainSamples = 0,
        labAverageStunChain = 0,
        labStunChainSamples = 0,
        good = 0,
        bad = 0,
        attempts = 0,
        hits = 0,
        misses = 0,
        partial = 0,
        damage = 0,
        timingScale = 1,
        timingSamples = 0,
        timingGood = 0,
        timingBad = 0,
        generated = false,
        finisherType = finisherType,
        downslamCombo = finisherType == "DOWNSLAM",
        parents = {},
        actionStats = {},
        playerActionStats = {},
        npcActionStats = {},
        labActionStats = {},
        contextStats = {},
        trainedAgainst = state.getTargetType(trainingTarget),
        trainingTarget = trainingTarget and trainingTarget.Name or "Unknown",
        npcAttempts = 0,
        npcHits = 0,
        npcDamage = 0,
        rangeStats = {
            CLOSE = {attempts = 0, hits = 0, damage = 0},
            ENGAGE = {attempts = 0, hits = 0, damage = 0},
            EXTENDED = {attempts = 0, hits = 0, damage = 0},
        },
    })

    state.log(string.format(
        "MANUAL COMBO LEARNED | Learned_%d | actions=%d | target=%s",
        state.learnedIndex,
        #actions,
        trainingTarget and trainingTarget.Name or "Unknown"
    ))
    state.comboSelectionCache = nil
    saveLearnedCombos()
end

state.captureManualComboAction = function(action, extra)
    if state.recording or state.hardTraining.recording then return end

    local target = state.targetAlive(state.target) and state.target or state.cachedTarget
    if not state.targetAlive(target) or state.distTo(target) > config.maxComboDistance then return end

    local now = os.clock()
    local capture = state.manualComboCapture
    if capture.startedAt and (capture.target ~= target or now - capture.lastActionAt > config.manualComboCaptureGap) then
        state.finishManualComboCapture()
    end

    if not capture.startedAt then
        capture.startedAt = now
        capture.target = target
    end

    if #capture.actions >= config.maxRecordEvents then
        state.finishManualComboCapture()
        return
    end

    local event = {at = now - capture.startedAt, action = action}
    if extra then
        for key, value in pairs(extra) do
            event[key] = value
        end
    end
    table.insert(capture.actions, event)
    capture.lastActionAt = now
    capture.token += 1
    local token = capture.token

    task.delay(config.manualComboCaptureGap, function()
        if not state.destroyed and capture.token == token then
            state.finishManualComboCapture()
        end
    end)
end

local function startRecording()
    cancelAutomation()
    state.recordedActions = {}
    state.recordingStart = nil
    state.recordedSpace = false
    state.lastRecordedDash = -math.huge
    state.recording = true
    state.log("RECORDING STARTED | AI PAUSED")
end

local function stopRecording()
    if not state.recording then return end

    if state.recordedSpace then
        recordAction("JumpUp")
        state.recordedSpace = false
    end

    state.recording = false
    state.log("RECORDING STOPPED")
    finishRecording()
end

local function toggleRecording()
    if state.recording then
        stopRecording()
    else
        startRecording()
    end
end

local function comboLabFingerprint(actions, groundedOnly)
    local parts = {groundedOnly and "GROUNDED" or "ANY"}

    for _, action in ipairs(actions) do
        local part = action.action

        if action.action == "Skill" then
            part ..= tostring(action.slot)
        elseif action.action == "M1" then
            if action.airborne then
                part ..= "D"
            elseif action.spaceHeld then
                part ..= "U"
            else
                part ..= "N"
            end
            if action.finisher then part ..= "F" .. action.finisher end
            if action.forceFinisher then part ..= "X" end
        elseif action.action == "Dash" and action.direction == "AdaptiveSide" then
            part ..= "A"
        end

        part ..= "@" .. tostring(math.floor(action.at * 100 + 0.5))
        table.insert(parts, part)
    end

    return table.concat(parts, "-")
end

local function countComboLabCandidates()
    local count = 0
    local untested = 0

    for _, combo in ipairs(state.learnedCombos) do
        if combo.labCandidate then
            count += 1
            if (tonumber(combo.labAttempts) or tonumber(combo.attempts) or 0) == 0 then
                untested += 1
            end
        end
    end

    return count, untested
end

local function getLabComboReward(combo)
    local attempts = tonumber(combo and combo.labAttempts) or 0
    local rewardTotal = tonumber(combo and combo.labRewardTotal)

    local baseReward
    if rewardTotal ~= nil and attempts > 0 then
        baseReward = rewardTotal / attempts
    elseif attempts > 0 then
        local hits = tonumber(combo and combo.labHits) or 0
        baseReward = (hits + 1) / (attempts + 2)
    else
        return 0.5
    end
    local penalties = tonumber(combo and combo.labPlayerDamagePenalties) or 0
    return math.clamp(baseReward - penalties / math.max(attempts, 1) * 0.35, 0, 1)
end

local function getComboPatternKey(combo)
    local pattern = {}

    for _, action in ipairs(combo.actions or {}) do
        if action.action == "M1" then
            pattern[#pattern + 1] = "M" .. (action.finisher and (":" .. action.finisher) or "") .. (action.forceFinisher and "!" or "")
        elseif action.action == "Skill" then
            pattern[#pattern + 1] = "S" .. tostring(action.slot or 0)
        elseif action.action == "Dash" then
            pattern[#pattern + 1] = "D" .. tostring(action.direction or "Forward")
        end
    end

    return table.concat(pattern, ".")
end

local function getLabParentPool()
    local totalAttempts = math.max(state.comboLab.attempts, 1)
    local pool = {}

    for _, combo in ipairs(state.learnedCombos) do
        if #combo.actions >= 3 then
            local attempts = combo.labCandidate and (tonumber(combo.labAttempts) or 0) or (tonumber(combo.npcAttempts) or 0)
            local reward

            if combo.labCandidate then
                reward = getLabComboReward(combo)
            else
                local total = tonumber(combo.npcRewardTotal)
                reward = attempts > 0 and (total and total / attempts or ((tonumber(combo.npcHits) or 0) + 1) / (attempts + 2)) or 0.5
            end

            local exploration = config.explorationUcb * math.sqrt(math.log(totalAttempts + 2) / (attempts + 1))
            table.insert(pool, {combo = combo, value = reward + exploration})
        end
    end

    table.sort(pool, function(a, b) return a.value > b.value end)
    return pool
end

local function chooseLabParent(excludedName)
    local available = {}

    for _, entry in ipairs(getLabParentPool()) do
        if entry.combo.name ~= excludedName then
            table.insert(available, entry.combo)
        end
    end

    if #available == 0 then return nil end
    return available[math.random(1, math.min(4, #available))]
end

local function getComboFinisher(combo)
    local m1Count = 0
    local explicitFinisher

    for _, action in ipairs(combo and combo.actions or {}) do
        if action.action == "M1" then
            m1Count += 1
            if action.finisher and action.finisher ~= "NORMAL" then
                explicitFinisher = explicitFinisher or action.finisher
            elseif m1Count == 4 then
                explicitFinisher = explicitFinisher or (action.airborne and "DOWNSLAM" or action.spaceHeld and "UPPERCUT" or "NORMAL")
            end
            if m1Count >= 4 or action.resetM1Chain then m1Count = 0 end
        elseif action.resetM1Chain then
            m1Count = 0
        end
    end

    return explicitFinisher
end

local function getParentSkills(combo)
    local skills = {}
    for _, action in ipairs(combo and combo.actions or {}) do
        if action.action == "Skill" then table.insert(skills, action) end
    end
    return skills
end

local function copyLabActions(combo)
    local actions = {}
    for _, action in ipairs(combo and combo.actions or {}) do
        if action.action ~= "Dash" or action.direction ~= "Left" and action.direction ~= "Right" then
            table.insert(actions, {
                at = tonumber(action.at) or 0,
                action = action.action,
                slot = action.slot,
                direction = action.direction,
                spaceHeld = action.spaceHeld == true,
                airborne = action.airborne == true,
                finisher = action.finisher,
                forceFinisher = action.forceFinisher == true,
                resetM1Chain = action.resetM1Chain == true,
                fastFollowup = action.fastFollowup == true,
                onlyIfRangeAbove = action.onlyIfRangeAbove,
                avoidTargetState = action.avoidTargetState,
                maxRange = action.maxRange,
                disabled = action.disabled == true,
            })
        end
    end
    return actions
end

local function insertLabSkill(actions, slot, afterM1)
    local insertIndex = #actions + 1
    local m1Count = 0

    if afterM1 <= 0 then
        insertIndex = 1
    else
        for index, action in ipairs(actions) do
            if action.action == "M1" then
                m1Count += 1
                if m1Count >= afterM1 then
                    insertIndex = index + 1
                    break
                end
            end
        end
    end

    local leftTime = insertIndex > 1 and actions[insertIndex - 1].at or 0
    local rightTime = actions[insertIndex] and actions[insertIndex].at or nil

    if rightTime and rightTime - leftTime < config.skillDuplicateWindow + 0.08 then
        for index = insertIndex, #actions do
            actions[index].at += config.skillDuplicateWindow + 0.12
        end
        rightTime = actions[insertIndex].at
    end

    local maxRange = tonumber(config.skillMaxRanges[slot])
    table.insert(actions, insertIndex, {
        at = rightTime and (leftTime + rightTime) * 0.5 or leftTime + 0.18,
        action = "Skill",
        slot = slot,
        maxRange = maxRange and maxRange > 0 and maxRange or nil,
    })
end

local function mutateLabTiming(actions, scale, onlyM1Gaps)
    local previousOld = actions[1] and actions[1].at or 0
    local rebuiltTime = 0
    local previousWasM1 = false

    for index, action in ipairs(actions) do
        local oldTime = action.at
        local gap = index == 1 and 0 or math.max(config.m1DuplicateWindow + 0.02, oldTime - previousOld)
        if index > 1 and (not onlyM1Gaps or action.action == "M1" and previousWasM1) then
            gap = math.clamp(gap * scale, config.m1DuplicateWindow + 0.02, 0.9)
        end
        rebuiltTime += gap
        action.at = rebuiltTime
        previousOld = oldTime
        previousWasM1 = action.action == "M1"
    end
end

local function setLabFinisher(actions, finisher)
    for index = #actions, 1, -1 do
        if actions[index].action == "JumpDown" or actions[index].action == "JumpUp" then
            table.remove(actions, index)
        end
    end

    local m1Count = 0
    local fourthM1
    for _, action in ipairs(actions) do
        if action.action == "M1" then
            m1Count += 1
            action.airborne = false
            action.spaceHeld = false
            if m1Count == 4 then fourthM1 = action end
        end
    end

    if not fourthM1 then return "NORMAL" end
    if finisher == "DOWNSLAM" then
        fourthM1.airborne = true
    elseif finisher == "UPPERCUT" then
        fourthM1.spaceHeld = true
    else
        finisher = "NORMAL"
    end
    return finisher
end

local function buildInheritedActionStats(parent, actions)
    local inherited = {}
    local parentStats = parent and (parent.labCandidate and parent.labActionStats or parent.playerActionStats) or {}
    local m1Count = 0

    for _, action in ipairs(actions) do
        local key
        if action.action == "M1" then
            m1Count += 1
            key = m1Count == 4 and action.airborne and "DOWNSLAM"
                or m1Count == 4 and action.spaceHeld and "UPPERCUT"
                or "M1"
        elseif action.action == "Skill" then
            key = "SKILL_" .. tostring(action.slot)
        end

        if key and not inherited[key] then
            local source = parentStats[key]
            inherited[key] = {
                attempts = 0,
                hits = 0,
                misses = 0,
                damage = 0,
                timingScale = math.clamp(tonumber(source and source.timingScale) or 1, config.adaptiveTimingMin, config.adaptiveTimingMax),
                timingGood = 0,
                timingBad = 0,
                contexts = {},
            }
        end
    end

    return inherited
end

generateComboLabCandidate = function(groundedSlot)
    if state.destroyed or not config.comboLabEnabled or not state.comboLab.enabled then return false end

    state.comboLab.lastGeneratedAt = os.clock()
    local parent = chooseLabParent(nil)
    local donor = chooseLabParent(parent and parent.name or nil)
    local actions = parent and copyLabActions(parent) or {}
    local mutation = parent and "PARENT_MUTATION" or "RANDOM_SEED"
    local finisher = parent and (getComboFinisher(parent) or "NORMAL") or "NORMAL"
    local groundedOnly = config.groundedComboEnabled and (groundedSlot == 2 or groundedSlot == 4)

    if groundedOnly then
        local maxRange = tonumber(config.skillMaxRanges[groundedSlot]) or config.groundedComboRange
        actions = {
            {at = 0, action = "Skill", slot = groundedSlot, maxRange = math.min(maxRange, config.groundedComboRange)},
            {at = 0.32, action = "M1"},
            {at = 0.46, action = "M1"},
            {at = 0.60, action = "M1"},
            {at = 0.74, action = "M1", airborne = true},
        }
        mutation = "GROUNDED_SKILL_" .. tostring(groundedSlot) .. "_DOWNSLAM"
        finisher = "DOWNSLAM"
    elseif not parent then
        local skills = {1, 2, 3, 4}
        for index = #skills, 2, -1 do
            local swap = math.random(1, index)
            skills[index], skills[swap] = skills[swap], skills[index]
        end
        local seedM1Count = math.random(2, 4)
        for index = 1, seedM1Count do
            table.insert(actions, {at = (index - 1) * (math.random(13, 22) / 100), action = "M1"})
        end
        insertLabSkill(actions, skills[1], math.random(1, seedM1Count))
        if math.random() < 0.45 then insertLabSkill(actions, skills[2], math.random(0, seedM1Count)) end
        local roll = math.random()
        finisher = roll < 0.62 and "NORMAL" or roll < 0.81 and "UPPERCUT" or "DOWNSLAM"
    else
        local operation = math.random(1, 13)

        if operation == 1 then
            mutation = "TIMING_MUTATION"
            mutateLabTiming(actions, math.random(84, 116) / 100, false)
        elseif operation == 2 then
            mutation = "SKILL_REPLACEMENT"
            local indices = {}
            for index, action in ipairs(actions) do
                if action.action == "Skill" then table.insert(indices, index) end
            end
            if #indices > 0 then
                local index = indices[math.random(1, #indices)]
                local slot = math.random(1, 4)
                while slot == actions[index].slot do slot = math.random(1, 4) end
                actions[index].slot = slot
                local maxRange = tonumber(config.skillMaxRanges[slot])
                actions[index].maxRange = maxRange and maxRange > 0 and maxRange or nil
            else
                insertLabSkill(actions, math.random(1, 4), math.random(0, 3))
            end
        elseif operation == 3 then
            mutation = "SKILL_INSERTION"
            local used = {}
            for _, action in ipairs(actions) do
                if action.action == "Skill" then used[action.slot] = true end
            end
            local choices = {}
            for slot = 1, 4 do
                if not used[slot] then table.insert(choices, slot) end
            end
            if #choices == 0 then table.insert(choices, math.random(1, 4)) end
            insertLabSkill(actions, choices[math.random(1, #choices)], math.random(0, 3))
        elseif operation == 4 then
            mutation = "SKILL_PRUNING"
            local indices = {}
            for index, action in ipairs(actions) do
                if action.action == "Skill" then table.insert(indices, index) end
            end
            if #indices > 0 then
                table.remove(actions, indices[math.random(1, #indices)])
            else
                insertLabSkill(actions, math.random(1, 4), math.random(0, 3))
            end
        elseif operation == 5 then
            mutation = "SEQUENCE_CROSSOVER"
            local donorSkills = getParentSkills(donor)
            if #donorSkills > 0 then
                local chosen = donorSkills[math.random(1, #donorSkills)]
                local m1Position = 0
                for _, action in ipairs(donor.actions) do
                    if action == chosen then break end
                    if action.action == "M1" then m1Position += 1 end
                end
                insertLabSkill(actions, chosen.slot, math.clamp(m1Position, 0, 4))
            else
                mutateLabTiming(actions, math.random(88, 112) / 100, false)
                mutation = "CROSSOVER_FALLBACK_TIMING"
            end
        elseif operation == 6 then
            mutation = "FINISHER_MUTATION"
            local options = {"NORMAL", "UPPERCUT", "DOWNSLAM"}
            local choices = {}
            for _, value in ipairs(options) do
                if value ~= finisher then table.insert(choices, value) end
            end
            finisher = choices[math.random(1, #choices)]
        elseif operation == 7 then
            mutation = "M1_RHYTHM_MUTATION"
            mutateLabTiming(actions, math.random(82, 118) / 100, true)
        elseif operation == 9 then
            mutation = "SECOND_SKILL_INSERTION"
            local used = {}
            for _, action in ipairs(actions) do
                if action.action == "Skill" then used[action.slot] = true end
            end
            local choices = {}
            for slot = 1, 4 do
                if not used[slot] then table.insert(choices, slot) end
            end
            if #choices > 0 then
                insertLabSkill(actions, choices[math.random(1, #choices)], 3)
            else
                mutateLabTiming(actions, math.random(88, 112) / 100, true)
                mutation = "M1_RHYTHM_MUTATION"
            end
        elseif operation == 10 then
            mutation = "SKILL_ORDER_MUTATION"
            local skillIndices = {}
            for index, action in ipairs(actions) do
                if action.action == "Skill" then table.insert(skillIndices, index) end
            end
            if #skillIndices >= 2 then
                local firstIndex = skillIndices[math.random(1, #skillIndices)]
                local secondIndex = skillIndices[math.random(1, #skillIndices)]
                while secondIndex == firstIndex do
                    secondIndex = skillIndices[math.random(1, #skillIndices)]
                end
                actions[firstIndex].slot, actions[secondIndex].slot = actions[secondIndex].slot, actions[firstIndex].slot
            else
                mutateLabTiming(actions, math.random(88, 112) / 100, true)
                mutation = "M1_RHYTHM_MUTATION"
            end
        elseif operation == 11 then
            mutation = "M1_PRUNING"
            local m1Indices = {}
            for index, action in ipairs(actions) do
                if action.action == "M1" then table.insert(m1Indices, index) end
            end
            if #m1Indices > 2 then
                table.remove(actions, m1Indices[math.random(1, #m1Indices)])
            else
                mutateLabTiming(actions, math.random(86, 114) / 100, true)
                mutation = "M1_RHYTHM_MUTATION"
            end
        elseif operation == 12 then
            mutation = "M1_EXTENSION"
            local m1Indices = {}
            for index, action in ipairs(actions) do
                if action.action == "M1" then table.insert(m1Indices, index) end
            end
            if #m1Indices < 4 then
                local insertIndex = math.random(1, #actions + 1)
                local previousAt = insertIndex > 1 and actions[insertIndex - 1].at or 0
                for index = #actions, insertIndex, -1 do
                    actions[index + 1] = actions[index]
                    actions[index + 1].at += 0.14
                end
                actions[insertIndex] = {at = previousAt + 0.14, action = "M1"}
            else
                mutateLabTiming(actions, math.random(86, 114) / 100, true)
                mutation = "M1_RHYTHM_MUTATION"
            end
        elseif operation == 13 then
            mutation = "INDEPENDENT_RHYTHM_MUTATION"
            local previousAt = actions[1] and actions[1].at or 0
            local rebuiltAt = 0
            for index, action in ipairs(actions) do
                local gap = index == 1 and 0 or math.max(config.m1DuplicateWindow + 0.02, action.at - previousAt)
                if index > 1 then gap *= math.random(84, 118) / 100 end
                rebuiltAt += gap
                previousAt = action.at
                action.at = rebuiltAt
            end
        else
            mutation = "TIMING_AND_SKILL_MUTATION"
            mutateLabTiming(actions, math.random(88, 112) / 100, false)
            local indices = {}
            for index, action in ipairs(actions) do
                if action.action == "Skill" then table.insert(indices, index) end
            end
            local slot = math.random(1, 4)
            if #indices > 0 and math.random() < 0.5 then
                local index = indices[math.random(1, #indices)]
                actions[index].slot = slot
                local maxRange = tonumber(config.skillMaxRanges[slot])
                actions[index].maxRange = maxRange and maxRange > 0 and maxRange or nil
            else
                insertLabSkill(actions, slot, math.random(0, 3))
            end
        end

        if mutation ~= "FINISHER_MUTATION" and math.random() < 0.18 then
            local options = {"NORMAL", "UPPERCUT", "DOWNSLAM"}
            local choices = {}
            for _, value in ipairs(options) do
                if value ~= finisher then table.insert(choices, value) end
            end
            finisher = choices[math.random(1, #choices)]
            mutation ..= "+FINISHER"
        end
    end

    local m1Count = 0
    local hasSkill = false
    for _, action in ipairs(actions) do
        if action.action == "M1" then
            m1Count += 1
        elseif action.action == "Skill" then
            hasSkill = true
        end
    end
    if not hasSkill then
        insertLabSkill(actions, math.random(1, 4), math.min(m1Count, 3))
        mutation ..= "+SKILL_EXTENSION"
    end
    finisher = setLabFinisher(actions, finisher)
    table.sort(actions, function(a, b) return a.at < b.at end)

    local cleaned = cleanActions(actions)
    if not cleaned then
        state.comboLab.lastResult = "candidate rejected | invalid action sequence"
        return false
    end

    local fingerprint = comboLabFingerprint(cleaned, groundedOnly)
    if state.comboLab.seenFingerprints[fingerprint] then
        state.comboLab.lastResult = "candidate rejected | duplicate sequence"
        return false
    end

    state.comboLab.generatedCount += 1
    state.generatedIndex = math.max(state.generatedIndex, state.comboLab.generatedCount)
    local comboName = "Lab_" .. state.comboLab.generatedCount
    local inheritedTimingScale = math.clamp(tonumber(parent and parent.timingScale) or 1, config.adaptiveTimingMin, config.adaptiveTimingMax)

    table.insert(state.learnedCombos, {
        name = comboName,
        actions = cleaned,
        score = 0,
        playerScore = 0,
        npcScore = 0,
        good = 0,
        bad = 0,
        attempts = 0,
        hits = 0,
        misses = 0,
        partial = 0,
        cleanHits = 0,
        damage = 0,
        rewardTotal = 0,
        averageReward = 0,
        timingScale = inheritedTimingScale,
        timingSamples = 0,
        timingGood = 0,
        timingBad = 0,
        generated = true,
        labCandidate = true,
        groundedOnly = groundedOnly,
        labTemplate = state.comboLab.nextTemplate,
        candidateFingerprint = fingerprint,
        labAttempts = 0,
        labHits = 0,
        labDamage = 0,
        labRewardTotal = 0,
        labAverageReward = 0,
        playerDamagePenalties = 0,
        labPlayerDamagePenalties = 0,
        npcPlayerDamagePenalties = 0,
        evolutionType = mutation,
        parents = {parent and parent.name or "Random", donor and donor.name or "Random"},
        inheritedTimingFrom = parent and parent.name or "Global move timing",
        actionStats = {},
        playerActionStats = {},
        npcActionStats = {},
        labActionStats = buildInheritedActionStats(parent, cleaned),
        contextStats = {},
        labContextStats = {},
        labScore = 0,
        playerAverageStunChain = 0,
        playerStunChainSamples = 0,
        npcAverageStunChain = 0,
        npcStunChainSamples = 0,
        labAverageStunChain = 0,
        labStunChainSamples = 0,
        labRangeStats = {
            CLOSE = {attempts = 0, hits = 0, damage = 0, rewardTotal = 0},
            ENGAGE = {attempts = 0, hits = 0, damage = 0, rewardTotal = 0},
            EXTENDED = {attempts = 0, hits = 0, damage = 0, rewardTotal = 0},
        },
        rangeStats = {
            CLOSE = {attempts = 0, hits = 0, damage = 0, rewardTotal = 0},
            ENGAGE = {attempts = 0, hits = 0, damage = 0, rewardTotal = 0},
            EXTENDED = {attempts = 0, hits = 0, damage = 0, rewardTotal = 0},
        },
        npcAttempts = 0,
        npcHits = 0,
        npcDamage = 0,
        npcRewardTotal = 0,
        npcAverageReward = 0,
        npcContextStats = {},
    })

    state.comboLab.seenFingerprints[fingerprint] = true
    state.comboLab.nextTemplate = (state.comboLab.nextTemplate % 8) + 1
    state.comboLab.lastGeneratedAt = os.clock()
    state.comboLab.lastResult = "generated " .. comboName .. " | " .. mutation
    state.comboLab.mutations += parent and 1 or 0

    local candidateCount = countComboLabCandidates()
    while candidateCount > config.comboLabMaxGenerated do
        local removeIndex
        local weakestPriority = math.huge
        for index, combo in ipairs(state.learnedCombos) do
            if combo.labCandidate and combo.name ~= state.lastComboName then
                local attempts = tonumber(combo.labAttempts) or 0
                local protection = attempts < 3 and (3 - attempts) * 0.12 or 0
                local priority = getLabComboReward(combo) + protection
                if priority < weakestPriority then
                    weakestPriority = priority
                    removeIndex = index
                end
            end
        end
        if not removeIndex then break end
        local removed = table.remove(state.learnedCombos, removeIndex)
        if removed and removed.candidateFingerprint then
            state.comboLab.seenFingerprints[removed.candidateFingerprint] = nil
        end
        candidateCount -= 1
    end

    local skillCount = 0
    for _, action in ipairs(cleaned) do
        if action.action == "Skill" then skillCount += 1 end
    end

    state.log(string.format("COMBO LAB GENERATED | %s | mutation=%s | parent=%s | donor=%s | finisher=%s | skills=%d | inheritedTiming=%.2f",
        comboName, mutation, parent and parent.name or "new seed", donor and donor.name or "none", finisher, skillCount, inheritedTimingScale))
    scheduleFeedbackSave()
    return true
end

local function ensureComboLabCandidates()
    if not config.comboLabEnabled or not state.comboLab.enabled then return end

    for _, combo in ipairs(state.learnedCombos) do
        if combo.labCandidate and type(combo.actions) == "table" then
            for index = #combo.actions, 1, -1 do
                local action = combo.actions[index]
                if action.action == "Dash" and (action.direction == "Left" or action.direction == "Right") then
                    table.remove(combo.actions, index)
                end
            end

            local hasSkill = false
            local m1Count = 0
            for _, action in ipairs(combo.actions) do
                if action.action == "M1" then
                    m1Count += 1
                elseif action.action == "Skill" then
                    hasSkill = true
                end
            end
            if not hasSkill then
                insertLabSkill(combo.actions, math.random(1, 4), math.min(m1Count, 3))
                combo.evolutionType = tostring(combo.evolutionType or "LAB") .. "+SKILL_EXTENSION"
            end

            table.sort(combo.actions, function(a, b) return a.at < b.at end)
            combo.candidateFingerprint = comboLabFingerprint(combo.actions, combo.groundedOnly == true)
            state.comboLab.seenFingerprints[combo.candidateFingerprint] = true
        end
    end

    if os.clock() - state.comboLab.lastGeneratedAt < config.comboLabGenerateInterval then return end

    if config.groundedComboEnabled then
        local hasSkill2 = false
        local hasSkill4 = false

        for _, combo in ipairs(state.learnedCombos) do
            if combo.labCandidate and combo.groundedOnly then
                for _, action in ipairs(combo.actions) do
                    if action.action == "Skill" and action.slot == 2 then
                        hasSkill2 = true
                    elseif action.action == "Skill" and action.slot == 4 then
                        hasSkill4 = true
                    end
                end
            end
        end

        if not hasSkill2 then
            generateComboLabCandidate(2)
            return
        end

        if not hasSkill4 then
            generateComboLabCandidate(4)
            return
        end
    end

    local _, untested = countComboLabCandidates()
    if untested >= config.comboLabMinimumUntested then return end

    generateComboLabCandidate()
end

local function getComboStateAffinity(combo, snapshot, labMode, isNPC, opponentProfile)
    local actionContainer
    if labMode and isNPC then
        actionContainer = combo.labActionStats
    elseif isNPC then
        actionContainer = combo.npcActionStats
    else
        actionContainer = combo.playerActionStats
    end
    if type(actionContainer) ~= "table" or type(snapshot) ~= "table" then
        return 0, 0
    end

    local personalActionContainer = opponentProfile and opponentProfile.actionStats
    local totalScore = 0
    local totalWeight = 0
    local sampleCount = 0
    local personalScore = 0
    local personalWeight = 0
    local personalSamples = 0
    local m1Count = 0
    local finisherType = combo.finisherType or detectRecordedFinisher(combo.actions)
    local weights = state.comboStateWeights

    for _, action in ipairs(combo.actions) do
        local key
        if action.action == "M1" then
            m1Count += 1
            if action.finisher then
                key = action.finisher ~= "NORMAL" and action.finisher or "M1"
            else
                key = m1Count == 4 and finisherType ~= "NORMAL" and finisherType or "M1"
            end
            if m1Count >= 4 or action.resetM1Chain then m1Count = 0 end
        elseif action.action == "Skill" then
            key = "SKILL_" .. tostring(action.slot)
            if action.resetM1Chain then m1Count = 0 end
        end

        local metric = key and actionContainer[key]
        local personalMetric = key and personalActionContainer and personalActionContainer[key]
        local victimStates = metric and metric.victimStates
        local personalVictimStates = personalMetric and personalMetric.victimStates

        for dimension, weight in pairs(weights) do
            local stateName = snapshot[dimension]
            if stateName then
                local bucket = victimStates and victimStates[dimension] and victimStates[dimension][stateName]
                local attempts = tonumber(bucket and bucket.attempts) or 0
                if attempts > 0 then
                    local hits = tonumber(bucket.hits) or 0
                    local rate = (hits + 1.5) / (attempts + 3)
                    local confidence = attempts / (attempts + 4)
                    totalScore += ((rate - 0.5) * 2) * confidence * weight
                    totalWeight += weight
                    sampleCount += attempts
                end

                local personalBucket = personalVictimStates and personalVictimStates[dimension]
                    and personalVictimStates[dimension][stateName]
                local personalAttempts = tonumber(personalBucket and personalBucket.attempts) or 0
                if personalAttempts > 0 then
                    local personalHits = tonumber(personalBucket.hits) or 0
                    local personalRate = (personalHits + 1.5) / (personalAttempts + 3)
                    local personalConfidence = personalAttempts / (personalAttempts + 4)
                    personalScore += ((personalRate - 0.5) * 2) * personalConfidence * weight
                    personalWeight += weight
                    personalSamples += personalAttempts
                end
            end
        end
    end

    local baseScore = totalWeight > 0 and totalScore / totalWeight or 0
    if personalWeight > 0 then
        local personalAffinity = personalScore / personalWeight
        local personalConfidence = math.min(0.82, personalSamples / (personalSamples + 8))
        baseScore = baseScore * (1 - personalConfidence) + personalAffinity * personalConfidence
    end

    return math.clamp(baseScore, -1, 1), sampleCount + personalSamples
end
local function getNextCombo(target, distance, requireSkill, dashHitOnly, guardBreakOnly)
    if #state.learnedCombos == 0 then return nil end

    local now = os.clock()
    local isNPC = state.isNPCTarget(target)
    local characterStyle = state.getLocalCharacterStyle()
    local targetMode = state.targetState(target)
    local rangeBucket = state.getRangeBucket(distance)
    local ultimateActive = state.isSaitamaUltimateActive()
    local targetHasRecentEvasive = state.hasRecentTargetEvasive(target)
    local targetProfileKey = state.getTargetProfileKey(target)
    local opponentProfile = targetProfileKey and state.opponentProfiles[targetProfileKey]
    local predictedMovementState, predictedMovementConfidence, predictedMovementSamples = state.getPredictedOpponentMovement(target)
    local predictedAttackSignature, predictedAttackConfidence, predictedAttackInfo, predictedAttackSamples = state.getPredictedOpponentAttack(target)
    local predictedAttackKind = string.upper(tostring(predictedAttackInfo and predictedAttackInfo.animationKind or "UNKNOWN"))
    local cooldownMask = 0

    for slot = 1, 4 do
        if now >= (tonumber(state.cooldowns[slot]) or 0) then
            cooldownMask += 2 ^ (slot - 1)
        end
        if state.ultimateMoveUsedSlots[slot] then
            cooldownMask += 2 ^ (slot + 3)
        end
    end

    local cache = state.comboSelectionCache
    if not isNPC and cache and cache.target == target and cache.character == target.Character
        and cache.expiresAt >= now and cache.requireSkill == (requireSkill == true)
        and cache.dashHitOnly == (dashHitOnly == true) and cache.guardBreakOnly == (guardBreakOnly == true) and cache.rangeBucket == rangeBucket
        and cache.targetMode == targetMode and cache.characterStyle == characterStyle
        and cache.ultimateActive == ultimateActive and cache.targetHasRecentEvasive == targetHasRecentEvasive
        and cache.predictedMovementState == predictedMovementState
        and cache.predictedAttackSignature == predictedAttackSignature
        and cache.cooldownMask == cooldownMask and cache.comboCount == #state.learnedCombos
        and cache.learnedIndex == state.learnedIndex and cache.generatedIndex == state.generatedIndex
        and cache.comboAttemptsTotal == state.comboAttemptsTotal
        and cache.lastComboName == state.lastComboName
        and cache.targetBlocking == state.targetBlocking and cache.targetAttacking == state.targetAttacking
        and cache.targetDodging == (state.targetDodging == true and now <= state.targetDodgeUntil)
        and cache.lastConfirmedDamageAt == state.lastConfirmedDamageAt then
        if dashHitOnly and cache.combo then state.lastDashHitComboName = cache.combo.name end
        return cache.combo, cache.index
    end

    local function rememberCombo(combo, index)
        if not isNPC then
            state.comboSelectionCache = {
                target = target,
                character = target.Character,
                expiresAt = now + 0.10,
                requireSkill = requireSkill == true,
                dashHitOnly = dashHitOnly == true,
                guardBreakOnly = guardBreakOnly == true,
                rangeBucket = rangeBucket,
                targetMode = targetMode,
                characterStyle = characterStyle,
                ultimateActive = ultimateActive,
                targetHasRecentEvasive = targetHasRecentEvasive,
                predictedMovementState = predictedMovementState,
                predictedAttackSignature = predictedAttackSignature,
                cooldownMask = cooldownMask,
                comboCount = #state.learnedCombos,
                learnedIndex = state.learnedIndex,
                generatedIndex = state.generatedIndex,
                comboAttemptsTotal = state.comboAttemptsTotal,
                lastComboName = state.lastComboName,
                targetBlocking = state.targetBlocking,
                targetAttacking = state.targetAttacking,
                targetDodging = state.targetDodging == true and now <= state.targetDodgeUntil,
                lastConfirmedDamageAt = state.lastConfirmedDamageAt,
                combo = combo,
                index = index,
            }
        end
        return combo, index
    end

    local comboIndex = state.comboSelectionIndex
    if comboIndex.source ~= state.learnedCombos or comboIndex.count ~= #state.learnedCombos
        or comboIndex.learnedIndex ~= state.learnedIndex or comboIndex.generatedIndex ~= state.generatedIndex
        or comboIndex.style ~= characterStyle then
        local entries = {}
        for index, combo in ipairs(state.learnedCombos) do
            if not combo.characterStyle or combo.characterStyle == characterStyle then
                local openingM1Count = 0
                for _, action in ipairs(combo.actions) do
                    if action.action == "Skill" then break end
                    if action.action == "M1" then openingM1Count += 1 end
                end
                entries[#entries + 1] = {combo = combo, index = index, openingM1Count = openingM1Count}
            end
        end
        comboIndex.source = state.learnedCombos
        comboIndex.count = #state.learnedCombos
        comboIndex.learnedIndex = state.learnedIndex
        comboIndex.generatedIndex = state.generatedIndex
        comboIndex.style = characterStyle
        comboIndex.entries = entries
    end

    local comboEntries = comboIndex.entries
    local candidates = {}
    local bestCombo = nil
    local bestIndex = nil
    local bestScore = -math.huge
    local bestAttempts = math.huge
    local candidateCount = 0
    local skillInfoCache = {}
    local context = state.getLearningContext(target)
    local labMode = config.comboLabEnabled and state.comboLab.enabled and config.comboLabNpcOnly
    local totalAttempts = 0
    for _, entry in ipairs(comboEntries) do
        local combo = entry.combo
        totalAttempts += labMode and isNPC and (tonumber(combo.labAttempts) or 0)
            or isNPC and (tonumber(combo.npcAttempts) or 0)
            or (tonumber(combo.playerAttempts) or 0)
    end
    totalAttempts = math.max(totalAttempts, 1)
    local victimSnapshot = getVictimStateSnapshot(target)
    local combatState = state.getOpponentCombatState(target, distance)
    local shortenBias = tonumber(state.lossLearning.policies.shortenCombos) or 0
    local spentOpponentMoves = state.getOpponentSpentMoveCount(target)
    local styleDelays = config.skillFollowupDelays[characterStyle]
    local bypassSlots = animationDetection.blockBypassSlots[characterStyle] or {}
    local readySkillInRange = false
    if config.autoUseAvailableSkills then
        for slot = 1, 4 do
            local readyAt = tonumber(state.cooldowns[slot]) or 0
            if state.isCharacterSkillAllowed(slot, false) and now >= readyAt
                and distance <= state.getSkillMaxRange(slot) + 0.35
                and (state.targetBlocking ~= true or bypassSlots[slot] == true) then
                readySkillInRange = true
                break
            end
        end
    end
    local grounded = targetMode ~= "airborne"
    local prioritizeGroundedOnly = config.groundedComboEnabled and targetMode == "downed"

    for _, comboEntry in ipairs(comboEntries) do
        local combo = comboEntry.combo
        local index = comboEntry.index
        local hasSkill = false
        local skillReady = true
        local skillCount = 0
        local cooldownCommitment = 0
        local hasSideDash = false
        local hasLeftDash = false
        local hasRightDash = false
        local hasForwardDash = false
        local firstAction = combo.actions[1]
        local firstActionAt = firstAction and tonumber(firstAction.at) or 0
        local lastActionAt = combo.actions[#combo.actions] and tonumber(combo.actions[#combo.actions].at) or firstActionAt
        local comboDuration = math.max(0, lastActionAt - firstActionAt)
        local usableSkillCount = 0
        local usableBypassSkillCount = 0
        local hasBlockBypass = false
        local skillStyleAllowed = true
        local skillDelayOffset = 0

        for actionIndex, action in ipairs(combo.actions) do
            if action.action == "Skill" then
                hasSkill = true
                skillCount += 1
                local slot = tonumber(action.slot)
                local skillInfo = slot and skillInfoCache[slot]
                if slot and not skillInfo then
                    skillInfo = {
                        allowed = state.isCharacterSkillAllowed(slot, false),
                        readyAt = tonumber(state.cooldowns[slot]) or math.huge,
                        range = state.getSkillMaxRange(slot),
                        cooldown = tonumber(config.skillCooldowns[slot]) or 15,
                    }
                    skillInfoCache[slot] = skillInfo
                end
                if not skillInfo or not skillInfo.allowed then
                    skillStyleAllowed = false
                end
                local readyAt = skillInfo and skillInfo.readyAt or math.huge
                local skillRange = skillInfo and skillInfo.range or 0
                local cooldown = skillInfo and skillInfo.cooldown or 15
                local actionOffset = math.max(0, (tonumber(action.at) or firstActionAt) - firstActionAt) + skillDelayOffset
                local readyByAction = readyAt <= now + actionOffset + 0.08
                local rangeByAction = distance <= skillRange + math.min(3, actionOffset * 4) + 0.5
                cooldownCommitment += math.clamp(cooldown / 45, 0, 1)

                if config.autoUseAvailableSkills and slot and readyByAction and rangeByAction then
                    usableSkillCount += 1
                    if bypassSlots[slot] then
                        usableBypassSkillCount += 1
                    end
                end
                if bypassSlots[slot] then
                    hasBlockBypass = true
                end

                if actionIndex == 1 and (not config.autoUseAvailableSkills or not slot or not readyByAction or not rangeByAction) then
                    skillReady = false
                end
                skillDelayOffset += tonumber(styleDelays and styleDelays[slot]) or config.skillFollowupGap
            elseif action.action == "Dash" then
                if action.direction == "Left" or action.direction == "Right" then
                    hasSideDash = true
                    if action.direction == "Left" then hasLeftDash = true end
                    if action.direction == "Right" then hasRightDash = true end
                elseif (action.direction or "Forward") == "Forward" then
                    hasForwardDash = true
                end
            end
        end

        local candidateAllowed
        if labMode then
            candidateAllowed = isNPC and combo.labCandidate == true
                or not isNPC and combo.labCandidate == true and combo.groundedOnly == true
        else
            candidateAllowed = true
        end

        if (tonumber(combo.retiredUntil) or 0) > os.time() then
            candidateAllowed = false
        end

        if dashHitOnly then
            candidateAllowed = candidateAllowed and combo.dashHitRoute == true
        elseif combo.dashHitRoute == true then
            candidateAllowed = false
        end

        if combo.ultimateOnly then
            candidateAllowed = candidateAllowed and ultimateActive
                and (not combo.requiresEnemyEvasive or targetHasRecentEvasive)
                and (not combo.ultimateSlot or not state.ultimateMoveUsedSlots[combo.ultimateSlot])
        end

        if (combo.downslamCombo or combo.finisherType == "DOWNSLAM") and targetMode ~= "airborne" then
            candidateAllowed = false
        end

        if not skillStyleAllowed then
            candidateAllowed = false
        end

        if guardBreakOnly and (not hasBlockBypass or not firstAction or firstAction.action ~= "Skill"
            or not bypassSlots[tonumber(firstAction.slot)]) then
            candidateAllowed = false
        end

        local fastSkillStarterAllowed = dashHitOnly or guardBreakOnly or combo.ultimateOnly or combo.manualRecorded == true
            or combo.tacticalRole == "GUARD_BREAK" and state.targetBlocking == true
            or combo.tacticalRole == "PUNISH" and (combatState == "RECOVERING"
                or combatState == "GUARD_RECOVERY" or now <= state.counterOpportunityUntil)
        if not isNPC and hasSkill and (comboEntry.openingM1Count or 0) < config.minimumM1BeforeComboSkill
            and not fastSkillStarterAllowed then
            candidateAllowed = false
        end

        if combo.ultimateOnly then
            for _, action in ipairs(combo.actions) do
                if action.action == "Skill" and action.slot == combo.ultimateSlot then
                    skillReady = ultimateActive and not state.ultimateMoveUsedSlots[action.slot]
                end
            end
        end

        if combo.groundedOnly and (not config.groundedComboEnabled or not grounded or distance > config.groundedComboRange) then
            candidateAllowed = false
        end

        if prioritizeGroundedOnly and not combo.groundedOnly then
            candidateAllowed = false
        end

        if candidateAllowed and skillReady and #combo.actions >= 3
            and (not labMode or hasSkill and usableSkillCount > 0)
            and (not requireSkill or hasSkill and usableSkillCount > 0)
            and (not guardBreakOnly or usableBypassSkillCount > 0) then
            local contextSource = labMode and isNPC and combo.labContextStats
                or isNPC and combo.npcContextStats
                or combo.playerContextStats
            local contextStats = contextSource and contextSource[context]
            local attempts = tonumber(contextStats and contextStats.attempts) or 0
            local rewardTotal = tonumber(contextStats and contextStats.rewardTotal)
            local meanReward

            if attempts > 0 and rewardTotal then
                meanReward = rewardTotal / attempts
            else
                attempts = labMode and (tonumber(combo.labAttempts) or 0)
                    or isNPC and (tonumber(combo.npcAttempts) or 0)
                    or (tonumber(combo.playerAttempts) or 0)
                if isNPC and not labMode then
                    meanReward = tonumber(combo.npcAverageReward) or 0.42
                elseif labMode and isNPC then
                    meanReward = getLabComboReward(combo)
                else
                    meanReward = 0.42
                end
            end

            local recentOutcomes = labMode and isNPC and combo.labRecentOutcomes
                or isNPC and combo.npcRecentOutcomes
                or combo.playerRecentOutcomes
            local recentRewardTotal = 0
            local recentWeightTotal = 0
            local recentCount = 0

            if type(recentOutcomes) == "table" then
                for sampleIndex = #recentOutcomes, math.max(1, #recentOutcomes - 23), -1 do
                    local sample = recentOutcomes[sampleIndex]
                    if type(sample) == "table" and sample.context == context then
                        recentCount += 1
                        local weight = 1 / math.pow(recentCount, 0.35)
                        recentRewardTotal += (tonumber(sample.reward) or 0) * weight
                        recentWeightTotal += weight
                    end
                end
            end

            local effectiveAttempts = attempts
            if recentCount >= 2 and recentWeightTotal > 0 then
                local recentReward = recentRewardTotal / recentWeightTotal
                meanReward = meanReward * 0.30 + recentReward * 0.70
                effectiveAttempts = math.min(attempts, recentCount)
            end

            local explorationScale = isNPC and 1 or 0.62
            local ucb = config.explorationUcb * explorationScale * math.sqrt(math.log(totalAttempts + 2) / (effectiveAttempts + 1))
            local rangeSource = labMode and isNPC and combo.labRangeStats
                or isNPC and combo.npcRangeStats
                or combo.playerRangeStats
            local rangeStats = rangeSource and rangeSource[rangeBucket]
            local rangeAttempts = tonumber(rangeStats and rangeStats.attempts) or 0
            local rangeReward = tonumber(rangeStats and rangeStats.rewardTotal)
            if rangeAttempts > 0 and rangeReward then
                meanReward = meanReward * 0.65 + (rangeReward / rangeAttempts) * 0.35
            end

            local learnedScore = labMode and isNPC and combo.labScore
                or isNPC and combo.npcScore
                or combo.playerScore
            local learnedStunChain = labMode and isNPC and combo.labAverageStunChain
                or isNPC and combo.npcAverageStunChain
                or combo.playerAverageStunChain
            local stateAffinity = getComboStateAffinity(combo, victimSnapshot, labMode, isNPC, opponentProfile)
            local score = meanReward + ucb
                + (math.clamp(tonumber(learnedScore) or 0, -10, 10) * 0.004)
                + stateAffinity * config.adaptiveStateScoreWeight
            if readySkillInRange then
                score += hasSkill and 0.08 or -0.15
            end
            if combo.manualRecorded == true then
                score += 0.14
            end
            local actionWeights = state.lossLearning.policies.combatPolicy.actionWeights
            score += math.clamp(tonumber(actionWeights.ATTACK) or 0, -2, 2) * 0.035
            if state.currentPolicyAction == "PUNISH" then
                score += combo.tacticalRole == "PUNISH" and 0.14 or -0.025
            elseif state.currentPolicyAction == "DEFEND" then
                score -= 0.075
            end

            if combo.characterStyle and combo.characterStyle == characterStyle then
                score += 0.12
            elseif characterStyle and not combo.characterStyle then
                score -= 0.015
            end

            if state.evasiveTarget == target and now <= state.evasiveReassessUntil
                and (combatState == "RECOVERING" or combatState == "GUARD_RECOVERY" or combatState == "STUNNED") then
                score += combo.tacticalRole == "PUNISH" and 0.22 or 0.12
            end

            if combatState == "BLOCKING" then
                score += combo.tacticalRole == "GUARD_BREAK" and 0.28 or skillCount > 0 and 0.08 or -0.24
                if hasSideDash then score += 0.055 end
            elseif combatState == "RECOVERING" or combatState == "GUARD_RECOVERY" then
                score += comboDuration <= 0.9 and 0.18 or 0.035
                if combo.tacticalRole == "PUNISH" then score += 0.14 end
                if firstAction and firstAction.action == "M1" then score += 0.045 end
            elseif combatState == "STUNNED" then
                score += comboDuration <= 1.15 and 0.20 or -0.035
                score += math.clamp(tonumber(learnedStunChain) or 0, 0, 1) * 0.20
                if hasSideDash or hasForwardDash then score -= 0.12 end
                if combo.tacticalRole == "PUNISH" then score += 0.06 end
            elseif combatState == "ATTACKING" then
                score -= math.clamp(math.max(0, comboDuration - 0.55) * 0.08, 0, 0.14)
                score -= math.clamp(cooldownCommitment * 0.035, 0, 0.10)
                if hasSideDash then score += 0.035 end
            elseif combatState == "DODGING" then
                score -= 0.18
                if hasSideDash or hasForwardDash then score += 0.08 end
            elseif combatState == "RETREATING" then
                if hasForwardDash then score += 0.09 end
                if skillCount > 0 then score += 0.025 end
            elseif combatState == "STRAFING" then
                if hasSideDash then score += 0.075 end
            elseif combatState == "APPROACHING" then
                score += comboDuration <= 0.85 and 0.055 or -0.025
                if hasSideDash then score += 0.025 end
            elseif combatState == "AIRBORNE" then
                if combo.finisherType == "DOWNSLAM" or combo.downslamCombo then score += 0.16 end
            elseif combatState == "DOWNED" then
                if combo.groundedOnly then score += 0.16 end
            end

            if combatState == "NEUTRAL" then
                score -= math.clamp(cooldownCommitment * 0.025, 0, 0.08)
            end

            score += math.clamp(spentOpponentMoves * 0.025, 0, 0.12)

            if opponentProfile then
                local outcome = opponentProfile.comboOutcomes and opponentProfile.comboOutcomes[combo.name]
                local opponentScopeKey = labMode and isNPC and "LAB" or isNPC and "NPC" or "PLAYER"
                local scopedOutcome = outcome and outcome.scopes and outcome.scopes[opponentScopeKey]
                if not scopedOutcome and not isNPC then scopedOutcome = outcome end
                local contextOutcome = scopedOutcome and scopedOutcome.contexts and scopedOutcome.contexts[context]
                local contextAttempts = tonumber(contextOutcome and contextOutcome.attempts) or 0
                if contextAttempts < 2 then contextOutcome = scopedOutcome end
                local opponentAttempts = tonumber(contextOutcome and contextOutcome.attempts) or 0
                if opponentAttempts > 0 then
                    local opponentReward = (tonumber(contextOutcome.rewardTotal) or 0) / opponentAttempts
                    local opponentPunishRate = (tonumber(contextOutcome.punished) or 0) / opponentAttempts
                    local blockedRate = (tonumber(contextOutcome.blocked) or 0) / opponentAttempts
                    local dodgedRate = (tonumber(contextOutcome.dodged) or 0) / opponentAttempts
                    local retaliatedRate = (tonumber(contextOutcome.retaliated) or 0) / opponentAttempts
                    local confidence = opponentAttempts / (opponentAttempts + 3)
                    score += (opponentReward - meanReward) * 1.05 * confidence
                    score -= opponentPunishRate * 0.48 * confidence
                    score -= (blockedRate * 0.22 + dodgedRate * 0.24 + retaliatedRate * 0.12) * confidence
                end

                local recentRewardTotal = 0
                local recentPunishedTotal = 0
                local recentBlockedTotal = 0
                local recentDodgedTotal = 0
                local recentRetaliatedTotal = 0
                local recentWeightTotal = 0
                local recentSamples = 0
                local recentComboResults = type(opponentProfile.recentComboResults) == "table" and opponentProfile.recentComboResults or {}
                for resultIndex = #recentComboResults, 1, -1 do
                    local recentResult = recentComboResults[resultIndex]
                    if recentResult.name == combo.name
                        and (recentResult.scope == nil or recentResult.scope == opponentScopeKey)
                        and (recentResult.context == context or recentSamples >= 4) then
                        local age = math.max(0, os.time() - (tonumber(recentResult.time) or os.time()))
                        local weight = math.exp(-age / 75)
                        recentRewardTotal += (tonumber(recentResult.reward) or 0) * weight
                        recentPunishedTotal += (recentResult.punished == true and 1 or 0) * weight
                        recentBlockedTotal += (recentResult.blocked == true and 1 or 0) * weight
                        recentDodgedTotal += (recentResult.dodged == true and 1 or 0) * weight
                        recentRetaliatedTotal += (recentResult.retaliated == true and 1 or 0) * weight
                        recentWeightTotal += weight
                        recentSamples += 1
                        if recentSamples >= 8 then break end
                    end
                end
                if recentSamples >= 2 and recentWeightTotal > 0 then
                    local recentConfidence = recentSamples / (recentSamples + 3)
                    local recentReward = recentRewardTotal / recentWeightTotal
                    local recentPunishRate = recentPunishedTotal / recentWeightTotal
                    local recentBlockedRate = recentBlockedTotal / recentWeightTotal
                    local recentDodgedRate = recentDodgedTotal / recentWeightTotal
                    local recentRetaliatedRate = recentRetaliatedTotal / recentWeightTotal
                    score += (recentReward - meanReward) * 0.62 * recentConfidence
                    score -= recentPunishRate * 0.28 * recentConfidence
                    score -= (recentBlockedRate * 0.14 + recentDodgedRate * 0.16 + recentRetaliatedRate * 0.08) * recentConfidence
                end

                local repeatCount = 0
                local patternRepeatCount = 0
                local patternKey = getComboPatternKey(combo)
                for _, recent in ipairs(opponentProfile.recentCombos or {}) do
                    local age = now - (tonumber(recent.time) or 0)
                    if age >= 0 and age <= config.comboRepeatWindow then
                        if recent.name == combo.name then repeatCount += 1 end
                        if recent.pattern == patternKey then patternRepeatCount += 1 end
                    end
                end
                score -= math.min(0.90, repeatCount * config.comboRepeatPenalty * 1.2)
                score -= math.min(0.82, patternRepeatCount * 0.36)

                if (tonumber(opponentProfile.repeatAttackRate) or 0) >= 0.34 and comboDuration <= 1.0 then
                    score += 0.06
                end
                if (tonumber(opponentProfile.blocking) or 0) >= 0.45 and hasSkill then
                    score += 0.035
                end
                if (tonumber(opponentProfile.retreating) or 0) >= 0.45 and hasForwardDash then
                    score += 0.04
                end
                if (tonumber(opponentProfile.strafing) or 0) >= 0.45 and hasSideDash then
                    score += 0.035
                end
                if (tonumber(opponentProfile.attackFrequency) or 0) >= 0.65 then
                    score -= math.clamp(math.max(0, comboDuration - 0.75) * 0.035, 0, 0.12)
                end

                local movementState = state.getTargetMovementState(target)
                if movementState == "UNKNOWN" then movementState = opponentProfile.movementLastState or "UNKNOWN" end
                local movementOutcome = outcome and outcome.movementContexts and outcome.movementContexts[movementState]
                local movementAttempts = tonumber(movementOutcome and movementOutcome.attempts) or 0
                if movementAttempts >= 0.75 then
                    local movementConfidence = movementAttempts / (movementAttempts + 2.5)
                    local movementReward = (tonumber(movementOutcome.rewardTotal) or 0) / movementAttempts
                    local movementPunishRate = (tonumber(movementOutcome.punished) or 0) / movementAttempts
                    local movementBlockedRate = (tonumber(movementOutcome.blocked) or 0) / movementAttempts
                    local movementDodgedRate = (tonumber(movementOutcome.dodged) or 0) / movementAttempts
                    score += (movementReward - meanReward) * 0.52 * movementConfidence
                    score -= movementPunishRate * 0.24 * movementConfidence
                    score -= (movementBlockedRate * 0.12 + movementDodgedRate * 0.16) * movementConfidence
                end

                local movementState = tostring(predictedMovementState or opponentProfile.predictedMovementState or "UNKNOWN")
                local predictionConfidence = math.max(tonumber(predictedMovementConfidence) or 0, tonumber(opponentProfile.movementPredictionConfidence) or 0)
                local reversalRate = tonumber(opponentProfile.movementReversalRate) or 0
                if predictionConfidence >= 0.54 and predictedMovementSamples >= 2 then
                    if movementState == "RETREATING" and hasForwardDash then
                        score += 0.09 * predictionConfidence
                    elseif movementState == "STRAFE_LEFT" then
                        if hasForwardDash then score += 0.045 * predictionConfidence end
                        if hasRightDash then score += 0.055 * predictionConfidence end
                    elseif movementState == "STRAFE_RIGHT" then
                        if hasForwardDash then score += 0.045 * predictionConfidence end
                        if hasLeftDash then score += 0.055 * predictionConfidence end
                    elseif movementState == "APPROACHING" and combo.tacticalRole == "PUNISH" then
                        score += 0.09 * predictionConfidence
                    elseif movementState == "STATIONARY" and reversalRate >= 0.28 and combo.tacticalRole == "PUNISH" then
                        score += 0.055 * predictionConfidence
                    end
                end

                if predictedAttackSignature and predictedAttackSamples >= 2.5 and predictedAttackConfidence >= 0.54 then
                    local attackConfidence = math.clamp(predictedAttackConfidence, 0, 1)
                    if predictedAttackKind == "M1" then
                        if combo.tacticalRole == "PUNISH" then score += 0.16 * attackConfidence end
                        if comboDuration <= 0.95 then score += 0.055 * attackConfidence end
                        if comboDuration > 1.6 then score -= 0.045 * attackConfidence end
                    elseif predictedAttackKind ~= "UNKNOWN" then
                        if combo.tacticalRole == "PUNISH" then score += 0.18 * attackConfidence end
                        if comboDuration <= 1.1 then score += 0.045 * attackConfidence end
                    end
                end
            end

            if shortenBias > 0 then
                score -= math.clamp(shortenBias * math.max(0, comboDuration - 0.8) * 0.012, 0, 0.18)
            end
            if combo.groundedOnly and grounded then
                score += context == "DOWNED" and 0.45 or 0.18
            end
            if combo.downslamCombo then
                score += context == "AIRBORNE" and 0.38 or 0.06
            end
            if context == "DOWNED" and combo.groundedOnly and not hasSkill then
                score += 0.28
            end
            if attempts == 0 and isNPC then
                score += 0.06
            end
            if combo.name == state.lastComboName then
                local repeatAge = math.max(0, now - (tonumber(state.lastComboEnd) or 0))
                score -= math.max(0.06, 0.30 - repeatAge * 0.18)
            end
            if dashHitOnly and combo.name == state.lastDashHitComboName then
                score -= 0.42
            end

            if state.opponentStrategy == "PUNISH_PATTERN" or state.opponentStrategy == "PREDICT_M1_CHAIN"
                or state.opponentStrategy == "PREDICT_SPECIAL" then
                if combo.tacticalRole == "PUNISH" then score += 0.16 end
                if comboDuration <= 0.9 then score += 0.045 end
                if state.opponentStrategy == "PREDICT_SPECIAL" and combo.tacticalRole == "PUNISH" then
                    score += 0.06
                end
            end

            score += math.clamp(tonumber(learnedStunChain) or 0, 0, 1) * 0.12
            if not isNPC and (comboEntry.openingM1Count or 0) >= config.minimumM1BeforeComboSkill then
                score += 0.075
            end
            candidateCount += 1

            candidates[#candidates + 1] = {combo = combo, index = index, attempts = attempts, score = score}

            if not bestCombo or score > bestScore or score == bestScore and attempts < bestAttempts then
                bestCombo = combo
                bestIndex = index
                bestScore = score
                bestAttempts = attempts
            end
        end
    end

    if candidateCount == 0 then
        if guardBreakOnly then
            return rememberCombo(nil, nil)
        end
        if config.comboLabEnabled and state.comboLab.enabled and config.comboLabNpcOnly and isNPC then
            return rememberCombo(nil, nil)
        end

        local fallbackCandidates = {}
        for _, comboEntry in ipairs(comboEntries) do
            local combo = comboEntry.combo
            local index = comboEntry.index
            local groundedAllowed = not combo.groundedOnly or config.groundedComboEnabled and grounded and distance <= config.groundedComboRange
            local contextAllowed = not prioritizeGroundedOnly or combo.groundedOnly == true
            local notRetired = (tonumber(combo.retiredUntil) or 0) <= os.time()
            local dashRouteAllowed = dashHitOnly and combo.dashHitRoute == true or not dashHitOnly and combo.dashHitRoute ~= true
            local skillsReady = true
            local hasSkill = false
            local usableSkillCount = 0
            local usableBypassSkillCount = 0
            local hasBlockBypass = false
            local openingM1Count = comboEntry.openingM1Count or 0
            local firstActionAt = combo.actions[1] and tonumber(combo.actions[1].at) or 0
            local skillDelayOffset = 0

            for actionIndex, action in ipairs(combo.actions) do
                if action.action == "Skill" then
                    hasSkill = true
                    local slot = tonumber(action.slot)
                    local readyAt = slot and state.cooldowns[slot] or math.huge
                    local skillRange = slot and state.getSkillMaxRange(slot) or 0
                    local actionOffset = math.max(0, (tonumber(action.at) or firstActionAt) - firstActionAt) + skillDelayOffset
                    local readyByAction = readyAt <= now + actionOffset + 0.08
                    local rangeByAction = distance <= skillRange + math.min(3, actionOffset * 4) + 0.5

                    if config.autoUseAvailableSkills and slot and readyByAction and rangeByAction then
                        usableSkillCount += 1
                        if bypassSlots[slot] then
                            usableBypassSkillCount += 1
                        end
                    end
                    if bypassSlots[slot] then
                        hasBlockBypass = true
                    end

                    if actionIndex == 1 and (not config.autoUseAvailableSkills or not slot or not readyByAction or not rangeByAction) then
                        skillsReady = false
                    end
                    skillDelayOffset += tonumber(styleDelays and styleDelays[slot]) or config.skillFollowupGap
                end
            end

            local fastSkillStarterAllowed = dashHitOnly or combo.ultimateOnly or combo.manualRecorded == true
                or combo.tacticalRole == "GUARD_BREAK" and state.targetBlocking == true
                or combo.tacticalRole == "PUNISH" and (combatState == "RECOVERING"
                    or combatState == "GUARD_RECOVERY" or now <= state.counterOpportunityUntil)
            local openerAllowed = isNPC or not hasSkill or openingM1Count >= config.minimumM1BeforeComboSkill
                or fastSkillStarterAllowed
            if notRetired and #combo.actions >= 3 and groundedAllowed and contextAllowed and dashRouteAllowed and skillsReady
                and openerAllowed and (not guardBreakOnly or hasBlockBypass and usableBypassSkillCount > 0)
                and (not requireSkill or hasSkill and usableSkillCount > 0) then
                local isLabCandidate = labMode and isNPC and combo.labCandidate == true
                local attempts = isLabCandidate and (tonumber(combo.labAttempts) or 0)
                    or isNPC and (tonumber(combo.npcAttempts) or 0)
                    or (tonumber(combo.playerAttempts) or 0)
                local reward
                if isLabCandidate then
                    reward = attempts > 0 and (tonumber(combo.labAverageReward) or 0.42) or getLabComboReward(combo)
                elseif isNPC then
                    reward = attempts > 0 and (tonumber(combo.npcAverageReward) or 0.42) or 0.42
                else
                    reward = attempts > 0 and (tonumber(combo.playerAverageReward) or 0.42) or 0.42
                end
                local opponentOutcome = opponentProfile and opponentProfile.comboOutcomes and opponentProfile.comboOutcomes[combo.name]
                local opponentScopeKey = labMode and isNPC and "LAB" or isNPC and "NPC" or "PLAYER"
                local scopedOutcome = opponentOutcome and opponentOutcome.scopes and opponentOutcome.scopes[opponentScopeKey]
                if not scopedOutcome and not isNPC then scopedOutcome = opponentOutcome end
                local opponentContext = scopedOutcome and scopedOutcome.contexts and scopedOutcome.contexts[context]
                if (tonumber(opponentContext and opponentContext.attempts) or 0) < 2 then
                    opponentContext = scopedOutcome
                end
                local opponentAttempts = tonumber(opponentContext and opponentContext.attempts) or 0
                local personalizedReward = reward
                if opponentAttempts > 0 then
                    local opponentReward = (tonumber(opponentContext.rewardTotal) or 0) / opponentAttempts
                    local opponentPunishRate = (tonumber(opponentContext.punished) or 0) / opponentAttempts
                    local blockedRate = (tonumber(opponentContext.blocked) or 0) / opponentAttempts
                    local dodgedRate = (tonumber(opponentContext.dodged) or 0) / opponentAttempts
                    local retaliatedRate = (tonumber(opponentContext.retaliated) or 0) / opponentAttempts
                    local confidence = opponentAttempts / (opponentAttempts + 3)
                    personalizedReward += (opponentReward - reward) * 1.05 * confidence
                    personalizedReward -= opponentPunishRate * 0.48 * confidence
                    personalizedReward -= (blockedRate * 0.22 + dodgedRate * 0.24 + retaliatedRate * 0.12) * confidence
                end
                local repeated = 0
                local patternRepeated = 0
                local patternKey = getComboPatternKey(combo)
                for _, recent in ipairs(opponentProfile and opponentProfile.recentCombos or {}) do
                    local age = now - (tonumber(recent.time) or 0)
                    if age >= 0 and age <= config.comboRepeatWindow then
                        if recent.name == combo.name then repeated += 1 end
                        if recent.pattern == patternKey then patternRepeated += 1 end
                    end
                end
                local fallbackScore = personalizedReward - math.min(0.82, repeated * config.comboRepeatPenalty)
                    - math.min(0.68, patternRepeated * 0.30)
                local movementState = state.getTargetMovementState(target)
                if movementState == "UNKNOWN" and opponentProfile then movementState = opponentProfile.movementLastState or "UNKNOWN" end
                local movementOutcome = opponentOutcome and opponentOutcome.movementContexts and opponentOutcome.movementContexts[movementState]
                local movementAttempts = tonumber(movementOutcome and movementOutcome.attempts) or 0
                if movementAttempts >= 0.75 then
                    local movementConfidence = movementAttempts / (movementAttempts + 2.5)
                    local movementReward = (tonumber(movementOutcome.rewardTotal) or 0) / movementAttempts
                    local movementPunishRate = (tonumber(movementOutcome.punished) or 0) / movementAttempts
                    fallbackScore += (movementReward - personalizedReward) * 0.45 * movementConfidence
                    fallbackScore -= movementPunishRate * 0.20 * movementConfidence
                end
                fallbackCandidates[#fallbackCandidates + 1] = {
                    combo = combo,
                    index = index,
                    attempts = attempts,
                    score = fallbackScore,
                }
            end
        end

        if #fallbackCandidates > 0 then
            table.sort(fallbackCandidates, function(a, b) return a.score > b.score end)
            while #fallbackCandidates > 4 do
                table.remove(fallbackCandidates)
            end
            local topScore = fallbackCandidates[1].score
            local totalWeight = 0
            for _, entry in ipairs(fallbackCandidates) do
                entry.weight = math.exp((entry.score - topScore) / 0.22) / math.sqrt(entry.attempts + 1)
                totalWeight += entry.weight
            end
            local roll = math.random() * totalWeight
            for _, entry in ipairs(fallbackCandidates) do
                roll -= entry.weight
                if roll <= 0 then
                    if dashHitOnly then state.lastDashHitComboName = entry.combo.name end
                    return rememberCombo(entry.combo, entry.index)
                end
            end
            local selected = fallbackCandidates[1]
            if dashHitOnly then state.lastDashHitComboName = selected.combo.name end
            return rememberCombo(selected.combo, selected.index)
        end

        return rememberCombo(nil, nil)
    end

    local selectedCombo = bestCombo
    local selectedIndex = bestIndex
    local explored = false
    local varied = false

    if math.random() < config.explorationChance * (isNPC and 1 or 0.62) then
        local leastAttempts = math.huge
        for _, entry in ipairs(candidates) do
            leastAttempts = math.min(leastAttempts, entry.attempts)
        end

        local underTested = {}
        for _, entry in ipairs(candidates) do
            if entry.attempts <= leastAttempts + 1 then
                underTested[#underTested + 1] = entry
            end
        end

        if #underTested > 0 then
            local selected = underTested[math.random(1, #underTested)]
            selectedCombo = selected.combo
            selectedIndex = selected.index
            explored = true
            state.lastDecision = "testing under-sampled route " .. selected.combo.name
        end
    end

    local variationChance = isNPC and 0.58 or config.comboChoiceVariation
    if not explored and #candidates > 1 and math.random() < variationChance then
        local nearBest = {}
        for _, entry in ipairs(candidates) do
            if entry.score >= bestScore - config.comboChoiceWindow then
                nearBest[#nearBest + 1] = entry
            end
        end
        table.sort(nearBest, function(a, b) return a.score > b.score end)
        while #nearBest > 5 do
            table.remove(nearBest)
        end

        if #nearBest > 1 then
            local totalWeight = 0
            for _, entry in ipairs(nearBest) do
                entry.weight = math.exp((entry.score - bestScore) / 0.24)
                totalWeight += entry.weight
            end

            local roll = math.random() * totalWeight
            for _, entry in ipairs(nearBest) do
                roll -= entry.weight
                if roll <= 0 then
                    selectedCombo = entry.combo
                    selectedIndex = entry.index
                    break
                end
            end
            varied = selectedCombo ~= bestCombo
        end
    end

    if not explored and not varied then
        state.lastDecision = "using strongest available route " .. selectedCombo.name
    elseif varied then
        state.lastDecision = "varying near-equal route with " .. selectedCombo.name
    end

    if dashHitOnly and selectedCombo then state.lastDashHitComboName = selectedCombo.name end
    return rememberCombo(selectedCombo, selectedIndex)
end

tryGenerateCombo = function()
    if state.destroyed or state.comboLab.enabled and config.comboLabEnabled then return false end
    if #state.learnedCombos == 0 then return false end
    if os.clock() - state.lastComboEvolution < config.comboEvolutionCooldown then return false end

    local parent
    local parentRate = 0.5

    for _, combo in ipairs(state.learnedCombos) do
        local attempts = tonumber(combo.playerAttempts) or 0
        local hits = tonumber(combo.playerHits) or 0
        local rate = attempts > 0 and hits / attempts or 0
        local reward = attempts > 0 and (tonumber(combo.playerAverageReward) or 0.42) or 0
        local value = rate * 0.55 + reward * 0.45
        if not combo.generated and attempts >= 3 and value > parentRate then
            parent = combo
            parentRate = value
        end
    end

    if not parent then return false end

    local donorSkill
    local donorName

    for _, donor in ipairs(state.learnedCombos) do
        if donor ~= parent then
            for _, action in ipairs(donor.actions) do
                if action.action == "Skill" then
                    local alreadyUsed = false
                    for _, parentAction in ipairs(parent.actions) do
                        if parentAction.action == "Skill" and parentAction.slot == action.slot then
                            alreadyUsed = true
                            break
                        end
                    end

                    if not alreadyUsed then
                        donorSkill = action
                        donorName = donor.name
                        break
                    end
                end
            end
        end
        if donorSkill then break end
    end

    if not donorName then
        for _, donor in ipairs(state.learnedCombos) do
            if donor ~= parent then
                donorName = donor.name
                break
            end
        end
    end

    if not donorName then
        donorName = parent.name
    end

    local actions = {}
    local insertIndex = #parent.actions + 1
    local attackCount = 0

    for index, action in ipairs(parent.actions) do
        table.insert(actions, {
            at = action.at,
            action = action.action,
            slot = action.slot,
            direction = action.direction,
            spaceHeld = action.spaceHeld,
            airborne = action.airborne,
            maxRange = action.maxRange,
            disabled = action.disabled,
        })

        if action.action == "M1" or action.action == "Skill" then
            attackCount += 1
            if attackCount == 2 and insertIndex == #parent.actions + 1 then
                insertIndex = index + 1
            end
        end
    end

    local evolutionType = "TIMING_MUTATION"

    if donorSkill then
        local previousAt = actions[math.max(1, insertIndex - 1)] and actions[math.max(1, insertIndex - 1)].at or 0
        local nextAt = actions[insertIndex] and actions[insertIndex].at or previousAt + 0.18
        local insertAt = previousAt + math.max(0.10, (nextAt - previousAt) * 0.5)

        table.insert(actions, insertIndex, {
            at = insertAt,
            action = "Skill",
            slot = donorSkill.slot,
        })

        for index = insertIndex + 1, #actions do
            actions[index].at += 0.10
        end
        evolutionType = "SKILL_CROSSOVER"
    else
        local variation = math.random(90, 110) / 100
        local previousTime = actions[1] and actions[1].at or 0
        for index = 2, #actions do
            local gap = actions[index].at - previousTime
            actions[index].at = previousTime + math.max(0.03, gap * variation)
            previousTime = actions[index].at
        end
    end

    local cleaned = cleanActions(actions)
    if not cleaned then return false end

    state.generatedIndex += 1
    local generatedName = "Evolved_" .. state.generatedIndex

    table.insert(state.learnedCombos, {
        name = generatedName,
        actions = cleaned,
        characterStyle = parent.characterStyle,
        score = 0,
        good = 0,
        bad = 0,
        attempts = 0,
        hits = 0,
        misses = 0,
        partial = 0,
        damage = 0,
        timingScale = 1,
        timingSamples = 0,
        timingGood = 0,
        timingBad = 0,
        evolutionType = evolutionType,
        generated = true,
        parents = {parent.name, donorName},
        actionStats = {},
        playerActionStats = {},
        npcActionStats = {},
        labActionStats = {},
        contextStats = {},
        trainedAgainst = "MIXED",
        trainingTarget = "Generated from learned sequences",
        npcAttempts = 0,
        npcHits = 0,
        npcDamage = 0,
        rangeStats = {
            CLOSE = {attempts = 0, hits = 0, damage = 0},
            ENGAGE = {attempts = 0, hits = 0, damage = 0},
            EXTENDED = {attempts = 0, hits = 0, damage = 0},
        },
    })

    local generatedCount = 0
    for index = #state.learnedCombos, 1, -1 do
        if state.learnedCombos[index].generated and not state.learnedCombos[index].labCandidate then
            generatedCount += 1
            if generatedCount > config.maxGeneratedCombos then
                table.remove(state.learnedCombos, index)
            end
        end
    end

    state.lastComboEvolution = os.clock()
    state.log("NEW COMBO GENERATED | " .. generatedName .. " | parents=" .. parent.name .. "+" .. donorName .. " | method=" .. evolutionType .. (donorSkill and (" | inserted=Skill " .. donorSkill.slot) or ""))
    scheduleFeedbackSave()
    return true
end

local function comboShouldContinue(token, target)
    if state.destroyed or not state.enabled or state.recording or state.hardTraining.recording
        or state.isLocalRagdolled() or state.isLocalRagdollRecovering() then
        return false
    end

    if token ~= state.comboToken or not state.targetAlive(target) then
        return false
    end

    return state.distTo(target) <= config.maxComboDistance
end

local function chooseComboChaseDashDirection(target)
    if not config.allowSideDashes or state.dashing or os.clock() < state.dashReadyAt then
        return nil
    end

    local distance = state.distTo(target)
    if distance < config.comboChaseSideDashMinRange or distance > config.comboChaseSideDashMaxRange then
        return nil
    end

    local tracking = state.getTargetTracking(target)
    if not tracking or tracking.confidence < 0.24 or tracking.lateralSpeed < config.comboChaseSideDashLateralSpeed then
        return nil
    end

    local root = state.getRoot(localPlayer.Character)
    if not root then return nil end

    local targetRoot = state.getRoot(target.Character)
    if not targetRoot then return nil end
    local facing = CFrame.lookAt(root.Position, targetRoot.Position)
    local right = Vector3.new(facing.RightVector.X, 0, facing.RightVector.Z)
    if right.Magnitude < 0.05 then return nil end
    right = right.Unit

    local lateralVelocity = tracking.velocity:Dot(right)
    local predictedPosition = state.getPredictedTargetPosition(target, 0.22, false)
    if predictedPosition and targetRoot and math.abs(lateralVelocity) < 1.6 then
        lateralVelocity = (predictedPosition - targetRoot.Position):Dot(right) / 0.22
    end

    if math.abs(lateralVelocity) < 1.6 then return nil end
    return lateralVelocity > 0 and "Right" or "Left"
end

local function tryComboChaseSideDash(target, requiredRange)
    if manualMovementActive() or state.dashing or os.clock() < state.dashReadyAt then
        return false
    end

    local distance = state.distTo(target)
    if distance <= requiredRange + 2.5 or not state.hasLineOfSight(target) then
        return false
    end

    local direction = chooseComboChaseDashDirection(target)
    if not direction then return false end

    if sendDash(direction, target, "COMBO_CHASE") then
        state.combatMode = "PURSUING COMBO"
        state.lastDecision = "side dash intercepting target movement to preserve combo pressure"
        return true
    end

    return false
end

local function waitForRange(token, target)
    local deadline = os.clock() + config.rangeWaitTime
    local closeDeadline = math.min(deadline, os.clock() + config.m1CloseApproachWindow)
    local closingAfterMiss = state.closeAfterMissTarget == target and os.clock() < state.closeAfterMissUntil

    if not closingAfterMiss and not manualMovementActive() and state.distTo(target) <= config.attackRange + 2 then
        state.m1CloseTarget = target
        while os.clock() < closeDeadline and state.distTo(target) > config.m1PreferredDistance + config.m1CloseTolerance do
            if not comboShouldContinue(token, target) then
                state.m1CloseTarget = nil
                return false
            end
            walkToward(target)
            task.wait(0.02)
        end
        state.m1CloseTarget = nil
    end

    while os.clock() < deadline do
        if not comboShouldContinue(token, target) then
            return false
        end

        local requiredRange = config.attackRange
        local closingAfterMiss = state.closeAfterMissTarget == target and os.clock() < state.closeAfterMissUntil

        if closingAfterMiss then
            requiredRange = config.missCloseDistance
        end

        if state.distTo(target) <= requiredRange and state.hasLineOfSight(target) then
            if closingAfterMiss then
                state.closeAfterMissTarget = nil
                state.closeAfterMissUntil = 0
            end

            if not manualMovementActive() then
                state.maintainCombatFootwork(target, state.distTo(target), true)
            end
            return true
        end

        if not manualMovementActive() then
            if not state.dashing and not tryComboChaseSideDash(target, requiredRange) then
                walkToward(target)
            end
        end
        task.wait(0.02)
    end

    return false
end

local function waitForSpecificRange(token, target, requiredRange, waitTime)
    local deadline = os.clock() + (waitTime or config.skillRangeWaitTime)

    while os.clock() < deadline do
        if not comboShouldContinue(token, target) then
            return false
        end

        if state.distTo(target) <= requiredRange and state.hasLineOfSight(target) then
            if not manualMovementActive() then
                state.maintainCombatFootwork(target, state.distTo(target), true)
            end
            return true
        end

        if not manualMovementActive() then
            if not state.dashing and not tryComboChaseSideDash(target, requiredRange) then
                walkToward(target)
            end
        end

        task.wait(0.02)
    end

    return state.distTo(target) <= requiredRange and state.hasLineOfSight(target)
end

local function waitForLocalFlag(name, expected, token, target, timeout)
    local value = state.getLocalAttribute(name)
    if type(value) ~= "boolean" then return true end

    local deadline = os.clock() + (timeout or 0.14)

    while os.clock() < deadline do
        if not comboShouldContinue(token, target) then
            return false
        end

        value = state.getLocalAttribute(name)
        if value == expected then
            return true
        end

        task.wait(config.m1ReadyPollInterval)
    end

    return false
end

local function waitForM1Ready(token, target, timeout)
    local ready = state.getLocalM1Ready()
    local minimumInterval = ready == nil and config.m1MinimumInterval or 0.12
    local minimumReadyAt = state.lastM1InputAt + minimumInterval
    local fallbackDelay = config.m1FallbackInterval
    local fallbackReadyAt = math.max(minimumReadyAt, state.lastM1InputAt + fallbackDelay)
    local deadline = os.clock() + (timeout or config.m1ReadyTimeout)

    while os.clock() < deadline do
        if not comboShouldContinue(token, target) then
            return false
        end

        local now = os.clock()
        ready = state.getLocalM1Ready()
        if ready == nil then
            if now >= fallbackReadyAt then
                return true
            end
        elseif ready and now >= minimumReadyAt then
            return true
        elseif now >= fallbackReadyAt then
            state.log("M1 READY FALLBACK | M1Ready stayed false; continuing after safe interval")
            return true
        end

        task.wait(config.m1ReadyPollInterval)
    end

    if os.clock() >= fallbackReadyAt then
        state.log("M1 READY TIMEOUT FALLBACK | continuing instead of ending the string")
        return true
    end

    state.log("M1 WAIT TIMEOUT | local M1 input still held")
    return false
end

local function prepareDownslam(token, target, comboContext)
    if comboContext.downslamDone then return false end
    if comboContext.downslamArmed then return true end
    if comboContext.m1Count < config.downslamM1Count then
        comboContext.downslamPending = true
        return false
    end

    if state.distTo(target) > config.attackRange or not state.hasLineOfSight(target) then
        comboContext.downslamPending = true
        return false
    end

    if not waitForM1Ready(token, target, config.m1ReadyTimeout) then
        comboContext.downslamPending = false
        return false
    end

    local character = localPlayer.Character
    local previousLastJump = character and character:GetAttribute("LastJump")

    if not sendKey("Space", true) then
        state.log("DOWNSLAM FAILED | jump input unavailable")
        return false
    end

    comboContext.downslamPending = false
    comboContext.jumpStartedAt = os.clock()

    local deadline = os.clock() + config.downslamWaitTimeout

    while os.clock() < deadline do
        if not comboShouldContinue(token, target) then
            sendKey("Space", false)
            return false
        end

        local humanoid = state.getHumanoid(localPlayer.Character)
        local root = state.getRoot(localPlayer.Character)

        if not humanoid or not root then
            sendKey("Space", false)
            return false
        end

        local humanoidState = humanoid:GetState()
        local verticalSpeed = root.AssemblyLinearVelocity.Y
        local currentLastJump = character and character:GetAttribute("LastJump")
        local jumpAttributeChanged = currentLastJump ~= nil and currentLastJump ~= previousLastJump
        local airborne = humanoid.FloorMaterial == Enum.Material.Air
            or humanoidState == Enum.HumanoidStateType.Jumping
            or humanoidState == Enum.HumanoidStateType.Freefall
            or verticalSpeed > 1

        if airborne or jumpAttributeChanged and verticalSpeed > 0 then
            sendKey("Space", false)
            comboContext.downslamArmed = true
            state.log("DOWNSLAM READY | jump registered; waiting for M1Ready")
            return true
        end

        task.wait(config.m1ReadyPollInterval)
    end

    sendKey("Space", false)
    comboContext.downslamPending = false
    comboContext.downslamArmed = false
    state.log("DOWNSLAM SKIPPED | jump did not register")
    return false
end

local function classifyM1Finisher(actions)
    local m1Count = 0
    local fourthM1Index
    local fourthM1
    local jumpDownIndex
    local jumpUpIndex
    local m1CountAtJump = 0

    for index, action in ipairs(actions) do
        if action.action == "JumpDown" and not jumpDownIndex then
            jumpDownIndex = index
            m1CountAtJump = m1Count
        elseif action.action == "JumpUp" and jumpDownIndex and not jumpUpIndex then
            jumpUpIndex = index
        elseif action.action == "M1" then
            m1Count += 1
            if m1Count == 4 then
                fourthM1Index = index
                fourthM1 = action
                break
            end
        end
    end

    if not fourthM1 then return "NORMAL" end
    if fourthM1.airborne then return "DOWNSLAM" end
    if fourthM1.spaceHeld then return "UPPERCUT" end

    if not jumpDownIndex or jumpDownIndex >= fourthM1Index then
        return "NORMAL"
    end

    if m1CountAtJump >= config.downslamM1Count and jumpUpIndex and jumpUpIndex < fourthM1Index then
        return "DOWNSLAM"
    end

    return "UPPERCUT"
end

local function executeComboAction(action, target, token, comboName, comboContext)
    if not comboShouldContinue(token, target) then
        state.lastComboActionFailure = "COMBO INTERRUPTED | target, character state, or combo token changed"
        return false
    end

    if action.disabled then
        state.log("COMBO ACTION SKIPPED | " .. comboName .. " action disabled")
        return true
    end

    if action.action == "Dash"
        and not config.allowSideDashes
        and (action.direction == "Left" or action.direction == "Right" or action.direction == "AdaptiveSide") then
        state.log("SIDE DASH SKIPPED | disabled in combo settings")
        return true
    end

    if action.avoidTargetState and state.targetState(target) == action.avoidTargetState then
        state.log("COMBO ACTION SKIPPED | target is " .. action.avoidTargetState)
        return true
    end

    if action.action == "M1" or action.action == "Skill" then
        local requiredRange = tonumber(action.maxRange)

        if requiredRange == nil and action.action == "Skill" then
            requiredRange = state.getSkillMaxRange(action.slot)
        end

        if requiredRange and requiredRange > 0 then
            if not waitForSpecificRange(token, target, requiredRange) then
                state.log(string.format(
                    "MOVE SKIPPED | %s requires %.1f studs or closer | current=%.1f",
                    action.action == "Skill" and ("Skill " .. tostring(action.slot)) or "M1",
                    requiredRange,
                    state.distTo(target)
                ))
                return true
            end
        end
    end

    if action.action == "M1" then
        if action.finisher then
            comboContext.finisherType = action.finisher
        end
        if action.forceFinisher then
            comboContext.m1Count = 3
            if comboContext.finisherType == "DOWNSLAM" then comboContext.downslamDone = false end
            if comboContext.finisherType == "UPPERCUT" then comboContext.uppercutDone = false end
        end

        if state.targetBlocking == true and not state.isBehindGuard(target) and not targetIsStunned(target) then
            state.lastComboActionFailure = "COMBO INTERRUPTED | target guarding from the front"
            return false
        end

        if not waitForRange(token, target) then
            state.log("M1 SKIPPED | target out of range or obstructed")
            return true
        end

        if not waitForM1Ready(token, target) then
            state.log("M1 SKIPPED | game M1 cooldown did not clear")
            return true
        end

        local isFourthM1 = comboContext.m1Count == 3
        local currentFinisher = comboContext.finisherType

        if isFourthM1 and currentFinisher == "DOWNSLAM" and not comboContext.downslamArmed then
            if not prepareDownslam(token, target, comboContext) then
                comboContext.finisherType = "NORMAL"
                currentFinisher = "NORMAL"
            end
        elseif isFourthM1 and currentFinisher == "UPPERCUT" and not comboContext.uppercutArmed then
            comboContext.uppercutArmed = sendKey("Space", true)

            if comboContext.uppercutArmed and not waitForLocalFlag("HoldingSpace", true, token, target, 0.14) then
                sendKey("Space", false)
                comboContext.uppercutArmed = false
                comboContext.finisherType = "NORMAL"
                currentFinisher = "NORMAL"
                state.log("UPPERCUT SKIPPED | HoldingSpace was not confirmed")
            end
        end

        state.faceTarget(target)
        local beforeHealth = state.getHealth(target)
        local actionKey = isFourthM1 and currentFinisher ~= "NORMAL" and currentFinisher or "M1"
        local attackCheck = beginAttackCheck(target, beforeHealth, "Recorded M1", comboName, config.hitCheckDelay, actionKey, isFourthM1)

        if not tapMouse() then
            cancelAttackCheck(attackCheck)

            if comboContext.downslamArmed or comboContext.uppercutArmed then
                sendKey("Space", false)
            end

            state.lastComboActionFailure = "COMBO INPUT FAILED | M1 | " .. tostring(state.lastInputError or "mouse input was rejected")
            return false
        end

        state.lastM1InputAt = os.clock()
        if action.resetM1Chain or isFourthM1 then
            comboContext.m1Count = 0
            comboContext.finisherType = "NORMAL"
        else
            comboContext.m1Count += 1
        end

        if isFourthM1 and currentFinisher == "DOWNSLAM" and comboContext.downslamArmed then
            comboContext.downslamDone = true
            comboContext.downslamArmed = false
            state.log("DOWNSLAM INPUT | fourth M1 after three M1s while airborne")
        elseif isFourthM1 and currentFinisher == "UPPERCUT" and comboContext.uppercutArmed then
            sendKey("Space", false)
            comboContext.uppercutArmed = false
            comboContext.uppercutDone = true
            state.log("UPPERCUT INPUT | Space held through fourth M1")
        end

    elseif action.action == "Skill" then
        local slot = action.slot
        local readyAt = state.cooldowns[slot]

        if type(readyAt) ~= "number" then
            state.lastComboActionFailure = "COMBO ACTION REJECTED | invalid cooldown slot " .. tostring(slot)
            return false
        end

        if comboContext.ultimateOnly then
            if not state.isSaitamaUltimateActive() or state.ultimateMoveUsedSlots[slot] then
                state.lastComboActionFailure = "COMBO ACTION REJECTED | ultimate slot " .. tostring(slot) .. " is unavailable"
                return false
            end
        elseif os.clock() < readyAt then
            state.log("SKILL SKIPPED | slot " .. slot .. " cooldown")
            return true
        end

        if not state.hasLineOfSight(target) then
            state.log("SKILL SKIPPED | target behind obstruction")
            walkToward(target)
            return true
        end

        state.faceTarget(target)
        local beforeHealth = state.getHealth(target)
        local key = ({"One", "Two", "Three", "Four"})[slot]
        local attackCheck = beginAttackCheck(target, beforeHealth, "Skill " .. slot, comboName, config.skillHitCheckDelay, "SKILL_" .. slot)

        if not tapKey(key) then
            cancelAttackCheck(attackCheck)
            state.lastComboActionFailure = "COMBO INPUT FAILED | Skill " .. tostring(slot) .. " | " .. tostring(state.lastInputError or "key input was rejected")
            return false
        end

        if comboContext.ultimateOnly then
            state.ultimateMoveUsedSlots[slot] = true
            state.log("ULTIMATE MOVE USED | slot " .. tostring(slot))
        else
            state.cooldowns[slot] = os.clock() + config.skillCooldowns[slot]
        end
        state.lastAnySkillAt = os.clock()
        state.skillUseCounts[slot] = (state.skillUseCounts[slot] or 0) + 1
        if action.resetM1Chain then
            comboContext.m1Count = 0
            comboContext.finisherType = "NORMAL"
            comboContext.downslamDone = false
            comboContext.downslamPending = false
            comboContext.downslamArmed = false
            comboContext.uppercutDone = false
            comboContext.uppercutArmed = false
        end
    elseif action.action == "JumpDown" then
        if comboContext.finisherType == "DOWNSLAM" and comboContext.m1Count >= config.downslamM1Count then
            local armed = prepareDownslam(token, target, comboContext)
            if not armed and not comboContext.downslamPending then
                comboContext.finisherType = "NORMAL"
            end
            return true
        end

        comboContext.uppercutArmed = sendKey("Space", true)
        if not comboContext.uppercutArmed then
            state.lastComboActionFailure = "COMBO INPUT FAILED | Space | " .. tostring(state.lastInputError or "jump input was rejected")
            return false
        end

        if comboContext.uppercutArmed and not waitForLocalFlag("HoldingSpace", true, token, target, 0.14) then
            sendKey("Space", false)
            comboContext.uppercutArmed = false
            state.log("UPPERCUT SKIPPED | HoldingSpace was not confirmed")
        end

        return comboContext.uppercutArmed

    elseif action.action == "JumpUp" then
        if comboContext.downslamArmed or comboContext.downslamPending then
            return true
        end

        sendKey("Space", false)
        comboContext.uppercutArmed = false

    elseif action.action == "Dash" then
        if manualMovementActive() then
            state.log("RECORDED DASH SKIPPED | player movement priority")
            return true
        end

        if not state.hasLineOfSight(target) then
            state.log("RECORDED DASH SKIPPED | obstruction detected")
            walkToward(target)
            return true
        end

        local distance = state.distTo(target)

        if action.onlyIfRangeAbove and distance <= action.onlyIfRangeAbove then
            state.log("RECORDED DASH SKIPPED | already inside opener range")
            return true
        end

        if distance > 40 then
            state.log("RECORDED DASH SKIPPED | unsuitable range")
            return true
        end

        local direction = action.direction or "Forward"
        if direction == "AdaptiveSide" then
            direction = chooseComboChaseDashDirection(target) or chooseDodgeDirection and chooseDodgeDirection(target, true)
            if direction ~= "Left" and direction ~= "Right" then
                state.log("RECORDED DASH SKIPPED | no safe side-dash lane")
                return true
            end
        end

        local sideDash = direction == "Left" or direction == "Right"
        if distance < 4 and not sideDash then
            state.log("RECORDED DASH SKIPPED | too close for a forward dash")
            return true
        end

        local dashIntent = sideDash and "COMBO_FLANK" or "COMBO_CHASE"
        if not sendDash(direction, target, dashIntent) then
            state.log("RECORDED DASH SKIPPED | cooldown or input unavailable")
        end
    end

    return true
end

local function chooseContextualFinisher(target, finisherType)
    if state.targetBlocking == true and not state.isBehindGuard(target) then return "NORMAL" end

    local physicalState = state.targetState(target)
    local distance = state.distTo(target)
    if finisherType == "DOWNSLAM" then
        return physicalState == "airborne" and "DOWNSLAM" or "NORMAL"
    elseif finisherType == "UPPERCUT" then
        return physicalState == "standing" and distance <= config.attackRange and "UPPERCUT" or "NORMAL"
    elseif finisherType ~= "NORMAL" then
        return finisherType
    end
    if physicalState == "airborne" and distance <= config.attackRange + 1.5 then
        return "DOWNSLAM"
    end

    if os.clock() <= state.counterOpportunityUntil and physicalState == "standing" and distance <= config.attackRange then
        return "UPPERCUT"
    end

    return finisherType
end

local function startRecordedCombo(combo, target, index)
    if state.busy or state.recording or not state.targetAlive(target) then
        return false
    end

    if combo.groundedOnly and (not config.groundedComboEnabled or state.targetState(target) == "airborne" or state.distTo(target) > config.groundedComboRange) then
        return false
    end

    if os.clock() < state.nextComboAllowedAt then
        return false
    end

    local comboStartAt = os.clock()
    restoreCameraLock(target)
    if state.comboChainTarget ~= target or comboStartAt > state.comboChainUntil then
        state.comboChainTarget = target
        state.comboChainStartedAt = comboStartAt
        state.comboChainUntil = comboStartAt + config.comboChainDuration
        state.comboChainCount = 0
    end
    state.comboChainCount += 1
    state.comboCameraYawOffset = 0
    state.comboCameraYawTarget = nil
    state.setShiftLock(true)
    local camera = Workspace.CurrentCamera
    local ownRoot = state.getRoot(localPlayer.Character)
    local targetRoot = state.getRoot(target.Character)
    if camera and ownRoot and targetRoot then
        local aimPosition = state.getPredictedTargetPosition(target, 0.12, true) or targetRoot.Position
        local desired = CFrame.lookAt(camera.CFrame.Position, aimPosition)
        camera.CFrame = desired
        local look = Vector3.new(desired.LookVector.X, 0, desired.LookVector.Z)
        if look.Magnitude > 0.05 then
            ownRoot.CFrame = CFrame.lookAt(ownRoot.Position, ownRoot.Position + look.Unit)
        end
    end

    state.busy = true
    state.busySince = os.clock()
    state.comboTarget = target
    state.noteCombatActivity()
    state.comboToken += 1

    local token = state.comboToken
    local selectedIndex = tonumber(index)
    if not selectedIndex then
        for comboIndex, candidate in ipairs(state.learnedCombos) do
            if candidate == combo then
                selectedIndex = comboIndex
                break
            end
        end
    end
    state.nextComboIndex = ((selectedIndex or 1) % math.max(1, #state.learnedCombos)) + 1
    state.lastComboName = combo.name
    state.comboSelectionCache = nil
    state.updateOpponentProfile(target)
    local targetProfile = state.opponentProfiles[state.getTargetProfileKey(target)]
    if targetProfile then
        targetProfile.recentCombos = type(targetProfile.recentCombos) == "table" and targetProfile.recentCombos or {}
        table.insert(targetProfile.recentCombos, {name = combo.name, pattern = getComboPatternKey(combo), role = combo.tacticalRole, time = os.clock()})
        while #targetProfile.recentCombos > 12 do
            table.remove(targetProfile.recentCombos, 1)
        end
    end

    if not manualMovementActive() and state.distTo(target) <= config.attackRange then
        state.maintainCombatFootwork(target, state.distTo(target), true)
    end
    setFeedbackTarget(combo.name, combo.name)
    state.combatMode = "ATTACKING"
    state.lastDecision = "executing " .. combo.name

    local comboStartDistance = state.distTo(target)
    local plannedAttackCount = 0
    for _, action in ipairs(combo.actions) do
        if action.action == "M1" or action.action == "Skill" then
            plannedAttackCount += 1
        end
    end
    local initialMovementState = state.getTargetMovementState(target)
    local initialMovementSamples = initialMovementState ~= "UNKNOWN" and {[initialMovementState] = 1} or {}
    local comboAttempt = {
        combo = combo,
        comboName = combo.name,
        plannedAttackCount = plannedAttackCount,
        target = target,
        context = state.getLearningContext(target),
        policyState = state.getCombatStateVector(target, comboStartDistance, state.threatConfidence or 0),
        policyAction = combo.tacticalRole == "PUNISH" and "PUNISH" or state.currentPolicyAction == "PUNISH" and "PUNISH" or "ATTACK",
        startDistance = comboStartDistance,
        startTargetHealth = state.getHealth(target),
        startPlayerHealth = state.getHumanoid(localPlayer.Character) and state.getHumanoid(localPlayer.Character).Health or nil,
        startedAt = os.clock(),
        playerDamageCounterStart = state.localDamageCounter,
        playerDamaged = false,
        playerDamageAmount = 0,
        pending = 0,
        attempted = 0,
        hits = 0,
        misses = 0,
        unconfirmed = 0,
        damage = 0,
        currentStunChain = 0,
        maxStunChain = 0,
        lastConfirmedHitAt = 0,
        movementStateSamples = initialMovementSamples,
        lastMovementSampleAt = 0,
        closed = false,
        finalized = false,
    }
    state.activeComboAttempt = comboAttempt

    local targetIsNPC = state.isNPCTarget(target)
    local useLabActionStats = targetIsNPC and combo.labCandidate and config.comboLabEnabled and state.comboLab.enabled
    local playbackActionStats
    if useLabActionStats then
        playbackActionStats = combo.labActionStats
    elseif targetIsNPC then
        playbackActionStats = combo.npcActionStats
    else
        playbackActionStats = combo.playerActionStats
    end

    state.log(string.format(
        "COMBO START | %s | target=%s | type=%s | score=%d",
        combo.name,
        target.Name,
        state.getTargetType(target),
        math.floor(tonumber(combo.score) or 0)
    ))

    task.spawn(function()
        local startTime = os.clock()
        local hasActionFinishers = false
        for _, comboAction in ipairs(combo.actions) do
            if comboAction.action == "M1" and comboAction.finisher then
                hasActionFinishers = true
                break
            end
        end

        local finisherType = combo.finisherType or classifyM1Finisher(combo.actions)
        if finisherType ~= "DOWNSLAM" and combo.downslamCombo == true then
            finisherType = "DOWNSLAM"
        end
        finisherType = hasActionFinishers and "NORMAL" or chooseContextualFinisher(target, finisherType)

        local comboContext = {
            m1Count = 0,
            finisherType = config.downslamEnabled and finisherType or "NORMAL",
            ultimateOnly = combo.ultimateOnly == true,
            downslamPending = false,
            downslamArmed = false,
            downslamDone = false,
            uppercutArmed = false,
            uppercutDone = false,
            jumpStartedAt = 0,
        }

        local previousRecordedAt = combo.actions[1] and combo.actions[1].at or 0
        local scheduledTime = startTime
        local previousActionWasM1 = false
        local previousActionWasSkill = false
        local previousSkillSlot = nil

        for _, action in ipairs(combo.actions) do
            if not comboShouldContinue(token, target) then
                state.log("COMBO INTERRUPTED")
                break
            end

            if comboAttempt.misses > 0 and not state.shouldContinueComboAfterMiss(target, comboAttempt) then
                state.log("COMBO ADAPTING | confirmed miss with no remaining stun window; switching route")
                break
            end

            local recordedGap = math.max(0, action.at - previousRecordedAt)
            previousRecordedAt = action.at

            local playbackContext = state.getLearningContext(target)
            local contextStats
            if useLabActionStats then
                contextStats = combo.labContextStats
            elseif targetIsNPC then
                contextStats = combo.npcContextStats
            else
                contextStats = combo.playerContextStats
            end
            local comboContextTiming = contextStats and contextStats[playbackContext]
            local timingScale = math.clamp(
                tonumber(comboContextTiming and comboContextTiming.timingScale) or 1,
                config.adaptiveTimingMin,
                config.adaptiveTimingMax
            )
            local actionKey = action.action

            if action.action == "M1" then
                if action.finisher then
                    actionKey = action.finisher == "NORMAL" and "M1" or action.finisher
                elseif comboContext.m1Count == 3 then
                    actionKey = comboContext.finisherType == "NORMAL" and "M1" or comboContext.finisherType
                end
            elseif action.action == "Skill" then
                actionKey = "SKILL_" .. tostring(action.slot)
            end

            local actionStats = playbackActionStats and playbackActionStats[actionKey]
            local actionContextStats = actionStats and actionStats.contexts and actionStats.contexts[playbackContext]
            local actionTimingScale = math.clamp(
                tonumber(actionContextStats and actionContextStats.timingScale) or tonumber(actionStats and actionStats.timingScale) or 1,
                config.adaptiveTimingMin,
                config.adaptiveTimingMax
            )
            local personalActionStats = targetProfile and targetProfile.actionStats and targetProfile.actionStats[actionKey]
            local personalContextStats = personalActionStats and personalActionStats.contexts and personalActionStats.contexts[playbackContext]
            local personalAttempts = tonumber(personalContextStats and personalContextStats.attempts) or tonumber(personalActionStats and personalActionStats.attempts) or 0
            if personalAttempts > 0 then
                local personalScale = tonumber(personalContextStats and personalContextStats.timingScale)
                    or tonumber(personalActionStats and personalActionStats.timingScale) or 1
                local personalConfidence = personalAttempts / (personalAttempts + 5)
                local personalWeight = personalConfidence * 0.72
                actionTimingScale = actionTimingScale * (1 - personalWeight) + personalScale * personalWeight
            end
            local replayGap = math.min(recordedGap * config.comboPlaybackTimeScale * timingScale * actionTimingScale, config.comboMaxActionGap)
            if action.action == "M1" and previousActionWasM1 then
                local recentStun = state.lastConfirmedDamageCharacter == target.Character
                    and os.clock() - (tonumber(state.lastConfirmedDamageAt) or 0) <= config.recentHitStunGrace
                if recentStun or (tonumber(comboAttempt.currentStunChain) or 0) > 0 then
                    replayGap = math.min(replayGap, config.stunComboGap)
                else
                    replayGap = math.max(replayGap, config.comboMinM1Gap)
                end
            end

            if previousActionWasSkill and not action.fastFollowup then
                local styleDelays = config.skillFollowupDelays[state.getLocalCharacterStyle()]
                local skillDelay = tonumber(styleDelays and styleDelays[previousSkillSlot]) or config.skillFollowupGap
                local recentSkillHit = state.lastConfirmedDamageCharacter == target.Character
                    and os.clock() - (tonumber(state.lastConfirmedDamageAt) or 0) <= config.recentHitStunGrace
                if recentSkillHit or (tonumber(comboAttempt.currentStunChain) or 0) > 0 then
                    skillDelay = math.min(skillDelay, config.comboSkillFollowupConfirmed)
                else
                    skillDelay = math.min(skillDelay, config.comboSkillFollowupMax)
                end
                replayGap = math.max(replayGap, skillDelay)
            end

            scheduledTime += replayGap
            previousActionWasM1 = action.action == "M1"
            previousActionWasSkill = action.action == "Skill"
            previousSkillSlot = action.action == "Skill" and action.slot or nil

            local remaining = scheduledTime - os.clock()
            while remaining > 0 do
                if not comboShouldContinue(token, target) then
                    break
                end
                if not manualMovementActive() and not state.dashing then
                    state.maintainCombatFootwork(target, state.distTo(target), true)
                end
                task.wait(math.min(0.06, remaining))
                remaining = scheduledTime - os.clock()
            end

            if not comboShouldContinue(token, target)
                or comboAttempt.misses > 0 and not state.shouldContinueComboAfterMiss(target, comboAttempt) then
                if comboAttempt.misses > 0 then
                    state.log("COMBO ADAPTING | next action no longer has a confirmed stun window")
                end
                break
            end

            if action.action ~= "JumpDown" and action.action ~= "JumpUp" then
                state.faceTarget(target)
            end

            state.lastComboActionFailure = nil
            if not executeComboAction(action, target, token, combo.name, comboContext) then
                state.log(state.lastComboActionFailure or ("COMBO ACTION ABORTED | " .. tostring(action.action)))
                break
            end
        end

        if comboAttempt.misses > 0 and not state.shouldContinueComboAfterMiss(target, comboAttempt)
            and token == state.comboToken and state.targetAlive(target)
            and not (combo.labCandidate == true and config.comboLabEnabled and state.comboLab.enabled
                and config.comboLabNpcOnly and state.isNPCTarget(target))
            and config.allowSideDashes and not manualMovementActive() and os.clock() >= state.dashReadyAt then
            local direction = chooseDodgeDirection(target, true)
            if direction and sendDash(direction, target, "REPOSITION") then
                state.lastDodgeDirection = direction
                state.combatMode = "REPOSITIONING"
                state.lastDecision = "side dashing away after a confirmed combo miss"
                state.log("COMBO MISS RESPONSE | side dash " .. direction)
            end
        end

        closeComboAttempt(comboAttempt)

        if state.activeComboAttempt == comboAttempt then
            state.activeComboAttempt = nil
        end

        if token == state.comboToken then
            releaseInjected()
            state.busy = false
            state.busySince = nil
            state.comboTarget = nil
            state.lastComboEnd = os.clock()
            state.nextComboAllowedAt = os.clock() + config.comboEndCooldown
            state.log("COMBO END | " .. combo.name)

            local chainNow = os.clock()
            local chainDistance = state.distTo(target)
            local chainCombatState = state.getOpponentCombatState(target, chainDistance)
            local recentConfirmedHit = state.lastConfirmedDamageCharacter == target.Character
                and chainNow - (tonumber(state.lastConfirmedDamageAt) or 0) <= config.comboChainRecentHitGrace
            local targetStillPinned = targetIsStunned(target)
                or chainCombatState == "STUNNED"
                or chainCombatState == "DOWNED"
                or chainCombatState == "AIRBORNE"
                or chainCombatState == "RECOVERING"
                or chainCombatState == "GUARD_RECOVERY"
            local canContinueChain = state.comboChainTarget == target
                and chainNow < state.comboChainUntil
                and state.comboChainCount < config.comboChainMaxSequences
                and state.targetAlive(target)
                and recentConfirmedHit
                and targetStillPinned
                and chainDistance <= config.attackRange + 2.5
                and state.hasLineOfSight(target)
                and (tonumber(comboAttempt.misses) or 0) <= 1
                and not state.isLocalRagdolled()
                and not state.isLocalRagdollRecovering()

            if canContinueChain then
                local nextCombo, nextIndex = getNextCombo(target, chainDistance)
                if nextCombo then
                    state.nextComboAllowedAt = os.clock()
                    if startRecordedCombo(nextCombo, target, nextIndex) then
                        state.log(string.format(
                            "COMBO CHAIN | %s -> %s | elapsed=%.2fs",
                            combo.name,
                            nextCombo.name,
                            chainNow - state.comboChainStartedAt
                        ))
                        return
                    end
                end
            end

            state.comboChainTarget = nil
            state.comboChainStartedAt = 0
            state.comboChainUntil = 0
            state.comboChainCount = 0
            state.comboCameraYawTarget = nil
            state.comboCameraYawOffset = 0
            state.setShiftLock(false)
        end
    end)

    return true
end

local function getImmediateM1Extension(target, distance)
    if not config.autoUseAvailableSkills or not state.targetAlive(target) then return nil end

    local now = os.clock()
    local style = state.getLocalCharacterStyle()
    local targetMode = state.targetState(target)
    local targetIsNPC = state.isNPCTarget(target)
    local labMode = targetIsNPC and config.comboLabEnabled and state.comboLab.enabled
    local opponentScopeKey = labMode and "LAB" or targetIsNPC and "NPC" or "PLAYER"
    local opponentProfileKey = state.getTargetProfileKey(target)
    local opponentProfile = opponentProfileKey and state.opponentProfiles[opponentProfileKey]
    local context = state.getLearningContext(target)
    local candidates = {}
    local bestScore = -math.huge

    for index, combo in ipairs(state.learnedCombos) do
        local actions = combo.actions
        local firstAction = actions and actions[1]
        local slot = firstAction and firstAction.action == "Skill" and tonumber(firstAction.slot)
        local candidateAllowed = not (combo.labCandidate and not labMode)
        if labMode and not combo.labCandidate then candidateAllowed = false end

        if candidateAllowed and slot and (not combo.characterStyle or combo.characterStyle == style)
            and combo.dashHitRoute ~= true
            and (not combo.ultimateOnly or state.isSaitamaUltimateActive()
                and (not combo.ultimateSlot or not state.ultimateMoveUsedSlots[combo.ultimateSlot])
                and (not combo.requiresEnemyEvasive or state.hasRecentTargetEvasive(target)))
            and (not combo.groundedOnly or config.groundedComboEnabled and targetMode == "downed"
                and distance <= config.groundedComboRange)
            and (not combo.downslamCombo or targetMode == "airborne")
            and state.isCharacterSkillAllowed(slot, false)
            and now >= (tonumber(state.cooldowns[slot]) or 0) then
            local skillRange = state.getSkillMaxRange(slot)
            local routeRange = tonumber(firstAction.maxRange)
            local effectiveRange = routeRange and math.min(skillRange, routeRange) or skillRange
            local followupM1Count = 0

            for actionIndex = 2, #actions do
                if actions[actionIndex].action == "M1" then
                    followupM1Count += 1
                end
            end

            if followupM1Count >= 2 and distance <= effectiveRange + 0.35 then
                local attempts = labMode and (tonumber(combo.labAttempts) or 0)
                    or targetIsNPC and (tonumber(combo.npcAttempts) or 0)
                    or (tonumber(combo.playerAttempts) or 0)
                local hits = labMode and (tonumber(combo.labHits) or 0)
                    or targetIsNPC and (tonumber(combo.npcHits) or 0)
                    or (tonumber(combo.playerHits) or 0)
                local hitRate = (hits + 1.5) / (attempts + 3)
                local stunRate = labMode and (tonumber(combo.labAverageStunChain) or 0)
                    or targetIsNPC and (tonumber(combo.npcAverageStunChain) or 0)
                    or (tonumber(combo.playerAverageStunChain) or 0)
                local learnedScore = labMode and (tonumber(combo.labScore) or 0)
                    or targetIsNPC and (tonumber(combo.npcScore) or 0)
                    or (tonumber(combo.playerScore) or 0)
                local score = hitRate * 0.55 + stunRate * 0.25
                    + math.clamp(learnedScore, -10, 10) * 0.01

                local outcome = opponentProfile and opponentProfile.comboOutcomes
                    and opponentProfile.comboOutcomes[combo.name]
                local scopedOutcome = outcome and outcome.scopes and outcome.scopes[opponentScopeKey]
                if not scopedOutcome and not targetIsNPC then scopedOutcome = outcome end
                local contextOutcome = scopedOutcome and scopedOutcome.contexts and scopedOutcome.contexts[context]
                if (tonumber(contextOutcome and contextOutcome.attempts) or 0) < 2 then
                    contextOutcome = scopedOutcome
                end
                local opponentAttempts = tonumber(contextOutcome and contextOutcome.attempts) or 0
                if opponentAttempts > 0 then
                    local opponentReward = (tonumber(contextOutcome.rewardTotal) or 0) / opponentAttempts
                    local punishRate = (tonumber(contextOutcome.punished) or 0) / opponentAttempts
                    local confidence = opponentAttempts / (opponentAttempts + 3)
                    score += (opponentReward - hitRate) * 0.95 * confidence
                    score -= punishRate * 0.48 * confidence
                end

                local recentReward = 0
                local recentPunished = 0
                local recentWeight = 0
                local recentSamples = 0
                for resultIndex = #(opponentProfile and opponentProfile.recentComboResults or {}), 1, -1 do
                    local recentResult = opponentProfile.recentComboResults[resultIndex]
                    if recentResult.name == combo.name
                        and (recentResult.scope == nil or recentResult.scope == opponentScopeKey)
                        and (recentResult.context == context or recentSamples >= 3) then
                        local age = math.max(0, os.time() - (tonumber(recentResult.time) or os.time()))
                        local weight = math.exp(-age / 75)
                        recentReward += (tonumber(recentResult.reward) or 0) * weight
                        recentPunished += (recentResult.punished == true and 1 or 0) * weight
                        recentWeight += weight
                        recentSamples += 1
                        if recentSamples >= 5 then break end
                    end
                end
                if recentSamples >= 2 and recentWeight > 0 then
                    local confidence = recentSamples / (recentSamples + 3)
                    score += (recentReward / recentWeight - hitRate) * 0.55 * confidence
                    score -= (recentPunished / recentWeight) * 0.28 * confidence
                end

                local repeatCount = 0
                local patternRepeatCount = 0
                local patternKey = getComboPatternKey(combo)
                for _, recent in ipairs(opponentProfile and opponentProfile.recentCombos or {}) do
                    local age = now - (tonumber(recent.time) or 0)
                    if age >= 0 and age <= config.comboRepeatWindow then
                        if recent.name == combo.name then repeatCount += 1 end
                        if recent.pattern == patternKey then patternRepeatCount += 1 end
                    end
                end
                score -= math.min(0.94, repeatCount * config.comboRepeatPenalty * 1.2)
                score -= math.min(0.82, patternRepeatCount * 0.36)

                if style == "SAITAMA" and slot == 4 then score += 0.28 end
                if combo.tacticalRole == "PUNISH" then score += 0.08 end
                if combo.name == state.lastComboName then score -= 0.12 end

                score += 0.07 / math.sqrt(attempts + 1)
                candidates[#candidates + 1] = {
                    combo = combo,
                    index = index,
                    score = score,
                    attempts = attempts,
                }
                bestScore = math.max(bestScore, score)
            end
        end
    end

    if #candidates == 0 then return nil end
    table.sort(candidates, function(a, b) return a.score > b.score end)
    while #candidates > 5 do
        table.remove(candidates)
    end

    local choices = {}
    for _, candidate in ipairs(candidates) do
        if candidate.score >= bestScore - 0.48 then
            choices[#choices + 1] = candidate
        end
    end
    if #choices == 0 then choices[1] = candidates[1] end
    if #choices == 1 then return choices[1].combo, choices[1].index end

    local totalWeight = 0
    for _, candidate in ipairs(choices) do
        candidate.weight = math.exp((candidate.score - bestScore) / 0.25)
            / math.sqrt(candidate.attempts + 1)
        totalWeight += candidate.weight
    end

    local roll = math.random() * totalWeight
    for _, candidate in ipairs(choices) do
        roll -= candidate.weight
        if roll <= 0 then return candidate.combo, candidate.index end
    end

    return choices[1].combo, choices[1].index
end

local function chooseBasicAttackCount(target)
    state.updateOpponentProfile(target)
    local profile = state.opponentProfiles[state.getTargetProfileKey(target)]
    local blocking = state.targetBlocking == true and 1 or tonumber(profile and profile.blocking) or 0
    local attacking = state.targetAttacking == true and 1 or tonumber(profile and profile.attacking) or 0
    local dodging = state.targetDodging == true and 1 or tonumber(profile and profile.dodging) or 0
    local distance = state.distTo(target)
    local context = state.getLearningContext(target)
    local weights = {[2] = 2.8, [3] = 4.6, [4] = 3.2}

    if blocking >= 0.5 then
        weights[2] += 1.8
        weights[4] *= 0.55
    end
    if attacking >= 0.5 then
        weights[4] += 1.4
        weights[2] *= 0.72
    end
    if dodging >= 0.35 or distance > 5.5 then
        weights[2] += 1.1
        weights[4] *= 0.72
    end
    if targetIsStunned(target) then
        weights[3] += 1.4
        weights[4] += 0.7
    end

    local _, predictionConfidence, predictedInfo = state.getPredictedOpponentAttack(target)
    if predictedInfo and predictionConfidence >= 0.58 then
        local predictedKind = string.upper(tostring(predictedInfo.animationKind or "UNKNOWN"))
        if predictedKind == "M1" then
            weights[4] += predictionConfidence * 0.75
        elseif predictedKind == "BARRAGE" or predictedKind == "ABILITY" then
            weights[2] += predictionConfidence * 0.8
            weights[4] *= 0.78
        end
    end

    local recent = profile and profile.recentM1Lengths or {}
    local lengthStats = profile and profile.m1LengthStats or {}
    for count = 2, 4 do
        local stats = lengthStats and lengthStats[tostring(count)]
        local contextStats = stats and stats.contexts and stats.contexts[context]
        local attempts = tonumber(contextStats and contextStats.attempts) or 0
        local rewardTotal = tonumber(contextStats and contextStats.rewardTotal) or 0
        local punished = tonumber(contextStats and contextStats.punished) or 0
        if attempts < 2 then
            attempts = tonumber(stats and stats.attempts) or 0
            rewardTotal = tonumber(stats and stats.rewardTotal) or 0
            punished = tonumber(stats and stats.punished) or 0
        end
        if attempts > 0 then
            local averageReward = rewardTotal / attempts
            local punishRate = punished / attempts
            local confidence = attempts / (attempts + 4)
            local adjustment = (averageReward - 0.5) * 1.8 * confidence - punishRate * 0.85 * confidence
            weights[count] *= math.clamp(math.exp(adjustment), 0.42, 1.85)
        end
    end

    for _, count in ipairs(recent) do
        if weights[count] then weights[count] *= 0.58 end
    end
    if recent[#recent] and weights[recent[#recent]] then
        weights[recent[#recent]] *= 0.72
    end

    local total = weights[2] + weights[3] + weights[4]
    local roll = math.random() * total
    local selected = 3
    for count = 2, 4 do
        roll -= weights[count]
        if roll <= 0 then
            selected = count
            break
        end
    end

    if profile then
        table.insert(recent, selected)
        while #recent > 6 do
            table.remove(recent, 1)
        end
    end

    return selected
end

local function startBasicAttacks(target, attackCount, continueIntoCombo, wallCombo)
    if state.busy or state.recording then return false end

    attackCount = math.clamp(math.floor(tonumber(attackCount) or 4), 1, 4)
    local extensionCombo
    local extensionIndex
    local extensionSelected = false
    if attackCount == 4 and not continueIntoCombo and not wallCombo then
        extensionCombo, extensionIndex = getImmediateM1Extension(target, state.distTo(target))
    end
    state.busy = true
    state.busySince = os.clock()
    state.comboTarget = target
    state.noteCombatActivity()
    state.comboToken += 1

    local token = state.comboToken
    if not manualMovementActive() and not wallCombo and state.distTo(target) <= config.attackRange then
        state.maintainCombatFootwork(target, state.distTo(target), true)
    end

    local initialMovementState = state.getTargetMovementState(target)
    local initialMovementSamples = initialMovementState ~= "UNKNOWN" and {[initialMovementState] = 1} or {}
    local basicAttempt = {
        combo = nil,
        comboName = "Basic M1",
        plannedAttackCount = attackCount,
        target = target,
        context = state.getLearningContext(target),
        startDistance = state.distTo(target),
        startTargetHealth = state.getHealth(target),
        startPlayerHealth = state.getHumanoid(localPlayer.Character) and state.getHumanoid(localPlayer.Character).Health or nil,
        startedAt = os.clock(),
        playerDamageCounterStart = state.localDamageCounter,
        playerDamaged = false,
        playerDamageAmount = 0,
        pending = 0,
        attempted = 0,
        hits = 0,
        misses = 0,
        unconfirmed = 0,
        damage = 0,
        currentStunChain = 0,
        maxStunChain = 0,
        lastConfirmedHitAt = 0,
        movementStateSamples = initialMovementSamples,
        lastMovementSampleAt = 0,
        closed = false,
        finalized = false,
    }
    state.activeComboAttempt = basicAttempt
    local sentM1Count = 0

    setFeedbackTarget("Basic M1", nil)
    state.combatMode = "ATTACKING"
    state.lastDecision = "basic M1 string"

    task.spawn(function()
        state.log("BASIC M1 STRING START | " .. target.Name)

        for i = 1, attackCount do
            if not comboShouldContinue(token, target) then
                break
            end

            if state.targetBlocking == true and not state.isBehindGuard(target) and not (continueIntoCombo and targetIsStunned(target)) then
                state.log("BASIC M1 STOPPED | target is guarding from the front")
                break
            end

            if not waitForRange(token, target) then
                state.log("BASIC M1 STOPPED | target out of range or obstructed")
                break
            end

            if not waitForM1Ready(token, target) then
                state.log("BASIC M1 STOPPED | game M1 cooldown did not clear")
                break
            end

            local finisherType = attackCount == 4 and i == 4 and config.basicFinisher or "NORMAL"
            if finisherType == "AUTO" then finisherType = "NORMAL" end
            if i == 4 then finisherType = chooseContextualFinisher(target, finisherType) end
            local comboContext = {
                m1Count = i - 1,
                finisherType = finisherType,
                downslamPending = false,
                downslamArmed = false,
                downslamDone = false,
                uppercutArmed = false,
                uppercutDone = false,
            }

            if i == 4 and finisherType == "DOWNSLAM" then
                if not prepareDownslam(token, target, comboContext) then
                    state.log("BASIC FINISHER FALLBACK | normal fourth M1")
                    comboContext.finisherType = "NORMAL"
                end
            elseif i == 4 and finisherType == "UPPERCUT" then
                comboContext.uppercutArmed = sendKey("Space", true)

                if comboContext.uppercutArmed and not waitForLocalFlag("HoldingSpace", true, token, target, 0.14) then
                    sendKey("Space", false)
                    comboContext.uppercutArmed = false
                    comboContext.finisherType = "NORMAL"
                    state.log("UPPERCUT SKIPPED | HoldingSpace was not confirmed")
                end
            end

            state.faceTarget(target)
            local beforeHealth = state.getHealth(target)
            if wallCombo and i == 4 then state.wallComboFourthInputAt = os.clock() end
            local attackName = i == 4 and finisherType or "M1 " .. i
            local actionKey = i == 4 and comboContext.finisherType ~= "NORMAL" and comboContext.finisherType or "M1"
            local attackCheck = beginAttackCheck(target, beforeHealth, attackName, nil, config.hitCheckDelay, actionKey, attackCount == 4 and i == 4)

            if not tapMouse() then
                cancelAttackCheck(attackCheck)

                if comboContext.downslamArmed or comboContext.uppercutArmed then
                    sendKey("Space", false)
                end

                state.log("M1 INPUT FAILED")
                break
            end

            state.lastM1InputAt = os.clock()
            sentM1Count += 1

            if not manualMovementActive() and not wallCombo and i < attackCount then
                state.maintainCombatFootwork(target, state.distTo(target), true)
            end

            if i == 4 and comboContext.finisherType == "DOWNSLAM" and comboContext.downslamArmed then
                comboContext.downslamDone = true
                comboContext.downslamArmed = false
                state.log("DOWNSLAM INPUT | fourth M1 after three M1s while airborne")
            elseif i == 4 and comboContext.finisherType == "UPPERCUT" and comboContext.uppercutArmed then
                sendKey("Space", false)
                comboContext.uppercutArmed = false
                state.log("UPPERCUT INPUT | Space held through fourth M1")
            end

            local gameComboStage = state.getLocalComboStage()
            state.log(string.format("M1 %d/%d | gameCombo=%s | M1Ready=%s | distance=%.1f", i, attackCount, tostring(gameComboStage), tostring(state.getLocalM1Ready()), state.distTo(target)))

            if i == 3 and attackCount == 4 and extensionCombo and not continueIntoCombo
                and not manualMovementActive() then
                local confirmDeadline = os.clock() + config.m1ThirdHitExtensionWait
                repeat
                    local lastHitAge = os.clock() - (tonumber(state.lastConfirmedDamageAt) or 0)
                    if basicAttempt.hits > 0 or state.lastConfirmedDamageCharacter == target.Character
                        and lastHitAge <= config.m1ThirdHitExtensionHitGrace then
                        break
                    end
                    task.wait(0.012)
                until os.clock() >= confirmDeadline

                local extensionAction = extensionCombo.actions[1]
                local extensionSlot = tonumber(extensionAction and extensionAction.slot)
                local extensionNow = os.clock()
                local extensionDistance = state.distTo(target)
                local lastHitAge = extensionNow - (tonumber(state.lastConfirmedDamageAt) or 0)
                local confirmedChainHit = basicAttempt.hits > 0
                    or state.lastConfirmedDamageCharacter == target.Character
                    and lastHitAge <= config.m1ThirdHitExtensionHitGrace
                local opponentState = state.getOpponentCombatState(target, extensionDistance)
                local vulnerable = confirmedChainHit or targetIsStunned(target)
                    or opponentState == "STUNNED" or opponentState == "RECOVERING"
                    or opponentState == "GUARD_RECOVERY" or opponentState == "DOWNED"
                    or opponentState == "AIRBORNE"
                local skillReady = extensionSlot and state.isCharacterSkillAllowed(extensionSlot, false)
                    and extensionNow >= (tonumber(state.cooldowns[extensionSlot]) or 0)
                    and extensionDistance <= state.getSkillMaxRange(extensionSlot) + 0.35
                    and state.hasLineOfSight(target)

                if vulnerable and skillReady then
                    extensionSelected = true
                    state.log("M1 EXTENSION DECISION | third M1 connected; skipping ragdoll fourth hit for ready Skill " .. tostring(extensionSlot) .. " via " .. extensionCombo.name)
                    break
                end
            end
        end

        closeComboAttempt(basicAttempt)
        if state.activeComboAttempt == basicAttempt then
            state.activeComboAttempt = nil
        end

        if token == state.comboToken then
            if continueIntoCombo and sentM1Count == attackCount then
                state.nextComboAllowedAt = os.clock()
            end
            task.wait(extensionSelected and 0.01 or config.basicComboEndDelay)
            releaseInjected()

            if wallCombo and sentM1Count == attackCount then
                state.wallComboHitConfirmed = false
                state.wallComboConfirmUntil = state.wallComboFourthInputAt + config.wallComboDashDelay
                repeat
                    state.wallComboHitConfirmed = state.lastConfirmedDamageCharacter == target.Character
                        and (tonumber(state.lastConfirmedDamageAt) or 0) >= state.wallComboFourthInputAt
                    if state.wallComboHitConfirmed then break end
                    task.wait(0.01)
                until os.clock() >= state.wallComboConfirmUntil

                if not state.wallComboHitConfirmed then
                    state.wallComboConfirmUntil = os.clock() + 0.10
                    repeat
                        state.wallComboHitConfirmed = state.lastConfirmedDamageCharacter == target.Character
                            and (tonumber(state.lastConfirmedDamageAt) or 0) >= state.wallComboFourthInputAt
                        if state.wallComboHitConfirmed then break end
                        task.wait(0.01)
                    until os.clock() >= state.wallComboConfirmUntil
                end

                if state.wallComboHitConfirmed and state.enabled and token == state.comboToken
                    and state.targetAlive(target) and not manualMovementActive()
                    and state.distTo(target) >= 4 and os.clock() >= state.dashReadyAt then
                    state.wallComboScanAt = 0
                    local surface = state.getWallComboSurface(target)
                    if surface then
                        state.faceTarget(target, getDashAimLeadTime(target))
                        if sendDash("Forward", target, "COMBO_CHASE") then
                            state.lastDecision = surface.isTrashCan and "wall combo converted off a trash can with a timed forward dash"
                                or "wall combo converted off the nearby solid surface with a timed forward dash"
                            state.log("WALL COMBO DASH | surface=" .. tostring(surface.name) .. " | delay=" .. tostring(config.wallComboDashDelay))
                            task.wait(0.18)
                        end
                    else
                        state.log("WALL COMBO FOLLOW-UP SKIPPED | target moved away from the surface")
                    end
                elseif not state.wallComboHitConfirmed then
                    state.log("WALL COMBO FOLLOW-UP SKIPPED | fourth M1 hit was not confirmed")
                end
            end

            state.busy = false
            state.busySince = nil
            state.comboTarget = nil
            state.lastBasicAttack = os.clock()
            state.nextComboAllowedAt = extensionSelected and os.clock() or os.clock() + 0.12
            state.log(wallCombo and "WALL COMBO STRING END" or "BASIC M1 STRING END")
            if extensionSelected and extensionCombo and state.targetAlive(target) and not manualMovementActive() then
                state.nextComboAllowedAt = os.clock()
                task.defer(function()
                    if state.destroyed or not state.enabled or state.busy or state.dashing
                        or manualMovementActive() or not state.targetAlive(target) then
                        return
                    end

                    local extensionAction = extensionCombo.actions[1]
                    local extensionSlot = tonumber(extensionAction and extensionAction.slot)
                    local extensionDistance = state.distTo(target)
                    local extensionStillReady = extensionSlot and state.isCharacterSkillAllowed(extensionSlot, false)
                        and os.clock() >= (tonumber(state.cooldowns[extensionSlot]) or 0)
                        and extensionDistance <= state.getSkillMaxRange(extensionSlot) + 0.35
                        and state.hasLineOfSight(target)

                    if extensionStillReady and startRecordedCombo(extensionCombo, target, extensionIndex) then
                        state.combatMode = "M1 EXTENSION"
                        state.lastDecision = "three-hit M1 opening converted directly into " .. extensionCombo.name
                    else
                        state.log("M1 EXTENSION CANCELLED | route no longer ready; using the fourth M1 instead")
                        startBasicAttacks(target, 1)
                    end
                end)
            elseif continueIntoCombo and state.targetAlive(target) and not manualMovementActive() then
                if sentM1Count == attackCount then
                    state.dashHitComboTarget = target
                    state.dashHitComboUntil = os.clock() + config.dashHitComboFollowupWindow
                    state.nextComboAllowedAt = os.clock()
                    state.log("DASH HIT M1 FOLLOW-UP COMPLETE | " .. tostring(sentM1Count) .. " M1 inputs; selecting combo extension")
                    task.defer(function()
                        if state.destroyed or not state.enabled or state.busy or state.dashing
                            or manualMovementActive() or state.dashHitComboTarget ~= target
                            or not state.targetAlive(target) then
                            return
                        end

                        local currentDistance = state.distTo(target)
                        local combo, index = getNextCombo(target, currentDistance, true, true)
                        if not combo then
                            combo, index = getNextCombo(target, currentDistance, false, true)
                        end
                        if not combo then
                            combo, index = getNextCombo(target, currentDistance, true)
                        end
                        if not combo then
                            combo, index = getNextCombo(target, currentDistance)
                        end
                        if combo and startRecordedCombo(combo, target, index) then
                            state.dashHitComboTarget = nil
                            state.dashHitComboUntil = 0
                            state.combatMode = "DASH HIT EXTENSION"
                            state.lastDecision = "three M1s after dash hit; immediately continuing with " .. combo.name
                        end
                    end)
                else
                    state.dashHitComboTarget = nil
                    state.dashHitComboUntil = 0
                    state.log("DASH HIT M1 FOLLOW-UP INTERRUPTED | " .. tostring(sentM1Count) .. "/" .. tostring(attackCount) .. " M1 inputs; no premature combo transition")
                end
            end
        end
    end)

    return true
end

state.isTrashCanPart = function(part)
    local current = part
    for _ = 1, 4 do
        if not current then break end
        local name = string.lower(current.Name)
        if string.find(name, "trash", 1, true) or string.find(name, "garbage", 1, true) then
            return true
        end
        current = current.Parent
    end
    return false
end

state.getNearbyTrashCan = function(target)
    local now = os.clock()
    if state.trashCanScanTarget == target and now - state.trashCanScanAt < 0.75 then
        return state.trashCanCache
    end

    state.trashCanScanTarget = target
    state.trashCanScanAt = now
    state.trashCanCache = nil

    local targetRoot = target and state.getRoot(target.Character)
    if not targetRoot then return nil end

    local overlapParams = OverlapParams.new()
    overlapParams.FilterType = Enum.RaycastFilterType.Exclude
    overlapParams.FilterDescendantsInstances = {localPlayer.Character, target.Character}
    overlapParams.MaxParts = 150

    local nearestPart
    local nearestDistance = config.trashCanSearchRadius
    local nearbyParts = Workspace:GetPartBoundsInRadius(targetRoot.Position, config.trashCanSearchRadius, overlapParams)
    for _, part in ipairs(nearbyParts) do
        if part:IsA("BasePart") and part.CanCollide and state.isTrashCanPart(part) then
            local currentDistance = (part.Position - targetRoot.Position).Magnitude
            if currentDistance < nearestDistance then
                nearestPart = part
                nearestDistance = currentDistance
            end
        end
    end

    if nearestPart then
        state.trashCanCache = {
            part = nearestPart,
            position = nearestPart.Position,
            distance = nearestDistance,
        }
    end

    return state.trashCanCache
end

state.getWallComboSurface = function(target)
    local now = os.clock()
    if state.wallComboScanTarget == target and now - state.wallComboScanAt < config.wallComboScanInterval then
        return state.wallComboSurfaceCache
    end

    state.wallComboScanTarget = target
    state.wallComboScanAt = now
    state.wallComboSurfaceCache = nil

    local myRoot = state.getRoot(localPlayer.Character)
    local targetRoot = target and state.getRoot(target.Character)
    if not myRoot or not targetRoot then return nil end

    local toward = Vector3.new(targetRoot.Position.X - myRoot.Position.X, 0, targetRoot.Position.Z - myRoot.Position.Z)
    if toward.Magnitude < 0.05 then return nil end
    toward = toward.Unit

    local raycast = RaycastParams.new()
    raycast.FilterType = Enum.RaycastFilterType.Exclude
    raycast.FilterDescendantsInstances = {localPlayer.Character, target.Character}
    raycast.IgnoreWater = true

    local origin = targetRoot.Position + toward * 0.85 + Vector3.new(0, 1.35, 0)
    for _, angle in ipairs({0, -0.24, 0.24}) do
        local direction = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), angle):VectorToWorldSpace(toward)
        local hit = Workspace:Raycast(origin, direction * config.wallComboSurfaceDistance, raycast)
        local part = hit and hit.Instance
        if part and part:IsA("BasePart") and part.CanCollide and part.Transparency < config.pathTransparentPassThrough then
            state.wallComboSurfaceCache = {
                part = part,
                name = part.Name,
                position = hit.Position,
                distance = hit.Distance,
                isTrashCan = state.isTrashCanPart(part),
            }
            break
        end
    end

    if not state.wallComboSurfaceCache and config.trashCanEnabled then
        local overlapParams = OverlapParams.new()
        overlapParams.FilterType = Enum.RaycastFilterType.Exclude
        overlapParams.FilterDescendantsInstances = {localPlayer.Character, target.Character}
        overlapParams.MaxParts = 150
        local nearestPart
        local nearestDistance = config.wallComboSurfaceDistance
        for _, part in ipairs(Workspace:GetPartBoundsInRadius(targetRoot.Position, config.trashCanSearchRadius, overlapParams)) do
            if part:IsA("BasePart") and part.CanCollide and state.isTrashCanPart(part) then
                local offset = Vector3.new(part.Position.X - targetRoot.Position.X, 0, part.Position.Z - targetRoot.Position.Z)
                local distanceFromTarget = offset.Magnitude
                if distanceFromTarget > 0.05 and distanceFromTarget <= nearestDistance
                    and offset.Unit:Dot(toward) >= 0.12 then
                    nearestPart = part
                    nearestDistance = distanceFromTarget
                end
            end
        end

        if nearestPart then
            state.wallComboSurfaceCache = {
                part = nearestPart,
                name = nearestPart.Name,
                position = nearestPart.Position,
                distance = nearestDistance,
                isTrashCan = true,
            }
        end
    end

    return state.wallComboSurfaceCache
end

state.tryPositionForTrashCan = function(target, distance)
    local now = os.clock()
    if not config.trashCanEnabled or state.busy or state.dashing or manualMovementActive()
        or not state.targetAlive(target) or distance < config.wallComboMinRange or distance > math.min(config.trashCanSetupRange, config.wallComboMaxRange)
        or state.targetBlocking == true or state.targetAttacking == true
        or now < state.wallComboReadyAt or now < state.dashReadyAt or now < state.nextComboAllowedAt then
        state.trashCanSetupStartedAt = 0
        return false
    end

    if state.trashCanSetupTarget ~= target then
        state.trashCanSetupTarget = target
        state.trashCanSetupStartedAt = 0
        state.trashCanSetupFailedUntil = 0
    end
    if now < state.trashCanSetupFailedUntil then return false end

    local trashCan = state.getNearbyTrashCan(target)
    if not trashCan or trashCan.distance > config.wallComboSurfaceDistance then
        state.trashCanSetupStartedAt = 0
        return false
    end

    local myRoot = state.getRoot(localPlayer.Character)
    local targetRoot = state.getRoot(target.Character)
    local humanoid = state.getHumanoid(localPlayer.Character)
    if not myRoot or not targetRoot or not humanoid then return false end
    if humanoid.Health <= humanoid.MaxHealth * config.criticalHealthPercent then
        state.trashCanSetupStartedAt = 0
        return false
    end

    local toTrashCan = Vector3.new(trashCan.position.X - targetRoot.Position.X, 0, trashCan.position.Z - targetRoot.Position.Z)
    if toTrashCan.Magnitude < 0.1 then return false end

    local desiredPosition = targetRoot.Position - toTrashCan.Unit * config.trashCanStandOff
    local currentFromTarget = Vector3.new(myRoot.Position.X - targetRoot.Position.X, 0, myRoot.Position.Z - targetRoot.Position.Z)
    local aligned = currentFromTarget.Magnitude > 0.1 and currentFromTarget.Unit:Dot(-toTrashCan.Unit) >= 0.78
    local desiredDistance = (Vector3.new(myRoot.Position.X, 0, myRoot.Position.Z) - Vector3.new(desiredPosition.X, 0, desiredPosition.Z)).Magnitude

    if aligned and desiredDistance <= 1.25 then
        state.trashCanSetupStartedAt = 0
        return false
    end

    if state.trashCanSetupStartedAt <= 0 then
        state.trashCanSetupStartedAt = now
    elseif now - state.trashCanSetupStartedAt >= 3.5 then
        state.trashCanSetupStartedAt = 0
        state.trashCanSetupFailedUntil = now + 5
        state.lastDecision = "trash can setup timed out; returning to normal combat"
        return false
    end

    if now >= state.trashCanSetupAt then
        state.trashCanSetupAt = now + config.trashCanSetupInterval
        stopApproaching()
        humanoid:MoveTo(desiredPosition)
    end

    state.faceTarget(target)
    state.combatMode = "TRASH CAN SETUP"
    state.lastDecision = "positioning on the opposite side of a nearby trash can to set up a wall combo"
    return true
end

state.tryStartWallCombo = function(target, distance)
    local now = os.clock()
    if not config.wallComboEnabled or state.busy or state.dashing or state.recording or manualMovementActive()
        or not state.targetAlive(target) or now < state.wallComboReadyAt or now < state.nextComboAllowedAt
        or now < state.dashReadyAt or distance < config.wallComboMinRange or distance > config.wallComboMaxRange
        or state.targetBlocking == true or state.targetAttacking == true or not state.hasLineOfSight(target) then
        return false
    end

    local surface = state.getWallComboSurface(target)
    if not surface or surface.distance > config.wallComboSurfaceDistance then return false end

    if not startBasicAttacks(target, 4, false, true) then return false end

    state.wallComboReadyAt = now + config.wallComboCooldown
    state.combatMode = "WALL COMBO"
    state.lastDecision = surface.isTrashCan and "setting up a four-hit wall combo against a trash can"
        or "setting up a four-hit wall combo against nearby terrain"
    state.log("WALL COMBO START | surface=" .. tostring(surface.name) .. " | distance=" .. string.format("%.1f", surface.distance))
    return true
end

state.getHeldTrashCan = function()
    local character = localPlayer.Character
    if not character then return false end

    local root = state.getRoot(character)
    local humanoid = state.getHumanoid(character)
    for _, object in ipairs({character, root, humanoid}) do
        if object then
            for _, attributeName in ipairs({"HoldingTrashCan", "HasTrashCan", "CarryingTrashCan", "HoldingGarbage"}) do
                if object:GetAttribute(attributeName) == true then
                    return true, object
                end
            end
        end
    end

    for _, object in ipairs(character:GetDescendants()) do
        if object:IsA("BasePart") and state.isTrashCanPart(object) then
            return true, object
        end
    end

    return false
end

state.getNearbyTrashCanForLocal = function(target)
    local root = state.getRoot(localPlayer.Character)
    if not root then return nil end

    local overlapParams = OverlapParams.new()
    overlapParams.FilterType = Enum.RaycastFilterType.Exclude
    overlapParams.FilterDescendantsInstances = {localPlayer.Character, target and target.Character}
    overlapParams.MaxParts = 100

    local nearestPart
    local nearestDistance = config.trashCanPickupRange
    for _, part in ipairs(Workspace:GetPartBoundsInRadius(root.Position, config.trashCanPickupRange, overlapParams)) do
        if part:IsA("BasePart") and part.CanCollide and state.isTrashCanPart(part) then
            local currentDistance = (part.Position - root.Position).Magnitude
            if currentDistance < nearestDistance then
                nearestPart = part
                nearestDistance = currentDistance
            end
        end
    end

    if nearestPart then
        return {part = nearestPart, position = nearestPart.Position, distance = nearestDistance}
    end
    return nil
end

state.tryUseTrashCan = function(target, distance, allowPickup)
    if not config.trashCanEnabled or state.busy or state.dashing or state.recording
        or state.behaviorLearningActive or manualMovementActive() or state.isLocalRagdolled()
        or state.isLocalRagdollRecovering() or not state.targetAlive(target) then
        return false
    end
    if state.trashCanActionBusy then return true end

    local character = localPlayer.Character
    local humanoid = state.getHumanoid(character)
    local root = state.getRoot(character)
    local targetRoot = state.getRoot(target.Character)
    local targetHumanoid = state.getHumanoid(target.Character)
    if not humanoid or not root or not targetRoot or not targetHumanoid or humanoid.Health <= 0 then return false end

    local now = os.clock()
    local holding, heldObject = state.getHeldTrashCan()
    if holding then
        state.trashCanHeldPart = heldObject
        if state.trashCanHeldSince <= 0 then state.trashCanHeldSince = now end

        if distance > config.trashCanThrowMaximumRange or not state.hasLineOfSight(target) then
            local predicted = state.getPredictedTargetPosition(target, 0.16, false) or targetRoot.Position
            if now - (tonumber(state.trashCanLastCarryMoveAt) or 0) >= 0.35 then
                state.trashCanLastCarryMoveAt = now
                humanoid:MoveTo(predicted)
            end
            state.faceTarget(target)
            state.combatMode = "TRASH CAN CARRY"
            state.lastDecision = "closing to throwing range while carrying a trash can"
            return true
        end

        local targetHealthPercent = targetHumanoid.Health / math.max(targetHumanoid.MaxHealth, 1)
        local shouldThrow = state.targetBlocking == true
            or targetHealthPercent <= config.trashCanThrowHealthPercent
            or distance <= 18
            or now - state.trashCanHeldSince >= 8
        if not shouldThrow or now < state.trashCanThrowAt then
            state.combatMode = "TRASH CAN READY"
            state.lastDecision = "holding a trash can for a guard break or finishing opportunity"
            return true
        end

        state.trashCanActionBusy = true
        state.trashCanThrowAt = now + config.trashCanThrowCooldown
        state.faceTarget(target, 0.12)
        state.combatMode = "TRASH CAN THROW"
        state.lastDecision = "throwing the carried trash can at the current target"
        task.spawn(function()
            if state.isLocalRagdolled() or state.isLocalRagdollRecovering() then
                state.trashCanActionBusy = false
                return
            end
            local sent = tapMouse()
            task.wait(0.35)
            local stillHolding = state.getHeldTrashCan()
            state.trashCanActionBusy = false
            if sent and not stillHolding then
                state.trashCanHeldPart = nil
                state.trashCanHeldSince = 0
                state.log("TRASH CAN THROW INPUT SENT")
            else
                state.log("TRASH CAN THROW NOT CONFIRMED | keeping normal combat available")
            end
        end)
        return true
    end

    state.trashCanHeldPart = nil
    state.trashCanHeldSince = 0
    if allowPickup ~= true then return false end

    local opponentCombatState = state.getOpponentCombatState(target, distance)
    if now < state.trashCanPickupAt or distance < config.trashCanPickupTargetMinimumDistance
        or distance > 30 or targetHumanoid.Health <= 0
        or state.targetAttacking == true or humanoid.Health <= humanoid.MaxHealth * 0.30
        or opponentCombatState == "RECOVERING" or opponentCombatState == "GUARD_RECOVERY"
        or opponentCombatState == "STUNNED" or opponentCombatState == "DOWNED" then
        return false
    end

    local ultimateCharge = state.getUltimateCharge()
    if config.autoUltimate and ultimateCharge and ultimateCharge >= config.ultimateMinimumCharge
        and distance <= config.ultimateRange and state.hasLineOfSight(target) then
        return false
    end

    local trashCan = state.getNearbyTrashCanForLocal(target)
    if not trashCan then return false end
    if (trashCan.position - targetRoot.Position).Magnitude < config.trashCanPickupTargetMinimumDistance then return false end

    for _, otherPlayer in ipairs(Players:GetPlayers()) do
        if otherPlayer ~= localPlayer and otherPlayer.Character then
            local otherRoot = state.getRoot(otherPlayer.Character)
            if otherRoot and (otherRoot.Position - trashCan.position).Magnitude < 8 then
                return false
            end
        end
    end

    state.trashCanActionBusy = true
    state.trashCanPickupAt = now + config.trashCanPickupCooldown
    state.faceTarget(target)
    state.combatMode = "TRASH CAN PICKUP"
    state.lastDecision = "picking up a nearby trash can while the opponent is outside immediate attack range"
    task.spawn(function()
        if state.isLocalRagdolled() or state.isLocalRagdollRecovering() then
            state.trashCanActionBusy = false
            return
        end
        local currentRoot = state.getRoot(localPlayer.Character)
        if currentRoot and trashCan.part and trashCan.part.Parent then
            local toCan = Vector3.new(trashCan.position.X - currentRoot.Position.X, 0, trashCan.position.Z - currentRoot.Position.Z)
            if toCan.Magnitude > 0.05 then
                currentRoot.CFrame = CFrame.lookAt(currentRoot.Position, currentRoot.Position + toCan.Unit)
            end
            tapMouse()
        end
        task.wait(0.4)
        local isHolding, object = state.getHeldTrashCan()
        state.trashCanActionBusy = false
        if isHolding then
            state.trashCanHeldPart = object
            state.trashCanHeldSince = os.clock()
            state.log("TRASH CAN PICKUP CONFIRMED")
        else
            state.log("TRASH CAN PICKUP NOT CONFIRMED")
        end
    end)
    return true
end

local function releaseAutoBlock(reason)
    if not state.blockHeld then return false end

    local localBlocking = getLocalBlockingState()
    sendKey("F", false)
    state.blockHeld = false
    state.blockUntil = 0
    state.lastBlockReleasedAt = os.clock()
    state.lastBlockedAttackKey = state.blockAttackKey or state.lastBlockedAttackKey

    local attempt = state.activeDefenseAttempt

    if attempt then
        local humanoid = state.getHumanoid(localPlayer.Character)
        local tookDamage = attempt.tookDamage or humanoid and humanoid.Health < attempt.health - 0.1

        if tookDamage then
            finishDefenseAttempt(attempt, false, "health decreased while blocking")
        elseif attempt.sawAttack and localBlocking == true then
            attempt.blockStateConfirmed = true
            finishDefenseAttempt(attempt, true, reason or "confirmed attack passed while guard state was active")
        elseif attempt.sawAttack and localBlocking == false then
            finishDefenseAttempt(attempt, false, "confirmed attack passed without an active guard state")
        elseif attempt.sawAttack then
            local root = state.getRoot(localPlayer.Character)
            local displacement = root and (root.Position - attempt.position).Magnitude or math.huge
            if displacement <= 1.0 then
                attempt.blockStateConfirmed = true
                finishDefenseAttempt(attempt, true, "no damage during confirmed attack while holding guard")
            else
                finishDefenseAttempt(attempt, nil, "attack cue passed but guard outcome was ambiguous")
            end
        else
            finishDefenseAttempt(attempt, nil, reason or "block ended without a confirmed attack")
        end
    end

    state.blockAttackKey = nil
    state.blockM1Target = nil
    state.blockM1ThirdSeen = false
    state.blockM1ThirdAt = 0
    state.blockM1LastStage = 0
    state.lastBlockReason = reason or "block released"
    state.log("AUTO BLOCK RELEASED | " .. state.lastBlockReason)
    return true
end

local function autoBlock(target, threatConfidence, threatReason)
    local now = os.clock()
    local attackKey = getCurrentAttackCueKey()
    local attackInfo = state.targetAttackInfo
    local cueAt = attackInfo and (tonumber(attackInfo.eventAt) or tonumber(attackInfo.startedAt))
    local cueAge = cueAt and now - cueAt or math.huge
    local cueConfidence = tonumber(attackInfo and attackInfo.confidence) or 0
    local targetCharacter = target.Character
    local targetStats = state.getCharacterCombatStats(targetCharacter)
    local m1Stage = tonumber(attackInfo and attackInfo.animationChainIndex) or tonumber(targetStats and targetStats.comboStage) or 0
    local isM1Attack = attackInfo and (attackInfo.animationKind == "M1"
        or tostring(attackInfo.identifier or ""):find("M1_COMBO_STAGE_", 1, true) ~= nil)
    local animationName = string.lower(tostring(attackInfo and attackInfo.animationName or ""))
    local explicitDownslam = animationName:find("downslam", 1, true) ~= nil
        or animationName:find("down slam", 1, true) ~= nil
        or animationName:find("downward slam", 1, true) ~= nil
    local explicitUppercut = animationName:find("uppercut", 1, true) ~= nil
    local targetAirborne = state.targetState(target) == "airborne"
    local targetHoldingSpace = targetStats and targetStats.holdingSpace == true
    local downslamming = explicitDownslam
        or isM1Attack and m1Stage >= 4 and targetAirborne and not targetHoldingSpace and not explicitUppercut

    if state.targetAttacking == true and downslamming and cueAge >= -0.02 and cueAge <= config.blockMaxCueAge then
        if state.busy then
            cancelAutomation()
        end
        releaseAutoBlock("opponent downslam detected; evading instead of holding guard")
        local direction = chooseDodgeDirection and chooseDodgeDirection(target, true)
        if direction and not manualMovementActive() and not state.dashing and now >= state.dashReadyAt
            and sendDash(direction, target, "DOWNSLAM_EVADE") then
            state.lastDodgeDirection = direction
            state.combatMode = "EVADING DOWNSLAM"
            state.lastDecision = "opponent downslam detected; side dashing " .. string.lower(direction)
            state.log("DOWNSLAM EVADE | side dash " .. direction)
        else
            state.combatMode = "EVADING DOWNSLAM"
            state.lastDecision = "opponent downslam detected; released guard and waiting out dash recovery"
            state.lastBlockReason = "downslam detected; no side dash available"
        end
        return true
    end

    local stunned, stunReason = targetIsStunned(target)
    if state.isComboCommitted(target) then
        releaseAutoBlock("confirmed combo chain has offensive priority")
        state.lastBlockReason = "combo commitment active"
        state.lastDecision = "continuing confirmed combo instead of interrupting with block"
        return false
    end
    if stunned then
        releaseAutoBlock("victim stunned: " .. stunReason)
        state.lastBlockReason = "not blocking; victim is stunned"
        state.lastDecision = "maintaining offense; victim is stunned"
        return false
    end

    if not config.autoBlock or state.recording or not state.targetAlive(target) then
        releaseAutoBlock("no valid defensive target or auto-block disabled")
        return false
    end

    local confirmedThreat = attackKey ~= nil
        and state.targetAttacking == true
        and cueAge >= -0.02
        and cueAge <= config.blockMaxCueAge
        and cueConfidence >= config.blockMinimumConfidence
        and threatConfidence >= config.threatBlockThreshold

    if state.blockM1ReleasedTarget == target then
        if now < state.blockM1ReleasedUntil then
            state.lastBlockReason = "third-M1 release window; prioritizing punish"
            state.lastDecision = "staying unblocked after the third M1 to punish the recovery"
            return false
        end
        state.blockM1ReleasedTarget = nil
        state.blockM1ReleasedUntil = 0
    elseif state.blockM1ReleasedTarget ~= nil and now >= state.blockM1ReleasedUntil then
        state.blockM1ReleasedTarget = nil
        state.blockM1ReleasedUntil = 0
    end

    if state.blockHeld then
        local heldFor = now - state.blockStartedAt
        local sameCue = attackKey ~= nil and attackKey == state.blockAttackKey

        if state.blockM1Target == target then
            if isM1Attack and state.activeDefenseAttempt then
                state.activeDefenseAttempt.sawAttack = true
            end
            if isM1Attack and m1Stage > state.blockM1LastStage then
                state.blockM1LastStage = m1Stage
                if m1Stage >= 3 and not state.blockM1ThirdSeen then
                    state.blockM1ThirdSeen = true
                    state.blockM1ThirdAt = now
                    state.log("M1 GUARD CHAIN | third M1 detected; releasing after its hit window")
                end
            end

            if state.blockM1ThirdSeen then
                if now - state.blockM1ThirdAt >= config.blockM1ThirdHitDuration then
                    releaseAutoBlock("blocked the first three M1s; releasing to punish before the finisher")
                    state.blockM1ReleasedTarget = target
                    state.blockM1ReleasedUntil = now + config.blockM1PostReleaseWindow
                    state.counterOpportunityUntil = now + config.counterWindow
                    state.nextComboAllowedAt = now
                    return false
                end
                if heldFor >= config.blockM1MaxHold then
                    releaseAutoBlock("M1 chain guard safety timeout")
                    return false
                end
                state.combatMode = "DEFENDING"
                state.lastDecision = "holding guard through the third M1 hit window before punishing"
                return true
            end

            if heldFor >= config.blockM1MaxHold then
                releaseAutoBlock("M1 chain guard safety timeout before third hit")
                return false
            end
            state.combatMode = "DEFENDING"
            state.lastDecision = "holding guard until the third M1 is blocked"
            return true
        end

        if heldFor >= config.blockMaxHold then
            releaseAutoBlock("maximum block hold reached")
            return false
        end

        if confirmedThreat and sameCue then
            state.blockUntil = math.min(now + config.blockThreatGrace, state.blockStartedAt + config.blockMaxHold)
            state.combatMode = "DEFENDING"
            state.lastDecision = "blocking one confirmed incoming attack"
            state.lastBlockReason = threatReason
            if state.activeDefenseAttempt then
                state.activeDefenseAttempt.sawAttack = true
            end
            return true
        end

        if now < state.blockUntil then
            state.combatMode = "DEFENDING"
            state.lastDecision = "briefly holding block through attack impact"
            return true
        end

        releaseAutoBlock("attack cue ended")
        return false
    end

    if not confirmedThreat then
        state.lastBlockReason = threatReason or "no confirmed incoming attack"
        return false
    end

    if attackKey == state.lastBlockedAttackKey then
        state.lastBlockReason = "this attack cue was already defended"
        return false
    end

    if now - state.lastBlockReleasedAt < config.blockRearmDelay then
        state.lastBlockReason = "defense re-arm delay"
        return false
    end

    if state.busy or state.dashing or state.approaching then
        cancelAutomation()
    end

    if not sendKey("F", true) then
        state.lastBlockReason = "F input unavailable"
        state.log("AUTO BLOCK FAILED | F input unavailable")
        return false
    end

    state.blockHeld = true
    state.blockStartedAt = now
    state.blockUntil = math.min(now + config.blockThreatGrace, now + config.blockMaxHold)
    state.blockM1Target = isM1Attack and target or nil
    state.blockM1ThirdSeen = isM1Attack and m1Stage >= 3 or false
    state.blockM1ThirdAt = state.blockM1ThirdSeen and now or 0
    state.blockM1LastStage = isM1Attack and m1Stage or 0
    state.blockAttackKey = attackKey
    state.lastBlockedAttackKey = attackKey
    state.blockToken += 1
    state.activeDefenseAttempt = beginDefenseAttempt("BLOCK", target)
    setFeedbackTarget("Auto Block", nil)

    if state.activeDefenseAttempt and state.targetAttacking == true then
        state.activeDefenseAttempt.sawAttack = true
    end

    state.combatMode = "DEFENDING"
    state.lastDecision = "blocking one confirmed incoming attack"
    state.lastBlockReason = threatReason
    state.log(string.format(
        "AUTO BLOCK | confidence=%.0f%% | %s",
        threatConfidence * 100,
        threatReason
    ))

    return true
end

local function releaseManualBlockForOffense(reason)
    if state.blockHeld then
        return releaseAutoBlock(reason or "offensive opportunity available")
    end

    local localBlocking = getLocalBlockingState()
    if not state.manualBlockHeld and localBlocking ~= true then return false end

    local now = os.clock()
    if now - state.manualBlockReleaseAt < 0.30 then return true end
    if not sendKey("F", false, true) then
        state.log("MANUAL BLOCK RELEASE FAILED | F key-up unavailable")
        return false
    end

    state.manualBlockHeld = false
    state.manualBlockReleaseAt = now
    state.log("MANUAL BLOCK OVERRIDE | " .. tostring(reason or "no confirmed incoming attack; returning to offense"))
    return true
end

local function getDefenseSuccessRate(name, target)
    local profileKey = target and state.getTargetProfileKey(target)
    local profile = profileKey and state.opponentProfiles[profileKey]
    return getDefenseRate(profile and profile.defenseStats and profile.defenseStats[name])
end

local function shouldDodge(target, threatConfidence)
    local learnedThreatProfile = getDamageThreatProfile(state.targetAttackInfo)
    if state.isComboCommitted(target) and state.teamThreatCount < config.teamDodgeMinimumCount and not learnedThreatProfile then
        return false
    end

    if manualMovementActive() or os.clock() < state.emergencyDodgeReadyAt or os.clock() < state.dashReadyAt then
        return false
    end

    local ownHumanoid = state.getHumanoid(localPlayer.Character)
    if not ownHumanoid or ownHumanoid.MaxHealth <= 0 then return false end

    local healthPercent = ownHumanoid.Health / ownHumanoid.MaxHealth
    local distance = math.min(state.distTo(target), state.teamNearestDistance)
    local teamThreat = state.teamThreatCount >= config.teamDodgeMinimumCount
        and state.teamPressure >= config.teamDodgePressure
        and state.teamNearestDistance <= config.teamThreatRange
    local dodgeRange = teamThreat and config.teamThreatRange or config.emergencyDodgeRange
    local requiredConfidence = config.emergencyDodgeThreshold
    if healthPercent <= 0.40 then requiredConfidence = math.min(requiredConfidence, 0.64) end
    if healthPercent <= 0.25 then requiredConfidence = math.min(requiredConfidence, 0.50) end
    if healthPercent <= 0.15 then requiredConfidence = math.min(requiredConfidence, 0.42) end

    if distance > dodgeRange or threatConfidence < requiredConfidence and not teamThreat then
        return false
    end

    if healthPercent <= config.emergencyDodgeHealth then
        return true
    end

    if state.targetAttacking == true and distance <= config.blockRange then
        local profileKey = state.getTargetProfileKey(target)
        local profile = profileKey and state.opponentProfiles[profileKey]
        local defenseStats = profile and profile.defenseStats or {}
        local blockStats = defenseStats.BLOCK
        local dodgeStats = defenseStats.DODGE
        local blockAttempts = tonumber(blockStats and blockStats.attempts) or 0
        local dodgeAttempts = tonumber(dodgeStats and dodgeStats.attempts) or 0
        local blockRate = getDefenseSuccessRate("BLOCK", target)
        local dodgeRate = getDefenseSuccessRate("DODGE", target)

        if blockAttempts >= 4 and blockRate < 0.55 and dodgeAttempts < 2 then
            return true
        end

        if dodgeAttempts >= 2 and dodgeAttempts > blockAttempts
            and dodgeRate > blockRate + 0.12 then
            return true
        end
    end

    return false
end

local function getGuardFlankPlan(target, requestedSide)
    local root = state.getRoot(localPlayer.Character)
    local targetRoot = target and state.getRoot(target.Character)
    if not root or not targetRoot then return nil end

    local targetPosition = targetRoot.Position
    local targetLook = Vector3.new(targetRoot.CFrame.LookVector.X, 0, targetRoot.CFrame.LookVector.Z)
    local targetRight = Vector3.new(targetRoot.CFrame.RightVector.X, 0, targetRoot.CFrame.RightVector.Z)
    if targetLook.Magnitude < 0.05 or targetRight.Magnitude < 0.05 then return nil end
    targetLook = targetLook.Unit
    targetRight = targetRight.Unit

    local relative = Vector3.new(root.Position.X - targetPosition.X, 0, root.Position.Z - targetPosition.Z)
    local sideSign = requestedSide
    if sideSign ~= 1 and sideSign ~= -1 then
        local currentSide = relative:Dot(targetRight)
        local profileKey = state.getTargetProfileKey(target)
        local profile = profileKey and state.opponentProfiles[profileKey]
        if math.abs(currentSide) > 0.85 then
            sideSign = currentSide > 0 and 1 or -1
        else
            local tracking = state.getTargetTracking(target)
            local lateralSpeed = tracking and tracking.velocity:Dot(targetRight) or 0
            if math.abs(lateralSpeed) >= 1.6 then
                sideSign = lateralSpeed > 0 and -1 or 1
            elseif tonumber(profile and profile.lastGuardFlankSide) ~= 0 then
                sideSign = -(tonumber(profile.lastGuardFlankSide) or 0)
            else
                local origin = root.Position + Vector3.new(0, 1, 0)
                local leftHit = state.raycastCollidable(origin, -targetRight * config.dodgeSideRange, target)
                local rightHit = state.raycastCollidable(origin, targetRight * config.dodgeSideRange, target)
                local leftClearance = leftHit and (origin - leftHit.Position).Magnitude or config.dodgeSideRange
                local rightClearance = rightHit and (origin - rightHit.Position).Magnitude or config.dodgeSideRange
                sideSign = rightClearance >= leftClearance and 1 or -1
            end
        end
        if profile then
            profile.lastGuardFlankSide = sideSign
        end
    end

    local sideGoal = targetPosition + targetLook * 1.25 + targetRight * sideSign * config.guardFlankSideDistance
    local rearGoal = targetPosition - targetLook * config.guardFlankRearDistance + targetRight * sideSign * 2.65
    local faceFrame = CFrame.lookAt(root.Position, Vector3.new(targetPosition.X, root.Position.Y, targetPosition.Z))
    local faceRight = Vector3.new(faceFrame.RightVector.X, 0, faceFrame.RightVector.Z)
    local toSideGoal = Vector3.new(sideGoal.X - root.Position.X, 0, sideGoal.Z - root.Position.Z)
    local projection = toSideGoal:Dot(faceRight)
    local dashDirection

    if math.abs(projection) > 0.20 then
        dashDirection = projection > 0 and "Right" or "Left"
    else
        local origin = root.Position + Vector3.new(0, 1, 0)
        local leftHit = state.raycastCollidable(origin, -faceRight * config.dodgeSideRange, target)
        local rightHit = state.raycastCollidable(origin, faceRight * config.dodgeSideRange, target)
        local leftClearance = leftHit and (origin - leftHit.Position).Magnitude or config.dodgeSideRange
        local rightClearance = rightHit and (origin - rightHit.Position).Magnitude or config.dodgeSideRange
        dashDirection = rightClearance >= leftClearance and "Right" or "Left"
    end

    return sideSign, dashDirection, sideGoal, rearGoal
end

local function updateGuardFlankRoute(target, mode)
    if not config.allowSideDashes or manualMovementActive() then return false end

    mode = mode or "GUARD"

    local root = state.getRoot(localPlayer.Character)
    local humanoid = state.getHumanoid(localPlayer.Character)
    local targetRoot = target and state.getRoot(target.Character)
    if not root or not humanoid or not targetRoot then return false end

    local now = os.clock()
    if state.guardFlankTarget ~= target or state.guardFlankMode ~= mode or state.guardFlankPhase == "NONE"
        or now - state.guardFlankStartedAt > config.guardFlankRouteTimeout then
        local sideSign, dashDirection = getGuardFlankPlan(target)
        if not sideSign then return false end
        restoreCameraLock(target)
        state.faceTarget(target, 0)
        state.guardFlankTarget = target
        state.guardFlankMode = mode
        state.guardFlankSide = sideSign
        state.guardFlankDashDirection = dashDirection
        state.guardFlankPhase = "SIDE"
        state.guardFlankStartedAt = now
        state.guardFlankAt = 0
        state.guardFlankMoveAt = 0
        suspendCameraLock(target, config.guardFlankCameraPause, mode == "SURPRISE" and "surprise flank" or "guard flank")
    end

    if state.guardFlankPhase ~= "ATTACK" then
        suspendCameraLock(target, config.guardFlankCameraPause, mode == "SURPRISE" and "surprise flank" or "guard flank")
    end

    local _, dashDirection, sideGoal, rearGoal = getGuardFlankPlan(target, state.guardFlankSide)
    if not sideGoal or not rearGoal then return false end
    state.guardFlankDashDirection = dashDirection

    local sideDistance = (Vector3.new(root.Position.X, 0, root.Position.Z) - Vector3.new(sideGoal.X, 0, sideGoal.Z)).Magnitude
    local rearDistance = (Vector3.new(root.Position.X, 0, root.Position.Z) - Vector3.new(rearGoal.X, 0, rearGoal.Z)).Magnitude

    if state.guardFlankPhase == "SIDE" and sideDistance <= 2.6 then
        state.guardFlankPhase = "REAR"
    end

    if state.guardFlankPhase == "REAR" and (state.isBehindGuard(target) or rearDistance <= 2.8) then
        state.guardFlankPhase = "ATTACK"
        restoreCameraLock(target)
        state.faceTarget(target, getAttackAimLeadTime(target))
        state.log((mode == "SURPRISE" and "SURPRISE FLANK COMPLETE" or "GUARD FLANK COMPLETE") .. " | reached the opponent's side/rear angle; camera lock restored")
        return false
    end

    if state.guardFlankPhase == "ATTACK" then
        return false
    end

    local goal = state.guardFlankPhase == "SIDE" and sideGoal or rearGoal
    if not state.dashing then
        if state.guardFlankPhase == "SIDE" and state.guardFlankAt == 0
            and sideDistance > config.guardFlankMinimumRange and now >= state.dashReadyAt then
            if sendDash(dashDirection, target, "GUARD_FLANK") then
                state.guardFlankAt = now
                state.combatMode = mode == "SURPRISE" and "SURPRISE FLANK" or "FLANKING GUARD"
                state.lastDecision = mode == "SURPRISE"
                    and "temporarily releasing camera lock and side-dashing around the opponent for a blind-side opening"
                    or "temporarily releasing camera lock and side-dashing to the open side before cutting behind the guard"
                state.log("GUARD FLANK DASH | direction=" .. dashDirection .. " | side=" .. tostring(state.guardFlankSide))
                return true
            end
        end

        if now - state.guardFlankMoveAt >= config.guardFlankMoveInterval then
            humanoid:MoveTo(goal)
            state.guardFlankMoveAt = now
        end
        if not cameraLockPausedFor(target) then
            state.faceTarget(target)
        end
    end

    state.combatMode = mode == "SURPRISE" and "SURPRISE FLANK" or "FLANKING GUARD"
    state.lastDecision = mode == "SURPRISE"
        and (state.guardFlankPhase == "SIDE" and "taking a blind-side angle using learned movement habits" or "cutting behind the opponent for a surprise attack")
        or (state.guardFlankPhase == "SIDE" and "moving around the opponent's guard to reach the side angle" or "cutting behind the opponent before attacking through the guard")
    return true
end

chooseDodgeDirection = function(target, sideOnly)
    if sideOnly and not config.allowSideDashes then return nil end

    local root = state.getRoot(localPlayer.Character)
    local targetRoot = target and state.getRoot(target.Character)
    if not root or not targetRoot then return nil end

    local toward = Vector3.new(targetRoot.Position.X - root.Position.X, 0, targetRoot.Position.Z - root.Position.Z)
    if toward.Magnitude < 0.05 then
        if sideOnly then return nil end
        return "Back"
    end

    local forward = toward.Unit
    local facing = CFrame.lookAt(root.Position, root.Position + forward)
    local right = Vector3.new(facing.RightVector.X, 0, facing.RightVector.Z).Unit
    local directions = {}
    if not sideOnly then
        table.insert(directions, {name = "Back", vector = -forward})
    end
    if config.allowSideDashes then
        table.insert(directions, {name = "Left", vector = -right})
        table.insert(directions, {name = "Right", vector = right})
    end
    if #directions == 0 then return nil end

    local tracking = state.getTargetTracking(target)
    local targetVelocity = tracking and tracking.velocity or targetRoot.AssemblyLinearVelocity
    targetVelocity = Vector3.new(targetVelocity.X, 0, targetVelocity.Z)
    local predictedTargetPosition = targetRoot.Position + targetVelocity * 0.14
    local targetLook = Vector3.new(targetRoot.CFrame.LookVector.X, 0, targetRoot.CFrame.LookVector.Z)
    local targetRight = Vector3.new(targetRoot.CFrame.RightVector.X, 0, targetRoot.CFrame.RightVector.Z)
    if targetLook.Magnitude > 0.05 then targetLook = targetLook.Unit end
    if targetRight.Magnitude > 0.05 then targetRight = targetRight.Unit end

    local targetOffset = Vector3.new(root.Position.X - targetRoot.Position.X, 0, root.Position.Z - targetRoot.Position.Z)
    local facingAlignment = targetLook.Magnitude > 0.05 and targetOffset.Magnitude > 0.05
        and targetLook:Dot(targetOffset.Unit) or -1
    local targetFacingUs = facingAlignment >= 0.30
    local now = os.clock()
    local _, scannedAttacking, scannedAttackInfo = scanCombatSignals(target)
    local attackInfo = target == state.target and state.targetAttackInfo or scannedAttackInfo
    local attackAge = attackInfo and now - (tonumber(attackInfo.sampledAt) or tonumber(attackInfo.lastSeen) or now) or math.huge
    local attackFresh = attackInfo and attackAge >= -0.02 and attackAge <= config.attackCueStaleWindow
    local incomingAttack = target == state.target and state.targetAttacking == true or scannedAttacking == true or attackFresh == true
    local timeToImpact = tonumber(attackInfo and attackInfo.timeToImpact)
    if timeToImpact and attackInfo.sampledAt then
        timeToImpact = math.max(0, timeToImpact - math.max(0, now - attackInfo.sampledAt))
    end
    local impactUrgency = timeToImpact and (1 - math.clamp(timeToImpact / 0.42, 0, 1)) or 0.35
    local attackKind = string.upper(tostring(attackInfo and attackInfo.animationKind or "UNKNOWN"))
    local predictedSignature, predictionConfidence, predictedInfo = state.getPredictedOpponentAttack(target)
    local predictedAttack = not incomingAttack and predictedSignature ~= nil and predictionConfidence >= 0.58
    if predictedAttack and predictedInfo then
        attackKind = string.upper(tostring(predictedInfo.animationKind or attackKind))
    end
    local opponentProfileKey = state.getTargetProfileKey(target)
    local opponentProfile = opponentProfileKey and state.opponentProfiles[opponentProfileKey]
    local predictedMovement = tostring(opponentProfile and opponentProfile.predictedMovementState or "UNKNOWN")
    local movementConfidence = tonumber(opponentProfile and opponentProfile.movementPredictionConfidence) or 0
    local movementReversalRate = tonumber(opponentProfile and opponentProfile.movementReversalRate) or 0
    local movementRight = Vector3.new(-forward.Z, 0, forward.X)
    local learnedStrafeDirection
    if predictedMovement == "STRAFE_LEFT" then
        learnedStrafeDirection = -movementRight
    elseif predictedMovement == "STRAFE_RIGHT" then
        learnedStrafeDirection = movementRight
    end
    local learnedStrafeWeight = movementConfidence * (1 - movementReversalRate * 0.55)
    local lateralVelocity = targetRight.Magnitude > 0.05 and targetVelocity:Dot(targetRight) or 0
    local targetMovingSide = lateralVelocity > 0.5 and 1 or lateralVelocity < -0.5 and -1 or 0
    local safeDirections = {}
    local bestScore = -math.huge

    for _, candidate in ipairs(directions) do
        local safePath, clearance = true, config.dodgeTravelDistance
        if candidate.name == "Left" or candidate.name == "Right" then
            safePath, clearance = inspectSideDashPath(root, candidate.vector, target)
        end

        if safePath then
            local destination = root.Position + candidate.vector * config.dodgeTravelDistance
            local nextOffset = Vector3.new(
                destination.X - predictedTargetPosition.X,
                0,
                destination.Z - predictedTargetPosition.Z
            )
            local nextDistance = nextOffset.Magnitude
            local score = math.min(clearance, config.dodgeTravelDistance) / config.dodgeTravelDistance * 0.45
            score += math.clamp((nextDistance - toward.Magnitude) * 0.14, -1.1, 1.1)
            local escapeScore = math.clamp((nextDistance - toward.Magnitude) / math.max(config.dodgeTravelDistance, 1), -1, 1)
            local collisionRisk = 1 - math.clamp(clearance / math.max(config.dodgeTravelDistance, 1), 0, 1)
            local punishOpportunity = targetVelocity.Magnitude > 0.5
                and math.max(0, candidate.vector:Dot(targetVelocity.Unit)) or 0
            score += escapeScore * (incomingAttack and 0.55 or 0.12)
                + punishOpportunity * (incomingAttack and 0.06 or 0.18)
                - collisionRisk * 0.35
            score += math.clamp(tonumber(state.lossLearning.policies.combatPolicy.actionWeights.DASH) or 0, -2, 2) * 0.035

            local nextAlignment = -1
            if targetLook.Magnitude > 0.05 and nextDistance > 0.05 then
                nextAlignment = targetLook:Dot(nextOffset.Unit)
            end

            if targetFacingUs and nextAlignment > -1 then
                local exposureReduction = facingAlignment - nextAlignment
                score += exposureReduction * (incomingAttack and 3.0 + impactUrgency * 1.6 or 1.25)
                if incomingAttack and nextAlignment > 0.62 then
                    score -= (nextAlignment - 0.62) * 2.8
                end
            elseif not targetFacingUs and candidate.name == "Back" then
                score += 0.55
            end

            if candidate.name == "Left" or candidate.name == "Right" then
                score += config.sideDodgePreferenceBonus
                if nextDistance < 4.5 then
                    score -= (4.5 - nextDistance) * 0.75
                end
                if incomingAttack and targetFacingUs then
                    score += 0.55 + impactUrgency * 0.75
                end
                if attackKind == "M1" then
                    score += 0.35
                    if predictedAttack then score += predictionConfidence * 0.32 end
                elseif attackKind == "BARRAGE" then
                    score -= 0.65
                end
                if targetMovingSide ~= 0 and targetRight.Magnitude > 0.05 then
                    local directionAgainstStrafe = -targetRight * targetMovingSide
                    score += candidate.vector:Dot(directionAgainstStrafe) * 0.9
                end
                if learnedStrafeDirection and learnedStrafeWeight >= 0.54 then
                    score += candidate.vector:Dot(-learnedStrafeDirection) * 0.55 * learnedStrafeWeight
                end
                if toward.Magnitude < 4.0 then
                    score -= 0.55
                elseif toward.Magnitude > config.sideDodgePreferredRange then
                    score -= 0.35
                end
            else
                score -= config.sideDodgeBackPenalty
                if not targetFacingUs then score += 0.45 end
                if attackKind == "BARRAGE" or attackKind == "ABILITY" then
                    score += incomingAttack and 0.85 or 0.25
                    if predictedAttack then score += predictionConfidence * 0.22 end
                end
                if toward.Magnitude < 4.5 then score += 0.55 end
            end

            for _, threat in ipairs(state.teamThreats) do
                local predictionTime = tonumber(threat.attackInfo and threat.attackInfo.timeToImpact) or config.dodgePredictionTime
                predictionTime = math.clamp(predictionTime, 0.08, 0.5)
                local predictedPosition = threat.root.Position + threat.velocity * predictionTime
                local separation = (destination - predictedPosition).Magnitude
                if separation < 10 then
                    local danger = (10 - separation) / 10
                    score -= danger * (2.2 + (threat.attacking and 1.2 or 0) + (threat.facing and 0.45 or 0) + (threat.closing and 0.35 or 0))
                end

                local towardDestination = Vector3.new(destination.X - threat.root.Position.X, 0, destination.Z - threat.root.Position.Z)
                local look = Vector3.new(threat.root.CFrame.LookVector.X, 0, threat.root.CFrame.LookVector.Z)
                if towardDestination.Magnitude > 0.05 and look.Magnitude > 0.05 and look.Unit:Dot(towardDestination.Unit) > 0.35 then
                    score -= threat.attacking and 1.1 or 0.35
                end
            end

            local directionStats = opponentProfile and opponentProfile.dodgeDirectionStats
                and opponentProfile.dodgeDirectionStats[candidate.name]
            if directionStats then
                local attempts = tonumber(directionStats.attempts) or 0
                local successes = tonumber(directionStats.successes) or 0
                if attempts >= 2 then
                    local learnedRate = (successes + 1) / (attempts + 2)
                    score += (learnedRate - 0.5) * math.min(attempts / 6, 1) * 1.45
                end
            end

            local recentDodgeDirections = opponentProfile and opponentProfile.recentDodgeDirections or {}
            local recentCount = 0
            for historyIndex = math.max(1, #recentDodgeDirections - 4), #recentDodgeDirections do
                local recentDirection = recentDodgeDirections[historyIndex]
                if type(recentDirection) == "table" and recentDirection.direction == candidate.name then
                    recentCount += 1
                end
            end
            score -= math.min(0.62, recentCount * 0.19)

            safeDirections[#safeDirections + 1] = {name = candidate.name, score = score}
            bestScore = math.max(bestScore, score)
        end
    end

    if #safeDirections == 0 then return nil end
    if #safeDirections == 1 then return safeDirections[1].name end

    table.sort(safeDirections, function(a, b) return a.score > b.score end)
    local choices = {}
    for _, candidate in ipairs(safeDirections) do
        if candidate.score >= bestScore - 1.0 then
            choices[#choices + 1] = candidate
        end
        if #choices >= 3 then break end
    end

    if #choices == 1 then return choices[1].name end

    local totalWeight = 0
    for _, candidate in ipairs(choices) do
        candidate.weight = math.exp((candidate.score - bestScore) / 0.58)
        totalWeight += candidate.weight
    end

    local roll = math.random() * totalWeight
    for _, candidate in ipairs(choices) do
        roll -= candidate.weight
        if roll <= 0 then return candidate.name end
    end

    return choices[1].name
end

local function tryPressureSideDash(target, distance)
    local now = os.clock()
    if not config.allowSideDashes or manualMovementActive() or state.busy or state.dashing
        or state.isComboCommitted(target) or now < state.dashReadyAt or now < state.pressureSideDashReadyAt then
        return false
    end

    if config.comboLabEnabled and state.comboLab.enabled and state.isNPCTarget(target) then
        return false
    end

    if distance < config.pressureSideDashMinRange or distance > config.pressureSideDashMaxRange
        or state.targetBlocking == true or not state.hasLineOfSight(target) then
        return false
    end

    if targetIsStunned(target) then return false end

    local tracking = state.getTargetTracking(target)
    local hasOpening = now <= state.counterOpportunityUntil or state.targetDodging
    local lateralDashOpportunity = tracking
        and tracking.confidence >= 0.42
        and math.abs(tracking.lateralSpeed) >= config.pressureSideDashLateralSpeed

    if not hasOpening and not lateralDashOpportunity then return false end

    local direction = chooseDodgeDirection(target, true)
    if direction ~= "Left" and direction ~= "Right" then return false end

    if sendDash(direction, target, "PRESSURE_SIDE_DASH") then
        state.pressureSideDashReadyAt = now + config.pressureSideDashInterval * math.random(72, 142) / 100
        state.lastDodgeDirection = direction
        state.counterOpportunityUntil = math.max(state.counterOpportunityUntil, now + 0.48)
        state.combatMode = "SIDE DASH PRESSURE"
        state.lastDecision = hasOpening
            and "side-dashing through a confirmed opening to create a combo entry angle"
            or "side-dashing to intercept a confident lateral strafe"
        state.log("PRESSURE SIDE DASH | direction=" .. direction .. " | range=" .. string.format("%.1f", distance))
        return true
    end

    state.pressureSideDashReadyAt = now + math.random(80, 135) / 100
    return false
end

local function tryDashEvasive(target)
    local ragdolled = state.isLocalRagdolled()
    if not ragdolled then return false end

    local now = os.clock()
    if now < state.evasiveReadyAt then
        return false
    end

    local distance = state.distTo(target)
    local targetStats = state.getCharacterCombatStats(target and target.Character)
    local targetPressuring = state.targetAttacking == true
        or targetStats and (targetStats.comboActive or targetStats.holdingM1 or targetStats.damageRecent and targetStats.didDamage)
        or now <= state.recentDamageUntil

    if not state.targetAlive(target) or distance > config.dashEvasiveThreatRange or not targetPressuring then
        return false
    end

    local direction = chooseDodgeDirection(target)
    local directionKey = direction == "Left" and "A" or direction == "Right" and "D" or direction == "Back" and "S" or "W"

    if not sendKey(directionKey, true) then
        state.log("DASH EVASIVE FAILED | directional input unavailable")
        return false
    end

    if not sendKey("Q", true) then
        sendKey(directionKey, false)
        state.log("DASH EVASIVE FAILED | dash input unavailable")
        return false
    end

    state.evasiveReadyAt = now + config.dashEvasiveCooldown
    state.evasiveUsedAt = now
    state.evasiveTarget = target
    state.evasiveReassessUntil = now + 1.25
    state.dashReadyAt = math.max(state.dashReadyAt, now + 0.35)
    state.dashSequence += 1
    local sequence = state.dashSequence
    state.dashing = true
    state.dashIntent = "EVASIVE"
    state.dashTarget = target
    state.dashDirection = direction
    state.dashTrackingUntil = now + config.dashCameraFocusDuration
    state.emergencyDodgeReadyAt = math.max(state.emergencyDodgeReadyAt, now + 0.5)

    local dashInputDuration = config.dashEvasiveInputDuration
    if direction == "Left" or direction == "Right" then
        dashInputDuration = config.sideDashInputDuration
    end

    task.delay(dashInputDuration, function()
        if not state.destroyed and sequence == state.dashSequence then
            sendKey("Q", false)
            sendKey(directionKey, false)
        end
    end)

    task.delay(0.36, function()
        if not state.destroyed and sequence == state.dashSequence then
            state.dashing = false
            state.dashIntent = nil
            state.dashTarget = nil
            state.dashDirection = nil
        end
    end)

    state.lastDodgeDirection = direction
    state.combatMode = "EVASIVE"
    state.lastDecision = "Dash Evasive used against an active ragdoll combo; reassessing for a punish"
    state.log(string.format("DASH EVASIVE | direction=%s | cooldown=%.0fs", direction, config.dashEvasiveCooldown))
    setFeedbackTarget("Dash Evasive", nil)
    return true
end

local function emergencyDodge(target, threatConfidence)
    if config.comboLabEnabled and state.comboLab.enabled and config.comboLabNpcOnly and state.isNPCTarget(target) then
        return false
    end

    if not shouldDodge(target, threatConfidence) then
        return false
    end

    if state.blockHeld then
        sendKey("F", false)
        state.blockHeld = false
        state.blockUntil = 0
        state.lastBlockReleasedAt = os.clock()
        state.lastBlockedAttackKey = state.blockAttackKey or state.lastBlockedAttackKey
        state.blockAttackKey = nil
        finishDefenseAttempt(state.activeDefenseAttempt, nil, "switching from block to dodge")
    end

    if state.busy or state.dashing or state.approaching then
        cancelAutomation()
    end

    local attempt = beginDefenseAttempt("DODGE", target)
    if attempt then
        attempt.sawAttack = state.targetAttacking == true or threatConfidence >= config.emergencyDodgeThreshold
        for _, threat in ipairs(state.teamThreats) do
            if threat.attacking then
                attempt.sawAttack = true
                attempt.attackIdentifier = threat.attackInfo and threat.attackInfo.identifier or attempt.attackIdentifier
                break
            end
        end
    end
    local dodgeDirection = chooseDodgeDirection(target)
    if not sendDash(dodgeDirection, target, "DODGE") then
        finishDefenseAttempt(attempt, nil, "dash input unavailable")
        return false
    end

    state.lastDodgeDirection = dodgeDirection
    attempt.dodgeDirection = dodgeDirection
    state.emergencyDodgeReadyAt = os.clock() + config.dashCooldown
    state.counterOpportunityUntil = math.max(state.counterOpportunityUntil, os.clock() + 0.62)
    state.nextComboAllowedAt = math.max(state.nextComboAllowedAt, os.clock() + 0.12)
    setFeedbackTarget((dodgeDirection == "Left" or dodgeDirection == "Right") and "Side Dash" or "Back Dash", nil)
    state.combatMode = "EVADING"
    state.lastDecision = "evading with " .. dodgeDirection:lower() .. " dash"
    state.log(string.format("DODGE | direction=%s | health=%.0f%% | threat=%.0f%%", dodgeDirection, state.getHumanoid(localPlayer.Character).Health / state.getHumanoid(localPlayer.Character).MaxHealth * 100, threatConfidence * 100))

    task.delay(config.defenseEvaluationWindow, function()
        if state.destroyed or not attempt or attempt.resolved then return end
        local humanoid = state.getHumanoid(localPlayer.Character)
        local currentDistance = state.distTo(target)
        local tookDamage = attempt.tookDamage or humanoid and humanoid.Health < attempt.health - 0.1
        local createdSpace = currentDistance >= attempt.distance + 1.5
        local root = state.getRoot(localPlayer.Character)
        local displaced = root and (root.Position - attempt.position).Magnitude >= 1.5

        if tookDamage then
            finishDefenseAttempt(attempt, false, "health decreased during dodge window")
        elseif attempt.sawAttack and (createdSpace or displaced) then
            finishDefenseAttempt(attempt, true, "incoming attack avoided with directional movement")
        else
            finishDefenseAttempt(attempt, nil, "dodge outcome not confirmed")
        end
    end)

    return true
end

local function startBlockBreaker(target)
    local now = os.clock()
    if not config.autoUseAvailableSkills or state.busy or now < state.blockBreakerReadyAt
        or not state.targetAlive(target) or not state.hasLineOfSight(target) then
        return false
    end

    local characterStyle = state.getLocalCharacterStyle()
    local bypassSlots = animationDetection.blockBypassSlots[characterStyle] or {}
    local preferredSlots = characterStyle == "SAITAMA" and {1, 3, 4}
        or characterStyle == "HUNTER" and {1, 3}
        or characterStyle == "CYBORG" and {2, 3}
        or characterStyle == "SONIC" and {4}
        or {}
    local slotOrder = {}
    local distance = state.distTo(target)
    local hasReadyBypass = false

    for _, slot in ipairs(preferredSlots) do
        if bypassSlots[slot] then
            table.insert(slotOrder, slot)
            local readyAt = tonumber(state.cooldowns[slot]) or math.huge
            if state.isCharacterSkillAllowed(slot, false) and now >= readyAt
                and distance <= state.getSkillMaxRange(slot) + 0.35 then
                hasReadyBypass = true
            end
        end
    end

    if not hasReadyBypass then return false end

    state.busy = true
    state.busySince = os.clock()
    state.comboTarget = target
    state.comboToken += 1

    local token = state.comboToken
    state.blockBreakerReadyAt = now + config.blockBreakerRetry

    task.spawn(function()
        local usedSkill = false

        for _, slot in ipairs(slotOrder) do
            if state.destroyed or token ~= state.comboToken or not state.targetAlive(target) then
                break
            end

            if not state.hasLineOfSight(target) then
                break
            end

            local readyAt = state.cooldowns[slot]
            local skillRange = state.getSkillMaxRange(slot)

            if state.isCharacterSkillAllowed(slot, false) and type(readyAt) == "number"
                and os.clock() >= readyAt and state.distTo(target) <= skillRange then
                local key = ({"One", "Two", "Three", "Four"})[slot]
                state.faceTarget(target)

                local beforeHealth = state.getHealth(target)
                local attackName = "Block breaker S" .. slot
                local attackCheck = beginAttackCheck(target, beforeHealth, attackName, nil, config.skillHitCheckDelay, "SKILL_" .. slot)

                if tapKey(key) then
                    state.cooldowns[slot] = os.clock() + config.skillCooldowns[slot]
                    state.lastAnySkillAt = os.clock()
                    state.skillUseCounts[slot] = (state.skillUseCounts[slot] or 0) + 1
                    setFeedbackTarget(attackName, nil)
                    state.log("BLOCK DETECTED | attempted S" .. slot)
                    usedSkill = true
                    break
                end

                cancelAttackCheck(attackCheck)
            end
        end

        if token == state.comboToken then
            state.busy = false
            state.busySince = nil
            state.comboTarget = nil
            releaseInjected()

            if not usedSkill and state.targetAlive(target) and state.hasLineOfSight(target) then
                if state.guardFlankPhase ~= "ATTACK" and updateGuardFlankRoute(target) then
                    state.log("BLOCK BREAKER | no bypass skill ready; continuing the rear-angle route")
                else
                    state.lastDecision = "at the rear angle; waiting for a bypass skill or a safe M1 opening"
                    state.log("BLOCK BREAKER | no skill currently ready or in range")
                end
            end
        end
    end)

    return true
end

local function tryHeroHunterCounter(target, distance)
    if state.busy or state.isComboCommitted(target) or targetIsStunned(target) then
        return false
    end

    if state.getLocalCharacterStyle() ~= "HUNTER" or state.cooldowns[4] > os.clock()
        or not state.targetAlive(target) or state.targetAttacking ~= true or distance > config.blockRange then
        return false
    end

    local info = state.targetAttackInfo
    if not info or (tonumber(info.confidence) or 0) < config.blockMinimumConfidence then
        return false
    end

    local now = os.clock()
    local cueAt = tonumber(info.eventAt) or tonumber(info.startedAt) or now
    local cueAge = now - cueAt
    local timeToImpact = tonumber(info.timeToImpact)
    local imminent = timeToImpact ~= nil and timeToImpact <= 0.20
        or timeToImpact == nil and cueAge >= -0.02 and cueAge <= 0.10

    if not imminent then return false end

    state.faceTarget(target)
    if not tapKey("Four") then return false end

    state.cooldowns[4] = now + config.skillCooldowns[4]
    state.lastAnySkillAt = now
    state.skillUseCounts[4] = (state.skillUseCounts[4] or 0) + 1
    state.combatMode = "COUNTERING"
    state.lastDecision = "Hero Hunter counter activated on an imminent attack cue"
    state.log("HERO HUNTER COUNTER | activated against imminent " .. tostring(info.animationMoveName or info.identifier or "attack"))
    setFeedbackTarget("Hero Hunter Counter", nil)
    return true
end

local function getAvailableSkill(target, distance)
    if not config.autoUseAvailableSkills or not state.targetAlive(target) or manualMovementActive() then
        return nil
    end

    local now = os.clock()
    local characterStyle = state.getLocalCharacterStyle()
    local bypassSlots = animationDetection.blockBypassSlots[characterStyle] or {}
    local combatState = state.getOpponentCombatState(target, distance)
    local punishWindow = targetIsStunned(target) or combatState == "RECOVERING"
        or combatState == "GUARD_RECOVERY" or combatState == "DOWNED"
        or state.counterOpportunityUntil >= now or state.dashHitComboTarget == target
        or state.preysPerilPunishTarget == target
        or state.evasiveTarget == target and now <= state.evasiveReassessUntil
        or state.isComboCommitted(target)
    if not punishWindow and state.targetBlocking ~= true and state.targetAttacking == true then
        return nil
    end
    if now - state.lastAnySkillAt < config.skillUseInterval
        or now - state.lastSkillAttemptAt < config.skillRetryDelay then
        return nil
    end

    if not state.hasLineOfSight(target) then
        return nil
    end

    local context = state.getLearningContext(target)
    local skillStatsSource = state.playerAttackStats
    if state.isNPCTarget(target) then
        skillStatsSource = state.comboLab.enabled and config.comboLabEnabled and state.labAttackStats or state.npcAttackStats
    end
    local opponentProfileKey = state.getTargetProfileKey(target)
    local opponentProfile = opponentProfileKey and state.opponentProfiles[opponentProfileKey]
    local opponentActionStats = opponentProfile and opponentProfile.actionStats

    local totalAttempts = 0

    for slot = 1, 4 do
        local stats = skillStatsSource["SKILL_" .. slot]
        totalAttempts += tonumber(stats and stats.attempts) or 0
    end

    local candidates = {}
    local bestScore = -math.huge

    for slot = 1, 4 do
        local readyAt = tonumber(state.cooldowns[slot]) or 0
        local maxRange = state.getSkillMaxRange(slot)

        if state.isCharacterSkillAllowed(slot, false) and now >= readyAt and distance <= maxRange + 0.35
            and (state.targetBlocking ~= true or bypassSlots[slot] == true) then
            local stats = skillStatsSource["SKILL_" .. slot]
            local contextStats = stats and stats.contexts and stats.contexts[context]
            local attempts = tonumber(contextStats and contextStats.attempts) or 0
            local hits = tonumber(contextStats and contextStats.hits) or 0
            if attempts == 0 then
                attempts = tonumber(stats and stats.attempts) or 0
                hits = tonumber(stats and stats.hits) or 0
            end
            local hitRate = (hits + 1.5) / (attempts + 3)
            local confidence = attempts / (attempts + 5)
            local opponentStats = opponentActionStats and opponentActionStats["SKILL_" .. slot]
            local opponentContext = opponentStats and opponentStats.contexts and opponentStats.contexts[context]
            local opponentAttempts = tonumber(opponentContext and opponentContext.attempts) or tonumber(opponentStats and opponentStats.attempts) or 0
            local opponentHits = tonumber(opponentContext and opponentContext.hits) or tonumber(opponentStats and opponentStats.hits) or 0
            if opponentAttempts > 0 then
                local personalRate = (opponentHits + 1.5) / (opponentAttempts + 3)
                local personalConfidence = opponentAttempts / (opponentAttempts + 4)
                hitRate = hitRate * (1 - personalConfidence * 0.72) + personalRate * personalConfidence * 0.72
                confidence = math.max(confidence, personalConfidence)
            end
            local exploration = config.skillExploration * math.sqrt(math.log(totalAttempts + 2) / (attempts + opponentAttempts + 1))
            local score = 0.5 + (hitRate - 0.5) * confidence + exploration
            local cooldownCost = math.clamp((tonumber(config.skillCooldowns[slot]) or 15) / 30, 0, 1)

            if combatState == "BLOCKING" then
                score += bypassSlots[slot] and 0.10 or -0.10
            elseif combatState == "RECOVERING" then
                score += 0.075
            elseif combatState == "RETREATING" and (slot == 1 or slot == 3) then
                score += 0.04
            elseif combatState == "NEUTRAL" then
                score -= cooldownCost * 0.035
            elseif combatState == "ATTACKING" then
                score -= cooldownCost * 0.055
            end

            local victimPhysicalState = state.targetState(target)
            if combatState == "STUNNED" or combatState == "DOWNED" then
                score -= 0.16
            end

            if victimPhysicalState ~= "airborne" and (slot == 2 or slot == 4) then
                score += 0.035
            end

            if state.targetBlocking == true and bypassSlots[slot] then
                score += 0.08
            end

            local recentSkillSlots = opponentProfile and opponentProfile.recentSkillSlots or {}
            local recentUseCount = 0
            for index = #recentSkillSlots, math.max(1, #recentSkillSlots - 3), -1 do
                if recentSkillSlots[index] == slot then recentUseCount += 1 end
            end
            score -= recentUseCount * 0.12
            if recentSkillSlots[#recentSkillSlots] == slot then score -= 0.18 end
            if state.lastStandaloneSkillSlot == slot and now - state.lastAnySkillAt < 2.2 then
                score -= 0.06
            end

            score += math.random() * 0.045
            candidates[#candidates + 1] = {slot = slot, score = score}
            bestScore = math.max(bestScore, score)
        end
    end

    if #candidates == 0 then return nil end

    table.sort(candidates, function(a, b) return a.score > b.score end)
    while #candidates > 4 do
        table.remove(candidates)
    end

    local totalWeight = 0
    for _, candidate in ipairs(candidates) do
        candidate.weight = math.exp((candidate.score - bestScore) / 0.14)
        totalWeight += candidate.weight
    end

    local roll = math.random() * totalWeight
    for _, candidate in ipairs(candidates) do
        roll -= candidate.weight
        if roll <= 0 then
            return candidate.slot, candidate.score
        end
    end

    return candidates[1].slot, candidates[1].score
end

local function startAvailableSkill(target, distance)
    if state.busy or state.recording or not state.targetAlive(target) then return false end

    local slot = getAvailableSkill(target, distance)
    if not slot then return false end

    local now = os.clock()
    state.lastSkillAttemptAt = now
    state.busy = true
    state.busySince = os.clock()
    state.comboTarget = target
    state.comboToken += 1

    local token = state.comboToken
    local key = ({"One", "Two", "Three", "Four"})[slot]
    local actionName = "Adaptive Skill " .. slot

    task.spawn(function()
        if comboShouldContinue(token, target) and state.hasLineOfSight(target)
            and state.distTo(target) <= state.getSkillMaxRange(slot) + 0.35 then
            state.faceTarget(target)

            local beforeHealth = state.getHealth(target)
            local attackCheck = beginAttackCheck(target, beforeHealth, actionName, nil, config.skillHitCheckDelay, "SKILL_" .. slot)

            if tapKey(key) then
                state.cooldowns[slot] = os.clock() + config.skillCooldowns[slot]
                state.lastAnySkillAt = os.clock()
                state.lastStandaloneSkillSlot = slot
                state.skillUseCounts[slot] = (state.skillUseCounts[slot] or 0) + 1
                state.nextSkillSlot = slot % 4 + 1
                local opponentProfileKey = state.getTargetProfileKey(target)
                local opponentProfile = opponentProfileKey and state.opponentProfiles[opponentProfileKey]
                if opponentProfile then
                    opponentProfile.recentSkillSlots = type(opponentProfile.recentSkillSlots) == "table" and opponentProfile.recentSkillSlots or {}
                    table.insert(opponentProfile.recentSkillSlots, slot)
                    while #opponentProfile.recentSkillSlots > 6 do
                        table.remove(opponentProfile.recentSkillSlots, 1)
                    end
                end
                setFeedbackTarget(actionName, nil)
                state.lastDecision = "using available skill " .. slot .. " based on range and learned hit rate"
                local statsSource = state.isNPCTarget(target) and (state.comboLab.enabled and config.comboLabEnabled and state.labAttackStats or state.npcAttackStats) or state.playerAttackStats
                local skillStats = statsSource["SKILL_" .. slot]
                state.log(string.format("ADAPTIVE SKILL | slot=%d | distance=%.1f | learnedScore=%.3f | cooldown=%.1fs",
                    slot, state.distTo(target), tonumber(skillStats and state.getMetricRate(skillStats)) or 0.5, config.skillCooldowns[slot]))
            else
                cancelAttackCheck(attackCheck)
                state.log("ADAPTIVE SKILL INPUT FAILED | slot=" .. slot)
            end
        else
            state.log("ADAPTIVE SKILL CANCELLED | target moved out of range or line of sight")
        end

        if token == state.comboToken then
            releaseInjected()
            state.busy = false
            state.busySince = nil
            state.comboTarget = nil
            state.nextComboAllowedAt = os.clock() + 0.10
        end
    end)

    return true
end

local function getTacticalAggression(target, humanoid, distance)
    local aggression = math.clamp(tonumber(config.aggressionLevel) or 0.8, 0.3, 1)
    local personality = config.combatPersonality
    local combatState = state.getOpponentCombatState(target, distance)
    local observedTempo = state.getObservedTempoScale()
    aggression += math.clamp((observedTempo - 1) * 0.45, -0.06, 0.06)
    local emotion = state.combatEmotion
    aggression += ((tonumber(emotion.aggression) or 0.5) - 0.5) * 0.10
        + ((tonumber(emotion.flow) or 0.35) - 0.35) * 0.08
        - ((tonumber(emotion.caution) or 0.5) - 0.5) * 0.12
    if state.currentPolicyAction == "ATTACK" or state.currentPolicyAction == "PUNISH" then
        aggression += 0.025
    elseif state.currentPolicyAction == "DEFEND" then
        aggression -= 0.045
    end

    if personality == "AGGRESSIVE" then
        aggression += 0.14
    elseif personality == "TACTICAL" then
        aggression -= 0.04
    elseif personality == "PUNISHER" then
        aggression -= 0.08
        if combatState == "RECOVERING" or combatState == "DOWNED" then
            aggression += 0.22
        end
    end

    if humanoid and humanoid.MaxHealth > 0 then
        local healthRatio = humanoid.Health / humanoid.MaxHealth
        if healthRatio <= 0.30 then
            aggression -= 0.20
        elseif healthRatio <= 0.50 then
            aggression -= 0.10
        end
        if healthRatio <= config.criticalHealthPercent then
            aggression -= 0.12
        end
    end

    local targetHumanoid = target and state.getHumanoid(target.Character)
    if targetHumanoid and targetHumanoid.MaxHealth > 0
        and targetHumanoid.Health / targetHumanoid.MaxHealth <= config.finishHealthPercent
        and humanoid and humanoid.MaxHealth > 0
        and humanoid.Health / humanoid.MaxHealth >= config.finishMinimumOwnHealth then
        aggression += 0.14
    end

    if os.clock() < state.recentDamageUntil then
        aggression -= 0.08
    end
    if combatState == "RECOVERING" or combatState == "DOWNED" then
        aggression += 0.12
    elseif combatState == "BLOCKING" then
        local readyGuardSkill = false
        for slot = 1, 4 do
            if config.autoUseAvailableSkills and os.clock() >= state.cooldowns[slot] and distance <= state.getSkillMaxRange(slot) then
                readyGuardSkill = true
                break
            end
        end
        aggression += readyGuardSkill and 0.06 or -0.02
    elseif combatState == "ATTACKING" then
        aggression -= 0.06
    elseif combatState == "APPROACHING" then
        aggression += 0.025
    end

    return math.clamp(aggression, 0.25, 1)
end

state.updateCombatPersonality = function(target, humanoid, distance, threatConfidence)
    if config.personalityMode ~= "AUTO" then
        config.combatPersonality = config.personalityMode
        return config.combatPersonality
    end

    local now = os.clock()
    local ownHealthRatio = humanoid and humanoid.MaxHealth > 0 and humanoid.Health / humanoid.MaxHealth or 1
    local targetHumanoid = target and state.getHumanoid(target.Character)
    local targetHealthRatio = targetHumanoid and targetHumanoid.MaxHealth > 0 and targetHumanoid.Health / targetHumanoid.MaxHealth or 1
    local profile = target and state.opponentProfiles[state.getTargetProfileKey(target)]
    local learnedBlocker = (tonumber(profile and profile.blocking) or 0) >= 0.62
    local nextPersonality = "ADAPTIVE"
    local reason = "balanced response"
    local incomingAttack = state.targetAttacking == true
        and threatConfidence >= config.threatBlockThreshold

    if incomingAttack or ownHealthRatio <= 0.32 then
        nextPersonality = "TACTICAL"
        reason = incomingAttack and "incoming attack detected" or "low health preservation"
    elseif state.combatState == "RECOVERING" or state.combatState == "DOWNED"
        or now <= state.counterOpportunityUntil then
        nextPersonality = "PUNISHER"
        reason = "confirmed punish window"
    elseif state.targetBlocking == true or learnedBlocker then
        nextPersonality = "AGGRESSIVE"
        reason = "guard-break opportunity"
    elseif targetHealthRatio <= config.finishHealthPercent and ownHealthRatio >= config.finishMinimumOwnHealth then
        nextPersonality = "AGGRESSIVE"
        reason = "target is in finishing range"
    elseif state.combatState == "RETREATING" or state.combatState == "STRAFING"
        or distance > config.engageDistance + 3 then
        nextPersonality = "ADAPTIVE"
        reason = "tracking and spacing required"
    end

    if nextPersonality == config.combatPersonality then return nextPersonality end
    if now < state.personalitySwitchAt and nextPersonality ~= "TACTICAL" and nextPersonality ~= "PUNISHER" then
        return config.combatPersonality
    end

    config.combatPersonality = nextPersonality
    state.personalitySwitchAt = now + 0.85
    state.personalitySwitchReason = reason
    state.lastUIUpdate = 0
    state.log("AUTO PERSONALITY | " .. nextPersonality .. " | " .. reason)
    return nextPersonality
end

state.updateCombatEmotion = function(event)
    local emotion = state.combatEmotion
    local now = os.clock()
    local elapsed = math.clamp(now - (tonumber(emotion.lastUpdate) or now), 0, 5)
    local decay = 1 - math.exp(-elapsed * 0.22)
    emotion.arousal = (tonumber(emotion.arousal) or 0.28) + (0.28 - (tonumber(emotion.arousal) or 0.28)) * decay
    emotion.confidence = (tonumber(emotion.confidence) or 0.50) + (0.50 - (tonumber(emotion.confidence) or 0.50)) * decay
    emotion.aggression = (tonumber(emotion.aggression) or 0.50) + (0.50 - (tonumber(emotion.aggression) or 0.50)) * decay
    emotion.caution = (tonumber(emotion.caution) or 0.50) + (0.50 - (tonumber(emotion.caution) or 0.50)) * decay
    emotion.frustration = (tonumber(emotion.frustration) or 0) + (0 - (tonumber(emotion.frustration) or 0)) * decay
    emotion.flow = (tonumber(emotion.flow) or 0.35) + (0.35 - (tonumber(emotion.flow) or 0.35)) * decay

    if event == "HIT" then
        emotion.confidence += 0.04
        emotion.aggression += 0.02
        emotion.flow += 0.03
    elseif event == "COMBO_SUCCESS" then
        emotion.confidence += 0.08
        emotion.flow += 0.12
        emotion.frustration -= 0.08
        emotion.caution -= 0.03
    elseif event == "COMBO_DROP" then
        emotion.confidence -= 0.08
        emotion.frustration += 0.14
        emotion.flow -= 0.15
        emotion.caution += 0.06
    elseif event == "PUNISHED" then
        emotion.caution += 0.12
        emotion.aggression -= 0.07
        emotion.frustration += 0.05
        emotion.arousal += 0.08
        emotion.confidence -= 0.04
    elseif event == "BLOCK_SUCCESS" then
        emotion.confidence += 0.03
        emotion.caution -= 0.03
        emotion.flow += 0.05
    elseif event == "BLOCK_FAILED" then
        emotion.caution += 0.08
        emotion.frustration += 0.06
        emotion.arousal += 0.05
    elseif event == "DODGE_SUCCESS" then
        emotion.confidence += 0.04
        emotion.flow += 0.06
        emotion.caution -= 0.02
    elseif event == "DODGE_FAILED" then
        emotion.caution += 0.06
        emotion.frustration += 0.04
    elseif event == "DAMAGE_TAKEN" then
        emotion.arousal += 0.10
        emotion.caution += 0.10
        emotion.confidence -= 0.03
    end

    emotion.arousal = math.clamp(emotion.arousal, 0, 1)
    emotion.confidence = math.clamp(emotion.confidence, 0, 1)
    emotion.aggression = math.clamp(emotion.aggression, 0, 1)
    emotion.caution = math.clamp(emotion.caution, 0, 1)
    emotion.frustration = math.clamp(emotion.frustration, 0, 1)
    emotion.flow = math.clamp(emotion.flow, 0, 1)
    emotion.lastUpdate = now
end

state.getCombatStateVector = function(target, distance, threatConfidence)
    local now = os.clock()
    local humanoid = state.getHumanoid(localPlayer.Character)
    local targetHumanoid = target and state.getHumanoid(target.Character)
    local root = state.getRoot(localPlayer.Character)
    local targetRoot = target and state.getRoot(target.Character)
    local profileKey = target and state.getTargetProfileKey(target)
    local profile = profileKey and state.opponentProfiles[profileKey]
    local combatState = target and state.getOpponentCombatState(target, distance or state.distTo(target)) or "UNAVAILABLE"
    local distanceValue = tonumber(distance) or (target and state.distTo(target)) or config.engageDistance
    local selfHealth = humanoid and humanoid.MaxHealth > 0 and humanoid.Health / humanoid.MaxHealth or 1
    local enemyHealth = targetHumanoid and targetHumanoid.MaxHealth > 0 and targetHumanoid.Health / targetHumanoid.MaxHealth or 1
    local tracking = target and state.getTargetTracking(target)
    local targetVelocity = tracking and tracking.velocity or targetRoot and targetRoot.AssemblyLinearVelocity or Vector3.zero
    local direction = root and targetRoot and Vector3.new(targetRoot.Position.X - root.Position.X, 0, targetRoot.Position.Z - root.Position.Z) or Vector3.zero
    local closing = 0
    if direction.Magnitude > 0.05 then
        closing = math.clamp(-Vector3.new(targetVelocity.X, 0, targetVelocity.Z):Dot(direction.Unit) / 18, -1, 1)
    end

    local predictionConfidence = 0
    if target then
        local _, confidence = state.getPredictedOpponentAttack(target)
        predictionConfidence = math.clamp(tonumber(confidence) or 0, 0, 1)
    end
    local selfVelocity = root and Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z) or Vector3.zero
    local flatTargetVelocity = Vector3.new(targetVelocity.X, 0, targetVelocity.Z)
    local targetFacingUs = 0
    if targetRoot and direction.Magnitude > 0.05 then
        local targetLook = Vector3.new(targetRoot.CFrame.LookVector.X, 0, targetRoot.CFrame.LookVector.Z)
        if targetLook.Magnitude > 0.05 then
            targetFacingUs = targetLook.Unit:Dot(-direction.Unit) >= 0.30 and 1 or 0
        end
    end
    local localCharacter = localPlayer.Character
    local localComboStage = tonumber(localCharacter and localCharacter:GetAttribute("Combo")) or 0
    local targetComboStage = tonumber(target and target.Character and target.Character:GetAttribute("Combo")) or 0
    local lastActionAge = math.clamp((now - (tonumber(state.lastAttackActionAt) or now)) / 3, 0, 1)

    local vulnerable = combatState == "RECOVERING" or combatState == "GUARD_RECOVERY"
        or combatState == "STUNNED" or combatState == "DOWNED" or combatState == "AIRBORNE"
        or now <= state.counterOpportunityUntil
    local skillReady = false
    for slot = 1, 4 do
        if state.isCharacterSkillAllowed(slot, false) and now >= (tonumber(state.cooldowns[slot]) or 0) then
            skillReady = true
            break
        end
    end

    return {
        bias = 1,
        selfHealth = math.clamp(selfHealth, 0, 1),
        enemyLowHealth = 1 - math.clamp(enemyHealth, 0, 1),
        distanceAdvantage = 1 - math.clamp(math.abs(distanceValue - config.attackRange * 0.65) / math.max(config.engageDistance, 1), 0, 1),
        targetVulnerable = vulnerable and 1 or 0,
        incomingThreat = math.max(math.clamp(tonumber(threatConfidence) or state.threatConfidence or 0, 0, 1), state.targetAttacking and 0.72 or 0, predictionConfidence * 0.78),
        enemyAggression = math.clamp(tonumber(profile and profile.attackFrequency) or 0, 0, 1),
        enemyBlocking = math.clamp(tonumber(profile and profile.blocking) or 0, 0, 1),
        enemyDashing = math.clamp(tonumber(profile and profile.dodging) or 0, 0, 1),
        enemyRetreating = math.clamp(tonumber(profile and profile.retreating) or 0, 0, 1),
        closing = closing,
        ownDashReady = now >= (tonumber(state.dashReadyAt) or 0) and 1 or 0,
        ownSkillReady = skillReady and 1 or 0,
        lineOfSight = target and state.hasLineOfSight(target) and 1 or 0,
        targetBlocking = state.targetBlocking and 1 or 0,
        selfSpeed = math.clamp(selfVelocity.Magnitude / 24, 0, 1),
        enemySpeed = math.clamp(flatTargetVelocity.Magnitude / 24, 0, 1),
        targetFacingUs = targetFacingUs,
        targetDodging = state.targetDodging and now <= state.targetDodgeUntil and 1 or 0,
        localComboStage = math.clamp(localComboStage / 4, 0, 1),
        targetComboStage = math.clamp(targetComboStage / 4, 0, 1),
        lastActionAge = lastActionAge,
    }
end

state.estimateCombatValue = function(features)
    local policy = state.lossLearning.policies.combatPolicy
    local weights = policy.valueWeights
    local value = 0
    for name, feature in pairs(features or {}) do
        value += (tonumber(weights[name]) or 0) * (tonumber(feature) or 0)
    end
    return math.clamp(value, -1, 1)
end

state.updateCombatPolicy = function(action, reward, previousFeatures, nextFeatures)
    local policy = state.lossLearning.policies.combatPolicy
    local actions = policy.actionWeights
    local valueWeights = policy.valueWeights
    local features = type(previousFeatures) == "table" and previousFeatures or nextFeatures or {bias = 1}
    local nextState = type(nextFeatures) == "table" and nextFeatures or features
    local previousValue = state.estimateCombatValue(features)
    local nextValue = state.estimateCombatValue(nextState)
    local scaledReward = math.clamp((tonumber(reward) or 0) / 25, -1.2, 2)
    local advantage = math.clamp(scaledReward + 0.86 * nextValue - previousValue, -1.5, 1.5)

    for name, feature in pairs(features) do
        valueWeights[name] = math.clamp((tonumber(valueWeights[name]) or 0) + 0.018 * advantage * (tonumber(feature) or 0), -2, 2)
    end

    action = actions[action] ~= nil and action or "ATTACK"
    actions[action] = math.clamp((tonumber(actions[action]) or 0) + 0.045 * advantage, -2, 2)
    policy.actionCounts[action] = (tonumber(policy.actionCounts[action]) or 0) + 1
    policy.samples = (tonumber(policy.samples) or 0) + 1

    if scaledReward >= 0.55 then
        state.updateCombatEmotion(action == "DEFEND" and "BLOCK_SUCCESS" or "COMBO_SUCCESS")
    elseif scaledReward <= -0.35 then
        state.updateCombatEmotion("COMBO_DROP")
    end
    scheduleFeedbackSave()
end

local function requestOllamaDecision(target, distance, threatConfidence, features, ruleAction)
    if not config.ollamaEnabled or state.ollamaBusy or not target or not state.targetAlive(target) then
        return
    end

    local now = os.clock()
    if now - state.ollamaLastRequestAt < config.ollamaUpdateInterval then return end

    local requestFunction, requestName = getRequestFunction()
    if not requestFunction then
        state.ollamaStatus = "NO HTTP"
        state.ollamaLastError = "Executor does not expose request/http_request"
        state.ollamaLastRequestAt = now
        if not state.ollamaWarned then
            state.ollamaWarned = true
            state.log("OLLAMA UNAVAILABLE | executor does not expose an HTTP request function")
        end
        return
    end

    local profileKey = state.getTargetProfileKey(target)
    local profile = profileKey and state.opponentProfiles[profileKey]
    local targetHumanoid = state.getHumanoid(target.Character)
    local localHumanoid = state.getHumanoid(localPlayer.Character)
    local readySkills = {}

    for slot = 1, 4 do
        if state.isCharacterSkillAllowed(slot, false) and now >= (tonumber(state.cooldowns[slot]) or 0) then
            table.insert(readySkills, slot)
        end
    end

    local featureSnapshot = {}
    for name, value in pairs(features or {}) do
        if type(value) == "number" then
            featureSnapshot[name] = math.floor(value * 1000 + 0.5) / 1000
        end
    end

    local snapshot = {
        targetType = state.getTargetType(target),
        distance = math.floor((tonumber(distance) or 0) * 10 + 0.5) / 10,
        selfHealth = localHumanoid and localHumanoid.MaxHealth > 0
            and math.floor(localHumanoid.Health / localHumanoid.MaxHealth * 100 + 0.5) or 100,
        targetHealth = targetHumanoid and targetHumanoid.MaxHealth > 0
            and math.floor(targetHumanoid.Health / targetHumanoid.MaxHealth * 100 + 0.5) or 100,
        targetState = tostring(state.combatState or "UNKNOWN"),
        targetAttacking = state.targetAttacking == true,
        targetBlocking = state.targetBlocking == true,
        targetDodging = state.targetDodging == true,
        incomingThreat = math.floor((tonumber(threatConfidence) or 0) * 100 + 0.5),
        threatReason = tostring(state.threatReason or "none"):sub(1, 100),
        opponentStrategy = tostring(state.opponentStrategy or "UNKNOWN"),
        opponentAttackFrequency = tonumber(profile and profile.attackFrequency) or 0,
        opponentBlocking = tonumber(profile and profile.blocking) or 0,
        opponentRetreating = tonumber(profile and profile.retreating) or 0,
        dashReady = now >= state.dashReadyAt,
        availableSkills = readySkills,
        counterOpportunity = now <= state.counterOpportunityUntil,
        ruleSuggestion = tostring(ruleAction or "ATTACK"),
        features = featureSnapshot,
    }

    state.ollamaLastRequestAt = now

    local encodeSuccess, requestBody = pcall(function()
        return HttpService:JSONEncode({
            model = config.ollamaModel,
            stream = false,
            format = {
                type = "object",
                properties = {
                    action = {
                        type = "string",
                        enum = {"ATTACK", "PUNISH", "DEFEND", "DASH", "REPOSITION"},
                    },
                    reason = {type = "string"},
                },
                required = {"action", "reason"},
                additionalProperties = false,
            },
            keep_alive = "5m",
            options = {
                temperature = 0.1,
                num_predict = 48,
                num_ctx = 2048,
            },
            messages = {
                {
                    role = "system",
                    content = "You are the tactical decision model for a real-time Roblox fighting-game AI. Choose exactly one action from ATTACK, PUNISH, DEFEND, DASH, REPOSITION. PUNISH when the opponent is recovering, stunned, vulnerable, or a counter opportunity is open. DEFEND only when an incoming attack is credible. DASH when a dash is ready and either evasion or closing distance is valuable. REPOSITION when spacing, facing, or opponent movement makes a new angle valuable. Otherwise choose ATTACK. Consider health, distance, opponent state, threat, cooldowns, and learned behavior. Do not invent abilities. Return only the required JSON object with a very short reason. The game script enforces safety checks and executes the action.",
                },
                {
                    role = "user",
                    content = HttpService:JSONEncode(snapshot),
                },
            },
        })
    end)

    if not encodeSuccess then
        state.ollamaStatus = "ERROR"
        state.ollamaLastError = "Request JSON encoding failed: " .. tostring(requestBody)
        state.ollamaFailures += 1
        return
    end

    state.ollamaBusy = true
    state.ollamaStatus = "THINKING"
    state.ollamaTransport = requestName
    state.ollamaLastRequestAt = now
    state.ollamaRequestId += 1
    state.ollamaRequests += 1

    local requestId = state.ollamaRequestId
    local targetId = state.getTargetId(target)

    task.spawn(function()
        local callSuccess, response = pcall(requestFunction, {
            Url = config.ollamaUrl,
            Method = "POST",
            Headers = {
                ["Content-Type"] = "application/json",
            },
            Body = requestBody,
        })

        if state.destroyed or requestId ~= state.ollamaRequestId then return end
        state.ollamaBusy = false

        if not callSuccess or type(response) ~= "table" then
            state.ollamaStatus = "ERROR"
            state.ollamaLastError = tostring(response or "Ollama request failed")
            state.ollamaFailures += 1
            return
        end

        local statusCode = tonumber(response.StatusCode or response.Status or response.status_code)
        local responseBody = tostring(response.Body or response.body or "")
        if response.Success == false or statusCode and (statusCode < 200 or statusCode >= 300) then
            state.ollamaStatus = "ERROR"
            state.ollamaLastError = "Ollama HTTP " .. tostring(statusCode or "error") .. ": " .. responseBody:sub(1, 180)
            state.ollamaFailures += 1
            return
        end

        if not statusCode and response.Success ~= true then
            state.ollamaStatus = "ERROR"
            state.ollamaLastError = "Executor did not provide an HTTP success status"
            state.ollamaFailures += 1
            return
        end

        local decodeSuccess, decoded = pcall(function()
            return HttpService:JSONDecode(responseBody)
        end)
        if not decodeSuccess or type(decoded) ~= "table" or type(decoded.message) ~= "table"
            or type(decoded.message.content) ~= "string" then
            state.ollamaStatus = "ERROR"
            state.ollamaLastError = "Ollama returned an unreadable chat response"
            state.ollamaFailures += 1
            return
        end

        local parseSuccess, decision = pcall(function()
            return HttpService:JSONDecode(decoded.message.content)
        end)
        if not parseSuccess or type(decision) ~= "table" then
            state.ollamaStatus = "ERROR"
            state.ollamaLastError = "Ollama response did not contain valid decision JSON"
            state.ollamaFailures += 1
            return
        end

        local action = string.upper(tostring(decision.action or "")):gsub("[^A-Z_]", "")
        local allowedActions = {
            ATTACK = true,
            PUNISH = true,
            DEFEND = true,
            DASH = true,
            REPOSITION = true,
        }
        if not allowedActions[action] then
            state.ollamaStatus = "ERROR"
            state.ollamaLastError = "Ollama returned an unsupported action"
            state.ollamaFailures += 1
            return
        end

        local reason = tostring(decision.reason or "model decision"):gsub("[%c]", " ")
        reason = reason:match("^%s*(.-)%s*$") or "model decision"
        if #reason > 100 then reason = reason:sub(1, 100) end

        state.ollamaAction = action
        state.ollamaReason = reason
        state.ollamaTargetId = targetId
        state.ollamaDecisionExpiresAt = os.clock() + config.ollamaDecisionLifetime
        state.ollamaLastResponseAt = os.clock()
        state.ollamaLastError = ""
        state.ollamaStatus = "ONLINE"
        state.lastUIUpdate = 0
    end)
end

state.evaluateCombatPolicy = function(target, distance, threatConfidence)
    state.updateCombatEmotion()
    local features = state.getCombatStateVector(target, distance, threatConfidence)
    local policy = state.lossLearning.policies.combatPolicy
    local weights = policy.actionWeights
    local emotion = state.combatEmotion
    local scores = {
        ATTACK = 0.12 + features.targetVulnerable * 0.46 + features.distanceAdvantage * 0.18
            + features.enemyLowHealth * 0.08 + features.closing * 0.06 - features.incomingThreat * 0.42
            - features.enemyBlocking * 0.14 - features.targetDodging * 0.10
            + (emotion.aggression - 0.5) * 0.18 + (emotion.flow - 0.35) * 0.10,
        PUNISH = 0.08 + features.targetVulnerable * 0.62 + features.enemyAggression * 0.10
            + features.targetFacingUs * 0.03 + (emotion.confidence - 0.5) * 0.10,
        DEFEND = -0.08 + features.incomingThreat * 0.68 + features.enemyAggression * 0.14
            + (1 - features.selfHealth) * 0.24 + emotion.caution * 0.12 + emotion.arousal * 0.06,
        DASH = -0.18 + features.incomingThreat * 0.42 + (1 - features.selfHealth) * 0.16
            + (1 - features.ownDashReady) * -0.22 + features.enemyDashing * 0.08,
        REPOSITION = 0.05 + (1 - features.distanceAdvantage) * 0.28 + features.enemyDashing * 0.12
            + features.enemyRetreating * 0.12 - features.incomingThreat * 0.08,
    }

    scores.PUNISH += os.clock() <= state.counterOpportunityUntil and 0.18 or 0
    for name, score in pairs(scores) do
        scores[name] = score + (tonumber(weights[name]) or 0)
    end

    local maximum = -math.huge
    for _, score in pairs(scores) do
        if score > maximum then maximum = score end
    end

    local probabilities = {}
    local total = 0
    for name, score in pairs(scores) do
        local probability = math.exp(math.clamp((score - maximum) / 0.62, -8, 0))
        probabilities[name] = probability
        total += probability
    end
    local selected
    local selectedProbability = -1
    for name, probability in pairs(probabilities) do
        probability /= math.max(total, 0.0001)
        probabilities[name] = probability
        if probability > selectedProbability then
            selected = name
            selectedProbability = probability
        end
    end

    local ruleAction = selected or "ATTACK"
    requestOllamaDecision(target, distance, threatConfidence, features, ruleAction)

    local ollamaActive = config.ollamaEnabled
        and state.ollamaAction ~= nil
        and os.clock() <= state.ollamaDecisionExpiresAt
        and state.ollamaTargetId == state.getTargetId(target)
    if ollamaActive then
        selected = state.ollamaAction
        selectedProbability = math.max(selectedProbability, 0.95)
    end

    state.currentPolicyAction = selected or "ATTACK"
    state.currentPolicyScores = probabilities
    state.currentPolicyFeatures = features
    if ollamaActive then
        state.currentPolicyReason = string.format("OLLAMA %s | %s", state.currentPolicyAction, state.ollamaReason)
    else
        state.currentPolicyReason = string.format("%s policy %.0f%% | threat %.0f%% | target=%s",
            state.currentPolicyAction, selectedProbability * 100, features.incomingThreat * 100,
            tostring(state.opponentStrategy or "unknown"))
    end
    return state.currentPolicyAction, probabilities, features
end

local function tryBaitOpponent(target, distance, playerMoving)
    local now = os.clock()
    if not config.baitingEnabled or playerMoving or state.busy or state.dashing
        or now < state.baitReadyAt or now < state.dashReadyAt
        or state.targetAttacking == true or state.targetBlocking == true
        or now <= state.counterOpportunityUntil then
        return false
    end

    local profile = state.opponentProfiles[state.getTargetProfileKey(target)]
    local attackFrequency = tonumber(profile and profile.attackFrequency) or 0
    local repeatRate = tonumber(profile and profile.repeatAttackRate) or 0
    local strafing = tonumber(profile and profile.strafing) or 0
    local retreating = tonumber(profile and profile.retreating) or 0
    local dodging = tonumber(profile and profile.dodging) or 0
    local baitThreshold = config.baitMinimumAttackFrequency
    if config.combatPersonality == "TACTICAL" or config.combatPersonality == "PUNISHER" then
        baitThreshold -= 0.05
    elseif config.combatPersonality == "AGGRESSIVE" then
        baitThreshold += 0.08
    end
    local dodgeHeavy = dodging >= 0.38
    if attackFrequency < baitThreshold and repeatRate < 0.58 and not dodgeHeavy then return false end
    if distance < 4.2 or distance > config.baitRange or not state.hasLineOfSight(target) then return false end

    local baitStyle = "FEINT"
    local dashed = false
    if config.allowSideDashes and not dodgeHeavy and (strafing >= 0.38 or attackFrequency >= 0.72) then
        local direction = chooseDodgeDirection(target, true)
        if direction == "Left" or direction == "Right" then
            dashed = sendDash(direction, target, "BAIT")
            if dashed then
                baitStyle = "SIDE ANGLE"
                state.lastDodgeDirection = direction
            end
        end
    end

    if not dashed and attackFrequency >= 0.58 and retreating < 0.42 and math.random() < 0.46 then
        dashed = sendDash("Back", target, "BAIT")
        if dashed then baitStyle = "BACKSTEP" end
    end

    state.baitReadyAt = now + math.random(15, 31) / 10
    state.baitingUntil = now + math.random(30, 58) / 100
    state.combatMode = "BAITING"
    state.lastDecision = baitStyle == "FEINT"
        and "breaking the approach rhythm with a short footwork feint"
        or baitStyle == "SIDE ANGLE"
        and "showing a side angle to draw a committed attack"
        or "backstepping to invite an approach, then punish the recovery"
    return true
end

state.readUltimateValue = function(value)
    if type(value) == "boolean" then
        return value and 100 or nil
    end

    local numeric = tonumber(value)
    if numeric then
        if numeric <= 1 then numeric *= 100 end
        return math.clamp(numeric, 0, 100)
    end

    if type(value) == "string" then
        local text = value:gsub(",", ".")
        local parsed = tonumber(text:match("[%d%.]+"))
        if parsed then
            if not text:find("%%") and parsed <= 1 then parsed *= 100 end
            return math.clamp(parsed, 0, 100)
        end
    end

    return nil
end

state.getUltimateCharge = function()
    local now = os.clock()
    if now - state.ultimateScanAt < config.ultimateScanInterval then
        return state.ultimateCharge
    end
    state.ultimateScanAt = now

    for _, name in ipairs({"UltimateReady", "AwakeningReady", "UltReady", "UltimateFull", "AwakeningFull", "UltFull"}) do
        if state.getLocalAttribute(name) == true then
            state.ultimateCharge = 100
            return state.ultimateCharge
        end
    end

    for _, name in ipairs({"Ultimate", "UltimateMeter", "UltimateCharge", "Ult", "UltMeter", "UltCharge", "Awakening", "AwakeningMeter"}) do
        local charge = state.readUltimateValue(state.getLocalAttribute(name))
        if charge ~= nil then
            state.ultimateCharge = charge
            return charge
        end
    end

    local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
    if playerGui then
        local descendants = playerGui:GetDescendants()
        for _, object in ipairs(descendants) do
            local ancestor = object
            local related = false
            for _ = 1, 4 do
                if not ancestor then break end
                local name = ancestor.Name:lower()
                if name:find("ultimate", 1, true) or name:find("awakening", 1, true) or name:find("ult", 1, true) then
                    related = true
                    break
                end
                ancestor = ancestor.Parent
            end

            if related then
                if object:IsA("BoolValue") and object.Value then
                    state.ultimateCharge = 100
                    return 100
                elseif object:IsA("NumberValue") or object:IsA("IntValue") or object:IsA("StringValue") then
                    local charge = state.readUltimateValue(object.Value)
                    if charge ~= nil then
                        state.ultimateCharge = charge
                        return charge
                    end
                elseif object:IsA("TextLabel") then
                    local charge = state.readUltimateValue(object.Text)
                    if charge ~= nil then
                        state.ultimateCharge = charge
                        return charge
                    end
                elseif object:IsA("GuiObject") and (object.Name:lower():find("fill", 1, true) or object.Name:lower():find("progress", 1, true)) then
                    local parentWidth = object.Parent and object.Parent.AbsoluteSize.X or 0
                    if parentWidth > 0 then
                        local charge = math.clamp(object.AbsoluteSize.X / parentWidth * 100, 0, 100)
                        state.ultimateCharge = charge
                        return charge
                    end
                end
            end
        end
    end

    state.ultimateCharge = nil
    return nil
end

state.tryUseUltimate = function(target)
    if not config.autoUltimate or state.recording or not state.targetAlive(target) then
        return false
    end

    local now = os.clock()
    if now - state.ultimateLastUsedAt < config.ultimateRetryDelay then
        return false
    end

    local charge = state.getUltimateCharge()
    if not charge or charge < config.ultimateMinimumCharge then
        return false
    end

    local distance = state.distTo(target)
    if distance > config.ultimateRange or not state.hasLineOfSight(target) then
        return false
    end

    if state.blockHeld then
        releaseAutoBlock("using ultimate")
    end
    if state.busy or state.dashing then
        cancelAutomation()
    end

    state.faceTarget(target)
    if not tapKey(config.ultimateKey) then
        state.log("ULTIMATE INPUT FAILED | key=" .. config.ultimateKey)
        return false
    end

    state.ultimateLastUsedAt = os.clock()
    state.ultimateMovementPauseUntil = state.ultimateLastUsedAt + config.ultimateMovementSettleTime
    state.ultimateModeActiveUntil = state.ultimateLastUsedAt + config.saitamaUltimateFallbackDuration
    state.ultimateMoveUsedSlots = {}
    state.lastDecision = "ultimate activated at " .. tostring(math.floor(charge)) .. "%"
    setFeedbackTarget("Ultimate", nil)
    state.log("ULTIMATE ACTIVATED | charge=" .. tostring(math.floor(charge)) .. "% | target=" .. target.Name)
    return true
end

local function logStatus(target, distance)
    local humanoid = state.getHumanoid(target.Character)
    local healthText = "unknown"
    local lowHealth = "unknown"

    if humanoid and humanoid.MaxHealth > 0 then
        local percentage = humanoid.Health / humanoid.MaxHealth
        healthText = string.format("%.0f/%.0f (%.0f%%)", humanoid.Health, humanoid.MaxHealth, percentage * 100)
        lowHealth = percentage <= config.lowHealthPercent and "YES" or "NO"
    end

    if state.targetBlocking == true then
        state.blockLabel = "BLOCKING"
    elseif state.targetBlocking == false then
        state.blockLabel = "NOT BLOCKING"
    else
        state.blockLabel = "UNKNOWN"
    end

    local ownHumanoid = state.getHumanoid(localPlayer.Character)
    local ownHealth = ownHumanoid and ownHumanoid.Health or 0
    local root = state.getRoot(localPlayer.Character)
    local speed = root and root.AssemblyLinearVelocity.Magnitude or 0
    local visible = state.hasLineOfSight(target)
    local pathState = state.navigation.computing and "COMPUTING"
        or state.navigation.path and "FOLLOWING"
        or "NONE"
    local tracking = state.getTargetTracking(target)
    local targetMovement = tracking and tracking.movement or "UNKNOWN"
    local targetSpeed = tracking and tracking.horizontalSpeed or 0
    local trackingConfidence = tracking and tracking.confidence or 0

    state.log(string.format(
        "STATUS | target=%s | type=%s | dist=%.1f | visible=%s | path=%s | targetMove=%s | targetSpeed=%.1f | track=%.0f%% | targetHP=%s | lowHP=%s | enemyBlock=%s | enemyAttack=%s | state=%s | myHP=%.0f/%.0f (%.0f%%) | healthMode=%s | mySpeed=%.1f | hit=%s | busy=%s | lock=%s",
        target.Name,
        state.getTargetType(target),
        distance,
        tostring(visible),
        pathState,
        targetMovement,
        targetSpeed,
        trackingConfidence * 100,
        healthText,
        lowHealth,
        state.blockLabel,
        tostring(state.targetAttacking),
        state.targetState(target),
        ownHealth,
        ownHumanoid and ownHumanoid.MaxHealth or 0,
        ownHumanoid and ownHumanoid.MaxHealth > 0 and ownHealth / ownHumanoid.MaxHealth * 100 or 0,
        state.healthMode,
        speed,
        state.lastHitResult,
        tostring(state.busy),
        tostring(state.cameraLock)
    ))

    updateFeedbackUI()
end

state.tryDashHitFollowup = function(target, distance)
    local now = os.clock()

    if state.dashHitPending then
        if state.dashHitTarget == target and state.dashHitCharacter == target.Character then
            local root = state.getRoot(localPlayer.Character)
            local targetRoot = state.getRoot(target.Character)
            if root and targetRoot then
                local relative = targetRoot.Position - root.Position
                local currentDistance = relative.Magnitude
                if currentDistance < state.dashHitClosestDistance then
                    state.dashHitClosestDistance = currentDistance
                    local direction = state.dashHitStartDirection
                    if direction.Magnitude > 0.05 then
                        state.dashHitClosestLateralOffset = relative:Dot(Vector3.new(-direction.Z, 0, direction.X))
                    end
                end
            end
        end

        if state.dashHitTarget ~= target or state.dashHitCharacter ~= target.Character then
            state.dashHitPending = false
            state.dashHitTarget = nil
            state.dashHitCharacter = nil
            state.dashHitStartHealth = nil
            state.dashHitCheckUntil = 0
            state.dashHitClosestDistance = math.huge
            state.dashHitClosestLateralOffset = 0
            state.dashHitStartDirection = Vector3.zero
        elseif now > state.dashHitCheckUntil then
            learnDashAimOutcome(target, false)
            state.dashHitPending = false
            state.dashHitTarget = nil
            state.dashHitCharacter = nil
            state.dashHitStartHealth = nil
            state.dashHitCheckUntil = 0
            state.dashHitClosestDistance = math.huge
            state.dashHitClosestLateralOffset = 0
            state.dashHitStartDirection = Vector3.zero
        elseif now - state.dashHitStartedAt >= 0.20 and not state.dashing and not state.busy
            and not manualMovementActive() and distance <= config.dashHitComboRange then
            local currentHealth = state.getHealth(target)
            local startHealth = tonumber(state.dashHitStartHealth)
            local healthHit = startHealth and currentHealth and startHealth - currentHealth >= config.dashHitMinimumDamage
            local stunHit = targetIsStunned(target)
            local confirmedDashHit = healthHit or stunHit

            if confirmedDashHit then
                learnDashAimOutcome(target, true)
                state.dashHitPending = false
                state.dashHitTarget = nil
                state.dashHitCharacter = nil
                state.dashHitStartHealth = nil
                state.dashHitCheckUntil = 0
                state.dashHitClosestDistance = math.huge
                state.dashHitClosestLateralOffset = 0
                state.dashHitStartDirection = Vector3.zero
                state.dashHitStunCharacter = target.Character
                state.dashHitStunUntil = now + config.dashHitStunGrace
                state.targetStunCacheTarget = target
                state.targetStunCacheAt = now
                state.targetStunCacheValue = true
                state.targetStunCacheReason = "confirmed forward dash hit"
                state.targetBlocking = false
                state.targetAttacking = false
                state.targetAttackInfo = nil
                state.attackCueUntil = 0
                state.log(string.format("DASH HIT CONFIRMED | target=%s | damage=%.1f | stun=%s | starting 3-M1 route", target.Name, healthHit and startHealth - currentHealth or 0, tostring(stunHit)))

                state.dashHitComboTarget = target
                state.dashHitComboUntil = now + config.dashHitComboFollowupWindow + 1.0
                state.nextComboAllowedAt = now
                startBasicAttacks(target, 3, true)
                state.combatMode = "DASH HIT FOLLOW-UP"
                state.lastDecision = "dash hit confirmed; committing to exactly 3 M1s before selecting a combo extension"
                return true
            end
        end
    end

    if state.dashHitComboTarget == target then
        if now > state.dashHitComboUntil or not state.targetAlive(target) then
            state.dashHitComboTarget = nil
            state.dashHitComboUntil = 0
        elseif not state.busy and not state.dashing and not manualMovementActive()
            and distance <= config.maxComboDistance
            and (targetIsStunned(target) or state.lastConfirmedDamageCharacter == target.Character
                and now - (tonumber(state.lastConfirmedDamageAt) or 0) <= config.dashHitComboFollowupWindow) then
            state.nextComboAllowedAt = math.min(state.nextComboAllowedAt, now)
            local combo, index = getNextCombo(target, distance, true, true)
            if not combo then
                combo, index = getNextCombo(target, distance, false, true)
            end
            if not combo then
                combo, index = getNextCombo(target, distance, true)
            end
            if not combo then
                combo, index = getNextCombo(target, distance)
            end
            if combo and startRecordedCombo(combo, target, index) then
                state.dashHitComboTarget = nil
                state.dashHitComboUntil = 0
                state.combatMode = "DASH HIT EXTENSION"
                state.lastDecision = "three M1 dash-hit chain completed; extending with " .. combo.name
                return true
            end

            local labTarget = config.comboLabEnabled and state.comboLab.enabled and config.comboLabNpcOnly and state.isNPCTarget(target)
            if labTarget then
                state.dashHitComboTarget = nil
                state.dashHitComboUntil = 0
                state.combatMode = "LAB WAITING"
                state.lastDecision = "dash-hit three-M1 route completed; waiting for a skill-ready generated Lab extension"
                return true
            end

            if startAvailableSkill(target, distance) then
                state.dashHitComboTarget = nil
                state.dashHitComboUntil = 0
                state.combatMode = "DASH HIT EXTENSION"
                state.lastDecision = "three M1 dash-hit chain completed; using a ready skill extension"
                return true
            elseif now <= state.dashHitComboUntil and not state.targetBlocking then
                state.dashHitComboTarget = nil
                state.dashHitComboUntil = 0
                startBasicAttacks(target, chooseBasicAttackCount(target))
                state.combatMode = "DASH HIT EXTENSION"
                state.lastDecision = "three M1 dash-hit chain completed; adapting the next M1 route"
                return true
            end
        end
    end

    return false
end

state.noteTargetEvasive = function(target, now)
    state.targetEvasiveUsedAt = now or os.clock()
    state.targetEvasiveCharacter = target and target.Character
    state.targetEvasiveName = target and target.Name or "unknown"
    state.log("OPPONENT EVASIVE DETECTED | target=" .. tostring(state.targetEvasiveName))
end

state.hasRecentTargetEvasive = function(target)
    return target ~= nil and state.targetEvasiveCharacter == target.Character
        and os.clock() - (tonumber(state.targetEvasiveUsedAt) or 0) <= config.enemyEvasiveMemory
end

state.getOpponentSpentMoveCount = function(target)
    local key = tostring(target and (target.UserId or target.Name) or "")
    local moves = state.enemyMoveCooldowns[key]
    if not moves then return 0 end

    local now = os.clock()
    local count = 0
    for _, readyAt in pairs(moves) do
        if tonumber(readyAt) and readyAt > now then count += 1 end
    end
    return count
end

state.recordOpponentMoveUse = function(target, attackInfo)
    if not target or not attackInfo or attackInfo.animationKind ~= "ABILITY" and attackInfo.animationKind ~= "BARRAGE" then
        return false
    end

    local slot = tonumber(attackInfo.animationMoveSlot)
    local style = attackInfo.animationStyle
    if not style or style == "SHARED" then
        style = state.getTargetCharacterStyle(target)
    end
    local animationId = tostring(attackInfo.animationId or ""):match("%d+")
    if not slot and style == "SAITAMA" and (animationId == "7807831448" or animationId == "14516273501")
        and recentGameTimestamp(target.Character, "LastSkill", 1.0) then
        slot = 4
    end
    if not slot or not style then return false end

    local key = tostring(target.UserId or target.Name)
    local moves = state.enemyMoveCooldowns[key]
    if not moves then
        moves = {}
        state.enemyMoveCooldowns[key] = moves
    end

    local moveKey = tostring(style) .. "_" .. tostring(slot)
    local now = os.clock()
    local previousAt = tonumber(moves[moveKey .. "_USED_AT"]) or 0
    local phase = tostring(attackInfo.animationMovePhase or "START")
    local activeSpecialMove = state.targetSpecialMoveInfo
    local followsActiveVariant = phase == "START"
        and now - previousAt <= 2
        and activeSpecialMove and activeSpecialMove.target == target
        and activeSpecialMove.style == style and activeSpecialMove.slot == slot
        and activeSpecialMove.response == "SIDE_DASH_THEN_PURSUIT"
    if (phase == "FOLLOWUP" or followsActiveVariant) and now - previousAt <= 2 then
        if activeSpecialMove and activeSpecialMove.target == target
            and activeSpecialMove.style == style and activeSpecialMove.slot == slot then
            activeSpecialMove.activeUntil = math.max(activeSpecialMove.activeUntil, now + 0.55)
            if attackInfo.animationResponse == "SIDE_DASH_THEN_PURSUIT" then
                activeSpecialMove.response = attackInfo.animationResponse
                activeSpecialMove.responseDelay = 0
                activeSpecialMove.responseUsed = activeSpecialMove.sideDashSucceeded == true
            end
            activeSpecialMove.responseAt = math.max(
                activeSpecialMove.activeUntil,
                activeSpecialMove.startedAt + (tonumber(activeSpecialMove.responseDelay) or 0)
            )
            activeSpecialMove.responseDeadline = math.max(
                tonumber(activeSpecialMove.responseDeadline) or 0,
                activeSpecialMove.responseAt + 1.75
            )
        end
        return true
    end

    moves[moveKey] = now + config.enemyMoveMinimumCooldown
    moves[moveKey .. "_USED_AT"] = now

    local remainingAnimation = tonumber(attackInfo.length) and tonumber(attackInfo.length) > 0
        and math.max(0, tonumber(attackInfo.length) - (tonumber(attackInfo.timePosition) or 0))
        or tonumber(attackInfo.timingEnd) and math.max(0, tonumber(attackInfo.timingEnd) - (tonumber(attackInfo.timePosition) or 0))
        or 0.72
    local duration = math.clamp(remainingAnimation / math.max(0.1, tonumber(attackInfo.speed) or 1) + 0.18, 0.45, 2.1)
    duration = math.max(duration, config.specialMoveResponseWindow)
    if attackInfo.animationKind == "BARRAGE" then duration = math.max(duration, 1.8) end
    local responseDelay = math.max(0, tonumber(attackInfo.animationResponseDelay) or 0)

    state.targetSpecialMoveInfo = {
        target = target,
        character = target.Character,
        style = style,
        slot = slot,
        name = attackInfo.animationMoveName or (tostring(style) .. " Move " .. tostring(slot)),
        startedAt = now,
        activeUntil = now + duration,
        responseUsed = false,
        phase = phase,
        response = attackInfo.animationResponse,
        responseDelay = responseDelay,
        localDamageCounterAtStart = state.localDamageCounter,
        responseAt = now + math.max(duration, responseDelay),
        responseDeadline = now + math.max(duration, responseDelay) + 1.75,
    }
    state.log(string.format("OPPONENT MOVE TRACKED | %s | estimated minimum cooldown %.1fs", state.targetSpecialMoveInfo.name, config.enemyMoveMinimumCooldown))
    return true
end

local function startSpecialMovePunish(target, distance, info, pursue)
    if state.busy or state.dashing or manualMovementActive() or not state.targetAlive(target) then
        return false
    end

    if state.blockHeld then
        releaseAutoBlock("special move recovery; starting punish")
    end

    if pursue and distance > 4 and distance <= config.dashMax and state.hasLineOfSight(target) then
        if sendDash("Forward", target, "PURSUIT") then
            state.combatMode = "SPECIAL MOVE PUNISH DASH"
            state.lastDecision = "forward-dashing after " .. tostring(info.name) .. " recovery"
            return true
        end
    end

    if distance <= config.attackRange + 1 and state.hasLineOfSight(target) then
        local combo, index = getNextCombo(target, distance, true)
        if not combo then combo, index = getNextCombo(target, distance) end
        if combo and startRecordedCombo(combo, target, index) then
            state.combatMode = "SPECIAL MOVE PUNISH"
            state.lastDecision = "punishing " .. tostring(info.name) .. " with " .. tostring(combo.name)
            return true
        end

        if config.comboLabEnabled and state.comboLab.enabled and config.comboLabNpcOnly and state.isNPCTarget(target) then
            state.combatMode = "LAB WAITING"
            state.lastDecision = "special move recovery reached; waiting for a skill-ready generated Lab combo"
            return true
        end

        startBasicAttacks(target, chooseBasicAttackCount(target))
        state.combatMode = "SPECIAL MOVE PUNISH"
        state.lastDecision = "punishing " .. tostring(info.name) .. " with an adaptive M1 chain"
        return true
    end

    if pursue and distance <= config.dashMax and state.hasLineOfSight(target) then
        walkToward(target)
        state.combatMode = "PURSUING"
        state.lastDecision = "closing distance after " .. tostring(info.name) .. " recovery"
        return true
    end

    return false
end

state.tryHandleSpecialMove = function(target, distance, humanoid)
    local info = state.targetSpecialMoveInfo
    local now = os.clock()
    if not info or info.target ~= target or info.character ~= target.Character then
        return false
    end

    local response = tostring(info.response or "")
    local sideResponse = response == "SIDE_DASH_THEN_PURSUIT"
        or response == "SIDE_DASH_LAND_PURSUIT"
        or response == "BLOCK_OR_SIDE_DASH_DELAYED_PURSUIT"
    local blockResponse = response == "BLOCK_THEN_PURSUIT"
        or response == "BLOCK_DELAYED_PURSUIT"
        or response == "BLOCK_CLOSE_PUNISH"
        or response == "BLOCK_PUNISH"
        or response == "BLOCK_OR_SIDE_DASH_DELAYED_PURSUIT"

    if response ~= "" then
        local labTarget = config.comboLabEnabled and state.comboLab.enabled
            and config.comboLabNpcOnly and state.isNPCTarget(target)

        if sideResponse and not info.responseUsed then
            if not labTarget then
                local direction = chooseDodgeDirection(target, true)
                if direction then
                    if sendDash(direction, target, "DODGE") then
                        info.responseUsed = true
                        info.sideDashSucceeded = true
                        state.lastDodgeDirection = direction
                        state.combatMode = "EVADING SPECIAL MOVE"
                        state.lastDecision = "side-dashing " .. direction:lower() .. " against " .. tostring(info.name)
                    else
                        info.responseAttemptAt = info.responseAttemptAt or now
                        if now - info.responseAttemptAt >= 0.35 then
                            info.responseUsed = true
                            info.sideDashSkipped = true
                        end
                    end
                else
                    info.responseUsed = true
                    info.sideDashSkipped = true
                    state.lastDecision = "no safe side-dash lane against " .. tostring(info.name) .. "; avoiding a blind dash"
                end
            else
                info.responseUsed = true
                info.sideDashSkipped = true
                state.lastDecision = "Combo Lab suppressing special-move side dash"
            end
        end

        if now <= info.activeUntil then
            if info.sideDashSucceeded then return true end
            if blockResponse then
                autoBlock(target, tonumber(state.threatConfidence) or 0, state.threatReason)
            end
            return true
        end

        if state.blockHeld then
            releaseAutoBlock("special move animation ended; waiting for its punish window")
        end

        local responseAt = tonumber(info.responseAt) or info.activeUntil + (tonumber(info.responseDelay) or 0)
        if now < responseAt then
            state.combatMode = "WAITING FOR PUNISH"
            state.lastDecision = string.format("waiting %.2fs before punishing %s", responseAt - now, tostring(info.name))
            return true
        end

        if response == "BLOCK_CLOSE_PUNISH" then
            local targetState = state.targetState(target)
            local missed = (tonumber(state.localDamageCounter) or 0)
                <= (tonumber(info.localDamageCounterAtStart) or 0)
            if distance > 5.5 and targetState ~= "downed" and targetState ~= "airborne" and not missed then
                state.targetSpecialMoveInfo = nil
                return false
            end
        end

        if response == "SIDE_DASH_LAND_PURSUIT" and state.targetState(target) == "airborne"
            and now < (tonumber(info.responseDeadline) or now + 1.75) then
            state.combatMode = "WAITING FOR LANDING"
            state.lastDecision = "waiting for " .. tostring(info.name) .. " to land before dashing in"
            return true
        end

        local pursue = response ~= "BLOCK_PUNISH"
        if labTarget then
            state.targetSpecialMoveInfo = nil
            state.combatMode = "LAB WAITING"
            state.lastDecision = "special-move response completed; returning to generated Lab combo selection"
            return true
        end

        if startSpecialMovePunish(target, distance, info, pursue) then
            state.targetSpecialMoveInfo = nil
            return true
        end

        if now <= (tonumber(info.responseDeadline) or now + 1.75) then
            return true
        end

        state.targetSpecialMoveInfo = nil
        return false
    end

    if now > info.activeUntil then
        if info.style == "SONIC" and info.slot == 3 and state.sonicDragPunishTarget ~= target then
            state.sonicDragPunishTarget = target
            state.sonicDragPunishAt = now + 0.08
            state.counterOpportunityUntil = math.max(state.counterOpportunityUntil, now + 0.75)
            state.nextComboAllowedAt = math.min(state.nextComboAllowedAt, now)
        end
        state.targetSpecialMoveInfo = nil
        return false
    end

    if info.style == "SONIC" and info.slot == 2 then
        if distance > 2.15 then
            if not state.blockHeld and not info.punishStarted and now - state.lastBlockReleasedAt >= config.blockRearmDelay then
                if sendKey("F", true) then
                    state.blockHeld = true
                    state.blockStartedAt = now
                    state.blockUntil = info.activeUntil
                    state.blockAttackKey = "SONIC_MOVE_2"
                    state.blockM1Target = nil
                    state.activeDefenseAttempt = beginDefenseAttempt("BLOCK", target)
                    info.blockEngaged = true
                    state.combatMode = "DEFENDING"
                    state.lastDecision = "blocking Sonic Move 2 until Sonic closes inside 2.15 studs"
                end
            end
            return true
        end

        if state.blockHeld then
            releaseAutoBlock("Sonic Move 2 entered 2.15-stud punish range")
        end
        if not info.punishStarted and not state.busy and not state.dashing and not manualMovementActive() then
            info.punishStarted = true
            state.nextComboAllowedAt = now
            local combo, index = getNextCombo(target, distance, true)
            if not combo then combo, index = getNextCombo(target, distance) end
            if combo and startRecordedCombo(combo, target, index) then
                state.combatMode = "SONIC MOVE 2 PUNISH"
                state.lastDecision = "released block inside 2.15 studs and punished Sonic Move 2 with " .. combo.name
            elseif config.comboLabEnabled and state.comboLab.enabled and config.comboLabNpcOnly and state.isNPCTarget(target) then
                state.combatMode = "LAB WAITING"
                state.lastDecision = "Sonic Move 2 recovery reached; waiting for a skill-ready generated Lab combo"
            else
                startBasicAttacks(target, chooseBasicAttackCount(target))
                state.combatMode = "SONIC MOVE 2 PUNISH"
                state.lastDecision = "released block inside 2.15 studs and started an adaptive punish"
            end
        end
        return true
    end

    local bypass = animationDetection.blockBypassSlots[info.style] and animationDetection.blockBypassSlots[info.style][info.slot]
    if not bypass then
        if info.style == "SONIC" and info.slot == 3 then
            state.lastDecision = "Sonic Move 3 drag tracked; preparing to punish its recovery"
        end
        return false
    end

    if state.blockHeld then
        releaseAutoBlock("recognized block-bypassing move: " .. tostring(info.name))
    end

    if config.comboLabEnabled and state.comboLab.enabled and config.comboLabNpcOnly and state.isNPCTarget(target) then
        info.responseUsed = true
        state.combatMode = "LAB WAITING"
        state.lastDecision = "Lab mode suppressing the special-move side dash to keep combo testing consistent"
        return true
    end

    if not info.responseUsed and not state.busy and not state.dashing and not manualMovementActive() then
        info.responseUsed = true
        if info.style == "CYBORG" and (info.slot == 2 or info.slot == 3) then
            if humanoid and humanoid.FloorMaterial ~= Enum.Material.Air
                and now - state.lastGenosJumpAt >= config.genosJumpCooldown then
                humanoid.Jump = true
                state.lastGenosJumpAt = now
            end
            if distance > 4 and distance <= config.dashMax and sendDash("Forward", target, "GENOS_RUSH") then
                state.combatMode = "JUMP DASHING"
                state.lastDecision = "jumping and forward-dashing through Genos move " .. tostring(info.slot)
            else
                walkToward(target)
                state.combatMode = "JUMP APPROACH"
                state.lastDecision = "jumping and closing on Genos during move " .. tostring(info.slot)
            end
        else
            local direction = chooseDodgeDirection(target, true)
            if direction and sendDash(direction, target, "DODGE") then
                state.lastDodgeDirection = direction
                state.combatMode = "EVADING BLOCK-BYPASS"
                state.lastDecision = "side-dodging block-bypassing " .. tostring(info.name) .. " through a verified clear lane"
            else
                local root = state.getRoot(localPlayer.Character)
                local targetRoot = state.getRoot(target.Character)
                state.combatMode = "EVADING BLOCK-BYPASS"
                state.lastDecision = "no safe side-dash lane; stepping out of the block-bypass attack line"
                if root and targetRoot and humanoid then
                    local away = Vector3.new(root.Position.X - targetRoot.Position.X, 0, root.Position.Z - targetRoot.Position.Z)
                    if away.Magnitude > 0.05 then
                        humanoid:MoveTo(root.Position + away.Unit * 4)
                    end
                end
            end
        end
    end

    return true
end

state.isSaitamaUltimateActive = function()
    if state.getLocalCharacterStyle() ~= "SAITAMA" then return false end
    if os.clock() <= (tonumber(state.ultimateModeActiveUntil) or 0) then return true end

    local character = localPlayer.Character
    if not character then return false end
    for name, value in pairs(character:GetAttributes()) do
        local normalized = tostring(name):lower():gsub("[^%a]", "")
        if normalized == "ultimateactive" or normalized == "awakeningactive" or normalized == "isawakened" then
            if value == true or tonumber(value) and tonumber(value) > 0 then
                return true
            end
        end
    end

    return false
end

state.handleSaitamaDeathCounterBait = function(target, distance, humanoid, root, now)
    if state.deathCounterResolvedTarget == target and now <= state.deathCounterResolvedUntil then
        state.faceTarget(target)
        if not state.busy and not state.dashing then
            humanoid:Move(Vector3.zero, false)
            humanoid:MoveTo(root.Position)
        end
        state.combatMode = "DEATH COUNTER RESOLVED"
        state.lastDecision = "enemy connected with Death Counter; allowing the counter animation to resolve"
        return true
    end

    local baitTarget = state.deathCounterBaitTarget
    if not baitTarget then return false end

    if baitTarget ~= target or state.deathCounterBaitCharacter ~= target.Character or not state.targetAlive(target) then
        state.deathCounterBaitTarget = nil
        state.deathCounterBaitCharacter = nil
        state.deathCounterBaitUntil = 0
        state.deathCounterBaitStartedAt = 0
        state.deathCounterBaitOwnHealth = nil
        state.deathCounterBaitTargetHealth = nil
        state.log("DEATH COUNTER BAIT CANCELLED | target changed or disappeared")
        return false
    end

    local ownHealth = humanoid.Health
    local ownHealthDropped = state.deathCounterBaitOwnHealth
        and ownHealth < state.deathCounterBaitOwnHealth - 0.1
    local localDamageObserved = (tonumber(state.lastLocalDamageAt) or 0) >= state.deathCounterBaitStartedAt
    local targetHealth = state.getHealth(target)
    local targetHealthDropped = state.deathCounterBaitTargetHealth and targetHealth
        and state.deathCounterBaitTargetHealth - targetHealth >= 0.1
    if ownHealthDropped or localDamageObserved or targetHealthDropped then
        state.deathCounterBaitTarget = nil
        state.deathCounterBaitCharacter = nil
        state.deathCounterBaitUntil = 0
        state.deathCounterBaitStartedAt = 0
        state.deathCounterBaitOwnHealth = nil
        state.deathCounterBaitTargetHealth = nil
        state.deathCounterResolvedTarget = target
        state.deathCounterResolvedUntil = now + config.deathCounterResolvedLock
        if state.blockHeld then releaseAutoBlock("Death Counter waiting period completed") end
        if state.busy or state.dashing then cancelAutomation() end
        state.combatMode = "DEATH COUNTER RESOLVED"
        state.lastDecision = "opponent hit during Death Counter; letting its counter response finish"
        state.log("SAITAMA DEATH COUNTER | incoming hit detected; counter response should resolve")
        return true
    end

    if now > state.deathCounterBaitUntil then
        state.deathCounterBaitTarget = nil
        state.deathCounterBaitCharacter = nil
        state.deathCounterBaitUntil = 0
        state.deathCounterBaitStartedAt = 0
        state.deathCounterBaitOwnHealth = nil
        state.deathCounterBaitTargetHealth = nil
        state.log("SAITAMA DEATH COUNTER | window expired without a detected enemy hit")
        return false
    end

    if state.blockHeld then releaseAutoBlock("holding active Saitama Death Counter") end
    if state.busy or state.dashing then cancelAutomation() end
    stopAutoRun(true)
    releaseInjected()
    state.faceTarget(target)

    if distance > config.deathCounterBaitIdealRange + 1.25 then
        if not state.approaching then walkToward(target) end
    else
        if state.approaching then stopApproaching() end
        humanoid:Move(Vector3.zero, false)
        humanoid:MoveTo(root.Position)
    end

    state.combatMode = "BAITING DEATH COUNTER"
    state.lastDecision = string.format(
        "Death Counter active; holding in strike range for enemy to hit (%.2fs)",
        math.max(0, state.deathCounterBaitUntil - now)
    )
    return true
end

state.trySaitamaUltimateTactic = function(target, distance)
    if not state.isSaitamaUltimateActive() or state.busy or state.dashing or manualMovementActive()
        or not state.targetAlive(target) or not state.hasLineOfSight(target) then
        return false
    end

    local now = os.clock()
    local profile = state.opponentProfiles[state.getTargetProfileKey(target)]
    local attackInfo = state.targetAttackInfo
    local aggressive = state.targetAttacking == true
        or (tonumber(profile and profile.attackFrequency) or 0) >= 0.68 and targetFacingUs(target)
    local attackInfoFresh = not attackInfo
        or now - (tonumber(attackInfo.lastSeen) or 0) <= config.attackCueStaleWindow
    local timeToImpact = attackInfo and tonumber(attackInfo.timeToImpact)
    if timeToImpact and attackInfo.sampledAt then
        timeToImpact = math.max(0, timeToImpact - (now - attackInfo.sampledAt))
    end
    local incomingCounterHit = state.targetAttacking == true and attackInfoFresh
        and distance <= config.deathCounterBaitMaxRange and targetFacingUs(target)
        and (not timeToImpact or timeToImpact <= 0.42)

    if state.hasRecentTargetEvasive(target) then
        local preferredSlot = distance <= 12 and 4 or 2
        local alternateSlot = preferredSlot == 4 and 2 or 4
        local slot = not state.ultimateMoveUsedSlots[preferredSlot] and preferredSlot
            or not state.ultimateMoveUsedSlots[alternateSlot] and alternateSlot
            or nil

        if slot then
            local comboName = slot == 4 and "Ultimate_Evasive_Downslam_Omni" or "Ultimate_Evasive_Downslam_TableFlip"
            local combo = getComboByName(comboName)
            if combo then
                state.nextComboAllowedAt = now
                state.faceTarget(target)
                if startRecordedCombo(combo, target) then
                    state.combatMode = "ULTIMATE EVASIVE PUNISH"
                    state.lastDecision = slot == 4
                        and "opponent evasive spent; downslam route into Omni Directional Punch"
                        or "opponent evasive spent; downslam route into Table Flip"
                    return true
                end
            end
        end
    elseif aggressive and incomingCounterHit and not state.ultimateMoveUsedSlots[1] then
        if state.blockHeld then releaseAutoBlock("activating Saitama Death Counter") end
        if state.busy or state.dashing then cancelAutomation() end
        state.faceTarget(target)
        if tapKey("One") then
            local ownHumanoid = state.getHumanoid(localPlayer.Character)
            state.ultimateMoveUsedSlots[1] = true
            state.deathCounterBaitTarget = target
            state.deathCounterBaitCharacter = target.Character
            state.deathCounterBaitStartedAt = now
            state.deathCounterBaitUntil = now + config.deathCounterBaitDuration
            state.deathCounterBaitOwnHealth = ownHumanoid and ownHumanoid.Health or nil
            state.deathCounterBaitTargetHealth = state.getHealth(target)
            state.deathCounterResolvedTarget = nil
            state.deathCounterResolvedUntil = 0
            stopApproaching()
            stopAutoRun(true)
            releaseInjected()
            state.lastDecision = "Death Counter activated on an incoming attack; holding position so the enemy can hit it"
            state.combatMode = "BAITING DEATH COUNTER"
            state.log("ULTIMATE TACTIC | Death Counter activated against an imminent attack; waiting for opponent contact")
            return true
        end
    elseif aggressive and not state.ultimateMoveUsedSlots[1] then
        state.combatMode = "ULTIMATE COUNTER READY"
        state.lastDecision = "holding Death Counter until the aggressive opponent commits to an attack"
    end

    return false
end

state.tryM1FinisherFollowup = function(target, distance)
    if state.m1FinisherFollowupTarget ~= target or state.m1FinisherFollowupCharacter ~= target.Character then
        return false
    end

    local now = os.clock()
    if now > state.m1FinisherFollowupUntil or not state.targetAlive(target) then
        state.m1FinisherFollowupTarget = nil
        state.m1FinisherFollowupCharacter = nil
        state.m1FinisherFollowupUntil = 0
        state.m1FinisherFollowupDashSent = false
        return false
    end

    if manualMovementActive() then return false end
    if state.busy or state.dashing then return true end

    if distance > config.attackRange and not state.m1FinisherFollowupDashSent
        and distance <= config.dashMax and now >= state.dashReadyAt then
        if sendDash("Forward", target, "M1_FINISHER_CHASE") then
            state.m1FinisherFollowupDashSent = true
            state.combatMode = "FINISHER CHASE"
            state.lastDecision = "fourth M1 stun confirmed; dashing into the 0.65-second combo window"
            return true
        end
    end

    if distance > config.attackRange or not state.hasLineOfSight(target) then
        walkToward(target)
        state.combatMode = "FINISHER CHASE"
        state.lastDecision = "closing distance during confirmed fourth-M1 stun"
        return true
    end

    state.nextComboAllowedAt = now
    local combo, index = getNextCombo(target, distance, true)
    if not combo then combo, index = getNextCombo(target, distance) end
    state.m1FinisherFollowupTarget = nil
    state.m1FinisherFollowupCharacter = nil
    state.m1FinisherFollowupUntil = 0
    state.m1FinisherFollowupDashSent = false

    if combo and startRecordedCombo(combo, target, index) then
        state.combatMode = "FINISHER EXTENSION"
        state.lastDecision = "fourth-M1 stun converted into " .. combo.name
        return true
    end

    local labTarget = config.comboLabEnabled and state.comboLab.enabled and config.comboLabNpcOnly and state.isNPCTarget(target)
    if labTarget then
        state.combatMode = "LAB WAITING"
        state.lastDecision = "fourth-M1 stun ended; waiting for a skill-ready lab extension"
        return true
    end

    if startAvailableSkill(target, distance) then
        state.combatMode = "FINISHER EXTENSION"
        state.lastDecision = "fourth-M1 stun converted into a ready skill"
        return true
    end

    startBasicAttacks(target, chooseBasicAttackCount(target))
    state.combatMode = "FINISHER EXTENSION"
    state.lastDecision = "fourth-M1 stun converted into an adaptive M1 route"
    return true
end

state.tryExploitOpponentOpening = function(target, distance, playerMoving)
    if playerMoving or state.busy or state.dashing or state.recording or state.hardTraining.recording or state.blockHeld
        or os.clock() < state.nextComboAllowedAt or not state.targetAlive(target) then
        return false
    end

    local now = os.clock()
    local combatState = state.getOpponentCombatState(target, distance)
    local vulnerable = targetIsStunned(target)
        or now <= state.counterOpportunityUntil
        or combatState == "RECOVERING"
        or combatState == "GUARD_RECOVERY"
        or combatState == "STUNNED"
        or combatState == "DOWNED"
    if vulnerable then
        state.targetBlocking = false
        state.targetAttacking = false
        state.targetAttackInfo = nil
        state.attackCueUntil = 0
    elseif state.targetBlocking == true or state.targetAttacking == true then
        return false
    end
    if not state.hasLineOfSight(target) then return false end

    if distance > config.attackRange + 1 then
        if vulnerable and distance <= config.maxChaseDistance then
            walkToward(target)
            state.combatMode = "PUNISH PURSUIT"
            state.lastDecision = "moving immediately to exploit a confirmed recovery or stun window"
            return true
        end
        return false
    end

    state.faceTarget(target)
    local combo, index = getNextCombo(target, distance, true)
    if not combo then combo, index = getNextCombo(target, distance) end
    if combo and startRecordedCombo(combo, target, index) then
        state.combatMode = vulnerable and "PUNISHING" or "PRESSURING"
        state.lastDecision = vulnerable and "exploiting a stun or recovery window with " .. combo.name
            or "taking an immediate close-range combo opportunity with " .. combo.name
        return true
    end

    local labTarget = config.comboLabEnabled and state.comboLab.enabled and config.comboLabNpcOnly and state.isNPCTarget(target)
    if labTarget then
        state.lastDecision = "Lab is waiting for a generated combo with a skill that is ready and in range"
        return false
    end

    if startAvailableSkill(target, distance) then
        state.combatMode = "PRESSURING"
        state.lastDecision = "using a ready skill instead of standing idle in range"
        return true
    end

    if now - state.lastBasicAttack > config.basicAttackDelay then
        startBasicAttacks(target, chooseBasicAttackCount(target))
        state.combatMode = "PRESSURING"
        state.lastDecision = "no combo route available; adapting the M1 string to the opponent"
        return true
    end

    return false
end

local function tickAI(target, distance)
    if not state.enabled or state.destroyed or state.recording or state.hardTraining.recording then
        return
    end

    if state.observedPlayback.playing then
        updateFeedbackUI()
        return
    end

    if state.behaviorLearningActive then
        state.combatMode = "OBSERVING"
        state.lastDecision = state.behaviorLearningStatus
        updateFeedbackUI()
        return
    end

    local character = localPlayer.Character
    local humanoid = state.getHumanoid(character)
    local root = state.getRoot(character)

    if not character or not humanoid or not root or humanoid.Health <= 0 then
        stopApproaching()
        releaseInjected()
        stopAutoRun(true)
        state.combatMode = "RESPAWNING"
        state.lastDecision = "waiting for a living character"
        updateFeedbackUI()
        return
    end

    if state.isLocalRagdolled() and not state.localRagdollControlPaused then
        state.localRecoveryPunishPending = true
        state.localRecoveryPunishUntil = os.clock() + 8
        state.localRagdollControlPaused = true
        state.comboToken += 1
        state.busy = false
        state.busySince = nil
        state.comboTarget = nil
        state.dashSequence += 1
        state.dashing = false
        state.dashIntent = nil
        state.dashTarget = nil
        state.dashDirection = nil
        state.dashTrackingUntil = 0
        state.navigation.token += 1
        state.navigation.computing = false
        clearPath()
        state.navigation.forcePath = false
        state.navigation.lastMoveCommand = 0
        state.approaching = false
        state.navigationMode = "NONE"
        stopAutoRun(true)
        releaseInjected()
        restoreCameraLock()
    end

    if not target or not state.targetAlive(target) then
        stopApproaching()
        stopAutoRun(true)
        state.closeAfterMissTarget = nil
        state.closeAfterMissUntil = 0
        state.dashHitPending = false
        state.dashHitTarget = nil
        state.dashHitCharacter = nil
        state.dashHitStartHealth = nil
        restoreCameraLock()
        state.guardFlankTarget = nil
        state.guardFlankPhase = "NONE"
        state.guardFlankMode = "NONE"
        state.dashHitComboTarget = nil
        state.dashHitComboUntil = 0
        state.footworkTargetId = nil
        state.footworkSwitchAt = 0
        state.footworkMode = "NONE"
        state.footworkObservedMovement = "UNKNOWN"
        state.footworkObservedAttack = false
        if state.blockHeld then
            releaseInjected()
            finishDefenseAttempt(state.activeDefenseAttempt, nil, "target disappeared during block")
        end
        state.combatMode = "SEARCHING"
        state.lastDecision = "looking for a target"
        state.threatConfidence = 0
        state.threatReason = "no target"
        updateFeedbackUI()
        return
    end

    local now = os.clock()
    local labTarget = config.comboLabEnabled and state.comboLab.enabled and config.comboLabNpcOnly and state.isNPCTarget(target)

    if state.isLocalRagdolled() then
        if tryDashEvasive(target) then
            updateFeedbackUI()
        else
            state.combatMode = "RAGDOLLED"
            state.lastDecision = os.clock() < state.evasiveReadyAt
                and string.format("ragdolled; Dash Evasive cooldown %.1fs", state.evasiveReadyAt - os.clock())
                or "ragdolled; waiting for a nearby active threat before spending Dash Evasive"
            updateFeedbackUI()
        end
        return
    end

    if state.isLocalRagdollRecovering() then
        state.combatMode = "RECOVERING"
        state.lastDecision = "waiting for ragdoll recovery to finish and the character to become grounded"
        updateFeedbackUI()
        return
    end

    if state.localRagdollControlPaused then
        state.localRagdollControlPaused = false
        humanoid:Move(Vector3.zero, false)
        humanoid:MoveTo(root.Position)
    end

    if state.handleSaitamaDeathCounterBait(target, distance, humanoid, root, now) then
        updateFeedbackUI()
        return
    end

    if state.evasiveTarget and (state.evasiveTarget ~= target or now > state.evasiveReassessUntil) then
        state.evasiveTarget = nil
        state.evasiveReassessUntil = 0
    end

    if state.isNPCTarget(target) then
        ensureComboLabCandidates()
    end

    local movementIntent = state.getMovementIntent()
    local playerMoving = manualMovementActive()

    state.movementIntent = movementIntent

    if state.lastScannedTarget ~= target or now - state.lastCombatScan >= config.threatScanInterval then
        state.lastScannedTarget = target
        state.lastCombatScan = now
        local wasAttacking = state.targetAttacking == true
        local wasDodging = state.targetDodging == true and now <= state.targetDodgeUntil
        local previousAttackInfo = state.targetAttackInfo
        local blocking, attacking, attackInfo, dodging = scanCombatSignals(target)
        state.targetBlocking = blocking
        state.targetAttacking = attacking
        if dodging then
            if not wasDodging then
                state.noteTargetEvasive(target, now)
            end
            state.targetDodging = true
            state.targetDodgeUntil = now + 0.14
        elseif now > state.targetDodgeUntil then
            state.targetDodging = false
        end

        if attacking == true and attackInfo then
            local sameIdentifier = previousAttackInfo
                and previousAttackInfo.identifier == attackInfo.identifier
                and now - (previousAttackInfo.lastSeen or 0) <= config.attackCueStaleWindow
            local animationRestarted = sameIdentifier
                and attackInfo.source == "ANIMATION"
                and math.abs((tonumber(attackInfo.startedAt) or now) - (tonumber(previousAttackInfo.startedAt) or now)) > 0.06
            local sameAttack = sameIdentifier and not animationRestarted

            if sameAttack then
                attackInfo.startedAt = previousAttackInfo.startedAt or attackInfo.startedAt
                attackInfo.eventAt = previousAttackInfo.eventAt or previousAttackInfo.startedAt or now
                attackInfo.eventDriven = previousAttackInfo.eventDriven == true
            else
                attackInfo.eventAt = now
                state.recordOpponentAttack(target, attackInfo, distance)
                state.recordOpponentMoveUse(target, attackInfo)
                recordThreatAnimationSeen(target, attackInfo)
            end

            attackInfo.lastSeen = now
            state.targetAttackInfo = attackInfo
        elseif state.targetAttackInfo and state.targetAttackInfo.eventDriven == true and now <= state.attackCueUntil then
            state.targetAttacking = true
        else
            state.targetAttackInfo = nil
            state.attackCueUntil = 0
        end

        if wasAttacking and state.targetAttacking ~= true then
            state.counterOpportunityUntil = now + config.counterWindow
            state.lastDecision = "opponent recovering; counter opportunity"
        end

        state.lastTargetAttacking = state.targetAttacking == true
    end

    if state.targetAttacking or state.targetDodging then state.noteCombatActivity() end

    if now - state.lastOpponentProfileUpdateAt >= 0.12 then
        state.lastOpponentProfileUpdateAt = now
        state.updateOpponentProfile(target)
    end
    local observedUltimateCharge = state.getUltimateCharge()
    if observedUltimateCharge ~= nil then
        local previousUltimateCharge = tonumber(state.lastUltimateObservedCharge)
        if state.getLocalCharacterStyle() == "SAITAMA" and previousUltimateCharge
            and previousUltimateCharge >= config.ultimateMinimumCharge
            and observedUltimateCharge <= 10 then
            state.ultimateModeActiveUntil = now + config.saitamaUltimateFallbackDuration
            state.ultimateMoveUsedSlots = {}
            state.log("SAITAMA ULTIMATE DETECTED | meter spent; ultimate combat routes enabled")
        end
        state.lastUltimateObservedCharge = observedUltimateCharge
    end
    local victimStunned = targetIsStunned(target)
    if victimStunned then
        state.targetBlocking = false
        state.targetAttacking = false
        state.targetAttackInfo = nil
        state.attackCueUntil = 0
    end
    state.combatState = state.getOpponentCombatState(target, distance)

    if state.localRecoveryPunishPending then
        if now > state.localRecoveryPunishUntil or not state.targetAlive(target) then
            state.localRecoveryPunishPending = false
        elseif state.targetAttacking ~= true and state.targetBlocking ~= true
            and distance <= config.maxComboDistance and state.hasLineOfSight(target) then
            state.counterOpportunityUntil = math.max(state.counterOpportunityUntil, now + 0.9)
            state.nextComboAllowedAt = math.min(state.nextComboAllowedAt, now)
            state.evasiveTarget = target
            state.evasiveReassessUntil = now + 0.75
            state.localRecoveryPunishPending = false
            state.lastDecision = "recovered from ragdoll; immediately taking the punish opportunity"
        end
    end

    local activeAttempt = state.activeComboAttempt
    if activeAttempt and not activeAttempt.closed and activeAttempt.target == target and activeAttempt.attempted > 0 then
        if state.targetBlocking == true then activeAttempt.opponentBlocked = true end
        if state.targetDodging == true and now <= state.targetDodgeUntil then activeAttempt.opponentDodged = true end
        if state.targetAttacking == true and not victimStunned then activeAttempt.opponentRetaliated = true end
        if now - (tonumber(activeAttempt.lastMovementSampleAt) or 0) >= 0.16 then
            local movementState = state.getTargetMovementState(target)
            if movementState ~= "UNKNOWN" then
                activeAttempt.movementStateSamples = type(activeAttempt.movementStateSamples) == "table" and activeAttempt.movementStateSamples or {}
                activeAttempt.movementStateSamples[movementState] = (tonumber(activeAttempt.movementStateSamples[movementState]) or 0) + 1
                activeAttempt.lastMovementSampleAt = now
            end
        end
    end

    if state.counterTarget ~= target or state.counterTargetCharacter ~= target.Character then
        state.counterTarget = target
        state.counterTargetCharacter = target.Character
        state.counterActiveUntil = 0
        state.counterWasActive = false
        state.counterSignalLatched = false
        state.counterSignalPresent = false
        state.counterStartedAt = 0
        state.counterLockUntil = 0
        state.counterReason = "none"
        state.counterType = "NONE"
        state.preysPerilPunishTarget = nil
        state.preysPerilPunishUntil = 0
        state.targetSpecialMoveInfo = nil
        state.sonicDragPunishTarget = nil
        state.sonicDragPunishAt = 0
        state.targetEvasiveUsedAt = 0
        state.targetEvasiveCharacter = nil
        state.targetEvasiveName = nil
        restoreCameraLock()
        state.guardFlankTarget = nil
        state.guardFlankAt = 0
        state.guardFlankSide = 0
        state.guardFlankPhase = "NONE"
        state.guardFlankMode = "NONE"
        state.guardFlankStartedAt = 0
        state.guardFlankMoveAt = 0
        state.guardFlankDashDirection = nil
    end

    if now - state.counterScanAt >= config.counterScanInterval then
        state.counterScanAt = now
        local counterSignal, counterReason = state.targetIsCountering(target)
        state.counterSignalPresent = counterSignal == true

        if state.counterSignalPresent and not state.counterSignalLatched then
            state.counterSignalLatched = true
            state.counterWasActive = true
            state.counterStartedAt = now
            state.counterReason = counterReason
            state.counterType = state.getCounterType(counterReason, target)
            local lockDuration = state.counterType == "PREYS_PERIL"
                and config.preysPerilPunishDelay
                or config.counterMaxDuration
            state.counterLockUntil = now + lockDuration
            if state.counterType == "PREYS_PERIL" then
                state.baitingUntil = 0
                state.preysPerilPunishTarget = target
                state.preysPerilPunishUntil = state.counterLockUntil + config.preysPerilPunishWindow
            end
            state.log("COUNTER WINDOW START | type=" .. state.counterType .. " | " .. tostring(counterReason) .. " | wait=" .. tostring(lockDuration) .. "s")
        elseif not state.counterSignalPresent and state.counterSignalLatched and now >= state.counterLockUntil then
            state.counterSignalLatched = false
            state.counterStartedAt = 0
            state.counterLockUntil = 0
        end
    end

    local counterActive = state.counterSignalLatched and now < state.counterLockUntil
    state.counterActiveUntil = counterActive and state.counterLockUntil or 0

    if state.counterWasActive and not counterActive then
        state.counterWasActive = false
        if not state.counterSignalPresent then
            state.counterSignalLatched = false
            state.counterStartedAt = 0
            state.counterLockUntil = 0
        end
        state.counterOpportunityUntil = now + config.counterWindow
        state.baitingUntil = 0
        if state.counterType == "PREYS_PERIL" then
            state.preysPerilPunishTarget = target
            state.preysPerilPunishUntil = now + config.preysPerilPunishWindow
            state.nextComboAllowedAt = now
            state.lastDecision = "Prey's Peril window elapsed; immediately selecting a combo"
        else
            state.nextComboAllowedAt = now + 0.12
            state.lastDecision = state.counterType == "DEATH_COUNTER"
                and "Death Counter ended; resuming combat"
                or "counter ended; resuming combat"
        end
        if state.counterType == "DEATH_COUNTER" and not playerMoving then
            humanoid:Move(Vector3.zero, false)
            humanoid:MoveTo(root.Position)
        end
        state.combatMode = "RECOVERING"
        state.log("COUNTER WINDOW END | type=" .. tostring(state.counterType) .. " | combat unlocked | target=" .. target.Name)
    end

    if counterActive then
        if state.busy then
            cancelAutomation()
        end
        if state.blockHeld then
            releaseAutoBlock("opponent counter is active")
        end

        if state.approaching then
            stopApproaching()
        end

        if state.counterType == "PREYS_PERIL" then
            if not playerMoving then
                state.maintainCombatFootwork(target, distance, false)
            end
            state.combatMode = "WAITING FOR PREY'S PERIL"
            state.lastDecision = string.format("Prey's Peril detected; combo in %.2fs", math.max(0, state.counterLockUntil - now))
            updateFeedbackUI()
            return
        elseif state.counterType == "DEATH_COUNTER" then
            local targetRoot = state.getRoot(target.Character)
            local away = targetRoot and Vector3.new(root.Position.X - targetRoot.Position.X, 0, root.Position.Z - targetRoot.Position.Z)
            if not playerMoving and away and away.Magnitude > 0.05 then
                if not state.dashing and distance <= config.deathCounterEscapeDashRange
                    and now >= state.counterRetreatAt and now >= state.dashReadyAt
                    and sendDash("Back", target, "DEATH_COUNTER_ESCAPE") then
                    state.counterRetreatAt = now + config.deathCounterRunInterval
                elseif not state.dashing then
                    humanoid:Move(away.Unit, false)
                end
            end
            state.combatMode = "RUNNING FROM DEATH COUNTER"
            state.lastDecision = "Death Counter active; continuously running away"
            updateFeedbackUI()
            return
        end

        if not playerMoving and not state.dashing and now >= state.counterRetreatAt then
            local targetRoot = state.getRoot(target.Character)
            local away = targetRoot and Vector3.new(root.Position.X - targetRoot.Position.X, 0, root.Position.Z - targetRoot.Position.Z)
            if away and away.Magnitude > 0.05 then
                if distance <= 10 and now >= state.dashReadyAt and sendDash("Back", target, "BAIT") then
                    state.lastDecision = "baiting counter with a back dash"
                else
                    humanoid:MoveTo(root.Position + away.Unit * config.counterRetreatDistance)
                    state.lastDecision = "baiting counter; refusing to swing into it"
                end
            end
            state.counterRetreatAt = now + config.counterRetreatInterval
        end

        state.combatMode = "BAITING COUNTER"
        state.lastDecision = "counter detected (" .. state.counterReason .. "); wait for recovery"
        updateFeedbackUI()
        return
    end

    if state.preysPerilPunishTarget == target and not labTarget then
        if now > state.preysPerilPunishUntil then
            state.preysPerilPunishTarget = nil
            state.preysPerilPunishUntil = 0
        elseif not playerMoving and not state.busy and not state.dashing then
            local visible = state.hasLineOfSight(target)
            if state.targetBlocking == true then
                state.preysPerilPunishTarget = nil
                state.preysPerilPunishUntil = 0
            elseif visible and distance <= config.attackRange + 1 then
                state.maintainCombatFootwork(target, distance, true)
                state.faceTarget(target)
                local punishCombo, punishIndex = getNextCombo(target, distance)
                if punishCombo and startRecordedCombo(punishCombo, target, punishIndex) then
                    state.preysPerilPunishTarget = nil
                    state.preysPerilPunishUntil = 0
                    state.combatMode = "PREY'S PERIL PUNISH"
                    state.lastDecision = "Prey's Peril: waited 0.85s, then committed to " .. punishCombo.name
                    updateFeedbackUI()
                    return
                elseif startAvailableSkill(target, distance) then
                    state.preysPerilPunishTarget = nil
                    state.preysPerilPunishUntil = 0
                    state.combatMode = "PREY'S PERIL PUNISH"
                    state.lastDecision = "Prey's Peril: combo route unavailable, using a ready follow-up skill"
                    updateFeedbackUI()
                    return
                elseif now - state.lastBasicAttack > config.basicAttackDelay and now - state.lastComboEnd > 0.08 then
                    state.preysPerilPunishTarget = nil
                    state.preysPerilPunishUntil = 0
                    state.combatMode = "PREY'S PERIL PUNISH"
                    state.lastDecision = "Prey's Peril: no saved route available, committing to four M1s"
                    startBasicAttacks(target, 4)
                    updateFeedbackUI()
                    return
                end
            else
                if distance >= config.dashMin and distance <= config.dashMax and visible and now >= state.dashReadyAt then
                    if startApproachDash(target) then
                        state.combatMode = "PREY'S PERIL PUNISH"
                        state.lastDecision = "closing distance to punish Prey's Peril recovery"
                        updateFeedbackUI()
                        return
                    end
                end
                walkToward(target)
                state.combatMode = "PREY'S PERIL PUNISH"
                state.lastDecision = "closing distance for the Prey's Peril combo"
                updateFeedbackUI()
                return
            end
        end
    end

    if state.tryDashHitFollowup(target, distance) then
        updateFeedbackUI()
        return
    end

    if state.sonicDragPunishTarget == target and now >= state.sonicDragPunishAt then
        state.counterOpportunityUntil = math.max(state.counterOpportunityUntil, now + 0.45)
        state.nextComboAllowedAt = math.min(state.nextComboAllowedAt, now)
        state.sonicDragPunishTarget = nil
    end

    if now - state.lastStrategyUpdate >= config.strategyUpdateInterval then
        state.opponentStrategy, state.opponentStrategyReason = state.chooseOpponentStrategy(target, distance)
        state.lastStrategyUpdate = now
    end

    if state.activeDefenseAttempt and state.targetAttacking == true then
        state.activeDefenseAttempt.sawAttack = true
    end

    local ownHealth = humanoid.Health
    state.localHealthPercent = humanoid.MaxHealth > 0 and ownHealth / humanoid.MaxHealth * 100 or 100
    state.targetHealthPercent = state.getHumanoid(target.Character) and state.getHumanoid(target.Character).MaxHealth > 0
        and state.getHumanoid(target.Character).Health / state.getHumanoid(target.Character).MaxHealth * 100 or 100
    state.healthMode = state.localHealthPercent <= config.criticalHealthPercent * 100 and "CRITICAL"
        or state.localHealthPercent <= config.lowHealthThreatPercent * 100 and "CAUTIOUS"
        or state.targetHealthPercent <= config.finishHealthPercent * 100 and "FINISH"
        or "NORMAL"

    if state.lastOwnHealth and ownHealth < state.lastOwnHealth - 0.1 then
        state.recentDamageUntil = now + 0.7
    end
    state.lastOwnHealth = ownHealth

    if playerMoving and state.dashing then
        sendKey("Q", false)

        for _, name in ipairs({"W", "A", "S", "D"}) do
            if state.injectedKeys[name] then
                sendKey(name, false)
            end
        end

        state.dashing = false
    end

    local threatConfidence, threatReason = evaluateThreat(target, distance)
    local attackInfo = state.targetAttackInfo
    local learnedThreatProfile, learnedThreatRisk = getDamageThreatProfile(attackInfo)
    if learnedThreatProfile and state.targetAttacking == true and distance <= config.damageThreatDodgeRange
        and targetFacingUs(target) and now - (tonumber(attackInfo.lastSeen) or 0) <= config.attackCueStaleWindow then
        threatConfidence = math.max(threatConfidence, config.damageThreatDodgeConfidence)
        threatReason = string.format("learned damaging animation %s (%s); risk %.0f%%; favoring side-dash avoidance",
            tostring(attackInfo.animationMoveName or learnedThreatProfile.moveName or attackInfo.animationId),
            tostring(attackInfo.animationId),
            learnedThreatRisk * 100
        )
    end
    if state.targetAttacking == true and attackInfo and distance <= config.blockRange
        and (targetFacingUs(target) or distance <= config.blockPointBlankRange) then
        local cueAt = tonumber(attackInfo.eventAt) or tonumber(attackInfo.startedAt) or now
        local cueAge = now - cueAt
        local timeToImpact = tonumber(attackInfo.timeToImpact)
        local impactReady = timeToImpact == nil
            and cueAge <= 0.13 and distance <= 8.5
            or timeToImpact ~= nil and timeToImpact <= config.blockLeadMax + config.blockTimingSlack

        if cueAge >= -0.02 and cueAge <= config.blockMaxCueAge and impactReady then
            threatConfidence = math.max(threatConfidence, config.threatBlockThreshold)
            threatReason = "incoming attack near impact; timed block window"
        end
    end

    local opponentProfile = state.opponentProfiles[state.getTargetProfileKey(target)]
    if state.targetAttacking ~= true then
        local targetRoot = state.getRoot(target.Character)
        local myRoot = state.getRoot(localPlayer.Character)
        if targetRoot and myRoot then
            local offset = Vector3.new(myRoot.Position.X - targetRoot.Position.X, 0, myRoot.Position.Z - targetRoot.Position.Z)
            local velocity = targetRoot.AssemblyLinearVelocity
            local horizontalVelocity = Vector3.new(velocity.X, 0, velocity.Z)
            local closingSpeed = offset.Magnitude > 0.05 and horizontalVelocity:Dot(offset.Unit) or 0
            local predictedConfidence = 0.10
            if targetFacingUs(target) then predictedConfidence += 0.24 end
            predictedConfidence += math.clamp(closingSpeed / 24, 0, 0.28)
            predictedConfidence += math.clamp((14 - distance) / 14, 0, 0.18)
            predictedConfidence += math.clamp(horizontalVelocity.Magnitude / 60, 0, 0.08)
            if predictedConfidence > threatConfidence then
                threatConfidence = math.min(predictedConfidence, 0.78)
                threatReason = "predicted approach based on facing, velocity, and closing trajectory"
            end
        end
    end

    if state.teamThreatCount >= config.teamDodgeMinimumCount then
        local teamConfidence = math.clamp(0.48 + state.teamPressure * 0.12, 0, 0.94)
        if teamConfidence > threatConfidence then
            threatConfidence = teamConfidence
            threatReason = string.format("multiple opponents applying pressure (%d nearby threats)", state.teamThreatCount)
        end
    end
    if state.targetAttacking == true and distance <= config.blockRange
        and targetFacingUs(target) and (tonumber(opponentProfile and opponentProfile.attackFrequency) or 0) >= 0.72 then
        threatConfidence = math.clamp(threatConfidence + 0.035, 0, 1)
        threatReason ..= ", learned high attack cadence"
    end
    if state.localHealthPercent <= config.lowHealthThreatPercent * 100
        and state.targetAttacking == true and distance <= config.blockRange then
        threatConfidence = math.max(threatConfidence, state.localHealthPercent <= config.criticalHealthPercent * 100 and 0.94 or 0.82)
        threatReason = "low health; prioritizing defense against the incoming attack"
    end

    state.threatConfidence = threatConfidence
    state.threatReason = threatReason
    state.evaluateCombatPolicy(target, distance, threatConfidence)
    local ollamaDecisionActive = config.ollamaEnabled
        and state.ollamaAction ~= nil
        and now <= state.ollamaDecisionExpiresAt
        and state.ollamaTargetId == state.getTargetId(target)
    if state.currentPolicyAction == "DEFEND" and state.targetAttacking == true and distance <= config.blockRange then
        if ollamaDecisionActive and state.ollamaAction == "DEFEND" then
            threatConfidence = math.max(threatConfidence, config.threatBlockThreshold)
        else
            threatConfidence = math.clamp(threatConfidence + 0.035, 0, 1)
        end
        state.threatConfidence = threatConfidence
    end
    state.updateCombatPersonality(target, humanoid, distance, threatConfidence)

    if not playerMoving and state.tryUseTrashCan(target, distance, false) then
        updateFeedbackUI()
        return
    end

    if now - state.lastStatusLog >= config.statusInterval then
        state.lastStatusLog = now
        logStatus(target, distance)
    end

    if state.trySaitamaUltimateTactic(target, distance) then
        updateFeedbackUI()
        return
    end

    if state.tryHandleSpecialMove(target, distance, humanoid) then
        if not playerMoving and not state.dashing and not state.busy then
            state.maintainCombatFootwork(target, distance, false)
        end
        updateFeedbackUI()
        return
    end

    if state.tryM1FinisherFollowup(target, distance) then
        updateFeedbackUI()
        return
    end

    if state.tryExploitOpponentOpening(target, distance, playerMoving) then
        updateFeedbackUI()
        return
    end

    if tryHeroHunterCounter(target, distance) then
        updateFeedbackUI()
        return
    end

    if emergencyDodge(target, threatConfidence) then
        updateFeedbackUI()
        return
    end

    if autoBlock(target, threatConfidence, threatReason) then
        if not playerMoving and not state.dashing then
            state.maintainCombatFootwork(target, distance, false)
        end
        updateFeedbackUI()
        return
    end

    if ollamaDecisionActive and not playerMoving and not state.busy and not state.dashing
        and now - state.ollamaLastExecutedAt >= config.ollamaActionCooldown then
        if state.ollamaAction == "DASH" and now >= state.dashReadyAt and distance <= config.dashMax then
            local direction
            if state.targetAttacking == true or threatConfidence >= 0.45 then
                direction = chooseDodgeDirection(target)
            elseif distance > config.engageDistance + 1 and state.hasLineOfSight(target) then
                direction = "Forward"
            else
                direction = chooseDodgeDirection(target, true) or chooseDodgeDirection(target)
            end

            if direction and sendDash(direction, target, "OLLAMA") then
                state.ollamaLastExecutedAt = now
                state.lastDodgeDirection = direction
                state.combatMode = "OLLAMA DASH"
                state.lastDecision = "Ollama chose " .. string.lower(state.ollamaAction) .. ": " .. state.ollamaReason
                updateFeedbackUI()
                return
            end
        elseif state.ollamaAction == "REPOSITION" and now >= state.dashReadyAt
            and distance >= 4 and distance <= config.dashMax then
            local direction = chooseDodgeDirection(target, true)
            if direction and sendDash(direction, target, "OLLAMA_REPOSITION") then
                state.ollamaLastExecutedAt = now
                state.lastDodgeDirection = direction
                state.combatMode = "OLLAMA REPOSITION"
                state.lastDecision = "Ollama chose reposition: " .. state.ollamaReason
                updateFeedbackUI()
                return
            end
        end
    end

    if state.localHealthPercent <= config.criticalHealthPercent * 100
        and distance <= config.lowHealthRetreatRange
        and state.targetAttacking ~= true
        and not playerMoving and not state.busy and not state.dashing
        and now >= state.healthRetreatAt then
        if (root.Position - state.getRoot(target.Character).Position).Magnitude > 0.05 then
            state.healthRetreatAt = now + config.lowHealthRetreatCooldown
            if distance <= 7.5 and now >= state.dashReadyAt and sendDash("Back", target, "RETREAT") then
                state.lastDecision = string.format("critical health at %.0f%%; back-dashing to create space", state.localHealthPercent)
            else
                humanoid:MoveTo(root.Position + (root.Position - state.getRoot(target.Character).Position).Unit * config.lowHealthRetreatDistance)
                state.lastDecision = string.format("critical health at %.0f%%; retreating before re-engaging", state.localHealthPercent)
            end
            state.combatMode = "HEALTH RETREAT"
            updateFeedbackUI()
            return
        end
    end

    if state.targetAttacking ~= true then
        releaseManualBlockForOffense("no confirmed incoming attack; resuming movement and offense")
    end

    if tryPressureSideDash(target, distance) then
        updateFeedbackUI()
        return
    end

    local repositionBias = tonumber(state.lossLearning.policies.repositionBias) or 0
    if not labTarget and repositionBias >= 2 and not playerMoving and not state.busy and not state.dashing
        and distance <= 7 and now >= state.dashReadyAt then
        local targetRoot = state.getRoot(target.Character)
        local towardTarget = targetRoot and Vector3.new(targetRoot.Position.X - root.Position.X, 0, targetRoot.Position.Z - root.Position.Z)
        local look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)

        if towardTarget and towardTarget.Magnitude > 0.05 and look.Magnitude > 0.05
            and look.Unit:Dot(towardTarget.Unit) < -0.15 then
            local direction = chooseDodgeDirection(target)
            if direction == "Left" or direction == "Right" then
                if sendDash(direction, target, "REPOSITION") then
                    state.combatMode = "REPOSITIONING"
                    state.lastDecision = "side dashing to correct poor facing position"
                    updateFeedbackUI()
                    return
                end
            end
        end
    end

    if state.activeDefenseAttempt and state.activeDefenseAttempt.action == "DODGE"
        and now - state.activeDefenseAttempt.startedAt < config.defenseEvaluationWindow then
        if not playerMoving and not state.dashing then
            state.maintainCombatFootwork(target, distance, false)
        end
        state.combatMode = "EVADING"
        state.lastDecision = "evaluating dodge result while repositioning for a punish"
        updateFeedbackUI()
        return
    end

    if tryBaitOpponent(target, distance, playerMoving) then
        updateFeedbackUI()
        return
    end

    if state.baitingUntil > now and state.targetAttacking ~= true then
        if not playerMoving then
            state.maintainCombatFootwork(target, distance, false)
        end
        state.combatMode = "BAITING"
        state.lastDecision = "circling at pressure range while waiting for the baited attack"
        updateFeedbackUI()
        return
    end
    state.baitingUntil = 0

    if state.tryUseUltimate(target) then
        state.combatMode = "ULTIMATE"
        updateFeedbackUI()
        return
    end

    if not playerMoving and state.tryUseTrashCan(target, distance, true) then
        updateFeedbackUI()
        return
    end

    if state.closeAfterMissTarget == target then
        if now >= state.closeAfterMissUntil or state.targetBlocking == true then
            state.closeAfterMissTarget = nil
            state.closeAfterMissUntil = 0
        elseif not playerMoving and distance > config.missCloseDistance then
            walkToward(target)
            state.combatMode = "PURSUING"
            state.lastDecision = "closing distance after missed attack"
            updateFeedbackUI()
            return
        else
            state.closeAfterMissTarget = nil
            state.closeAfterMissUntil = 0
        end
    end

    if state.busy or state.dashing then
        if playerMoving and movementIntent == "RETREAT" and config.manualOffensePauseOnRetreat and state.busy then
            cancelAutomation()
            state.combatMode = "RETREATING"
            state.lastDecision = "manual retreat interrupted offense"
            updateFeedbackUI()
            return
        end

        if not state.dashing and not playerMoving and distance > config.attackRange + 0.75 then
            walkToward(target)
            state.combatMode = "PURSUING"
            state.lastDecision = "closing distance while maintaining combo pressure"
        elseif not state.dashing and not playerMoving then
            state.maintainCombatFootwork(target, distance, true)
            state.combatMode = "COMBO FOOTWORK"
            state.lastDecision = "circling inside combo range while continuing the attack sequence"
        elseif playerMoving then
            state.combatMode = movementIntent == "RETREAT" and "RETREATING" or "MANUAL MOVEMENT"
            state.lastDecision = "preserving player movement during combo"
        end

        updateFeedbackUI()
        return
    end

    if playerMoving and movementIntent == "RETREAT" then
        state.combatMode = "RETREATING"
        state.lastDecision = "following manual retreat input"
        updateFeedbackUI()
        return
    end

    local visible = state.hasLineOfSight(target)
    if state.targetBlocking ~= true and state.guardFlankTarget == target and state.guardFlankMode ~= "SURPRISE" then
        restoreCameraLock(target)
        state.guardFlankTarget = nil
        state.guardFlankAt = 0
        state.guardFlankSide = 0
        state.guardFlankPhase = "NONE"
        state.guardFlankMode = "NONE"
        state.guardFlankStartedAt = 0
        state.guardFlankMoveAt = 0
        state.guardFlankDashDirection = nil
    end

    local learnedBlocker = (tonumber(opponentProfile and opponentProfile.blocking) or 0) >= 0.72
    local predictedMovementState, predictedMovementConfidence, predictedMovementSamples = state.getPredictedOpponentMovement(target)
    local predictedAttackSignature, predictedAttackConfidence, _, predictedAttackSamples = state.getPredictedOpponentAttack(target)
    local movementPatternReady = (tonumber(opponentProfile and opponentProfile.movementSamples) or 0) >= 18
        and predictedMovementSamples >= 2.4 and predictedMovementConfidence >= 0.58
    local attackPatternReady = predictedAttackSignature ~= nil and predictedAttackSamples >= 3
        and predictedAttackConfidence >= 0.62
    local surpriseRouteActive = state.guardFlankTarget == target and state.guardFlankMode == "SURPRISE"
        and state.guardFlankPhase ~= "NONE"
    local surpriseFlankReady = not labTarget and not victimStunned and not playerMoving and not state.busy and not state.dashing
        and state.targetBlocking ~= true and state.targetAttacking ~= true and not state.isBehindGuard(target)
        and getOpponentFacingState(target) == "SIDE_ON"
        and distance >= 5 and distance <= math.min(config.guardFlankMaximumRange, 13)
        and (movementPatternReady or attackPatternReady)
        and now - (tonumber(opponentProfile and opponentProfile.lastSurpriseFlankAt) or 0) >= config.surpriseFlankCooldown

    if surpriseFlankReady or surpriseRouteActive then
        if distance > config.guardFlankMaximumRange or not visible then
            if surpriseRouteActive then
                restoreCameraLock(target)
                state.guardFlankTarget = nil
                state.guardFlankPhase = "NONE"
                state.guardFlankMode = "NONE"
            end
        elseif state.guardFlankPhase ~= "ATTACK" and updateGuardFlankRoute(target, "SURPRISE") then
            state.lastDodgeDirection = state.guardFlankDashDirection or state.lastDodgeDirection
            updateFeedbackUI()
            return
        elseif state.guardFlankPhase == "ATTACK" or state.isBehindGuard(target) then
            restoreCameraLock(target)
            if opponentProfile then
                opponentProfile.lastSurpriseFlankAt = now
            end
            state.guardFlankTarget = nil
            state.guardFlankPhase = "NONE"
            state.guardFlankMode = "NONE"
            state.guardFlankAt = 0
            state.guardFlankSide = 0
            state.guardFlankStartedAt = 0
            state.guardFlankMoveAt = 0
            state.guardFlankDashDirection = nil
            state.faceTarget(target, getAttackAimLeadTime(target))
            state.combatMode = "SURPRISE ATTACK"
            state.lastDecision = predictedAttackSignature and "attacking from the blind side after learning the opponent's attack sequence"
                or "attacking from the blind side after predicting the opponent's movement pattern"
            local surpriseCombo, surpriseIndex = getNextCombo(target, distance, true)
            if not surpriseCombo then
                surpriseCombo, surpriseIndex = getNextCombo(target, distance)
            end
            if surpriseCombo and startRecordedCombo(surpriseCombo, target, surpriseIndex) then
                updateFeedbackUI()
                return
            end
            if startAvailableSkill(target, distance) then
                updateFeedbackUI()
                return
            end
        end
    end

    if not victimStunned and (state.targetBlocking == true or state.opponentStrategy == "GUARD_BREAK" and learnedBlocker) then
        if state.targetAttacking ~= true then
            releaseManualBlockForOffense("opponent is guarding or holding position; release own block to flank and punish")
        end

        if distance > config.guardFlankMaximumRange or not visible then
            if not playerMoving then
                walkToward(target)
                state.combatMode = "REPOSITIONING"
                state.lastDecision = "closing distance before taking the opponent's side/rear guard angle"
            end
        else
            if not labTarget and not playerMoving and state.targetBlocking == true
                and not state.isBehindGuard(target) and startBlockBreaker(target) then
                state.combatMode = "GUARD BREAK"
                state.lastDecision = "using a ready character-specific bypass move before side-dashing around the guard"
                updateFeedbackUI()
                return
            end

            state.faceTarget(target)

            if state.isBehindGuard(target) then
                restoreCameraLock(target)
                state.faceTarget(target, getAttackAimLeadTime(target))
                state.guardFlankTarget = target
                state.guardFlankMode = "GUARD"
                state.guardFlankPhase = "ATTACK"
            end

            if not labTarget and not playerMoving and state.guardFlankPhase ~= "ATTACK" and updateGuardFlankRoute(target, "GUARD") then
                state.lastDodgeDirection = state.guardFlankDashDirection or state.lastDodgeDirection
                updateFeedbackUI()
                return
            end

            if not playerMoving and state.guardFlankPhase ~= "ATTACK" then
                state.maintainCombatFootwork(target, distance, false)
            elseif not playerMoving then
                humanoid:MoveTo(root.Position)
                state.faceTarget(target)
            end

            local guardCombo, guardIndex
            if state.guardFlankPhase == "ATTACK" or state.isBehindGuard(target) then
                guardCombo, guardIndex = getNextCombo(target, distance, true)
                if not guardCombo then guardCombo, guardIndex = getNextCombo(target, distance) end
            else
                guardCombo, guardIndex = getNextCombo(target, distance, true, false, true)
            end

            if guardCombo and now >= state.nextComboAllowedAt and startRecordedCombo(guardCombo, target, guardIndex) then
                state.combatMode = "COUNTERING"
                state.lastDecision = state.guardFlankPhase == "ATTACK"
                    and "attacking from the opponent's side/rear angle with " .. guardCombo.name
                    or "using a character-specific block-bypass combo against the guard"
            elseif not labTarget and state.guardFlankPhase == "ATTACK" and not state.busy and now >= state.nextComboAllowedAt
                and startAvailableSkill(target, distance) then
                state.combatMode = "GUARD PUNISH"
                state.lastDecision = "rear angle reached; using a ready skill while guard faces away"
            elseif not labTarget and state.guardFlankPhase == "ATTACK" and not state.busy and distance <= config.attackRange + 1
                and now >= state.nextComboAllowedAt and now - state.lastBasicAttack > config.basicAttackDelay then
                state.combatMode = "GUARD PUNISH"
                local attackCount = chooseBasicAttackCount(target)
                state.lastDecision = string.format("rear angle reached; using a %d-hit M1 string while guard faces away", attackCount)
                startBasicAttacks(target, attackCount)
            else
                state.combatMode = "COUNTERING"
                state.lastDecision = state.guardFlankPhase == "ATTACK"
                    and "rear angle reached; waiting for a usable attack window"
                    or "guard detected; continuing the side/rear route before attacking"
                if not labTarget and state.guardFlankPhase ~= "ATTACK" then
                    startBlockBreaker(target)
                elseif labTarget then
                    state.combatMode = "LAB WAITING"
                    state.lastDecision = "guard detected; waiting for a generated skill-ready Lab combo"
                end
            end
        end
        updateFeedbackUI()
        return
    end

    if not labTarget and state.lastAttackMissTarget == target and state.lastAttackMissAt > state.lastMissResponseAt
        and now - state.lastAttackMissAt <= config.lossRecentMissWindow
        and not playerMoving and not state.busy and not state.dashing
        and state.targetBlocking ~= true and now >= state.dashReadyAt then
        local direction = chooseDodgeDirection(target, true)
        if direction then
            state.lastMissResponseAt = state.lastAttackMissAt
            if sendDash(direction, target, "REPOSITION") then
                state.lastDodgeDirection = direction
                state.combatMode = "REPOSITIONING"
                state.lastDecision = "confirmed miss; side-dashing to create a new angle before choosing another combo"
                updateFeedbackUI()
                return
            end
        end
    end

    if not playerMoving and visible and now >= state.nextComboAllowedAt then
        if not labTarget and state.tryStartWallCombo(target, distance) then
            updateFeedbackUI()
            return
        end

        if not labTarget and state.tryPositionForTrashCan(target, distance) then
            updateFeedbackUI()
            return
        end

        if state.tryStartAutoObservedCombo(target, distance) then
            updateFeedbackUI()
            return
        end

        local skillCombo, skillComboIndex = getNextCombo(target, distance, true)
        local firstAction = skillCombo and skillCombo.actions[1]
        local canStartSkillCombo = skillCombo and (distance <= config.attackRange + 1
            or firstAction and (firstAction.action == "Skill" or firstAction.action == "Dash"))

        if canStartSkillCombo then
            state.combatMode = "ATTACKING"
            state.lastDecision = "using learned character combo with ready abilities: " .. skillCombo.name
            startRecordedCombo(skillCombo, target, skillComboIndex)
            updateFeedbackUI()
            return
        end

    end

    local closerBias = tonumber(state.lossLearning.policies.closerEngagement) or 0
    local aggression = getTacticalAggression(target, humanoid, distance)
    local aggressionBonus = config.aggressiveEngageBonus * ((aggression - 0.3) / 0.7)
    local learnedEngageDistance = math.clamp(
        config.engageDistance + aggressionBonus - math.min(2, closerBias * 0.2),
        config.engageDistance,
        config.engageDistance + config.aggressiveEngageBonus
    )

    if distance > learnedEngageDistance or not visible then
        if playerMoving then
            state.combatMode = movementIntent == "PRESSURE" and "MANUAL APPROACH" or "MANUAL REPOSITION"
            state.lastDecision = "your movement has priority; no forced dash or path command"
            updateFeedbackUI()
            return
        end

        local retreatBias = tonumber(opponentProfile and opponentProfile.retreating) or 0
        local strafeBias = tonumber(opponentProfile and opponentProfile.strafing) or 0
        local tracking = state.getTargetTracking(target)
        local dashThreshold = math.max(7.5, config.dashMin - (retreatBias >= 0.55 and 2.5 or 0) - aggression * 1.5)
        local sideDirection
        if tracking and (tracking.movement == "STRAFING LEFT" or tracking.movement == "STRAFING RIGHT") then
            sideDirection = tracking.movement == "STRAFING LEFT" and "Left" or "Right"
        end

        if not labTarget and visible and config.allowSideDashes and sideDirection and strafeBias >= 0.42
            and distance > config.attackRange + 1 and distance <= config.blockRange + 3
            and now >= state.dashReadyAt then
            if sendDash(sideDirection, target, "PURSUIT") then
                state.combatMode = "PURSUING"
                state.lastDecision = "side dash intercepting opponent's lateral movement"
            else
                walkToward(target)
            end
        elseif visible and distance >= dashThreshold and distance <= config.dashMax and now >= state.dashReadyAt then
            if startApproachDash(target) then
                state.combatMode = "PURSUING"
                state.lastDecision = "dash to close distance"
            else
                walkToward(target)
            end
        else
            walkToward(target)
            state.combatMode = "PURSUING"
            state.lastDecision = visible and "walking into attack range" or "pathfinding around obstruction"
        end
        updateFeedbackUI()
        return
    end

    if not playerMoving and distance <= config.attackRange then
        state.maintainCombatFootwork(target, distance, false)
    end
    state.faceTarget(target)

    local combo, index = getNextCombo(target, distance)

    if combo and now >= state.nextComboAllowedAt then
        state.combatMode = "ATTACKING"
        state.lastDecision = "selected " .. tostring(combo.name or "combo") .. " for " .. state.getRangeBucket(distance) .. " range"
        startRecordedCombo(combo, target, index)
        updateFeedbackUI()
        return
    end

    local labMode = labTarget
    if labMode then
        if not playerMoving then
            state.maintainCombatFootwork(target, distance, false)
        end
        state.combatMode = "LAB WAITING"
        state.lastDecision = "waiting for a generated combo with an available skill; generic M1 fallback disabled"
        updateFeedbackUI()
        return
    end

    if startAvailableSkill(target, distance) then
        state.combatMode = "ATTACKING"
        updateFeedbackUI()
        return
    end

    if now - state.lastBasicAttack > config.basicAttackDelay
        and now - state.lastComboEnd > 0.08
        and now >= state.nextComboAllowedAt then
        state.combatMode = "ATTACKING"
        local attackCount = chooseBasicAttackCount(target)
        state.lastDecision = string.format("no recorded route available; using a %d-hit M1 string", attackCount)
        startBasicAttacks(target, attackCount)
    else
        if not playerMoving then
            state.maintainCombatFootwork(target, distance, false)
        end
        state.combatMode = playerMoving and "MANUAL POSITIONING" or "ACTIVE FOOTWORK"
        state.lastDecision = playerMoving
            and "preserving manual movement"
            or "continuously circling and closing angles while waiting for the next attack window"
    end

    updateFeedbackUI()
end

state.setComboLabEnabled = function(enabled)
    enabled = enabled == true

    if state.comboLab.enabled == enabled then
        return enabled
    end

    if enabled then
        state.npcTargetingBeforeLab = config.includeNPCs
        config.includeNPCs = true
        config.comboLabEnabled = true
        state.comboLab.enabled = true
        restoreCameraLock()
        state.guardFlankTarget = nil
        state.guardFlankPhase = "NONE"
        state.guardFlankMode = "NONE"
        state.guardFlankAt = 0
        state.guardFlankStartedAt = 0
        state.lastNPCScan = 0
        ensureComboLabCandidates()
        state.log("COMBO LAB ENABLED | NPC-only testing | player targets paused")
    else
        state.comboLab.enabled = false
        config.comboLabEnabled = false
        config.includeNPCs = state.npcTargetingBeforeLab == true
        state.npcTargetingBeforeLab = false

        if not config.includeNPCs then
            state.npcTargets = {}
            if state.isNPCTarget(state.target) then
                state.target = nil
            end
            if state.isNPCTarget(state.lockedTarget) then
                state.lockedTarget = nil
            end
            if state.isNPCTarget(state.aggroTarget) then
                state.aggroTarget = nil
            end
        end

        state.log("COMBO LAB DISABLED | PvP targeting restored")
    end

    saveLearnedCombos()
    state.lastUIUpdate = 0
    updateFeedbackUI()
    return state.comboLab.enabled
end

state.setCameraLock = function(enabled)
    state.cameraLock = enabled
    state.log(state.cameraLock and "CAMERA LOCK ENABLED" or "CAMERA LOCK DISABLED")
end

state.setShiftLock = function(enabled)
    enabled = enabled == true
    if enabled == state.shiftLockEnabled then return enabled end

    if enabled then
        local humanoid = state.getHumanoid(localPlayer.Character)
        if not humanoid then return false end
        state.shiftLockRestore = {
            humanoid = humanoid,
            autoRotate = humanoid.AutoRotate,
            cameraOffset = humanoid.CameraOffset,
            mouseBehavior = UserInputService.MouseBehavior,
        }
        humanoid.AutoRotate = false
        humanoid.CameraOffset = Vector3.new(1.75, 0, 0)
        pcall(function()
            UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
        end)
        state.shiftLockEnabled = true
        return true
    end

    local restore = state.shiftLockRestore
    if restore then
        local humanoid = restore.humanoid
        if humanoid and humanoid.Parent then
            humanoid.AutoRotate = restore.autoRotate ~= false
            humanoid.CameraOffset = restore.cameraOffset or Vector3.zero
        end
        pcall(function()
            UserInputService.MouseBehavior = restore.mouseBehavior or Enum.MouseBehavior.Default
        end)
    end
    state.shiftLockRestore = nil
    state.shiftLockEnabled = false
    return true
end



state.hardTraining.recordEvent = function(action, extra)
    local training = state.hardTraining
    if not training.recording or #training.events >= config.maxRecordEvents then return end

    local now = os.clock()
    local character = localPlayer.Character
    local root = state.getRoot(character)
    local camera = Workspace.CurrentCamera
    local event = {
        at = now - training.startedAt,
        action = action,
        position = root and {root.Position.X, root.Position.Y, root.Position.Z} or nil,
        facing = root and {root.CFrame.LookVector.X, root.CFrame.LookVector.Y, root.CFrame.LookVector.Z} or nil,
        cameraLook = camera and {camera.CFrame.LookVector.X, camera.CFrame.LookVector.Y, camera.CFrame.LookVector.Z} or nil,
        cameraLock = state.cameraLock,
        shiftLock = state.shiftLockEnabled or UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter,
    }

    if extra then
        for key, value in pairs(extra) do
            event[key] = value
        end
    end

    table.insert(training.events, event)
end

state.hardTraining.startRecording = function()
    local training = state.hardTraining
    if training.playing then return end

    cancelAutomation()
    training.events = {}
    training.startedAt = os.clock()
    training.startCameraLock = state.cameraLock
    training.recording = true
    training.mode = "RECORDING"
    training.heldMovement = {}
    state.log("HARD TRAINING | recording started; press T again to finish")
end

state.hardTraining.stopPlayback = function(reason)
    local training = state.hardTraining
    if not training.playing then return end

    training.playing = false
    training.token += 1
    if training.moveConnection then
        training.moveConnection:Disconnect()
        training.moveConnection = nil
    end

    releaseInjected()
    if state.setShiftLock then state.setShiftLock(false) end
    local humanoid = state.getHumanoid(localPlayer.Character)
    if humanoid and not state.isLocalRagdolled() and not state.isLocalRagdollRecovering() then humanoid:Move(Vector3.zero, false) end
    table.clear(training.heldMovement)

    state.busy = false
    state.busySince = nil
    state.comboTarget = nil
    training.mode = #training.events > 0 and "READY" or "EMPTY"
    state.log(reason == "ragdolled"
        and "HARD TRAINING | playback stopped because the character was ragdolled"
        or "HARD TRAINING | playback stopped")
end

state.hardTraining.stopRecording = function()
    local training = state.hardTraining
    if not training.recording then return end

    training.recording = false
    training.startedAt = nil
    training.mode = #training.events > 0 and "READY" or "EMPTY"
    state.log(string.format("HARD TRAINING | recording saved in memory; events=%d; press T to replay", #training.events))
end

state.hardTraining.play = function()
    local training = state.hardTraining
    if state.isLocalRagdolled() or state.isLocalRagdollRecovering() then
        state.log("HARD TRAINING | replay cannot start during ragdoll recovery")
        return
    end

    if training.playing or #training.events == 0 then
        if #training.events == 0 then state.log("HARD TRAINING | no recording available") end
        return
    end

    local target = state.target
    if not state.targetAlive(target) then
        state.log("HARD TRAINING | no valid target; select a target first")
        return
    end

    cancelAutomation()
    training.playing = true
    training.mode = "PLAYING"
    training.token += 1
    local token = training.token
    local playbackTarget = target
    local events = table.clone(training.events)
    local comboToken = state.comboToken + 1
    state.comboToken = comboToken
    state.busy = true
    state.busySince = os.clock()
    state.comboTarget = playbackTarget
    state.setCameraLock(training.startCameraLock)
    state.faceTarget(playbackTarget)

    local comboContext = {
        m1Count = 0,
        finisherType = "NORMAL",
        ultimateOnly = false,
        downslamPending = false,
        downslamArmed = false,
        downslamDone = false,
        uppercutArmed = false,
        uppercutDone = false,
        jumpStartedAt = 0,
    }

    training.heldMovement = {}
    training.moveConnection = RunService.Heartbeat:Connect(function()
        if not training.playing or training.token ~= token then return end
        if state.isLocalRagdolled() or state.isLocalRagdollRecovering() then
            state.hardTraining.stopPlayback("ragdolled")
            return
        end
        if not state.targetAlive(playbackTarget) then
            state.hardTraining.stopPlayback("target lost")
            return
        end

        local humanoid = state.getHumanoid(localPlayer.Character)
        local root = state.getRoot(localPlayer.Character)
        local targetRoot = state.getRoot(playbackTarget.Character)
        if not humanoid or not root or not targetRoot then return end

        local forward = Vector3.new(targetRoot.Position.X - root.Position.X, 0, targetRoot.Position.Z - root.Position.Z)
        if forward.Magnitude < 0.05 then return end
        forward = forward.Unit
        local right = Vector3.new(-forward.Z, 0, forward.X)
        local movement = Vector3.zero

        if training.heldMovement.W then movement += forward end
        if training.heldMovement.S then movement -= forward end
        if training.heldMovement.D then movement += right end
        if training.heldMovement.A then movement -= right end

        if movement.Magnitude > 1 then movement = movement.Unit end
        humanoid:Move(movement, false)
    end)

    state.log("HARD TRAINING | adaptive combat replay started against " .. playbackTarget.Name)

    task.spawn(function()
        local startTime = os.clock()
        local previousAt = 0

        for _, event in ipairs(events) do
            if not training.playing or training.token ~= token or not comboShouldContinue(comboToken, playbackTarget) then break end

            local waitUntil = startTime + math.max(0, tonumber(event.at) or previousAt)
            while os.clock() < waitUntil do
                if not training.playing or training.token ~= token or not comboShouldContinue(comboToken, playbackTarget) then break end
                task.wait(math.min(0.025, waitUntil - os.clock()))
            end

            if not training.playing or training.token ~= token or not comboShouldContinue(comboToken, playbackTarget) then break end
            previousAt = tonumber(event.at) or previousAt

            local action = event.action
            if action == "MoveDown" then
                training.heldMovement[event.key] = true
            elseif action == "MoveUp" then
                training.heldMovement[event.key] = nil
            elseif action == "CameraLock" then
                state.setCameraLock(event.enabled == true)
            end
            if type(event.shiftLock) == "boolean" then
                state.setShiftLock(event.shiftLock)
            end
            if action == "JumpDown" or action == "JumpUp" then
                executeComboAction({action = action}, playbackTarget, comboToken, "Hard Training", comboContext)
            elseif action == "Skill" then
                executeComboAction({action = "Skill", slot = event.slot, fastFollowup = true}, playbackTarget, comboToken, "Hard Training", comboContext)
            elseif action == "M1" then
                local finisher = event.airborne and "DOWNSLAM" or event.spaceHeld and "UPPERCUT" or nil
                executeComboAction({action = "M1", finisher = finisher}, playbackTarget, comboToken, "Hard Training", comboContext)
            elseif action == "Dash" then
                local direction = event.direction
                if direction == "Left" or direction == "Right" then direction = "AdaptiveSide" end
                executeComboAction({action = "Dash", direction = direction or "Forward"}, playbackTarget, comboToken, "Hard Training", comboContext)
            elseif action == "BlockDown" then
                sendKey("F", true)
            elseif action == "BlockUp" then
                sendKey("F", false)
            elseif action == "KeyDown" or action == "KeyUp" then
                sendKey(event.key, action == "KeyDown")
            end
        end

        if training.playing and training.token == token then
            state.hardTraining.stopPlayback()
            training.mode = "READY"
            state.log("HARD TRAINING | replay completed")
        end
    end)
end

state.updateObservedReplayOutcome = function(reason)
    local playback = state.observedPlayback
    local attempt = playback.activeAttempt
    if not attempt or attempt.resolved then return false end

    attempt.resolved = true
    local ownCharacter = attempt.ownCharacter
    local targetCharacter = attempt.targetCharacter
    local ownHumanoid = ownCharacter and state.getHumanoid(ownCharacter)
    local targetHumanoid = targetCharacter and state.getHumanoid(targetCharacter)
    local ownDamage = ownHumanoid and ownHumanoid.Health < attempt.ownStartHealth
        and attempt.ownStartHealth - ownHumanoid.Health or 0
    local targetDamage = targetHumanoid and targetHumanoid.Health < attempt.targetStartHealth
        and attempt.targetStartHealth - targetHumanoid.Health or 0
    local ownDamagePercent = ownDamage / math.max(attempt.ownMaxHealth, 1)
    local targetDamagePercent = targetDamage / math.max(attempt.targetMaxHealth, 1)
    local completed = reason == "completed"
    local connected = targetDamage >= math.max(0.5, attempt.targetMaxHealth * 0.005)
    local reward = math.clamp(
        targetDamagePercent * 0.72
            + (connected and 0.20 or 0)
            + (completed and 0.10 or -0.08)
            - ownDamagePercent * 0.90
            - (attempt.blocked and 0.10 or 0)
            - (attempt.dodged and 0.10 or 0)
            - (attempt.retaliated and 0.12 or 0),
        0,
        1
    )

    local sequence = attempt.sequence
    local performance = type(sequence.performance) == "table" and sequence.performance or {
        attempts = 0,
        hits = 0,
        damage = 0,
        rewardTotal = 0,
        punished = 0,
        blocked = 0,
        dodged = 0,
        retaliated = 0,
        completed = 0,
    }
    performance.attempts = (tonumber(performance.attempts) or 0) + 1
    performance.hits = (tonumber(performance.hits) or 0) + (connected and 1 or 0)
    performance.damage = (tonumber(performance.damage) or 0) + targetDamage
    performance.rewardTotal = (tonumber(performance.rewardTotal) or 0) + reward
    performance.punished = (tonumber(performance.punished) or 0) + (ownDamage > 0.5 and 1 or 0)
    performance.blocked = (tonumber(performance.blocked) or 0) + (attempt.blocked and 1 or 0)
    performance.dodged = (tonumber(performance.dodged) or 0) + (attempt.dodged and 1 or 0)
    performance.retaliated = (tonumber(performance.retaliated) or 0) + (attempt.retaliated and 1 or 0)
    performance.completed = (tonumber(performance.completed) or 0) + (completed and 1 or 0)
    performance.averageReward = performance.rewardTotal / math.max(performance.attempts, 1)
    performance.averageDamagePercent = ((tonumber(performance.averageDamagePercent) or 0) * (performance.attempts - 1) + targetDamagePercent) / performance.attempts
    sequence.performance = performance

    sequence.recentResults = type(sequence.recentResults) == "table" and sequence.recentResults or {}
    table.insert(sequence.recentResults, {
        reward = reward,
        damagePercent = targetDamagePercent,
        ownDamagePercent = ownDamagePercent,
        blocked = attempt.blocked == true,
        dodged = attempt.dodged == true,
        retaliated = attempt.retaliated == true,
        completed = completed,
        time = os.time(),
    })
    while #sequence.recentResults > 12 do
        table.remove(sequence.recentResults, 1)
    end

    local targetProfileKey = state.getTargetProfileKey(attempt.target)
    if targetProfileKey then
        sequence.opponentResults = type(sequence.opponentResults) == "table" and sequence.opponentResults or {}
        local opponentResult = sequence.opponentResults[targetProfileKey]
        if type(opponentResult) ~= "table" then
            opponentResult = {attempts = 0, hits = 0, rewardTotal = 0, damagePercentTotal = 0, punished = 0, blocked = 0, dodged = 0, retaliated = 0}
            sequence.opponentResults[targetProfileKey] = opponentResult
        end
        opponentResult.attempts = (tonumber(opponentResult.attempts) or 0) + 1
        opponentResult.hits = (tonumber(opponentResult.hits) or 0) + (connected and 1 or 0)
        opponentResult.rewardTotal = (tonumber(opponentResult.rewardTotal) or 0) + reward
        opponentResult.damagePercentTotal = (tonumber(opponentResult.damagePercentTotal) or 0) + targetDamagePercent
        opponentResult.punished = (tonumber(opponentResult.punished) or 0) + (ownDamage > 0.5 and 1 or 0)
        opponentResult.blocked = (tonumber(opponentResult.blocked) or 0) + (attempt.blocked and 1 or 0)
        opponentResult.dodged = (tonumber(opponentResult.dodged) or 0) + (attempt.dodged and 1 or 0)
        opponentResult.retaliated = (tonumber(opponentResult.retaliated) or 0) + (attempt.retaliated and 1 or 0)
    end

    if performance.attempts >= config.observedSequenceRetireAttempts
        and performance.averageReward < 0.16
        and performance.punished / math.max(performance.attempts, 1) >= 0.45 then
        sequence.retiredUntil = os.time() + config.observedSequenceRetireDuration
        sequence.retireCount = (tonumber(sequence.retireCount) or 0) + 1
        state.log(string.format("OBSERVED COMBO TEMPORARILY RETIRED | reward=%.2f | punished=%d/%d", performance.averageReward, performance.punished, performance.attempts))
    elseif #sequence.recentResults >= 3 then
        local recentReward = 0
        for index = math.max(1, #sequence.recentResults - 2), #sequence.recentResults do
            recentReward += tonumber(sequence.recentResults[index].reward) or 0
        end
        if recentReward / math.min(3, #sequence.recentResults) >= 0.58 then
            sequence.retiredUntil = 0
        end
    end

    state.log(string.format("OBSERVED COMBO RESULT | damage=%.1f%% | taken=%.1f%% | reward=%.2f | %s",
        targetDamagePercent * 100,
        ownDamagePercent * 100,
        reward,
        completed and "completed" or "interrupted"
    ))
    saveBehaviorProfiles()
    return true
end

state.stopObservedBehaviorPlayback = function(reason)
    local playback = state.observedPlayback
    if not playback.playing then return end

    state.updateObservedReplayOutcome(reason or "stopped")
    playback.activeAttempt = nil
    playback.playing = false
    playback.token += 1
    state.comboToken += 1
    if playback.moveConnection then
        playback.moveConnection:Disconnect()
        playback.moveConnection = nil
    end

    sendKey("Space", false)
    sendKey("F", false)
    releaseInjected()
    local humanoid = state.getHumanoid(localPlayer.Character)
    if humanoid and not state.isLocalRagdolled() and not state.isLocalRagdollRecovering() then humanoid:Move(Vector3.zero, false) end
    state.busy = false
    state.busySince = nil
    state.comboTarget = nil
    state.lastComboEnd = os.clock()
    state.nextComboAllowedAt = math.max(state.nextComboAllowedAt, os.clock() + config.comboEndCooldown)
    playback.automatic = false
    state.log(reason == "ragdolled"
        and "OBSERVED COMBO REPLAY STOPPED | character ragdolled; inputs released"
        or "OBSERVED COMBO REPLAY STOPPED")
end

state.playObservedBehaviorCombo = function(requestedTarget, requestedSequence, requestedProfile, automatic, sequenceKey)
    local playback = state.observedPlayback
    if playback.playing then
        state.stopObservedBehaviorPlayback()
        return
    end

    if not state.enabled then
        state.log("OBSERVED COMBO REPLAY SKIPPED | enable the AI first")
        return
    end

    if state.recording or state.hardTraining.recording or state.hardTraining.playing then
        state.log("OBSERVED COMBO REPLAY SKIPPED | another recording or replay is active")
        return
    end

    local target = requestedTarget or state.target
    if not state.targetAlive(target) then
        state.log("OBSERVED COMBO REPLAY SKIPPED | select a target first")
        return false
    end
    if state.isLocalRagdolled() or state.isLocalRagdollRecovering() then
        state.log("OBSERVED COMBO REPLAY SKIPPED | character is recovering")
        return false
    end

    local sequence = requestedSequence
    local profile = requestedProfile
    if not sequence then
        sequence, profile = state.getBestObservedSequence(target)
    end
    if not sequence then
        state.log("OBSERVED COMBO REPLAY SKIPPED | no qualified movement-and-attack sequence has been learned")
        return false
    end

    cancelAutomation()
    playback.playing = true
    playback.automatic = automatic == true
    if playback.automatic then
        playback.lastAutoSequenceKey = sequenceKey
        playback.nextAutoAt = os.clock() + math.max(10, (tonumber(sequence.duration) or 4.5) + 5)
    end
    local ownCharacter = localPlayer.Character
    local ownHumanoid = state.getHumanoid(ownCharacter)
    local targetHumanoid = state.getHumanoid(target.Character)
    if not ownHumanoid or not targetHumanoid then
        state.log("OBSERVED COMBO REPLAY SKIPPED | missing character health state")
        playback.automatic = false
        return false
    end

    playback.activeAttempt = {
        sequence = sequence,
        profile = profile,
        target = target,
        ownCharacter = ownCharacter,
        targetCharacter = target.Character,
        ownStartHealth = ownHumanoid.Health,
        ownMaxHealth = ownHumanoid.MaxHealth,
        targetStartHealth = targetHumanoid.Health,
        targetMaxHealth = targetHumanoid.MaxHealth,
        blocked = false,
        dodged = false,
        retaliated = false,
        startedAt = os.clock(),
        lastSampleAt = 0,
        sequenceKey = sequenceKey,
    }

    playback.token += 1
    local playbackToken = playback.token
    local events = table.clone(sequence.timeline)
    local comboToken = state.comboToken + 1
    state.comboToken = comboToken
    state.busy = true
    state.busySince = os.clock()
    state.comboTarget = target
    state.noteCombatActivity()
    state.faceTarget(target)

    local movement = {forward = 0, right = 0, bodyYawOffset = 0}
    local comboContext = {
        m1Count = 0,
        finisherType = "NORMAL",
        ultimateOnly = false,
        downslamPending = false,
        downslamArmed = false,
        downslamDone = false,
        uppercutArmed = false,
        uppercutDone = false,
        jumpStartedAt = 0,
    }

    playback.moveConnection = RunService.Heartbeat:Connect(function()
        if not playback.playing or playback.token ~= playbackToken then return end
        if state.isLocalRagdolled() or state.isLocalRagdollRecovering() then
            state.stopObservedBehaviorPlayback("ragdolled")
            return
        end
        if not state.enabled or not state.targetAlive(target) then
            state.stopObservedBehaviorPlayback("target lost")
            return
        end

        local humanoid = state.getHumanoid(localPlayer.Character)
        local root = state.getRoot(localPlayer.Character)
        local targetRoot = state.getRoot(target.Character)
        if not humanoid or not root or not targetRoot then return end

        local sampleAt = os.clock()
        local attempt = playback.activeAttempt
        if attempt and sampleAt - (tonumber(attempt.lastSampleAt) or 0) >= 0.12 then
            local blocking, attacking, _, dodging = scanCombatSignals(target)
            attempt.blocked = attempt.blocked or blocking == true
            attempt.retaliated = attempt.retaliated or attacking == true
            attempt.dodged = attempt.dodged or dodging == true
            attempt.lastSampleAt = sampleAt
        end

        local toward = Vector3.new(targetRoot.Position.X - root.Position.X, 0, targetRoot.Position.Z - root.Position.Z)
        if toward.Magnitude < 0.05 then return end
        toward = toward.Unit
        local right = Vector3.new(-toward.Z, 0, toward.X)
        local direction = toward * movement.forward + right * movement.right
        if direction.Magnitude > 1 then direction = direction.Unit end
        humanoid:Move(direction, false)
    end)

    state.log(string.format("OBSERVED COMBO REPLAY STARTED | source=%s | damage=%.0f%% | actions=%d", tostring(profile.playerName or "Saitama player"), (tonumber(sequence.damagePercent) or 0) * 100, #events))

    task.spawn(function()
        local startTime = os.clock()
        for _, event in ipairs(events) do
            if event.action == "MOVE" then
                local waitUntil = startTime + math.max(0, tonumber(event.at) or 0)
                while os.clock() < waitUntil do
                    if not playback.playing or playback.token ~= playbackToken or not comboShouldContinue(comboToken, target) then return end
                    task.wait(math.min(0.025, waitUntil - os.clock()))
                end
                if not playback.playing or playback.token ~= playbackToken or not comboShouldContinue(comboToken, target) then return end
                movement.forward = math.clamp(tonumber(event.forward) or 0, -1, 1)
                movement.right = math.clamp(tonumber(event.right) or 0, -1, 1)
                movement.bodyYawOffset = tonumber(event.bodyYawOffset) or 0
            end
        end
        movement.forward = 0
        movement.right = 0
        movement.bodyYawOffset = 0
    end)

    task.spawn(function()
        local startTime = os.clock()
        local duration = 0
        for _, event in ipairs(events) do
            duration = math.max(duration, tonumber(event.at) or 0)
        end

        local completed = true
        for _, event in ipairs(events) do
            if event.action ~= "MOVE" then
                local waitUntil = startTime + math.max(0, tonumber(event.at) or 0)
                while os.clock() < waitUntil do
                    if not playback.playing or playback.token ~= playbackToken or not comboShouldContinue(comboToken, target) then break end
                    task.wait(math.min(0.025, waitUntil - os.clock()))
                end

                if not playback.playing or playback.token ~= playbackToken then return end
                if not comboShouldContinue(comboToken, target) then
                    completed = false
                    break
                end

                if event.action == "M1" then
                    local finisher = event.airborne and "DOWNSLAM" or nil
                    local healthBefore = state.getHealth(target)
                    local confirmedAt = state.lastConfirmedDamageAt
                    executeComboAction({action = "M1", finisher = finisher}, target, comboToken, "Observed Combo", comboContext)
                    local confirmUntil = os.clock() + 0.16
                    local confirmed = false
                    while os.clock() < confirmUntil and playback.playing and playback.token == playbackToken
                        and comboShouldContinue(comboToken, target) do
                        local healthNow = state.getHealth(target)
                        if (healthBefore and healthNow and healthNow < healthBefore - 0.1)
                            or (state.lastConfirmedDamageCharacter == target.Character and state.lastConfirmedDamageAt > confirmedAt) then
                            confirmed = true
                            break
                        end
                        task.wait(0.015)
                    end
                    if not confirmed and state.targetAlive(target) then
                        local currentDistance = state.distTo(target)
                        if state.targetBlocking == true or (state.targetDodging == true and os.clock() <= state.targetDodgeUntil)
                            or currentDistance > config.attackRange + 2.5 then
                            completed = false
                            break
                        end
                    end
                elseif event.action == "SKILL" and tonumber(event.slot)
                    and tonumber(event.slot) >= 1 and tonumber(event.slot) <= 4 then
                    local slot = tonumber(event.slot)
                    if event.cooldownFallback or not state.isCharacterSkillAllowed(slot, false)
                        or os.clock() < (tonumber(state.cooldowns[slot]) or 0) then
                        if state.distTo(target) <= config.attackRange + 1.5 then
                            local healthBefore = state.getHealth(target)
                            local confirmedAt = state.lastConfirmedDamageAt
                            executeComboAction({action = "M1"}, target, comboToken, "Observed Combo", comboContext)
                            local confirmUntil = os.clock() + 0.16
                            while os.clock() < confirmUntil and playback.playing and playback.token == playbackToken
                                and comboShouldContinue(comboToken, target) do
                                local healthNow = state.getHealth(target)
                                if (healthBefore and healthNow and healthNow < healthBefore - 0.1)
                                    or (state.lastConfirmedDamageCharacter == target.Character and state.lastConfirmedDamageAt > confirmedAt) then
                                    break
                                end
                                task.wait(0.015)
                            end
                        else
                            completed = false
                            break
                        end
                    else
                        executeComboAction({action = "Skill", slot = slot, fastFollowup = true}, target, comboToken, "Observed Combo", comboContext)
                    end
                elseif event.action == "DASH" then
                    local direction = event.direction or "Forward"
                    if direction == "Left" or direction == "Right" or direction == "AdaptiveSide" then
                        direction = "AdaptiveSide"
                    elseif direction ~= "Back" then
                        direction = "Forward"
                    end
                    executeComboAction({action = "Dash", direction = direction}, target, comboToken, "Observed Combo", comboContext)
                elseif event.action == "JUMP_DOWN" then
                    sendKey("Space", true)
                elseif event.action == "JUMP_UP" then
                    sendKey("Space", false)
                elseif event.action == "BLOCK_DOWN" then
                    sendKey("F", true)
                elseif event.action == "BLOCK_UP" then
                    sendKey("F", false)
                end
            end
        end

        while playback.playing and playback.token == playbackToken and os.clock() < startTime + duration do
            if not comboShouldContinue(comboToken, target) then
                completed = false
                break
            end
            task.wait(0.025)
        end

        if playback.playing and playback.token == playbackToken then
            state.stopObservedBehaviorPlayback(completed and "completed" or "interrupted")
            if completed then
                state.log("OBSERVED COMBO REPLAY COMPLETED")
            end
        end
    end)

    return true
end

state.tryStartAutoObservedCombo = function(target, distance)
    local playback = state.observedPlayback
    local now = os.clock()
    if not state.observedAutoUse or playback.playing or now < playback.nextAutoAt or now < playback.nextAutoScanAt then return false end
    if not state.enabled or state.behaviorLearningActive or state.recording or state.hardTraining.recording or state.hardTraining.playing then return false end
    if state.busy or state.dashing or state.approaching or manualMovementActive() then return false end
    if not state.targetAlive(target) or state.targetBlocking == true or state.targetAttacking == true then return false end
    if distance > config.attackRange + 2.5 or not state.hasLineOfSight(target) or now < state.nextComboAllowedAt then return false end

    playback.nextAutoScanAt = now + 1.25
    local sequence, profile, sequenceKey = state.getBestObservedSequence(target, playback.lastAutoSequenceKey, nil)
    if not sequence and playback.lastAutoSequenceKey then
        sequence, profile, sequenceKey = state.getBestObservedSequence(target, nil, nil)
    end
    if not sequence then return false end

    if state.playObservedBehaviorCombo(target, sequence, profile, true, sequenceKey) then
        state.combatMode = "OBSERVED COMBO"
        state.lastDecision = "automatically using an observed combo from " .. tostring(profile.playerName or "a Saitama player")
        state.log(string.format("AUTO OBSERVED COMBO | source=%s | damage=%.0f%% | actions=%d", tostring(profile.playerName or "Saitama player"), (tonumber(sequence.damagePercent) or 0) * 100, #sequence.timeline))
        return true
    end

    return false
end

state.hardTraining.toggle = function()
    local training = state.hardTraining
    if training.recording then
        state.hardTraining.stopRecording()
    elseif training.playing then
        state.hardTraining.stopPlayback()
    elseif training.mode == "EMPTY" then
        state.hardTraining.startRecording()
    else
        state.hardTraining.play()
    end
end

state.isTextBoxFocused = function()
    return UserInputService:GetFocusedTextBox() ~= nil
end

state.destroyScript = function()
    if state.destroyed then return end

    if state.recording then
        stopRecording()
    end

    state.enabled = false
    if state.observedPlayback.playing then state.stopObservedBehaviorPlayback() end
    if state.hardTraining.playing then state.hardTraining.stopPlayback() end
    state.hardTraining.recording = false
    state.behaviorLearningActive = false
    state.behaviorScanToken += 1
    if state.behaviorAnchorConnection then
        state.behaviorAnchorConnection:Disconnect()
        state.behaviorAnchorConnection = nil
    end
    for player in pairs(state.behaviorObservers) do
        disconnectBehaviorObserver(player)
    end
    saveBehaviorProfiles()
    saveDamageThreatAnimations()
    state.destroyed = true
    state.ollamaRequestId += 1
    state.ollamaBusy = false
    cancelAutomation()
    saveLearnedCombos()

    if state.pathfindingPassThroughConnection then
        state.pathfindingPassThroughConnection:Disconnect()
        state.pathfindingPassThroughConnection = nil
    end
    for modifier in pairs(state.pathfindingPassThroughModifiers) do
        if modifier.Parent then modifier:Destroy() end
    end
    state.pathfindingPassThroughModifiers = {}

    if state.conn then
        state.conn:Disconnect()
        state.conn = nil
    end

    if state.inputConn then
        state.inputConn:Disconnect()
        state.inputConn = nil
    end

    if state.inputEndedConn then
        state.inputEndedConn:Disconnect()
        state.inputEndedConn = nil
    end

    if state.inputChangedConn then
        state.inputChangedConn:Disconnect()
        state.inputChangedConn = nil
    end

    if state.characterAddedConn then
        state.characterAddedConn:Disconnect()
        state.characterAddedConn = nil
    end

    for _, connection in ipairs(state.damageConnections) do
        connection:Disconnect()
    end

    state.damageConnections = {}

    for _, watcher in pairs(state.hitWatchers) do
        if watcher.connection then
            watcher.connection:Disconnect()
        end
    end

    state.hitWatchers = {}
    state.pendingAttackChecks = {}

    if state.attackEventConnection then
        state.attackEventConnection:Disconnect()
        state.attackEventConnection = nil
    end
    state.attackEventAnimator = nil
    state.attackEventTarget = nil

    if state.cameraBound then
        pcall(function()
            RunService:UnbindFromRenderStep("SaitamaAIv29_11_19CameraLock")
        end)
        state.cameraBound = false
    end

    for _, connection in ipairs(state.guiConnections) do
        connection:Disconnect()
    end

    state.guiConnections = {}

    if state.gui then
        state.gui:Destroy()
        state.gui = nil
        state.guiPanel = nil
        state.guiBody = nil
        state.decisionLabel = nil
        state.statsLabel = nil
        state.autoBlockButton = nil
        state.autoRunButton = nil
        state.uiPages = {}
        state.uiTabButtons = {}
        state.uiTabIndicators = {}
        state.feedbackLabel = nil
        state.targetLabel = nil
        state.debugLabel = nil
        state.leaderboardLabel = nil
        state.statusLabel = nil
        state.statusIndicator = nil
    end

    releaseInjected()
    stopApproaching()
    environment.SaitamaAIv29 = nil
    environment.SaitamaAIv29_11_14 = nil
    environment.SaitamaAIv29_11_13 = nil
    environment.SaitamaAIv29_11_12 = nil
    environment.SaitamaAIv29_11_10 = nil
    environment.SaitamaAIv29_11_9 = nil
    environment.SaitamaAIv29_11_8 = nil
    environment.SaitamaAIv29_11_7 = nil
    environment.SaitamaAIv29_10_3 = nil
    environment.SaitamaAIv29_9_6 = nil
    environment.SaitamaAIv29_9_5 = nil
    environment.SaitamaAIv29_8 = nil
    environment.SaitamaAIv29_7 = nil
    environment.SaitamaAIv28 = nil
    environment.SaitamaAIv24 = nil
    environment.SaitamaAIv24_2 = nil
    environment.SaitamaAIv24_3 = nil
    environment.SaitamaAIv24_4 = nil
    environment.SaitamaAIv24_5 = nil
    environment.SaitamaAIv25_2 = nil
    environment.SaitamaAIv25_1 = nil
    environment.SaitamaAIv25 = nil
    environment.SaitamaAIv27 = nil
    environment.SaitamaAIv26 = nil
    environment.SaitamaAIv23 = nil
    environment.SaitamaAIv23_1 = nil
    state.log("SCRIPT DESTROYED | UI AND CONNECTIONS REMOVED")
    flushWebhook()
end

if config.webhookUrl ~= "" then
    local configured, message = configureWebhook(config.webhookUrl)
    if configured then
        print("[Saitama v29.11.19] " .. message)
    else
        config.webhookUrl = ""
        print("[Saitama v29.11.19] SAVED WEBHOOK URL REJECTED | " .. message)
    end
end

loadBehaviorProfiles()
loadDamageThreatAnimations()
loadLearnedCombos()

state.ensureBuiltInCombos = function()
    local migrations = {
        Preset_Downed_M1_Downslam = "Preset_Downed_M1_Chain",
        Preset_Skill2_Downed_Downslam = "Preset_Skill2_Downed_Chain",
        Preset_Skill4_Downed_Downslam = "Preset_Skill4_Downed_Chain",
    }

    for _, combo in ipairs(state.learnedCombos) do
        local migratedName = migrations[combo.name]
        if migratedName then
            combo.name = migratedName
            combo.groundedOnly = true
            combo.downslamCombo = false
            combo.finisherType = "NORMAL"
        end
        if combo.characterStyle == "NINJA" then
            combo.characterStyle = "SONIC"
        end
    end

    local function addCombo(name, actions, groundedOnly, downslamCombo, finisherType, characterStyle, dashHitRoute, metadata)
        if getComboByName(name) then return end

        local cleanedActions = cleanActions(actions)
        if not cleanedActions then return end

        table.insert(state.learnedCombos, {
            name = name,
            actions = cleanedActions,
            characterStyle = characterStyle,
            dashHitRoute = dashHitRoute == true,
            ultimateOnly = metadata and metadata.ultimateOnly == true or false,
            requiresEnemyEvasive = metadata and metadata.requiresEnemyEvasive == true or false,
            ultimateSlot = metadata and tonumber(metadata.ultimateSlot) or nil,
            tacticalRole = metadata and metadata.tacticalRole or nil,
            score = 0,
            good = 0,
            bad = 0,
            attempts = 0,
            hits = 0,
            misses = 0,
            partial = 0,
            damage = 0,
            timingScale = 1,
            timingSamples = 0,
            timingGood = 0,
            timingBad = 0,
            generated = false,
            labCandidate = false,
            groundedOnly = groundedOnly == true,
            downslamCombo = downslamCombo == true,
            finisherType = finisherType or "NORMAL",
            parents = {},
            actionStats = {},
            playerActionStats = {},
            npcActionStats = {},
            labActionStats = {},
            contextStats = {},
            rangeStats = {
                CLOSE = {attempts = 0, hits = 0, damage = 0},
                ENGAGE = {attempts = 0, hits = 0, damage = 0},
                EXTENDED = {attempts = 0, hits = 0, damage = 0},
            },
            trainedAgainst = "BUILT_IN",
            trainingTarget = "Built-in starter preset",
        })
    end

    local function m1String(startAt)
        local actions = {}
        for index = 1, 4 do
            table.insert(actions, {at = startAt + (index - 1) * 0.18, action = "M1"})
        end
        return actions
    end

    local function addDashHitRoute(name, characterStyle, firstSlot, secondSlot, finisherType)
        local actions = {
            {at = 0, action = "Skill", slot = firstSlot, maxRange = state.getSkillMaxRange(firstSlot)},
            {at = 0.54, action = "M1"},
            {at = 0.72, action = "M1"},
        }
        if secondSlot then
            table.insert(actions, {at = 0.96, action = "Skill", slot = secondSlot, maxRange = state.getSkillMaxRange(secondSlot)})
            table.insert(actions, {at = 1.54, action = "M1"})
        else
            table.insert(actions, {at = 0.90, action = "M1"})
        end
        addCombo(name, actions, false, false, finisherType or "NORMAL", characterStyle, true)
    end

    addCombo("Preset_M1_String", m1String(0), false, false, "NORMAL")
    addCombo("Preset_Downed_M1_Chain", m1String(0), true, false, "NORMAL")
    addCombo("Preset_Skill2_Downed_Chain", {
        {at = 0, action = "Skill", slot = 2, maxRange = 7.5},
        {at = 0.32, action = "M1"},
        {at = 0.50, action = "M1"},
        {at = 0.68, action = "M1"},
        {at = 0.86, action = "M1"},
    }, true, false, "NORMAL", "SAITAMA")
    addCombo("Preset_Skill4_Downed_Chain", {
        {at = 0, action = "Skill", slot = 4, maxRange = 18},
        {at = 0.34, action = "M1"},
        {at = 0.52, action = "M1"},
        {at = 0.70, action = "M1"},
        {at = 0.88, action = "M1"},
    }, true, false, "NORMAL")
    addCombo("Preset_Airborne_Downslam", m1String(0), false, true, "DOWNSLAM")
    addCombo("Preset_Skill1_Opener", {
        {at = 0, action = "Skill", slot = 1, maxRange = 18},
        {at = 0.34, action = "M1"},
        {at = 0.52, action = "M1"},
        {at = 0.70, action = "M1"},
        {at = 0.88, action = "M1"},
    }, false, false, "NORMAL", "SAITAMA")
    addCombo("Preset_Skill3_Opener", {
        {at = 0, action = "Skill", slot = 3, maxRange = 18},
        {at = 0.34, action = "M1"},
        {at = 0.52, action = "M1"},
        {at = 0.70, action = "M1"},
        {at = 0.88, action = "M1"},
    }, false, false, "NORMAL", "SAITAMA")
    addCombo("Preset_Saitama_Recovery_Uppercut", {
        {at = 0, action = "Skill", slot = 1, maxRange = 18},
        {at = 0.34, action = "M1"},
        {at = 0.52, action = "M1"},
        {at = 0.70, action = "M1"},
        {at = 0.88, action = "M1"},
    }, false, false, "UPPERCUT", "SAITAMA")
    addCombo("Preset_Saitama_Air_Downslam", {
        {at = 0, action = "Skill", slot = 3, maxRange = 18},
        {at = 0.34, action = "M1"},
        {at = 0.52, action = "M1"},
        {at = 0.70, action = "M1"},
        {at = 0.88, action = "M1"},
    }, false, true, "DOWNSLAM", "SAITAMA")
    addCombo("Preset_Saitama_Barrage_Chain", {
        {at = 0, action = "M1"},
        {at = 0.18, action = "M1"},
        {at = 0.36, action = "Skill", slot = 2, maxRange = 12},
        {at = 1.12, action = "M1"},
        {at = 1.30, action = "M1"},
    }, false, false, "NORMAL", "SAITAMA")
    addCombo("Preset_Saitama_Shove_Punish", {
        {at = 0, action = "Skill", slot = 3, maxRange = 12},
        {at = 0.42, action = "M1"},
        {at = 0.60, action = "M1"},
        {at = 0.78, action = "M1"},
        {at = 0.96, action = "M1"},
    }, false, false, "UPPERCUT", "SAITAMA")
    addCombo("Preset_Saitama_ThirdM1_Move4_Extension", {
        {at = 0, action = "Skill", slot = 4, maxRange = 18},
        {at = 0.50, action = "M1"},
        {at = 0.68, action = "M1"},
        {at = 0.86, action = "M1"},
        {at = 1.04, action = "M1"},
    }, false, false, "NORMAL", "SAITAMA", false, {tacticalRole = "PUNISH"})

    addCombo("Preset_Hunter_Move1_Chain", {
        {at = 0, action = "Skill", slot = 1, maxRange = 18},
        {at = 0.60, action = "M1"},
        {at = 0.78, action = "M1"},
        {at = 0.96, action = "M1"},
        {at = 1.14, action = "M1"},
    }, false, false, "NORMAL", "HUNTER")
    addCombo("Preset_Hunter_Move2_Chain", {
        {at = 0, action = "Skill", slot = 2, maxRange = 18},
        {at = 0.62, action = "M1"},
        {at = 0.80, action = "M1"},
        {at = 0.98, action = "M1"},
        {at = 1.16, action = "M1"},
    }, false, false, "NORMAL", "HUNTER")
    addCombo("Preset_Hunter_Move3_Chain", {
        {at = 0, action = "Skill", slot = 3, maxRange = 18},
        {at = 0.38, action = "M1"},
        {at = 0.56, action = "M1"},
        {at = 0.74, action = "M1"},
        {at = 0.92, action = "M1"},
    }, false, false, "NORMAL", "HUNTER")
    addCombo("Preset_Cyborg_Move1_Barrage_Chain", {
        {at = 0, action = "Skill", slot = 1, maxRange = 18},
        {at = 1.84, action = "M1"},
        {at = 2.02, action = "M1"},
        {at = 2.20, action = "M1"},
        {at = 2.38, action = "M1"},
    }, false, false, "NORMAL", "CYBORG")
    addCombo("Preset_Cyborg_Move2_Chain", {
        {at = 0, action = "Skill", slot = 2, maxRange = 18},
        {at = 0.72, action = "M1"},
        {at = 0.90, action = "M1"},
        {at = 1.08, action = "M1"},
        {at = 1.26, action = "M1"},
    }, false, false, "NORMAL", "CYBORG")
    addCombo("Preset_Cyborg_Move3_Chain", {
        {at = 0, action = "Skill", slot = 3, maxRange = 18},
        {at = 0.72, action = "M1"},
        {at = 0.90, action = "M1"},
        {at = 1.08, action = "M1"},
        {at = 1.26, action = "M1"},
    }, false, false, "NORMAL", "CYBORG")
    addCombo("Preset_Cyborg_Move4_Chain", {
        {at = 0, action = "Skill", slot = 4, maxRange = 18},
        {at = 0.72, action = "M1"},
        {at = 0.90, action = "M1"},
        {at = 1.08, action = "M1"},
        {at = 1.26, action = "M1"},
    }, false, false, "NORMAL", "CYBORG")
    addCombo("Preset_Sonic_Move1_Chain", {
        {at = 0, action = "Skill", slot = 1, maxRange = 18},
        {at = 0.72, action = "M1"},
        {at = 0.90, action = "M1"},
        {at = 1.08, action = "M1"},
        {at = 1.26, action = "M1"},
    }, false, false, "NORMAL", "SONIC")
    addCombo("Preset_Sonic_Move2_Chain", {
        {at = 0, action = "Skill", slot = 2, maxRange = 18},
        {at = 0.88, action = "M1"},
        {at = 1.06, action = "M1"},
        {at = 1.24, action = "M1"},
        {at = 1.42, action = "M1"},
    }, false, false, "NORMAL", "SONIC")
    addCombo("Preset_Sonic_Move3_Chain", {
        {at = 0, action = "Skill", slot = 3, maxRange = 18},
        {at = 1.08, action = "M1"},
        {at = 1.26, action = "M1"},
        {at = 1.44, action = "M1"},
        {at = 1.62, action = "M1"},
    }, false, false, "NORMAL", "SONIC")
    addCombo("Preset_Sonic_Move4_Chain", {
        {at = 0, action = "Skill", slot = 4, maxRange = 18},
        {at = 1.00, action = "M1"},
        {at = 1.18, action = "M1"},
        {at = 1.36, action = "M1"},
        {at = 1.54, action = "M1"},
    }, false, false, "NORMAL", "SONIC")

    addDashHitRoute("DashHit_Saitama_S1", "SAITAMA", 1, nil, "NORMAL")
    addDashHitRoute("DashHit_Saitama_S2", "SAITAMA", 2, nil, "NORMAL")
    addDashHitRoute("DashHit_Saitama_S3", "SAITAMA", 3, nil, "UPPERCUT")
    addDashHitRoute("DashHit_Saitama_S4", "SAITAMA", 4, nil, "NORMAL")
    addDashHitRoute("DashHit_Saitama_S1_S2", "SAITAMA", 1, 2, "NORMAL")
    addDashHitRoute("DashHit_Saitama_S2_S3", "SAITAMA", 2, 3, "UPPERCUT")
    addDashHitRoute("DashHit_Saitama_S3_S4", "SAITAMA", 3, 4, "NORMAL")
    addDashHitRoute("DashHit_Saitama_S4_S1", "SAITAMA", 4, 1, "UPPERCUT")

    addDashHitRoute("DashHit_Hunter_S1", "HUNTER", 1, nil, "NORMAL")
    addDashHitRoute("DashHit_Hunter_S2", "HUNTER", 2, nil, "NORMAL")
    addDashHitRoute("DashHit_Hunter_S3", "HUNTER", 3, nil, "UPPERCUT")
    addDashHitRoute("DashHit_Hunter_S1_S2", "HUNTER", 1, 2, "NORMAL")
    addDashHitRoute("DashHit_Hunter_S2_S3", "HUNTER", 2, 3, "UPPERCUT")
    addDashHitRoute("DashHit_Hunter_S3_S1", "HUNTER", 3, 1, "NORMAL")

    addDashHitRoute("DashHit_Cyborg_S1", "CYBORG", 1, nil, "NORMAL")
    addDashHitRoute("DashHit_Cyborg_S2", "CYBORG", 2, nil, "NORMAL")
    addDashHitRoute("DashHit_Cyborg_S3", "CYBORG", 3, nil, "UPPERCUT")
    addDashHitRoute("DashHit_Cyborg_S4", "CYBORG", 4, nil, "NORMAL")
    addDashHitRoute("DashHit_Cyborg_S1_S2", "CYBORG", 1, 2, "NORMAL")
    addDashHitRoute("DashHit_Cyborg_S2_S3", "CYBORG", 2, 3, "UPPERCUT")
    addDashHitRoute("DashHit_Cyborg_S3_S4", "CYBORG", 3, 4, "NORMAL")
    addDashHitRoute("DashHit_Cyborg_S4_S1", "CYBORG", 4, 1, "UPPERCUT")

    addDashHitRoute("DashHit_Sonic_S1", "SONIC", 1, nil, "NORMAL")
    addDashHitRoute("DashHit_Sonic_S2", "SONIC", 2, nil, "NORMAL")
    addDashHitRoute("DashHit_Sonic_S3", "SONIC", 3, nil, "UPPERCUT")
    addDashHitRoute("DashHit_Sonic_S4", "SONIC", 4, nil, "NORMAL")
    addDashHitRoute("DashHit_Sonic_S1_S2", "SONIC", 1, 2, "NORMAL")
    addDashHitRoute("DashHit_Sonic_S2_S3", "SONIC", 2, 3, "UPPERCUT")
    addDashHitRoute("DashHit_Sonic_S3_S4", "SONIC", 3, 4, "NORMAL")
    addDashHitRoute("DashHit_Sonic_S4_S1", "SONIC", 4, 1, "UPPERCUT")

    local function addCharacterVariations(style, slots)
        for _, slot in ipairs(slots) do
            local maxRange = state.getSkillMaxRange(slot)
            addCombo("Variation_" .. style .. "_M1x2_Skill" .. slot .. "_M1x2", {
                {at = 0, action = "M1"},
                {at = 0.18, action = "M1"},
                {at = 0.38, action = "Skill", slot = slot, maxRange = maxRange},
                {at = 0.88, action = "M1"},
                {at = 1.06, action = "M1"},
            }, false, false, "NORMAL", style)
            addCombo("Variation_" .. style .. "_Skill" .. slot .. "_M1x4", {
                {at = 0, action = "Skill", slot = slot, maxRange = maxRange},
                {at = 0.62, action = "M1"},
                {at = 0.80, action = "M1"},
                {at = 0.98, action = "M1"},
                {at = 1.16, action = "M1"},
            }, false, false, "NORMAL", style)
            addCombo("Variation_" .. style .. "_M1x3_Skill" .. slot .. "_M1", {
                {at = 0, action = "M1"},
                {at = 0.18, action = "M1"},
                {at = 0.36, action = "M1"},
                {at = 0.60, action = "Skill", slot = slot, maxRange = maxRange},
                {at = 1.10, action = "M1"},
            }, false, false, "NORMAL", style)
            addCombo("Variation_" .. style .. "_M1_Skill" .. slot .. "_M1x3", {
                {at = 0, action = "M1"},
                {at = 0.22, action = "Skill", slot = slot, maxRange = maxRange},
                {at = 0.78, action = "M1"},
                {at = 0.96, action = "M1"},
                {at = 1.14, action = "M1"},
            }, false, false, "NORMAL", style)
        end

        for firstIndex, firstSlot in ipairs(slots) do
            for secondIndex, secondSlot in ipairs(slots) do
                if firstSlot ~= secondSlot then
                    addCombo("Variation_" .. style .. "_Skill" .. firstSlot .. "_M1x2_Skill" .. secondSlot, {
                        {at = 0, action = "Skill", slot = firstSlot, maxRange = state.getSkillMaxRange(firstSlot)},
                        {at = 0.70, action = "M1"},
                        {at = 0.88, action = "M1"},
                        {at = 1.15, action = "Skill", slot = secondSlot, maxRange = state.getSkillMaxRange(secondSlot)},
                        {at = 1.70, action = "M1"},
                    }, false, false, "NORMAL", style)
                    addCombo("Variation_" .. style .. "_M1_Skill" .. firstSlot .. "_M1_Skill" .. secondSlot, {
                        {at = 0, action = "M1"},
                        {at = 0.22, action = "Skill", slot = firstSlot, maxRange = state.getSkillMaxRange(firstSlot)},
                        {at = 0.88, action = "M1"},
                        {at = 1.08, action = "Skill", slot = secondSlot, maxRange = state.getSkillMaxRange(secondSlot)},
                        {at = 1.65, action = "M1"},
                    }, false, false, "NORMAL", style)
                end
            end
        end
    end

    addCharacterVariations("SAITAMA", {1, 2, 3, 4})
    addCharacterVariations("HUNTER", {1, 2, 3})
    addCharacterVariations("CYBORG", {1, 2, 3, 4})
    addCharacterVariations("SONIC", {1, 2, 3, 4})

    local function appendM1s(actions, startAt, count, gap)
        gap = gap or 0.18
        for index = 1, count do
            table.insert(actions, {
                at = startAt + (index - 1) * gap,
                action = "M1",
            })
        end
        return startAt + count * gap
    end

    local function appendM1Chain(actions, startAt, finisher, gap)
        gap = gap or 0.18
        appendM1s(actions, startAt, 3, gap)
        table.insert(actions, {
            at = startAt + gap * 3,
            action = "M1",
            finisher = finisher or "NORMAL",
        })
        return startAt + gap * 4
    end

    local function appendSkill(actions, at, slot, options)
        options = options or {}
        local maxRange = state.getSkillMaxRange(slot)
        local action = {
            at = at,
            action = "Skill",
            slot = slot,
            maxRange = maxRange < math.huge and maxRange or nil,
            resetM1Chain = options.resetM1Chain == true,
            fastFollowup = options.fastFollowup == true,
            avoidTargetState = options.avoidTargetState,
        }
        table.insert(actions, action)
        return at + (options.gap or 0.68)
    end

    local function appendDash(actions, at, direction, options)
        options = options or {}
        table.insert(actions, {
            at = at,
            action = "Dash",
            direction = direction,
            onlyIfRangeAbove = options.onlyIfRangeAbove,
        })
        return at + (options.gap or 0.62)
    end

    local function appendForcedDownslam(actions, at)
        table.insert(actions, {
            at = at,
            action = "M1",
            finisher = "DOWNSLAM",
            forceFinisher = true,
            fastFollowup = true,
        })
        return at + 0.55
    end

    local function appendForcedUppercut(actions, at)
        table.insert(actions, {
            at = at,
            action = "M1",
            finisher = "UPPERCUT",
            forceFinisher = true,
            fastFollowup = true,
        })
        return at + 0.55
    end

    local function appendShoveTech(actions, at, resetAfter)
        table.insert(actions, {
            at = at,
            action = "Skill",
            slot = 3,
            maxRange = state.getSkillMaxRange(3),
            fastFollowup = true,
        })
        table.insert(actions, {
            at = at + 0.04,
            action = "M1",
            fastFollowup = true,
            resetM1Chain = resetAfter == true,
        })
        return at + 0.52
    end

    local actions = {}
    local time = appendM1Chain(actions, 0, "DOWNSLAM")
    time = appendSkill(actions, time + 0.30, 2, {resetM1Chain = true, gap = 0.95})
    time = appendForcedDownslam(actions, time)
    time = appendSkill(actions, time + 0.22, 4, {resetM1Chain = true, gap = 0.72})
    time = appendDash(actions, time, "AdaptiveSide")
    time = appendShoveTech(actions, time, true)
    time = appendM1Chain(actions, time + 0.12, "UPPERCUT")
    appendSkill(actions, time + 0.20, 1, {avoidTargetState = "downed"})
    addCombo("Reference_THEBESTRIZZLER_DoubleDownslam_ShoveTech", actions, false, false, "NORMAL", "SAITAMA", false, {tacticalRole = "PUNISH"})

    actions = {}
    time = appendM1s(actions, 0, 3)
    time = appendSkill(actions, time + 0.30, 2, {resetM1Chain = true, gap = 0.76})
    time = appendForcedUppercut(actions, time)
    time = appendSkill(actions, time + 0.24, 4, {resetM1Chain = true, gap = 0.72})
    time = appendDash(actions, time, "Forward")
    time = appendM1Chain(actions, time, "UPPERCUT")
    appendSkill(actions, time + 0.20, 1, {avoidTargetState = "downed"})
    addCombo("Reference_AverageDefenseAttorney_ConsecutivePunches_Catch", actions, false, false, "NORMAL", "SAITAMA", false, {tacticalRole = "PUNISH"})

    actions = {}
    time = appendShoveTech(actions, 0, true)
    time = appendDash(actions, time + 0.10, "Forward")
    time = appendM1Chain(actions, time, "DOWNSLAM")
    time = appendSkill(actions, time + 0.26, 2, {gap = 0.92})
    time = appendForcedDownslam(actions, time)
    time = appendSkill(actions, time + 0.22, 4, {resetM1Chain = true, gap = 0.72})
    time = appendM1Chain(actions, time, "UPPERCUT")
    time = appendDash(actions, time + 0.10, "Forward")
    time = appendM1Chain(actions, time, "UPPERCUT")
    appendSkill(actions, time + 0.20, 1, {avoidTargetState = "downed"})
    addCombo("Reference_GhostKiller0_ShoveDash_DoubleDownslam", actions, false, false, "NORMAL", "SAITAMA", false, {tacticalRole = "PUNISH"})

    actions = {}
    time = appendM1s(actions, 0, 3)
    time = appendSkill(actions, time + 0.26, 2, {resetM1Chain = true, gap = 0.90})
    time = appendForcedDownslam(actions, time)
    time = appendSkill(actions, time + 0.20, 4, {resetM1Chain = true, gap = 0.72})
    time = appendDash(actions, time, "AdaptiveSide")
    time = appendM1s(actions, time + 0.16, 3)
    time = appendSkill(actions, time + 0.08, 3, {resetM1Chain = true, gap = 0.60})
    time = appendDash(actions, time, "Forward")
    time = appendM1Chain(actions, time, "UPPERCUT")
    appendSkill(actions, time + 0.20, 1, {avoidTargetState = "downed"})
    addCombo("Reference_TheReturn111_HoneyBadger", actions, false, false, "NORMAL", "SAITAMA", false, {tacticalRole = "PUNISH"})

    actions = {}
    time = appendM1Chain(actions, 0, "UPPERCUT")
    time = appendSkill(actions, time + 0.18, 3, {resetM1Chain = true, gap = 0.58})
    time = appendDash(actions, time, "AdaptiveSide")
    time = appendM1Chain(actions, time, "DOWNSLAM")
    time = appendSkill(actions, time + 0.24, 2, {gap = 0.88})
    time = appendForcedDownslam(actions, time)
    time = appendSkill(actions, time + 0.22, 4, {resetM1Chain = true, gap = 0.72})
    time = appendDash(actions, time, "AdaptiveSide")
    appendSkill(actions, time + 0.18, 1, {avoidTargetState = "downed"})
    addCombo("Reference_Murikkamikadze_MiniUppercut_DoubleDownslam", actions, false, false, "NORMAL", "SAITAMA", false, {tacticalRole = "PUNISH"})

    actions = {}
    time = appendM1Chain(actions, 0, "DOWNSLAM")
    time = appendSkill(actions, time + 0.22, 4, {resetM1Chain = true, gap = 0.72})
    time = appendDash(actions, time, "Forward")
    time = appendM1s(actions, time, 3)
    time = appendSkill(actions, time + 0.24, 2, {resetM1Chain = true, gap = 0.78})
    time = appendForcedUppercut(actions, time)
    time = appendShoveTech(actions, time + 0.20, true)
    time = appendDash(actions, time + 0.08, "Forward")
    time = appendM1s(actions, time, 3)
    appendSkill(actions, time + 0.18, 1, {avoidTargetState = "downed"})
    addCombo("Reference_Nuqueiira_UppercutDash_ShoveTech", actions, false, false, "NORMAL", "SAITAMA", false, {tacticalRole = "PUNISH"})

    actions = {}
    time = appendM1s(actions, 0, 3)
    time = appendShoveTech(actions, time + 0.10, true)
    time = appendDash(actions, time + 0.08, "AdaptiveSide")
    time = appendSkill(actions, time + 0.08, 2, {resetM1Chain = true, gap = 0.68})
    appendForcedDownslam(actions, time)
    addCombo("Reference_Bloxodes_DoubleShoveDownslam", actions, false, false, "NORMAL", "SAITAMA", false, {tacticalRole = "PUNISH"})

    actions = {}
    time = appendM1Chain(actions, 0, "DOWNSLAM")
    time = appendSkill(actions, time + 0.26, 2, {gap = 0.92})
    time = appendForcedDownslam(actions, time)
    time = appendSkill(actions, time + 0.22, 4, {resetM1Chain = true, gap = 0.72})
    time = appendDash(actions, time, "Forward")
    time = appendM1Chain(actions, time, "UPPERCUT")
    time = appendSkill(actions, time + 0.24, 3, {resetM1Chain = true, gap = 0.60})
    time = appendDash(actions, time, "AdaptiveSide")
    time = appendDash(actions, time + 0.10, "Forward")
    time = appendM1Chain(actions, time, "UPPERCUT")
    appendSkill(actions, time + 0.20, 1, {avoidTargetState = "downed"})
    addCombo("Reference_Sonic_superstars3292_DoubleDownslam_Uppercatch", actions, false, false, "NORMAL", "SAITAMA", false, {tacticalRole = "PUNISH"})

    actions = {}
    time = appendM1Chain(actions, 0, "DOWNSLAM")
    appendSkill(actions, time + 0.22, 3, {fastFollowup = true, gap = 0.80})
    addCombo("Reference_Idontlikeforcedcaps_Awakening_SeriousPunch", actions, false, false, "NORMAL", "SAITAMA", false, {
        ultimateOnly = true,
        ultimateSlot = 3,
        tacticalRole = "ULTIMATE_PUNISH",
    })

    actions = {}
    time = appendDash(actions, 0, "Forward", {onlyIfRangeAbove = 13, gap = 0.58})
    time = appendM1s(actions, time, 3)
    time = appendSkill(actions, time + 0.24, 2, {resetM1Chain = true, gap = 0.72})
    time = appendShoveTech(actions, time, true)
    time = appendDash(actions, time + 0.08, "AdaptiveSide")
    time = appendSkill(actions, time, 4, {resetM1Chain = true, gap = 0.72})
    time = appendM1Chain(actions, time, "UPPERCUT")
    appendSkill(actions, time + 0.20, 1, {avoidTargetState = "downed"})
    addCombo("Reference_Idontlikeforcedcaps_RagdollShove_Extension", actions, false, false, "NORMAL", "SAITAMA", false, {tacticalRole = "PUNISH"})

    addCombo("Ultimate_Evasive_Downslam_Omni", {
        {at = 0, action = "M1"},
        {at = 0.18, action = "M1"},
        {at = 0.36, action = "M1"},
        {at = 0.42, action = "JumpDown"},
        {at = 0.54, action = "JumpUp"},
        {at = 0.66, action = "M1"},
        {at = 1.12, action = "Skill", slot = 4, maxRange = 24},
    }, false, true, "DOWNSLAM", "SAITAMA", false, {ultimateOnly = true, requiresEnemyEvasive = true, ultimateSlot = 4, tacticalRole = "ULTIMATE_PUNISH"})
    addCombo("Ultimate_Evasive_Downslam_TableFlip", {
        {at = 0, action = "M1"},
        {at = 0.18, action = "M1"},
        {at = 0.36, action = "M1"},
        {at = 0.42, action = "JumpDown"},
        {at = 0.54, action = "JumpUp"},
        {at = 0.66, action = "M1"},
        {at = 1.12, action = "Skill", slot = 2, maxRange = 24},
    }, false, true, "DOWNSLAM", "SAITAMA", false, {ultimateOnly = true, requiresEnemyEvasive = true, ultimateSlot = 2, tacticalRole = "ULTIMATE_PUNISH"})

    local guardBreakRoute = getComboByName("Preset_Skill4_Downed_Chain")
    if guardBreakRoute then guardBreakRoute.tacticalRole = "GUARD_BREAK" end
    local recoveryRoute = getComboByName("Preset_Saitama_Recovery_Uppercut")
    if recoveryRoute then recoveryRoute.tacticalRole = "PUNISH" end
    local airRoute = getComboByName("Preset_Saitama_Air_Downslam")
    if airRoute then airRoute.tacticalRole = "AIR_CONTROL" end

    state.log("BUILT-IN COMBOS | loaded " .. tostring(#state.learnedCombos) .. " total combos including Saitama, Hero Hunter, Cyborg, Sonic, grounded, airborne, and skill routes")
end

state.ensureBuiltInCombos()
scheduleFeedbackSave()

;(function()
    if not state.comboLab.enabled then return end

    local _, untested = countComboLabCandidates()
    for _ = untested + 1, config.comboLabSeedOnStartup do
        generateComboLabCandidate()
    end

    if config.groundedComboEnabled then
        local hasSkill2 = false
        local hasSkill4 = false

        for _, combo in ipairs(state.learnedCombos) do
            if combo.labCandidate and combo.groundedOnly then
                for _, action in ipairs(combo.actions) do
                    if action.action == "Skill" and action.slot == 2 then
                        hasSkill2 = true
                    elseif action.action == "Skill" and action.slot == 4 then
                        hasSkill4 = true
                    end
                end
            end
        end

        if not hasSkill2 then
            generateComboLabCandidate(2)
        end
        if not hasSkill4 then
            generateComboLabCandidate(4)
        end
    end
end)()

createFeedbackUI()
if not state.verifySavedGitHubToken() then
    task.delay(1.25, function()
        if not state.destroyed and state.openGitHubSettings then
            state.openGitHubSettings()
        end
    end)
end
bindLocalDamageSignals(localPlayer.Character)
state.characterAddedConn = localPlayer.CharacterAdded:Connect(bindLocalDamageSignals)

state.inputConn = UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Keyboard then
        local name = input.KeyCode.Name

        if name == "O" then
            state.destroyScript()
            return
        end

        if state.isTextBoxFocused() then return end

        if name == "T" then
            if not state.physicalKeys[name] then
                state.physicalKeys[name] = true
                state.hardTraining.toggle()
            end
            return
        end

        local injectedRecently = os.clock() - (state.lastAIKeyAt[name] or -math.huge) < 0.22
        if not injectedRecently and (skillSlots[name] or name == "Q" or name == "F" or name == "Space") then
            state.noteCombatActivity()
        end

        if movementKeys[name] then
            state.movementHeld[name] = true

            if not injectedRecently then
                state.manualMovementKeys[name] = true
                state.lastMovementIntent = state.getMovementIntent()
                yieldToPlayerMovement()
            end
        elseif name == "F" and not injectedRecently then
            state.manualBlockHeld = true
        elseif name == "Space" and not injectedRecently then
            yieldToPlayerMovement()
        end

        if state.physicalKeys[name] then return end
        state.physicalKeys[name] = true

        if state.hardTraining.recording and not injectedRecently then
            if movementKeys[name] then
                state.hardTraining.recordEvent("MoveDown", {key = name})
            elseif name == "Space" then
                state.hardTraining.recordEvent("JumpDown")
            elseif skillSlots[name] then
                state.hardTraining.recordEvent("Skill", {slot = skillSlots[name]})
            elseif name == "Q" then
                local direction = state.movementHeld.A and "Left"
                    or state.movementHeld.D and "Right"
                    or state.movementHeld.S and "Back"
                    or "Forward"
                state.hardTraining.recordEvent("Dash", {direction = direction})
            elseif name == "F" then
                state.hardTraining.recordEvent("BlockDown")
            elseif name == "Y" then
                state.hardTraining.recordEvent("CameraLock", {enabled = not state.cameraLock})
            elseif name ~= "O" and name ~= "M" and name ~= "R" and name ~= "L" and name ~= "RightShift" then
                state.hardTraining.recordEvent("KeyDown", {key = name})
            end
        end

        if name == "M" then
            state.enabled = not state.enabled

            if not state.enabled then
                cancelAutomation()
                state.log("AI DISABLED")
            else
                state.log("AI ENABLED")
            end
            return
        end

        if name == "RightShift" then
            if state.gui then
                state.gui.Enabled = not state.gui.Enabled
            end
            return
        end

        if name == "R" then
            toggleRecording()
            return
        end

        if name == "Y" then
            state.setCameraLock(not state.cameraLock)
            return
        end

        if name == "L" then
            state.setComboLabEnabled(not state.comboLab.enabled)
            return
        end

        if skillSlots[name] and not injectedRecently then
            local slot = skillSlots[name]
            state.cooldowns[slot] = os.clock() + config.skillCooldowns[slot]
            state.lastAnySkillAt = os.clock()
            if not state.recording and not state.hardTraining.recording then
                state.captureManualComboAction("Skill", {slot = slot})
            end
        elseif name == "Space" and not injectedRecently and not state.recording and not state.hardTraining.recording then
            state.captureManualComboAction("JumpDown")
        elseif name == "Q" and not injectedRecently and not state.recording and not state.hardTraining.recording then
            local direction = state.movementHeld.A and "Left"
                or state.movementHeld.D and "Right"
                or state.movementHeld.S and "Back"
                or "Forward"
            state.captureManualComboAction("Dash", {direction = direction})
        end

        if not state.recording then return end

        if name == "Space" then
            if not state.recordedSpace then
                state.recordedSpace = true
                recordAction("JumpDown")
            end
        elseif skillSlots[name] then
            recordAction("Skill", {
                slot = skillSlots[name],
            })
        elseif name == "Q" then
            local now = os.clock()

            if now - state.lastRecordedDash >= config.dashDuplicateWindow then
                local direction = "Forward"

                if state.movementHeld.A then
                    direction = "Left"
                elseif state.movementHeld.D then
                    direction = "Right"
                elseif state.movementHeld.S then
                    direction = "Back"
                end

                recordAction("Dash", {
                    direction = direction,
                })

                state.lastRecordedDash = now
            end
        end

    elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
        if state.isTextBoxFocused() then return end
        if not state.injectedMouseDown and not state.mouseClickFallback
            and os.clock() - (state.lastAIMouseAt or -math.huge) > 0.22 then
            state.noteCombatActivity()
        end
        if state.hardTraining.recording and not state.injectedMouseDown and not state.mouseClickFallback
            and os.clock() - (state.lastAIMouseAt or -math.huge) > 0.22 then
            local humanoid = state.getHumanoid(localPlayer.Character)
            local root = state.getRoot(localPlayer.Character)
            local airborne = humanoid ~= nil and (
                humanoid.FloorMaterial == Enum.Material.Air
                or humanoid:GetState() == Enum.HumanoidStateType.Jumping
                or humanoid:GetState() == Enum.HumanoidStateType.Freefall
                or root ~= nil and root.AssemblyLinearVelocity.Y > 1
            )
            state.hardTraining.recordEvent("M1", {
                spaceHeld = state.physicalKeys.Space == true,
                airborne = airborne,
            })
        end
        if not state.recording then
            if not state.injectedMouseDown and not state.mouseClickFallback
                and os.clock() - (state.lastAIMouseAt or -math.huge) > 0.22
                and not state.hardTraining.recording then
                local humanoid = state.getHumanoid(localPlayer.Character)
                local root = state.getRoot(localPlayer.Character)
                local airborne = humanoid ~= nil and (
                    humanoid.FloorMaterial == Enum.Material.Air
                    or humanoid:GetState() == Enum.HumanoidStateType.Jumping
                    or humanoid:GetState() == Enum.HumanoidStateType.Freefall
                    or root ~= nil and root.AssemblyLinearVelocity.Y > 1
                )
                state.captureManualComboAction("M1", {
                    spaceHeld = state.physicalKeys.Space == true,
                    airborne = airborne,
                })
            end
            return
        end

        local humanoid = state.getHumanoid(localPlayer.Character)
        local root = state.getRoot(localPlayer.Character)
        local airborne = humanoid ~= nil and (
            humanoid.FloorMaterial == Enum.Material.Air
            or humanoid:GetState() == Enum.HumanoidStateType.Jumping
            or humanoid:GetState() == Enum.HumanoidStateType.Freefall
            or root ~= nil and root.AssemblyLinearVelocity.Y > 1
        )

        recordAction("M1", {
            spaceHeld = state.physicalKeys.Space == true,
            airborne = airborne,
        })
    end
end)

state.inputEndedConn = UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.Thumbstick1 then
        state.gamepadMoveVector = Vector2.zero
        state.manualMovementUntil = os.clock() + config.manualMovementGrace
        return
    end

    if input.UserInputType ~= Enum.UserInputType.Keyboard then
        return
    end

    local name = input.KeyCode.Name
    if state.hardTraining.recording then
        if movementKeys[name] then
            state.hardTraining.recordEvent("MoveUp", {key = name})
        elseif name == "Space" then
            state.hardTraining.recordEvent("JumpUp")
        elseif name == "F" then
            state.hardTraining.recordEvent("BlockUp")
        elseif name ~= "O" and name ~= "M" and name ~= "R" and name ~= "L" and name ~= "RightShift" and name ~= "T" and name ~= "Y" and not skillSlots[name] and name ~= "Q" then
            state.hardTraining.recordEvent("KeyUp", {key = name})
        end
    end
    state.physicalKeys[name] = nil

    local injectedRecently = os.clock() - (state.lastAIKeyAt[name] or -math.huge) < 0.22

    if name == "F" and not injectedRecently then
        state.manualBlockHeld = false
        state.manualBlockReleaseAt = 0
    end

    if movementKeys[name] then
        state.movementHeld[name] = nil

        if state.manualMovementKeys[name] then
            state.manualMovementKeys[name] = nil
            state.lastMovementIntent = state.getMovementIntent()
            state.manualMovementUntil = os.clock() + config.manualMovementGrace
        elseif not injectedRecently then
            state.manualMovementUntil = os.clock() + config.manualMovementGrace
        end
    elseif name == "Space" and not injectedRecently then
        state.manualMovementUntil = os.clock() + config.manualMovementGrace
    end

    if name == "Space" and not injectedRecently and not state.recording and not state.hardTraining.recording then
        state.captureManualComboAction("JumpUp")
    end

    if state.recording and name == "Space" and state.recordedSpace then
        state.recordedSpace = false
        recordAction("JumpUp")
    end
end)

state.inputChangedConn = UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        if not state.isTextBoxFocused() then
            state.manualCameraUntil = os.clock() + config.manualCameraGrace
        end
    elseif input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.Thumbstick1 then
        state.gamepadMoveVector = Vector2.new(input.Position.X, input.Position.Y)
        state.lastMovementIntent = state.getMovementIntent()

        if state.gamepadMoveVector.Magnitude >= config.gamepadMoveDeadzone then
            yieldToPlayerMovement()
        else
            state.manualMovementUntil = os.clock() + config.manualMovementGrace
        end
    end
end)

state.lastCameraUpdate = 0

state.cameraBindSuccess = pcall(function()
    RunService:BindToRenderStep(
        "SaitamaAIv29_11_19CameraLock",
        Enum.RenderPriority.Camera.Value + 1,
        function(deltaTime)
            local now = os.clock()
            local navigation = state.navigation
            local dashTarget = state.dashTarget
            local activeTarget = state.busy and state.comboTarget or state.target
            local comboCameraActive = state.busy and state.comboTarget == activeTarget
            if state.shiftLockEnabled and not comboCameraActive and not state.busy then
                state.setShiftLock(false)
            end
            local cameraLockSuppressed = now < state.cameraLockPauseUntil
                and (not state.cameraLockPauseTarget or state.cameraLockPauseTarget == activeTarget or state.cameraLockPauseTarget == dashTarget)
            if cameraLockSuppressed and not comboCameraActive or state.destroyed or state.hardTraining.recording
                or state.isLocalRagdolled() or state.isLocalRagdollRecovering() then return end
            local dashTrackingActive = now <= state.dashTrackingUntil and state.targetAlive(dashTarget)
            local runSteeringActive = config.autoRun and state.sprintHeld and state.approaching
                and (state.navigationMode == "DIRECT" or state.navigationMode == "PATHFINDING" or state.navigationMode == "COMPUTING")
            if not state.cameraLock and not runSteeringActive and not dashTrackingActive and not comboCameraActive then return end
            if not dashTrackingActive and now - state.lastCameraUpdate < 0.015 then return end
            state.lastCameraUpdate = now

            if now < state.manualCameraUntil and not dashTrackingActive and not comboCameraActive then return end

            local camera = Workspace.CurrentCamera
            if not camera then return end

            local aimPosition
            if dashTrackingActive then
                local targetRoot = state.getRoot(dashTarget.Character)
                if not targetRoot then return end
                local leadTime = state.dashIntent == "DODGE" and 0.07 or state.dashAimLeadTime or config.dashCameraLeadTime
                aimPosition = state.getPredictedTargetPosition(dashTarget, leadTime, true) or targetRoot.Position

                local ownRoot = state.getRoot(localPlayer.Character)
                if ownRoot and state.dashIntent ~= "GUARD_FLANK" then
                    local facePosition = Vector3.new(aimPosition.X, ownRoot.Position.Y, aimPosition.Z)
                    if (facePosition - ownRoot.Position).Magnitude > 0.05 then
                        ownRoot.CFrame = CFrame.lookAt(ownRoot.Position, facePosition)
                    end
                end
            elseif runSteeringActive then
                if state.navigationMode == "PATHFINDING" then
                    local waypoint = navigation.waypoints[navigation.waypointIndex]
                    aimPosition = waypoint and waypoint.Position or navigation.lastGoal
                else
                    aimPosition = navigation.lastGoal
                end
            end

            if not aimPosition then
                local target = state.busy and state.comboTarget or state.target
                if not state.targetAlive(target) then return end
                local targetRoot = state.getRoot(target.Character)
                if not targetRoot then return end
                aimPosition = state.getPredictedTargetPosition(target, 0.14, true) or targetRoot.Position
            end

            local desired
            desired = CFrame.lookAt(camera.CFrame.Position, aimPosition)
            local frameDelta = math.clamp(tonumber(deltaTime) or 1 / 60, 1 / 240, 1 / 20)
            local trackingSpeed = dashTrackingActive and config.dashCameraTrackSpeed or config.cameraTrackSpeed
            local alpha = 1 - math.exp(-trackingSpeed * frameDelta)
            camera.CFrame = camera.CFrame:Lerp(desired, alpha)
            if comboCameraActive and state.shiftLockEnabled then
                local ownRoot = state.getRoot(localPlayer.Character)
                local cameraLook = Vector3.new(camera.CFrame.LookVector.X, 0, camera.CFrame.LookVector.Z)
                if ownRoot and cameraLook.Magnitude > 0.05 then
                    ownRoot.CFrame = CFrame.lookAt(ownRoot.Position, ownRoot.Position + cameraLook.Unit)
                end
            end
        end
    )
end)

if state.cameraBindSuccess then
    state.cameraBound = true
end

state.conn = RunService.Heartbeat:Connect(function(deltaTime)
    local now = os.clock()

    if now - state.lastFlush >= config.webhookFlushInterval then
        state.lastFlush = now
        flushWebhook()
    end

    if state.destroyed then return end

    if state.busy and state.busySince and now - state.busySince > config.busyWatchdogTimeout
        and not state.hardTraining.playing and not state.observedPlayback.playing then
        state.log("COMBAT STALL RECOVERY | clearing a stuck attack sequence")
        cancelAutomation()
        state.nextComboAllowedAt = now + 0.10
    end

    if not state.enabled or state.recording or state.hardTraining.recording then
        return
    end

    state.trackingAccumulator += deltaTime
    if state.trackingAccumulator >= config.trackingInterval then
        local trackingTarget = state.busy and state.targetAlive(state.comboTarget) and state.comboTarget or state.target
        if trackingTarget and state.targetAlive(trackingTarget) then
            state.updateTargetTracking(trackingTarget, state.trackingAccumulator)
        elseif state.targetTracking and not state.targetAlive(state.targetTracking.target) then
            state.targetTracking = nil
        end
        state.trackingAccumulator %= config.trackingInterval
    end

    state.aiAccumulator += deltaTime
    if state.aiAccumulator < config.aiUpdateInterval then
        return
    end
    state.aiAccumulator %= config.aiUpdateInterval

    local decisionStartedAt = os.clock()
    local threatScanStartedAt = decisionStartedAt
    scanNearbyThreats()
    local threatScanDuration = os.clock() - threatScanStartedAt

    local target
    local distance

    if state.busy and state.targetAlive(state.comboTarget) then
        target = state.comboTarget
        distance = state.distTo(target)
    else
        if now >= state.nextTargetScanAt or state.cachedTarget and not state.targetAlive(state.cachedTarget) then
            state.cachedTarget = nil
            state.cachedTarget = state.findTarget()
            state.nextTargetScanAt = now + config.targetSelectionInterval
        end
        target = state.cachedTarget
        distance = target and state.distTo(target) or math.huge
    end

    if state.closeAfterMissTarget and state.closeAfterMissTarget ~= target then
        state.closeAfterMissTarget = nil
        state.closeAfterMissUntil = 0
    end

    if state.aggroTarget and not state.targetAlive(state.aggroTarget) then
        state.aggroTarget = nil
    end
    if state.lockedTarget and not state.targetAlive(state.lockedTarget) then
        state.lockedTarget = nil
    end
    local lockedId = state.lockedTarget and state.getTargetId(state.lockedTarget)
    local lockedUnreachableUntil = lockedId and (state.unreachableTargets[lockedId] or 0) or 0
    if target and (not state.lockedTarget or not state.targetAlive(state.lockedTarget) or now < lockedUnreachableUntil) then
        state.lockedTarget = target
    end

    local targetChanged = state.target ~= target
    if targetChanged then
        state.targetTracking = nil
        state.targetStunCacheTarget = nil
        state.targetStunCacheAt = 0
        state.targetStunCacheValue = false
        state.targetStunCacheReason = "target changed"
        state.targetAttackInfo = nil
        state.targetDodging = false
        state.targetDodgeUntil = 0
        state.attackCueUntil = 0
        state.lastTargetAttacking = false
        state.lastScannedTarget = nil
    end
    state.target = target
    bindTargetAttackEvents(target)
    if targetChanged and target and state.targetAlive(target) then
        state.updateTargetTracking(target, config.aiUpdateInterval)
    end

    local tickStartedAt = os.clock()
    local success, errorMessage = xpcall(function()
        tickAI(target, distance or math.huge)
    end, function(err)
        if debug and debug.traceback then
            return debug.traceback(tostring(err), 2)
        end
        return tostring(err)
    end)

    local tickDuration = os.clock() - tickStartedAt
    local decisionDuration = os.clock() - decisionStartedAt
    if decisionDuration >= 0.025 and os.clock() - state.lastPerfWarningAt >= 3 then
        state.lastPerfWarningAt = os.clock()
        state.log(string.format(
            "PERFORMANCE SPIKE | total=%.1fms | tickAI=%.1fms | threatScan=%.1fms | players=%d | combos=%d | nav=%s",
            decisionDuration * 1000,
            tickDuration * 1000,
            threatScanDuration * 1000,
            #Players:GetPlayers(),
            #state.learnedCombos,
            tostring(state.navigationMode)
        ))
    end

    if not success then
        state.log("AI ERROR:\n" .. tostring(errorMessage))
    end
end)

state.getMoveStateReport = function(comboName)
    local source = state.attackStats
    local scope = "ALL MOVES"

    if comboName then
        local combo = getComboByName(tostring(comboName))
        if not combo then
            state.log("MOVE STATE REPORT FAILED | combo not found: " .. tostring(comboName))
            return {}
        end
        source = type(combo.actionStats) == "table" and combo.actionStats or {}
        scope = combo.name
    end

    local report = {}

    for moveName, metric in pairs(source) do
        local dimensions = type(metric.victimStates) == "table" and metric.victimStates or {}
        for dimension, states in pairs(dimensions) do
            for stateName, bucket in pairs(states) do
                local attempts = tonumber(bucket.attempts) or 0
                local hits = tonumber(bucket.hits) or 0
                local misses = tonumber(bucket.misses) or 0
                local damage = tonumber(bucket.damage) or 0

                table.insert(report, {
                    move = moveName,
                    dimension = dimension,
                    victimState = stateName,
                    attempts = attempts,
                    hits = hits,
                    misses = misses,
                    damage = damage,
                    hitRate = attempts > 0 and hits / attempts or 0,
                    averageDamage = attempts > 0 and damage / attempts or 0,
                })
            end
        end
    end

    table.sort(report, function(a, b)
        if a.move == b.move then
            if a.dimension == b.dimension then
                return a.victimState < b.victimState
            end
            return a.dimension < b.dimension
        end
        return a.move < b.move
    end)

    return report, scope
end

state.printMoveStateReport = function(comboName)
    local report, scope = state.getMoveStateReport(comboName)
    state.log("MOVE VS VICTIM STATE REPORT | " .. tostring(scope))

    if #report == 0 then
        state.log("NO STATE-SPECIFIC MOVE RESULTS YET | attacks must receive hit or miss resolution")
        return report
    end

    for _, entry in ipairs(report) do
        state.log(string.format("MOVE STATE | move=%s | %s=%s | attempts=%d | hits=%d | misses=%d | hitRate=%.1f%% | damage=%.1f | avgDamage=%.1f",
            entry.move,
            entry.dimension,
            entry.victimState,
            entry.attempts,
            entry.hits,
            entry.misses,
            entry.hitRate * 100,
            entry.damage,
            entry.averageDamage
        ))
    end

    return report
end

state.getTrackingReport = function()
    local target = state.busy and state.targetAlive(state.comboTarget) and state.comboTarget or state.target
    local tracking = target and state.getTargetTracking(target)
    local profile = target and state.opponentProfiles[state.getTargetProfileKey(target)]
    local targetRoot = target and state.getRoot(target.Character)
    local report = {
        target = target and target.Name or "none",
        targetType = state.getTargetType(target),
        distance = target and state.distTo(target) or math.huge,
        trackingActive = tracking ~= nil,
        confidence = tracking and tracking.confidence or 0,
        speed = tracking and tracking.horizontalSpeed or 0,
        radialSpeed = tracking and tracking.radialSpeed or 0,
        lateralSpeed = tracking and tracking.lateralSpeed or 0,
        movement = tracking and tracking.movement or "UNKNOWN",
        predictionTime = tracking and tracking.predictionTime or 0,
        predictedPosition = tracking and tracking.predictedPosition or (targetRoot and targetRoot.Position),
        retreatTendency = profile and profile.retreating or 0,
        strafeTendency = profile and profile.strafing or 0,
        blockTendency = profile and profile.blocking or 0,
        airborneTendency = profile and profile.airborne or 0,
        movementSamples = profile and profile.movementSamples or 0,
        movementPrediction = profile and profile.predictedMovementState or "UNKNOWN",
        movementPredictionConfidence = profile and profile.movementPredictionConfidence or 0,
        movementReversalRate = profile and profile.movementReversalRate or 0,
        movementJumpCount = profile and profile.movementJumpCount or 0,
        movementJumpInterval = profile and profile.movementJumpInterval or 0,
        movementFacing = profile and profile.movementFacing or "UNKNOWN",
        targetSwitches = state.targetSwitchCount,
        nearbyThreats = state.teamThreatCount,
        teamPressure = state.teamPressure,
        nearestThreatDistance = state.teamNearestDistance,
    }
    return report
end

state.printTrackingReport = function()
    local report = state.getTrackingReport()
    state.log(string.format(
        "TRACKING | target=%s | type=%s | active=%s | movement=%s | speed=%.1f | radial=%.1f | lateral=%.1f | confidence=%.0f%% | lead=%.2fs | retreat=%.0f%% | strafe=%.0f%% | block=%.0f%% | switches=%d | threats=%d | teamPressure=%.2f | nearestThreat=%.1f",
        report.target,
        report.targetType,
        tostring(report.trackingActive),
        report.movement,
        report.speed,
        report.radialSpeed,
        report.lateralSpeed,
        report.confidence * 100,
        report.predictionTime,
        report.retreatTendency * 100,
        report.strafeTendency * 100,
        report.blockTendency * 100,
        report.targetSwitches,
        report.nearbyThreats,
        report.teamPressure,
        report.nearestThreatDistance
    ))
    return report
end

state.getCombatBrainReport = function()
    local target = state.busy and state.targetAlive(state.comboTarget) and state.comboTarget or state.target
    local profile = target and state.opponentProfiles[state.getTargetProfileKey(target)]
    local attackInfo = state.targetAttackInfo

    return {
        target = target and target.Name or "none",
        strategy = state.opponentStrategy,
        strategyReason = state.opponentStrategyReason,
        combatState = state.combatState,
        personality = config.combatPersonality,
        aggression = config.aggressionLevel,
        attackCue = state.targetAttacking == true,
        attackSource = attackInfo and attackInfo.source or "NONE",
        attackIdentifier = attackInfo and attackInfo.identifier or "NONE",
        attackConfidence = attackInfo and attackInfo.confidence or 0,
        timeToImpact = attackInfo and attackInfo.timeToImpact or nil,
        detectedAttacks = state.attackRecognition.detected,
        animationCues = state.attackRecognition.animationCues,
        attributeCues = state.attackRecognition.attributeCues,
        genericCues = state.attackRecognition.genericCues,
        localHitsDuringCue = state.attackRecognition.localHitsDuringCue,
        opponentAttackCount = profile and profile.attackCount or 0,
        opponentAttackFrequency = profile and profile.attackFrequency or 0,
        nearbyThreats = state.teamThreatCount,
        teamPressure = state.teamPressure,
        opponentRetreating = profile and profile.retreating or 0,
        opponentStrafing = profile and profile.strafing or 0,
        opponentBlocking = profile and profile.blocking or 0,
        preferredAttackRange = profile and profile.preferredAttackRange or 0,
        blockLeadTime = state.defenseTiming.leadTime,
        confirmedBlocks = state.defenseTiming.confirmedBlocks,
        lateBlocks = state.defenseTiming.lateBlocks,
        unconfirmedBlocks = state.defenseTiming.unconfirmedBlocks,
        autoRun = config.autoRun,
        sprintHeld = state.sprintHeld,
        sprintStarting = state.sprintStarting,
        dodgeDirections = state.dodgeDirectionStats,
    }
end

state.printCombatBrainReport = function()
    local report = state.getCombatBrainReport()
    state.log(string.format(
        "COMBAT BRAIN | target=%s | state=%s | personality=%s | aggression=%.0f%% | strategy=%s | reason=%s | attack=%s/%s | source=%s | confidence=%.0f%% | impact=%.2fs",
        report.target,
        report.combatState,
        report.personality,
        report.aggression * 100,
        report.strategy,
        report.strategyReason,
        tostring(report.attackCue),
        report.attackIdentifier,
        report.attackSource,
        report.attackConfidence * 100,
        tonumber(report.timeToImpact) or -1
    ))
    state.log(string.format(
        "OPPONENT PROFILE | attacks=%d | frequency=%.2f | retreat=%.0f%% | strafe=%.0f%% | block=%.0f%% | preferredRange=%.1f",
        report.opponentAttackCount,
        report.opponentAttackFrequency,
        report.opponentRetreating * 100,
        report.opponentStrafing * 100,
        report.opponentBlocking * 100,
        report.preferredAttackRange
    ))
    state.log(string.format(
        "MOVEMENT LEARNING | samples=%d | next=%s | confidence=%.0f%% | reversals=%.0f%% | jumps=%d | jumpInterval=%.2fs | facing=%s",
        report.movementSamples,
        tostring(report.movementPrediction),
        report.movementPredictionConfidence * 100,
        report.movementReversalRate * 100,
        report.movementJumpCount,
        report.movementJumpInterval,
        tostring(report.movementFacing)
    ))
    state.log(string.format(
        "TEAM AWARENESS | threats=%d | pressure=%.2f",
        report.nearbyThreats,
        report.teamPressure
    ))
    state.log(string.format(
        "DEFENSE TIMING | lead=%.3fs | confirmed=%d | late=%d | unconfirmed=%d",
        report.blockLeadTime,
        report.confirmedBlocks,
        report.lateBlocks,
        report.unconfirmedBlocks
    ))
    for direction, stats in pairs(report.dodgeDirections) do
        local attempts = tonumber(stats.attempts) or 0
        local rate = (tonumber(stats.successes) or 0) / math.max(attempts, 1)
        state.log(string.format("DODGE LEARNING | direction=%s | attempts=%d | success=%.0f%%", direction, attempts, rate * 100))
    end
    state.log(string.format(
        "ATTACK RECOGNITION | detected=%d | animation=%d | attribute=%d | generic=%d | damageDuringCue=%d | autoRun=%s | runHeld=%s",
        report.detectedAttacks,
        report.animationCues,
        report.attributeCues,
        report.genericCues,
        report.localHitsDuringCue,
        tostring(report.autoRun),
        tostring(report.sprintHeld)
    ))
    return report
end

environment.SaitamaAIv29 = {
    Version = "29.11.19-ollama",
    State = state,
    SetOllamaEnabled = function(enabled)
        config.ollamaEnabled = enabled == true
        state.ollamaRequestId += 1
        state.ollamaBusy = false
        state.ollamaLastRequestAt = -math.huge
        if config.ollamaEnabled then
            state.ollamaStatus = "CONNECTING"
            state.ollamaLastError = ""
        else
            state.ollamaStatus = "DISABLED"
            state.ollamaAction = nil
            state.ollamaTargetId = nil
            state.ollamaDecisionExpiresAt = 0
        end
        state.log(config.ollamaEnabled and "OLLAMA AI ENABLED" or "OLLAMA AI DISABLED")
        state.lastUIUpdate = 0
        updateFeedbackUI()
        return config.ollamaEnabled
    end,
    SetOllamaModel = function(model)
        model = tostring(model or ""):match("^%s*(.-)%s*$")
        if model == "" then return false end
        config.ollamaModel = model
        state.ollamaRequestId += 1
        state.ollamaBusy = false
        state.ollamaLastRequestAt = -math.huge
        state.ollamaAction = nil
        state.ollamaTargetId = nil
        state.ollamaDecisionExpiresAt = 0
        state.ollamaStatus = "CONNECTING"
        state.ollamaLastError = ""
        state.log("OLLAMA MODEL SET | " .. model)
        state.lastUIUpdate = 0
        updateFeedbackUI()
        return config.ollamaModel
    end,
    GetOllamaStatus = getOllamaStatus,

    Toggle = function()
        state.enabled = not state.enabled

        if not state.enabled then
            cancelAutomation()
            stopAutoRun(true)
        end

        state.log(state.enabled and "AI ENABLED" or "AI DISABLED")
    end,

    ToggleRecording = toggleRecording,
    ToggleHardTraining = state.hardTraining.toggle,
    StartHardTrainingRecording = state.hardTraining.startRecording,
    StopHardTrainingRecording = state.hardTraining.stopRecording,
    PlayHardTraining = state.hardTraining.play,
    PlayObservedCombo = state.playObservedBehaviorCombo,
    StopObservedCombo = state.stopObservedBehaviorPlayback,
    SetObservedAutoUse = function(enabled)
        state.observedAutoUse = enabled == true
        state.log(state.observedAutoUse and "AUTO OBSERVED COMBOS ENABLED" or "AUTO OBSERVED COMBOS DISABLED")
        updateFeedbackUI()
        return state.observedAutoUse
    end,
    ClearHardTraining = function()
        if state.hardTraining.playing then state.hardTraining.stopPlayback() end
        state.hardTraining.recording = false
        state.hardTraining.events = {}
        state.hardTraining.mode = "EMPTY"
        state.log("HARD TRAINING | recording cleared")
    end,
    ToggleBehaviorLearning = toggleBehaviorLearning,
    GetBehaviorProfiles = function() return state.behaviorProfiles end,
    SaveBehaviorProfiles = saveBehaviorProfiles,
    SetAutoRun = function(enabled)
        config.autoRun = enabled == true
        if not config.autoRun then
            stopAutoRun(true)
        elseif state.approaching and not manualMovementActive() then
            startAutoRun()
        end
        state.log(config.autoRun and "AUTO RUN ENABLED | double-tap W then hold W" or "AUTO RUN DISABLED")
        saveLearnedCombos()
        state.lastUIUpdate = 0
        updateFeedbackUI()
        return config.autoRun
    end,
    ToggleAutoRun = function()
        return environment.SaitamaAIv29.SetAutoRun(not config.autoRun)
    end,
    SetAggression = function(level)
        local value = tonumber(level)
        if not value then return config.aggressionLevel end
        config.aggressionLevel = math.clamp(value, 0.3, 1)
        state.log(string.format("AGGRESSION SET | %.0f%%", config.aggressionLevel * 100))
        saveLearnedCombos()
        state.lastUIUpdate = 0
        updateFeedbackUI()
        return config.aggressionLevel
    end,
    GetAggression = function()
        return config.aggressionLevel
    end,
    SetPersonality = function(personality)
        personality = tostring(personality or ""):upper()
        if personality ~= "COMPETITIVE" and personality ~= "ADAPTIVE" and personality ~= "AGGRESSIVE" and personality ~= "TACTICAL" and personality ~= "PUNISHER" then
            return config.combatPersonality
        end
        config.personalityMode = personality
        config.combatPersonality = personality
        state.lastUIUpdate = 0
        saveLearnedCombos()
        updateFeedbackUI()
        state.log("COMBAT PERSONALITY | " .. personality)
        return config.combatPersonality
    end,
    SetPersonalityMode = function(mode)
        mode = tostring(mode or "AUTO"):upper()
        if mode ~= "COMPETITIVE" and mode ~= "AUTO" and mode ~= "ADAPTIVE" and mode ~= "AGGRESSIVE" and mode ~= "TACTICAL" and mode ~= "PUNISHER" then
            return config.personalityMode
        end
        config.personalityMode = mode
        if mode ~= "AUTO" then
            config.combatPersonality = mode
        else
            state.personalitySwitchAt = 0
        end
        saveLearnedCombos()
        state.lastUIUpdate = 0
        updateFeedbackUI()
        state.log("PERSONALITY MODE | " .. mode)
        return config.personalityMode
    end,
    GetPersonality = function()
        return config.combatPersonality
    end,
    GetPersonalityMode = function()
        return config.personalityMode
    end,
    IsTargetStunned = function(target)
        return targetIsStunned(target or state.target)
    end,
    GetCombatBrainReport = state.getCombatBrainReport,
    PrintCombatBrainReport = state.printCombatBrainReport,
    TogglePlayerMovementPriority = function()
        config.respectPlayerMovement = not config.respectPlayerMovement
        state.log(config.respectPlayerMovement and "PLAYER MOVEMENT PRIORITY ENABLED" or "PLAYER MOVEMENT PRIORITY DISABLED")
    end,
    ToggleCameraLock = function()
        state.setCameraLock(not state.cameraLock)
    end,
    ToggleAutoBlock = function()
        config.autoBlock = not config.autoBlock
        if not config.autoBlock then
            releaseAutoBlock("auto-block disabled manually")
        end
        state.log(config.autoBlock and "AUTO BLOCK ENABLED | strict confirmed-cue mode" or "AUTO BLOCK DISABLED")
        return config.autoBlock
    end,
    SetAutoUltimate = function(enabled)
        config.autoUltimate = enabled == true
        state.log(config.autoUltimate and "AUTO ULTIMATE ENABLED" or "AUTO ULTIMATE DISABLED")
        return config.autoUltimate
    end,
    GetUltimateCharge = state.getUltimateCharge,
    SetAutoBlock = function(enabled)
        config.autoBlock = enabled == true
        if not config.autoBlock then
            releaseAutoBlock("auto-block disabled manually")
        end
        state.log(config.autoBlock and "AUTO BLOCK ENABLED | strict confirmed-cue mode" or "AUTO BLOCK DISABLED")
        return config.autoBlock
    end,
    SetAutoBlockMode = function(mode)
        mode = tostring(mode or ""):upper()
        if mode == "OFF" then
            config.autoBlock = false
            releaseAutoBlock("auto-block mode set to OFF")
        elseif mode == "STRICT" then
            config.autoBlock = true
            config.autoBlockMode = "STRICT"
        else
            state.log("AUTO BLOCK MODE FAILED | use STRICT or OFF")
            return false
        end
        state.log("AUTO BLOCK MODE | " .. mode)
        return config.autoBlock
    end,
    GetAutoBlockReport = function()
        return {
            enabled = config.autoBlock,
            mode = config.autoBlockMode,
            held = state.blockHeld,
            threatConfidence = state.threatConfidence or 0,
            threatReason = state.threatReason or "none",
            lastDecision = state.lastBlockReason,
            maxHold = config.blockMaxHold,
            maxRange = config.blockMaxReactRange,
        }
    end,
    PrintAutoBlockReport = function()
        local report = environment.SaitamaAIv29.GetAutoBlockReport()
        state.log(string.format(
            "AUTO BLOCK REPORT | enabled=%s | mode=%s | held=%s | threat=%.0f%% | range=%.1f | maxHold=%.2fs | reason=%s",
            tostring(report.enabled),
            tostring(report.mode),
            tostring(report.held),
            report.threatConfidence * 100,
            report.maxRange,
            report.maxHold,
            tostring(report.lastDecision)
        ))
        return report
    end,
    SetComboLab = function(enabled)
        return state.setComboLabEnabled(enabled)
    end,
    ToggleComboLab = function()
        return state.setComboLabEnabled(not state.comboLab.enabled)
    end,
    GenerateLabCombo = function()
        local generated = generateComboLabCandidate()
        if generated then
            saveLearnedCombos()
        end
        return generated
    end,
    GenerateGroundedDownslam = function(slot)
        slot = tonumber(slot)
        if slot ~= 2 and slot ~= 4 then
            state.log("GROUNDED DOWNSLAM GENERATION FAILED | use skill slot 2 or 4")
            return false
        end
        if not config.groundedComboEnabled then
            state.log("GROUNDED DOWNSLAM GENERATION FAILED | grounded combos are disabled")
            return false
        end
        local generated = generateComboLabCandidate(slot)
        if generated then
            saveLearnedCombos()
        end
        return generated
    end,
    SetGroundedCombosEnabled = function(enabled)
        config.groundedComboEnabled = enabled == true
        state.log(config.groundedComboEnabled and "GROUNDED SKILL DOWNSLAM COMBOS ENABLED" or "GROUNDED SKILL DOWNSLAM COMBOS DISABLED")
        saveLearnedCombos()
        return config.groundedComboEnabled
    end,
    SetGroundedComboRange = function(distance)
        distance = tonumber(distance)
        if not distance then return false end
        config.groundedComboRange = math.clamp(distance, 3, 20)
        state.log(string.format("GROUNDED COMBO RANGE SET | %.1f studs", config.groundedComboRange))
        saveLearnedCombos()
        return true
    end,
    GetComboLabStats = function()
        local candidates = {}
        local totalActionAttempts, totalActionHits, totalActionDamage = getLabAttackTotals()

        for _, combo in ipairs(state.learnedCombos) do
            if combo.labCandidate then
                local attempts = tonumber(combo.labAttempts) or 0
                local actionAttempts = 0
                local actionHits = 0
                local actionDamage = 0
                for _, metric in pairs(type(combo.labActionStats) == "table" and combo.labActionStats or {}) do
                    actionAttempts += tonumber(metric.attempts) or 0
                    actionHits += tonumber(metric.hits) or 0
                    actionDamage += tonumber(metric.damage) or 0
                end
                local reward = attempts > 0 and getLabComboReward(combo) or 0
                local comboSuccessRate = (tonumber(combo.labHits) or 0) / math.max(attempts, 1)
                local actionHitRate = actionHits / math.max(actionAttempts, 1)
                table.insert(candidates, {
                    name = combo.name,
                    template = combo.labTemplate,
                    mutation = combo.evolutionType,
                    parents = combo.parents,
                    attempts = attempts,
                    hits = actionHits,
                    comboHits = combo.labHits or 0,
                    damage = combo.labDamage or 0,
                    hitRate = actionHitRate,
                    attackHitRate = actionHitRate,
                    comboSuccessRate = comboSuccessRate,
                    actionAttempts = actionAttempts,
                    actionHits = actionHits,
                    actionDamage = actionDamage,
                    reward = reward,
                    groundedOnly = combo.groundedOnly == true,
                    actions = combo.actions,
                })
            end
        end

        table.sort(candidates, function(a, b)
            if a.reward == b.reward then
                return a.attempts < b.attempts
            end
            return a.reward > b.reward
        end)

        local comboSuccessRate = state.comboLab.hits / math.max(state.comboLab.attempts, 1)
        local actionHitRate = totalActionHits / math.max(totalActionAttempts, 1)

        return {
            enabled = state.comboLab.enabled,
            attempts = totalActionAttempts,
            hits = totalActionHits,
            hitRate = actionHitRate,
            attackHitRate = actionHitRate,
            actionAttempts = totalActionAttempts,
            actionHits = totalActionHits,
            actionDamage = totalActionDamage,
            comboAttempts = state.comboLab.attempts,
            comboHits = state.comboLab.hits,
            comboSuccessRate = comboSuccessRate,
            comboSuccesses = state.comboLab.hits,
            averageReward = state.comboLab.rewardTotal / math.max(state.comboLab.attempts, 1),
            playerDamagePenalties = state.comboLab.playerDamagePenalties,
            mutations = state.comboLab.mutations,
            bestName = state.comboLab.bestName,
            bestReward = state.comboLab.bestReward,
            lastResult = state.comboLab.lastResult,
            hitDetection = {
                healthLosses = state.hitDetection.healthLosses,
                matchedHealthLosses = state.hitDetection.matchedHealthLosses,
                unmatchedHealthLosses = state.hitDetection.unmatchedHealthLosses,
                stampMatches = state.hitDetection.stampMatches,
                ambiguousMatches = state.hitDetection.ambiguousMatches,
            },
            candidates = candidates,
        }
    end,
    PrintLabLeaderboard = function()
        local stats = environment.SaitamaAIv29.GetComboLabStats()
        state.log(string.format("COMBO LAB LEADERBOARD | trials=%d | comboSuccess=%.0f%% | attackHitRate=%.0f%% | attacks=%d | mutations=%d",
            stats.comboAttempts,
            stats.comboSuccessRate * 100,
            stats.attackHitRate * 100,
            stats.actionAttempts,
            stats.mutations
        ))
        for index, combo in ipairs(stats.candidates) do
            if index > 10 then break end
            state.log(string.format("#%d %s | reward=%.0f%% | comboSuccess=%.0f%% | attackHit=%.0f%% | attacks=%d | trials=%d | damage=%.1f | %s",
                index,
                combo.name,
                combo.reward * 100,
                combo.comboSuccessRate * 100,
                combo.attackHitRate * 100,
                combo.actionAttempts,
                combo.attempts,
                combo.damage,
                tostring(combo.mutation)
            ))
        end
        return stats.candidates
    end,
    PrintHitDiagnostics = function()
        local stats = environment.SaitamaAIv29.GetComboLabStats()
        local detection = stats.hitDetection
        state.log(string.format("HIT DIAGNOSTICS | attacks=%d | attackHits=%d | actionHitRate=%.1f%% | comboTrials=%d | combosWithHit=%d | comboSuccess=%.1f%%",
            stats.actionAttempts,
            stats.actionHits,
            stats.attackHitRate * 100,
            stats.comboAttempts,
            stats.comboSuccesses,
            stats.comboSuccessRate * 100
        ))
        state.log(string.format("HIT EVENTS | targetHealthLosses=%d | matched=%d | unmatched=%d | timestampMatches=%d | overlappingMatches=%d",
            detection.healthLosses,
            detection.matchedHealthLosses,
            detection.unmatchedHealthLosses,
            detection.stampMatches,
            detection.ambiguousMatches
        ))
        return stats
    end,
    SetExplorationChance = function(value)
        value = tonumber(value)
        if not value then return false end
        config.explorationChance = math.clamp(value, 0, 0.8)
        state.log(string.format("COMBO EXPLORATION CHANCE SET | %.0f%%", config.explorationChance * 100))
        saveLearnedCombos()
        return true
    end,
    ListLabCombos = function()
        for _, combo in ipairs(state.learnedCombos) do
            if combo.labCandidate then
                local attempts = tonumber(combo.labAttempts) or 0
                local hits = tonumber(combo.labHits) or 0
                local comboRate = attempts > 0 and hits / attempts * 100 or 0
                local actionAttempts = 0
                local actionHits = 0
                for _, metric in pairs(type(combo.labActionStats) == "table" and combo.labActionStats or {}) do
                    actionAttempts += tonumber(metric.attempts) or 0
                    actionHits += tonumber(metric.hits) or 0
                end
                local attackRate = actionAttempts > 0 and actionHits / actionAttempts * 100 or 0
                local reward = attempts > 0 and getLabComboReward(combo) * 100 or 0
                state.log(string.format("LAB COMBO | %s | trials=%d | comboSuccess=%.0f%% | attackHit=%.0f%% (%d/%d) | reward=%.0f%% | damage=%.1f | groundedOnly=%s | mutation=%s", combo.name, attempts, comboRate, attackRate, actionHits, actionAttempts, reward, tonumber(combo.labDamage) or 0, tostring(combo.groundedOnly == true), tostring(combo.evolutionType)))
            end
        end
        return countComboLabCandidates()
    end,
    SetNPCTraining = function(enabled)
        config.includeNPCs = enabled == true
        if state.comboLab.enabled then
            state.npcTargetingBeforeLab = config.includeNPCs
            config.includeNPCs = true
        elseif not config.includeNPCs then
            state.npcTargets = {}
            if state.isNPCTarget(state.target) then
                state.target = nil
            end
        else
            state.lastNPCScan = 0
        end
        state.log(config.includeNPCs and "NPC TARGETING ENABLED | players retain priority" or "NPC TARGETING DISABLED")
        return config.includeNPCs
    end,
    ToggleNPCs = function()
        return environment.SaitamaAIv29.SetNPCTraining(not config.includeNPCs)
    end,
    SetBasicFinisher = function(name)
        name = tostring(name):upper()
        if name == "DOWNSLAM" or name == "UPPERCUT" or name == "NORMAL" then
            config.basicFinisher = name
            state.log("BASIC M1 FINISHER SET | " .. name)
            return true
        end
        state.log("INVALID FINISHER | use Downslam, Uppercut, or Normal")
        return false
    end,

    SetSideDashesEnabled = function(enabled)
        config.allowSideDashes = enabled == true
        state.log(config.allowSideDashes and "SIDE DASHES ENABLED" or "SIDE DASHES DISABLED")
        saveLearnedCombos()
        state.lastUIUpdate = 0
        updateFeedbackUI()
        return config.allowSideDashes
    end,
    SetAutoSkillsEnabled = function(enabled)
        config.autoUseAvailableSkills = enabled == true
        state.log(config.autoUseAvailableSkills and "ADAPTIVE SKILL USAGE ENABLED" or "ADAPTIVE SKILL USAGE DISABLED")
        saveLearnedCombos()
        return config.autoUseAvailableSkills
    end,
    SetSkillCooldown = function(slot, seconds)
        slot = tonumber(slot)
        seconds = tonumber(seconds)
        if not slot or slot < 1 or slot > 4 or slot % 1 ~= 0 or not seconds then return false end
        config.skillCooldowns[slot] = math.clamp(seconds, 1, 120)
        state.log(string.format("SKILL COOLDOWN ESTIMATE SET | slot=%d | %.1fs", slot, config.skillCooldowns[slot]))
        saveLearnedCombos()
        return true
    end,
    GetSkillStatus = function()
        local status = {}
        local now = os.clock()
        local statsSource = state.playerAttackStats
        if state.target and state.isNPCTarget(state.target) then
            statsSource = state.comboLab.enabled and config.comboLabEnabled and state.labAttackStats or state.npcAttackStats
        end
        for slot = 1, 4 do
            local stats = statsSource["SKILL_" .. slot]
            status[slot] = {
                ready = now >= (state.cooldowns[slot] or 0),
                cooldownRemaining = math.max(0, (state.cooldowns[slot] or 0) - now),
                cooldownEstimate = config.skillCooldowns[slot],
                maxRange = state.getSkillMaxRange(slot),
                attempts = tonumber(stats and stats.attempts) or 0,
                hits = tonumber(stats and stats.hits) or 0,
                hitRate = state.getMetricRate(stats),
                uses = state.skillUseCounts[slot] or 0,
            }
        end
        return status
    end,
    PrintSkillStatus = function()
        local status = environment.SaitamaAIv29.GetSkillStatus()
        state.log("SKILL AVAILABILITY | auto=" .. tostring(config.autoUseAvailableSkills))
        for slot = 1, 4 do
            local item = status[slot]
            state.log(string.format("SKILL %d | %s | cooldown=%.1fs | range=%s | hits=%d/%d | hitRate=%.0f%% | uses=%d",
                slot,
                item.ready and "READY" or "COOLDOWN",
                item.cooldownRemaining,
                item.maxRange == math.huge and "unlimited" or string.format("%.1f", item.maxRange),
                item.hits,
                item.attempts,
                item.hitRate * 100,
                item.uses))
        end
        return status
    end,
    SetSkillMaxRange = function(slot, distance)
        slot = tonumber(slot)
        distance = tonumber(distance)

        if not slot or slot < 1 or slot > 4 or slot % 1 ~= 0 then
            state.log("INVALID SKILL SLOT | use 1, 2, 3, or 4")
            return false
        end

        if not distance then
            state.log("INVALID SKILL RANGE")
            return false
        end

        config.skillMaxRanges[slot] = math.clamp(distance, 0, 200)
        state.log(string.format(
            "SKILL RANGE SET | slot=%d | maxRange=%s",
            slot,
            config.skillMaxRanges[slot] == 0 and "unlimited" or string.format("%.1f", config.skillMaxRanges[slot])
        ))
        saveLearnedCombos()
        return true
    end,
    SetComboActionEnabled = function(comboName, actionIndex, enabled)
        local combo = getComboByName(tostring(comboName))
        actionIndex = tonumber(actionIndex)
        if not combo or not actionIndex or actionIndex % 1 ~= 0 or not combo.actions[actionIndex] then
            state.log("COMBO ACTION NOT FOUND | " .. tostring(comboName) .. " action=" .. tostring(actionIndex))
            return false
        end

        combo.actions[actionIndex].disabled = enabled == false
        state.log(string.format(
            "COMBO ACTION %s | %s action=%d",
            combo.actions[actionIndex].disabled and "DISABLED" or "ENABLED",
            combo.name,
            actionIndex
        ))
        saveLearnedCombos()
        return true
    end,
    SetComboActionMaxRange = function(comboName, actionIndex, distance)
        local combo = getComboByName(tostring(comboName))
        actionIndex = tonumber(actionIndex)
        distance = tonumber(distance)
        if not combo or not actionIndex or actionIndex % 1 ~= 0 or not combo.actions[actionIndex] or not distance then
            state.log("COMBO ACTION RANGE FAILED | check combo name, action index, and range")
            return false
        end

        combo.actions[actionIndex].maxRange = math.clamp(distance, 0, 200)
        state.log(string.format(
            "COMBO ACTION RANGE SET | %s action=%d | maxRange=%s",
            combo.name,
            actionIndex,
            combo.actions[actionIndex].maxRange == 0 and "unlimited" or string.format("%.1f", combo.actions[actionIndex].maxRange)
        ))
        saveLearnedCombos()
        return true
    end,
    ListCombos = function()
        for _, combo in ipairs(state.learnedCombos) do
            local descriptions = {}
            for index, action in ipairs(combo.actions) do
                local description = action.action
                if action.action == "Skill" then
                    description = "Skill " .. tostring(action.slot)
                elseif action.action == "Dash" then
                    description = (action.direction or "Forward") .. " Dash"
                elseif action.action == "M1" and action.finisher then
                    description = "M1 " .. action.finisher
                    if action.forceFinisher then description ..= " (forced stage)" end
                end
                if action.disabled then
                    description ..= " [OFF]"
                end
                if action.maxRange and action.maxRange > 0 then
                    description ..= string.format(" [%.1f studs]", action.maxRange)
                elseif action.action == "Skill" and config.skillMaxRanges[action.slot] and config.skillMaxRanges[action.slot] > 0 then
                    description ..= string.format(" [%.1f studs max]", config.skillMaxRanges[action.slot])
                end
                table.insert(descriptions, string.format("%d:%s", index, description))
            end
            local finisher = combo.finisherType or detectRecordedFinisher(combo.actions)
            state.log("COMBO ACTIONS | " .. combo.name .. " | finisher=" .. finisher .. " | " .. table.concat(descriptions, " -> "))
        end
        return #state.learnedCombos
    end,
    ListDownslamCombos = function()
        local count = 0
        for _, combo in ipairs(state.learnedCombos) do
            local finisher = combo.finisherType or detectRecordedFinisher(combo.actions)
            if finisher == "DOWNSLAM" then
                count += 1
                state.log("DOWNSLAM COMBO | " .. combo.name .. " | score=" .. tostring(combo.score or 0) .. " | attempts=" .. tostring(combo.attempts or 0))
            end
        end
        state.log("DOWNSLAM COMBOS FOUND | " .. count)
        return count
    end,
    SaveCombos = saveLearnedCombos,
    ReloadCombos = loadLearnedCombos,
    SaveDamageThreatAnimations = saveDamageThreatAnimations,
    ReloadDamageThreatAnimations = loadDamageThreatAnimations,
    SyncGitHub = state.syncGitHubData,
    OpenGitHubSettings = state.openGitHubSettings,
    PrintDamageThreatAnimations = function()
        local entries = {}
        for animationId, profile in pairs(state.damageThreatAnimations) do
            if (tonumber(profile.hitInstances) or 0) > 0 then
                table.insert(entries, {
                    animationId = animationId,
                    moveName = profile.moveName,
                    style = profile.style,
                    hitInstances = tonumber(profile.hitInstances) or 0,
                    observations = tonumber(profile.observations) or 0,
                    totalDamage = tonumber(profile.totalDamage) or 0,
                })
            end
        end
        table.sort(entries, function(a, b)
            if a.hitInstances == b.hitInstances then return a.totalDamage > b.totalDamage end
            return a.hitInstances > b.hitInstances
        end)
        for index, entry in ipairs(entries) do
            state.log(string.format("DAMAGE THREAT #%d | %s | %s | id=%s | hitInstances=%d/%d | damage=%.1f",
                index, tostring(entry.style), tostring(entry.moveName), tostring(entry.animationId),
                entry.hitInstances, entry.observations, entry.totalDamage))
        end
        state.log("DAMAGE THREAT ANIMATIONS | learned damaging IDs=" .. tostring(#entries) .. " | file=" .. config.damageThreatSaveFile)
        return entries
    end,
    CopyCombos = copyLearnedCombos,
    FlushWebhook = flushWebhook,
    ConfigureWebhook = configureWebhook,
    OpenWebhookSettings = state.openWebhookSettings,
    DisableWebhook = disableWebhook,
    SendLossReport = sendCurrentLossReport,
    TestWebhook = testWebhook,
    GetWebhookStatus = getWebhookStatus,
    PrintWebhookStatus = printWebhookStatus,
    SetWebhookVerbose = function(enabled)
        config.webhookLossReportsOnly = not (enabled == true)
        return not config.webhookLossReportsOnly
    end,
    FeedbackGood = function()
        applyFeedback(true)
    end,
    FeedbackBad = function()
        applyFeedback(false)
    end,
    GenerateCombo = function()
        if state.comboLab.enabled then
            return generateComboLabCandidate()
        end
        return tryGenerateCombo()
    end,
    GetLearningStats = function()
        return {
            attacks = state.attackStats,
            playerAttacks = state.playerAttackStats,
            npcAttacks = state.npcAttackStats,
            labAttacks = state.labAttackStats,
            defense = state.defenseStats,
            dodgeDirections = state.dodgeDirectionStats,
            opponents = state.opponentProfiles,
            combos = state.learnedCombos,
            completeCombos = state.comboStats,
            lossAnalysis = getLossReport(),
        }
    end,
    GetLossReport = getLossReport,
    PrintLossReport = printLossReport,
    GetMoveStateReport = state.getMoveStateReport,
    PrintMoveStateReport = state.printMoveStateReport,
    PrintVictimStateMoves = state.printMoveStateReport,
    GetTrackingReport = state.getTrackingReport,
    PrintTrackingReport = state.printTrackingReport,
    Destroy = state.destroyScript,
}
environment.SaitamaAIv29_11_19 = environment.SaitamaAIv29
environment.SaitamaAIv29_11_18 = environment.SaitamaAIv29
environment.SaitamaAIv29_11_17 = environment.SaitamaAIv29
environment.SaitamaAIv29_11_16 = environment.SaitamaAIv29
environment.SaitamaAIv29_11_15 = environment.SaitamaAIv29
environment.SaitamaAIv29_11_14 = environment.SaitamaAIv29
environment.SaitamaAIv29_11_13 = environment.SaitamaAIv29
environment.SaitamaAIv29_11_12 = environment.SaitamaAIv29
environment.SaitamaAIv29_11_10 = environment.SaitamaAIv29
environment.SaitamaAIv29_11_9 = environment.SaitamaAIv29
environment.SaitamaAIv29_11_8 = environment.SaitamaAIv29
environment.SaitamaAIv29_11_7 = environment.SaitamaAIv29
environment.SaitamaAIv29_11_5 = environment.SaitamaAIv29
environment.SaitamaAIv29_11_4 = environment.SaitamaAIv29
environment.SaitamaAIv29_11_3 = environment.SaitamaAIv29
environment.SaitamaAIv29_11_2 = environment.SaitamaAIv29
environment.SaitamaAIv29_11_1 = environment.SaitamaAIv29
environment.SaitamaAIv29_11_0 = environment.SaitamaAIv29
environment.SaitamaAIv29_10_24 = environment.SaitamaAIv29
environment.SaitamaAIv29_10_17 = environment.SaitamaAIv29
environment.SaitamaAIv29_10_14 = environment.SaitamaAIv29
environment.SaitamaAIv29_10_12 = environment.SaitamaAIv29
environment.SaitamaAIv29_10_11 = environment.SaitamaAIv29
environment.SaitamaAIv29_10_9 = environment.SaitamaAIv29
environment.SaitamaAIv29_10_10 = environment.SaitamaAIv29
environment.SaitamaAIv29_10_7 = environment.SaitamaAIv29
environment.SaitamaAIv29_10_4 = environment.SaitamaAIv29
environment.SaitamaAIv29_10_3 = environment.SaitamaAIv29
environment.SaitamaAIv29_9_3 = environment.SaitamaAIv29
environment.SaitamaAIv29_9_2 = environment.SaitamaAIv29
environment.SaitamaAIv29_9 = environment.SaitamaAIv29
environment.SaitamaAIv29_8 = environment.SaitamaAIv29
environment.SaitamaAIv29_7 = environment.SaitamaAIv29
environment.SaitamaAIv29_6 = environment.SaitamaAIv29
environment.SaitamaAIv29_5 = environment.SaitamaAIv29
environment.SaitamaAIv29_4 = environment.SaitamaAIv29
environment.SaitamaAIv29_9_4 = environment.SaitamaAIv29
environment.SaitamaAIv29_9_5 = environment.SaitamaAIv29
environment.SaitamaAIv29_9_6 = environment.SaitamaAIv29
environment.SaitamaAIv29_1 = environment.SaitamaAIv29
environment.SaitamaAIv28 = environment.SaitamaAIv29
environment.SaitamaAIv27 = environment.SaitamaAIv29
environment.SaitamaAIv26 = environment.SaitamaAIv29
environment.SaitamaAIv25 = environment.SaitamaAIv29
environment.SaitamaAIv25_1 = environment.SaitamaAIv29
environment.SaitamaAIv25_2 = environment.SaitamaAIv29
environment.SaitamaAIv24 = environment.SaitamaAIv29
environment.SaitamaAIv24_2 = environment.SaitamaAIv29
environment.SaitamaAIv24_3 = environment.SaitamaAIv29
environment.SaitamaAIv24_4 = environment.SaitamaAIv29
environment.SaitamaAIv24_5 = environment.SaitamaAIv29
environment.SaitamaAIv23 = environment.SaitamaAIv29
environment.SaitamaAIv23_1 = environment.SaitamaAIv29

state.log("SAITAMA COMBAT v29.11.19 LOADED | Metal Bat, Blade Master and additional opponent animation profiles")
state.log("PROVIDED RUN ID | " .. tostring(config.providedRunId) .. " | current PlaceId=" .. tostring(game.PlaceId))
state.log("ADAPTIVE SKILLS: four-slot cooldown planning, range, context, and learned hit rate")
state.log("M = AI | R = RECORD | Y = CAMERA LOCK | L = COMBO LAB (manual opt-in) | O = DESTROY")
state.log("LEADERBOARD: getgenv().SaitamaAIv29.PrintLabLeaderboard()")
state.log("HIT DIAGNOSTICS: getgenv().SaitamaAIv29.PrintHitDiagnostics()")
state.log("MOVE STATE REPORT: getgenv().SaitamaAIv29.PrintMoveStateReport()")
state.log("TRACKING REPORT: getgenv().SaitamaAIv29_9.PrintTrackingReport()")
state.log("TACTICAL DEBUG PANEL ENABLED | movement intent + threat confidence + combat state")
state.log("ATTACK LEARNING: PER-MOVE + PER-COMBO HIT RATES, DAMAGE, PARTIAL REWARDS, AND CONTEXT")
state.log("DAMAGE-ANIMATION LEARNING: separate JSON profile; damaging animation IDs trigger learned side-dash avoidance | file=" .. config.damageThreatSaveFile)
state.log("ADAPTIVE POLICY: opponent-specific combo results, anti-repeat route selection, variable footwork, and context-aware M1 strings")
state.log("OLLAMA AI: " .. tostring(config.ollamaEnabled) .. " | model=" .. config.ollamaModel .. " | endpoint=" .. config.ollamaUrl .. " | strategic decisions update every " .. tostring(config.ollamaUpdateInterval) .. "s")
state.log("GITHUB BACKUP: throttled repository Contents API sync | local plaintext token file=" .. config.githubTokenFile .. " | remote data folder=" .. config.githubDataFolder)
state.log("ADAPTIVE TIMING: adjusts only when attack was attempted within plausible range and line of sight")
state.log("COMBO LAB: offensive skill extensions only; side-dash mutations removed and generic M1 fallback disabled")
state.log("DEFENSE LEARNING: BLOCK + DODGE + COUNTER OUTCOMES")
state.log("PERSONALITY: AUTO SWITCHING BETWEEN ADAPTIVE, AGGRESSIVE, TACTICAL, AND PUNISHER")
state.log("BLOCKING: requires a fresh confirmed attack cue; approach prediction no longer triggers guard")
state.log("DAMAGE RULE: incoming damage costs the active combo 5 points and zero reward")
state.log("LOSS ANALYSIS: fatal-hit attribution, known move IDs, attacker state, AI decision snapshot, and recent damage timeline")
state.log("LOSS REPORT: getgenv().SaitamaAIv29.PrintLossReport() | includes fatal hit + last 5 damage events")
state.log("DISCORD CONFIG: use HUD settings or ConfigureWebhook(url) | reports AI errors + GitHub sync failures + loss reports")
state.webhookTransport = select(2, getRequestFunction())
state.log("WEBHOOK TRANSPORT: " .. state.webhookTransport .. " | available=" .. tostring(state.webhookTransport ~= "NONE"))
state.log("SIDE DASHES: predictive attacker lanes + wall clearance + learned direction success")
state.log("TEAM AWARENESS: nearby pressure scan + attacker target priority + anti-surround repositioning")
state.log("GOOD/BAD MANUAL FEEDBACK ENABLED")
state.log("PATHFINDING + WALL CHECKS ENABLED")
state.log("PERSISTENT TARGET LOCK + ACTIVE CHASE ENABLED")
state.log("PLAYER MOVEMENT AWARENESS: " .. tostring(config.respectPlayerMovement))
state.log("AUTO RUN: " .. tostring(config.autoRun) .. " | disabled by default; pursuit uses Humanoid MoveTo and forward W is reserved for short dashes")
state.log("AGGRESSION: " .. tostring(math.floor(config.aggressionLevel * 100)) .. "% | engage bonus=" .. tostring(config.aggressiveEngageBonus) .. " | dash cooldown=" .. tostring(config.dashCooldown))
state.log("COMBAT BRAIN: known M1/ability/barrage timing windows + dodge recognition + adaptive opponent patterns")
state.log("MOUSE CAMERA INPUT TAKES PRIORITY OVER CAMERA LOCK")
state.log("LEARNING AUTOSAVE: " .. tostring(config.npcTrainingSaveInterval) .. " SECONDS")
state.log("NPC TARGETING: " .. tostring(config.includeNPCs) .. " | PvP players have priority")
state.log("AUTONOMOUS COMBO LAB: " .. tostring(state.comboLab.enabled) .. " | manual opt-in | NPC-only=" .. tostring(config.comboLabNpcOnly) .. " | exploration=" .. tostring(config.explorationChance))
state.log("PATHFINDING: pass-through modifiers for non-collidable and nearly invisible parts + smoothed MoveTo updates + grounded obstacle jumps")
state.log("SIDE DASH INTELLIGENCE: clear-lane and landing checks + attack-lane prediction + reduced neutral side-dash frequency")
state.log("BUILT-IN COMBOS: Saitama skill routes, contextual finishers, and live hit-rate adaptation")
state.log("COUNTER RESPONSE: Death Counter = continuous escape; Prey's Peril = 0.85s wait then combo punish")
state.log("DASH HIT ROUTES: 3 M1s then character-specific ability chain; 30 variations loaded")
state.log("AUTO ULTIMATE: " .. tostring(config.autoUltimate) .. " | key=" .. config.ultimateKey)
state.log("AUTO BLOCK: " .. tostring(config.autoBlock) .. " | releases after third M1; side-dashes downslam | max hold=" .. tostring(config.blockMaxHold) .. "s")
state.log("COMBAT BRAIN REPORT: getgenv().SaitamaAIv29.PrintCombatBrainReport()")
state.log("AUTO BLOCK REPORT: getgenv().SaitamaAIv29.PrintAutoBlockReport() | disable with SetAutoBlock(false)")
state.log("M1READY SYNC: " .. tostring(state.getLocalM1Ready()) .. " | COMBO: " .. tostring(state.getLocalComboStage()))
state.log("LOW HEALTH THRESHOLD: " .. tostring(config.lowHealthPercent))
state.log(string.format("OBSERVED COMBOS: collect at %.0f%% damage; select by combo performance and opponent fit", config.behaviorLearningMinimumDamagePercent * 100))
state.log("LOADED COMBOS: " .. #state.learnedCombos)
state.log("BASIC M1 FINISHER: " .. config.basicFinisher)
state.log("DECISION LOOP: " .. tostring(config.aiUpdateInterval) .. "s | TRACKING LOOP: " .. tostring(config.trackingInterval) .. "s")
state.log("ADAPTIVE TRACKING: velocity prediction + learned movement transitions + player-specific combo results")
state.log("CONTEXT ADAPTATION: combo choice and move timing adapt to victim state")
state.log("SAVE FILE: " .. config.saveFile)
state.log("COMBAT HUD: tabbed combat console | RightShift toggles visibility")
state.log("COMBO RULES: SIDE DASHES ENABLED BY DEFAULT | SKILL 2 MAX RANGE: " .. tostring(config.skillMaxRanges[2]) .. " STUDS")
state.log("AUTO SKILL USAGE: " .. tostring(config.autoUseAvailableSkills) .. " | status: getgenv().SaitamaAIv29.PrintSkillStatus()")
state.log("HIT CONFIRMATION: target health changes + nearest pending attack; overlapping attacks are attributed to the closest impact")
state.log("GROUNDED SKILL FOLLOWUPS: slot 2 or 4 -> M1 x3 -> DOWNSLAM | max range=" .. tostring(config.groundedComboRange))
