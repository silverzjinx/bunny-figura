-- MORROWBELLS
-- Smooth attached head, flexible segmented ears, body movement and held-item alignment.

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
-- HEAD
-- Do not use smoothHead here: SquAPI's smoothHead
-- sets the part's parent type to NONE, separating
-- it from the torso. Keep the normal hierarchy and
-- apply the vanilla look rotation directly instead.
--------------------------------------------------

events.TICK:register(function()
    Head:setOffsetRot(squassets.getHeadRot())
end)

--------------------------------------------------
-- EARS
-- SquAPI updates ear physics automatically. Each
-- nested rope segment gets its own low-strength
-- spring, so movement builds toward the tips rather
-- than rocking the whole ear from its base.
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

local earBend = {0.04, 0.07, 0.11, 0.16, 0.21}
for i = 1, 5 do
    squapi.ear:new(
        leftRope[i],
        rightRope[i],
        0.04,
        false,
        earBend[i],
        false,
        400,
        0.12,
        0.38
    )
end

--------------------------------------------------
-- BODY MOVEMENT
--------------------------------------------------

squapi.bounceWalk:new(Pelvis, 0.4)

local rightArm = squapi.arm:new(Torso.Arm_R, 0.45, true, false)
local leftArm = squapi.arm:new(Torso.Arm_L, 0.45, false, false)

squapi.leg:new(Pelvis.Leg_R, 0.7, true, false)
squapi.leg:new(Pelvis.Leg_L, 0.7, false, false)

--------------------------------------------------
-- SWIMMING ARM FIX (kept unchanged)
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

--------------------------------------------------
-- SHIELD ALIGNMENT
-- Correct both item pivots only while that hand is
-- holding a shield; other held items retain their
-- original orientation.
--------------------------------------------------

local LeftItemPivot = Torso.Hand_L.LeftItemPivot
local RightItemPivot = Torso.Hand_R.RightItemPivot

local function isShield(stack)
    if not stack then return false end
    local id = stack:getID()
    return id ~= nil and string.find(id, ":shield", 1, true) ~= nil
end

local leftShieldState = false
local rightShieldState = false

events.TICK:register(function()
    local offhand = player:getHeldItem(true)
    local mainhand = player:getHeldItem(false)

    local leftHasShield = isShield(offhand)
    local rightHasShield = isShield(mainhand)

    -- Do not touch the pivots for ordinary items. Their
    -- model-authored rotations are needed for bows,
    -- crossbows, tools, and other held items.
    if leftHasShield ~= leftShieldState then
        LeftItemPivot:setOffsetRot(0, leftHasShield and 180 or 0, 0)
        leftShieldState = leftHasShield
    end

    if rightHasShield ~= rightShieldState then
        RightItemPivot:setOffsetRot(0, rightHasShield and 180 or 0, 0)
        rightShieldState = rightHasShield
    end
end)
