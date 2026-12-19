
-- Hide vanilla player model and armor
vanilla_model.PLAYER:setVisible(false)
vanilla_model.ARMOR:setVisible(false)
vanilla_model.HELD_ITEMS:setVisible(true)

-- Load SquAPI libraries
local squapi = require("SquAPI")
local squassets = require("SquAssets")

-- Model hierarchy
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
-- EAR AND JESTER HAT PHYSICS
--------------------------------------------------

local leftParts = {
    Head.Ear_L,
    Head.Ear_L.jesterhat1,
    Head.Ear_L.jesterhat1.physBoob,
    Head.Ear_L.jesterhat1.physBoob.physBoneRope2,
    Head.Ear_L.jesterhat1.physBoob.physBoneRope2.physBoneRope3,
    Head.Ear_L.jesterhat1.physBoob.physBoneRope2.physBoneRope3.physBoneRope4,
    Head.Ear_L.jesterhat1.physBoob.physBoneRope2.physBoneRope3.physBoneRope4.physBoneRope5,
    Head.Ear_L.jesterhat1.physBoob.physBoneRope2.physBoneRope3.physBoneRope4.physBoneRope5.physBoneRope6
}

local rightParts = {
    Head.Ear_R,
    Head.Ear_R.jesterhat2,
    Head.Ear_R.jesterhat2.physBoob2,
    Head.Ear_R.jesterhat2.physBoob2.physBoneRope7,
    Head.Ear_R.jesterhat2.physBoob2.physBoneRope7.physBoneRope8,
    Head.Ear_R.jesterhat2.physBoob2.physBoneRope7.physBoneRope8.physBoneRope9,
    Head.Ear_R.jesterhat2.physBoob2.physBoneRope7.physBoneRope8.physBoneRope9.physBoneRope10,
    Head.Ear_R.jesterhat2.physBoob2.physBoneRope7.physBoneRope8.physBoneRope9.physBoneRope10.physBoneRope11
}

-- Each successive section bends more than the one before it.
local bendStrength = {
    1.0,
    0.35,
    0.65,
    0.85,
    1.0,
    1.15,
    1.3,
    1.45
}

local function makeSpring()
    return {pos = 0, vel = 0}
end

local function makeEar(parts)
    local result = {}

    for i = 1, #parts do
        result[i] = {
            part = parts[i],
            x = makeSpring(),
            y = makeSpring(),
            z = makeSpring()
        }
    end

    return result
end

local leftEar = makeEar(leftParts)
local rightEar = makeEar(rightParts)

-- Physics tuning
local stiffness = 0.12
local damping = 0.82

local function updateSpring(spring, target)
    spring.vel = spring.vel + (target - spring.pos) * stiffness
    spring.vel = spring.vel * damping
    spring.pos = spring.pos + spring.vel
end

--------------------------------------------------
-- PHYSICS UPDATE
--------------------------------------------------

events.TICK:register(function()
    local forward = squassets.forwardVel()
    local sideways = squassets.sideVel()
    local vertical = squassets.verticalVel()

    -- Main ear movement
    local pitch = -forward * 24 - vertical * 6
    local tilt = sideways * 15
    local roll = sideways * 9

    for i = 1, #leftEar do
        local strength = bendStrength[i]
        local left = leftEar[i]
        local right = rightEar[i]

        -- Left side
        updateSpring(left.x, pitch * strength)
        updateSpring(left.y, tilt * strength)
        updateSpring(left.z, roll * strength)

        -- Right side mirrors sideways movement
        updateSpring(right.x, pitch * strength)
        updateSpring(right.y, -tilt * strength)
        updateSpring(right.z, -roll * strength)

        left.part:setOffsetRot(
            left.x.pos,
            left.y.pos,
            left.z.pos
        )

        right.part:setOffsetRot(
            right.x.pos,
            right.y.pos,
            right.z.pos
        )
    end
end)
