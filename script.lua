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
-- Five nested flex groups per ear. X bends front/back;
-- Z bends in the visible plane of the ears.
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

local strength = {0.12, 0.18, 0.26, 0.34, 0.42}
local leftSprings = {}
local rightSprings = {}

for i = 1, 5 do
    leftSprings[i] = {
        x = squassets.BERP:new(0.12, 0.72),
        z = squassets.BERP:new(0.12, 0.72)
    }
    rightSprings[i] = {
        x = squassets.BERP:new(0.12, 0.72),
        z = squassets.BERP:new(0.12, 0.72)
    }
end

local function clamp(value, minimum, maximum)
    return math.max(minimum, math.min(maximum, value))
end

local earTargetX = 0
local earTargetZ = 0
local ticks = 0

events.TICK:register(function()
    ticks = ticks + 1

    local forward = clamp(squassets.forwardVel(), -0.8, 0.8)
    local vertical = clamp(squassets.verticalVel(), -1.0, 1.0)
    local sideways = clamp(squassets.sideVel(), -0.65, 0.65)

    earTargetX = clamp(-forward * 42 - vertical * 12, -34, 34)
    earTargetZ = clamp(sideways * 34, -26, 26)
end)

events.RENDER:register(function(delta)
    for i = 1, 5 do
        local wave = math.sin(ticks * 0.07 - i * 0.55) * 2.2
        local rightWave = math.sin(ticks * 0.07 - i * 0.55 + 0.65) * 2.2

        local leftX = leftSprings[i].x:berp(earTargetX * strength[i] + wave, delta)
        local leftZ = leftSprings[i].z:berp(earTargetZ * strength[i] + wave * 0.55, delta)

        local rightX = rightSprings[i].x:berp(earTargetX * strength[i] + rightWave, delta)
        local rightZ = rightSprings[i].z:berp(-earTargetZ * strength[i] + rightWave * 0.55, delta)

        leftFlex[i]:setOffsetRot(leftX, 0, leftZ)
        rightFlex[i]:setOffsetRot(rightX, 0, rightZ)
    end
end)

--------------------------------------------------
-- BODY MOVEMENT
--------------------------------------------------

squapi.bounceWalk:new(Pelvis, 0.4)
