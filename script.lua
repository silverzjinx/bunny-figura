-- MORROWBELLS
-- Smooth body/head movement with flexible rope-style ears.

vanilla_model.PLAYER:setVisible(false)
vanilla_model.ARMOR:setVisible(false)
vanilla_model.HELD_ITEMS:setVisible(true)

local squapi = require("SquAPI")
local squassets = require("SquAssets")

local Root = models.model.Morrowbells
local Pelvis = Root.Pelvis
local Torso = Pelvis.Torso
local Head = Torso.Rabbit_Head

--------------------------------------------------
-- HEAD + NECK
-- Rabbit_Head is attached directly to Torso.
-- The model has no separate Neck group: the neck
-- mesh belongs to Torso. Let Torso take a small
-- share of the look rotation and let the head take
-- the full rotation, while following vanilla head
-- position so the join doesn't pull apart.
--------------------------------------------------

squapi.smoothHead:new(
    {Torso, Head},
    {0.18, 1.0},
    0.08,
    0.85,
    true,
    false
)

--------------------------------------------------
-- FLEXIBLE EARS
-- Ear_L / Ear_R and the thick upper ear sections
-- stay still. Only the five nested rope segments
-- bend. Each segment has a slightly different spring
-- response so the bend travels toward the tips.
--------------------------------------------------

local leftRope = {
    Head.Ear_L.jesterhat1.physBoob.physBoneRope2,
    Head.Ear_L.jesterhat1.physBoob.physBoneRope2.physBoneRope3,
    Head.Ear_L.jesterhat1.physBoob.physBoneRope2.physBoneRope3.physBoneRope4,
    Head.Ear_L.jesterhat1.physBoob.physBoneRope2.physBoneRope3.physBoneRope4.physBoneRope5,
    Head.Ear_L.jesterhat1.physBoob.physBoneRope2.physBoneRope3.physBoneRope4.physBoneRope5.physBoneRope6
}

local rightRope = {
    Head.Ear_R.jesterhat2.physBoob2.physBoneRope7,
    Head.Ear_R.jesterhat2.physBoob2.physBoneRope7.physBoneRope8,
    Head.Ear_R.jesterhat2.physBoob2.physBoneRope7.physBoneRope8.physBoneRope9,
    Head.Ear_R.jesterhat2.physBoob2.physBoneRope7.physBoneRope8.physBoneRope9.physBoneRope10,
    Head.Ear_R.jesterhat2.physBoob2.physBoneRope7.physBoneRope8.physBoneRope9.physBoneRope10.physBoneRope11
}

-- Small cumulative bend: restrained near the root,
-- increasingly flexible toward the tip.
local bendStrength = {0.10, 0.22, 0.38, 0.58, 0.82}
local springStiffness = {0.22, 0.19, 0.16, 0.13, 0.11}
local springBounce = {0.28, 0.32, 0.36, 0.40, 0.44}

local leftSprings = {}
local rightSprings = {}

for i = 1, 5 do
    leftSprings[i] = squassets.BERP:new(springStiffness[i], springBounce[i])
    rightSprings[i] = squassets.BERP:new(springStiffness[i], springBounce[i])
end

local earTarget = 0

events.TICK:register(function()
    local forward = math.max(-0.75, math.min(0.75, squassets.forwardVel()))
    local vertical = math.max(-1.0, math.min(1.0, squassets.verticalVel()))
    local sideways = math.max(-0.5, math.min(0.5, squassets.sideVel()))

    -- Much smaller force than the previous version.
    earTarget = math.max(-5.5, math.min(5.5,
        -(forward * 3.2 + vertical * 1.5 + sideways * 1.2)))
end)

events.RENDER:register(function(delta)
    for i = 1, 5 do
        local target = earTarget * bendStrength[i]
        local leftAngle = leftSprings[i]:berp(target, delta)
        local rightAngle = rightSprings[i]:berp(target, delta)

        leftRope[i]:setOffsetRot(leftAngle, 0, 0)
        rightRope[i]:setOffsetRot(rightAngle, 0, 0)
    end
end)

--------------------------------------------------
-- BODY MOVEMENT
--------------------------------------------------

squapi.bounceWalk:new(Pelvis, 0.4)

local rightArm = squapi.arm:new(Torso.Arm_R, 0.45, true, false)
local leftArm = squapi.arm:new(Torso.Arm_L, 0.45, false, false)

squapi.leg:new(Pelvis.Leg_R, 0.7, true, false)
squapi.leg:new(Pelvis.Leg_L, 0.7, false, false)

--------------------------------------------------
-- SWIMMING ARM FIX
--------------------------------------------------

local swimming = false

events.TICK:register(function()
    local nowSwimming = player:getPose() == "SWIMMING"

    if nowSwimming ~= swimming then
        swimming = nowSwimming
        rightArm:setEnabled(not swimming)
        leftArm:setEnabled(not swimming)
    end
end)
