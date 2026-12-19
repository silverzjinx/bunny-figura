-- MORROWBELLS - restored SquAPI movement, head tracking, and ear physics

vanilla_model.PLAYER:setVisible(false)
vanilla_model.ARMOR:setVisible(false)
vanilla_model.HELD_ITEMS:setVisible(true)

local squapi = require("SquAPI")

local Root = models.model.Morrowbells
local Pelvis = Root.Pelvis
local Torso = Pelvis.Torso
local Head = Torso.Rabbit_Head

--------------------------------------------------
-- HEAD TRACKING
--------------------------------------------------

squapi.smoothHead:new(
    {Head},
    1,
    0.1,
    1,
    false
)

--------------------------------------------------
-- EAR PHYSICS
-- Use SquAPI's ear module on the actual ear groups.
-- This replaces the custom rope rotations that were
-- not producing visible movement.
--------------------------------------------------

squapi.ear:new(
    Head.Ear_L,
    Head.Ear_R,
    0.45,   -- restrained movement range
    false,  -- keep ears upright
    0.5,    -- gentle bend from movement
    false,  -- no random ear flicks
    400,
    0.08,   -- soft spring response
    0.55    -- gentle follow-through
)

--------------------------------------------------
-- BODY MOVEMENT
--------------------------------------------------

squapi.bounceWalk:new(
    Pelvis,
    0.4
)

squapi.arm:new(Torso.Arm_R, 0.45, true, false)
squapi.arm:new(Torso.Arm_L, 0.45, false, false)

squapi.leg:new(Pelvis.Leg_R, 0.7, true, false)
squapi.leg:new(Pelvis.Leg_L, 0.7, false, false)
