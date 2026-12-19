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
    true,
    false
)

--------------------------------------------------
-- FLOPPY EAR CHAINS
-- Segment-by-segment bend with springy momentum and jump response.
--------------------------------------------------

-- Ease the main upper ear section instead of forcing a sharp angle at the flex tips.
local leftChain = Head.Ear_L.EarHat_L.EarChain_L
local rightChain = Head.Ear_R.EarHat_R.EarChain_R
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

-- Keep the flex-chain bend subtle; the main ear angle is handled at EarChain.
local restBend = {0, 2, 5, 8, 11}
local strength = {0.35, 0.65, 0.90, 1.15, 1.35}
local leftSpringX, leftSpringZ = {}, {}
local rightSpringX, rightSpringZ = {}, {}

for i = 1, 5 do
    leftSpringX[i] = squassets.BERP:new(0.18, 0.58)
    leftSpringZ[i] = squassets.BERP:new(0.10, 0.72)
    rightSpringX[i] = squassets.BERP:new(0.10, 0.72)
    rightSpringZ[i] = squassets.BERP:new(0.10, 0.72)
end

local ticks = 0
local moveX, moveZ, jumpTilt = 0, 0, 0

local function clamp(value, minimum, maximum)
    return math.max(minimum, math.min(maximum, value))
end

events.TICK:register(function()
    ticks = ticks + 1

    local forward = clamp(squassets.forwardVel(), -1.2, 1.2)
    local sideways = clamp(squassets.sideVel(), -1.0, 1.0)
    local vertical = clamp(squassets.verticalVel(), -1.5, 1.5)

    -- Movement pushes the ears back; sideways movement makes them sway.
    moveX = clamp(-forward * 48, -55, 55)
    moveZ = clamp(sideways * 38, -42, 42)

    -- A stronger vertical response makes jumping and falling visible.
    jumpTilt = clamp(-vertical * 32, -42, 42)
    if not player:isOnGround() then
        jumpTilt = jumpTilt + 12
    end
end)

events.RENDER:register(function(delta)
    -- Slightly lift the chain roots so the upper ears transition more gently.
    leftChain:setRot(0, 0, -4)
    rightChain:setRot(0, 0, 4)

    for i = 1, 5 do
        local phase = ticks * 0.09 - i * 0.42
        local idle = math.sin(phase) * 4.5
        local idleSide = math.sin(phase + 0.65) * 3.2
        local amount = strength[i]

        local leftTargetX = moveX * amount + jumpTilt * amount + idle
        local rightTargetX = moveX * amount + jumpTilt * amount + math.sin(phase + 0.7) * 4.5

        local leftTargetZ = restBend[i] + moveZ * amount + idleSide
        local rightTargetZ = -restBend[i] - moveZ * amount - idleSide

        local lx = leftSpringX[i]:berp(leftTargetX, delta)
        local lz = leftSpringZ[i]:berp(leftTargetZ, delta)
        local rx = rightSpringX[i]:berp(rightTargetX, delta)
        local rz = rightSpringZ[i]:berp(rightTargetZ, delta)

        leftFlex[i]:setRot(lx, 0, lz)
        rightFlex[i]:setRot(rx, 0, rz)
    end
end)

--------------------------------------------------
-- BODY MOVEMENT
--------------------------------------------------

-- Apply one shared bounce to the whole avatar so the head and body stay in sync.
squapi.bounceWalk:new(Root, 0.4)
