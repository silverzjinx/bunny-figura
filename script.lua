
-- Hide vanilla player model and armor
vanilla_model.PLAYER:setVisible(false)
vanilla_model.ARMOR:setVisible(false)

-- Keep held items visible
vanilla_model.HELD_ITEMS:setVisible(true)

-- Load animation libraries
local EZAnims = require("EZAnims")
local squapi = require("SquAPI")
local squassets = require("SquAssets")

-- Model hierarchy
local Root = models.model.Morrowbells
local Pelvis = Root.Pelvis
local Torso = Pelvis.Torso
local Head = Torso.Rabbit_Head

-- Head tracking
squapi.smoothHead:new(
    {Head},
    1,
    0.1,
    1,
    false
)

--------------------------------------------------
-- CUSTOM EAR PHYSICS
--------------------------------------------------

local leftEar = Head.Ear_L
local rightEar = Head.Ear_R

local function makeSpring()
    return {
        pos = 0,
        vel = 0
    }
end

local ears = {
    left = {
        x = makeSpring(),
        y = makeSpring(),
        z = makeSpring()
    },
    right = {
        x = makeSpring(),
        y = makeSpring(),
        z = makeSpring()
    }
}

local stiffness = 0.16
local damping = 0.78

local function updateSpring(spring, target)
    spring.vel = spring.vel + (target - spring.pos) * stiffness
    spring.vel = spring.vel * damping
    spring.pos = spring.pos + spring.vel
end

events.TICK:register(function()
    local forward = squassets.forwardVel()
    local sideways = squassets.sideVel()
    local vertical = squassets.verticalVel()

    -- Gentle movement-based ear targets
    local pitch = -forward * 35 - vertical * 9
    local tilt = sideways * 22
    local roll = sideways * 12

    -- Left ear
    updateSpring(ears.left.x, pitch)
    updateSpring(ears.left.y, tilt)
    updateSpring(ears.left.z, roll)

    -- Right ear mirrors the sideways movement
    updateSpring(ears.right.x, pitch)
    updateSpring(ears.right.y, -tilt)
    updateSpring(ears.right.z, -roll)

    leftEar:setOffsetRot(
        ears.left.x.pos,
        ears.left.y.pos,
        ears.left.z.pos
    )

    rightEar:setOffsetRot(
        ears.right.x.pos,
        ears.right.y.pos,
        ears.right.z.pos
    )
end)

--------------------------------------------------
-- BODY MOVEMENT
--------------------------------------------------

squapi.bounceWalk:new(
    Pelvis,
    0.4
)

-- Arm movement
squapi.arm:new(Torso.Arm_R, 0.45, true, false)
squapi.arm:new(Torso.Arm_L, 0.45, false, false)

-- Leg movement
squapi.leg:new(Pelvis.Leg_R, 0.7, true, false)
squapi.leg:new(Pelvis.Leg_L, 0.7, false, false)
