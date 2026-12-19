-- MORROWBELLS
-- Smooth body/head movement with rope-style ears.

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
-- HEAD + NECK TRANSITION
-- Share the look rotation between torso and head so
-- the head doesn't look detached from the neck.
--------------------------------------------------

squapi.smoothHead:new(
    {Torso, Head},
    {0.22, 0.78},
    0.08,
    0.85,
    false,
    false
)

--------------------------------------------------
-- ROPE EARS
-- Keep Ear_L / Ear_R, hats, and the thick bases still.
-- Only the nested rope bones bend. Each segment gets
-- progressively more rotation toward the tip.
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

local bendStrength = {0.08, 0.18, 0.32, 0.50, 0.72}
local leftSprings = {}
local rightSprings = {}

for i = 1, 5 do
    leftSprings[i] = squassets.BERP:new(0.10, 0.72)
    rightSprings[i] = squassets.BERP:new(0.10, 0.72)
end

local earTarget = 0

events.TICK:register(function()
    local forward = math.max(-0.75, math.min(0.75, squassets.forwardVel()))
    local vertical = math.max(-1.0, math.min(1.0, squassets.verticalVel()))

    -- A small lag when moving, jumping, or landing.
    earTarget = math.max(-12, math.min(12, -(forward * 7 + vertical * 2.5)))
end)

events.RENDER:register(function(delta)
    for i = 1, 5 do
        local strength = bendStrength[i]
        local leftAngle = leftSprings[i]:berp(earTarget * strength, delta)
        local rightAngle = rightSprings[i]:berp(earTarget * strength, delta)

        leftRope[i]:setOffsetRot(leftAngle, 0, 0)
        rightRope[i]:setOffsetRot(rightAngle, 0, 0)
    end
end)

--------------------------------------------------
-- BODY MOVEMENT
-- Arm groups use Figura ParentTypes by their names:
-- RightArm and LeftArm. No manual arm controller.
--------------------------------------------------

squapi.bounceWalk:new(Pelvis, 0.4)

squapi.leg:new(Pelvis.Leg_R, 0.7, true, false)
squapi.leg:new(Pelvis.Leg_L, 0.7, false, false)
