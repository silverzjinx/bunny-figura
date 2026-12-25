local squapi={}
squapi.autoFunctionUpdates=true
local modulesPath="./SquAPI_modules"
local moduleNames={arm=true,
 animateTexture=true,
 bewb=true,
 bounceWalk=true,
 crouch=true,
 ear=true,
 eye=true,
 FPHand=true,
 hoverPoint=true,
 leg=true,
 randimation=true,
 smoothHead=true,
 tail=true,
 taur=true,
 squishy=true,
 }
local tick={}
local render={}
for moduleName in pairs(moduleNames)do
 local script=modulesPath.."."..moduleName
 if pcall(require,script)then
  local module=require(script)
  squapi[moduleName]=module
  if type(module)=="table"then
   if module.tick then
     table.insert(tick,module)
   end
   if module.render then
     table.insert(render,module)
   end
  end
 end
end
if squapi.autoFunctionUpdates then
 function events.tick()
  for _,v in ipairs(tick)do
   for _,object in ipairs(v.all)do
     object:tick()
   end
  end
 end
 function events.render(dt,context)
  for _,v in ipairs(render)do
   for _,object in ipairs(v.all)do
     object:render(dt,context)
   end
  end
 end
end
return setmetatable(squapi,{__index=
function(_,
 k)
 if moduleNames[k]then
  local url="https://github.com/MrSirSquishy/SquishyAPI/blob/main/SquAPI_modules/"..k..".lua\n\n"printJson(toJson{{text=url,
   color="blue",
   underlined=true,
   clickEvent={action="open_url",
   value=url,
   },
   }})
  error('§4Tried to access a module that wasn\'t installed! Modules must be installed in a "SquAPI_modules" folder next to SquAPI.lua!§c ',
   2)
 else
  return nil
 end
end
,
 })
