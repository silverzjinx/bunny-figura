-- MORROWBELLS
-- Native player rig, smooth head movement, and floppy rope ears.

vanilla_model.PLAYER:setVisible(false)
vanilla_model.ARMOR:setVisible(false)
vanilla_model.HELD_ITEMS:setVisible(true)

local squapi = require("SquAPI")
local squassets = require("SquAssets")

local Root = models.model.Morrowbells
local Body = Root.Body
local Pelvis = Body.Pelvis
local Torso = Pelvis.Torso
local Head = Torso.Head

local LeftLeg = Root.LeftLeg
local RightLeg = Root.RightLeg
local LeftFoot = LeftLeg.Foot_L
local RightFoot = RightLeg.Foot_R
local LeftArm = Root.LeftArm
local RightArm = Root.RightArm

--------------------------------------------------
-- VANILLA PLAYER RIG
-- Group names now match the visible sides of this model:
-- negative X = left, positive X = right.
--------------------------------------------------

Body:setParentType("Body")
Root.RightArm:setParentType("RightArm")
Root.LeftArm:setParentType("LeftArm")
Root.RightLeg:setParentType("RightLeg")
Root.LeftLeg:setParentType("LeftLeg")

-- Keep item pivots attached to their matching hands.
Root.RightArm.Hand_R.RightItemPivot:setParentType("RightItemPivot")
Root.RightArm.Hand_R.RightItemPivot:setScale(0.8, 0.8, 0.8)
Root.LeftArm.Hand_L.LeftItemPivot:setParentType("LeftItemPivot")
Root.LeftArm.Hand_L.LeftItemPivot:setScale(0.8, 0.8, 0.8)

--------------------------------------------------
-- HEAD
-- No separate neck group: the head is attached directly to the torso.
--------------------------------------------------

squapi.smoothHead:new({Head}, 1, 0.1, 1, false)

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
local ticks = 0
local moveX = 0
local moveZ = 0

-- Procedural walking cycle for the legs and feet.
local gaitPhase = 0
local gaitPhaseOld = 0
local gaitAmount = 0
local gaitAmountOld = 0
local gaitSide = 0
local gaitSideOld = 0
local jumpBlend = 0
local jumpBlendOld = 0
local airPhase = 0
local airPhaseOld = 0

local function clamp(value, minimum, maximum)
    return math.max(minimum, math.min(maximum, value))
end

events.TICK:register(function()
    ticks = ticks + 1

    local forward = clamp(squassets.forwardVel(), -1.0, 1.0)
    local vertical = clamp(squassets.verticalVel(), -1.0, 1.0)
    local sideways = clamp(squassets.sideVel(), -1.0, 1.0)

    moveX = clamp(-forward * 27 - vertical * 11, -33, 33)
    moveZ = clamp(sideways * 27, -27, 27)

    local speed = math.sqrt(forward * forward + sideways * sideways)
    local onGround = player:isOnGround()

    -- Keep the previous tick's values so RENDER can interpolate between them.
    gaitPhaseOld = gaitPhase
    gaitAmountOld = gaitAmount
    gaitSideOld = gaitSide
    jumpBlendOld = jumpBlend
    airPhaseOld = airPhase

    local targetAmount = onGround and clamp(speed / 0.13, 0, 1) or 0
    gaitAmount = math.lerp(gaitAmount, targetAmount, onGround and 0.42 or 0.18)
    jumpBlend = math.lerp(jumpBlend, onGround and 0 or 1, onGround and 0.30 or 0.24)
    gaitSide = sideways

    -- The stride keeps moving in the air instead of freezing until landing.
    if speed > 0.001 then
        gaitPhase = gaitPhase + speed * (onGround and 4.8 or 3.6)
    end
    airPhase = airPhase + 0.34 + math.abs(vertical) * 0.18
end)

events.RENDER:register(function(delta)
    for i = 1, 5 do
        local phase = ticks * 0.085 - i * 0.72
        -- Each section gets looser toward the bell end, like a soft weighted ear.
        local tipWeight = 0.65 + i * 0.32
        local wave = math.sin(phase) * (1.4 + i * 0.62)
        local wave2 = math.sin(phase + 0.75) * (1.4 + i * 0.62)

        -- Keep the roots calm; give the lower sections more delayed sway.
        local lag = 0.16 + math.abs(moveX) * 0.012 + math.abs(moveZ) * 0.01
        local leftX = moveX * strength[i] * 0.30 + wave
        local leftZ = moveZ * strength[i] * 0.30 + math.sin(phase + 0.4) * lag * 5 * tipWeight

        local rightX = moveX * strength[i] * 0.30 + wave2
        local rightZ = -moveZ * strength[i] * 0.30 + math.sin(phase + 1.1) * lag * 5 * tipWeight

        leftFlex[i]:setRot(leftX, 0, leftZ)
        rightFlex[i]:setRot(rightX, 0, rightZ)
    end

    -- A slightly quicker, more deliberate stride to stop the feet looking like
    -- they are gliding. The feet pivot at the ankle; each sole stays parented
    -- to its foot and moves with it as one paw.
    local crouchScale = player:getPose() == "CROUCHING" and 0.55 or 1
    local phase = math.lerp(gaitPhaseOld, gaitPhase, delta)
    local amount = math.lerp(gaitAmountOld, gaitAmount, delta)
    local side = math.lerp(gaitSideOld, gaitSide, delta)
    local airborne = math.lerp(jumpBlendOld, jumpBlend, delta)
    local airMotion = math.lerp(airPhaseOld, airPhase, delta)

    local leftStep = math.sin(phase)
    local rightStep = math.sin(phase + math.pi)
    local airStep = math.sin(airMotion)
    local leftSwing = (leftStep * 31 * amount + airStep * 13 * airborne) * crouchScale
    local rightSwing = (rightStep * 31 * amount - airStep * 13 * airborne) * crouchScale
    local verticalSpeed = squassets.verticalVel()
    local airBend = airborne * clamp(-verticalSpeed * 20, -12, 16)
    local tuck = airborne * (8 + math.sin(airMotion + 0.5) * 3)
    local airArmLift = airborne * (13 + math.sin(airMotion) * 2)

    local vanillaLeft = vanilla_model.LEFT_LEG:getOriginRot()
    local vanillaRight = vanilla_model.RIGHT_LEG:getOriginRot()
    local vanillaLeftArm = vanilla_model.LEFT_ARM:getOriginRot()
    local vanillaRightArm = vanilla_model.RIGHT_ARM:getOriginRot()

    LeftLeg:setOffsetRot(vec(leftSwing + airBend + tuck * 0.45 - vanillaLeft[1], -vanillaLeft[2], -vanillaLeft[3]))
    RightLeg:setOffsetRot(vec(rightSwing + airBend + tuck * 0.45 - vanillaRight[1], -vanillaRight[2], -vanillaRight[3]))

    -- Relaxed arm motion: smaller shoulder swings, a little side roll, and
    -- slight asymmetry keep the arms from looking like stiff marching poles.
    local armSwing = 15 * amount * crouchScale
    local armRoll = 4.5 * amount * crouchScale
    local armSway = math.sin(phase * 0.5) * 1.2
    local armLift = airArmLift * 0.55
    LeftArm:setOffsetRot(vec(
        -rightStep * armSwing - armLift - vanillaLeftArm[1],
        armSway - vanillaLeftArm[2],
        leftStep * armRoll - vanillaLeftArm[3]
    ))
    RightArm:setOffsetRot(vec(
        -leftStep * armSwing - armLift - vanillaRightArm[1],
        -armSway - vanillaRightArm[2],
        -rightStep * armRoll - vanillaRightArm[3]
    ))

    -- The ankle/foot group rotates together, including the soft paw sole.
    -- A small lift on the forward half gives each step a visible pick-up
    -- and plant instead of a continuous skating motion.
    local leftToe = -math.max(0, leftSwing) * 0.62 + math.max(0, -leftSwing) * 0.16 - tuck
    local rightToe = -math.max(0, rightSwing) * 0.62 + math.max(0, -rightSwing) * 0.16 - tuck
    local footRoll = clamp(side * 8 * amount, -8, 8)

    LeftFoot:setOffsetRot(vec(leftToe, 0, footRoll))
    RightFoot:setOffsetRot(vec(rightToe, 0, -footRoll))
end)

--------------------------------------------------
-- BODY MOVEMENT
--------------------------------------------------

-- Shared bounce keeps the body, neck, and head moving together.
squapi.bounceWalk:new(Root, 0.4)
