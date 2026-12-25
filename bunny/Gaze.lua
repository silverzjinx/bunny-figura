local function assert(v,message,level)
 return v or error(message or"Assertion failed!",(level or 1)+1)
end
local randomMetatable={__call=
function(self,
 a,
 b)
 local v=math.sin(self.seed)*43758.5453123
 local num=v-math.floor(v)
 self.seed=math.floor(num*((2^31)-1))
 return a and math.floor(math.lerp(b and a or 1,
  b or a,
  num))or num
end
,
 }
local random={}
function random.new(seed)
 return setmetatable({seed=seed or 0,
  },randomMetatable)
end
local avatarUUIDInt=client.uuidToIntArray(avatar:getUUID())
local uuidRng=random.new(avatarUUIDInt)
local function drawLine(a,b)
 particles["minecraft:end_rod"]:setPos(math.lerp(a,b,math.random())):setLifetime(math.round((a-b):length())):setScale(0.25):spawn()
 particles["minecraft:end_rod"]:setPos(b):setLifetime(1):setScale(0.5):setColor(vectors.hexToRGB("#fc6c85")):spawn()
end
local function newUUID(rng)
 local ints={}
 for _=1,4 do
   table.insert(ints,rng(-2147483648,2147483647))
 end
 return client.intUUIDToString(table.unpack(ints))
end
local vec_i=figuraMetatables.Vector3.__index
local primaryGaze
local function getHeadPos(self)
 return(self.eyePivot or self.head):partToWorldMatrix():apply()
end
local function getHeadRot(head)
 local headMat=head:partToWorldMatrix()
 if headMat.v11~=headMat.v11 then
  return vec(0,0,0)
 end
 local dir=headMat:applyDir(0,0,-1)
 return vec(math.atan2(dir.y,dir.xz:length()),math.atan2(dir.x,dir.z),0):toDeg():mul(-1,-1,1)
end
local function getEyePos(entity)
 local vecSuccess,eyeOffset=pcall(vec_i,entity:getVariable().eyePos,"xyz")
 return entity:getPos():add(0,entity:getEyeHeight(),0):add(vecSuccess and eyeOffset or nil)
end
local function getTargetPos(target)
 return target and target.getUUID and getEyePos(target)or target
end
local function getEyeDir(self,pos,particle)
 local eyePos,headRot
 if self and self.head then
   eyePos=getHeadPos(self)
  headRot=getHeadRot(self.head)
 else
  eyePos=getEyePos(player)
  headRot=player:getRot().xy_
 end
 local zFlip=math.sign((headRot.y+90)%360-180)
 local targetDir=(pos-eyePos):normalize()
 local eyeDir=matrices.mat4():rotate(headRot:mul(zFlip,1)):apply(targetDir)
 local x,y,z=eyeDir:unpack()
 x=z<0
 and(x<=0 and 1 or-1)or-x
 if particle then
   drawLine(eyePos,pos)
 end
 return x,y,z>0
end
local function isObscured(self,pos)
 local hit=select(2,raycast:block(self.head and getHeadPos(self)or getEyePos(player),pos,"VISUAL"))
 local isBehindWall=(hit-pos):length()>1
 return isBehindWall
end
local viewer=client:getViewer()
local function updateGaze(self,time,isRender)
 if isRender then
  if self.head then
   if self.isPrimary then
     self.head:setRot(vanilla_model.HEAD:getOriginRot())
   end
    self.head:setOffsetRot(math.lerp(self.headRot.old,self.headRot.new,time))
  end
  for _,object in pairs(self.children)do
    object.render(object,time)
  end
 else
  local target=viewer:getVariable("FOXGaze.globalTarget")or self.override
  or(not self.targets.isAction and self.targets.main or self.targets.action)
  self.rng.main.seed=time*self.seed
  local x,y
  local method
  if type(target)~="Vector2"then
   local gazePos=getTargetPos(target)
   if gazePos and time%20==0 and isObscured(self,gazePos)then
    if self.targets.isAction and target==self.targets.action then
      target,self.targets.action=nil,nil
    elseif target==self.targets.main then
      target,self.targets.main=nil,nil
    end
   end
   if target then
     x,y=getEyeDir(self,gazePos,viewer:getVariable("FOXGaze.debugMode"))
    method=target.x and"Blocks"or"Entities"
   else
    local headRot
    if self.head then
      headRot=getHeadRot(self.head).xy
    else
     headRot=((vanilla_model.HEAD:getOriginRot()+180)%360-180).xy
    end
     x,y=vectors.angleToDir(headRot):unpack()
    y=-y
    if self.head then
      x,y=-x,-y
    end
    method="Direction"
   end
  else
    x,y=target:unpack()
   method="Direction"
  end
  local s=self.config.turnStrength self.headRot.target=self.config["face"..method]and vec(y*s,-x*s,0)or vec(0,0,0)
  self.headRot.old=self.headRot.new self.headRot.new=math.lerp(self.headRot.old,self.headRot.target,1-self.config.turnDampen)
  for _,object in pairs(self.children)do
    object.tick(object,-x,y,time)
  end
 end
end
local function blockGaze(self,lookDir)
 local lookOffset=vec(self.rng.main(100)-50,self.rng.main(100)-50)
 local lookRot=vectors.rotateAroundAxis(lookOffset.x,lookDir,vec(1,0,0))
 lookRot=vectors.rotateAroundAxis(lookOffset.y,lookRot,vec(0,1,0))
 local eyePos=self.head and getHeadPos(self)or getEyePos(player)
 local _,pos=raycast:block(eyePos,lookRot*50+eyePos,"VISUAL")
 return pos
end
local viewRange=vec(4,4,4)
local function entityGaze(_,lookDir)
 local seenEntities={}
 local playerPos=player:getPos()
 local viewCenter=playerPos+lookDir*4
 local entities=world.getEntities(viewCenter-viewRange,viewCenter+viewRange)
 if#entities>20 then
  return seenEntities
 end
 for _,entity in pairs(entities)do
  if player~=entity then
   local pos=entity:getPos()
   local distance=(pos-playerPos):length()
   local speedMod=(entity:getVelocity():length()+1)*1000 table.insert(seenEntities,{lookChance=20/distance*speedMod,
    entity=entity,
    })
  end
 end
 return seenEntities
end
local function pullRandomEntity(self,seenEntities,rarityCount)
 local count=0
 for _,seenEntity in ipairs(seenEntities)do
   count=count+seenEntity.lookChance
  if count>=self.rng.main(rarityCount)then
   return seenEntity.entity
  end
 end
end
local soundQueue
function events.on_play_sound(sound,pos,volume)
 soundQueue={sound,
  pos,
  volume,
  world.getTime()}
end
local function soundGaze(self,sound,pos,volume)
 if self.config.soundInterest<=0 then
  return
 end
 if string.find(sound,"step")then
  return
 end
 local distance=(player:getPos()-pos):length()
 if distance<1 or self.rng.main(100)>=self.config.soundInterest*200/distance*volume then
  return
 end
  self.cooldowns.gaze=self.config.gazeCooldown self.targets.main=pos
 soundQueue=nil
 return true
end
local damageQueue
function events.damage(_,attacker)
 damageQueue={attacker,
  world.getTime()}
end
local function damageGaze(self,attacker)
 self.cooldowns.gaze=self.config.gazeCooldown self.targets.main=attacker
 damageQueue=nil
end
local chatQueue
function pings.chatGaze(chatterName)
 chatQueue={chatterName,
  world.getTime()}
end
local function chatGaze(self,chatterName)
 if self.config.socialInterest<=0 then
  return
 end
 if self.rng.main(100)>(self.config.socialInterest*100)then
  return
 end
  self.cooldowns.gaze=self.config.gazeCooldown self.targets.main=world.getPlayers()[chatterName]
 chatQueue=nil
 return true
end
function events.chat_receive_message(_,json)
 if not player:isLoaded()then
  return
 end
 json=parseJson(json)
 if not json.with then
  return
 end
 local chatterName=json.with[1]
 local chatter=world.getPlayers()[chatterName]
 if not chatter or chatter==player
 or(player:getPos()-chatter:getPos()):length()>5 then
  return
 end
 local visible=select(3,getEyeDir(nil,getEyePos(chatter)))
 if not visible then
  return
 end
  pings.chatGaze(chatterName)
end
local function gazeController(self,time)
 self.rng.main.seed=math.floor(time/10)*10*self.seed
 self.shouldBlink=time%self.config.blinkFrequency==0 and self.rng.main(100)<5
 if not self.config.doRandomGaze then
  return
 end
 if self.cooldowns.gaze>0 then
   self.cooldowns.gaze=self.cooldowns.gaze-1
 end
 if self.cooldowns.gaze<=0 then
  if soundQueue then
   if soundGaze(self,table.unpack(soundQueue))then
    return
   end
  end
  if damageQueue then
    damageGaze(self,table.unpack(damageQueue))
   return
  end
  if chatQueue then
   if chatGaze(self,table.unpack(chatQueue))then
    return
   end
  end
 end
 if time%self.config.lookInterval~=0 or self.rng.main(100)>=(self.config.lookChance*100)then
  return
 end
  self.rng.main.seed=time*self.seed
 local lookDir=player:getLookDir()
 local seenEntities=entityGaze(self,lookDir)
 if self.config.socialInterest>0 and#seenEntities~=0 and self.rng.main(100)<(self.config.socialInterest*100)then
  local rarityCount=0
  for _,v in pairs(seenEntities)do
    rarityCount=rarityCount+v.lookChance
  end
   self.targets.main=pullRandomEntity(self,seenEntities,rarityCount)
  if self.targets.main and isObscured(self,getTargetPos(self.targets.main))then
    self.targets.main=blockGaze(self,lookDir)
  end
 else
   self.targets.main=blockGaze(self,lookDir)
 end
end
local gazes={}
local running=false
local function tick()
 local time=world.getTime()
 for _,self in pairs(gazes)do
  if self.enabled then
   if self.cooldowns.action>0 then
     self.cooldowns.action=self.cooldowns.action-1
   end
   if time%5==0 and self.cooldowns.action<=0 then
     self.targets.isAction=false
    local targetEntity=player:getTargetedEntity()
    if player:getVelocity().x_z:length()>0.25 or player:getSwingTime()~=0 or targetEntity then
      self.cooldowns.action=self.config.actionCooldown self.targets.action=targetEntity self.targets.isAction=true
    end
   end
   gazeController(self,time)
   self(time)
  end
 end
 if soundQueue
 and(time-soundQueue[4])>=60 then
   soundQueue=nil
 end
 if damageQueue
 and(time-damageQueue[2])>=60 then
   damageQueue=nil
 end
 if chatQueue
 and(time-chatQueue[2])>=60 then
   chatQueue=nil
 end
 if not primaryGaze then
  return
 end
  primaryGaze.headRot.old=primaryGaze.headRot.new primaryGaze.headRot.new=math.lerp(primaryGaze.headRot.old,primaryGaze.headRot.target,
  1-primaryGaze.config.turnDampen)
end
local function render(delta)
 for _,self in pairs(gazes)do
  if self.enabled then
    self(delta,true)
  end
 end
 if not primaryGaze then
  return
 end
  vanilla_model.HEAD:setOffsetRot(math.lerp(primaryGaze.headRot.old,primaryGaze.headRot.new,delta))
end
local generic={}
function generic:enable()
 self.enabled=true
 return self
end
function generic:disable()
 self.enabled=false
 return self
end
function generic:setEnabled(enabled)
 self.enabled=enabled
 return self
end
function generic:remove()
 self.parent.children[self.uuid]=nil
end
function generic:getUUID()
 return self.uuid
end
local eye={}
local eyeMeta={__type="FOXGaze.Eye",
 __index=
function(_,
 key)
 return eye[key]or generic[key]
end
,
 }
function eye:tick(x,y)
 if not self.enabled then
  return self
 end
 x=-x
 local eyeX=x<0 and x*self.right or x*self.left
 local eyeY=y<0 and y*self.down or y*self.up self.lerp.old=self.lerp.new self.lerp.new=self.side and vec(0,eyeY,eyeX)or vec(eyeX,
  eyeY,0)
 return self
end
function eye:render(delta)
 if not self.enabled then
  return self
 end
  self.element:setPos(math.lerp(self.lerp.old,self.lerp.new,delta))
 return self
end
function eye:zero()
 self.element:setPos()
 return self
end
local anim={}
local animMeta={__type="FOXGaze.Animation",
 __index=
function(_,
 key)
 return anim[key]or generic[key]
end
,
 }
function anim:tick(x,y)
 if not self.enabled then
  return self
 end
  self.lerp.old=self.lerp.new self.lerp.new=math.lerp(self.lerp.old,vec(x,-y),1-self.dampen)
 return self
end
function anim:render(delta)
 if not self.enabled then
  return self
 end
 local x,y=math.lerp(self.lerp.old,self.lerp.new,delta):add(1,1):div(2,2):unpack()
 self.horizontal:setTime(x)
 self.vertical:setTime(y)
 return self
end
function anim:zero()
 self.horizontal:setTime(0.5)
 self.vertical:setTime(0.5)
 return self
end
function anim:enable()
 if self.enabled then
  return self
 end
  self.horizontal:play():pause()
 self.vertical:play():pause()
 self.enabled=true
 return self
end
function anim:disable()
 if not self.enabled then
  return self
 end
  self.horizontal:stop()
 self.vertical:stop()
 self.enabled=false
 return self
end
function anim:setEnabled(enabled)
 if self.enabled==enabled then
  return self
 end
 if enabled then
   self.horizontal:play():pause()
  self.vertical:play():pause()
 else
   self.horizontal:stop()
  self.vertical:stop()
 end
 self.enabled=enabled
 return self
end
local uv={}
local uvMeta={__type="FOXGaze.Animation",
 __index=
function(_,
 key)
 return uv[key]or generic[key]
end
,
 }
function uv:tick(x,y)
 if not self.enabled then
  return self
 end
 local UV=vec(math.round(x),math.round(-y)):div(3,3)
 self.element:setUV(UV)
 return self
end
function uv:render()
 return self
end
function uv:zero()
 self.element:setUV()
 return self
end
local blink={}
local blinkMeta={__type="FOXGaze.Blink",
 __index=
function(_,
 key)
 return blink[key]or generic[key]
end
,
 }
function blink:tick()
 if not(self.enabled and self.parent.shouldBlink)or player:getPose()=="SLEEPING"then
  return self
 end
  self.animation:play()
 return self
end
function blink:render()
 return self
end
function blink:zero()
 self.animation:stop()
 return self
end
local gaze={}
local gazeMeta={__type="FOXGaze",
 __index=
function(_,
 key)
 return gaze[key]or generic[key]
end
,
 __call=updateGaze,
 }
function gaze:newEye(element,left,right,up,down,side)
 assert(type(element)=="ModelPart","ModelPart expected!",2)
 local uuid=newUUID(self.rng.uuid)
 assert(not self.children[uuid],"UUID collision occured!",2)
 local object=setmetatable({enabled=true,
  uuid=uuid,
  parent=self,
  element=element,
  left=left or 0.25,
  right=right or 1.25,
  up=up or 0.5,
  down=down or 0.5,
  side=side,
  lerp={old=vec(0,
  0,
  0),
  new=vec(0,
  0,
  0)},
  },eyeMeta)
 self.children[object.uuid]=object
 return object
end
function gaze:newAnim(horizontal,vertical,dampen)
 local check=(horizontal and horizontal.play)and(vertical and vertical.play)
 assert(check,"Illegal arguments! Expected 2 animations!",2)
 horizontal:play():pause():setTime(0.5)
 vertical:play():pause():setTime(0.5)
 local uuid=newUUID(self.rng.uuid)
 assert(not self.children[uuid],"UUID collision occured!",2)
 local object=setmetatable({enabled=true,
  uuid=uuid,
  parent=self,
  horizontal=horizontal,
  vertical=vertical,
  dampen=dampen or 0,
  lerp={old=vec(0,
  0),
  new=vec(0,
  0)},
  },animMeta)
 self.children[object.uuid]=object
 return object
end
function gaze:newUV(element)
 assert(type(element)=="ModelPart","ModelPart expected!",2)
 local uuid=newUUID(self.rng.uuid)
 assert(not self.children[uuid],"UUID collision occured!",2)
 local object=setmetatable({enabled=true,
  uuid=uuid,
  parent=self,
  element=element,
  },uvMeta)
 self.children[object.uuid]=object
 return object
end
function gaze:newBlink(animation)
 assert(type(animation)=="Animation","Blink animation expected!",2)
 local uuid=newUUID(self.rng.uuid)
 assert(not self.children[uuid],"UUID collision occured!",2)
 local object=setmetatable({enabled=true,
  uuid=uuid,
  parent=self,
  animation=animation,
  },blinkMeta)
 self.children[object.uuid]=object
 return object
end
function gaze:setTargetOverride(target)
 self.override=target
 return self
end
function gaze:getTarget()
 return self.targets.main
end
function gaze:getTargetOverride()
 return self.targets.override
end
function gaze:zero()
 self.targets.main=nil self.targets.action=nil self.headRot.target=vec(0,0,0)
 for _,object in pairs(self.children)do
   object:zero()
 end
 return self
end
function gaze:remove()
 gazes[self.uuid]=nil
 if#gazes>0 then
  return
 end
 running=false events.tick:remove(tick)
 events.render:remove(render)
end
function gaze:setAsPrimary()
 primaryGaze.isPrimary=false
 self.isPrimary=true
 primaryGaze=self
 return self
end
local api={}
function api:newGaze(head,eyePivot)
 local objectUUID=newUUID(uuidRng)
 assert(not gazes[objectUUID],"UUID collision occured!",2)
 local objectUUIDInt=client.uuidToIntArray(objectUUID)
 local objectSeed=objectUUIDInt%2048+1
 if not running then
   running=true events.tick:register(tick)
  events.render:register(render)
 end
 local object=setmetatable({enabled=true,
  uuid=objectUUID,
  isPrimary=not primaryGaze,
  head=head,
  eyePivot=eyePivot,
  headRot={target=vec(0,
  0,
  0),
  old=vec(0,
  0,
  0),
  new=vec(0,
  0,
  0),
  },
  targets={main=nil,
  override=nil,
  action=nil,
  isAction=false,
  },
  rng={main=random.new(),
  uuid=random.new(objectUUIDInt),
  },
  cooldowns={gaze=0,
  action=0,
  },
  shouldBlink=false,
  config={socialInterest=0.8,
  soundInterest=0.5,
  gazeCooldown=20,
  actionCooldown=100,
  lookInterval=5,
  lookChance=0.1,
  blinkFrequency=7,
  turnStrength=22.5,
  turnDampen=0.7,
  faceEntities=true,
  faceBlocks=false,
  faceDirection=false,
  doRandomGaze=true,
  },
  children={},
  seed=objectSeed,
  },gazeMeta)
 primaryGaze=object.isPrimary and object or primaryGaze gazes[objectUUID]=object
 return object
end
function api:setGlobalTargetOverride(target)
 avatar:store("FOXGaze.globalTarget",target)
 return self
end
function api:getGlobalTargetOverride()
 return viewer:getVariable("FOXGaze.globalTarget")
end
function api:debugMode(enabled)
 avatar:store("FOXGaze.debugMode",enabled)
 return self
end
function api:unsetPrimary()
 primaryGaze.isPrimary=false
 primaryGaze=nil
 return self
end
local _NAME="Gaze"
local _VER="1.0.0"
local _BRANCH="main"_FOX=_FOX or{}
_FOX[_NAME]={name=_NAME,
 ver=_VER,
 branch=_BRANCH}
avatar:store("FOXLib",_FOX)
return api
