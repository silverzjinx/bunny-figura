-- MORROWBELLS

-- Shared state table keeps callbacks below Figura's local/upvalue limit.
local MORROWBELLS_STATE = {}
-- Native player rig, smooth head movement, and floppy rope ears.

vanilla_model.PLAYER:setVisible(false)
vanilla_model.ARMOR:setVisible(false)
vanilla_model.HELD_ITEMS:setVisible(true)

local squapi = require("SquAPI")
 MORROWBELLS_STATE.squassets = require("SquAssets")

 MORROWBELLS_STATE.Root = models.model.Morrowbells
 MORROWBELLS_STATE.Body = MORROWBELLS_STATE.Root.Body
 MORROWBELLS_STATE.Pelvis = MORROWBELLS_STATE.Body.Pelvis
local Torso = MORROWBELLS_STATE.Pelvis.Torso
 MORROWBELLS_STATE.Head = Torso.Head
 MORROWBELLS_STATE.Tail = MORROWBELLS_STATE.Pelvis.Tail
-- Two matching sets of cubes: one crosses left-to-right, the other right-to-left.
 MORROWBELLS_STATE.juggleCubeA = Torso:newItem("JuggleCubeA"):setItem("minecraft:red_concrete"):setDisplayMode("GROUND")
 MORROWBELLS_STATE.juggleCubeB = Torso:newItem("JuggleCubeB"):setItem("minecraft:yellow_concrete"):setDisplayMode("GROUND")
 MORROWBELLS_STATE.juggleCubeC = Torso:newItem("JuggleCubeC"):setItem("minecraft:blue_concrete"):setDisplayMode("GROUND")
 MORROWBELLS_STATE.juggleCubeD = Torso:newItem("JuggleCubeD"):setItem("minecraft:red_concrete"):setDisplayMode("GROUND")
 MORROWBELLS_STATE.juggleCubeE = Torso:newItem("JuggleCubeE"):setItem("minecraft:blue_concrete"):setDisplayMode("GROUND")
 MORROWBELLS_STATE.juggleCubeF = Torso:newItem("JuggleCubeF"):setItem("minecraft:yellow_concrete"):setDisplayMode("GROUND")
for _, item in ipairs({MORROWBELLS_STATE.juggleCubeA, MORROWBELLS_STATE.juggleCubeB, MORROWBELLS_STATE.juggleCubeC, MORROWBELLS_STATE.juggleCubeD, MORROWBELLS_STATE.juggleCubeE, MORROWBELLS_STATE.juggleCubeF}) do
    item:setScale(0.45, 0.45, 0.45)
end

-- Card Trick is rebuilt with Figura SpriteTasks rather than model cubes.
-- Cards are rendered as independent SpriteTasks on the model root,
-- using three separate UV slices of the embedded jester_cards.png sheet.
-- Bundled Blockbench textures are keyed by model-name.texture-name.
-- This model is named "model" and jester_cards.png is stored as model.jester_cards.
local cardTexture = textures["model.jester_cards"]
if not cardTexture then
    -- Also check the original filename in case the avatar was repacked differently.
    cardTexture = textures["jester_cards.png"]
end
if not cardTexture then
    cardTexture = textures:get("jester_cards.png")
end
if not cardTexture then
    -- Final fallback: search the avatar's registered model textures.
    local ok, allTextures = pcall(function() return textures:getTextures() end)
    if ok and allTextures then
        for _, tex in pairs(allTextures) do
            local name = string.lower(tostring(tex:getName() or ""))
            local path = string.lower(tostring(tex:getPath() or ""))
            if name:find("jester_cards", 1, true) or path:find("jester_cards", 1, true) then
                cardTexture = tex
                break
            end
        end
    end
end

 MORROWBELLS_STATE.trickCards = {}
 MORROWBELLS_STATE.cardGlints = {}
if cardTexture then
    for i = 1, 3 do
        local front = MORROWBELLS_STATE.Root:newSprite("JesterCardFront" .. i)
        front:setTexture(cardTexture, 64, 32)
        front:setDimensions(64, 32)
        front:setRegion(16, 24)
        front:setUVPixels((i - 1) * 16, 0)
        front:setSize(16, 24)
        front:setRenderType("CUTOUT")
        front:setLight(15, 15)
        front:setVisible(false)

        local back = MORROWBELLS_STATE.Root:newSprite("JesterCardBack" .. i)
        back:setTexture(cardTexture, 64, 32)
        back:setDimensions(64, 32)
        back:setRegion(16, 24)
        back:setUVPixels(48, 0)
        back:setSize(16, 24)
        back:setRenderType("CUTOUT")
        back:setLight(15, 15)
        back:setVisible(false)

        MORROWBELLS_STATE.trickCards[i] = {front = front, back = back}
    end

    -- Tiny gold-and-ivory glints use the extra two symbols on the texture sheet.
    for i = 1, 6 do
        local glint = MORROWBELLS_STATE.Root:newSprite("JesterGlint" .. i)
        glint:setTexture(cardTexture, 64, 32)
        glint:setDimensions(64, 32)
        glint:setRegion(8, 8)
        glint:setUVPixels(i % 2 == 0 and 56 or 48, 24)
        glint:setSize(8, 8)
        glint:setRenderType("CUTOUT")
        glint:setLight(15, 15)
        glint:setVisible(false)
        MORROWBELLS_STATE.cardGlints[i] = glint
    end
else
    log("Morrowbells: model.jester_cards could not be found; Card Trick sprites were not created.")
end

-- A large, round slime-ball prop for the jester's rolling-ball routine.
 MORROWBELLS_STATE.jesterBall = MORROWBELLS_STATE.Root.JesterBall
-- Keep the ball in world space so Root's extra jump lift and somersault do not
-- carry it. POST_RENDER positions it from the model file's world matrix, using
-- the same local -11.5 offset that gave the ball its preferred placement.
MORROWBELLS_STATE.jesterBall:setParentType("World")
MORROWBELLS_STATE.jesterBall:setOffsetPivot(0, 5, 0)
MORROWBELLS_STATE.jesterBall:setPos(0, 0, 0)
MORROWBELLS_STATE.jesterBall:setScale(1.1, 1.1, 1.1)
MORROWBELLS_STATE.jesterBall:setRot(0, 0, 0)
MORROWBELLS_STATE.jesterBall:setVisible(false)

-- A real Blockbench music box, hidden except during its emergence performance.
 MORROWBELLS_STATE.EldritchMusicBox = MORROWBELLS_STATE.Root.EldritchMusicBox
 MORROWBELLS_STATE.MusicBoxLid = MORROWBELLS_STATE.EldritchMusicBox.MusicBoxLid
 MORROWBELLS_STATE.MusicBoxCrank = MORROWBELLS_STATE.EldritchMusicBox.Crank
MORROWBELLS_STATE.EldritchMusicBox:setVisible(false)

 MORROWBELLS_STATE.LeftLeg = MORROWBELLS_STATE.Root.LeftLeg
 MORROWBELLS_STATE.RightLeg = MORROWBELLS_STATE.Root.RightLeg
 MORROWBELLS_STATE.LeftFoot = MORROWBELLS_STATE.LeftLeg.Foot_L
 MORROWBELLS_STATE.RightFoot = MORROWBELLS_STATE.RightLeg.Foot_R
 MORROWBELLS_STATE.LeftArm = MORROWBELLS_STATE.Pelvis.LeftArm
 MORROWBELLS_STATE.RightArm = MORROWBELLS_STATE.Pelvis.RightArm
 MORROWBELLS_STATE.armsInFirstPerson = false

--------------------------------------------------
-- VANILLA PLAYER RIG
-- Group names now match the visible sides of this model:
-- negative X = left, positive X = right.
--------------------------------------------------

-- Use the avatar's own model hierarchy so vanilla crouch transforms are not inherited.
MORROWBELLS_STATE.Body:setParentType("Model")
MORROWBELLS_STATE.Root.RightLeg:setParentType("Model")
MORROWBELLS_STATE.Root.LeftLeg:setParentType("Model")

-- These group names automatically match Figura's vanilla arm ParentTypes.
-- Remove that extra vanilla arm transform because these arms are animated here.
MORROWBELLS_STATE.LeftArm:setParentType("Model")
MORROWBELLS_STATE.RightArm:setParentType("Model")

-- Preserve the normal leg anchors; only the music-box escape offsets them.
 MORROWBELLS_STATE.boxLegHome = {left = MORROWBELLS_STATE.LeftLeg:getPos(), right = MORROWBELLS_STATE.RightLeg:getPos()}

-- Keep item pivots attached to their matching hands when the model includes them.
-- Inline checks avoid adding locals to Figura's 200-local script limit.
if MORROWBELLS_STATE.RightArm.Hand_R and MORROWBELLS_STATE.RightArm.Hand_R.RightItemPivot then
    MORROWBELLS_STATE.RightArm.Hand_R.RightItemPivot:setParentType("RightItemPivot")
    MORROWBELLS_STATE.RightArm.Hand_R.RightItemPivot:setScale(0.8, 0.8, 0.8)
end

if MORROWBELLS_STATE.LeftArm.Hand_L and MORROWBELLS_STATE.LeftArm.Hand_L.LeftItemPivot then
    MORROWBELLS_STATE.LeftArm.Hand_L.LeftItemPivot:setParentType("LeftItemPivot")
    MORROWBELLS_STATE.LeftArm.Hand_L.LeftItemPivot:setScale(0.8, 0.8, 0.8)
end

--------------------------------------------------
-- HEAD
-- No separate neck group: the head is attached directly to the torso.
--------------------------------------------------

squapi.smoothHead:new({MORROWBELLS_STATE.Head}, 1, 0.1, 1, false)

--------------------------------------------------
-- FLOPPY EARS
-- Keep the ear roots fixed to the head. The SquAPI root spring was adding
-- large rotations on top of head pitch, making the ears sweep through the skull
-- when looking up or down. The flex chains below provide small, safe movement.
--------------------------------------------------

 MORROWBELLS_STATE.leftFlex = {
    MORROWBELLS_STATE.Head.Ear_L.EarHat_L.EarChain_L.EarFlex_L_01,
    MORROWBELLS_STATE.Head.Ear_L.EarHat_L.EarChain_L.EarFlex_L_01.EarFlex_L_02,
    MORROWBELLS_STATE.Head.Ear_L.EarHat_L.EarChain_L.EarFlex_L_01.EarFlex_L_02.EarFlex_L_03,
    MORROWBELLS_STATE.Head.Ear_L.EarHat_L.EarChain_L.EarFlex_L_01.EarFlex_L_02.EarFlex_L_03.EarFlex_L_04,
    MORROWBELLS_STATE.Head.Ear_L.EarHat_L.EarChain_L.EarFlex_L_01.EarFlex_L_02.EarFlex_L_03.EarFlex_L_04.EarFlex_L_05
}

 MORROWBELLS_STATE.rightFlex = {
    MORROWBELLS_STATE.Head.Ear_R.EarHat_R.EarChain_R.EarFlex_R_01,
    MORROWBELLS_STATE.Head.Ear_R.EarHat_R.EarChain_R.EarFlex_R_01.EarFlex_R_02,
    MORROWBELLS_STATE.Head.Ear_R.EarHat_R.EarChain_R.EarFlex_R_01.EarFlex_R_02.EarFlex_R_03,
    MORROWBELLS_STATE.Head.Ear_R.EarHat_R.EarChain_R.EarFlex_R_01.EarFlex_R_02.EarFlex_R_03.EarFlex_R_04,
    MORROWBELLS_STATE.Head.Ear_R.EarHat_R.EarChain_R.EarFlex_R_01.EarFlex_R_02.EarFlex_R_03.EarFlex_R_04.EarFlex_R_05
}

local strength = {0.39, 0.61, 0.83, 1.05, 1.27}
 MORROWBELLS_STATE.ticks = 0
local moveX = 0
local moveZ = 0
 MORROWBELLS_STATE.earX = {0, 0, 0, 0, 0}
 MORROWBELLS_STATE.earZ = {0, 0, 0, 0, 0}
local earXVelocity = {0, 0, 0, 0, 0}
local earZVelocity = {0, 0, 0, 0, 0}
local previousForward = 0
local previousVertical = 0
local previousSideways = 0

-- Tail follow-through and soft idle personality.
 MORROWBELLS_STATE.tailPitch = 0
 MORROWBELLS_STATE.tailYaw = 0
local tailPitchVelocity = 0
local tailYawVelocity = 0
local wasOnGround = false
 MORROWBELLS_STATE.landingAge = -1
 MORROWBELLS_STATE.leftShieldBlend = 0
 MORROWBELLS_STATE.rightShieldBlend = 0

-- Action-wheel emotes. These only play when selected by the player.
-- 1 = bow, 2 = juggle, 3 = bunny hop, 4 = tumble.
 MORROWBELLS_STATE.gestureType = 0
 MORROWBELLS_STATE.gestureTimer = 0
 MORROWBELLS_STATE.gestureDuration = 1
 MORROWBELLS_STATE.lastCardSoundCue = -1
local lastBoxCue = 0
 MORROWBELLS_STATE.musicBoxExitBlend = 0

-- These are generated once by the performer and shared to every viewer by ping.
-- Face IDs: 1 = Fool, 2 = Moon, 3 = Hare. Exactly one Hare is always present.
 MORROWBELLS_STATE.cardFaceOrder = {3, 1, 2}
-- Each card's index points to its final left/center/right destination.
 MORROWBELLS_STATE.cardFinalSlots = {1, 2, 3}
 MORROWBELLS_STATE.ballTrickBlend = 0
 MORROWBELLS_STATE.ballJumpAge = -1
 MORROWBELLS_STATE.ballJumpPower = 0
 MORROWBELLS_STATE.ballJumpDuration = 36
local ballJumpLocked = false
local ballWasAscending = false
 MORROWBELLS_STATE.ballRollAngle = 0
 MORROWBELLS_STATE.ballMomentum = 0
local bellSoundsEnabled = false
local musicTrack = 4
local bellSoundCooldown = 0
local rabbitSqueakNext = 320
-- Gravity Falls melody transcribed from the public NBS arrangement.
-- NBS layer 1 supplies the 88-note melody with event timing.
local gravityFallsEvents = {
    {0, 44},
    {2, 41},
    {4, 36},
    {6, 41},
    {8, 44},
    {10, 41},
    {12, 36},
    {14, 41},
    {16, 44},
    {18, 39},
    {20, 36},
    {22, 39},
    {24, 44},
    {26, 39},
    {28, 36},
    {30, 39},
    {32, 43},
    {34, 40},
    {36, 36},
    {38, 40},
    {40, 43},
    {42, 40},
    {44, 36},
    {46, 40},
    {48, 43},
    {50, 40},
    {52, 36},
    {54, 40},
    {56, 43},
    {58, 40},
    {60, 36},
    {62, 40},
    {64, 41},
    {76, 43},
    {80, 44},
    {96, 48},
    {102, 46},
    {108, 48},
    {112, 39},
    {128, 41},
    {140, 43},
    {144, 44},
    {152, 43},
    {160, 46},
    {168, 48},
    {176, 46},
    {184, 44},
    {196, 44},
    {200, 44},
    {204, 44},
    {208, 48},
    {212, 48},
    {216, 46},
    {220, 44},
    {228, 48},
    {232, 48},
    {236, 48},
    {240, 46},
    {244, 48},
    {248, 46},
    {252, 44},
    {260, 44},
    {264, 44},
    {268, 44},
    {272, 48},
    {276, 48},
    {280, 46},
    {284, 44},
    {292, 48},
    {296, 48},
    {300, 48},
    {308, 52},
    {312, 52},
    {316, 52},
    {324, 44},
    {328, 44},
    {332, 44},
    {336, 48},
    {340, 48},
    {344, 46},
    {348, 44},
    {356, 49},
    {360, 49},
    {364, 49},
    {368, 48},
    {376, 51},
    {384, 48},
    {392, 52},
}
local gravityFallsTempo = 10.75
local gravityFallsLength = 424
local gravityFallsClock = 0
local gravityFallsEventIndex = 1

-- Pop Goes the Weasel: traditional G-major, 6/8 arrangement.
-- Events are measured in eighth-note units from the ABC folk-tune transcription.
local popGoesEvents = {
    {0, 67},
    {2, 67},
    {3, 69},
    {5, 69},
    {6, 71},
    {7, 74},
    {8, 71},
    {9, 67},
    {12, 67},
    {14, 67},
    {15, 69},
    {17, 72},
    {18, 71},
    {21, 67},
    {24, 67},
    {26, 67},
    {27, 69},
    {29, 69},
    {30, 71},
    {31, 74},
    {32, 71},
    {33, 67},
    {36, 76},
    {39, 69},
    {41, 72},
    {42, 71},
    {45, 67},
    {48, 79},
    {51, 76},
    {53, 79},
    {54, 78},
    {55, 81},
    {56, 78},
    {57, 74},
    {60, 79},
    {62, 79},
    {63, 76},
    {65, 79},
    {66, 78},
    {69, 74},
    {71, 71},
    {72, 72},
    {74, 71},
    {75, 72},
    {77, 74},
    {78, 76},
    {80, 78},
    {81, 79},
    {84, 76},
    {87, 69},
    {89, 72},
    {90, 71},
    {93, 67},
}
local popGoesTempo = 160
local popGoesLengthEighths = 96
local popGoesClock = 0
local popGoesEventIndex = 1
local popGoesEighthTicks = 20 * 60 / (popGoesTempo * 2)

-- Lavender Town: the supplied four-page piano score is marked 4/4 at 120 BPM.
-- The opening melody is played in quarter notes with a soft piano-like timbre.
-- Four bars are kept as a phrase and looped cleanly while the track is selected.
local lavenderTownEvents = {
    {0, 72}, {10, 79}, {20, 83}, {30, 78},
    {40, 72}, {50, 79}, {60, 83}, {70, 78},
    {80, 72}, {90, 79}, {100, 83}, {110, 78},
    {120, 72}, {130, 79}, {140, 83}, {150, 78}
}
local lavenderTownLength = 160
local lavenderTownClock = 0
local lavenderTownEventIndex = 1

-- Amazing Digital Circus: pitches follow the user's E-flat letter-note list.
-- Intro/transition/main-section timing is a practical reconstruction because
-- the supplied letter notes do not include note values or rests.
local digitalCircusEvents = {
    {0, "eb"},
    {12, "g"},
    {24, "bb"},
    {36, "D"},
    {48, "Eb"},
    {60, "D"},
    {72, "bb"},
    {84, "g"},
    {96, "ab"},
    {106, "c"},
    {116, "eb"},
    {126, "G"},
    {136, "Ab"},
    {146, "G"},
    {156, "eb"},
    {166, "c"},
    {176, "bb"},
    {196, "eb"},
    {206, "bb"},
    {216, "g"},
    {226, "g"},
    {236, "f"},
    {246, "eb"},
    {256, "bb"},
    {266, "g"},
    {276, "g"},
    {286, "f"},
    {296, "f#"},
    {306, "g"},
    {316, "C"},
    {326, "ab"},
    {336, "ab"},
    {346, "g"},
    {356, "f"},
    {366, "eb"},
    {376, "d"},
    {386, "eb"},
    {396, "f"},
    {406, "g"},
    {416, "ab"},
    {426, "bb"},
    {436, "C"},
    {446, "D"},
    {456, "Eb"},
    {466, "Bb"},
    {476, "G"},
    {486, "G"},
    {496, "F"},
    {506, "Eb"},
    {516, "Bb"},
    {526, "G"},
    {536, "G"},
    {546, "F"},
    {556, "F#"},
    {566, "G"},
    {576, "Eb"},
    {586, "C"},
    {596, "Bb"},
    {606, "Ab"},
    {616, "G"},
    {626, "F"},
    {636, "Eb"},
    {646, "D"},
    {656, "C"},
    {666, "Bb"},
    {676, "Ab"},
    {686, "G"},
    {696, "F"},
    {706, "Eb"},
}
local digitalCircusLength = 716
local digitalCircusTempo = 115
local digitalCircusClock = 0
local digitalCircusEventIndex = 1

-- Original Eldritch Horror score: heavy layered pulses, clashing low intervals,
-- scraping impacts, and occasional piercing upper notes.
-- Original Eldritch Horror score: a slow, irregular descent with dissonant
-- upper stabs, long gaps, and a pulse that never settles into a comfortable beat.
local eldritchHorrorEvents = {
    {0, 31}, {12, 43}, {23, 32}, {37, 61},
    {52, 34}, {64, 46}, {79, 33}, {93, 59},
    {108, 31}, {121, 44}, {136, 30}, {150, 63},
    {166, 32}, {179, 45}, {194, 29}, {209, 60},
    {225, 30}, {240, 47}, {256, 28}, {272, 62},
    {288, 29}, {304, 43}, {320, 27}, {337, 59},
    {353, 28}, {369, 49}, {386, 26}, {402, 64},
    {418, 27}, {434, 55}, {450, 25}, {468, 63}
}
local eldritchHorrorLength = 500

local lastBellBeat = -1
local idleStillTicks = 0
 MORROWBELLS_STATE.idleTapSide = 0
local idleTapNext = 900
 MORROWBELLS_STATE.idleTapAge = -1
 MORROWBELLS_STATE.idleTapStrength = 1
local idlePawTapsEnabled = true
 MORROWBELLS_STATE.rootBasePos = MORROWBELLS_STATE.Root:getPos()
local eldritchMode = false
 MORROWBELLS_STATE.eldritchBlend = 0
local eldritchUnmakingMode = false
 MORROWBELLS_STATE.eldritchUnmakingBlend = 0

 MORROWBELLS_STATE.Face = MORROWBELLS_STATE.Head["Face sculpt"]
 MORROWBELLS_STATE.Jacket = Torso["Jacket_and_ruff"]
 MORROWBELLS_STATE.Muzzle = MORROWBELLS_STATE.Face["Rabbit muzzle"]
 MORROWBELLS_STATE.NoseBridge = MORROWBELLS_STATE.Face["Nose bridge"]

local function resetMusicPlayback()
    gravityFallsClock = 0
    gravityFallsEventIndex = 1
    popGoesClock = 0
    popGoesEventIndex = 1
    digitalCircusClock = 0
    digitalCircusEventIndex = 1
    lavenderTownClock = 0
    lavenderTownEventIndex = 1
    rabbitSqueakNext = MORROWBELLS_STATE.ticks + 320
    lastBellBeat = -1
end

function pings.setEldritchMode(state)
    eldritchMode = state
end

function pings.setEldritchUnmakingMode(state)
    eldritchUnmakingMode = state
end

function pings.setBellSounds(state)
    bellSoundsEnabled = state
    bellSoundCooldown = 0
    resetMusicPlayback()
end

function pings.setMusicTrack(track)
    musicTrack = math.max(1, math.min(5, math.floor(track)))
    resetMusicPlayback()
end

function pings.setIdlePawTaps(state)
    idlePawTapsEnabled = state
    MORROWBELLS_STATE.idleTapAge = -1
    if not state then
        idleStillTicks = 0
    end
end

local function makeCardTrickArrangement(seed)
    -- Small deterministic PRNG: the same seed builds the same trick on every client.
    local state = math.floor(math.abs(tonumber(seed) or 1)) % 2147483647
    if state == 0 then state = 1 end

    local function roll(maximum)
        state = (state * 48271) % 2147483647
        return (state % maximum) + 1
    end

    -- One guaranteed Hare, plus two independently chosen Fool/Moon cards.
    local faces = {3, roll(2), roll(2)}
    -- Shuffle which physical card receives each face.
    for i = 3, 2, -1 do
        local j = roll(i)
        faces[i], faces[j] = faces[j], faces[i]
    end

    -- Independently randomise the three final positions.
    local slots = {1, 2, 3}
    for i = 3, 2, -1 do
        local j = roll(i)
        slots[i], slots[j] = slots[j], slots[i]
    end

    MORROWBELLS_STATE.cardFaceOrder = faces
    MORROWBELLS_STATE.cardFinalSlots = slots
end

local function applyJesterEmote(emote, enabled, cardSeed)
    if emote == "hop" then
        -- Explicit state prevents the owner's local action and ping from
        -- toggling the ball trick straight back off.
        MORROWBELLS_STATE.gestureType = enabled and 3 or (MORROWBELLS_STATE.gestureType == 3 and 0 or MORROWBELLS_STATE.gestureType)
        MORROWBELLS_STATE.gestureTimer = 0
        return
    end

    if emote == "juggle" then
        -- Explicit state makes this toggle safe on both the owner and viewers.
        MORROWBELLS_STATE.gestureType = enabled and 2 or (MORROWBELLS_STATE.gestureType == 2 and 0 or MORROWBELLS_STATE.gestureType)
        MORROWBELLS_STATE.gestureTimer = 0
        return
    end

    local durations = {
        bow = 48, tumble = 78, cards = 420,
        music_box = 480
    }
    local types = {
        bow = 1, tumble = 4, cards = 5,
        music_box = 10
    }
    if emote == "stop" then
        MORROWBELLS_STATE.gestureType = 0
        MORROWBELLS_STATE.gestureTimer = 0
        MORROWBELLS_STATE.musicBoxExitBlend = 0
        lastBoxCue = 0
        return
    end
    MORROWBELLS_STATE.gestureType = types[emote] or 0
    MORROWBELLS_STATE.gestureDuration = durations[emote] or 1
    MORROWBELLS_STATE.gestureTimer = MORROWBELLS_STATE.gestureDuration
    MORROWBELLS_STATE.lastCardSoundCue = -1
    if emote == "cards" then
        makeCardTrickArrangement(cardSeed)
    elseif emote == "music_box" then
        musicTrack = 1
        MORROWBELLS_STATE.musicBoxExitBlend = 0
        lastBoxCue = 0
        resetMusicPlayback()
    end
end

function pings.setJesterEmote(emote, enabled, cardSeed)
    applyJesterEmote(emote, enabled, cardSeed)
end

local function sendJesterEmote(emote)
    local enabled = true
    if emote == "hop" then
        enabled = MORROWBELLS_STATE.gestureType ~= 3
    elseif emote == "juggle" then
        enabled = MORROWBELLS_STATE.gestureType ~= 2
    end

    -- The performer creates one seed and shares it, so all viewers see
    -- the same card identities and the same final random positions.
    local cardSeed = emote == "cards" and math.random(1, 2147483646) or 0
    applyJesterEmote(emote, enabled, cardSeed)
    pings.setJesterEmote(emote, enabled, cardSeed)
end

local function setEldritchMode(state)
    eldritchMode = state
    pings.setEldritchMode(state)
    if not state then
        eldritchUnmakingMode = false
        pings.setEldritchUnmakingMode(false)
    end
    if not state and MORROWBELLS_STATE.gestureType >= 6 then
        sendJesterEmote("stop")
    end
end

local function sendEldritchEmote(emote)
    if not eldritchMode then
        setEldritchMode(true)
    end
    sendJesterEmote(emote)
end

local function applyUnmakingToggle(state)
    if state and not eldritchMode then
        setEldritchMode(true)
    end
    eldritchUnmakingMode = state
    pings.setEldritchUnmakingMode(state)
    if state then
        sounds:playSound("entity.warden.emerge", player:getPos(), 0.62, 0.62, false)
    end
end

-- Procedural walking cycle for the legs and feet.
 MORROWBELLS_STATE.gaitPhase = 0
 MORROWBELLS_STATE.gaitPhaseOld = 0
 MORROWBELLS_STATE.gaitAmount = 0
 MORROWBELLS_STATE.gaitAmountOld = 0
 MORROWBELLS_STATE.gaitSide = 0
 MORROWBELLS_STATE.gaitSideOld = 0
 MORROWBELLS_STATE.jumpBlend = 0
 MORROWBELLS_STATE.jumpBlendOld = 0
 MORROWBELLS_STATE.airPhase = 0
 MORROWBELLS_STATE.airPhaseOld = 0

 function MORROWBELLS_STATE.clamp(value, minimum, maximum)
    return math.max(minimum, math.min(maximum, value))
end

 function MORROWBELLS_STATE.easeBox(value)
    value = MORROWBELLS_STATE.clamp(value, 0, 1)
    return value * value * (3 - 2 * value)
end

events.TICK:register(function()
    MORROWBELLS_STATE.ticks = MORROWBELLS_STATE.ticks + 1
    MORROWBELLS_STATE.eldritchBlend = math.lerp(MORROWBELLS_STATE.eldritchBlend, eldritchMode and 1 or 0, 0.10)
    MORROWBELLS_STATE.eldritchUnmakingBlend = math.lerp(MORROWBELLS_STATE.eldritchUnmakingBlend,
        eldritchUnmakingMode and MORROWBELLS_STATE.eldritchBlend or 0, 0.10)

    if MORROWBELLS_STATE.gestureType == 10 then
        local boxProgress = 1 - MORROWBELLS_STATE.gestureTimer / MORROWBELLS_STATE.gestureDuration
        local boxCue = 0
        if boxProgress >= 0.06 then boxCue = 1 end
        if boxProgress >= 0.32 then boxCue = 2 end
        if boxProgress >= 0.56 then boxCue = 3 end
        if boxProgress >= 0.80 then boxCue = 4 end
        if boxProgress >= 0.95 then boxCue = 5 end
        if boxCue > lastBoxCue then
            if boxCue == 1 then
                sounds:playSound("block.chest.open", player:getPos(), 0.78, 0.72, false)
            elseif boxCue == 2 then
                sounds:playSound("block.wood.hit", player:getPos(), 0.42, 0.72, false)
            elseif boxCue == 3 then
                sounds:playSound("block.note_block.pling", player:getPos(), 0.32, 0.62, false)
            elseif boxCue == 4 then
                sounds:playSound("entity.player.attack.crit", player:getPos(), 0.36, 0.78, false)
            elseif boxCue == 5 then
                sounds:playSound("block.chest.close", player:getPos(), 0.72, 0.82, false)
            end
            lastBoxCue = boxCue
        end
    else
        if MORROWBELLS_STATE.gestureType == 0 and MORROWBELLS_STATE.musicBoxExitBlend == 0 and lastBoxCue > 0 then
            MORROWBELLS_STATE.musicBoxExitBlend = 1
        end
        if MORROWBELLS_STATE.musicBoxExitBlend > 0.001 then
            MORROWBELLS_STATE.musicBoxExitBlend = math.lerp(MORROWBELLS_STATE.musicBoxExitBlend, 0, 0.045)
        else
            MORROWBELLS_STATE.musicBoxExitBlend = 0
            lastBoxCue = 0
        end
    end

    if eldritchMode and MORROWBELLS_STATE.ticks % 28 == 0 then
        particles:newParticle(
            "dust 0.025 0.03 0.035 0.75",
            player:getPos() + vec(0, 1.25, 0),
            vec(0, 0.025, 0)
        )
    end

    local forward = MORROWBELLS_STATE.clamp(MORROWBELLS_STATE.squassets.forwardVel(), -1.0, 1.0)
    local vertical = MORROWBELLS_STATE.clamp(MORROWBELLS_STATE.squassets.verticalVel(), -1.0, 1.0)
    local sideways = MORROWBELLS_STATE.clamp(MORROWBELLS_STATE.squassets.sideVel(), -1.0, 1.0)

    moveX = MORROWBELLS_STATE.clamp(-forward * 27 - vertical * 11, -33, 33)
    moveZ = MORROWBELLS_STATE.clamp(sideways * 27, -27, 27)

    -- Acceleration catches starts, stops, jumps, landings, and turns.
    -- Follow-through increases gradually toward the bell ends.
    local forwardAccel = MORROWBELLS_STATE.clamp(forward - previousForward, -0.45, 0.45)
    local verticalAccel = MORROWBELLS_STATE.clamp(vertical - previousVertical, -0.65, 0.65)
    local sideAccel = MORROWBELLS_STATE.clamp(sideways - previousSideways, -0.45, 0.45)
    previousForward = forward
    previousVertical = vertical
    previousSideways = sideways

    for i = 1, 5 do
        local weight = 0.45 + i * 0.18
        local targetX = MORROWBELLS_STATE.clamp(-forwardAccel * 24 - verticalAccel * 9, -9, 9) * weight
        local targetZ = MORROWBELLS_STATE.clamp(sideAccel * 22, -8, 8) * weight
        earXVelocity[i] = (earXVelocity[i] + (targetX - MORROWBELLS_STATE.earX[i]) * 0.34) * 0.72
        earZVelocity[i] = (earZVelocity[i] + (targetZ - MORROWBELLS_STATE.earZ[i]) * 0.34) * 0.72
        MORROWBELLS_STATE.earX[i] = MORROWBELLS_STATE.clamp(MORROWBELLS_STATE.earX[i] + earXVelocity[i], -10, 10)
        MORROWBELLS_STATE.earZ[i] = MORROWBELLS_STATE.clamp(MORROWBELLS_STATE.earZ[i] + earZVelocity[i], -9, 9)
    end

    local speed = math.sqrt(forward * forward + sideways * sideways)
    local onGround = player:isOnGround()

    -- Bell notes get a soft plucked-harp backing and an occasional high chime.
    -- This keeps the rabbit's little music-box sound full without overpowering it.
    local function playMusicBell(pitch, noteIndex)
        local soundPos = player:getPos() + vec(0, 1.65, 0)
        if musicTrack == 5 then
            -- Lavender Town piano: soft harp notes with a faint pling overtone.
            sounds:playSound("block.note_block.harp", soundPos, 0.58, pitch, false)
            if noteIndex % 4 == 0 then
                sounds:playSound("block.note_block.pling", soundPos, 0.16,
                    math.min(pitch * 1.55, 2.0), false)
            end
        elseif musicTrack == 4 then
            -- Unstable low drone, heartbeat thumps, and rare distant warden-like groans.
            sounds:playSound("block.note_block.didgeridoo", soundPos, 0.36,
                math.max(0.50, math.min(1.15, pitch * 2.4)), false)
            sounds:playSound("block.note_block.bass", soundPos, 0.24,
                math.max(0.50, math.min(0.95, pitch * 1.7)), false)
            if noteIndex % 2 == 0 then
                sounds:playSound("block.note_block.basedrum", soundPos, 0.22, 0.52, false)
            end
            if noteIndex % 3 == 0 then
                sounds:playSound("block.note_block.pling", soundPos, 0.15,
                    math.max(1.55, math.min(2.0, pitch * 5.5)), false)
            end
            if noteIndex % 4 == 0 then
                sounds:playSound("entity.warden.heartbeat", soundPos, 0.20, 0.58, false)
            end
            if noteIndex % 7 == 0 then
                sounds:playSound("entity.warden.ambient", soundPos, 0.14, 0.52, false)
            end
            if noteIndex % 9 == 0 then
                sounds:playSound("entity.warden.roar", soundPos, 0.12, 0.58, false)
            end
            if noteIndex % 5 == 0 then
                sounds:playSound("block.sculk_sensor.clicking", soundPos, 0.10, 0.52, false)
            end
        else
            sounds:playSound("block.note_block.bell", soundPos, 0.48, pitch, false)
            if noteIndex % 8 == 0 then
                sounds:playSound("block.note_block.chime", soundPos, 0.26, math.min(pitch * 2, 2.0), false)
            elseif noteIndex % 4 == 0 then
                sounds:playSound("block.note_block.harp", soundPos, 0.30, pitch * 0.5, false)
            end
        end
    end

    local function bellNotePitch(note)
        local letter = note:sub(1, 1):upper()
        local accidental = note:sub(2)
        -- Pitch is relative to F#4, the note-block pitch at 1.0.
        local semitones = {
            C = -6, ["C#"] = -5, Db = -5, D = -4,
            ["D#"] = -3, Eb = -3, E = -2, F = -1,
            ["F#"] = 0, Gb = 0, G = 1, ["G#"] = 2,
            Ab = 2, A = 3, ["A#"] = 4, Bb = 4, B = 5
        }
        local offset = semitones[letter .. accidental] or semitones[letter] or 0
        -- Lowercase = lower octave; uppercase = higher octave.
        if note:sub(1, 1) == note:sub(1, 1):lower() then
            offset = offset - 12
        end
        return 2 ^ (offset / 12)
    end

    -- Songs advance during ordinary walking, sprinting, and jumps.
    -- They pause when the player is standing still, then resume at the same spot.
    local musicMoving = speed > 0.025 or not onGround or MORROWBELLS_STATE.gestureType == 10
    if (bellSoundsEnabled or MORROWBELLS_STATE.gestureType == 10) and musicMoving
        and MORROWBELLS_STATE.gestureType ~= 5 and lastBellBeat ~= MORROWBELLS_STATE.ticks then
        lastBellBeat = MORROWBELLS_STATE.ticks
        if musicTrack == 2 then
            -- Gravity Falls: exact event positions from the public NBS arrangement.
            gravityFallsClock = gravityFallsClock + gravityFallsTempo / 20
            while gravityFallsEventIndex <= #gravityFallsEvents do
                local event = gravityFallsEvents[gravityFallsEventIndex]
                if event[1] > gravityFallsClock then break end
                playMusicBell(2 ^ ((event[2] - 45) / 12), gravityFallsEventIndex)
                gravityFallsEventIndex = gravityFallsEventIndex + 1
            end
            if gravityFallsClock >= gravityFallsLength then
                gravityFallsClock = 0
                gravityFallsEventIndex = 1
            end

        elseif musicTrack == 1 then
            -- Pop Goes the Weasel: eighth-note rhythm in 6/8, approximately 157 BPM.
            popGoesClock = popGoesClock + 1
            while popGoesEventIndex <= #popGoesEvents do
                local event = popGoesEvents[popGoesEventIndex]
                local eventTick = event[1] * popGoesEighthTicks
                if eventTick > popGoesClock then break end
                playMusicBell(2 ^ ((event[2] - 66) / 12), popGoesEventIndex)
                popGoesEventIndex = popGoesEventIndex + 1
            end
            if popGoesClock >= popGoesLengthEighths * popGoesEighthTicks then
                popGoesClock = 0
                popGoesEventIndex = 1
            end

        elseif musicTrack == 3 then
            -- Amazing Digital Circus: note order from the supplied score.
            -- Timing uses a slower intro and a brighter, quicker main section.
            digitalCircusClock = digitalCircusClock + 1
            while digitalCircusEventIndex <= #digitalCircusEvents do
                local event = digitalCircusEvents[digitalCircusEventIndex]
                -- Event spacing was drafted at 120 BPM; scale it to the
                -- 115 BPM tempo listed for the original theme.
                local eventTick = event[1] * 120 / digitalCircusTempo
                if eventTick > digitalCircusClock then break end
                playMusicBell(bellNotePitch(event[2]), digitalCircusEventIndex)
                digitalCircusEventIndex = digitalCircusEventIndex + 1
            end
            if digitalCircusClock >= digitalCircusLength * 120 / digitalCircusTempo then
                digitalCircusClock = 0
                digitalCircusEventIndex = 1
            end

        elseif musicTrack == 4 then
            -- Slow, irregular descent; use a low register so the drone has real weight.
            digitalCircusClock = digitalCircusClock + 1
            while digitalCircusEventIndex <= #eldritchHorrorEvents do
                local event = eldritchHorrorEvents[digitalCircusEventIndex]
                if event[1] > digitalCircusClock then break end
                playMusicBell(2 ^ ((event[2] - 45) / 12), digitalCircusEventIndex)
                digitalCircusEventIndex = digitalCircusEventIndex + 1
            end
            if digitalCircusClock >= eldritchHorrorLength then
                digitalCircusClock = 0
                digitalCircusEventIndex = 1
            end

        elseif musicTrack == 5 then
            lavenderTownClock = lavenderTownClock + 1
            while lavenderTownEventIndex <= #lavenderTownEvents do
                local event = lavenderTownEvents[lavenderTownEventIndex]
                if event[1] > lavenderTownClock then break end
                playMusicBell(2 ^ ((event[2] - 66) / 12), lavenderTownEventIndex)
                lavenderTownEventIndex = lavenderTownEventIndex + 1
            end
            if lavenderTownClock >= lavenderTownLength then
                lavenderTownClock = 0
                lavenderTownEventIndex = 1
            end

        end

        -- Tiny rabbit footfalls: soft wooden taps, less frequent than real footsteps.
        if onGround and speed > 0.10 and MORROWBELLS_STATE.ticks % 18 == 0 then
            local tapPitch = player:isSprinting() and 1.18 or 1.04
            sounds:playSound("block.wood.step", player:getPos(), 0.42, tapPitch, false)
        end

        -- A gentle rabbit squeak now and then, like the little musician between phrases.
        if MORROWBELLS_STATE.ticks >= rabbitSqueakNext then
            sounds:playSound("entity.rabbit.ambient", player:getPos() + vec(0, 1.1, 0),
                1.0, 0.92 + (MORROWBELLS_STATE.ticks % 7) * 0.035, false)
            rabbitSqueakNext = MORROWBELLS_STATE.ticks + 260 + (MORROWBELLS_STATE.ticks % 180)
        end
    end

    -- Very occasional alternating paw thump while standing completely still.
    -- The visual lift and sound are triggered together, and can be disabled.
    if onGround and speed < 0.025 and MORROWBELLS_STATE.gestureType == 0 then
        idleStillTicks = idleStillTicks + 1
    else
        idleStillTicks = 0
    end
    if MORROWBELLS_STATE.idleTapAge >= 0 then
        MORROWBELLS_STATE.idleTapAge = MORROWBELLS_STATE.idleTapAge + 1
        if MORROWBELLS_STATE.idleTapAge > 18 then MORROWBELLS_STATE.idleTapAge = -1 end
    end
    if idlePawTapsEnabled and idleStillTicks >= idleTapNext then
        MORROWBELLS_STATE.idleTapSide = 1 - MORROWBELLS_STATE.idleTapSide
        MORROWBELLS_STATE.idleTapStrength = 0.9 + (MORROWBELLS_STATE.ticks % 5) * 0.12
        MORROWBELLS_STATE.idleTapAge = 0
        -- Wait another 45–90 seconds of uninterrupted idling before the next tap.
        idleTapNext = idleStillTicks + 900 + (MORROWBELLS_STATE.ticks % 900)
        sounds:playSound("block.wooden_pressure_plate.click_on",
            player:getPos() + vec(0, 0.08, 0),
            0.10 + (MORROWBELLS_STATE.ticks % 3) * 0.015, 0.82 + (MORROWBELLS_STATE.ticks % 5) * 0.045, false)
    end

    -- Detect jumps only while the rolling-ball trick is active.
    -- A rising-velocity edge avoids retriggering throughout the same jump.
    local playerVelocity = player:getVelocity()

    -- Convert the player's real horizontal speed into the matching wheel
    -- rotation. One block is 16 model units; the ball radius is 5.5 model
    -- units at its current 1.1 scale. Backwards travel naturally reverses it.
    local bodyYawRad = math.rad(player:getBodyYaw())
    local forwardSpeed = -playerVelocity.x * math.sin(bodyYawRad)
        + playerVelocity.z * math.cos(bodyYawRad)
    if MORROWBELLS_STATE.gestureType == 3 then
        MORROWBELLS_STATE.ballRollAngle = MORROWBELLS_STATE.ballRollAngle
            - forwardSpeed * (16 / 5.5) * (180 / math.pi) * 0.9
    end
    local targetBallMomentum = MORROWBELLS_STATE.gestureType == 3 and MORROWBELLS_STATE.clamp(forwardSpeed / 0.18, -1, 1) or 0
    MORROWBELLS_STATE.ballMomentum = math.lerp(MORROWBELLS_STATE.ballMomentum, targetBallMomentum, 0.22)

    local ascending = not onGround and playerVelocity.y > 0.12

    -- A quiet vanilla rabbit hop sound when the music-enabled bunny takes off.
    if bellSoundsEnabled and musicMoving and MORROWBELLS_STATE.gestureType ~= 5 and ascending and wasOnGround then
        sounds:playSound("entity.rabbit.jump", player:getPos(), 1.5, 1.12, false)
    end

    -- Keep one jump animation active until it has completed AND the player
    -- has physically landed. This stops repeated sprint-jumps from restarting
    -- the flip halfway through its previous landing.
    if ballJumpLocked and MORROWBELLS_STATE.ballJumpAge >= MORROWBELLS_STATE.ballJumpDuration and onGround then
        MORROWBELLS_STATE.ballJumpAge = -1
        ballJumpLocked = false
    end

    if MORROWBELLS_STATE.gestureType == 3 and ascending and not ballJumpLocked then
        MORROWBELLS_STATE.ballJumpAge = 0
        ballJumpLocked = true
        -- A very high hop for the one-block avatar, with an even taller sprint jump.
        MORROWBELLS_STATE.ballJumpPower = player:isSprinting() and 94 or 78
        MORROWBELLS_STATE.ballJumpDuration = player:isSprinting() and 44 or 40
    end
    ballWasAscending = ascending
    if MORROWBELLS_STATE.ballJumpAge >= 0 then
        MORROWBELLS_STATE.ballJumpAge = math.min(MORROWBELLS_STATE.ballJumpAge + 1, MORROWBELLS_STATE.ballJumpDuration)
    end

    -- Detect shields in either physical hand, accounting for the player's
    -- main-hand preference (right- or left-handed).
    local mainHand = player:getHeldItem(false)
    local offHand = player:getHeldItem(true)
    local mainHasShield = mainHand:getID() == "minecraft:shield"
    local offHasShield = offHand:getID() == "minecraft:shield"
    local leftHanded = player:isLeftHanded()
    local leftHasShield = (mainHasShield and leftHanded) or (offHasShield and not leftHanded)
    local rightHasShield = (mainHasShield and not leftHanded) or (offHasShield and leftHanded)
    MORROWBELLS_STATE.leftShieldBlend = math.lerp(MORROWBELLS_STATE.leftShieldBlend, leftHasShield and 1 or 0, leftHasShield and 0.28 or 0.22)
    MORROWBELLS_STATE.rightShieldBlend = math.lerp(MORROWBELLS_STATE.rightShieldBlend, rightHasShield and 1 or 0, rightHasShield and 0.28 or 0.22)

    -- Tail reacts to starts, stops, jumps, and changes of direction.
    local tailTargetPitch = MORROWBELLS_STATE.clamp(-forwardAccel * 28 - verticalAccel * 13, -11, 11)
    local tailTargetYaw = MORROWBELLS_STATE.clamp(sideAccel * 24, -9, 9)
    tailPitchVelocity = (tailPitchVelocity + (tailTargetPitch - MORROWBELLS_STATE.tailPitch) * 0.30) * 0.73
    tailYawVelocity = (tailYawVelocity + (tailTargetYaw - MORROWBELLS_STATE.tailYaw) * 0.30) * 0.73
    MORROWBELLS_STATE.tailPitch = MORROWBELLS_STATE.clamp(MORROWBELLS_STATE.tailPitch + tailPitchVelocity, -12, 12)
    MORROWBELLS_STATE.tailYaw = MORROWBELLS_STATE.clamp(MORROWBELLS_STATE.tailYaw + tailYawVelocity, -10, 10)

    -- A short, soft recoil when the feet touch down.
    if onGround and not wasOnGround then
        MORROWBELLS_STATE.landingAge = 0
    end
    wasOnGround = onGround
    if MORROWBELLS_STATE.landingAge >= 0 then
        MORROWBELLS_STATE.landingAge = MORROWBELLS_STATE.landingAge + 1
        if MORROWBELLS_STATE.landingAge > 12 then MORROWBELLS_STATE.landingAge = -1 end
    end

    -- The card trick stops with the cards face-down. Crouching is the
    -- magician's cue to continue and reveal the shuffled faces.
    if MORROWBELLS_STATE.gestureType == 5 and MORROWBELLS_STATE.gestureTimer <= 126 and MORROWBELLS_STATE.gestureTimer > 0
        and player:getPose() ~= "CROUCHING" then
        -- Hold the suspense pose until the performer crouches.
    elseif MORROWBELLS_STATE.gestureTimer > 0 then
        MORROWBELLS_STATE.gestureTimer = MORROWBELLS_STATE.gestureTimer - 1
        if MORROWBELLS_STATE.gestureTimer <= 0 then
            MORROWBELLS_STATE.gestureType = 0
        end
    end

    -- Smoothly blend the ball trick on and off instead of snapping the pose.
    local ballTrickTarget = MORROWBELLS_STATE.gestureType == 3 and 1 or 0
    MORROWBELLS_STATE.ballTrickBlend = math.lerp(MORROWBELLS_STATE.ballTrickBlend, ballTrickTarget, 0.18)
    if ballTrickTarget == 1 and MORROWBELLS_STATE.ballTrickBlend > 0.995 then
        MORROWBELLS_STATE.ballTrickBlend = 1
    elseif ballTrickTarget == 0 and MORROWBELLS_STATE.ballTrickBlend < 0.005 then
        MORROWBELLS_STATE.ballTrickBlend = 0
    end

    -- Keep the previous tick's values so RENDER can interpolate between them.
    MORROWBELLS_STATE.gaitPhaseOld = MORROWBELLS_STATE.gaitPhase
    MORROWBELLS_STATE.gaitAmountOld = MORROWBELLS_STATE.gaitAmount
    MORROWBELLS_STATE.gaitSideOld = MORROWBELLS_STATE.gaitSide
    MORROWBELLS_STATE.jumpBlendOld = MORROWBELLS_STATE.jumpBlend
    MORROWBELLS_STATE.airPhaseOld = MORROWBELLS_STATE.airPhase

    local targetAmount = onGround and MORROWBELLS_STATE.clamp(speed / 0.13, 0, 1) or 0
    MORROWBELLS_STATE.gaitAmount = math.lerp(MORROWBELLS_STATE.gaitAmount, targetAmount, onGround and 0.42 or 0.18)
    MORROWBELLS_STATE.jumpBlend = math.lerp(MORROWBELLS_STATE.jumpBlend, onGround and 0 or 1, onGround and 0.30 or 0.24)
    MORROWBELLS_STATE.gaitSide = sideways

    -- The stride keeps moving in the air instead of freezing until landing.
    if speed > 0.001 then
        MORROWBELLS_STATE.gaitPhase = MORROWBELLS_STATE.gaitPhase + speed * (onGround and 4.8 or 3.6)
    end
    MORROWBELLS_STATE.airPhase = MORROWBELLS_STATE.airPhase + 0.34 + math.abs(vertical) * 0.18
end)

-- Separate card routine: its temporary locals live outside the large RENDER callback.
function MORROWBELLS_STATE.renderCardTrick(gestureProgress)
    -- Full hare-jester routine: produce the cards one at a time, orbit them,
    -- turn every back toward the audience for the switcheroo, then reveal a
    -- deliberately scrambled order in a wide, readable fan.
    local cardProgress = MORROWBELLS_STATE.gestureType == 5 and MORROWBELLS_STATE.clamp(gestureProgress, 0, 1) or 0
    local function smooth01(t)
        t = MORROWBELLS_STATE.clamp(t, 0, 1)
        return t * t * (3 - 2 * t)
    end

    -- A few quiet music-box cues punctuate the three productions and the swap.
    if MORROWBELLS_STATE.gestureType == 5 then
        local cue = 0
        if cardProgress >= 0.02 then cue = 1 end
        if cardProgress >= 0.12 then cue = 2 end
        if cardProgress >= 0.22 then cue = 3 end
        if cardProgress >= 0.46 then cue = 4 end
        if cardProgress >= 0.70 then cue = 5 end
        if cardProgress >= 0.84 then cue = 6 end
        if cue ~= MORROWBELLS_STATE.lastCardSoundCue then
            local pitches = {[1] = 1.22, [2] = 1.48, [3] = 1.70, [4] = 0.78, [5] = 1.92, [6] = 1.28}
            local sound = cue == 4 and "block.note_block.chime" or "block.note_block.pling"
            if cue > 0 then
                sounds:playSound(sound, player:getPos() + vec(0, 1.2, 0), 0.48, pitches[cue], false)
            end
            MORROWBELLS_STATE.lastCardSoundCue = cue
        end
    else
        MORROWBELLS_STATE.lastCardSoundCue = -1
    end

    -- The cards turn face-down BEFORE they stack. The backs stay toward
    -- the audience during the secret switch, then the faces turn back up.
    local flipDown = smooth01((cardProgress - 0.28) / 0.14)
    local flipUp = smooth01((cardProgress - 0.84) / 0.10)
    local flipAngle = 180 * flipDown * (1 - flipUp)
    local stackT = smooth01((cardProgress - 0.42) / 0.13)
    local spreadT = smooth01((cardProgress - 0.70) / 0.14)

    for i, card in ipairs(MORROWBELLS_STATE.trickCards) do
        local side = i - 2
        -- Each card is dealt from the hand into its own opening position.
        local spawnStart = (i - 1) * 0.08
        local spawnT = smooth01((cardProgress - spawnStart) / 0.13)
        local handX, handY = 5.0, 14.0
        local openingX = side * 9.0
        local openingY = 18.25 + (i == 2 and 0.45 or 0)
        local spawnX = math.lerp(handX, openingX, spawnT)
        local spawnY = math.lerp(handY, openingY, spawnT)
            + math.sin(spawnT * math.pi) * 1.0

        -- Exactly one Hare and a random final permutation are chosen once
        -- per performance and shared to everyone watching.
        local destinationSlot = MORROWBELLS_STATE.cardFinalSlots[i]
        local destinationX = (destinationSlot - 2) * 9.0
        local destinationY = 18.25 + (destinationSlot == 2 and 0.45 or 0)

        local baseX = math.lerp(spawnX, 0, stackT)
        local baseY = math.lerp(spawnY, 18.25, stackT)
        if cardProgress >= 0.70 then
            baseX = math.lerp(0, destinationX, spreadT)
            baseY = math.lerp(18.25, destinationY, spreadT)
        end

        -- Keep the three card faces layered while stacked, then fan them out.
        local stackAmount = stackT * (1 - spreadT)
        local layerDepth = (i - 2) * 0.035 * stackAmount
        local roll = (side * 10) * (1 - stackT)
            + side * 5 * spreadT
        local scale = 0.20 * spawnT
        if cardProgress >= 0.30 then scale = 0.20 end

        -- Hold the completed stack for roughly three seconds before the reveal.
        if cardProgress >= 0.55 and cardProgress <= 0.70 then
            baseX = 0
            baseY = 18.25
        end
        if cardProgress >= 0.84 then
            baseX = destinationX
            baseY = destinationY + math.sin(MORROWBELLS_STATE.ticks * 0.08 + i) * 0.035
        end

        -- Return the revealed cards to the hand one at a time.
        local returnStart = 0.92 + (i - 1) * 0.02
        local individualReturn = smooth01((cardProgress - returnStart) / 0.07)
        local finalX = baseX
        local finalY = baseY
        if cardProgress >= 0.92 then
            finalX = math.lerp(destinationX, handX, individualReturn)
            finalY = math.lerp(destinationY, handY, individualReturn)
                + math.sin(individualReturn * math.pi) * 1.0
            scale = 0.20 * (1 - individualReturn)
            roll = roll + individualReturn * side * 30
        end

        -- Rotate around the card's visual center so the cards stay aligned.
        local halfWidth = 8 * scale
        local halfHeight = 12 * scale
        local rollRad = math.rad(roll)
        local anchorX = finalX + halfWidth * math.cos(rollRad) - halfHeight * math.sin(rollRad)
        local anchorY = finalY + halfWidth * math.sin(rollRad) + halfHeight * math.cos(rollRad)
        local visible = MORROWBELLS_STATE.gestureType == 5 and scale > 0.006
        local frontFacing = flipAngle < 90
        local backFacing = not frontFacing
        local flipY = flipAngle

        card.front:setUVPixels((MORROWBELLS_STATE.cardFaceOrder[i] - 1) * 16, 0)
        card.front:setVisible(visible and frontFacing)
        card.front:setPos(anchorX, anchorY, -7.25 + layerDepth)
        card.front:setRot(0, flipY, roll)
        card.front:setScale(scale, scale, 1)

        -- The reverse-side sprite carries the card back while the card turns.
        card.back:setVisible(visible and backFacing)
        card.back:setPos(anchorX, anchorY + 0.015, -7.30 + layerDepth)
        card.back:setRot(0, flipY + 180, roll)
        card.back:setScale(scale, scale, 1)
    end

    -- Stage magic: a shimmer as the cards turn down, a bright burst for
    -- the hidden switch, and a second flourish as the winning card is shown.
    local turnSpark = smooth01((cardProgress - 0.30) / 0.035)
        * (1 - smooth01((cardProgress - 0.46) / 0.05))
    local swapSpark = smooth01((cardProgress - 0.48) / 0.035)
        * (1 - smooth01((cardProgress - 0.68) / 0.05))
    local revealSpark = smooth01((cardProgress - 0.84) / 0.035)
        * (1 - smooth01((cardProgress - 0.98) / 0.04))
    local sparkleWindow = math.max(turnSpark, swapSpark, revealSpark)
    for i, glint in ipairs(MORROWBELLS_STATE.cardGlints) do
        local phase = MORROWBELLS_STATE.ticks * 0.17 + i * (math.pi * 2 / #MORROWBELLS_STATE.cardGlints)
        local pulse = 0.55 + 0.45 * math.sin(MORROWBELLS_STATE.ticks * 0.43 + i * 1.9)
        local radius = 6.4 + math.sin(phase * 1.7) * 1.2
        local gx = math.cos(phase) * radius
        local gy = 18.5 + math.sin(phase) * 3.4
        local size = (0.045 + pulse * 0.085) * sparkleWindow
        glint:setVisible(MORROWBELLS_STATE.gestureType == 5 and size > 0.004)
        glint:setPos(gx + 4 * size, gy + 4 * size, -7.65)
        glint:setRot(0, 0, MORROWBELLS_STATE.ticks * (i % 2 == 0 and 3.2 or -3.2))
        glint:setScale(size, size, 1)
    end
end

events.RENDER:register(function(delta, context)
    -- The custom arms normally stay in the model's manually animated rig.
    -- In first person, temporarily attach them to Figura's vanilla arm pivots,
    -- cancelling their Blockbench world-space pivot so the first-person arm
    -- transform places them in front of the camera.
    local firstPerson = context == "FIRST_PERSON"
    -- Keep the custom head out of the local first-person camera. Spell-casting
    -- animations can move the player rig forward and clip the head into view.
    -- It becomes visible again automatically in third-person/other contexts.
    MORROWBELLS_STATE.Head:setVisible(not firstPerson)
    if firstPerson ~= MORROWBELLS_STATE.armsInFirstPerson then
        if firstPerson then
            MORROWBELLS_STATE.LeftArm:setParentType("LeftArm")
            MORROWBELLS_STATE.LeftArm:setPos(4.03, -21.36, 0)
            MORROWBELLS_STATE.RightArm:setParentType("RightArm")
            MORROWBELLS_STATE.RightArm:setPos(-4.03, -21.36, 0)
        else
            MORROWBELLS_STATE.LeftArm:setParentType("Model")
            MORROWBELLS_STATE.LeftArm:setPos(0, 0, 0)
            MORROWBELLS_STATE.RightArm:setParentType("Model")
            MORROWBELLS_STATE.RightArm:setPos(0, 0, 0)
        end
        MORROWBELLS_STATE.armsInFirstPerson = firstPerson
    end

    local isCrouching = player:getPose() == "CROUCHING"

    -- Near-black charcoal and cold ash: no bright purple or red accents.
    -- Colour returns smoothly to the original jester palette when switched off.
    -- Tint only the character rig, never the music box sitting beside it.
    MORROWBELLS_STATE.Body:setColor(math.lerp(1, 0.055, MORROWBELLS_STATE.eldritchBlend),
        math.lerp(1, 0.075, MORROWBELLS_STATE.eldritchBlend), math.lerp(1, 0.115, MORROWBELLS_STATE.eldritchBlend))
    MORROWBELLS_STATE.LeftLeg:setColor(math.lerp(1, 0.055, MORROWBELLS_STATE.eldritchBlend),
        math.lerp(1, 0.075, MORROWBELLS_STATE.eldritchBlend), math.lerp(1, 0.115, MORROWBELLS_STATE.eldritchBlend))
    MORROWBELLS_STATE.RightLeg:setColor(math.lerp(1, 0.055, MORROWBELLS_STATE.eldritchBlend),
        math.lerp(1, 0.075, MORROWBELLS_STATE.eldritchBlend), math.lerp(1, 0.115, MORROWBELLS_STATE.eldritchBlend))
    MORROWBELLS_STATE.Jacket:setColor(math.lerp(1, 0.045, MORROWBELLS_STATE.eldritchBlend),
        math.lerp(1, 0.025, MORROWBELLS_STATE.eldritchBlend), math.lerp(1, 0.075, MORROWBELLS_STATE.eldritchBlend))
    MORROWBELLS_STATE.Face:setColor(math.lerp(1, 0.23, MORROWBELLS_STATE.eldritchBlend),
        math.lerp(1, 0.26, MORROWBELLS_STATE.eldritchBlend), math.lerp(1, 0.31, MORROWBELLS_STATE.eldritchBlend))
    MORROWBELLS_STATE.Muzzle:setColor(math.lerp(1, 0.44, MORROWBELLS_STATE.eldritchBlend),
        math.lerp(1, 0.48, MORROWBELLS_STATE.eldritchBlend), math.lerp(1, 0.39, MORROWBELLS_STATE.eldritchBlend))

    -- General idle fidgets only run while grounded, still, and outside other emotes.
    local idleBlend = MORROWBELLS_STATE.clamp(1 - MORROWBELLS_STATE.gaitAmount * 2.5, 0, 1)
    if not player:isOnGround() or isCrouching or MORROWBELLS_STATE.gestureType ~= 0
        or MORROWBELLS_STATE.gestureTimer > 0 or MORROWBELLS_STATE.ballTrickBlend > 0.01 or MORROWBELLS_STATE.eldritchBlend > 0.01 then
        idleBlend = 0
    end

    local idleEarFidget = (math.sin(MORROWBELLS_STATE.ticks * 0.038) * 0.65
        + math.sin(MORROWBELLS_STATE.ticks * 0.015 + 1.7) * 0.35) * idleBlend
    for i = 1, 5 do
        -- Small staggered ear movement layered under the existing spring physics.
        local phase = MORROWBELLS_STATE.ticks * 0.085 - i * 0.55
        local idle = math.sin(phase) * 0.35 + idleEarFidget * (1 - i * 0.08)
        local idle2 = math.sin(phase + 0.75) * 0.35 + idleEarFidget * (0.75 - i * 0.06)
        MORROWBELLS_STATE.leftFlex[i]:setRot(
            MORROWBELLS_STATE.earX[i] + idle + MORROWBELLS_STATE.eldritchUnmakingBlend * math.sin(MORROWBELLS_STATE.ticks * 0.13 + i * 0.8) * (7 + i * 2),
            0,
            MORROWBELLS_STATE.earZ[i] + MORROWBELLS_STATE.eldritchUnmakingBlend * math.sin(MORROWBELLS_STATE.ticks * 0.16 + i) * (5 + i)
        )
        MORROWBELLS_STATE.rightFlex[i]:setRot(
            MORROWBELLS_STATE.earX[i] + idle2 + MORROWBELLS_STATE.eldritchUnmakingBlend * math.sin(MORROWBELLS_STATE.ticks * 0.15 + i * 1.1 + 1) * (8 + i * 2),
            0,
            -MORROWBELLS_STATE.earZ[i] + MORROWBELLS_STATE.eldritchUnmakingBlend * math.sin(MORROWBELLS_STATE.ticks * 0.12 + i * 0.7) * (6 + i)
        )
    end

    -- Gentle breathing, idle sway, and a little landing bounce.
    local breath = math.sin(MORROWBELLS_STATE.ticks * 0.055) * 0.45
    local idleSway = math.sin(MORROWBELLS_STATE.ticks * 0.035) * 0.35
    local landingPulse = 0
    if MORROWBELLS_STATE.landingAge >= 0 then
        landingPulse = math.sin(MORROWBELLS_STATE.landingAge * 0.85) * math.exp(-MORROWBELLS_STATE.landingAge * 0.22)
    end

    -- Tiny breathing bob and a rare nose twitch; no full-head movement is added.
    local muzzleBreath = math.sin(MORROWBELLS_STATE.ticks * 0.055 + 0.6) * 0.22
    local noseTwitch = math.max(0, math.sin(MORROWBELLS_STATE.ticks * 0.019 - 1.4)) ^ 18 * idleBlend
    MORROWBELLS_STATE.Muzzle:setOffsetRot(vec(muzzleBreath + noseTwitch * 1.8, 0, 0))
    MORROWBELLS_STATE.NoseBridge:setOffsetRot(vec(-noseTwitch * 2.2, 0, 0))

    -- A visible paw lift synced to the rare idle-thump sound.
    local tapPulse = 0
    if idleBlend > 0.8 and MORROWBELLS_STATE.idleTapAge >= 0 then
        tapPulse = math.sin((MORROWBELLS_STATE.idleTapAge / 18) * math.pi)
            * (MORROWBELLS_STATE.idleTapSide == 0 and 1 or -1) * MORROWBELLS_STATE.idleTapStrength
    end

    local gestureProgress = 1 - MORROWBELLS_STATE.gestureTimer / MORROWBELLS_STATE.gestureDuration
    local gestureEnvelope = 0
    if MORROWBELLS_STATE.gestureTimer > 0 then
        gestureEnvelope = math.sin(gestureProgress * math.pi)
    end
    local bow = MORROWBELLS_STATE.gestureType == 1 and gestureEnvelope or 0
    local juggle = MORROWBELLS_STATE.gestureType == 2 and 1 or 0
    local eldritchPose = {
        stare = 0,
        unhinge = 0,
        crawl = 0,
        reach = 0,
        unmaking = MORROWBELLS_STATE.eldritchUnmakingBlend,
        box = MORROWBELLS_STATE.gestureType == 10 and gestureProgress or 0
    }
    eldritchPose.boxTuck = MORROWBELLS_STATE.gestureType == 10
        and MORROWBELLS_STATE.easeBox((gestureProgress - 0.01) / 0.13)
            * (1 - MORROWBELLS_STATE.easeBox((gestureProgress - 0.29) / 0.13)) or 0
    eldritchPose.boxOpen = MORROWBELLS_STATE.gestureType == 10
        and MORROWBELLS_STATE.easeBox((gestureProgress - 0.035) / 0.15)
            * (1 - MORROWBELLS_STATE.easeBox((gestureProgress - 0.92) / 0.07)) or 0
    eldritchPose.boxPeek = MORROWBELLS_STATE.gestureType == 10 and MORROWBELLS_STATE.easeBox((gestureProgress - 0.21) / 0.14) or 0
    eldritchPose.boxReachL = MORROWBELLS_STATE.gestureType == 10 and MORROWBELLS_STATE.easeBox((gestureProgress - 0.31) / 0.15) or 0
    eldritchPose.boxReachR = MORROWBELLS_STATE.gestureType == 10 and MORROWBELLS_STATE.easeBox((gestureProgress - 0.36) / 0.15) or 0
    eldritchPose.boxRise = MORROWBELLS_STATE.gestureType == 10 and MORROWBELLS_STATE.easeBox((gestureProgress - 0.43) / 0.34) or 0
    eldritchPose.boxLegs = MORROWBELLS_STATE.gestureType == 10 and MORROWBELLS_STATE.easeBox((gestureProgress - 0.60) / 0.27) or 0
    eldritchPose.boxExit = MORROWBELLS_STATE.gestureType == 10 and MORROWBELLS_STATE.easeBox((gestureProgress - 0.76) / 0.17) or 0
    eldritchPose.boxSettle = MORROWBELLS_STATE.gestureType == 10 and MORROWBELLS_STATE.easeBox((gestureProgress - 0.89) / 0.10) or 0
    eldritchPose.boxUncoil = MORROWBELLS_STATE.gestureType == 10
        and MORROWBELLS_STATE.easeBox((gestureProgress - 0.39) / 0.46) or 0
    eldritchPose.boxLift = -9 * eldritchPose.boxTuck
        + 22 * eldritchPose.boxRise * (1 - eldritchPose.boxSettle)
    eldritchPose.boxLegLift = -7 * eldritchPose.boxTuck
        + 17 * eldritchPose.boxLegs * (1 - eldritchPose.boxSettle)
    eldritchPose.boxForward = 7 * eldritchPose.boxTuck + 14 * eldritchPose.boxExit
    eldritchPose.boxKick = eldritchPose.boxLegs * (1 - eldritchPose.boxExit)
        * math.sin(MORROWBELLS_STATE.ticks * 0.39) * 22
    eldritchPose.lean = MORROWBELLS_STATE.eldritchBlend * (-20 + math.sin(MORROWBELLS_STATE.ticks * 0.026) * 4)
        + eldritchPose.unmaking * (58 + math.sin(MORROWBELLS_STATE.ticks * 0.035) * 13)
        + eldritchPose.boxTuck * 52 - eldritchPose.boxRise * 34
        + eldritchPose.boxExit * 18 + eldritchPose.boxPeek * 14
    eldritchPose.roll = MORROWBELLS_STATE.eldritchBlend * (5 + math.sin(MORROWBELLS_STATE.ticks * 0.021) * 2.5)
        + eldritchPose.unmaking * (18 + math.sin(MORROWBELLS_STATE.ticks * 0.061) * 9)
        + eldritchPose.boxTuck * 13
        + eldritchPose.boxUncoil * math.sin(MORROWBELLS_STATE.ticks * 0.08) * 7
    -- Add horror offsets on top of SquAPI's live head tracking. When the
    -- mode is off, do not touch these parts at all: normal head tracking wins.
    if MORROWBELLS_STATE.eldritchBlend > 0.001 then
        MORROWBELLS_STATE.Muzzle:setOffsetRot(MORROWBELLS_STATE.Muzzle:getOffsetRot() + vec(
            MORROWBELLS_STATE.eldritchBlend * (2 + math.sin(MORROWBELLS_STATE.ticks * 0.019) * 1.5)
                + eldritchPose.unhinge * 32 - eldritchPose.stare * 4
                + eldritchPose.boxPeek * 10 + eldritchPose.boxReachL * 20 + eldritchPose.boxReachR * 20
                - eldritchPose.boxTuck * 17 + eldritchPose.boxRise * 8
                + eldritchPose.unmaking * (18 + math.sin(MORROWBELLS_STATE.ticks * 0.041) * 9),
            0,
            MORROWBELLS_STATE.eldritchBlend * math.sin(MORROWBELLS_STATE.ticks * 0.014) * 1.5
                + eldritchPose.unmaking * math.sin(MORROWBELLS_STATE.ticks * 0.027) * 4
        ))
        MORROWBELLS_STATE.NoseBridge:setOffsetRot(MORROWBELLS_STATE.NoseBridge:getOffsetRot() + vec(
            -MORROWBELLS_STATE.eldritchBlend * (2 + math.sin(MORROWBELLS_STATE.ticks * 0.027) * 1.5)
                - eldritchPose.unmaking * 9,
            0,
            MORROWBELLS_STATE.eldritchBlend * math.sin(MORROWBELLS_STATE.ticks * 0.021 + 1) * 2
                + eldritchPose.unmaking * math.sin(MORROWBELLS_STATE.ticks * 0.033) * 7
        ))
        MORROWBELLS_STATE.Head:setOffsetRot(MORROWBELLS_STATE.Head:getOffsetRot() + vec(
            MORROWBELLS_STATE.eldritchBlend * (20 + math.sin(MORROWBELLS_STATE.ticks * 0.018) * 3)
                - eldritchPose.stare * 14 - eldritchPose.unhinge * 30
                + eldritchPose.crawl * 22 - eldritchPose.reach * 18
                + eldritchPose.unmaking * (42 + math.sin(MORROWBELLS_STATE.ticks * 0.027) * 17)
                - eldritchPose.boxTuck * 28 + eldritchPose.boxPeek * 18 - eldritchPose.boxExit * 10
                - eldritchPose.boxUncoil * 16,
            MORROWBELLS_STATE.eldritchBlend * (4 + math.sin(MORROWBELLS_STATE.ticks * 0.013) * 3)
                + eldritchPose.unmaking * (math.sin(MORROWBELLS_STATE.ticks * 0.023) * 32
                    + math.max(0, math.sin(MORROWBELLS_STATE.ticks * 0.091)) ^ 8 * 24),
            MORROWBELLS_STATE.eldritchBlend * (12 + math.sin(MORROWBELLS_STATE.ticks * 0.024) * 2)
                + eldritchPose.stare * 8 - eldritchPose.unhinge * 18
                + eldritchPose.unmaking * (math.sin(MORROWBELLS_STATE.ticks * 0.019 + 1) * 22 + 10)
        ))
    end
    MORROWBELLS_STATE.EldritchMusicBox:setVisible(MORROWBELLS_STATE.gestureType == 10)
    MORROWBELLS_STATE.EldritchMusicBox:setPos(0, 2, -8)
    MORROWBELLS_STATE.MusicBoxLid:setOffsetRot(vec(
        108 * eldritchPose.boxOpen
            + math.sin(MORROWBELLS_STATE.ticks * 0.31) * 1.5 * eldritchPose.boxOpen
                * (1 - eldritchPose.boxSettle),
        0, 0
    ))
    MORROWBELLS_STATE.MusicBoxCrank:setOffsetRot(vec(0, 0, MORROWBELLS_STATE.ticks * 1.7 * eldritchPose.box))

    local cardTrick = MORROWBELLS_STATE.gestureType == 5 and (0.88 + 0.12 * math.sin(gestureProgress * math.pi * 2)) or 0
    local cardWave = math.sin(gestureProgress * math.pi * 4)
    local flip = MORROWBELLS_STATE.ballTrickBlend
    local ballMoveBlend = MORROWBELLS_STATE.clamp(MORROWBELLS_STATE.gaitAmount / 0.12, 0, 1)
    local ballJumpProgress = MORROWBELLS_STATE.ballJumpAge >= 0 and MORROWBELLS_STATE.clamp(MORROWBELLS_STATE.ballJumpAge / MORROWBELLS_STATE.ballJumpDuration, 0, 1) or 0
    local ballJumpAir = MORROWBELLS_STATE.ballJumpAge >= 0 and math.sin(ballJumpProgress * math.pi) or 0
    local ballSitBlend = flip * (1 - ballMoveBlend) * (1 - ballJumpAir)
    -- A soft hop at both ends of the blend: mount and dismount.
    local ballMountHop = math.sin(flip * math.pi) * 2.4
    -- Flop down quickly, then stay sprawled until the timed emote ends.
    local tumble = MORROWBELLS_STATE.gestureType == 4 and math.min(1, gestureProgress * 4) or 0

    -- Ball Trick stays active until its action-wheel toggle is clicked again.
    -- The avatar eases onto the ball and smoothly returns to the ground when disabled.
    -- Tumble keeps its separate two-roll, extra-bouncy routine.
    local spinProgress = gestureProgress * gestureProgress * (3 - 2 * gestureProgress)
    MORROWBELLS_STATE.jesterBall:setVisible(flip > 0.01)
    if flip > 0.01 then
        -- The ball follows the player's model origin; only the avatar's
        -- animated root rises above it during the jump.
        local walkBob = 0
        local sprintingOnBall = player:isSprinting()
        local jumpProgress = ballJumpProgress
        local jumpAir = ballJumpAir
        local jumpBounce = jumpAir * MORROWBELLS_STATE.ballJumpPower
        local jumpFlip = jumpProgress * 360

        -- Only a little sprint instability now; regular walking stays steady.
        local sprintBlend = (sprintingOnBall and 1 or 0) * (1 - jumpAir)
        local sprintWobblePitch = math.sin(MORROWBELLS_STATE.ticks * 0.72) * 1.5 * sprintBlend
        local sprintWobbleYaw = math.sin(MORROWBELLS_STATE.ticks * 0.53 + 0.8) * 0.9 * sprintBlend
        local sprintWobbleRoll = (math.sin(MORROWBELLS_STATE.ticks * 0.91) * 2.2
            + math.sin(MORROWBELLS_STATE.ticks * 1.27) * 0.9) * sprintBlend

        -- Lift the one-block-tall avatar up from the ball, then land back at
        -- the exact standing height. The ball's anchored position is untouched.
        local postureBlend = math.max(ballMoveBlend, jumpAir)
        local standingHeight = math.lerp(12.5, 20, postureBlend) * flip
        local rootLift = standingHeight + walkBob + jumpBounce * flip + ballMountHop
        MORROWBELLS_STATE.Root:setOffsetPivot(0, 0, 0)
        MORROWBELLS_STATE.Root:setPos(MORROWBELLS_STATE.rootBasePos[1], MORROWBELLS_STATE.rootBasePos[2] + rootLift, MORROWBELLS_STATE.rootBasePos[3])
        MORROWBELLS_STATE.Root:setOffsetRot(vec(
            (sprintWobblePitch + jumpFlip) * flip,
            sprintWobbleYaw * flip,
            sprintWobbleRoll * flip
        ))
        -- Roll backward beneath the player's forward-facing stance.
        -- X rotation rolls the ball backward; yaw aligns that roll axis with
        -- the player's body direction so it stays opposite the way they're facing.
        MORROWBELLS_STATE.jesterBall:setRot(MORROWBELLS_STATE.ballRollAngle, -player:getBodyYaw(delta) + 180, 0)
    elseif tumble > 0 then
        MORROWBELLS_STATE.Root:setOffsetPivot(0, 12, 0)
        local lift = math.sin(gestureProgress * math.pi) * 10
            + math.abs(math.sin(gestureProgress * math.pi * 4)) * 2.5
        local wobble = math.sin(gestureProgress * math.pi * 4) * 18
        MORROWBELLS_STATE.Root:setPos(MORROWBELLS_STATE.rootBasePos[1], MORROWBELLS_STATE.rootBasePos[2] + lift, MORROWBELLS_STATE.rootBasePos[3])
        MORROWBELLS_STATE.Root:setOffsetRot(vec(spinProgress * 720, wobble, wobble * 0.55))
    elseif MORROWBELLS_STATE.gestureType == 10 then
        -- Keep the actual box planted at the player's feet. The torso, head,
        -- arms and legs perform the fold/unfurl; the prop does not levitate.
        MORROWBELLS_STATE.Root:setOffsetPivot(0, 0, 0)
        MORROWBELLS_STATE.Root:setPos(MORROWBELLS_STATE.rootBasePos)
        MORROWBELLS_STATE.Root:setOffsetRot(vec(0, 0, 0))
    else
        MORROWBELLS_STATE.Root:setOffsetPivot(0, 0, 0)
        MORROWBELLS_STATE.Root:setPos(MORROWBELLS_STATE.rootBasePos)
        MORROWBELLS_STATE.Root:setOffsetRot(vec(
            MORROWBELLS_STATE.eldritchBlend * math.sin(MORROWBELLS_STATE.ticks * 0.041) * 1.2,
            0,
            MORROWBELLS_STATE.eldritchBlend * math.sin(MORROWBELLS_STATE.ticks * 0.026) * 1.8
        ))
    end

    -- Rotate the pelvis so its child torso AND shoulder/arm anchors move together.
    -- Crouching bends forward at the waist without lowering the model into the floor.
    if isCrouching then
        MORROWBELLS_STATE.Body:setPos(
            eldritchPose.unmaking * math.sin(MORROWBELLS_STATE.ticks * 0.037) * 1.7,
            eldritchPose.boxLift,
            -eldritchPose.boxForward - MORROWBELLS_STATE.musicBoxExitBlend * 12
                + eldritchPose.unmaking * math.sin(MORROWBELLS_STATE.ticks * 0.023) * 1.5
        )
        MORROWBELLS_STATE.Pelvis:setOffsetRot(vec(
            -12 + breath * 0.25 + eldritchPose.lean,
            eldritchPose.unmaking * (math.sin(MORROWBELLS_STATE.ticks * 0.029) * 22 + 8)
                + eldritchPose.boxPeek * math.sin(MORROWBELLS_STATE.ticks * 0.08) * 8,
            idleSway * 0.2 + eldritchPose.roll
        ))
    else
        MORROWBELLS_STATE.Body:setPos(
            eldritchPose.unmaking * math.sin(MORROWBELLS_STATE.ticks * 0.037) * 1.7,
            eldritchPose.boxLift,
            -eldritchPose.boxForward - MORROWBELLS_STATE.musicBoxExitBlend * 12
                + eldritchPose.unmaking * math.sin(MORROWBELLS_STATE.ticks * 0.023) * 1.5
        )
        local ballMomentumLean = -MORROWBELLS_STATE.ballMomentum * 8 * flip
        local ballSitShift = math.sin(MORROWBELLS_STATE.ticks * 0.075) * 1.1 * ballSitBlend
        local idleWeightShift = (math.sin(MORROWBELLS_STATE.ticks * 0.028) * 0.85
            + math.sin(MORROWBELLS_STATE.ticks * 0.013 + 1.2) * 0.4) * idleBlend
        local idleShoulderSway = math.sin(MORROWBELLS_STATE.ticks * 0.021 + 0.8) * 0.65 * idleBlend
        MORROWBELLS_STATE.Pelvis:setOffsetRot(vec(
            breath + landingPulse * 7 - bow * 68 + ballMomentumLean + idleWeightShift
                + eldritchPose.lean + eldritchPose.boxPeek * 18
                - eldritchPose.boxUncoil * 18,
            eldritchPose.unmaking * (math.sin(MORROWBELLS_STATE.ticks * 0.029) * 22 + 8)
                + eldritchPose.boxPeek * math.sin(MORROWBELLS_STATE.ticks * 0.08) * 8,
            idleSway + juggle * math.sin(MORROWBELLS_STATE.ticks * 0.42) * 2 + ballSitShift + idleShoulderSway + eldritchPose.roll
        ))
    end

        -- Restore the original higher, hand-to-hand throw pattern.
    -- The second trio follows the same cascade in reverse order and direction.
    local jugglingNow = juggle > 0.01
    for _, item in ipairs({MORROWBELLS_STATE.juggleCubeA, MORROWBELLS_STATE.juggleCubeB, MORROWBELLS_STATE.juggleCubeC, MORROWBELLS_STATE.juggleCubeD, MORROWBELLS_STATE.juggleCubeE, MORROWBELLS_STATE.juggleCubeF}) do
        item:setVisible(jugglingNow)
    end
    local function tossBall(item, offset, direction, arcHeight)
        local phase = (MORROWBELLS_STATE.ticks * 0.045 + offset) % 1
        local x = direction > 0 and (-5 + phase * 10) or (5 - phase * 10)
        local y = 1.5 + math.sin(phase * math.pi) * arcHeight
        item:setPos(x, y, -8)
    end
    -- Main throws: left hand to right hand, with the higher arc.
    tossBall(MORROWBELLS_STATE.juggleCubeA, 0, 1, 8)
    tossBall(MORROWBELLS_STATE.juggleCubeB, 1 / 3, 1, 8)
    tossBall(MORROWBELLS_STATE.juggleCubeC, 2 / 3, 1, 8)
    -- Return throws: each returning cube matches its outgoing partner:
    -- red returns red, yellow returns yellow, and blue returns blue.
    tossBall(MORROWBELLS_STATE.juggleCubeD, 0, -1, 4)
    tossBall(MORROWBELLS_STATE.juggleCubeE, 2 / 3, -1, 4)
    tossBall(MORROWBELLS_STATE.juggleCubeF, 1 / 3, -1, 4)

    MORROWBELLS_STATE.renderCardTrick(gestureProgress)

    -- Tail wag follows the walk cycle, with a slower idle swish.
    local tailWalk = math.sin(MORROWBELLS_STATE.gaitPhase * 0.5) * MORROWBELLS_STATE.gaitAmount * 12
    local tailIdle = math.sin(MORROWBELLS_STATE.ticks * 0.12) * (1 - MORROWBELLS_STATE.gaitAmount) * 7
    local tailFlick = math.sin(MORROWBELLS_STATE.ticks * 0.11) * (1 - MORROWBELLS_STATE.gaitAmount) * 4
    local ballTailSway = math.sin(MORROWBELLS_STATE.ticks * 0.09) * 5 * ballSitBlend
    local ballTailFlick = math.sin(MORROWBELLS_STATE.ticks * 0.18 + 0.7) * 3 * ballSitBlend
    eldritchPose.tailSway = MORROWBELLS_STATE.eldritchBlend * math.sin(MORROWBELLS_STATE.ticks * 0.019) * 2
    MORROWBELLS_STATE.Tail:setOffsetRot(vec(
        MORROWBELLS_STATE.tailPitch + tailWalk * (1 - MORROWBELLS_STATE.eldritchBlend * 0.75)
            + landingPulse * 9 + eldritchPose.unhinge * 10,
        MORROWBELLS_STATE.tailYaw + tailIdle * (1 - MORROWBELLS_STATE.eldritchBlend) + ballTailSway + eldritchPose.tailSway,
        MORROWBELLS_STATE.tailYaw * 0.45 + tailFlick * (1 - MORROWBELLS_STATE.eldritchBlend)
            + ballTailFlick - MORROWBELLS_STATE.eldritchBlend * 18 + eldritchPose.crawl * 18
    ))

    -- Tiny ear asymmetry helps the occasional gesture read as an expression.
    local leftSitTwitch = math.sin(MORROWBELLS_STATE.ticks * 0.17) * 2.2 * ballSitBlend
    local rightSitTwitch = math.sin(MORROWBELLS_STATE.ticks * 0.17 + 1.15) * 2.6 * ballSitBlend
    eldritchPose.earPulse = MORROWBELLS_STATE.eldritchBlend * (3 + math.sin(MORROWBELLS_STATE.ticks * 0.043) * 2.2)
    -- Keep both ear/hat anchor groups rigid against the head. Only the
    -- separate flexible chain segments below receive spring and horror motion.
    MORROWBELLS_STATE.Head.Ear_L:setOffsetRot(vec(0, 0, 0))
    MORROWBELLS_STATE.Head.Ear_R:setOffsetRot(vec(0, 0, 0))

    -- A slightly quicker, more deliberate stride to stop the feet looking like
    -- they are gliding. The feet pivot at the ankle; each sole stays parented
    -- to its foot and moves with it as one paw.
    local crouchScale = 1
    -- Arm shoulder anchors handle the vanilla crouch pose; no extra crouch
    -- rotation is applied here.
    local phase = math.lerp(MORROWBELLS_STATE.gaitPhaseOld, MORROWBELLS_STATE.gaitPhase, delta)
    local amount = math.lerp(MORROWBELLS_STATE.gaitAmountOld, MORROWBELLS_STATE.gaitAmount, delta)
    local side = math.lerp(MORROWBELLS_STATE.gaitSideOld, MORROWBELLS_STATE.gaitSide, delta)
    local airborne = math.lerp(MORROWBELLS_STATE.jumpBlendOld, MORROWBELLS_STATE.jumpBlend, delta)
    local airMotion = math.lerp(MORROWBELLS_STATE.airPhaseOld, MORROWBELLS_STATE.airPhase, delta)

    local leftStep = math.sin(phase)
    local rightStep = math.sin(phase + math.pi)
    local airStep = math.sin(airMotion)
    local ballWalk = 0.85 * flip * ballMoveBlend * (1 - ballJumpAir)
    local seatedFootSwing = math.sin(MORROWBELLS_STATE.ticks * 0.13) * 3.5 * ballSitBlend
    local leftSwing = math.lerp(
        (leftStep * 31 * amount + airStep * 13 * airborne
            + math.sin(MORROWBELLS_STATE.ticks * 0.55) * 34 * ballWalk) * crouchScale,
        math.sin(phase * 0.62 + 0.8) * 15 - 12 + math.sin(MORROWBELLS_STATE.ticks * 0.071) * 8,
        MORROWBELLS_STATE.eldritchUnmakingBlend
    )
    local rightSwing = math.lerp(
        (rightStep * 31 * amount - airStep * 13 * airborne
            + math.sin(MORROWBELLS_STATE.ticks * 0.55 + math.pi) * 34 * ballWalk) * crouchScale,
        math.sin(phase * 1.12 - 1.6) * 33 + 8 + math.sin(MORROWBELLS_STATE.ticks * 0.053 + 1) * 11,
        MORROWBELLS_STATE.eldritchUnmakingBlend
    )
    local verticalSpeed = MORROWBELLS_STATE.squassets.verticalVel()
    local airBend = airborne * MORROWBELLS_STATE.clamp(-verticalSpeed * 20, -12, 16)
    local tuck = airborne * (8 + math.sin(airMotion + 0.5) * 3)
    local airArmLift = airborne * (13 + math.sin(airMotion) * 2)

    MORROWBELLS_STATE.LeftLeg:setPos(MORROWBELLS_STATE.boxLegHome.left + vec(
        eldritchPose.unmaking * math.sin(MORROWBELLS_STATE.ticks * 0.047) * 0.8,
        eldritchPose.boxLegLift,
        -eldritchPose.boxForward - MORROWBELLS_STATE.musicBoxExitBlend * 11
    ))
    MORROWBELLS_STATE.RightLeg:setPos(MORROWBELLS_STATE.boxLegHome.right + vec(
        -eldritchPose.unmaking * math.sin(MORROWBELLS_STATE.ticks * 0.039 + 1.4) * 0.8,
        eldritchPose.boxLegLift,
        -eldritchPose.boxForward - MORROWBELLS_STATE.musicBoxExitBlend * 11
    ))
    MORROWBELLS_STATE.LeftLeg:setOffsetRot(vec(
        leftSwing + airBend + tuck * 0.45 + eldritchPose.boxTuck * 30
            + eldritchPose.boxKick + eldritchPose.boxExit * 10,
        0, eldritchPose.boxTuck * -12 - eldritchPose.boxExit * 8
    ))
    MORROWBELLS_STATE.RightLeg:setOffsetRot(vec(
        rightSwing + airBend + tuck * 0.45 + eldritchPose.boxTuck * 30
            - eldritchPose.boxKick - eldritchPose.boxExit * 7,
        0, eldritchPose.boxTuck * 12 + eldritchPose.boxExit * 8
    ))

    -- Scope the temporary arm variables so Figura releases them before foot locals.
    do
    -- Keep the arm pose in one table to stay below Figura's 200-local limit.
    local armPose = {
        attacking = player:isSwingingArm(),
        attackPulse = 0, attackRoll = 0, attackYaw = 0, attackLeft = false,
        swimLeft = 0, swimRight = 0,
        motion = 1
    }
    if armPose.attacking then
        armPose.duration = math.max(player:getSwingDuration(), 1)
        armPose.swingProgress = MORROWBELLS_STATE.clamp(player:getSwingTime() / armPose.duration, 0, 1)
        armPose.attackPulse = math.sin(armPose.swingProgress * math.pi)
        armPose.attackRoll = math.sin(armPose.swingProgress * math.pi * 2) * 8 * armPose.attackPulse
        armPose.attackYaw = math.sin(armPose.swingProgress * math.pi * 2) * 5 * armPose.attackPulse
        armPose.swingArm = player:getSwingArm()
        armPose.mainIsLeft = player:isLeftHanded()
        armPose.attackLeft = (armPose.swingArm == "MAIN_HAND" and armPose.mainIsLeft)
            or (armPose.swingArm == "OFF_HAND" and not armPose.mainIsLeft)
    end

    armPose.swimming = player:isVisuallySwimming() or player:getPose() == "SPIN_ATTACK"
    if armPose.swimming then
        armPose.swimPhase = MORROWBELLS_STATE.ticks * 0.28
        armPose.swimLeft = math.sin(armPose.swimPhase) * 38
        armPose.swimRight = math.sin(armPose.swimPhase + math.pi) * 38
    end

    armPose.swing = 15 * amount * crouchScale * armPose.motion
    armPose.roll = 4.5 * amount * crouchScale * armPose.motion
    armPose.sway = math.sin(phase * 0.5) * 1.2 * armPose.motion
    armPose.lift = airArmLift * 0.55 * armPose.motion
    armPose.leftAttack = armPose.attacking and (armPose.attackLeft and 70 * armPose.attackPulse or -9 * armPose.attackPulse) or 0
    armPose.rightAttack = armPose.attacking and (not armPose.attackLeft and 70 * armPose.attackPulse or -9 * armPose.attackPulse) or 0
    armPose.leftAttackRoll = armPose.attacking and (armPose.attackLeft and armPose.attackRoll or -armPose.attackRoll * 0.35) or 0
    armPose.rightAttackRoll = armPose.attacking and (not armPose.attackLeft and armPose.attackRoll or -armPose.attackRoll * 0.35) or 0
    armPose.leftAttackYaw = armPose.attacking and (armPose.attackLeft and armPose.attackYaw or -armPose.attackYaw * 0.35) or 0
    armPose.rightAttackYaw = armPose.attacking and (not armPose.attackLeft and armPose.attackYaw or -armPose.attackYaw * 0.35) or 0

    armPose.leftX = -rightStep * armPose.swing - armPose.lift + armPose.leftAttack + armPose.swimLeft
        + juggle * (44 + math.sin(MORROWBELLS_STATE.ticks * 0.42) * 5) - tumble * 12
        + flip * (18 + math.sin(gestureProgress * math.pi * 4) * 12)
        + cardTrick * (24 + cardWave * 8)
    armPose.leftY = armPose.sway + armPose.leftAttackYaw + cardTrick * (6 + cardWave * 4)
    armPose.leftZ = leftStep * armPose.roll + armPose.leftAttackRoll - tumble * 72 - flip * 48
        - cardTrick * (22 - cardWave * 5)
    armPose.leftShield = MORROWBELLS_STATE.leftShieldBlend * (1 - juggle) * (1 - tumble) * (1 - flip)
    armPose.leftX = math.lerp(armPose.leftX, 42, armPose.leftShield)
    armPose.leftY = math.lerp(armPose.leftY, -5, armPose.leftShield)
    armPose.leftZ = math.lerp(armPose.leftZ, -9, armPose.leftShield)
    armPose.leftX = math.lerp(armPose.leftX, 5, ballSitBlend)
    armPose.leftZ = math.lerp(armPose.leftZ, -14, ballSitBlend)
    armPose.idleDrift = math.sin(MORROWBELLS_STATE.ticks * 0.034) * 1.5 * idleBlend
    armPose.idleRelax = math.sin(MORROWBELLS_STATE.ticks * 0.023 + 1.1) * 0.9 * idleBlend
    armPose.leftX = armPose.leftX + armPose.idleDrift * (1 - MORROWBELLS_STATE.leftShieldBlend)
    armPose.leftY = armPose.leftY + armPose.idleRelax * (1 - MORROWBELLS_STATE.leftShieldBlend)
    armPose.leftZ = armPose.leftZ + armPose.idleRelax * 0.7 * (1 - MORROWBELLS_STATE.leftShieldBlend)
    armPose.leftX = armPose.leftX + MORROWBELLS_STATE.eldritchBlend * (18 + math.sin(phase * 0.5) * 4)
        + eldritchPose.stare * 3 + eldritchPose.unhinge * 10
        + eldritchPose.crawl * 54 + eldritchPose.reach * 68
        + eldritchPose.unmaking * (82 + math.sin(phase * 2) * 36 * amount)
        + eldritchPose.boxTuck * 22 + eldritchPose.boxReachL * 92
        - eldritchPose.boxRise * 24 + eldritchPose.boxExit * 12
        + eldritchPose.boxUncoil * (22 + math.sin(MORROWBELLS_STATE.ticks * 0.34) * 12)
        + eldritchPose.unmaking * (92 + math.sin(MORROWBELLS_STATE.ticks * 0.031) * 28)
    armPose.leftZ = armPose.leftZ - MORROWBELLS_STATE.eldritchBlend * 18 - eldritchPose.unhinge * 58
        - eldritchPose.crawl * 24 - eldritchPose.reach * 12
        - eldritchPose.unmaking * 48 - eldritchPose.boxReachL * 20 + eldritchPose.boxReachR * 20
        - eldritchPose.boxUncoil * 28
    MORROWBELLS_STATE.LeftArm:setOffsetRot(vec(armPose.leftX, armPose.leftY, armPose.leftZ))

    armPose.rightX = -leftStep * armPose.swing - armPose.lift + armPose.rightAttack + armPose.swimRight
        + juggle * (44 + math.sin(MORROWBELLS_STATE.ticks * 0.42 + 1.2) * 5) - tumble * 12
        + flip * (18 + math.sin(gestureProgress * math.pi * 4 + 1.1) * 12)
        + cardTrick * (24 - cardWave * 6)
    armPose.rightY = -armPose.sway + armPose.rightAttackYaw - cardTrick * (6 + cardWave * 4)
    armPose.rightZ = -rightStep * armPose.roll + armPose.rightAttackRoll + tumble * 72 + flip * 48
        + cardTrick * (22 + cardWave * 5)
    armPose.rightShield = MORROWBELLS_STATE.rightShieldBlend * (1 - juggle) * (1 - tumble) * (1 - flip)
    armPose.rightX = math.lerp(armPose.rightX, 42, armPose.rightShield)
    armPose.rightY = math.lerp(armPose.rightY, 5, armPose.rightShield)
    armPose.rightZ = math.lerp(armPose.rightZ, 9, armPose.rightShield)
    armPose.rightX = math.lerp(armPose.rightX, 5, ballSitBlend)
    armPose.rightZ = math.lerp(armPose.rightZ, 14, ballSitBlend)
    armPose.rightX = armPose.rightX - armPose.idleDrift * 0.8 * (1 - MORROWBELLS_STATE.rightShieldBlend)
    armPose.rightY = armPose.rightY - armPose.idleRelax * 0.55 * (1 - MORROWBELLS_STATE.rightShieldBlend)
    armPose.rightZ = armPose.rightZ - armPose.idleRelax * 0.65 * (1 - MORROWBELLS_STATE.rightShieldBlend)
    armPose.rightX = armPose.rightX + MORROWBELLS_STATE.eldritchBlend * (18 + math.sin(phase * 0.5 + 1.2) * 4)
        + eldritchPose.stare * 3 + eldritchPose.unhinge * 10
        + eldritchPose.crawl * 54 + eldritchPose.reach * 68
        + eldritchPose.unmaking * (82 + math.sin(phase * 2 + math.pi) * 36 * amount)
        + eldritchPose.boxTuck * 22 + eldritchPose.boxReachR * 92
        - eldritchPose.boxRise * 24 + eldritchPose.boxExit * 12
        + eldritchPose.boxUncoil * (22 + math.sin(MORROWBELLS_STATE.ticks * 0.34 + math.pi) * 12)
        + eldritchPose.unmaking * (34 + math.sin(MORROWBELLS_STATE.ticks * 0.057 + 1.3) * 68)
    armPose.rightZ = armPose.rightZ + MORROWBELLS_STATE.eldritchBlend * 18 + eldritchPose.unhinge * 58
        + eldritchPose.crawl * 24 + eldritchPose.reach * 12
        + eldritchPose.unmaking * 52 + eldritchPose.boxReachL * 20 + eldritchPose.boxReachR * 20
        + eldritchPose.boxUncoil * 28
    MORROWBELLS_STATE.RightArm:setOffsetRot(vec(armPose.rightX, armPose.rightY, armPose.rightZ))
    MORROWBELLS_STATE.LeftArm.Hand_L:setOffsetRot(vec(
        cardTrick * (16 + cardWave * 7) + MORROWBELLS_STATE.eldritchBlend * 24 + eldritchPose.reach * 24
            + eldritchPose.unmaking * 32 + eldritchPose.boxReachL * 24 + eldritchPose.boxReachR * 24
            + eldritchPose.boxUncoil * 34,
        juggle * 90 + eldritchPose.reach * 12 + eldritchPose.unmaking * 22,
        -cardTrick * 10 - MORROWBELLS_STATE.eldritchBlend * 16 - eldritchPose.reach * 8
            - eldritchPose.unmaking * 42 - eldritchPose.boxUncoil * 34
    ))
    MORROWBELLS_STATE.RightArm.Hand_R:setOffsetRot(vec(
        cardTrick * (16 - cardWave * 6) + MORROWBELLS_STATE.eldritchBlend * 24 + eldritchPose.reach * 24
            + eldritchPose.unmaking * 32 + eldritchPose.boxReachL * 24 + eldritchPose.boxReachR * 24
            + eldritchPose.boxUncoil * 34,
        juggle * -90 - eldritchPose.reach * 12 - eldritchPose.unmaking * 22,
        cardTrick * 10 + MORROWBELLS_STATE.eldritchBlend * 16 + eldritchPose.reach * 8
            + eldritchPose.unmaking * 42 + eldritchPose.boxUncoil * 34
    ))
    end -- arm pose scope uses one local table

    -- The flop spreads arms and legs like a face-down snow angel.
    -- Arms stay tucked with the bow and spread wide for the face-down flop.
    -- Legs also fan outward while the root lies over.
    MORROWBELLS_STATE.LeftLeg:setOffsetRot(vec(
        leftSwing + airBend + tuck * 0.45 + tumble * 22 + ballSitBlend * 68 + seatedFootSwing
            + MORROWBELLS_STATE.eldritchBlend * 9 + eldritchPose.crawl * 42
            + eldritchPose.unmaking * (70 + math.sin(MORROWBELLS_STATE.ticks * 0.043) * 35)
            + eldritchPose.boxTuck * 38 + eldritchPose.boxKick + eldritchPose.boxLegs * 12,
        0,
        -tumble * 22 - ballSitBlend * 5 - MORROWBELLS_STATE.eldritchBlend * 7
            - eldritchPose.crawl * 28 - eldritchPose.unhinge * 14
            - eldritchPose.unmaking * 30
    ))
    MORROWBELLS_STATE.RightLeg:setOffsetRot(vec(
        rightSwing + airBend + tuck * 0.45 + tumble * 22 + ballSitBlend * 68 - seatedFootSwing
            + MORROWBELLS_STATE.eldritchBlend * 9 + eldritchPose.crawl * 42
            + eldritchPose.unmaking * (-24 + math.sin(MORROWBELLS_STATE.ticks * 0.051 + 2) * 28)
            + eldritchPose.boxTuck * 38 - eldritchPose.boxKick + eldritchPose.boxLegs * 12,
        0,
        tumble * 22 + ballSitBlend * 5 + MORROWBELLS_STATE.eldritchBlend * 7
            + eldritchPose.crawl * 28 + eldritchPose.unhinge * 14
            + eldritchPose.unmaking * 38
    ))

    -- The ankle/foot group rotates together, including the soft paw sole.
    -- A small lift on the forward half gives each step a visible pick-up
    -- and plant instead of a continuous skating motion.
    local leftToe = -math.max(0, leftSwing) * 0.62 + math.max(0, -leftSwing) * 0.16 - tuck
    local rightToe = -math.max(0, rightSwing) * 0.62 + math.max(0, -rightSwing) * 0.16 - tuck
    local idleFootFidget = math.sin(MORROWBELLS_STATE.ticks * 0.041) * 1.15 * idleBlend
    leftToe = leftToe + idleFootFidget + tapPulse * 2.6 - MORROWBELLS_STATE.eldritchBlend * 13
        + eldritchPose.unmaking * (30 + math.sin(phase * 2) * 14 * amount)
    rightToe = rightToe - idleFootFidget * 0.75 - tapPulse * 2.6 - MORROWBELLS_STATE.eldritchBlend * 13
        + eldritchPose.unmaking * (30 + math.sin(phase * 2 + math.pi) * 14 * amount)
    local footRoll = MORROWBELLS_STATE.clamp(side * 8 * amount, -8, 8)

    MORROWBELLS_STATE.LeftFoot:setOffsetRot(vec(leftToe, 0, footRoll))
    MORROWBELLS_STATE.RightFoot:setOffsetRot(vec(rightToe, 0, -footRoll))
end)

-- Keep the world-parented ball at the player's model origin, not the
-- animated Morrowbells root. partToWorldMatrix returns world coordinates in
-- blocks, so convert to ModelPart units before placing the World-parented part.
events.POST_RENDER:register(function(delta)
    if MORROWBELLS_STATE.ballTrickBlend > 0.01 then
        local modelWorld = models.model:partToWorldMatrix()
        -- The sphere mesh begins at its bottom edge (Y=0), so keep that
        -- edge just above the player's ground-level origin.
        local ballWorldPos = modelWorld:apply(vec(0, 1.5, 0)) * 16
        MORROWBELLS_STATE.jesterBall:setPos(ballWorldPos)
    end
end)

--------------------------------------------------
-- BODY MOVEMENT
--------------------------------------------------

-- Shared bounce keeps the body, neck, and head moving together.
squapi.bounceWalk:new(MORROWBELLS_STATE.Root, 0.4)

 
--------------------------------------------------
-- JESTER EMOTE ACTION WHEEL
--------------------------------------------------

local emotePage = action_wheel:newPage("Morrowbells Emotes")
action_wheel:setPage(emotePage)

local function addEmoteAction(title, item, emote)
    emotePage:newAction()
        :title(title)
        :item(item)
        :onLeftClick(function()
            sendJesterEmote(emote)
        end)
end

addEmoteAction("Bow", "minecraft:golden_helmet", "bow")
addEmoteAction("Juggle", "minecraft:slime_ball", "juggle")
addEmoteAction("Ball Trick (Toggle)", "minecraft:snowball", "hop")
addEmoteAction("Tumble", "minecraft:rabbit_foot", "tumble")
addEmoteAction("Card Trick", "minecraft:gold_nugget", "cards")

local eldritchPage = action_wheel:newPage("Eldritch Presence")

emotePage:newAction()
    :title("Eldritch Form & Music Box")
    :item("minecraft:ender_eye")
    :onLeftClick(function()
        action_wheel:setPage(eldritchPage)
    end)

eldritchPage:newAction()
    :title("Eldritch Form: Off")
    :toggleTitle("Eldritch Form: On")
    :item("minecraft:ink_sac")
    :toggleItem("minecraft:fermented_spider_eye")
    :setOnToggle(function(state)
        setEldritchMode(state)
    end)

eldritchPage:newAction()
    :title("Climb Out of the Music Box")
    :item("minecraft:jukebox")
    :onLeftClick(function()
        sendEldritchEmote("music_box")
    end)

eldritchPage:newAction()
    :title("Unmaking Movement: Off")
    :toggleTitle("Unmaking Movement: On")
    :item("minecraft:bone")
    :toggleItem("minecraft:sculk_shrieker")
    :setOnToggle(function(state)
        applyUnmakingToggle(state)
    end)

eldritchPage:newAction()
    :title("Stop Music Box Performance")
    :item("minecraft:barrier")
    :onLeftClick(function()
        sendJesterEmote("stop")
    end)

eldritchPage:newAction()
    :title("Back to Jester")
    :item("minecraft:arrow")
    :onLeftClick(function()
        action_wheel:setPage(emotePage)
    end)

emotePage:newAction()
    :title("Stop Emote")
    :item("minecraft:barrier")
    :onLeftClick(function()
        sendJesterEmote("stop")
    end)

emotePage:newAction()
    :title("Ear Bells: Off")
    :toggleTitle("Ear Bells: On")
    :item("minecraft:note_block")
    :toggleItem("minecraft:bell")
    :setOnToggle(pings.setBellSounds)

emotePage:newAction()
    :title("Idle Paw Taps: On")
    :toggleTitle("Idle Paw Taps: Off")
    :item("minecraft:rabbit_foot")
    :toggleItem("minecraft:barrier")
    :setOnToggle(pings.setIdlePawTaps)

-- A separate action-wheel page lets you choose which bell tune plays while sprinting.
local musicPage = action_wheel:newPage("Morrowbells Music")
emotePage:newAction()
    :title("Choose Music")
    :item("minecraft:jukebox")
    :onLeftClick(function()
        action_wheel:setPage(musicPage)
    end)

local function addMusicChoice(title, item, track)
    musicPage:newAction()
        :title(title)
        :item(item)
        :onLeftClick(function()
            pings.setMusicTrack(track)
        end)
end

addMusicChoice("Pop Goes the Weasel", "minecraft:clock", 1)
addMusicChoice("Gravity Falls", "minecraft:emerald", 2)
addMusicChoice("The Amazing Digital Circus", "minecraft:firework_rocket", 3)
addMusicChoice("ELDRITCH HORROR", "minecraft:sculk_catalyst", 4)
addMusicChoice("Lavender Town — Piano Score", "minecraft:amethyst_shard", 5)

musicPage:newAction()
    :title("Back to Emotes")
    :item("minecraft:arrow")
    :onLeftClick(function()
        action_wheel:setPage(emotePage)
    end)

action_wheel:setPage(emotePage)
