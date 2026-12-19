
-- MORROWBELLS - SquAPI ear physics

vanilla_model.PLAYER:setVisible(false)
vanilla_model.ARMOR:setVisible(false)
vanilla_model.HELD_ITEMS:setVisible(true)

local squapi = require("SquAPI")
local squassets = require("SquAssets")

local Head = models.model.Morrowbells.Pelvis.Torso.Rabbit_Head

--------------------------------------------------
-- HEAD TRACKING
--------------------------------------------------

squapi.smoothHead:new({Head}, 1, 0.1, 1, false)

--------------------------------------------------
-- EAR PARTS
--------------------------------------------------

local leftBase = Head.Ear_L
local rightBase = Head.Ear_R

local leftParts = {
    Head.Ear_L.jesterhat1.physBoob.physBoneRope2,
    Head.Ear_L.jesterhat1.physBoob.physBoneRope2.physBoneRope3,
    Head.Ear_L.jesterhat1.physBoob.physBoneRope2.physBoneRope3.physBoneRope4,
    Head.Ear_L.jesterhat1.physBoob.physBoneRope2.physBoneRope3.physBoneRope4.physBoneRope5,
    Head.Ear_L.jesterhat1.physBoob.physBoneRope2.physBoneRope3.physBoneRope4.physBoneRope5.physBoneRope6
}

local rightParts = {
    Head.Ear_R.jesterhat2.physBoob2.physBoneRope7,
    Head.Ear_R.jesterhat2.physBoob2.physBoneRope7.physBoneRope8,
    Head.Ear_R.jesterhat2.physBoob2.physBoneRope7.physBoneRope8.physBoneRope9,
    Head.Ear_R.jesterhat2.physBoob2.physBoneRope7.physBoneRope8.physBoneRope9.physBoneRope10,
    Head.Ear_R.jesterhat2.physBoob2.physBoneRope7.physBoneRope8.physBoneRope9.physBoneRope10.physBoneRope11
}

--------------------------------------------------
-- SPRING PHYSICS
--------------------------------------------------

local leftSprings = {}
local rightSprings = {}

for i = 1, 5 do
    leftSprings[i] = squassets.BERP:new(0.12, 0.78)
    rightSprings[i] = squassets.BERP:new(0.12, 0.78)
end

local baseLeft = squassets.BERP:new(0.08, 0.88)
local baseRight = squassets.BERP:new(0.08, 0.88)

-- More movement toward the tips
local strength = {0.20, 0.35, 0.55, 0.80, 1.00}

--------------------------------------------------
-- MOVEMENT TARGETS
--------------------------------------------------

events.TICK:register(function()
    local forward = squassets.forwardVel()
    local sideways = squassets.sideVel()
    local vertical = squassets.verticalVel()

    local pitch = math.max(-12, math.min(12,
        -forward * 18 - vertical * 4
    ))

    local roll = math.max(-8, math.min(8,
        sideways * 10
    ))

    -- Small movement at the bases
    baseLeftTarget = pitch * 0.15
    baseRightTarget = pitch * 0.15
end)

--------------------------------------------------
-- RENDER PHYSICS
--------------------------------------------------

events.RENDER:register(function(delta)
    local leftBaseAngle = baseLeft:berp(baseLeftTarget or 0, delta)
    local rightBaseAngle = baseRight:berp(baseRightTarget or 0, delta)

    leftBase:setOffsetRot(leftBaseAngle, 0, 0)
    rightBase:setOffsetRot(rightBaseAngle, 0, 0)

    local forward = squassets.forwardVel()
    local sideways = squassets.sideVel()
    local vertical = squassets.verticalVel()

    local pitch = math.max(-12, math.min(12,
        -forward * 18 - vertical * 4
    ))

    local roll = math.max(-8, math.min(8,
        sideways * 10
    ))

    for i = 1, 5 do
        local amount = strength[i]

        local leftAngle = leftSprings[i]:berp(
            pitch * amount, delta
        )

        local rightAngle = rightSprings[i]:berp(
            pitch * amount, delta
        )

        local leftRoll = roll * amount
        local rightRoll = -roll * amount

        leftParts[i]:setOffsetRot(leftAngle, 0, leftRoll)
        rightParts[i]:setOffsetRot(rightAngle, 0, rightRoll)
    end
end)
