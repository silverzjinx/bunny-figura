local M={}
local function clamp(value,minimum,maximum)
 return math.max(minimum,math.min(maximum,value))
end
function M.makeCardTrickArrangement(seed)
 local rngState=math.floor(math.abs(tonumber(seed)or 1))%2147483647
 if rngState==0 then
   rngState=1
 end
 local function roll(maximum)
  rngState=(rngState*48271)%2147483647
  return(rngState%maximum)+1
 end
 local faces={3,
  roll(2),
  roll(2)}
 for i=3,2,-1 do
  local j=roll(i)
  faces[i],faces[j]=faces[j],faces[i]
 end
 local slots={1,
  2,
  3}
 for i=3,2,-1 do
  local j=roll(i)
  slots[i],slots[j]=slots[j],slots[i]
 end
 return faces,slots
end
function M.createJesterEmoteController(state,MusicBox,resetMusicPlayback,disableBurrow,disableSit)
 return
 function(emote,enabled,cardSeed)
  if emote=="hop"then
    state.gestureType=enabled and 3
   or(state.gestureType==3 and 0 or state.gestureType)
   state.gestureTimer=0
   return
  end
  if emote=="juggle"then
    state.gestureType=enabled and 2
   or(state.gestureType==2 and 0 or state.gestureType)
   state.gestureTimer=0
   return
  end
  local durations={bow=48,
   tumble=78,
   cards=420,
   music_box=480}
  local types={bow=1,
   tumble=4,
   cards=5,
   music_box=10}
  if emote=="stop"then
    state.gestureType=0
   state.gestureTimer=0
   MusicBox.lastCue=0
   MusicBox.scarePlayed=false
   return
  end
  state.gestureType=types[emote]or 0
  state.gestureDuration=durations[emote]or 1
  state.gestureTimer=state.gestureDuration
  state.lastCardSoundCue=-1
  if emote=="cards"then
    state.cardFaceOrder,state.cardFinalSlots=M.makeCardTrickArrangement(cardSeed)
  elseif emote=="music_box"then
    disableBurrow()
   disableSit()
   state.ballTrickBlend=0
   state.ballJumpAge=-1
   state.ballJumpLocked=false
   state.musicTrack=5
   resetMusicPlayback()
   MusicBox.lastCue=0
   MusicBox.scarePlayed=false
  end
 end
end
function M.easeBox(value)
 value=clamp(value,0,1)
 return value*value*(3-2*value)
end
function M.blendNumeric(fromValue,targetValue,amountValue)
 local from=tonumber(fromValue)or 0
 local target=tonumber(targetValue)or 0
 local amount=tonumber(amountValue)or 0
 if amount<0 then
   amount=0
 elseif amount>1 then
   amount=1
 end
 return from+(target-from)*amount
end
function M.renderFloatingCard(card,i,ticks,cardFaceOrder)
 local floatPhase=ticks*0.055+i*1.55
 local floatScale=0.30
 local floatRoll=(i-2)*6+math.sin(floatPhase*0.7)*2.0
 local floatX=(i-2)*11.0+math.sin(floatPhase)*0.45
 local floatY=40.5+math.sin(floatPhase*1.1)*0.48
 local halfWidth=8*floatScale
 local halfHeight=12*floatScale
 local rollRad=math.rad(floatRoll)
 local anchorX=floatX+halfWidth*math.cos(rollRad)-halfHeight*math.sin(rollRad)
 local anchorY=floatY+halfWidth*math.sin(rollRad)+halfHeight*math.cos(rollRad)
 card.front:setUVPixels((cardFaceOrder[i]-1)*16,0)
 card.front:setVisible(true)
 card.front:setPos(anchorX,anchorY,-7.25+(i-2)*0.05)
 card.front:setRot(0,0,floatRoll)
 card.front:setScale(floatScale,floatScale,1)
 card.back:setVisible(false)
end
function M.updateBunnyEars(state,leftFlex,rightFlex,burrowBlend,idleBlend,ballSitBlend,juggle,bow,tumble,flip,gestureProgress,
 sitPose)
 local idleEarFidget=(math.sin(state.ticks*0.038)*0.65+math.sin(state.ticks*0.015+1.7)*0.35)*idleBlend+math.sin(state.ticks*0.24)*1.15*burrowBlend
 for i=1,5 do
  local phase=state.ticks*0.085-i*0.55
  local idle=math.sin(phase)*0.35+idleEarFidget*(1-i*0.08)
  local idle2=math.sin(phase+0.75)*0.35+idleEarFidget*(0.75-i*0.06)
  leftFlex[i]:setOffsetRot(vec(state.leftEarX[i]+idle,0,state.leftEarZ[i]))
  rightFlex[i]:setOffsetRot(vec(state.rightEarX[i]+idle2,0,state.rightEarZ[i]))
 end
 local leftSitTwitch=math.sin(state.ticks*0.17)*2.2*ballSitBlend
 local rightSitTwitch=math.sin(state.ticks*0.17+1.15)*2.6*ballSitBlend
 local leftEarPhase=state.ticks*0.085-0.55
 local rightEarPhase=leftEarPhase+0.75
 local leftEarIdle=math.sin(leftEarPhase)*0.35+idleEarFidget*0.92
 local rightEarIdle=math.sin(rightEarPhase)*0.35+idleEarFidget*0.69 leftFlex[1]:setOffsetRot(vec(state.leftEarX[1]+leftEarIdle+juggle*2-bow*1.5+tumble*2+flip*math.sin(gestureProgress*math.pi*4)*13+leftSitTwitch+sitPose*4,
  0,state.leftEarZ[1]-juggle*3-flip*10-leftSitTwitch*0.55-sitPose*2))
 rightFlex[1]:setOffsetRot(vec(state.rightEarX[1]+rightEarIdle+juggle*2-bow*1.5+tumble*2-flip*math.sin(gestureProgress*math.pi*4+0.8)*13+rightSitTwitch+sitPose*4,
  0,state.rightEarZ[1]+juggle*3+flip*10+rightSitTwitch*0.55+sitPose*2))
end
return M
