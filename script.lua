
-- Hide vanilla player model and armor
vanilla_model.PLAYER:setVisible(false)
vanilla_model.ARMOR:setVisible(false)

-- Keep held items visible
vanilla_model.HELD_ITEMS:setVisible(true)


-- Load animation libraries
local EZAnims = require("EZAnims")
local squapi = require("SquAPI")


-- Model hierarchy
local Root = models.model.Morrowbells
local Pelvis = Root.Pelvis
local Torso = Pelvis.Torso
local Head = Torso.Rabbit_Head


-- Head tracking
squapi.smoothHead:new(
    {Head},
    1,      -- Rotation strength
    0.1,    -- Head tilt
    1,      -- Movement speed
    false   -- Keep original head position
)


-- Ear physics
squapi.ear:new(
    Head.Ear_L,
    Head.Ear_R,
    0.45,   -- Much smaller movement range
    false,  -- Keep ears upright
    0.5,    -- Softer bending
    false,  -- Disable random flicks
    400,
    0.04,   -- Softer spring
    0.25    -- Less bounce
)


-- Bouncy movement
squapi.bounceWalk:new(
    Pelvis,
    0.4     -- Bounce strength
)


-- Arm movement
squapi.arm:new(Torso.Arm_R, 0.45, true, false)
squapi.arm:new(Torso.Arm_L, 0.45, false, false)


-- Leg movement
squapi.leg:new(Pelvis.Leg_R, 0.7, true, false)
squapi.leg:new(Pelvis.Leg_L, 0.7, false, false)
