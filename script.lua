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
local Neck = Torso.NeckJoint
local Head = Root.Head

-- Make the head a real child of the neck so the neck carries it.
-- These are the model-space pivot differences between NeckJoint and Head.
Head:moveTo(Neck)
Head:setPos(0, 0.20, -0.01)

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
-- HEAD + NECK
-- Keep the head/neck blend, but also follow the vanilla
-- head position so crouching moves the head into place.
--------------------------------------------------

squapi.smoothHead:new(
    {Torso, Neck, Head},
    {0.08, 0.32, 0.60},
    0.08,
    0.85,
    2,
    false
)

--------------------------------------------------
-- FLOPPY EAR CHAINS
-- Direct Figura model-part rotations with visible idle sway
-- and stronger movement response.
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
local gaitAmount = 0
local gaitSide = 0
local jumpBlend = 0
local airPhase = 0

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
    local targetAmount = onGround and clamp(speed / 0.13, 0, 1) or 0
    gaitAmount = math.lerp(gaitAmount, targetAmount, onGround and 0.24 or 0.12)
    jumpBlend = math.lerp(jumpBlend, onGround and 0 or 1, onGround and 0.22 or 0.16)
    airPhase = airPhase + 0.24 + math.abs(vertical) * 0.12
    gaitSide = sideways

    if onGround and speed > 0.003 then
        gaitPhase = gaitPhase + speed * 3.0
    end
end)

events.RENDER:register(function(delta)
    for i = 1, 5 do
        local phase = ticks * 0.10 - i * 0.48
        local wave = math.sin(phase) * 2
        local wave2 = math.sin(phase + 0.7) * 2

        local leftX = moveX * strength[i] + wave
        local leftZ = moveZ * strength[i] + math.sin(phase + 0.4) * 1

        local rightX = moveX * strength[i] + wave2
        local rightZ = -moveZ * strength[i] + math.sin(phase + 1.1) * 1

        leftFlex[i]:setRot(leftX, 0, leftZ)
        rightFlex[i]:setRot(rightX, 0, rightZ)
    end

    -- A slightly quicker, more deliberate stride to stop the feet looking like
    -- they are gliding. The feet pivot at the ankle; each sole stays parented
    -- to its foot and moves with it as one paw.
    local crouchScale = player:getPose() == "CROUCHING" and 0.55 or 1
    local leftStep = math.sin(gaitPhase)
    local rightStep = math.sin(gaitPhase + math.pi)
    local leftSwing = leftStep * 31 * gaitAmount * crouchScale
    local rightSwing = rightStep * 31 * gaitAmount * crouchScale
    local verticalSpeed = squassets.verticalVel()
    local airBend = jumpBlend * clamp(-verticalSpeed * 20, -12, 16)
    local tuck = jumpBlend * (10 + math.sin(airPhase) * 3)
    local airArmLift = jumpBlend * (13 + math.sin(airPhase) * 2)

    local vanillaLeft = vanilla_model.LEFT_LEG:getOriginRot()
    local vanillaRight = vanilla_model.RIGHT_LEG:getOriginRot()
    local vanillaLeftArm = vanilla_model.LEFT_ARM:getOriginRot()
    local vanillaRightArm = vanilla_model.RIGHT_ARM:getOriginRot()

    LeftLeg:setOffsetRot(vec(leftSwing + airBend + tuck * 0.45 - vanillaLeft[1], -vanillaLeft[2], -vanillaLeft[3]))
    RightLeg:setOffsetRot(vec(rightSwing + airBend + tuck * 0.45 - vanillaRight[1], -vanillaRight[2], -vanillaRight[3]))

    -- Counter-swing the arms with the same step cycle, so the hands/paws
    -- follow the walk instead of keeping a separate vanilla rhythm.
    local armSwing = 22 * gaitAmount * crouchScale
    LeftArm:setOffsetRot(vec(-rightStep * armSwing - airArmLift - vanillaLeftArm[1], -vanillaLeftArm[2], -vanillaLeftArm[3]))
    RightArm:setOffsetRot(vec(-leftStep * armSwing - airArmLift - vanillaRightArm[1], -vanillaRightArm[2], -vanillaRightArm[3]))

    -- The ankle/foot group rotates together, including the soft paw sole.
    -- A small lift on the forward half gives each step a visible pick-up
    -- and plant instead of a continuous skating motion.
    local leftToe = -math.max(0, leftSwing) * 0.62 + math.max(0, -leftSwing) * 0.16 - tuck
    local rightToe = -math.max(0, rightSwing) * 0.62 + math.max(0, -rightSwing) * 0.16 - tuck
    local footRoll = clamp(gaitSide * 8 * gaitAmount, -8, 8)

    LeftFoot:setOffsetRot(vec(leftToe, 0, footRoll))
    RightFoot:setOffsetRot(vec(rightToe, 0, -footRoll))
end)

--------------------------------------------------
-- BODY MOVEMENT
--------------------------------------------------

-- Shared bounce keeps the body, neck, and head moving together.
squapi.bounceWalk:new(Root, 0.4)
