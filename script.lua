-- MORROWBELLS
-- Native player rig, smooth head movement, and floppy rope ears.

vanilla_model.PLAYER:setVisible(false)
vanilla_model.ARMOR:setVisible(false)
vanilla_model.HELD_ITEMS:setVisible(true)

local squapi = require("SquAPI")
local squassets = require("SquAssets")

local Root = models.model.Morrowbells

-- Reset every Blockbench model part to its native 1:1 scale before applying
-- the few intentional prop/item scales later in this script.
local function resetMorrowbellsPartScales(part)
    part:setScale(1, 1, 1)
    for _, child in ipairs(part:getChildren()) do
        resetMorrowbellsPartScales(child)
    end
end
resetMorrowbellsPartScales(Root)
local Body = Root.Body
local Pelvis = Body.Pelvis
local Torso = Pelvis.Torso
local Head = Torso.Head
local Tail = Pelvis.Tail

-- Eye pupils are small red overlays centered on the face's existing eye shapes.
-- The base eye area is dark crimson in the embedded face texture; these are
-- brighter red centers, with a soft emissive halo during Eldritch Form.
-- Eye overlays: restore the black pixel outline, then use larger red pupils.
-- Each pupil lives in a ModelPart pivot so FOX's Gaze API can move it smoothly.
local eyePupilTexture = textures:newTexture("MorrowbellsEyePupil", 16, 16)
local eyeHaloTexture = textures:newTexture("MorrowbellsEyeHalo", 16, 16)
for y = 0, 15 do
    for x = 0, 15 do
        -- Squared pixel-art pupil with only the four outer corner pixels clipped.
        -- This keeps the silhouette rectangular instead of the previous oval.
        local pupilX = math.abs(x - 7.5)
        local pupilY = math.abs(y - 7.5)
        local insidePupil = pupilX <= 5 and pupilY <= 6
            and not (pupilX > 3.5 and pupilY > 4.5)
        local pupilDistance = (pupilX / 5) ^ 2 + (pupilY / 6) ^ 2

        if insidePupil then
            if pupilDistance < 0.18 then
                eyePupilTexture:setPixel(x, y, 1.0, 0.20, 0.30, 1)
            else
                eyePupilTexture:setPixel(x, y, 0.98, 0.025, 0.085, 1)
            end
        else
            eyePupilTexture:setPixel(x, y, 0, 0, 0, 0)
        end

        local haloX = (x - 7.5) / 7.5
        local haloY = (y - 7.5) / 7.5
        local haloDistance = math.sqrt(haloX * haloX + haloY * haloY)
        local haloAlpha = (math.max(0, 1 - haloDistance) ^ 2) * 0.30
        eyeHaloTexture:setPixel(x, y, 1.0, 0.015, 0.075, haloAlpha)
    end
end

-- The red eye centers are mapped from bunnybun.png's Rabbit head north UV
-- [80,0]-[100,18] into Head-local model coordinates.
-- Neutral pupil centers are shifted slightly up and to screen-right together.
-- Centers: left (-2.68, 4.2375), right (2.38, 4.2375), front z=-3.82.
-- SpriteTask geometry starts at (0,0), then Figura flips X/Y at render time;
-- therefore setPos is the TOP-RIGHT anchor. Offset the part pivot by half-size
-- so the visible sprite center lands exactly on the red center pixel block.
local eyePupilWidth, eyePupilHeight = 1.35, 1.72
local eyeCenterLeftX, eyeCenterRightX = -2.68, 2.38
local eyeCenterY, eyeFrontZ = 4.2375, -3.82

local EyePivotL = Head:newPart("MorrowbellsEyePivotL")
EyePivotL:setPos(eyeCenterLeftX + eyePupilWidth * 0.5,
    eyeCenterY + eyePupilHeight * 0.5, eyeFrontZ)
local EyePivotR = Head:newPart("MorrowbellsEyePivotR")
EyePivotR:setPos(eyeCenterRightX + eyePupilWidth * 0.5,
    eyeCenterY + eyePupilHeight * 0.5, eyeFrontZ)

local EyePupilL = EyePivotL:newPart("MorrowbellsEyePupilL")
local EyePupilR = EyePivotR:newPart("MorrowbellsEyePupilR")

local EyePupilSpriteL = EyePupilL:newSprite("MorrowbellsEyePupilSpriteL")
EyePupilSpriteL:setTexture(eyePupilTexture, 16, 16)
EyePupilSpriteL:setDimensions(16, 16)
EyePupilSpriteL:setRegion(16, 16)
EyePupilSpriteL:setSize(eyePupilWidth, eyePupilHeight)
EyePupilSpriteL:setRenderType("CUTOUT")
EyePupilSpriteL:setPos(0, 0, 0)

local EyePupilSpriteR = EyePupilR:newSprite("MorrowbellsEyePupilSpriteR")
EyePupilSpriteR:setTexture(eyePupilTexture, 16, 16)
EyePupilSpriteR:setDimensions(16, 16)
EyePupilSpriteR:setRegion(16, 16)
EyePupilSpriteR:setSize(eyePupilWidth, eyePupilHeight)
EyePupilSpriteR:setRenderType("CUTOUT")
EyePupilSpriteR:setPos(0, 0, 0)

-- FOX Gaze moves the pupil child part around this centered resting position.
local Gaze = require("Gaze")
local bunnyGaze = Gaze:newGaze()
bunnyGaze.config.doRandomGaze = false
bunnyGaze.config.turnStrength = 28
bunnyGaze.config.faceDirection = false
bunnyGaze.config.faceBlocks = false
bunnyGaze.config.faceEntities = false
bunnyGaze:newEye(EyePupilL, 0.38, 0.38, 0.52, 0.46)
bunnyGaze:newEye(EyePupilR, 0.38, 0.38, 0.52, 0.46)

local eyeHaloWidth, eyeHaloHeight = 2.65, 3.10
local eyeHaloOffsetX = (eyeHaloWidth - eyePupilWidth) * 0.5
local eyeHaloOffsetY = (eyeHaloHeight - eyePupilHeight) * 0.5

local EyeHaloL = EyePupilL:newSprite("MorrowbellsEyeHaloL")
EyeHaloL:setTexture(eyeHaloTexture, 16, 16)
EyeHaloL:setDimensions(16, 16)
EyeHaloL:setRegion(16, 16)
EyeHaloL:setSize(eyeHaloWidth, eyeHaloHeight)
EyeHaloL:setRenderType("TRANSLUCENT")
EyeHaloL:setLight(15, 15)
EyeHaloL:setVisible(false)
EyeHaloL:setPos(eyeHaloOffsetX, eyeHaloOffsetY, 0.02)

local EyeHaloR = EyePupilR:newSprite("MorrowbellsEyeHaloR")
EyeHaloR:setTexture(eyeHaloTexture, 16, 16)
EyeHaloR:setDimensions(16, 16)
EyeHaloR:setRegion(16, 16)
EyeHaloR:setSize(eyeHaloWidth, eyeHaloHeight)
EyeHaloR:setRenderType("TRANSLUCENT")
EyeHaloR:setLight(15, 15)
EyeHaloR:setVisible(false)
EyeHaloR:setPos(eyeHaloOffsetX, eyeHaloOffsetY, 0.02)
-- Two matching sets of cubes: one crosses left-to-right, the other right-to-left.
local juggleCubeA = Torso:newItem("JuggleCubeA"):setItem("minecraft:red_concrete"):setDisplayMode("GROUND")
local juggleCubeB = Torso:newItem("JuggleCubeB"):setItem("minecraft:yellow_concrete"):setDisplayMode("GROUND")
local juggleCubeC = Torso:newItem("JuggleCubeC"):setItem("minecraft:blue_concrete"):setDisplayMode("GROUND")
local juggleCubeD = Torso:newItem("JuggleCubeD"):setItem("minecraft:red_concrete"):setDisplayMode("GROUND")
local juggleCubeE = Torso:newItem("JuggleCubeE"):setItem("minecraft:blue_concrete"):setDisplayMode("GROUND")
local juggleCubeF = Torso:newItem("JuggleCubeF"):setItem("minecraft:yellow_concrete"):setDisplayMode("GROUND")
for _, item in ipairs({juggleCubeA, juggleCubeB, juggleCubeC, juggleCubeD, juggleCubeE, juggleCubeF}) do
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

local trickCards = {}
local cardGlints = {}
if cardTexture then
    for i = 1, 3 do
        local front = Root:newSprite("JesterCardFront" .. i)
        front:setTexture(cardTexture, 64, 32)
        front:setDimensions(64, 32)
        front:setRegion(16, 24)
        front:setUVPixels((i - 1) * 16, 0)
        front:setSize(16, 24)
        front:setRenderType("CUTOUT")
        front:setLight(15, 15)
        front:setVisible(false)

        local back = Root:newSprite("JesterCardBack" .. i)
        back:setTexture(cardTexture, 64, 32)
        back:setDimensions(64, 32)
        back:setRegion(16, 24)
        back:setUVPixels(48, 0)
        back:setSize(16, 24)
        back:setRenderType("CUTOUT")
        back:setLight(15, 15)
        back:setVisible(false)

        trickCards[i] = {front = front, back = back}
    end

    -- Tiny gold-and-ivory glints use the extra two symbols on the texture sheet.
    for i = 1, 6 do
        local glint = Root:newSprite("JesterGlint" .. i)
        glint:setTexture(cardTexture, 64, 32)
        glint:setDimensions(64, 32)
        glint:setRegion(8, 8)
        glint:setUVPixels(i % 2 == 0 and 56 or 48, 24)
        glint:setSize(8, 8)
        glint:setRenderType("CUTOUT")
        glint:setLight(15, 15)
        glint:setVisible(false)
        cardGlints[i] = glint
    end
else
    log("Morrowbells: model.jester_cards could not be found; Card Trick sprites were not created.")
end

-- A large, round slime-ball prop for the jester's rolling-ball routine.
local jesterBall = Root.JesterBall
-- Keep the ball in world space so Root's extra jump lift and somersault do not
-- carry it. POST_RENDER positions it from the model file's world matrix, using
-- the same local -11.5 offset that gave the ball its preferred placement.
jesterBall:setParentType("World")
jesterBall:setOffsetPivot(0, 5, 0)
jesterBall:setPos(0, 0, 0)
jesterBall:setScale(1.1, 1.1, 1.1)
jesterBall:setRot(0, 0, 0)
jesterBall:setVisible(false)

-- Cartoon burrow hole, drawn as a transparent oval with a dirt rim.
local burrowHoleTexture = textures:newTexture("MorrowbellsBurrowHole", 32, 24)
for y = 0, 23 do
    for x = 0, 31 do
        burrowHoleTexture:setPixel(x, y, 0, 0, 0, 0)
    end
end
for y = 0, 23 do
    for x = 0, 31 do
        local nx = (x - 15.5) / 15.2
        local ny = (y - 11.5) / 11.2
        local distance = nx * nx + ny * ny
        if distance <= 1 then
            if distance > 0.78 then
                burrowHoleTexture:setPixel(x, y, 0.30, 0.20, 0.12, 1)
            elseif distance > 0.57 then
                burrowHoleTexture:setPixel(x, y, 0.12, 0.085, 0.06, 1)
            else
                burrowHoleTexture:setPixel(x, y, 0.008, 0.006, 0.012, 1)
            end
        end
    end
end

local burrowHole = models.model:newSprite("MorrowbellsBurrowHole")
burrowHole:setTexture(burrowHoleTexture, 32, 24)
burrowHole:setDimensions(32, 24)
burrowHole:setRegion(32, 24)
burrowHole:setSize(32, 24)
burrowHole:setRenderType("TRANSLUCENT")
burrowHole:setLight(15, 15)
burrowHole:setRot(90, 0, 0)
burrowHole:setPos(19, 0.02, 14)
burrowHole:setVisible(false)
burrowHole:setScale(0, 0, 1)

-- The stool is real Blockbench geometry under Root.SitStool; no item/block props.
local SitStool = Root.SitStool
SitStool:setVisible(false)

-- The Music Box is a separate prop sibling to the rabbit body and legs.
local MusicBox = {part = Root.EldritchMusicBox, lastCue = 0, scarePlayed = false}
MusicBox.part:setVisible(false)

local LeftLeg = Root.LeftLeg
local RightLeg = Root.RightLeg
local LeftKnee = LeftLeg.Knee_L
local RightKnee = RightLeg.Knee_R
local LeftFoot = LeftKnee.Foot_L
local RightFoot = RightKnee.Foot_R
local LeftArm = Pelvis.LeftArm
local RightArm = Pelvis.RightArm
local LeftElbow = LeftArm.Elbow_L
local RightElbow = RightArm.Elbow_R
local LeftHand = LeftElbow.Hand_L
local RightHand = RightElbow.Hand_R
local armsInFirstPerson = false

--------------------------------------------------
-- VANILLA PLAYER RIG
-- Group names now match the visible sides of this model:
-- negative X = left, positive X = right.
--------------------------------------------------

-- Use the avatar's own model hierarchy so vanilla crouch transforms are not inherited.
Body:setParentType("Model")
Root.RightLeg:setParentType("Model")
Root.LeftLeg:setParentType("Model")

-- These group names automatically match Figura's vanilla arm ParentTypes.
-- Remove that extra vanilla arm transform because these arms are animated here.
LeftArm:setParentType("Model")
RightArm:setParentType("Model")

-- Keep item pivots attached to their matching hands.
RightHand.RightItemPivot:setParentType("RightItemPivot")
RightHand.RightItemPivot:setScale(0.8, 0.8, 0.8)
LeftHand.LeftItemPivot:setParentType("LeftItemPivot")
LeftHand.LeftItemPivot:setScale(0.8, 0.8, 0.8)

--------------------------------------------------
-- HEAD
-- No separate neck group: the head is attached directly to the torso.
--------------------------------------------------

local smoothHeadTracker = squapi.smoothHead:new({Head}, 1, 0.1, 1, false)
smoothHeadTracker:disable()

--------------------------------------------------
-- FLOPPY EARS
-- Keep the ear roots fixed to the head. The SquAPI root spring was adding
-- large rotations on top of head pitch, making the ears sweep through the skull
-- when looking up or down. The flex chains below provide small, safe movement.
--------------------------------------------------

local leftFlex = {
    Head.Ear_L.EarHat_L.EarChain_L.EarFlex_L_01,
    Head.Ear_L.EarHat_L.EarChain_L.EarFlex_L_01.EarFlex_L_02,
    Head.Ear_L.EarHat_L.EarChain_L.EarFlex_L_01.EarFlex_L_02.EarFlex_L_03,
    Head.Ear_L.EarHat_L.EarChain_L.EarFlex_L_01.EarFlex_L_02.EarFlex_L_03.EarFlex_L_04,
    Head.Ear_L.EarHat_L.EarChain_L.EarFlex_L_01.EarFlex_L_02.EarFlex_L_03.EarFlex_L_04.EarFlex_L_05
}

local rightFlex = {
    Head.Ear_R.EarHat_R.EarChain_R.EarFlex_R_01,
    Head.Ear_R.EarHat_R.EarChain_R.EarFlex_R_01.EarFlex_R_02,
    Head.Ear_R.EarHat_R.EarChain_R.EarFlex_R_01.EarFlex_R_02.EarFlex_R_03,
    Head.Ear_R.EarHat_R.EarChain_R.EarFlex_R_01.EarFlex_R_02.EarFlex_R_03.EarFlex_R_04,
    Head.Ear_R.EarHat_R.EarChain_R.EarFlex_R_01.EarFlex_R_02.EarFlex_R_03.EarFlex_R_04.EarFlex_R_05
}

local strength = {0.39, 0.61, 0.83, 1.05, 1.27}
local state = {
    eyeLookLast = nil,
    eyeLookStillTicks = 0,
    ticks = 0,
    moveX = 0,
    moveZ = 0,
    leftEarX = {0, 0, 0, 0, 0},
    leftEarZ = {0, 0, 0, 0, 0},
    rightEarX = {0, 0, 0, 0, 0},
    rightEarZ = {0, 0, 0, 0, 0},
    leftEarXVelocity = {0, 0, 0, 0, 0},
    leftEarZVelocity = {0, 0, 0, 0, 0},
    rightEarXVelocity = {0, 0, 0, 0, 0},
    rightEarZVelocity = {0, 0, 0, 0, 0},
    previousForward = 0,
    previousVertical = 0,
    previousSideways = 0,
    tailAccelForward = 0,
    tailAccelVertical = 0,
    tailAccelSide = 0,
    tailPitch = 0,
    tailYaw = 0,
    tailPitchVelocity = 0,
    tailYawVelocity = 0,
    wasOnGround = false,
    landingAge = -1,
    leftShieldBlend = 0,
    rightShieldBlend = 0,
    gestureType = 0,
    gestureTimer = 0,
    gestureDuration = 1,
    lastCardSoundCue = -1,
    cardFaceOrder = {3, 1, 2},
    cardFinalSlots = {1, 2, 3},
    ballTrickBlend = 0,
    ballJumpAge = -1,
    ballJumpPower = 0,
    ballJumpDuration = 36,
    ballJumpLocked = false,
    ballWasAscending = false,
    ballRollAngle = 0,
    ballMomentum = 0,
    bellSoundsEnabled = false,
    eyeGlowEnabled = false,
    critCoachEnabled = false,
    critCuePlayed = false,
    critTarget = nil,
    musicTrack = 1,
    epicMusicPlaying = false,
    bellSoundCooldown = 0,
    rabbitSqueakNext = 320,
}
-- Keep the tail reaction inputs outside the event callback's local scope.
-- This makes the later tail pose independent of local-variable scope changes.
-- Tail follow-through and soft idle personality.
-- Action-wheel emotes. These only play when selected by the player.
-- 1 = bow, 2 = juggle, 3 = bunny hop, 4 = tumble.
-- These are generated once by the performer and shared to every viewer by ping.
-- Face IDs: 1 = Fool, 2 = Moon, 3 = Hare. Exactly one Hare is always present.
-- Each card's index points to its final left/center/right destination.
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

-- Entry of the Gladiators: melody-only circus march, in a bright bell register.
-- One note slot is three game state.ticks; dots in the transcription are rests.
local gladiatorsEvents = {
    {0, 72},
    {3, 71},
    {6, 70},
    {9, 71},
    {12, 70},
    {15, 69},
    {18, 68},
    {21, 67},
    {24, 66},
    {30, 67},
    {33, 69},
    {36, 68},
    {39, 67},
    {42, 68},
    {45, 67},
    {48, 66},
    {51, 65},
    {54, 64},
    {57, 63},
    {60, 64},
    {63, 67},
    {66, 65},
    {69, 65},
    {72, 61},
    {81, 62},
    {90, 67},
    {93, 65},
    {96, 65},
    {99, 61},
    {108, 62},
    {117, 71},
    {120, 60},
    {123, 61},
    {126, 62},
    {129, 63},
    {132, 64},
    {135, 65},
    {138, 66},
    {141, 67},
    {144, 68},
    {147, 69},
    {150, 70},
    {153, 71},
    {156, 69},
    {165, 67},
    {174, 72},
    {177, 71},
    {180, 70},
    {183, 71},
    {186, 70},
    {189, 69},
    {192, 68},
    {195, 67},
    {198, 66},
    {204, 67},
    {207, 69},
    {210, 68},
    {213, 67},
    {216, 68},
    {219, 67},
    {222, 66},
    {225, 65},
    {228, 64},
    {231, 63},
    {234, 64},
    {237, 63},
    {246, 63},
    {249, 63},
    {252, 66},
    {255, 67},
    {258, 69},
    {261, 67},
    {264, 66},
    {267, 64},
    {270, 71},
    {273, 71},
    {282, 71},
    {285, 71},
    {288, 71},
    {297, 71},
    {306, 71},
    {309, 71},
    {312, 71},
    {315, 71},
    {318, 71},
    {321, 71},
    {324, 71},
    {327, 72},
    {330, 71},
    {333, 70},
    {336, 71},
    {339, 70},
    {342, 69},
    {345, 68},
    {348, 67},
    {351, 66},
    {357, 67},
    {360, 69},
    {363, 68},
    {366, 67},
    {369, 68},
    {372, 67},
    {375, 66},
    {378, 65},
    {381, 64},
    {384, 63},
    {387, 64},
    {390, 67},
    {393, 65},
    {396, 65},
    {399, 61},
    {408, 62},
    {417, 67},
    {420, 65},
    {423, 65},
    {426, 61},
    {435, 62},
    {444, 71},
    {447, 60},
    {450, 61},
    {453, 62},
    {456, 63},
    {459, 64},
    {462, 65},
    {465, 66},
    {468, 67},
    {471, 68},
    {474, 69},
    {477, 70},
    {480, 71},
    {483, 69},
    {492, 67}
}
local gladiatorsLength = 501
local gladiatorsClock = 0
local gladiatorsEventIndex = 1

-- Lavender Town, from the current avatar score transcription.
local lavenderTownEvents = {
    {0, 72}, {10, 79}, {20, 83}, {30, 78},
    {40, 72}, {50, 79}, {60, 83}, {70, 78},
    {80, 72}, {90, 79}, {100, 83}, {110, 78},
    {120, 72}, {130, 79}, {140, 83}, {150, 78}
}
local lavenderTownLength = 160
local lavenderTownClock = 0
local lavenderTownEventIndex = 1

-- Low-register, irregular Eldritch Horror motif.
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
local eldritchHorrorClock = 0
local eldritchHorrorEventIndex = 1


-- EPIC-inspired note-block arrangements for Morrowbells.
-- These are original bell/harp interpretations, not note-for-note transcriptions.
-- Open Arms: warm A-major color, relaxed ~99 BPM pulse, and a lilting mallet feel.
-- Keep Your Friends Close: F-minor color, 80 BPM pulse,
-- building from a sparse low ostinato into a brighter, denser upper line.
state.epicMusicTracks = {
    openArms = {
        events = {
        {0, 42},
        {0, 54},
        {0, 69},
        {1, 71},
        {2, 57},
        {2, 73},
        {4, 42},
        {4, 61},
        {4, 76},
        {6, 57},
        {6, 73},
        {8, 40},
        {8, 52},
        {8, 71},
        {10, 56},
        {10, 73},
        {12, 40},
        {12, 59},
        {12, 76},
        {14, 56},
        {14, 78},
        {16, 45},
        {16, 57},
        {16, 76},
        {18, 61},
        {18, 73},
        {20, 45},
        {20, 64},
        {20, 71},
        {22, 61},
        {22, 69},
        {24, 38},
        {24, 50},
        {24, 68},
        {26, 54},
        {26, 69},
        {28, 38},
        {28, 57},
        {28, 73},
        {30, 54},
        {30, 71},
        {32, 42},
        {32, 54},
        {32, 69},
        {34, 57},
        {34, 73},
        {36, 42},
        {36, 61},
        {36, 76},
        {38, 57},
        {38, 78},
        {40, 40},
        {40, 52},
        {40, 76},
        {42, 56},
        {42, 73},
        {44, 40},
        {44, 59},
        {44, 71},
        {46, 56},
        {46, 73},
        {48, 47},
        {48, 59},
        {48, 76},
        {50, 63},
        {50, 78},
        {52, 47},
        {52, 66},
        {52, 81},
        {54, 63},
        {54, 78},
        {56, 40},
        {56, 52},
        {56, 76},
        {58, 56},
        {58, 73},
        {60, 40},
        {60, 59},
        {60, 71},
        {62, 56},
        {62, 69},
        {64, 45},
        {64, 57},
        {64, 69},
        {66, 61},
        {66, 71},
        {67, 73},
        {68, 45},
        {68, 64},
        {68, 76},
        {70, 61},
        {70, 81},
        {72, 40},
        {72, 52},
        {72, 78},
        {74, 56},
        {74, 76},
        {76, 40},
        {76, 59},
        {76, 73},
        {78, 56},
        {78, 71},
        {80, 38},
        {80, 50},
        {80, 76},
        {82, 54},
        {82, 73},
        {84, 38},
        {84, 57},
        {84, 71},
        {86, 54},
        {86, 69},
        {88, 45},
        {88, 57},
        {88, 68},
        {90, 61},
        {90, 71},
        {92, 45},
        {92, 64},
        {92, 73},
        {94, 61},
        {94, 76},
        {96, 42},
        {96, 54},
        {96, 73},
        {98, 57},
        {98, 76},
        {100, 42},
        {100, 61},
        {100, 78},
        {102, 57},
        {102, 81},
        {104, 38},
        {104, 50},
        {104, 78},
        {106, 54},
        {106, 76},
        {108, 38},
        {108, 57},
        {108, 73},
        {110, 54},
        {110, 71},
        {112, 45},
        {112, 57},
        {112, 76},
        {114, 61},
        {114, 73},
        {116, 45},
        {116, 64},
        {116, 71},
        {118, 61},
        {118, 69},
        {120, 40},
        {120, 52},
        {120, 68},
        {122, 56},
        {122, 69},
        {124, 40},
        {124, 59},
        {124, 71},
        {126, 56},
        {126, 73}
        },
        ticksPerEighth = 20 * 60 / (99 * 2),
        lengthEighths = 660,
        phraseEighths = 128,
        clock = 0,
        elapsed = 0,
        eventIndex = 1,
        section = 0,
        step = 0,
        lastStep = -1
    },
    keepFriendsClose = {
        events = {
        {0, 44},
        {0, 56},
        {0, 63},
        {2, 60},
        {4, 44},
        {4, 60},
        {4, 63},
        {6, 58},
        {6, 60},
        {8, 49},
        {8, 56},
        {8, 61},
        {10, 58},
        {10, 65},
        {12, 49},
        {12, 60},
        {12, 68},
        {14, 63},
        {14, 65},
        {16, 44},
        {16, 56},
        {16, 68},
        {18, 60},
        {18, 67},
        {20, 44},
        {20, 63},
        {20, 63},
        {22, 60},
        {22, 60},
        {24, 51},
        {24, 58},
        {24, 63},
        {26, 60},
        {26, 67},
        {28, 51},
        {28, 63},
        {28, 70},
        {30, 67},
        {30, 67},
        {32, 41},
        {32, 53},
        {32, 68},
        {33, 70},
        {34, 56},
        {34, 72},
        {36, 41},
        {36, 60},
        {36, 75},
        {38, 56},
        {38, 72},
        {40, 49},
        {40, 61},
        {40, 70},
        {42, 65},
        {42, 68},
        {44, 49},
        {44, 67},
        {44, 68},
        {46, 63},
        {46, 65},
        {48, 44},
        {48, 56},
        {48, 72},
        {50, 60},
        {50, 75},
        {52, 44},
        {52, 63},
        {52, 77},
        {54, 60},
        {54, 75},
        {56, 51},
        {56, 63},
        {56, 72},
        {58, 67},
        {58, 68},
        {60, 51},
        {60, 67},
        {60, 70},
        {62, 63},
        {62, 67},
        {64, 44},
        {64, 56},
        {64, 68},
        {65, 70},
        {66, 60},
        {66, 72},
        {67, 73},
        {68, 44},
        {68, 63},
        {68, 75},
        {69, 77},
        {70, 60},
        {70, 75},
        {71, 72},
        {72, 49},
        {72, 61},
        {72, 70},
        {74, 65},
        {74, 72},
        {75, 73},
        {76, 49},
        {76, 68},
        {76, 75},
        {78, 65},
        {78, 77},
        {80, 48},
        {80, 60},
        {80, 80},
        {82, 63},
        {82, 77},
        {84, 48},
        {84, 67},
        {84, 75},
        {86, 63},
        {86, 73},
        {88, 51},
        {88, 63},
        {88, 72},
        {89, 73},
        {90, 67},
        {90, 75},
        {92, 51},
        {92, 70},
        {92, 77},
        {94, 67},
        {94, 80},
        {96, 41},
        {96, 53},
        {96, 75},
        {98, 56},
        {98, 77},
        {100, 41},
        {100, 60},
        {100, 80},
        {102, 56},
        {102, 77},
        {104, 49},
        {104, 61},
        {104, 75},
        {106, 65},
        {106, 73},
        {108, 49},
        {108, 68},
        {108, 72},
        {110, 65},
        {110, 70},
        {112, 44},
        {112, 56},
        {112, 68},
        {114, 60},
        {114, 72},
        {116, 44},
        {116, 63},
        {116, 75},
        {118, 60},
        {118, 77},
        {120, 51},
        {120, 63},
        {120, 75},
        {122, 67},
        {122, 73},
        {124, 51},
        {124, 70},
        {124, 70},
        {126, 67},
        {126, 68}
        },
        ticksPerEighth = 20 * 60 / (80 * 2),
        lengthEighths = 661,
        phraseEighths = 128,
        clock = 0,
        elapsed = 0,
        eventIndex = 1,
        section = 0,
        step = 0,
        lastStep = -1
    }
}

local lastBellBeat = -1
local idleStillTicks = 0
local idleTapSide = 0
local idleTapNext = 900
local idleTapAge = -1
local idleTapStrength = 1
local idlePawTapsEnabled = true
local eldritchEnabled = false
local eldritchAge = 0
local eldritchBlend = 0
local trackedHeadLook = vec(0, 0, 0)
local trackedHeadLookOld = vec(0, 0, 0)
local burrowEnabled = false
local burrowStage = 0
local burrowAge = 0
local burrowBlend = 0
local sitEnabled = false
local sitAction = nil
local sitBlend = 0
local floatingCardsEnabled = false
local rootBasePos = Root:getPos()

local Face = Head["Face sculpt"]
local Muzzle = Face["Rabbit muzzle"]
local NoseBridge = Face["Nose bridge"]

local function resetMusicPlayback()
    gravityFallsClock = 0
    gravityFallsEventIndex = 1
    popGoesClock = 0
    popGoesEventIndex = 1
    digitalCircusClock = 0
    digitalCircusEventIndex = 1
    gladiatorsClock = 0
    gladiatorsEventIndex = 1
    lavenderTownClock = 0
    lavenderTownEventIndex = 1
    eldritchHorrorClock = 0
    eldritchHorrorEventIndex = 1
    state.epicMusicTracks.openArms.clock = 0
    state.epicMusicTracks.openArms.elapsed = 0
    state.epicMusicTracks.openArms.eventIndex = 1
    state.epicMusicTracks.openArms.section = 0
    state.epicMusicTracks.openArms.step = 0
    state.epicMusicTracks.openArms.lastStep = -1
    state.epicMusicTracks.keepFriendsClose.clock = 0
    state.epicMusicTracks.keepFriendsClose.elapsed = 0
    state.epicMusicTracks.keepFriendsClose.eventIndex = 1
    state.epicMusicTracks.keepFriendsClose.section = 0
    state.epicMusicTracks.keepFriendsClose.step = 0
    state.epicMusicTracks.keepFriendsClose.lastStep = -1
    state.rabbitSqueakNext = state.ticks + 320
end

function pings.setBellSounds(enabled)
    state.bellSoundsEnabled = enabled == true
    state.bellSoundCooldown = 0
    resetMusicPlayback()
end

function pings.setMusicTrack(track)
    state.musicTrack = math.max(1, math.min(8, math.floor(track)))
    state.epicMusicPlaying = state.musicTrack == 7 or state.musicTrack == 8
    resetMusicPlayback()
end

function pings.stopEpicMusic()
    state.epicMusicPlaying = false
    resetMusicPlayback()
end

function pings.setIdlePawTaps(state)
    idlePawTapsEnabled = state
    idleTapAge = -1
    if not state then
        idleStillTicks = 0
    end
end

function pings.setBurrow(state)
    burrowEnabled = state
    if state then
        if burrowStage == 0 or burrowStage == 4 then
            burrowStage = 1
            burrowAge = 0
        end
    elseif burrowStage ~= 0 then
        burrowStage = 4
        burrowAge = 0
    end
end

function pings.setSit(state)
    sitEnabled = state
end

function pings.setEldritch(state)
    eldritchEnabled = state
end

function pings.setEyeGlow(enabled)
    state.eyeGlowEnabled = enabled
end

function pings.setCritCoach(enabled)
    state.critCoachEnabled = enabled
    state.critCuePlayed = false
end

function pings.setFloatingCards(state)
    floatingCardsEnabled = state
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

    state.cardFaceOrder = faces
    state.cardFinalSlots = slots
end

local function applyJesterEmote(emote, enabled, cardSeed)
    if emote == "hop" then
        -- Explicit state prevents the owner's local action and ping from
        -- toggling the ball trick straight back off.
        state.gestureType = enabled and 3 or (state.gestureType == 3 and 0 or state.gestureType)
        state.gestureTimer = 0
        return
    end

    if emote == "juggle" then
        -- Explicit state makes this toggle safe on both the owner and viewers.
        state.gestureType = enabled and 2 or (state.gestureType == 2 and 0 or state.gestureType)
        state.gestureTimer = 0
        return
    end

    local durations = {bow = 48, tumble = 78, cards = 420, music_box = 480}
    local types = {bow = 1, tumble = 4, cards = 5, music_box = 10}
    if emote == "stop" then
        state.gestureType = 0
        state.gestureTimer = 0
        MusicBox.lastCue = 0
        MusicBox.scarePlayed = false
        return
    end
    state.gestureType = types[emote] or 0
    state.gestureDuration = durations[emote] or 1
    state.gestureTimer = state.gestureDuration
    state.lastCardSoundCue = -1
    if emote == "cards" then
        makeCardTrickArrangement(cardSeed)
    elseif emote == "music_box" then
        -- Clear conflicting poses so the Music Box is the only active performance.
        burrowEnabled = false
        burrowStage = 0
        burrowAge = 0
        sitEnabled = false
        if sitAction then sitAction:setToggled(false) end
        state.ballTrickBlend = 0
        state.ballJumpAge = -1
        state.ballJumpLocked = false
        state.musicTrack = 5 -- Lavender Town plays from the box by default.
        state.epicMusicPlaying = false
        resetMusicPlayback()
        MusicBox.lastCue = 0
        MusicBox.scarePlayed = false
    end
end

function pings.setJesterEmote(emote, enabled, cardSeed)
    applyJesterEmote(emote, enabled, cardSeed)
end

local function sendJesterEmote(emote)
    local enabled = true
    if emote == "hop" then
        enabled = state.gestureType ~= 3
    elseif emote == "juggle" then
        enabled = state.gestureType ~= 2
    end

    -- The performer creates one seed and shares it, so all viewers see
    -- the same card identities and the same final random positions.
    local cardSeed = emote == "cards" and math.random(1, 2147483646) or 0
    applyJesterEmote(emote, enabled, cardSeed)
    pings.setJesterEmote(emote, enabled, cardSeed)
end

-- Procedural walking cycle for the legs and feet.
local gaitPhase = 0
local gaitPhaseOld = 0
local gaitAmount = 0
local gaitAmountOld = 0
local gaitSide = 0
local gaitSideOld = 0
local gaitRate = 0
local gaitRateOld = 0
local verticalSpeedSmooth = 0
local verticalSpeedSmoothOld = 0
local jumpBlend = 0
local jumpBlendOld = 0
local airPhase = 0
local airPhaseOld = 0

local function clamp(value, minimum, maximum)
    return math.max(minimum, math.min(maximum, value))
end

local function easeBox(value)
    value = clamp(value, 0, 1)
    return value * value * (3 - 2 * value)
end

events.TICK:register(function()
    state.ticks = state.ticks + 1

    -- Crit Coach: one cue per jump, only when a crit is actually available.
    if not player:isFalling() then
        state.critCuePlayed = false
    elseif state.critCoachEnabled and host:isHost() and not state.critCuePlayed
        and not player:isSprinting()
        and not player:isInWater()
        and not player:isClimbing()
        and not player:isGliding()
        and not player:getVehicle()
        and not host:isFlying()
        and host:getAttackCharge() >= 0.848 then
        state.critTarget = player:getTargetedEntity(host:getReachDistance())
        if state.critTarget and state.critTarget:isLiving() and state.critTarget:isAlive() then
            do
                local critBlockedEffect = false
                for _, effect in pairs(host:getStatusEffects()) do
                    local effectName = string.lower(tostring(effect.name or ""))
                    if effectName:find("slow_falling", 1, true)
                        or effectName:find("blindness", 1, true)
                        or effectName:find("levitation", 1, true) then
                        critBlockedEffect = true
                        break
                    end
                end
                if not critBlockedEffect then
                    sounds:playSound("block.note_block.pling", player:getPos(), 0.58, 1.65, false)
                    state.critCuePlayed = true
                end
            end
        end
    end

    -- Chest audio and the one-shot jumpscare are synchronized to the lid.
    if state.gestureType == 10 then
        local boxProgress = clamp(1 - state.gestureTimer / state.gestureDuration, 0, 1)
        local boxCue = 0
        if boxProgress >= 0.06 then boxCue = 1 end
        if boxProgress >= 0.32 then boxCue = 2 end
        if boxProgress >= 0.56 then boxCue = 3 end
        if boxProgress >= 0.80 then boxCue = 4 end
        if boxProgress >= 0.95 then boxCue = 5 end
        if boxCue > MusicBox.lastCue then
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
            MusicBox.lastCue = boxCue
        end
        if boxProgress >= 0.19 and not MusicBox.scarePlayed then
            sounds:playSound("entity.warden.roar", player:getPos() + vec(0, 1, 0), 1.10, 0.62, false)
            sounds:playSound("entity.warden.sonic_boom", player:getPos(), 0.72, 0.72, false)
            MusicBox.scarePlayed = true
        end
    else
        MusicBox.lastCue = 0
        MusicBox.scarePlayed = false
    end

    -- Cartoon timing: hop up, dive into the opening, stay underground,
    -- then pop back out when the toggle is switched off.
    if burrowStage == 1 then
        burrowAge = burrowAge + 1
        if burrowAge >= 8 then
            burrowStage = 2
            burrowAge = 0
        end
    elseif burrowStage == 2 then
        burrowAge = burrowAge + 1
        if burrowAge >= 10 then
            burrowStage = 3
            burrowAge = 0
        end
    elseif burrowStage == 4 then
        burrowAge = burrowAge + 1
        if burrowAge >= 10 then
            burrowStage = 0
            burrowAge = 0
            burrowEnabled = false
        end
    end

    local forward = clamp(squassets.forwardVel(), -1.0, 1.0)
    local vertical = clamp(squassets.verticalVel(), -1.0, 1.0)
    local sideways = clamp(squassets.sideVel(), -1.0, 1.0)

    state.moveX = clamp(-forward * 27 - vertical * 11, -33, 33)
    state.moveZ = clamp(sideways * 27, -27, 27)

    -- Acceleration catches starts, stops, jumps, landings, and turns.
    -- Follow-through increases gradually toward the bell ends.
    local forwardAccel = clamp(forward - state.previousForward, -0.45, 0.45)
    local verticalAccel = clamp(vertical - state.previousVertical, -0.65, 0.65)
    local sideAccel = clamp(sideways - state.previousSideways, -0.45, 0.45)
    state.tailAccelForward = forwardAccel
    state.tailAccelVertical = verticalAccel
    state.tailAccelSide = sideAccel
    state.previousForward = forward
    state.previousVertical = vertical
    state.previousSideways = sideways

    for i = 1, 5 do
        local weight = 0.45 + i * 0.18
        local leftTargetX = clamp(-forwardAccel * 24 - verticalAccel * 9, -9, 9) * weight
        local rightTargetX = clamp(-forwardAccel * 22 - verticalAccel * 10, -9, 9) * (weight * 0.96)
        local leftTargetZ = clamp(sideAccel * 22, -8, 8) * weight
        local rightTargetZ = clamp(-sideAccel * 24, -8, 8) * (weight * 0.94)

        state.leftEarXVelocity[i] = (state.leftEarXVelocity[i] + (leftTargetX - state.leftEarX[i]) * 0.34) * 0.72
        state.leftEarZVelocity[i] = (state.leftEarZVelocity[i] + (leftTargetZ - state.leftEarZ[i]) * 0.34) * 0.72
        state.rightEarXVelocity[i] = (state.rightEarXVelocity[i] + (rightTargetX - state.rightEarX[i]) * 0.31) * 0.74
        state.rightEarZVelocity[i] = (state.rightEarZVelocity[i] + (rightTargetZ - state.rightEarZ[i]) * 0.31) * 0.74

        state.leftEarX[i] = clamp(state.leftEarX[i] + state.leftEarXVelocity[i], -10, 10)
        state.leftEarZ[i] = clamp(state.leftEarZ[i] + state.leftEarZVelocity[i], -9, 9)
        state.rightEarX[i] = clamp(state.rightEarX[i] + state.rightEarXVelocity[i], -10, 10)
        state.rightEarZ[i] = clamp(state.rightEarZ[i] + state.rightEarZVelocity[i], -9, 9)
    end

    local moveVelocity = player:getVelocity()
    local speed = math.sqrt(moveVelocity.x * moveVelocity.x + moveVelocity.z * moveVelocity.z)
    local onGround = player:isOnGround()

    trackedHeadLookOld = trackedHeadLook
    local rawHeadLook = squassets.getHeadRot():add(vanilla_model.HEAD:getOffsetRot())
    local targetHeadLook = vec(
        clamp(rawHeadLook.x, -20, 20),
        clamp(rawHeadLook.y, -35, 35),
        clamp(rawHeadLook.z, -8, 8)
    )
    trackedHeadLook = math.lerp(trackedHeadLook, targetHeadLook, 0.42)

    -- Feed FOX Gaze face-relative coordinates, not a world-space point.
    -- The avatar's custom head already follows targetHeadLook, so tracking a
    -- world point would be almost straight ahead in the head's local frame.
    -- Reset gaze after three seconds without meaningful head-look movement.
    -- A small threshold filters out sub-pixel mouse/controller noise.
    if state.eyeLookLast == nil
        or math.abs(targetHeadLook.x - state.eyeLookLast.x) > 0.25
        or math.abs(targetHeadLook.y - state.eyeLookLast.y) > 0.25
        or math.abs(targetHeadLook.z - state.eyeLookLast.z) > 0.25 then
        state.eyeLookStillTicks = 0
        state.eyeLookLast = targetHeadLook
    else
        state.eyeLookStillTicks = math.min(state.eyeLookStillTicks + 1, 60)
    end

    -- Feed FOX Gaze face-relative coordinates, not a world-space point.
    -- After 60 still ticks (3 seconds), ease the pupils back to dead center.
    local eyeGazeTarget = vec(0, 0)
    if state.eyeLookStillTicks < 60 then
        eyeGazeTarget = vec(
            clamp(-trackedHeadLook.y / 35, -1, 1),
            clamp(trackedHeadLook.x / 20, -1, 1)
        )
    end
    bunnyGaze:setTargetOverride(eyeGazeTarget)

    if eldritchEnabled then
        eldritchAge = math.min(eldritchAge + 4, 240)
    else
        eldritchAge = math.max(eldritchAge - 2, 0)
    end
    eldritchBlend = math.lerp(eldritchBlend, eldritchEnabled and 1 or 0,
        eldritchEnabled and 0.025 or 0.08)

    -- Automatically stand up as soon as the player moves, crouches, or leaves the ground.
    -- This also resets the action-wheel toggle so Sit does not remain visually enabled.
    if sitEnabled and (speed > 0.025 or not onGround or player:getPose() == "CROUCHING") then
        sitEnabled = false
        if sitAction then
            sitAction:setToggled(false)
        end
    end

    -- The EPIC-inspired tracks use separate note-block instruments as voices.
    -- Other tracks retain their original bell/chime sound.
    local function playMusicBell(pitch, noteIndex)
        local soundPos = player:getPos() + vec(0, 1.65, 0)
        if state.musicTrack == 7 then
            -- Open Arms: warm harp foundation, guitar harmony, flute melody,
            -- and bright bell/chime accents that build through later sections.
            sounds:playSound("block.note_block.harp", soundPos, 0.38, pitch, false)
            if pitch < 0.58 then
                sounds:playSound("block.note_block.bass", soundPos, 0.30,
                    math.min(math.max(pitch * 2, 0.5), 2.0), false)
            elseif pitch < 1.25 then
                sounds:playSound("block.note_block.guitar", soundPos, 0.19, pitch, false)
            else
                sounds:playSound("block.note_block.flute", soundPos, 0.27, pitch, false)
            end
            if noteIndex % 4 == 0 then
                sounds:playSound("block.note_block.chime", soundPos, 0.17,
                    math.min(pitch * 1.5, 2.0), false)
            elseif noteIndex % 3 == 0 then
                sounds:playSound("block.note_block.bell", soundPos, 0.18, pitch, false)
            end
            if state.epicMusicTracks.openArms.section >= 3
                and pitch > 1.3 and noteIndex % 2 == 0 then
                sounds:playSound("block.note_block.pling", soundPos, 0.11, pitch, false)
            end
        elseif state.musicTrack == 8 then
            -- Keep Your Friends Close: banjo/guitar drive, deep didgeridoo and
            -- bass, with iron-xylophone and cowbell accents for a nautical,
            -- theatrical ensemble texture.
            sounds:playSound("block.note_block.banjo", soundPos, 0.34, pitch, false)
            if pitch < 0.58 then
                sounds:playSound("block.note_block.didgeridoo", soundPos, 0.25,
                    math.min(math.max(pitch * 2, 0.5), 2.0), false)
                sounds:playSound("block.note_block.bass", soundPos, 0.22,
                    math.min(math.max(pitch * 2, 0.5), 2.0), false)
            elseif pitch < 1.25 then
                sounds:playSound("block.note_block.guitar", soundPos, 0.18, pitch, false)
            else
                sounds:playSound("block.note_block.iron_xylophone", soundPos, 0.28, pitch, false)
            end
            if noteIndex % 4 == 0 then
                sounds:playSound("block.note_block.cow_bell", soundPos, 0.18, pitch, false)
            elseif noteIndex % 3 == 0 then
                sounds:playSound("block.note_block.bell", soundPos, 0.18, pitch, false)
            end
            if state.epicMusicTracks.keepFriendsClose.section >= 2
                and pitch > 1.25 and noteIndex % 2 == 0 then
                sounds:playSound("block.note_block.chime", soundPos, 0.13,
                    math.min(pitch * 1.5, 2.0), false)
            end
        else
            sounds:playSound("block.note_block.bell", soundPos, 0.48, pitch, false)
            if noteIndex % 8 == 0 then
                sounds:playSound("block.note_block.chime", soundPos, 0.26,
                    math.min(pitch * 2, 2.0), false)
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

    -- The six original tracks remain movement-gated by Ear Bells.
    -- EPIC tracks 7 and 8 start when selected and continue through standing,
    -- walking, sprinting, and jumping until Stop EPIC Music is selected.
    local musicMoving = speed > 0.025 or not onGround or state.gestureType == 10
        or ((state.musicTrack == 7 or state.musicTrack == 8) and state.epicMusicPlaying)
    if (((state.bellSoundsEnabled and state.musicTrack ~= 7 and state.musicTrack ~= 8)
        or state.gestureType == 10 or state.epicMusicPlaying)
        and musicMoving and state.gestureType ~= 5) then
        if state.musicTrack == 2 then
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

        elseif state.musicTrack == 1 then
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

        elseif state.musicTrack == 3 then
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

        elseif state.musicTrack == 4 then
            -- Entry of the Gladiators: fast chromatic circus-march melody.
            gladiatorsClock = gladiatorsClock + 1
            while gladiatorsEventIndex <= #gladiatorsEvents do
                local event = gladiatorsEvents[gladiatorsEventIndex]
                if event[1] > gladiatorsClock then break end
                playMusicBell(2 ^ ((event[2] - 66) / 12), gladiatorsEventIndex)
                gladiatorsEventIndex = gladiatorsEventIndex + 1
            end
            if gladiatorsClock >= gladiatorsLength then
                gladiatorsClock = 0
                gladiatorsEventIndex = 1
            end

        elseif state.musicTrack == 5 then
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

        elseif state.musicTrack == 6 then
            eldritchHorrorClock = eldritchHorrorClock + 1
            while eldritchHorrorEventIndex <= #eldritchHorrorEvents do
                local event = eldritchHorrorEvents[eldritchHorrorEventIndex]
                if event[1] > eldritchHorrorClock then break end
                playMusicBell(2 ^ ((event[2] - 45) / 12), eldritchHorrorEventIndex)
                eldritchHorrorEventIndex = eldritchHorrorEventIndex + 1
            end
            if eldritchHorrorClock >= eldritchHorrorLength then
                eldritchHorrorClock = 0
                eldritchHorrorEventIndex = 1
            end

        elseif state.musicTrack == 7 then
            state.epicMusicTracks.openArms.clock = state.epicMusicTracks.openArms.clock + 1
            state.epicMusicTracks.openArms.elapsed = state.epicMusicTracks.openArms.elapsed + 1
            if state.epicMusicTracks.openArms.clock
                >= state.epicMusicTracks.openArms.phraseEighths * state.epicMusicTracks.openArms.ticksPerEighth then
                state.epicMusicTracks.openArms.clock = 0
                state.epicMusicTracks.openArms.eventIndex = 1
                state.epicMusicTracks.openArms.section = state.epicMusicTracks.openArms.section + 1
                state.epicMusicTracks.openArms.lastStep = -1
            end
            state.epicMusicTracks.openArms.step =
                math.floor(state.epicMusicTracks.openArms.clock / state.epicMusicTracks.openArms.ticksPerEighth)
            if state.epicMusicTracks.openArms.step > state.epicMusicTracks.openArms.lastStep then
                state.epicMusicTracks.openArms.lastStep = state.epicMusicTracks.openArms.step
                if state.epicMusicTracks.openArms.step % 2 == 0 then
                    sounds:playSound("block.note_block.hat", player:getPos(), 0.085, 1.12, false)
                end
                if state.epicMusicTracks.openArms.step % 8 == 0
                    or state.epicMusicTracks.openArms.step % 8 == 4 then
                    sounds:playSound("block.note_block.basedrum", player:getPos(), 0.22, 0.92, false)
                elseif state.epicMusicTracks.openArms.step % 8 == 2
                    or state.epicMusicTracks.openArms.step % 8 == 6 then
                    sounds:playSound("block.note_block.snare", player:getPos(), 0.11, 1.08, false)
                end
                if state.epicMusicTracks.openArms.section >= 2
                    and state.epicMusicTracks.openArms.step % 16 == 15 then
                    sounds:playSound("block.note_block.chime", player:getPos(), 0.16, 1.45, false)
                end
            end
            while state.epicMusicTracks.openArms.eventIndex <= #state.epicMusicTracks.openArms.events do
                if state.epicMusicTracks.openArms.events[state.epicMusicTracks.openArms.eventIndex][1]
                    * state.epicMusicTracks.openArms.ticksPerEighth > state.epicMusicTracks.openArms.clock then break end
                playMusicBell(
                    2 ^ ((state.epicMusicTracks.openArms.events[state.epicMusicTracks.openArms.eventIndex][2] - 66) / 12),
                    state.epicMusicTracks.openArms.eventIndex
                )
                state.epicMusicTracks.openArms.eventIndex = state.epicMusicTracks.openArms.eventIndex + 1
            end
            if state.epicMusicTracks.openArms.elapsed >= state.epicMusicTracks.openArms.lengthEighths
                * state.epicMusicTracks.openArms.ticksPerEighth then
                state.epicMusicTracks.openArms.clock = 0
                state.epicMusicTracks.openArms.elapsed = 0
                state.epicMusicTracks.openArms.eventIndex = 1
                state.epicMusicTracks.openArms.section = 0
                state.epicMusicTracks.openArms.step = 0
                state.epicMusicTracks.openArms.lastStep = -1
            end

        elseif state.musicTrack == 8 then
            state.epicMusicTracks.keepFriendsClose.clock = state.epicMusicTracks.keepFriendsClose.clock + 1
            state.epicMusicTracks.keepFriendsClose.elapsed = state.epicMusicTracks.keepFriendsClose.elapsed + 1
            if state.epicMusicTracks.keepFriendsClose.clock
                >= state.epicMusicTracks.keepFriendsClose.phraseEighths * state.epicMusicTracks.keepFriendsClose.ticksPerEighth then
                state.epicMusicTracks.keepFriendsClose.clock = 0
                state.epicMusicTracks.keepFriendsClose.eventIndex = 1
                state.epicMusicTracks.keepFriendsClose.section = state.epicMusicTracks.keepFriendsClose.section + 1
                state.epicMusicTracks.keepFriendsClose.lastStep = -1
            end
            state.epicMusicTracks.keepFriendsClose.step =
                math.floor(state.epicMusicTracks.keepFriendsClose.clock / state.epicMusicTracks.keepFriendsClose.ticksPerEighth)
            if state.epicMusicTracks.keepFriendsClose.step > state.epicMusicTracks.keepFriendsClose.lastStep then
                state.epicMusicTracks.keepFriendsClose.lastStep = state.epicMusicTracks.keepFriendsClose.step
                sounds:playSound("block.note_block.hat", player:getPos(), 0.10, 1.18, false)
                if state.epicMusicTracks.keepFriendsClose.step % 8 == 0
                    or state.epicMusicTracks.keepFriendsClose.step % 8 == 4 then
                    sounds:playSound("block.note_block.basedrum", player:getPos(), 0.25, 0.86, false)
                elseif state.epicMusicTracks.keepFriendsClose.step % 8 == 2
                    or state.epicMusicTracks.keepFriendsClose.step % 8 == 6 then
                    sounds:playSound("block.note_block.snare", player:getPos(), 0.16, 1.02, false)
                end
                if state.epicMusicTracks.keepFriendsClose.section >= 1
                    and state.epicMusicTracks.keepFriendsClose.step % 8 == 7 then
                    sounds:playSound("block.note_block.cow_bell", player:getPos(), 0.15, 1.32, false)
                end
            end
            while state.epicMusicTracks.keepFriendsClose.eventIndex <= #state.epicMusicTracks.keepFriendsClose.events do
                if state.epicMusicTracks.keepFriendsClose.events[state.epicMusicTracks.keepFriendsClose.eventIndex][1]
                    * state.epicMusicTracks.keepFriendsClose.ticksPerEighth > state.epicMusicTracks.keepFriendsClose.clock then break end
                playMusicBell(
                    2 ^ ((state.epicMusicTracks.keepFriendsClose.events[state.epicMusicTracks.keepFriendsClose.eventIndex][2] - 66) / 12),
                    state.epicMusicTracks.keepFriendsClose.eventIndex
                )
                state.epicMusicTracks.keepFriendsClose.eventIndex = state.epicMusicTracks.keepFriendsClose.eventIndex + 1
            end
            if state.epicMusicTracks.keepFriendsClose.elapsed >= state.epicMusicTracks.keepFriendsClose.lengthEighths
                * state.epicMusicTracks.keepFriendsClose.ticksPerEighth then
                state.epicMusicTracks.keepFriendsClose.clock = 0
                state.epicMusicTracks.keepFriendsClose.elapsed = 0
                state.epicMusicTracks.keepFriendsClose.eventIndex = 1
                state.epicMusicTracks.keepFriendsClose.section = 0
                state.epicMusicTracks.keepFriendsClose.step = 0
                state.epicMusicTracks.keepFriendsClose.lastStep = -1
            end
        end

        -- Tiny rabbit footfalls: soft wooden taps, less frequent than real footsteps.
        if onGround and speed > 0.10 and state.ticks % 18 == 0 then
            local tapPitch = player:isSprinting() and 1.18 or 1.04
            sounds:playSound("block.wood.step", player:getPos(), 0.42, tapPitch, false)
        end

        -- A gentle rabbit squeak now and then, like the little musician between phrases.
        if state.ticks >= state.rabbitSqueakNext then
            sounds:playSound("entity.rabbit.ambient", player:getPos() + vec(0, 1.1, 0),
                1.0, 0.92 + (state.ticks % 7) * 0.035, false)
            state.rabbitSqueakNext = state.ticks + 260 + (state.ticks % 180)
        end
    end

    -- Very occasional alternating paw thump while standing completely still.
    -- The visual lift and sound are triggered together, and can be disabled.
    if onGround and speed < 0.025 and state.gestureType == 0 then
        idleStillTicks = idleStillTicks + 1
    else
        idleStillTicks = 0
    end
    if idleTapAge >= 0 then
        idleTapAge = idleTapAge + 1
        if idleTapAge > 18 then idleTapAge = -1 end
    end
    if idlePawTapsEnabled and idleStillTicks >= idleTapNext then
        idleTapSide = 1 - idleTapSide
        idleTapStrength = 0.9 + (state.ticks % 5) * 0.12
        idleTapAge = 0
        -- Wait another 45–90 seconds of uninterrupted idling before the next tap.
        idleTapNext = idleStillTicks + 900 + (state.ticks % 900)
        sounds:playSound("block.wooden_pressure_plate.click_on",
            player:getPos() + vec(0, 0.08, 0),
            0.10 + (state.ticks % 3) * 0.015, 0.82 + (state.ticks % 5) * 0.045, false)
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
    if state.gestureType == 3 then
        state.ballRollAngle = state.ballRollAngle
            - forwardSpeed * (16 / 5.5) * (180 / math.pi) * 0.9
    end
    local targetBallMomentum = state.gestureType == 3 and clamp(forwardSpeed / 0.18, -1, 1) or 0
    state.ballMomentum = math.lerp(state.ballMomentum, targetBallMomentum, 0.22)

    local ascending = not onGround and playerVelocity.y > 0.12

    -- A quiet vanilla rabbit hop sound when the music-enabled bunny takes off.
    if state.bellSoundsEnabled and musicMoving and state.gestureType ~= 5 and ascending and state.wasOnGround then
        sounds:playSound("entity.rabbit.jump", player:getPos(), 1.5, 1.12, false)
    end

    -- Keep one jump animation active until it has completed AND the player
    -- has physically landed. This stops repeated sprint-jumps from restarting
    -- the flip halfway through its previous landing.
    if state.ballJumpLocked and state.ballJumpAge >= state.ballJumpDuration and onGround then
        state.ballJumpAge = -1
        state.ballJumpLocked = false
    end

    if state.gestureType == 3 and ascending and not state.ballJumpLocked then
        state.ballJumpAge = 0
        state.ballJumpLocked = true
        -- A very high hop for the one-block avatar, with an even taller sprint jump.
        state.ballJumpPower = player:isSprinting() and 94 or 78
        state.ballJumpDuration = player:isSprinting() and 44 or 40
    end
    state.ballWasAscending = ascending
    if state.ballJumpAge >= 0 then
        state.ballJumpAge = math.min(state.ballJumpAge + 1, state.ballJumpDuration)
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
    state.leftShieldBlend = math.lerp(state.leftShieldBlend, leftHasShield and 1 or 0, leftHasShield and 0.28 or 0.22)
    state.rightShieldBlend = math.lerp(state.rightShieldBlend, rightHasShield and 1 or 0, rightHasShield and 0.28 or 0.22)

    -- Tail reacts to starts, stops, jumps, and changes of direction.
    local tailTargetPitch = clamp(-(tonumber(state.tailAccelForward) or 0) * 28
        - (tonumber(state.tailAccelVertical) or 0) * 13, -11, 11)
    local tailTargetYaw = clamp((tonumber(state.tailAccelSide) or 0) * 24, -9, 9)
    state.tailPitchVelocity = (state.tailPitchVelocity + (tailTargetPitch - state.tailPitch) * 0.30) * 0.73
    state.tailYawVelocity = (state.tailYawVelocity + (tailTargetYaw - state.tailYaw) * 0.30) * 0.73
    state.tailPitch = clamp(state.tailPitch + state.tailPitchVelocity, -12, 12)
    state.tailYaw = clamp(state.tailYaw + state.tailYawVelocity, -10, 10)

    -- A short, soft recoil when the feet touch down.
    if onGround and not state.wasOnGround then
        state.landingAge = 0
    end
    state.wasOnGround = onGround
    if state.landingAge >= 0 then
        state.landingAge = state.landingAge + 1
        if state.landingAge > 12 then state.landingAge = -1 end
    end

    -- The card trick stops with the cards face-down. Crouching is the
    -- magician's cue to continue and reveal the shuffled faces.
    if state.gestureType == 5 and state.gestureTimer <= 126 and state.gestureTimer > 0
        and player:getPose() ~= "CROUCHING" then
        -- Hold the suspense pose until the performer crouches.
    elseif state.gestureTimer > 0 then
        state.gestureTimer = state.gestureTimer - 1
        if state.gestureTimer <= 0 then
            state.gestureType = 0
        end
    end

    -- Smoothly blend the ball trick on and off instead of snapping the pose.
    local ballTrickTarget = state.gestureType == 3 and 1 or 0
    state.ballTrickBlend = math.lerp(state.ballTrickBlend, ballTrickTarget, 0.18)
    if ballTrickTarget == 1 and state.ballTrickBlend > 0.995 then
        state.ballTrickBlend = 1
    elseif ballTrickTarget == 0 and state.ballTrickBlend < 0.005 then
        state.ballTrickBlend = 0
    end

    -- Keep the previous tick's values so RENDER can interpolate between them.
    gaitPhaseOld = gaitPhase
    gaitAmountOld = gaitAmount
    gaitSideOld = gaitSide
    gaitRateOld = gaitRate
    verticalSpeedSmoothOld = verticalSpeedSmooth
    jumpBlendOld = jumpBlend
    airPhaseOld = airPhase

    local targetAmount = onGround and clamp(speed / 0.16, 0, 1) or 0
    gaitAmount = math.lerp(gaitAmount, targetAmount, onGround and 0.24 or 0.12)
    jumpBlend = math.lerp(jumpBlend, onGround and 0 or 1, onGround and 0.18 or 0.13)
    gaitSide = math.lerp(gaitSide, sideways, 0.22)
    gaitRate = math.lerp(gaitRate, speed * (onGround and (player:isSprinting() and 5.6 or 4.8) or 3.6), 0.14)
    verticalSpeedSmooth = math.lerp(verticalSpeedSmooth, vertical, 0.22)

    -- Smooth cadence through starts/stops and keep the same phase for both legs.
    if gaitRate > 0.001 then
        gaitPhase = gaitPhase + gaitRate
    end
    airPhase = airPhase + 0.24 + math.abs(verticalSpeedSmooth) * 0.12
end)

local renderCache = {}

-- Keep the sit arm blend numeric even if a pose value is missing or malformed.
local function blendNumeric(fromValue, targetValue, amountValue)
    local from = tonumber(fromValue) or 0
    local target = tonumber(targetValue) or 0
    local amount = tonumber(amountValue) or 0
    if amount < 0 then
        amount = 0
    elseif amount > 1 then
        amount = 1
    end
    return from + (target - from) * amount
end

local function renderFloatingCard(card, i)
    local floatPhase = state.ticks * 0.055 + i * 1.55
    local floatScale = 0.30
    local floatRoll = (i - 2) * 6 + math.sin(floatPhase * 0.7) * 2.0
    local floatX = (i - 2) * 11.0 + math.sin(floatPhase) * 0.45
    local floatY = 40.5 + math.sin(floatPhase * 1.1) * 0.48
    local halfWidth = 8 * floatScale
    local halfHeight = 12 * floatScale
    local rollRad = math.rad(floatRoll)
    local anchorX = floatX + halfWidth * math.cos(rollRad) - halfHeight * math.sin(rollRad)
    local anchorY = floatY + halfWidth * math.sin(rollRad) + halfHeight * math.cos(rollRad)

    card.front:setUVPixels((state.cardFaceOrder[i] - 1) * 16, 0)
    card.front:setVisible(true)
    card.front:setPos(anchorX, anchorY, -7.25 + (i - 2) * 0.05)
    card.front:setRot(0, 0, floatRoll)
    card.front:setScale(floatScale, floatScale, 1)
    card.back:setVisible(false)
end

-- Keep all ear spring and expression locals out of the high-local-count RENDER callback.
local function updateBunnyEars(idleBlend, ballSitBlend, juggle, bow, tumble, flip, gestureProgress, sitPose)
    local idleEarFidget = (math.sin(state.ticks * 0.038) * 0.65
        + math.sin(state.ticks * 0.015 + 1.7) * 0.35) * idleBlend
        + math.sin(state.ticks * 0.24) * 1.15 * burrowBlend

    for i = 1, 5 do
        local phase = state.ticks * 0.085 - i * 0.55
        local idle = math.sin(phase) * 0.35 + idleEarFidget * (1 - i * 0.08)
        local idle2 = math.sin(phase + 0.75) * 0.35 + idleEarFidget * (0.75 - i * 0.06)
        leftFlex[i]:setOffsetRot(vec(state.leftEarX[i] + idle, 0, state.leftEarZ[i]))
        rightFlex[i]:setOffsetRot(vec(state.rightEarX[i] + idle2, 0, state.rightEarZ[i]))
    end

    -- All extra ear expression stays on the flex chain. Ear_R and EarHat_R
    -- remain fixed as the head-connected attachment.
    local leftSitTwitch = math.sin(state.ticks * 0.17) * 2.2 * ballSitBlend
    local rightSitTwitch = math.sin(state.ticks * 0.17 + 1.15) * 2.6 * ballSitBlend
    local leftEarPhase = state.ticks * 0.085 - 0.55
    local rightEarPhase = leftEarPhase + 0.75
    local leftEarIdle = math.sin(leftEarPhase) * 0.35 + idleEarFidget * 0.92
    local rightEarIdle = math.sin(rightEarPhase) * 0.35 + idleEarFidget * 0.69

    leftFlex[1]:setOffsetRot(vec(
        state.leftEarX[1] + leftEarIdle + juggle * 2 - bow * 1.5 + tumble * 2
            + flip * math.sin(gestureProgress * math.pi * 4) * 13 + leftSitTwitch + sitPose * 4,
        0,
        state.leftEarZ[1] - juggle * 3 - flip * 10 - leftSitTwitch * 0.55 - sitPose * 2
    ))
    rightFlex[1]:setOffsetRot(vec(
        state.rightEarX[1] + rightEarIdle + juggle * 2 - bow * 1.5 + tumble * 2
            - flip * math.sin(gestureProgress * math.pi * 4 + 0.8) * 13 + rightSitTwitch + sitPose * 4,
        0,
        state.rightEarZ[1] + juggle * 3 + flip * 10 + rightSitTwitch * 0.55 + sitPose * 2
    ))
end

events.RENDER:register(function(delta, context)
    renderCache.time = state.ticks - 1 + delta
    -- Cache interpolation values before any render logic uses them.
    -- This avoids nil reads and keeps torso/idle motion in sync with the gait.
    renderCache.gaitPhase = math.lerp(gaitPhaseOld, gaitPhase, delta)
    renderCache.amount = math.lerp(gaitAmountOld, gaitAmount, delta)
    renderCache.side = math.lerp(gaitSideOld, gaitSide, delta)
    renderCache.airborne = math.lerp(jumpBlendOld, jumpBlend, delta)
    renderCache.airMotion = math.lerp(airPhaseOld, airPhase, delta)
    -- The custom arms normally stay in the model's manually animated rig.
    -- In first person, temporarily attach them to Figura's vanilla arm pivots,
    -- cancelling their Blockbench world-space pivot so the first-person arm
    -- transform places them in front of the camera.
renderCache.firstPerson = context == "FIRST_PERSON"
Head:setVisible(context ~= "FIRST_PERSON" and (context ~= "OTHER" or not renderer:isFirstPerson()))
    if renderCache.firstPerson ~= armsInFirstPerson then
        if renderCache.firstPerson then
            LeftArm:setParentType("LeftArm")
            LeftArm:setPos(4.03, -21.36, 0)
            RightArm:setParentType("RightArm")
            RightArm:setPos(-4.03, -21.36, 0)
        else
            LeftArm:setParentType("Model")
            LeftArm:setPos(0, 0, 0)
            RightArm:setParentType("Model")
            RightArm:setPos(0, 0, 0)
        end
        armsInFirstPerson = renderCache.firstPerson
    end

    renderCache.isCrouching = player:getPose() == "CROUCHING"
    -- Stage-specific vertical movement keeps the entrance on the floor while
    -- the avatar itself jumps and then disappears into it.
    renderCache.burrowOffset = 0
    renderCache.burrowHoleScale = 0
    renderCache.burrowStretch = 0
    renderCache.burrowTilt = 0
    if burrowStage == 1 then
        renderCache.burrowProgress = clamp(burrowAge / 8, 0, 1)
        renderCache.burrowOffset = math.sin(renderCache.burrowProgress * math.pi * 0.5) * 26
            + math.sin(renderCache.burrowProgress * math.pi) * 3
        renderCache.burrowStretch = math.sin(renderCache.burrowProgress * math.pi) * 0.10
        renderCache.burrowTilt = -math.sin(renderCache.burrowProgress * math.pi) * 6
        renderCache.burrowHoleScale = renderCache.burrowProgress * 0.20
        burrowBlend = 0
    elseif burrowStage == 2 then
        renderCache.burrowProgress = clamp(burrowAge / 10, 0, 1)
        renderCache.burrowOffset = math.lerp(26, -42, renderCache.burrowProgress * renderCache.burrowProgress)
        renderCache.burrowStretch = -math.sin(renderCache.burrowProgress * math.pi) * 0.065
        renderCache.burrowTilt = -6 - renderCache.burrowProgress * 18
        renderCache.burrowHoleScale = 0.20 + renderCache.burrowProgress * 0.80
        burrowBlend = renderCache.burrowProgress
    elseif burrowStage == 3 then
        renderCache.burrowOffset = -42
        renderCache.burrowStretch = 0
        renderCache.burrowTilt = 0
        renderCache.burrowHoleScale = 1
        burrowBlend = 1
    elseif burrowStage == 4 then
        renderCache.burrowProgress = clamp(burrowAge / 10, 0, 1)
        renderCache.burrowOffset = -42 * (1 - renderCache.burrowProgress)
            + math.sin(renderCache.burrowProgress * math.pi) * 8
        renderCache.burrowStretch = math.sin(renderCache.burrowProgress * math.pi) * 0.07
        renderCache.burrowTilt = -math.sin(renderCache.burrowProgress * math.pi) * 4
        renderCache.burrowHoleScale = 1 - renderCache.burrowProgress
        burrowBlend = 1 - renderCache.burrowProgress
    else
        burrowBlend = 0
    end
    burrowHole:setVisible(renderCache.burrowHoleScale > 0.01)
    burrowHole:setScale(renderCache.burrowHoleScale * 1.18, renderCache.burrowHoleScale * 1.18, 1)
    burrowHole:setPos(19, 0.02, 14)

    -- Hide the entire rabbit model while it is below the ground; show it again as it emerges.
    Root:setVisible(renderCache.burrowOffset > -16 or state.gestureType == 10)

    sitBlend = math.lerp(sitBlend, sitEnabled and 1 or 0, 0.16)

    -- General idle fidgets only run while grounded, still, and outside other emotes.
    renderCache.idleBlend = clamp(1 - renderCache.amount * 2.5, 0, 1)
    if not player:isOnGround() or renderCache.isCrouching or state.gestureType ~= 0
        or state.gestureTimer > 0 or state.ballTrickBlend > 0.01 then
        renderCache.idleBlend = 0
    end
    if sitEnabled then renderCache.idleBlend = renderCache.idleBlend * (1 - sitBlend) end

    -- Softer, less metronomic idle: overlapping breath and weight-shift cycles.
    renderCache.breath = math.sin(renderCache.time * 0.055) * 0.45
    renderCache.idleSway = (math.sin(renderCache.time * 0.035) * 0.24
        + math.sin(renderCache.time * 0.019 + 1.1) * 0.11) * (renderCache.idleBlend > 0 and 1 or 0)
    renderCache.idleHeadPitch = (math.sin(renderCache.time * 0.027 + 0.8) * 1.25
        + math.sin(renderCache.time * 0.013) * 0.55) * renderCache.idleBlend
    renderCache.idleHeadRoll = math.sin(renderCache.time * 0.021 + 1.7) * 1.35 * renderCache.idleBlend
    renderCache.lookRot = math.lerp(trackedHeadLookOld, trackedHeadLook, delta)
    renderCache.headLookPitch = clamp(renderCache.lookRot.x, -20, 20)
    renderCache.headLookYaw = clamp(renderCache.lookRot.y, -35, 35)
    renderCache.headLookRoll = clamp(renderCache.lookRot.z, -8, 8)
    renderCache.eldritchProgress = clamp(eldritchAge / 240, 0, 1) * eldritchBlend
    renderCache.eldritchPulse = 0.55 + 0.45 * (0.5 + 0.5 * math.sin(renderCache.time * 0.15))
    -- A rare, sharp head snap breaks the otherwise slow, unnatural movement.
    renderCache.eldritchSnap = math.max(0, math.sin(renderCache.time * 0.043 + 0.8)) ^ 24
    renderCache.eldritchJitter = (math.sin(renderCache.time * 0.37) * 2.2
        + math.sin(renderCache.time * 0.91 + 1.8) * 1.3
        + math.sin(renderCache.time * 1.73 + 0.3) * 0.75
        + renderCache.eldritchSnap * 18) * renderCache.eldritchProgress
    Head:setOffsetRot(vec(
        renderCache.headLookPitch + renderCache.idleHeadPitch + renderCache.eldritchJitter
            - renderCache.eldritchProgress * 4 - renderCache.eldritchSnap * 7,
        renderCache.headLookYaw + math.sin(renderCache.time * 0.13) * renderCache.eldritchProgress * 6
            + math.sin(renderCache.time * 0.031) * renderCache.eldritchSnap * 17,
        renderCache.headLookRoll + renderCache.idleHeadRoll
            + math.sin(renderCache.time * 0.19) * renderCache.eldritchProgress * 5
            + math.sin(renderCache.time * 0.041 + 1.2) * renderCache.eldritchSnap * 24
    ))

    -- FOX Gaze updates the pupil ModelParts from the real look direction.
    if renderCache.eldritchProgress > 0.03 or state.eyeGlowEnabled then
        -- The standalone toggle gives a restrained glow; Eldritch Form takes over
        -- with a much stronger, unstable red aura.
        EyePupilSpriteL:setLight(15, 15)
        EyePupilSpriteR:setLight(15, 15)
        EyeHaloL:setVisible(true)
        EyeHaloR:setVisible(true)
        renderCache.haloScale = renderCache.eldritchProgress > 0.03
            and (0.82 + renderCache.eldritchProgress * 0.22) * renderCache.eldritchPulse
            or 0.40 + math.sin(renderCache.time * 0.08) * 0.035
        EyeHaloL:setScale(renderCache.haloScale, renderCache.haloScale, 1)
        EyeHaloR:setScale(renderCache.haloScale, renderCache.haloScale, 1)
        EyeHaloL:setLight(15, 15)
        EyeHaloR:setLight(15, 15)
        EyeHaloL:setPos(0, 0, 0.02)
        EyeHaloR:setPos(0, 0, 0.02)
    else
        EyePupilSpriteL:setLight(nil, nil)
        EyePupilSpriteR:setLight(nil, nil)
        EyeHaloL:setVisible(false)
        EyeHaloR:setVisible(false)
        EyeHaloL:setScale(0, 0, 1)
        EyeHaloR:setScale(0, 0, 1)
    end
    local formShade = 1 - renderCache.eldritchProgress * 0.48
    Body:setColor(formShade, formShade * (1 - renderCache.eldritchProgress * 0.42), formShade * (1 - renderCache.eldritchProgress * 0.25))
    LeftLeg:setColor(formShade, formShade * (1 - renderCache.eldritchProgress * 0.42), formShade * (1 - renderCache.eldritchProgress * 0.25))
    RightLeg:setColor(formShade, formShade * (1 - renderCache.eldritchProgress * 0.42), formShade * (1 - renderCache.eldritchProgress * 0.25))
    renderCache.landingPulse = 0
    if state.landingAge >= 0 then
        renderCache.landingPulse = math.sin(state.landingAge * 0.85) * math.exp(-state.landingAge * 0.22)
    end

    -- Tiny breathing bob, a rare nose twitch, and a barely-there idle head settle.
    renderCache.muzzleBreath = math.sin(renderCache.time * 0.055 + 0.6) * 0.22
    renderCache.noseTwitch = math.max(0, math.sin(renderCache.time * 0.019 - 1.4)) ^ 18 * renderCache.idleBlend
    Muzzle:setOffsetRot(vec(renderCache.muzzleBreath + renderCache.noseTwitch * 1.8, 0, 0))
    NoseBridge:setOffsetRot(vec(-renderCache.noseTwitch * 2.2, 0, 0))

    -- A visible paw lift synced to the rare idle-thump sound.
    renderCache.tapPulse = 0
    if renderCache.idleBlend > 0.8 and idleTapAge >= 0 then
        renderCache.tapPulse = math.sin((idleTapAge / 18) * math.pi)
            * (idleTapSide == 0 and 1 or -1) * idleTapStrength
    end

    renderCache.gestureProgress = 1 - state.gestureTimer / state.gestureDuration
    renderCache.boxPlaying = state.gestureType == 10
    renderCache.boxProgress = renderCache.boxPlaying and clamp(renderCache.gestureProgress, 0, 1) or 0
    renderCache.boxTuck = renderCache.boxPlaying and easeBox((renderCache.boxProgress - 0.01) / 0.13)
        * (1 - easeBox((renderCache.boxProgress - 0.29) / 0.13)) or 0
    renderCache.boxOpen = renderCache.boxPlaying and easeBox((renderCache.boxProgress - 0.035) / 0.15)
        * (1 - easeBox((renderCache.boxProgress - 0.92) / 0.07)) or 0
    renderCache.boxPeek = renderCache.boxPlaying and easeBox((renderCache.boxProgress - 0.21) / 0.14) or 0
    renderCache.boxReachL = renderCache.boxPlaying and easeBox((renderCache.boxProgress - 0.31) / 0.15) or 0
    renderCache.boxReachR = renderCache.boxPlaying and easeBox((renderCache.boxProgress - 0.36) / 0.15) or 0
    renderCache.boxRise = renderCache.boxPlaying and easeBox((renderCache.boxProgress - 0.43) / 0.34) or 0
    renderCache.boxLegs = renderCache.boxPlaying and easeBox((renderCache.boxProgress - 0.60) / 0.27) or 0
    renderCache.boxExit = renderCache.boxPlaying and easeBox((renderCache.boxProgress - 0.76) / 0.17) or 0
    renderCache.boxSettle = renderCache.boxPlaying and easeBox((renderCache.boxProgress - 0.89) / 0.10) or 0
    renderCache.boxUncoil = renderCache.boxPlaying and easeBox((renderCache.boxProgress - 0.39) / 0.46) or 0
    renderCache.boxScare = renderCache.boxPlaying and easeBox((renderCache.boxProgress - 0.19) / 0.018)
        * (1 - easeBox((renderCache.boxProgress - 0.24) / 0.06)) or 0
    renderCache.boxLift = -9 * renderCache.boxTuck + 20 * renderCache.boxScare
        + 22 * renderCache.boxRise * (1 - renderCache.boxSettle)
    renderCache.boxLegLift = -7 * renderCache.boxTuck + 17 * renderCache.boxLegs * (1 - renderCache.boxSettle)
    renderCache.boxForward = 7 * renderCache.boxTuck + 18 * renderCache.boxExit
    renderCache.hideRabbitInBox = renderCache.boxPlaying and renderCache.boxProgress < 0.19
    MusicBox.part:setVisible(renderCache.boxPlaying)
    MusicBox.part:setPos(0, 2, -8)
    MusicBox.part.MusicBoxLid:setOffsetRot(vec(108 * renderCache.boxOpen, 0, 0))
    MusicBox.part.Crank:setOffsetRot(vec(0, 0, renderCache.time * 1.7 * (renderCache.boxPlaying and 1 or 0)))
    Body:setVisible(not renderCache.hideRabbitInBox)
    LeftLeg:setVisible(not renderCache.hideRabbitInBox)
    RightLeg:setVisible(not renderCache.hideRabbitInBox)
    renderCache.gestureEnvelope = 0
    if state.gestureTimer > 0 then
        renderCache.gestureEnvelope = math.sin(renderCache.gestureProgress * math.pi)
    end
    renderCache.bow = state.gestureType == 1 and renderCache.gestureEnvelope or 0
    renderCache.juggle = state.gestureType == 2 and 1 or 0
    renderCache.cardTrick = state.gestureType == 5 and (0.88 + 0.12 * math.sin(renderCache.gestureProgress * math.pi * 2)) or 0
    renderCache.cardWave = math.sin(renderCache.gestureProgress * math.pi * 4)
    renderCache.flip = state.ballTrickBlend
    renderCache.ballMoveBlend = clamp(renderCache.amount / 0.12, 0, 1)
    renderCache.ballJumpProgress = state.ballJumpAge >= 0 and clamp(state.ballJumpAge / state.ballJumpDuration, 0, 1) or 0
    renderCache.ballJumpAir = state.ballJumpAge >= 0 and math.sin(renderCache.ballJumpProgress * math.pi) or 0
    renderCache.ballSitBlend = renderCache.flip * (1 - renderCache.ballMoveBlend) * (1 - renderCache.ballJumpAir)
    -- A soft hop at both ends of the blend: mount and dismount.
    renderCache.ballMountHop = math.sin(renderCache.flip * math.pi) * 2.4
    -- Flop down quickly, then stay sprawled until the timed emote ends.
    renderCache.tumble = state.gestureType == 4 and math.min(1, renderCache.gestureProgress * 4) or 0
    renderCache.sitPose = sitBlend * (1 - burrowBlend)
        * (1 - clamp(renderCache.amount / 0.12, 0, 1)) * (1 - renderCache.airborne)
        * (burrowStage == 0 and not renderCache.isCrouching and state.gestureType == 0
            and state.gestureTimer <= 0 and state.ballTrickBlend <= 0.01 and player:isOnGround() and 1 or 0)
    local showSitStool = sitEnabled and burrowStage == 0 and not renderCache.boxPlaying
        and not renderCache.isCrouching and player:isOnGround()
    SitStool:setVisible(showSitStool)
    -- Keep the stool planted while the seated bunny is lifted slightly.
    SitStool:setPos(0, -renderCache.sitPose * 0.5, 0)
    -- Counter the slight forward pitch applied to the seated avatar root.
    SitStool:setOffsetRot(vec(renderCache.sitPose * 2.5, 0, 0))
    -- Reassert visibility every render frame so it cannot remain hidden after reload.
    updateBunnyEars(renderCache.idleBlend, renderCache.ballSitBlend, renderCache.juggle, renderCache.bow, renderCache.tumble, renderCache.flip, renderCache.gestureProgress, renderCache.sitPose)

    -- Ball Trick stays active until its action-wheel toggle is clicked again.
    -- The avatar eases onto the ball and smoothly returns to the ground when disabled.
    -- Tumble keeps its separate two-roll, extra-bouncy routine.
    renderCache.spinProgress = renderCache.gestureProgress * renderCache.gestureProgress * (3 - 2 * renderCache.gestureProgress)
    jesterBall:setVisible(not renderCache.boxPlaying and renderCache.flip > 0.01)
    if renderCache.flip > 0.01 then
        Root:setScale(1, 1, 1)
        -- The ball follows the player's model origin; only the avatar's
        -- animated root rises above it during the jump.
        renderCache.walkBob = 0
        renderCache.sprintingOnBall = player:isSprinting()
        renderCache.jumpProgress = renderCache.ballJumpProgress
        renderCache.jumpAir = renderCache.ballJumpAir
        renderCache.jumpBounce = renderCache.jumpAir * state.ballJumpPower
        renderCache.jumpFlip = renderCache.jumpProgress * 360

        -- Only a little sprint instability now; regular walking stays steady.
        renderCache.sprintBlend = (renderCache.sprintingOnBall and 1 or 0) * (1 - renderCache.jumpAir)
        renderCache.sprintWobblePitch = math.sin(renderCache.time * 0.72) * 1.5 * renderCache.sprintBlend
        renderCache.sprintWobbleYaw = math.sin(renderCache.time * 0.53 + 0.8) * 0.9 * renderCache.sprintBlend
        renderCache.sprintWobbleRoll = (math.sin(renderCache.time * 0.91) * 2.2
            + math.sin(renderCache.time * 1.27) * 0.9) * renderCache.sprintBlend

        -- Lift the one-block-tall avatar up from the ball, then land back at
        -- the exact standing height. The ball's anchored position is untouched.
        renderCache.postureBlend = math.max(renderCache.ballMoveBlend, renderCache.jumpAir)
        renderCache.standingHeight = math.lerp(12.5, 20, renderCache.postureBlend) * renderCache.flip
        renderCache.rootLift = renderCache.standingHeight + renderCache.walkBob + renderCache.jumpBounce * renderCache.flip + renderCache.ballMountHop
        Root:setOffsetPivot(0, 0, 0)
        Root:setPos(rootBasePos[1], rootBasePos[2] + renderCache.rootLift, rootBasePos[3])
        Root:setOffsetRot(vec(
            (renderCache.sprintWobblePitch + renderCache.jumpFlip) * renderCache.flip,
            renderCache.sprintWobbleYaw * renderCache.flip,
            renderCache.sprintWobbleRoll * renderCache.flip
        ))
        -- Roll backward beneath the player's forward-facing stance.
        -- X rotation rolls the ball backward; yaw aligns that roll axis with
        -- the player's body direction so it stays opposite the way they're facing.
        jesterBall:setRot(state.ballRollAngle, -player:getBodyYaw(delta) + 180, 0)
    elseif renderCache.tumble > 0 then
        Root:setScale(1, 1, 1)
        Root:setOffsetPivot(0, 12, 0)
        renderCache.lift = math.sin(renderCache.gestureProgress * math.pi) * 10
            + math.abs(math.sin(renderCache.gestureProgress * math.pi * 4)) * 2.5
        renderCache.wobble = math.sin(renderCache.gestureProgress * math.pi * 4) * 18
        Root:setPos(rootBasePos[1], rootBasePos[2] + renderCache.lift, rootBasePos[3])
        Root:setOffsetRot(vec(renderCache.spinProgress * 720, renderCache.wobble, renderCache.wobble * 0.55))
    else
        Root:setOffsetPivot(0, 0, 0)
        -- Only the visual avatar dives; the Minecraft hitbox stays unchanged.
        renderCache.walkPhase = math.lerp(gaitPhaseOld, gaitPhase, delta)
        renderCache.walkAmount = math.lerp(gaitAmountOld, gaitAmount, delta)
        renderCache.walkBob = (math.abs(math.sin(renderCache.walkPhase * 2)) ^ 1.35)
            * 0.15 * renderCache.walkAmount * (1 - renderCache.sitPose)
        Root:setPos(
            rootBasePos[1],
            rootBasePos[2] + renderCache.burrowOffset - renderCache.sitPose * 5.5 + renderCache.walkBob,
            rootBasePos[3]
        )
        Root:setOffsetRot(vec(
            renderCache.burrowTilt + math.sin(renderCache.time * 0.16) * 1.2 * burrowBlend - renderCache.sitPose * 2.5,
            math.sin(renderCache.time * 0.12) * 1.1 * burrowBlend + math.sin(renderCache.time * 0.045) * 0.9 * renderCache.sitPose,
            math.sin(renderCache.time * 0.13) * 1.8 * burrowBlend + math.sin(renderCache.time * 0.075) * 2.0 * renderCache.sitPose
        ))
        Root:setScale(1 - renderCache.burrowStretch * 0.25, 1 + renderCache.burrowStretch - renderCache.sitPose * 0.04, 1 - renderCache.burrowStretch * 0.25)
    end

    -- Rotate the pelvis so its child torso AND shoulder/arm anchors move together.
    -- Crouching bends forward at the waist without lowering the model into the floor.
    if renderCache.isCrouching then
        Body:setPos(0, 0, 0)
        Pelvis:setOffsetRot(vec(
            -12 + renderCache.breath * 0.25 - renderCache.eldritchProgress * 6,
            math.sin(renderCache.time * 0.29) * renderCache.eldritchProgress * 3,
            renderCache.idleSway * 0.2 + renderCache.eldritchSnap * 9
        ))
    else
        Body:setPos(0, 0, 0)
        renderCache.ballMomentumLean = -state.ballMomentum * 8 * renderCache.flip
        renderCache.ballSitShift = math.sin(renderCache.time * 0.075) * 1.1 * renderCache.ballSitBlend
        renderCache.idleWeightShift = (math.sin(renderCache.time * 0.028) * 0.85
            + math.sin(renderCache.time * 0.013 + 1.2) * 0.4) * renderCache.idleBlend
        renderCache.idleShoulderSway = math.sin(renderCache.time * 0.021 + 0.8) * 0.65 * renderCache.idleBlend
        Pelvis:setOffsetRot(vec(
            renderCache.breath + renderCache.landingPulse * 7 - renderCache.bow * 68 + renderCache.ballMomentumLean + renderCache.idleWeightShift - renderCache.sitPose * 6
                + math.sin(renderCache.gaitPhase * 2) * 0.35 * renderCache.amount
                + renderCache.eldritchProgress * 6 + math.sin(renderCache.time * 0.17) * renderCache.eldritchProgress * 2.5,
            math.sin(renderCache.gaitPhase) * 0.25 * renderCache.amount
                + math.sin(renderCache.time * 0.29) * renderCache.eldritchProgress * 3,
            renderCache.idleSway + renderCache.juggle * math.sin(renderCache.time * 0.42) * 2 + renderCache.ballSitShift + renderCache.idleShoulderSway
                + math.sin(renderCache.gaitPhase) * 0.35 * renderCache.amount
                + math.sin(renderCache.time * 0.21) * renderCache.eldritchProgress * 5
                + renderCache.eldritchSnap * 9
        ))
    end

    -- Restore the original higher, hand-to-hand throw pattern.
    -- The second trio follows the same cascade in reverse order and direction.
    renderCache.jugglingNow = renderCache.juggle > 0.01
    for _, item in ipairs({juggleCubeA, juggleCubeB, juggleCubeC, juggleCubeD, juggleCubeE, juggleCubeF}) do
        item:setVisible(renderCache.jugglingNow)
    end
    local function tossBall(item, offset, direction, arcHeight)
        renderCache.phase = (renderCache.time * 0.045 + offset) % 1
        renderCache.x = direction > 0 and (-5 + renderCache.phase * 10) or (5 - renderCache.phase * 10)
        renderCache.y = 1.5 + math.sin(renderCache.phase * math.pi) * arcHeight
        item:setPos(renderCache.x, renderCache.y, -8)
    end
    -- Main throws: left hand to right hand, with the higher arc.
    tossBall(juggleCubeA, 0, 1, 8)
    tossBall(juggleCubeB, 1 / 3, 1, 8)
    tossBall(juggleCubeC, 2 / 3, 1, 8)
    -- Return throws: each returning cube matches its outgoing partner:
    -- red returns red, yellow returns yellow, and blue returns blue.
    tossBall(juggleCubeD, 0, -1, 4)
    tossBall(juggleCubeE, 2 / 3, -1, 4)
    tossBall(juggleCubeF, 1 / 3, -1, 4)

    -- Keep the card trick's temporary animation variables in their own scope.
    -- This prevents the large RENDER callback from exceeding Lua's 200-local limit.
    do
    -- Full hare-jester routine: produce the cards one at a time, orbit them,
    -- turn every back toward the audience for the switcheroo, then reveal a
    -- deliberately scrambled order in a wide, readable fan.
    renderCache.cardProgress = state.gestureType == 5 and clamp(renderCache.gestureProgress, 0, 1) or 0
    local function smooth01(t)
        t = clamp(t, 0, 1)
        return t * t * (3 - 2 * t)
    end

    -- A few quiet music-box cues punctuate the three productions and the swap.
    if state.gestureType == 5 then
        renderCache.cue = 0
        if renderCache.cardProgress >= 0.02 then renderCache.cue = 1 end
        if renderCache.cardProgress >= 0.12 then renderCache.cue = 2 end
        if renderCache.cardProgress >= 0.22 then renderCache.cue = 3 end
        if renderCache.cardProgress >= 0.46 then renderCache.cue = 4 end
        if renderCache.cardProgress >= 0.70 then renderCache.cue = 5 end
        if renderCache.cardProgress >= 0.84 then renderCache.cue = 6 end
        if renderCache.cue ~= state.lastCardSoundCue then
            renderCache.pitches = {[1] = 1.22, [2] = 1.48, [3] = 1.70, [4] = 0.78, [5] = 1.92, [6] = 1.28}
            renderCache.sound = renderCache.cue == 4 and "block.note_block.chime" or "block.note_block.pling"
            if renderCache.cue > 0 then
                sounds:playSound(renderCache.sound, player:getPos() + vec(0, 1.2, 0), 0.48, renderCache.pitches[renderCache.cue], false)
            end
            state.lastCardSoundCue = renderCache.cue
        end
    else
        state.lastCardSoundCue = -1
    end

    -- The cards turn face-down BEFORE they stack. The backs stay toward
    -- the audience during the secret switch, then the faces turn back up.
    renderCache.flipDown = smooth01((renderCache.cardProgress - 0.28) / 0.14)
    renderCache.flipUp = smooth01((renderCache.cardProgress - 0.84) / 0.10)
    renderCache.flipAngle = 180 * renderCache.flipDown * (1 - renderCache.flipUp)
    renderCache.stackT = smooth01((renderCache.cardProgress - 0.42) / 0.13)
    renderCache.spreadT = smooth01((renderCache.cardProgress - 0.70) / 0.14)

    for i, card in ipairs(trickCards) do
        if state.gestureType ~= 5 and state.gestureType ~= 10 and floatingCardsEnabled then
            renderFloatingCard(card, i)
        else
            renderCache.side = i - 2
            renderCache.spawnStart = (i - 1) * 0.08
            renderCache.spawnT = smooth01((renderCache.cardProgress - renderCache.spawnStart) / 0.13)
            renderCache.handX,renderCache.handY = 5.0, 14.0
            renderCache.openingX = renderCache.side * 11.0
            renderCache.openingY = 40.5 + (i == 2 and 0.45 or 0)
            renderCache.spawnX = math.lerp(renderCache.handX, renderCache.openingX, renderCache.spawnT)
            renderCache.spawnY = math.lerp(renderCache.handY, renderCache.openingY, renderCache.spawnT)
                + math.sin(renderCache.spawnT * math.pi) * 1.0

            renderCache.destinationSlot = state.cardFinalSlots[i]
            renderCache.destinationX = (renderCache.destinationSlot - 2) * 11.0
            renderCache.destinationY = 40.5 + (renderCache.destinationSlot == 2 and 0.45 or 0)

            renderCache.baseX = math.lerp(renderCache.spawnX, 0, renderCache.stackT)
            renderCache.baseY = math.lerp(renderCache.spawnY, 40.5, renderCache.stackT)
            if renderCache.cardProgress >= 0.70 then
                renderCache.baseX = math.lerp(0, renderCache.destinationX, renderCache.spreadT)
                renderCache.baseY = math.lerp(40.5, renderCache.destinationY, renderCache.spreadT)
            end

            renderCache.stackAmount = renderCache.stackT * (1 - renderCache.spreadT)
            renderCache.layerDepth = (i - 2) * 0.035 * renderCache.stackAmount
            renderCache.roll = (renderCache.side * 10) * (1 - renderCache.stackT) + renderCache.side * 5 * renderCache.spreadT
            renderCache.scale = 0.30 * renderCache.spawnT
            if renderCache.cardProgress >= 0.30 then renderCache.scale = 0.30 end

            if renderCache.cardProgress >= 0.55 and renderCache.cardProgress <= 0.70 then
                renderCache.baseX = 0
                renderCache.baseY = 40.5
            end
            if renderCache.cardProgress >= 0.84 then
                renderCache.baseX = renderCache.destinationX
                renderCache.baseY = renderCache.destinationY + math.sin(renderCache.time * 0.08 + i) * 0.035
            end

            renderCache.returnStart = 0.92 + (i - 1) * 0.02
            renderCache.individualReturn = smooth01((renderCache.cardProgress - renderCache.returnStart) / 0.07)
            renderCache.finalX = renderCache.baseX
            renderCache.finalY = renderCache.baseY
            if renderCache.cardProgress >= 0.92 then
                renderCache.finalX = math.lerp(renderCache.destinationX, renderCache.handX, renderCache.individualReturn)
                renderCache.finalY = math.lerp(renderCache.destinationY, renderCache.handY, renderCache.individualReturn)
                    + math.sin(renderCache.individualReturn * math.pi) * 1.0
                renderCache.scale = 0.30 * (1 - renderCache.individualReturn)
                renderCache.roll = renderCache.roll + renderCache.individualReturn * renderCache.side * 30
            end

            renderCache.halfWidth = 8 * renderCache.scale
            renderCache.halfHeight = 12 * renderCache.scale
            renderCache.rollRad = math.rad(renderCache.roll)
            renderCache.anchorX = renderCache.finalX + renderCache.halfWidth * math.cos(renderCache.rollRad) - renderCache.halfHeight * math.sin(renderCache.rollRad)
            renderCache.anchorY = renderCache.finalY + renderCache.halfWidth * math.sin(renderCache.rollRad) + renderCache.halfHeight * math.cos(renderCache.rollRad)
            renderCache.visible = state.gestureType == 5 and renderCache.scale > 0.006
            renderCache.frontFacing = renderCache.flipAngle < 90
            renderCache.backFacing = not renderCache.frontFacing
            renderCache.flipY = renderCache.flipAngle

            card.front:setUVPixels((state.cardFaceOrder[i] - 1) * 16, 0)
            card.front:setVisible(renderCache.visible and renderCache.frontFacing)
            card.front:setPos(renderCache.anchorX, renderCache.anchorY, -7.25 + renderCache.layerDepth)
            card.front:setRot(0, renderCache.flipY, renderCache.roll)
            card.front:setScale(renderCache.scale, renderCache.scale, 1)

            card.back:setVisible(renderCache.visible and renderCache.backFacing)
            card.back:setPos(renderCache.anchorX, renderCache.anchorY + 0.015, -7.30 + renderCache.layerDepth)
            card.back:setRot(0, renderCache.flipY + 180, renderCache.roll)
            card.back:setScale(renderCache.scale, renderCache.scale, 1)
        end
    end

    -- Stage magic: a shimmer as the cards turn down, a bright burst for
    -- the hidden switch, and a second flourish as the winning card is shown.
    renderCache.turnSpark = smooth01((renderCache.cardProgress - 0.30) / 0.035)
        * (1 - smooth01((renderCache.cardProgress - 0.46) / 0.05))
    renderCache.swapSpark = smooth01((renderCache.cardProgress - 0.48) / 0.035)
        * (1 - smooth01((renderCache.cardProgress - 0.68) / 0.05))
    renderCache.revealSpark = smooth01((renderCache.cardProgress - 0.84) / 0.035)
        * (1 - smooth01((renderCache.cardProgress - 0.98) / 0.04))
    renderCache.floatingGlint = floatingCardsEnabled and state.gestureType ~= 5 and state.gestureType ~= 10 and 0.48 or 0
    renderCache.sparkleWindow = math.max(renderCache.turnSpark, renderCache.swapSpark, renderCache.revealSpark, renderCache.floatingGlint)
    for i, glint in ipairs(cardGlints) do
        renderCache.phase = renderCache.time * 0.17 + i * (math.pi * 2 / #cardGlints)
        renderCache.pulse = 0.55 + 0.45 * math.sin(renderCache.time * 0.43 + i * 1.9)
        renderCache.radius = 8.6 + math.sin(renderCache.phase * 1.7) * 1.4
        renderCache.gx = math.cos(renderCache.phase) * renderCache.radius
        renderCache.gy = 40.5 + math.sin(renderCache.phase) * 3.8
        renderCache.size = (0.045 + renderCache.pulse * 0.085) * renderCache.sparkleWindow
        glint:setVisible((state.gestureType == 5 or floatingCardsEnabled) and renderCache.size > 0.004)
        glint:setPos(renderCache.gx + 4 * renderCache.size, renderCache.gy + 4 * renderCache.size, -7.65)
        glint:setRot(0, 0, renderCache.time * (i % 2 == 0 and 3.2 or -3.2))
        glint:setScale(renderCache.size, renderCache.size, 1)
    end

    end -- card trick local scope

    -- Tail wag follows the walk cycle, with a slower idle swish.
    renderCache.tailWalk = math.sin(renderCache.gaitPhase * 0.5) * renderCache.amount * 12
    renderCache.tailIdle = math.sin(renderCache.time * 0.12) * (1 - renderCache.amount) * 7
    renderCache.tailFlick = math.sin(renderCache.time * 0.11) * (1 - renderCache.amount) * 4
    renderCache.ballTailSway = math.sin(renderCache.time * 0.09) * 5 * renderCache.ballSitBlend
    renderCache.ballTailFlick = math.sin(renderCache.time * 0.18 + 0.7) * 3 * renderCache.ballSitBlend
    Tail:setOffsetRot(vec(state.tailPitch + renderCache.tailWalk + renderCache.landingPulse * 9 + renderCache.sitPose * 1.5,
        state.tailYaw + renderCache.tailIdle + renderCache.ballTailSway, state.tailYaw * 0.45 + renderCache.tailFlick + renderCache.ballTailFlick))

    -- A slightly quicker, more deliberate stride to stop the feet looking like
    -- they are gliding. The feet pivot at the ankle; each sole stays parented
    -- to its foot and moves with it as one paw.
    renderCache.crouchScale = 1
    -- Arm shoulder anchors handle the vanilla crouch pose; no extra crouch
    -- rotation is applied here.
    renderCache.phase = renderCache.gaitPhase
    renderCache.amount = math.lerp(gaitAmountOld, gaitAmount, delta)
    renderCache.side = math.lerp(gaitSideOld, gaitSide, delta)
    renderCache.airborne = math.lerp(jumpBlendOld, jumpBlend, delta)
    renderCache.airMotion = math.lerp(airPhaseOld, airPhase, delta)

    renderCache.leftStep = math.sin(renderCache.phase)
    renderCache.rightStep = math.sin(renderCache.phase + math.pi)
    renderCache.airStep = math.sin(renderCache.airMotion)
    -- Ease between walk and run instead of snapping the stride when sprint toggles.
    renderCache.runBlend = math.lerp(renderCache.runBlend or 0, player:isSprinting() and 1 or 0, 0.16)
    renderCache.strideScale = math.lerp(18, 24, renderCache.runBlend)
    -- Use Minecraft's animated limb rotations as the gait source.
    -- The avatar is hidden, but vanilla model transforms still track the exact
    -- walk/run cadence, including speed changes and sprinting.
    renderCache.nativeLeftLegRot = vanilla_model.LEFT_LEG:getOriginRot()
    renderCache.nativeRightLegRot = vanilla_model.RIGHT_LEG:getOriginRot()
    renderCache.nativeLeftArmRot = vanilla_model.LEFT_ARM:getOriginRot()
    renderCache.nativeRightArmRot = vanilla_model.RIGHT_ARM:getOriginRot()
    renderCache.nativeGaitStrength = math.abs(renderCache.nativeLeftLegRot.x)
        + math.abs(renderCache.nativeRightLegRot.x)
    renderCache.useNativeGait = false
    renderCache.ballWalk = 0.85 * renderCache.flip * renderCache.ballMoveBlend * (1 - renderCache.ballJumpAir)
    renderCache.seatedFootSwing = math.sin(renderCache.time * 0.13) * 3.5 * renderCache.ballSitBlend
    -- Smooth, rounded stride: the legs ease through the back swing and lift
    -- more decisively on the forward half, with a shorter, quicker run cycle.
    renderCache.stepLiftL = math.max(0, math.cos(renderCache.phase)) ^ 1.15
    renderCache.stepLiftR = math.max(0, -math.cos(renderCache.phase)) ^ 1.15
    renderCache.proceduralLeftSwing = renderCache.leftStep * renderCache.strideScale * renderCache.amount
    renderCache.proceduralRightSwing = renderCache.rightStep * renderCache.strideScale * renderCache.amount
    renderCache.nativeLeftSwing = renderCache.proceduralLeftSwing
    renderCache.nativeRightSwing = renderCache.proceduralRightSwing
    renderCache.leftSwing = (renderCache.nativeLeftSwing + renderCache.airStep * 13 * renderCache.airborne
        + math.sin(renderCache.time * 0.55) * 34 * renderCache.ballWalk) * renderCache.crouchScale
    renderCache.rightSwing = (renderCache.nativeRightSwing - renderCache.airStep * 13 * renderCache.airborne
        + math.sin(renderCache.time * 0.55 + math.pi) * 34 * renderCache.ballWalk) * renderCache.crouchScale
    renderCache.verticalSpeed = math.lerp(verticalSpeedSmoothOld, verticalSpeedSmooth, delta)
    renderCache.airBend = renderCache.airborne * clamp(-renderCache.verticalSpeed * 8, -5, 6)
    renderCache.tuck = renderCache.airborne * (2.8 + math.sin(renderCache.airMotion + 0.5) * 0.6)
    renderCache.airArmLift = renderCache.airborne * (4.5 + math.sin(renderCache.airMotion) * 0.6)

    LeftLeg:setOffsetRot(vec(renderCache.leftSwing + renderCache.airBend + renderCache.tuck * 0.45, 0, 0))
    RightLeg:setOffsetRot(vec(renderCache.rightSwing + renderCache.airBend + renderCache.tuck * 0.45, 0, 0))

    -- Arms use one shared animation layer for walking, attacks, swimming, and emotes.
    -- Figura exposes the active swing arm and swing timer through the Player API.
    renderCache.attacking = player:isSwingingArm()
    renderCache.attackPulse = 0
    renderCache.attackRoll = 0
    renderCache.attackYaw = 0
    renderCache.attackLeft = false
    if renderCache.attacking then
        renderCache.duration = math.max(player:getSwingDuration(), 1)
        renderCache.swingProgress = clamp(player:getSwingTime() / renderCache.duration, 0, 1)
        -- A soft, rounded swing arc. Positive X brings the arm forward on this rig.
        renderCache.attackPulse = math.sin(renderCache.swingProgress * math.pi)
        renderCache.attackRoll = math.sin(renderCache.swingProgress * math.pi * 2) * 8 * renderCache.attackPulse
        renderCache.attackYaw = math.sin(renderCache.swingProgress * math.pi * 2) * 5 * renderCache.attackPulse
        renderCache.swingArm = player:getSwingArm()
        renderCache.mainIsLeft = player:isLeftHanded()
        renderCache.attackLeft = (renderCache.swingArm == "MAIN_HAND" and renderCache.mainIsLeft)
            or (renderCache.swingArm == "OFF_HAND" and not renderCache.mainIsLeft)
    end

    renderCache.swimming = player:isVisuallySwimming() or player:getPose() == "SPIN_ATTACK"
    renderCache.swimLeft = 0
    renderCache.swimRight = 0
    if renderCache.swimming then
        renderCache.swimPhase = renderCache.time * 0.28
        renderCache.swimLeft = math.sin(renderCache.swimPhase) * 38
        renderCache.swimRight = math.sin(renderCache.swimPhase + math.pi) * 38
    end

    renderCache.armMotion = 1
    renderCache.armSwing = math.lerp(9, 12, renderCache.runBlend) * renderCache.amount * renderCache.crouchScale * renderCache.armMotion
    renderCache.armRoll = math.lerp(2, 3, renderCache.runBlend) * renderCache.amount * renderCache.crouchScale * renderCache.armMotion
    renderCache.armSway = math.sin(renderCache.phase * 0.5) * 1.2 * renderCache.armMotion
    renderCache.armLift = renderCache.airArmLift * 0.55 * renderCache.armMotion
    -- The active arm swings forward; the other arm gives a small counter-motion.
    renderCache.leftAttack = renderCache.attacking and (renderCache.attackLeft and 70 * renderCache.attackPulse or -9 * renderCache.attackPulse) or 0
    renderCache.rightAttack = renderCache.attacking and (not renderCache.attackLeft and 70 * renderCache.attackPulse or -9 * renderCache.attackPulse) or 0
    renderCache.leftAttackRoll = renderCache.attacking and (renderCache.attackLeft and renderCache.attackRoll or -renderCache.attackRoll * 0.35) or 0
    renderCache.rightAttackRoll = renderCache.attacking and (not renderCache.attackLeft and renderCache.attackRoll or -renderCache.attackRoll * 0.35) or 0
    renderCache.leftAttackYaw = renderCache.attacking and (renderCache.attackLeft and renderCache.attackYaw or -renderCache.attackYaw * 0.35) or 0
    renderCache.rightAttackYaw = renderCache.attacking and (not renderCache.attackLeft and renderCache.attackYaw or -renderCache.attackYaw * 0.35) or 0

    renderCache.leftArmX = (renderCache.useNativeGait and not renderCache.attacking
        and renderCache.nativeLeftArmRot.x * 0.84 or -renderCache.rightStep * renderCache.armSwing)
        - renderCache.armLift + renderCache.leftAttack + renderCache.swimLeft
        + renderCache.juggle * (44 + math.sin(renderCache.time * 0.42) * 5) - renderCache.tumble * 12
        + renderCache.flip * (18 + math.sin(renderCache.gestureProgress * math.pi * 4) * 12)
        + renderCache.cardTrick * (24 + renderCache.cardWave * 8)
    renderCache.leftArmY = (renderCache.useNativeGait and not renderCache.attacking
        and renderCache.nativeLeftArmRot.y * 0.84 or renderCache.armSway)
        + renderCache.leftAttackYaw + renderCache.cardTrick * (6 + renderCache.cardWave * 4)
    renderCache.leftArmZ = (renderCache.useNativeGait and not renderCache.attacking
        and renderCache.nativeLeftArmRot.z * 0.84 or renderCache.leftStep * renderCache.armRoll)
        + renderCache.leftAttackRoll - renderCache.tumble * 72 - renderCache.flip * 48
        - renderCache.cardTrick * (22 - renderCache.cardWave * 5)
    -- Raise the shield slightly forward and inward; blend back to normal movement
    -- when it leaves the offhand. Existing emotes still take priority.
    renderCache.leftShieldPose = state.leftShieldBlend * (1 - renderCache.juggle) * (1 - renderCache.tumble) * (1 - renderCache.flip)
    renderCache.leftArmX = math.lerp(renderCache.leftArmX, 42, renderCache.leftShieldPose)
    renderCache.leftArmY = math.lerp(renderCache.leftArmY, -5, renderCache.leftShieldPose)
    renderCache.leftArmZ = math.lerp(renderCache.leftArmZ, -9, renderCache.leftShieldPose)
    renderCache.leftArmX = math.lerp(renderCache.leftArmX, 5, renderCache.ballSitBlend)
    renderCache.leftArmZ = math.lerp(renderCache.leftArmZ, -14, renderCache.ballSitBlend)
    renderCache.idleArmDrift = math.sin(renderCache.time * 0.034) * 1.5 * renderCache.idleBlend
    renderCache.idleArmRelax = math.sin(renderCache.time * 0.023 + 1.1) * 0.9 * renderCache.idleBlend
    renderCache.leftArmX = renderCache.leftArmX + renderCache.idleArmDrift * (1 - state.leftShieldBlend)
    renderCache.leftArmY = renderCache.leftArmY + renderCache.idleArmRelax * (1 - state.leftShieldBlend)
    renderCache.leftArmZ = renderCache.leftArmZ + renderCache.idleArmRelax * 0.7 * (1 - state.leftShieldBlend)
    renderCache.leftArmX = blendNumeric(renderCache.leftArmX, 16, renderCache.sitPose)
    renderCache.leftArmZ = blendNumeric(renderCache.leftArmZ, -2, renderCache.sitPose)
    LeftArm:setOffsetRot(vec(renderCache.leftArmX, renderCache.leftArmY, renderCache.leftArmZ))
    renderCache.leftElbowFlex = clamp(3 + math.max(0, renderCache.leftArmX) * 0.22
        + renderCache.runBlend * 4 + renderCache.juggle * 5 + renderCache.cardTrick * 3
        + math.sin(renderCache.time * 0.041 + 0.4) * 1.6 * renderCache.idleBlend, 0, 44)
    LeftElbow:setOffsetRot(vec(renderCache.leftElbowFlex, 0,
        math.sin(renderCache.time * 0.033 + 0.7) * 1.2 * renderCache.idleBlend))
    renderCache.rightArmX = (renderCache.useNativeGait and not renderCache.attacking
        and renderCache.nativeRightArmRot.x * 0.84 or -renderCache.leftStep * renderCache.armSwing)
        - renderCache.armLift + renderCache.rightAttack + renderCache.swimRight
        + renderCache.juggle * (44 + math.sin(renderCache.time * 0.42 + 1.2) * 5) - renderCache.tumble * 12
        + renderCache.flip * (18 + math.sin(renderCache.gestureProgress * math.pi * 4 + 1.1) * 12)
        + renderCache.cardTrick * (24 - renderCache.cardWave * 6)
    renderCache.rightArmY = (renderCache.useNativeGait and not renderCache.attacking
        and renderCache.nativeRightArmRot.y * 0.84 or -renderCache.armSway)
        + renderCache.rightAttackYaw - renderCache.cardTrick * (6 + renderCache.cardWave * 4)
    renderCache.rightArmZ = (renderCache.useNativeGait and not renderCache.attacking
        and renderCache.nativeRightArmRot.z * 0.84 or -renderCache.rightStep * renderCache.armRoll)
        + renderCache.rightAttackRoll + renderCache.tumble * 72 + renderCache.flip * 48
        + renderCache.cardTrick * (22 + renderCache.cardWave * 5)
    renderCache.rightShieldPose = state.rightShieldBlend * (1 - renderCache.juggle) * (1 - renderCache.tumble) * (1 - renderCache.flip)
    renderCache.rightArmX = math.lerp(renderCache.rightArmX, 42, renderCache.rightShieldPose)
    renderCache.rightArmY = math.lerp(renderCache.rightArmY, 5, renderCache.rightShieldPose)
    renderCache.rightArmZ = math.lerp(renderCache.rightArmZ, 9, renderCache.rightShieldPose)
    renderCache.rightArmX = math.lerp(renderCache.rightArmX, 5, renderCache.ballSitBlend)
    renderCache.rightArmZ = math.lerp(renderCache.rightArmZ, 14, renderCache.ballSitBlend)
    renderCache.rightArmX = renderCache.rightArmX - renderCache.idleArmDrift * 0.8 * (1 - state.rightShieldBlend)
    renderCache.rightArmY = renderCache.rightArmY - renderCache.idleArmRelax * 0.55 * (1 - state.rightShieldBlend)
    renderCache.rightArmZ = renderCache.rightArmZ - renderCache.idleArmRelax * 0.65 * (1 - state.rightShieldBlend)
    renderCache.rightArmX = blendNumeric(renderCache.rightArmX, 16, renderCache.sitPose)
    renderCache.rightArmZ = blendNumeric(renderCache.rightArmZ, 2, renderCache.sitPose)
    RightArm:setOffsetRot(vec(renderCache.rightArmX, renderCache.rightArmY, renderCache.rightArmZ))
    renderCache.rightElbowFlex = clamp(3 + math.max(0, renderCache.rightArmX) * 0.22
        + renderCache.runBlend * 4 + renderCache.juggle * 5 + renderCache.cardTrick * 3
        + math.sin(renderCache.time * 0.041 + 1.8) * 1.6 * renderCache.idleBlend, 0, 44)
    RightElbow:setOffsetRot(vec(renderCache.rightElbowFlex, 0,
        math.sin(renderCache.time * 0.033 + 2.1) * 1.2 * renderCache.idleBlend))
    renderCache.leftWristIdle = math.sin(renderCache.time * 0.038 + 0.8) * 2.0 * renderCache.idleBlend
    renderCache.rightWristIdle = math.sin(renderCache.time * 0.038 + 2.0) * 2.0 * renderCache.idleBlend
    renderCache.leftWristWalk = math.sin(renderCache.phase + 0.35) * 1.4 * renderCache.amount
    renderCache.rightWristWalk = math.sin(renderCache.phase + math.pi + 0.35) * 1.4 * renderCache.amount
    LeftHand:setOffsetRot(vec(renderCache.cardTrick * (16 + renderCache.cardWave * 7) + renderCache.leftWristIdle + renderCache.leftWristWalk, renderCache.juggle * 90, -renderCache.cardTrick * 10 + renderCache.leftWristIdle * 0.45 + renderCache.leftWristWalk * 0.45))
    RightHand:setOffsetRot(vec(renderCache.cardTrick * (16 - renderCache.cardWave * 7) + renderCache.rightWristIdle + renderCache.rightWristWalk, renderCache.juggle * -90, renderCache.cardTrick * 10 - renderCache.rightWristIdle * 0.45 - renderCache.rightWristWalk * 0.45))

    -- The flop spreads arms and legs like a face-down snow angel.
    -- Arms stay tucked with the bow and spread wide for the face-down flop.
    -- Legs also fan outward while the root lies over.
    LeftLeg:setPos(vec(0, renderCache.sitPose * 0.6, 0))
    RightLeg:setPos(vec(0, renderCache.sitPose * 0.6, 0))
    LeftLeg:setOffsetRot(vec(
        blendNumeric(renderCache.leftSwing + renderCache.airBend + renderCache.tuck * 0.45 + renderCache.tumble * 22 + renderCache.ballSitBlend * 68 + renderCache.seatedFootSwing, 75, renderCache.sitPose),
        0,
        -renderCache.tumble * 22 - renderCache.ballSitBlend * 5 - renderCache.sitPose * 1.5
    ))
    RightLeg:setOffsetRot(vec(
        blendNumeric(renderCache.rightSwing + renderCache.airBend + renderCache.tuck * 0.45 + renderCache.tumble * 22 + renderCache.ballSitBlend * 68 - renderCache.seatedFootSwing, 75, renderCache.sitPose),
        0,
        renderCache.tumble * 22 + renderCache.ballSitBlend * 5 + renderCache.sitPose * 1.5
    ))
    -- The new knee pivots flex only when the leg lifts; at idle they hold a
    -- tiny, uneven bend so the legs look relaxed rather than locked straight.
    renderCache.idleKneeFlex = (2.2 + math.sin(renderCache.time * 0.061 + 0.6) * 1.35) * renderCache.idleBlend
    -- Counter-rotate the segmented lower leg against the thigh swing, like the
    -- vanilla MC gait: the knee folds on lift, then opens as the paw plants.
    renderCache.leftKneeFlex = renderCache.idleKneeFlex
        + renderCache.stepLiftL * math.lerp(6, 9, renderCache.runBlend) * renderCache.amount
        + (renderCache.useNativeGait and math.max(0, -renderCache.nativeLeftSwing) * 0.035
            or math.max(0, -renderCache.leftStep) * 5 * renderCache.amount)
        + renderCache.tuck * 0.72 + renderCache.sitPose * 13
        + renderCache.ballSitBlend * 10 + renderCache.tumble * 6
    renderCache.rightKneeFlex = (2.2 + math.sin(renderCache.time * 0.061 + 1.8) * 1.35) * renderCache.idleBlend
        + renderCache.stepLiftR * math.lerp(6, 9, renderCache.runBlend) * renderCache.amount
        + (renderCache.useNativeGait and math.max(0, -renderCache.nativeRightSwing) * 0.035
            or math.max(0, -renderCache.rightStep) * 5 * renderCache.amount)
        + renderCache.tuck * 0.72 + renderCache.sitPose * 13
        + renderCache.ballSitBlend * 10 + renderCache.tumble * 6
    LeftKnee:setOffsetRot(vec(renderCache.leftKneeFlex, 0,
        math.sin(renderCache.time * 0.034 + 0.2) * 0.8 * renderCache.idleBlend))
    RightKnee:setOffsetRot(vec(renderCache.rightKneeFlex, 0,
        math.sin(renderCache.time * 0.034 + 1.4) * 0.8 * renderCache.idleBlend))

    -- The ankle/foot group rotates together, including the soft paw sole.
    -- A small lift on the forward half gives each step a visible pick-up
    -- and plant instead of a continuous skating motion.
    renderCache.leftToe = -renderCache.stepLiftL * math.lerp(2.5, 4, renderCache.runBlend)
        - math.max(0, renderCache.leftSwing) * 0.28 + math.max(0, -renderCache.leftSwing) * 0.12 - renderCache.tuck
    renderCache.rightToe = -renderCache.stepLiftR * math.lerp(2.5, 4, renderCache.runBlend)
        - math.max(0, renderCache.rightSwing) * 0.28 + math.max(0, -renderCache.rightSwing) * 0.12 - renderCache.tuck
    renderCache.idleFootFidget = math.sin(renderCache.time * 0.041) * 1.15 * renderCache.idleBlend
    renderCache.leftToe = renderCache.leftToe + renderCache.idleFootFidget + renderCache.tapPulse * 2.6 - renderCache.sitPose * 8
    renderCache.leftToe = blendNumeric(renderCache.leftToe, 0, renderCache.sitPose)
    renderCache.rightToe = renderCache.rightToe - renderCache.idleFootFidget * 0.75 - renderCache.tapPulse * 2.6 - renderCache.sitPose * 8
    renderCache.rightToe = blendNumeric(renderCache.rightToe, 0, renderCache.sitPose)
    renderCache.footRoll = clamp(renderCache.side * 4 * renderCache.amount, -4, 4) * (1 - renderCache.sitPose)

    LeftFoot:setOffsetRot(vec(renderCache.leftToe, 0, renderCache.footRoll))
    RightFoot:setOffsetRot(vec(renderCache.rightToe, 0, -renderCache.footRoll))

    if renderCache.boxPlaying then
        -- Sudden reveal, then a slow crawl out of the box.
        -- Legs are siblings of Body in this rig, not its children. Keep their
        -- hip anchors on the same moving track so the body never pulls away.
        Body:setPos(0, renderCache.boxLift, -renderCache.boxForward)
        Pelvis:setOffsetRot(vec(
            52 * renderCache.boxTuck - 34 * renderCache.boxRise + 18 * renderCache.boxExit
                + 14 * renderCache.boxPeek - 38 * renderCache.boxScare,
            math.sin(renderCache.time * 0.08) * 8 * renderCache.boxPeek,
            13 * renderCache.boxTuck + math.sin(renderCache.time * 0.08) * 7 * renderCache.boxUncoil
        ))
        Head:setOffsetRot(vec(
            -28 * renderCache.boxTuck + 18 * renderCache.boxPeek - 10 * renderCache.boxExit
                - 16 * renderCache.boxUncoil + 42 * renderCache.boxScare,
            math.sin(renderCache.time * 0.11) * 12 * renderCache.boxUncoil,
            math.sin(renderCache.time * 0.15) * 9 * renderCache.boxUncoil
        ))
        LeftArm:setOffsetRot(vec(
            22 * renderCache.boxTuck + 92 * renderCache.boxReachL - 24 * renderCache.boxRise
                + 12 * renderCache.boxExit + 88 * renderCache.boxScare,
            -12 * renderCache.boxReachL,
            -20 * renderCache.boxReachL + 20 * renderCache.boxReachR - 28 * renderCache.boxUncoil
                - 24 * renderCache.boxScare
        ))
        RightArm:setOffsetRot(vec(
            22 * renderCache.boxTuck + 92 * renderCache.boxReachR - 24 * renderCache.boxRise
                + 12 * renderCache.boxExit + 88 * renderCache.boxScare,
            12 * renderCache.boxReachR,
            20 * renderCache.boxReachL + 20 * renderCache.boxReachR + 28 * renderCache.boxUncoil
                + 24 * renderCache.boxScare
        ))
        LeftElbow:setOffsetRot(vec(16 + 42 * renderCache.boxReachL + 24 * renderCache.boxScare, 0, -8 * renderCache.boxReachL))
        RightElbow:setOffsetRot(vec(16 + 42 * renderCache.boxReachR + 24 * renderCache.boxScare, 0, 8 * renderCache.boxReachR))
        LeftHand:setOffsetRot(vec(24 * renderCache.boxReachL + 34 * renderCache.boxScare, 0,
            -18 * renderCache.boxUncoil + 28 * renderCache.boxExit))
        RightHand:setOffsetRot(vec(24 * renderCache.boxReachR + 34 * renderCache.boxScare, 0,
            18 * renderCache.boxUncoil - 28 * renderCache.boxExit))
        LeftLeg:setPos(vec(0, renderCache.boxLift, -renderCache.boxForward))
        RightLeg:setPos(vec(0, renderCache.boxLift, -renderCache.boxForward))
        renderCache.boxKick = renderCache.boxLegs * (1 - renderCache.boxExit) * math.sin(renderCache.time * 0.39) * 22
        LeftLeg:setOffsetRot(vec(30 * renderCache.boxTuck + renderCache.boxKick
            + 12 * renderCache.boxLegs + 10 * renderCache.boxExit, 0,
            -12 * renderCache.boxTuck - 8 * renderCache.boxExit))
        RightLeg:setOffsetRot(vec(30 * renderCache.boxTuck - renderCache.boxKick
            + 12 * renderCache.boxLegs + 10 * renderCache.boxExit, 0,
            12 * renderCache.boxTuck + 8 * renderCache.boxExit))
        LeftKnee:setOffsetRot(vec(18 + renderCache.boxLegs * 18 + renderCache.boxKick * 0.2, 0, -6 * renderCache.boxExit))
        RightKnee:setOffsetRot(vec(18 + renderCache.boxLegs * 18 - renderCache.boxKick * 0.2, 0, 6 * renderCache.boxExit))
        LeftFoot:setOffsetRot(vec(-12 * renderCache.boxTuck + renderCache.boxKick * 0.25, 0, -5 * renderCache.boxExit))
        RightFoot:setOffsetRot(vec(-12 * renderCache.boxTuck - renderCache.boxKick * 0.25, 0, 5 * renderCache.boxExit))
    else
        Head:setOffsetRot(vec(
            renderCache.headLookPitch + renderCache.idleHeadPitch + renderCache.eldritchJitter
                - renderCache.eldritchProgress * 4 - renderCache.eldritchSnap * 7,
            renderCache.headLookYaw + math.sin(renderCache.time * 0.13) * renderCache.eldritchProgress * 6
                + math.sin(renderCache.time * 0.031) * renderCache.eldritchSnap * 17,
            renderCache.headLookRoll + renderCache.idleHeadRoll
                + math.sin(renderCache.time * 0.19) * renderCache.eldritchProgress * 5
                + math.sin(renderCache.time * 0.041 + 1.2) * renderCache.eldritchSnap * 24
        ))
    end
end)

-- Keep the world-parented ball at the player's model origin, not the
-- animated Morrowbells root. partToWorldMatrix returns world coordinates in
-- blocks, so convert to ModelPart units before placing the World-parented part.
events.POST_RENDER:register(function(delta)
    if state.ballTrickBlend > 0.01 then
        local modelWorld = models.model:partToWorldMatrix()
        -- The sphere mesh begins at its bottom edge (Y=0), so keep that
        -- edge just above the player's ground-level origin.
        local ballWorldPos = modelWorld:apply(vec(0, 1.5, 0)) * 16
        jesterBall:setPos(ballWorldPos)
    end
end)

--------------------------------------------------
-- BODY MOVEMENT
--------------------------------------------------

-- Shared bounce keeps the body, neck, and head moving together.
local vanillaBounce = squapi.bounceWalk:new(Root, 0.4)
vanillaBounce:disable()

 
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

emotePage:newAction()
    :title("Stop Emote")
    :item("minecraft:barrier")
    :onLeftClick(function()
        sendJesterEmote("stop")
    end)

-- Keep the main page at eight actions; rabbit poses and settings live on subpages.
local modesPage = action_wheel:newPage("Rabbit Modes")
modesPage:newAction()
    :title("Burrow: Off")
    :toggleTitle("Burrow: On")
    :item("minecraft:dirt")
    :toggleItem("minecraft:rabbit_foot")
    :setOnToggle(pings.setBurrow)

sitAction = modesPage:newAction()
    :title("Sit: Off")
    :toggleTitle("Sit: On")
    :item("minecraft:rabbit_foot")
    :toggleItem("minecraft:carrot")
    :setOnToggle(pings.setSit)

modesPage:newAction()
    :title("Eldritch Form: Off")
    :toggleTitle("Eldritch Form: On")
    :item("minecraft:ender_eye")
    :toggleItem("minecraft:sculk_catalyst")
    :setOnToggle(pings.setEldritch)

modesPage:newAction()
    :title("Eye Glow: Off")
    :toggleTitle("Eye Glow: On")
    :item("minecraft:redstone_torch")
    :toggleItem("minecraft:glowstone")
    :setOnToggle(pings.setEyeGlow)

modesPage:newAction()
    :title("Crit Coach: Off")
    :toggleTitle("Crit Coach: On")
    :item("minecraft:amethyst_shard")
    :toggleItem("minecraft:bell")
    :setOnToggle(pings.setCritCoach)

modesPage:newAction()
    :title("Floating Cards: Off")
    :toggleTitle("Floating Cards: On")
    :item("minecraft:paper")
    :toggleItem("minecraft:map")
    :setOnToggle(pings.setFloatingCards)

modesPage:newAction()
    :title("Climb Out of the Music Box")
    :item("minecraft:jukebox")
    :onLeftClick(function()
        sendJesterEmote("music_box")
    end)

modesPage:newAction()
    :title("Back to Emotes")
    :item("minecraft:arrow")
    :onLeftClick(function()
        action_wheel:setPage(emotePage)
    end)

local settingsPage = action_wheel:newPage("Morrowbells Settings")
settingsPage:newAction()
    :title("Ear Bells: Off")
    :toggleTitle("Ear Bells: On")
    :item("minecraft:note_block")
    :toggleItem("minecraft:bell")
    :setOnToggle(pings.setBellSounds)

settingsPage:newAction()
    :title("Idle Paw Taps: On")
    :toggleTitle("Idle Paw Taps: Off")
    :item("minecraft:rabbit_foot")
    :toggleItem("minecraft:barrier")
    :setOnToggle(pings.setIdlePawTaps)

local function addMusicChoice(title, item, track)
    settingsPage:newAction()
        :title(title)
        :item(item)
        :onLeftClick(function()
            pings.setMusicTrack(track)
        end)
end

addMusicChoice("Open Arms (Music Box)", "minecraft:amethyst_shard", 7)
addMusicChoice("Keep Your Friends Close", "minecraft:nautilus_shell", 8)
addMusicChoice("Pop Goes the Weasel", "minecraft:rabbit_foot", 1)
addMusicChoice("Gravity Falls", "minecraft:spyglass", 2)
addMusicChoice("Amazing Digital Circus (melody)", "minecraft:firework_rocket", 3)
addMusicChoice("Entry of the Gladiators", "minecraft:music_disc_13", 4)
addMusicChoice("Lavender Town", "minecraft:amethyst_shard", 5)
addMusicChoice("ELDRITCH HORROR", "minecraft:sculk_catalyst", 6)

settingsPage:newAction()
    :title("Stop EPIC Music")
    :item("minecraft:barrier")
    :onLeftClick(function()
        pings.stopEpicMusic()
    end)

settingsPage:newAction()
    :title("Back to Emotes")
    :item("minecraft:arrow")
    :onLeftClick(function()
        action_wheel:setPage(emotePage)
    end)

emotePage:newAction()
    :title("Rabbit Modes")
    :item("minecraft:rabbit_foot")
    :onLeftClick(function()
        action_wheel:setPage(modesPage)
    end)

emotePage:newAction()
    :title("Settings / Music")
    :item("minecraft:jukebox")
    :onLeftClick(function()
        action_wheel:setPage(settingsPage)
    end)

action_wheel:setPage(emotePage)
