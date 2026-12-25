local squassets
local assetPath="./SquAssets"
if pcall(require,assetPath)then
  squassets=require(assetPath)
end
assert(squassets,"§4The smoothHead module requires SquAssets, which was not found!§c")
local smoothHead={}
smoothHead.all={}
function smoothHead:new(element,strength,tilt,speed,keepOriginalHeadPos,fixPortrait,animStraightenList,straightenMultiplier,
 straightenSpeed,blendToConsiderStopped)
 local self=setmetatable({},{__index=smoothHead})
 if type(element)=="ModelPart"then
   assert(element,"§4Your model path for smoothHead is incorrect.§c")
  element={element}
 end
 for i=1,#element do
   assert(element[i]:getType()=="GROUP","§4The head element at position "..i.." of the table is not a group. The head elements need to be groups that are nested inside one another to function properly.§c")
  assert(element[i],"§4The head segment at position "..i.." is incorrect.§c")
  element[i]:setParentType("NONE")
 end
 self.element=element
 self.strength=strength or 1
 if type(self.strength)=="number"then
  local strengthDiv=self.strength/#element
  self.strength={}
  for i=1,#element do
    self.strength[i]=strengthDiv
  end
 end
 self.tilt=tilt or 0.1
 self.speed=(speed or 1)
 if keepOriginalHeadPos==nil then
   keepOriginalHeadPos=true
 end
 self.keepOriginalHeadPos=keepOriginalHeadPos
 self.animStraightenList=animStraightenList
 self.straightenMultiplier=straightenMultiplier or 0.5
 self.straightenSpeed=straightenSpeed or 0.5
 self.blendToConsiderStopped=blendToConsiderStopped or 0.1
 self.currentStraightenMultiplier=1
 if fixPortrait==nil then
   fixPortrait=true
 end
 if fixPortrait then
  if type(element)=="table"then
   for _,part in ipairs(element)do
    if squassets.caseInsensitiveFind(part,"head")then
      part:copy("_squapi-portrait"):moveTo(models):setParentType("Portrait"):setPos(-part:getPivot())
     break
    end
   end
  elseif type(element)=="ModelPart"and element:getType()=="GROUP"then
   if squassets.caseInsensitiveFind(element,"head")then
     element:copy("_squapi-portrait"):moveTo(models):setParentType("Portrait"):setPos(-element:getPivot())
   end
  end
 end
 self.rot={}
 self.rotOld={}
 for i in ipairs(self.element)do
   self.rot[i]=vec(0,0,0)
  self.rotOld[i]=vec(0,0,0)
 end
 self.enabled=true table.insert(smoothHead.all,self)
 return self
end
function smoothHead:setOffset(xRot,yRot,zRot)
 self.offset=vec(xRot,yRot,zRot)
 return self
end
function smoothHead:disable()
 self.enabled=false
 return self
end
function smoothHead:enable()
 self.enabled=true
 return self
end
function smoothHead:toggle()
 self.enabled=not self.enabled
 return self
end
function smoothHead:setEnabled(bool)
 self.enabled=bool or false
 return self
end
function smoothHead:zero()
 for _,v in ipairs(self.element)do
   v:setPos(0,0,0)
  v:setOffsetRot(0,0,0)
  self.headRot=vec(0,0,0)
 end
 return self
end
function smoothHead:tick()
 if self.animStraightenList then
  local strengthMultiplier=1
  for _,v in ipairs(self.animStraightenList)do
   if v:isPlaying()and v:getBlend()>self.blendToConsiderStopped then
     strengthMultiplier=self.straightenMultiplier
    break
   end
  end
  self.currentStraightenMultiplier=math.lerp(self.currentStraightenMultiplier,strengthMultiplier,self.straightenSpeed)
 end
 for i in ipairs(self.element)do
   self.rotOld[i]=self.rot[i]
 end
 if self.enabled then
  local vanillaHeadRot=squassets.getHeadRot():add(vanilla_model.HEAD:getOffsetRot())
  local function clampAngle(value,limit)
   return math.max(-limit,math.min(limit,value))
  end
  vanillaHeadRot=vec(clampAngle(vanillaHeadRot.x,20),clampAngle(vanillaHeadRot.y,35),clampAngle(vanillaHeadRot.z,8))
  for i in ipairs(self.element)do
    self.rot[i]=math.lerp(self.rot[i],(vanillaHeadRot+vanillaHeadRot.__y*self.tilt)*self.strength[i]*self.currentStraightenMultiplier,
    self.speed)
  end
 end
end
function smoothHead:render(dt,context)
 if self.enabled then
  for i,element in ipairs(self.element)do
    element:setOffsetRot(math.lerp(self.rotOld[i],self.rot[i],dt))
   if renderer:isFirstPerson()and context=="RENDER"then
     self.element[i]:setVisible(false)
   else
     self.element[i]:setVisible(true)
   end
  end
  if self.keepOriginalHeadPos then
    self.element[type(self.keepOriginalHeadPos)=="number"and self.keepOriginalHeadPos or#self.element]:setPos(-vanilla_model.HEAD:getOriginPos())
  end
 end
end
return smoothHead
