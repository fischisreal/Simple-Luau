local AnimationDetection = {
    Version = "29.11.6",
}

local ignoredAnimationIds = {
        ["180435571"] = true,
        ["180435792"] = true,
        ["180426354"] = true,
        ["125750702"] = true,
        ["180436148"] = true,
        ["180436334"] = true,
        ["178130996"] = true,
        ["182393478"] = true,
        ["129967390"] = true,
        ["129967478"] = true,
        ["128777973"] = true,
        ["128853357"] = true,
        ["182435998"] = true,
        ["182491037"] = true,
        ["182491065"] = true,
        ["182436842"] = true,
        ["182491248"] = true,
        ["182491277"] = true,
        ["182436935"] = true,
        ["182491368"] = true,
        ["182491423"] = true,
        ["129423131"] = true,
        ["129423030"] = true,
    }

local knownAnimationTimings = {
        ["10469493270"] = {kind = "M1", start = 0, finish = 0.3, style = "SAITAMA", chainIndex = 1},
        ["10469630950"] = {kind = "M1", start = 0, finish = 0.3, style = "SAITAMA", chainIndex = 2},
        ["10469639222"] = {kind = "M1", start = 0, finish = 0.3, style = "SAITAMA", chainIndex = 3},
        ["10469643643"] = {kind = "M1", start = 0, finish = 0.3, style = "SAITAMA", chainIndex = 4},
        ["13532562418"] = {kind = "M1", start = 0, finish = 0.3, style = "HUNTER", chainIndex = 1},
        ["13532600125"] = {kind = "M1", start = 0, finish = 0.3, style = "HUNTER", chainIndex = 2},
        ["13532604085"] = {kind = "M1", start = 0, finish = 0.3, style = "HUNTER", chainIndex = 3},
        ["13294471966"] = {kind = "M1", start = 0, finish = 0.3, style = "HUNTER", chainIndex = 4},
        ["13491635433"] = {kind = "M1", start = 0, finish = 0.3, style = "CYBORG", chainIndex = 1},
        ["13296577783"] = {kind = "M1", start = 0, finish = 0.3, style = "CYBORG", chainIndex = 2},
        ["13295936866"] = {kind = "M1", start = 0, finish = 0.3, style = "CYBORG", chainIndex = 3},
        ["13295919399"] = {kind = "M1", start = 0, finish = 0.3, style = "CYBORG", chainIndex = 4},
        ["14004222985"] = {kind = "M1", start = 0, finish = 0.3, style = "METAL_BAT", chainIndex = 1},
        ["13997092940"] = {kind = "M1", start = 0, finish = 0.3, style = "METAL_BAT", chainIndex = 2},
        ["14001963401"] = {kind = "M1", start = 0, finish = 0.3, style = "METAL_BAT", chainIndex = 3},
        ["14136436157"] = {kind = "M1", start = 0, finish = 0.3, style = "METAL_BAT", chainIndex = 4},
        ["15240216931"] = {kind = "M1", start = 0, finish = 0.3, style = "BLADE_MASTER", chainIndex = 1},
        ["15240176873"] = {kind = "M1", start = 0, finish = 0.3, style = "BLADE_MASTER", chainIndex = 2},
        ["15162694192"] = {kind = "M1", start = 0, finish = 0.3, style = "BLADE_MASTER", chainIndex = 3},
        ["15259161390"] = {kind = "M1", start = 0, finish = 0.3, style = "BLADE_MASTER", chainIndex = 4},
        ["13370310513"] = {kind = "M1", start = 0, finish = 0.3, style = "SONIC", chainIndex = 1},
        ["13390230973"] = {kind = "M1", start = 0, finish = 0.3, style = "SONIC", chainIndex = 2},
        ["13378751717"] = {kind = "M1", start = 0, finish = 0.3, style = "SONIC", chainIndex = 3},
        ["13378708199"] = {kind = "M1", start = 0, finish = 0.3, style = "SONIC", chainIndex = 4},
        ["10479335397"] = {kind = "DODGE", start = 0, finish = 0.5},
        ["13380255751"] = {kind = "DODGE", start = 0, finish = 0.5},
        ["10466974800"] = {kind = "BARRAGE", start = 0.2, finish = 1.8, style = "SAITAMA", moveSlot = 2, moveName = "Consecutive Normal Punches"},
        ["12534735382"] = {kind = "BARRAGE", start = 0.2, finish = 1.8, style = "CYBORG", moveSlot = 1, moveName = "Cyborg Move 1", phase = "START"},
        ["10468665991"] = {kind = "ABILITY", start = 0.15, finish = 0.6, style = "SAITAMA", moveSlot = 1, moveName = "Normal Punch"},
        ["10471336737"] = {kind = "ABILITY", style = "SAITAMA", moveSlot = 3, moveName = "Shove"},
        ["7807831448"] = {kind = "ABILITY", style = "SHARED", moveName = "Uppercut Follow-up", phase = "START"},
        ["14516273501"] = {kind = "ABILITY", style = "SHARED", moveName = "Uppercut End", phase = "END"},
        ["12272894215"] = {kind = "ABILITY", style = "HUNTER", moveSlot = 1, moveName = "Hero Hunter Move 1", phase = "START"},
        ["12296882427"] = {kind = "ABILITY", style = "HUNTER", moveSlot = 2, moveName = "Hero Hunter Move 2", phase = "START"},
        ["12307656616"] = {kind = "ABILITY", style = "HUNTER", moveSlot = 3, moveName = "Hero Hunter Move 3"},
        ["12351854556"] = {kind = "COUNTER", style = "HUNTER", moveSlot = 4, moveName = "Hero Hunter Counter", phase = "START"},
        ["74458325351745"] = {kind = "ABILITY", style = "SONIC", moveSlot = 1, moveName = "Sonic Move 1", phase = "START"},
        ["13376869471"] = {kind = "ABILITY", start = 0.05, finish = 1.0, style = "SONIC", moveSlot = 1, moveName = "Sonic Move 1", phase = "FOLLOWUP"},
        ["13294790250"] = {kind = "ABILITY", style = "SONIC", moveSlot = 2, moveName = "Sonic Move 2", phase = "START"},
        ["13376962659"] = {kind = "ABILITY", start = 0, finish = 2.0, style = "SONIC", moveSlot = 3, moveName = "Sonic Move 3", phase = "START"},
        ["13365849295"] = {kind = "ABILITY", start = 0, finish = 1.0, style = "SONIC", moveSlot = 3, moveName = "Sonic Move 3", phase = "FOLLOWUP"},
        ["13501296372"] = {kind = "ABILITY", style = "SONIC", moveSlot = 4, moveName = "Sonic Move 4", phase = "START"},
        ["13377153603"] = {kind = "ABILITY", start = 0, finish = 1.0, style = "SONIC", moveSlot = 4, moveName = "Sonic Move 4", phase = "FOLLOWUP"},
        ["13309500827"] = {kind = "ABILITY", start = 0.05, finish = 1.0, style = "SONIC"},
        ["12502664044"] = {kind = "ABILITY", style = "CYBORG", moveSlot = 2, moveName = "Cyborg Move 2", phase = "START"},
        ["12509505723"] = {kind = "ABILITY", start = 0.09, finish = 2.0, style = "CYBORG", moveSlot = 2, moveName = "Cyborg Move 2", phase = "FOLLOWUP"},
        ["12618271998"] = {kind = "ABILITY", style = "CYBORG", moveSlot = 3, moveName = "Cyborg Move 3", phase = "START"},
        ["12618292188"] = {kind = "ABILITY", style = "CYBORG", moveSlot = 3, moveName = "Cyborg Move 3", phase = "FOLLOWUP"},
        ["12684390285"] = {kind = "ABILITY", style = "CYBORG", moveSlot = 4, moveName = "Cyborg Move 4", phase = "START"},
        ["12684185971"] = {kind = "ABILITY", style = "CYBORG", moveSlot = 4, moveName = "Cyborg Move 4", phase = "FOLLOWUP"},
        ["14357841394"] = {kind = "ABILITY", style = "METAL_BAT", moveSlot = 1, moveName = "Homerun", phase = "START", response = "BLOCK_THEN_PURSUIT"},
        ["14357943487"] = {kind = "ABILITY", style = "METAL_BAT", moveSlot = 1, moveName = "Homerun", phase = "FOLLOWUP", response = "BLOCK_THEN_PURSUIT"},
        ["14046756619"] = {kind = "ABILITY", style = "METAL_BAT", moveSlot = 1, moveName = "Homerun", phase = "FOLLOWUP", response = "BLOCK_THEN_PURSUIT"},
        ["14048349132"] = {kind = "ABILITY", style = "METAL_BAT", moveSlot = 1, moveName = "Homerun", phase = "FOLLOWUP", response = "BLOCK_THEN_PURSUIT"},
        ["14299135500"] = {kind = "ABILITY", style = "METAL_BAT", moveSlot = 2, moveName = "Beatdown / Grand Slam", phase = "START", response = "BLOCK_CLOSE_PUNISH"},
        ["14967219354"] = {kind = "ABILITY", style = "METAL_BAT", moveSlot = 2, moveName = "Beatdown / Grand Slam", phase = "FOLLOWUP", response = "BLOCK_CLOSE_PUNISH"},
        ["14351441234"] = {kind = "ABILITY", style = "METAL_BAT", moveSlot = 4, moveName = "Foul Ball", phase = "START", response = "SIDE_DASH_THEN_PURSUIT"},
        ["15290930205"] = {kind = "ABILITY", style = "BLADE_MASTER", moveSlot = 1, moveName = "Blade Master Move 1", phase = "START", response = "BLOCK_DELAYED_PURSUIT", responseDelay = 1.35},
        ["125939352094096"] = {kind = "ABILITY", style = "BLADE_MASTER", moveSlot = 1, moveName = "Blade Master Move 1 Variant", phase = "START", response = "SIDE_DASH_THEN_PURSUIT"},
        ["15145462680"] = {kind = "ABILITY", style = "BLADE_MASTER", moveSlot = 2, moveName = "Blade Master Move 2", phase = "START", response = "SIDE_DASH_THEN_PURSUIT"},
        ["15295895753"] = {kind = "ABILITY", style = "BLADE_MASTER", moveSlot = 3, moveName = "Blade Master Move 3", phase = "START", response = "BLOCK_OR_SIDE_DASH_DELAYED_PURSUIT", responseDelay = 0.85},
        ["15295336270"] = {kind = "ABILITY", style = "BLADE_MASTER", moveSlot = 3, moveName = "Blade Master Move 3 Variant", phase = "FOLLOWUP", response = "SIDE_DASH_THEN_PURSUIT"},
        ["15311685628"] = {kind = "COUNTER", style = "BLADE_MASTER", moveSlot = 4, moveName = "Blade Master Counter", phase = "START"},
        ["101588604872680"] = {kind = "ABILITY", style = "UNASSIGNED", moveSlot = 1, moveName = "Unassigned Move 1", phase = "START", response = "SIDE_DASH_LAND_PURSUIT"},
        ["102989537449083"] = {kind = "ABILITY", style = "UNASSIGNED", moveSlot = 1, moveName = "Unassigned Move 1", phase = "FOLLOWUP", response = "SIDE_DASH_LAND_PURSUIT"},
        ["72533960079559"] = {kind = "ABILITY", style = "UNASSIGNED", moveSlot = 1, moveName = "Unassigned Move 1", phase = "FOLLOWUP", response = "SIDE_DASH_LAND_PURSUIT"},
        ["105442749844047"] = {kind = "ABILITY", style = "UNASSIGNED", moveSlot = 2, moveName = "Unassigned Move 2", phase = "START", response = "BLOCK_PUNISH"},
        ["131820095363270"] = {kind = "ABILITY", style = "UNASSIGNED", moveSlot = 2, moveName = "Unassigned Move 2", phase = "FOLLOWUP", response = "BLOCK_PUNISH"},
        ["109617620932970"] = {kind = "ABILITY", style = "UNASSIGNED", moveSlot = 3, moveName = "Unassigned Move 3", phase = "START", response = "BLOCK_PUNISH"},
        ["135289891173395"] = {kind = "ABILITY", style = "UNASSIGNED", moveSlot = 3, moveName = "Unassigned Move 3 Variant", phase = "START", response = "SIDE_DASH_THEN_PURSUIT"},
        ["125955606488863"] = {kind = "ABILITY", style = "UNASSIGNED", moveSlot = 4, moveName = "Unassigned Move 4", phase = "START", response = "BLOCK_PUNISH"},
    }

local blockBypassSlots = {
        SAITAMA = {[1] = true, [3] = true, [4] = true},
        HUNTER = {[1] = true, [3] = true},
        CYBORG = {[2] = true, [3] = true},
        SONIC = {[4] = true},
        UNASSIGNED = {[1] = true},
    }

local knownMoveSequences = {
        SAITAMA = {
            m1 = {"10469493270", "10469630950", "10469639222", "10469643643"},
            moves = {
                [1] = {name = "Normal Punch", animations = {"10468665991"}},
                [2] = {name = "Consecutive Normal Punches", animations = {"10466974800"}},
                [3] = {name = "Shove", animations = {"10471336737"}},
            },
            uppercut = {name = "Uppercut", animations = {"7807831448", "14516273501"}},
        },
        HUNTER = {
            m1 = {"13532562418", "13532600125", "13532604085", "13294471966"},
            moves = {
                [1] = {name = "Hero Hunter Move 1", animations = {"12272894215", "7807831448", "14516273501"}},
                [2] = {name = "Hero Hunter Move 2", animations = {"12296882427", "7807831448", "14516273501"}},
                [3] = {name = "Hero Hunter Move 3", animations = {"12307656616"}},
                [4] = {name = "Hero Hunter Counter", animations = {"12351854556"}, role = "COUNTER"},
            },
        },
        CYBORG = {
            m1 = {"13491635433", "13296577783", "13295936866", "13295919399"},
            moves = {
                [1] = {name = "Cyborg Move 1", animations = {"12534735382", "7807831448", "14516273501", "7807831448", "14516273501", "7807831448", "14516273501"}},
                [2] = {name = "Cyborg Move 2", animations = {"12502664044", "7807831448", "12509505723", "14516273501"}},
                [3] = {name = "Cyborg Move 3", animations = {"12618271998", "7807831448", "12618292188", "14516273501"}},
                [4] = {name = "Cyborg Move 4", animations = {"12684390285", "7807831448", "12684185971", "14516273501"}},
            },
        },
        SONIC = {
            m1 = {"13370310513", "13390230973", "13378751717", "13378708199"},
            moves = {
                [1] = {name = "Sonic Move 1", animations = {"74458325351745", "13376869471"}},
                [2] = {name = "Sonic Move 2", animations = {"13294790250", "14516273501", "7807831448"}},
                [3] = {name = "Sonic Move 3", animations = {"13376962659", "14516273501", "13365849295", "7807831448", "14516273501"}},
                [4] = {name = "Sonic Move 4", animations = {"13501296372", "7807831448", "14516273501", "13377153603"}},
            },
        },
        METAL_BAT = {
            m1 = {"14004222985", "13997092940", "14001963401", "14136436157"},
            moves = {
                [1] = {name = "Homerun", animations = {"14357841394", "14357943487", "14046756619", "14048349132"}, response = "BLOCK_THEN_PURSUIT"},
                [2] = {name = "Beatdown / Grand Slam", animations = {"14299135500", "14967219354"}, response = "BLOCK_CLOSE_PUNISH"},
                [4] = {name = "Foul Ball", animations = {"14351441234"}, response = "SIDE_DASH_THEN_PURSUIT"},
            },
        },
        BLADE_MASTER = {
            m1 = {"15240216931", "15240176873", "15162694192", "15259161390"},
            moves = {
                [1] = {name = "Blade Master Move 1", animations = {"15290930205"}, response = "BLOCK_DELAYED_PURSUIT", responseDelay = 1.35},
                [2] = {name = "Blade Master Move 2", animations = {"15145462680"}, response = "SIDE_DASH_THEN_PURSUIT"},
                [3] = {name = "Blade Master Move 3", animations = {"15295895753"}, response = "BLOCK_OR_SIDE_DASH_DELAYED_PURSUIT", responseDelay = 0.85},
                [4] = {name = "Blade Master Counter", animations = {"15311685628"}, role = "COUNTER"},
            },
        },
        UNASSIGNED = {
            m1 = {"13532562418", "13532600125", "13532604085", "13294471966"},
            moves = {
                [1] = {name = "Unassigned Move 1", animations = {"101588604872680", "102989537449083", "72533960079559"}, response = "SIDE_DASH_LAND_PURSUIT"},
                [2] = {name = "Unassigned Move 2", animations = {"105442749844047", "131820095363270"}, response = "BLOCK_PUNISH"},
                [3] = {name = "Unassigned Move 3", animations = {"109617620932970"}, response = "BLOCK_PUNISH"},
                [4] = {name = "Unassigned Move 4", animations = {"125955606488863"}, response = "BLOCK_PUNISH"},
            },
        },
    }

local attackTerms = {"attack", "punch", "swing", "strike", "m1", "jab", "uppercut", "slam"}
local blockingTerms = {"blocking", "blockidle", "guarding", "guard"}
local ignoredTerms = {"walk", "run", "idle", "jump", "fall", "land", "block", "guard", "stun", "hurt", "ragdoll", "emote", "hitstun", "gettinghit", "damaged", "hitreact"}

local Detector = {}
Detector.__index = Detector

function AnimationDetection.new()
    local trackHistory = setmetatable({}, {__mode = "k"})

    local detector = setmetatable({
        ignoredAnimationIds = ignoredAnimationIds,
        knownAnimationTimings = knownAnimationTimings,
        blockBypassSlots = blockBypassSlots,
        knownMoveSequences = knownMoveSequences,
        trackHistory = trackHistory,
    }, Detector)

    return detector
end

function Detector:IsIgnored(animationId)
    local numericId = tostring(animationId or ""):match("%d+")
    return numericId ~= nil and self.ignoredAnimationIds[numericId] == true
end

function Detector:GetInfo(animationId)
    local numericId = tostring(animationId or ""):match("%d+")
    if not numericId or self.ignoredAnimationIds[numericId] then return nil end
    return self.knownAnimationTimings[numericId]
end

function Detector:Inspect(character, getHumanoid, nameMatches, attackAnimationProfiles, defaultImpactFraction)
    if not character or type(getHumanoid) ~= "function" or type(nameMatches) ~= "function" then
        return false, false, nil, false
    end

    local humanoid = getHumanoid(character)
    if not humanoid then return false, false, nil, false end

    local animator = humanoid:FindFirstChildOfClass("Animator")
    if not animator then return false, false, nil, false end

    local success, tracks = pcall(function()
        return animator:GetPlayingAnimationTracks()
    end)

    if not success or type(tracks) ~= "table" then return false, false, nil, false end

    local trackHistory = self.trackHistory
    if type(trackHistory) ~= "table" then
        trackHistory = setmetatable({}, {__mode = "k"})
        self.trackHistory = trackHistory
    end

    local profileTable = type(attackAnimationProfiles) == "table" and attackAnimationProfiles or {}
    defaultImpactFraction = tonumber(defaultImpactFraction) or 0.48

    local blocking = false
    local dodging = false
    local bestAttack
    local bestConfidence = 0
    local now = os.clock()

    for _, track in ipairs(tracks) do
        local animationName = tostring(track.Name or "")
        local animationId = ""

        pcall(function()
            if track.Animation then
                animationName ..= " " .. tostring(track.Animation.Name)
                animationId = tostring(track.Animation.AnimationId or "")
            end
        end)

        local numericAnimationId = string.match(animationId, "%d+")
        local excludedAnimation = numericAnimationId and self.ignoredAnimationIds[numericAnimationId] == true
        if not excludedAnimation and not blocking and nameMatches(animationName, blockingTerms) then
            blocking = true
        end

        local knownTiming = not excludedAnimation and numericAnimationId and self.knownAnimationTimings[numericAnimationId]
        local knownDodge = knownTiming and knownTiming.kind == "DODGE"
        local knownCounter = knownTiming and knownTiming.kind == "COUNTER"
        local knownEndPhase = knownTiming and knownTiming.phase == "END"
        local ignored = nameMatches(animationName, ignoredTerms)
        local knownAttack = knownTiming ~= nil and not knownDodge and not knownCounter and not knownEndPhase
        local namedAttack = not excludedAnimation and not knownCounter and (knownAttack or not ignored and not knownDodge and not knownEndPhase and nameMatches(animationName, attackTerms))
        local length = 0
        local timePosition = 0
        local speed = 1
        local looped = false
        local priorityValue = 0

        pcall(function()
            length = tonumber(track.Length) or 0
            timePosition = tonumber(track.TimePosition) or 0
            speed = math.max(0.1, math.abs(tonumber(track.Speed) or 1))
            looped = track.Looped == true
            priorityValue = track.Priority.Value
        end)

        local actionTrack = priorityValue >= Enum.AnimationPriority.Action.Value and not looped and length >= 0.08 and length <= 2.25
        local genericAttack = not excludedAnimation and not knownTiming and not namedAttack and actionTrack and not ignored
        local knownWindowActive = true
        local knownTimeToImpact

        if knownTiming then
            local hasTimingWindow = type(knownTiming.start) == "number" and type(knownTiming.finish) == "number"
            local inKnownWindow = true
            if hasTimingWindow then
                local earlyLead = knownTiming.kind == "M1" and 0.08 or 0.22
                inKnownWindow = timePosition >= math.max(0, knownTiming.start - earlyLead)
                    and timePosition <= knownTiming.finish + 0.08
            end
            if knownDodge then
                if inKnownWindow then dodging = true end
                knownWindowActive = false
            elseif knownEndPhase then
                knownWindowActive = false
            else
                knownWindowActive = inKnownWindow
                if knownWindowActive and hasTimingWindow then
                    knownTimeToImpact = math.max(0, (knownTiming.start - timePosition) / speed)
                end
            end
        end

        if (namedAttack or genericAttack) and knownWindowActive then
            local confidence = knownAttack and 0.99 or namedAttack and 0.90 or 0.43
            if confidence > bestConfidence then
                local history = trackHistory[track]
                local restarted = not history
                    or now - history.lastSeen > 0.32
                    or timePosition + 0.07 < (history.lastTime or 0)

                if restarted then
                    history = {
                        startedAt = now - timePosition / speed,
                        lastTime = timePosition,
                        lastSeen = now,
                    }
                    trackHistory[track] = history
                else
                    history.lastTime = timePosition
                    history.lastSeen = now
                end

                local normalizedTime = length > 0 and math.clamp(timePosition / length, 0, 1) or 0
                local identifier = animationId ~= "" and animationId or string.lower(animationName)
                local timingProfile = profileTable[identifier]
                local impactFraction = math.clamp(
                    tonumber(timingProfile and timingProfile.impactFraction) or defaultImpactFraction,
                    0.20,
                    0.90
                )
                local timeToImpact = knownTiming and knownTimeToImpact
                    or length > 0 and math.max(0, (impactFraction - normalizedTime) * length / speed)
                    or nil

                bestAttack = {
                    source = "ANIMATION",
                    identifier = identifier,
                    animationId = animationId,
                    animationName = animationName,
                    animationKind = knownTiming and knownTiming.kind or "UNKNOWN",
                    animationStyle = knownTiming and knownTiming.style or nil,
                    animationMoveName = knownTiming and knownTiming.moveName or nil,
                    animationMoveSlot = knownTiming and knownTiming.moveSlot or nil,
                    animationMovePhase = knownTiming and knownTiming.phase or nil,
                    animationChainIndex = knownTiming and knownTiming.chainIndex or nil,
                    animationResponse = knownTiming and knownTiming.response or nil,
                    animationResponseDelay = knownTiming and knownTiming.responseDelay or nil,
                    timingStart = knownTiming and knownTiming.start or nil,
                    timingEnd = knownTiming and knownTiming.finish or nil,
                    confidence = confidence,
                    startedAt = history.startedAt,
                    lastSeen = now,
                    timePosition = timePosition,
                    length = length,
                    speed = speed,
                    normalizedTime = normalizedTime,
                    impactFraction = impactFraction,
                    timeToImpact = timeToImpact,
                    sampledAt = now,
                }
                bestConfidence = confidence
            end
        end
    end

    return blocking, bestAttack ~= nil, bestAttack, dodging
end

return AnimationDetection
