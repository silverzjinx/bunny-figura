
local Head = models.model.Morrowbells.Pelvis.Torso.Rabbit_Head

local rope2 = Head.Ear_L.jesterhat1.physBoob.physBoneRope2
local rope3 = rope2.physBoneRope3

local timer = 0

events.TICK:register(function()
    timer = timer + 1

    local movement = math.sin(timer * 0.08) * 12

    rope2:setOffsetRot(movement * 0.5, 0, 0)
    rope3:setOffsetRot(movement, 0, 0)
end)
