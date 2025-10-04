--[[
 .--..--..--..--..--..--..--..--..--..--..--..--..--..--..--. 
/ .. \.. \.. \.. \.. \.. \.. \.. \.. \.. \.. \.. \.. \.. \.. \
\ \/\ `'\ `'\ `'\ `'\ `'\ `'\ `'\ `'\ `'\ `'\ `'\ `'\ `'\ \/ /
 \/ /`--'`--'`--'`--'`--'`--'`--'`--'`--'`--'`--'`--'`--'\/ / 
 / /\                                                    / /\ 
/ /\ \      _  _____ ___  __  __   _   _ _   _ ____     / /\ \
\ \/ /     / \|_   _/ _ \|  \/  | | | | | | | | __ )    \ \/ /
 \/ /     / _ \ | || | | | |\/| | | |_| | | | |  _ \     \/ / 
 / /\    / ___ \| || |_| | |  | | |  _  | |_| | |_) |    / /\ 
/ /\ \  /_/   \_\_| \___/|_|  |_| |_| |_|\___/|____/    / /\ \
\ \/ /                                                  \ \/ /
 \/ /                                                    \/ / 
 / /\.--..--..--..--..--..--..--..--..--..--..--..--..--./ /\ 
/ /\ \.. \.. \.. \.. \.. \.. \.. \.. \.. \.. \.. \.. \.. \/\ \
\ `'\ `'\ `'\ `'\ `'\ `'\ `'\ `'\ `'\ `'\ `'\ `'\ `'\ `'\ `' /
 `--'`--'`--'`--'`--'`--'`--'`--'`--'`--'`--'`--'`--'`--'`--' 
    
    v1.0.0  |  2025-10-04  |  Roblox Endless Tower Auto-Play Script with WindUI
    
    This script is NOT intended to be modified.
    
    Author: xDosHub Team
    Github: https://github.com/yourusername/xDosHub
    Discord: https://discord.gg/your-discord
    License: MIT
]]


local a a={cache={}, load=function(b)if not a.cache[b]then a.cache[b]={c=a[b]()}end return a.cache[b].c end}do function a.a()



local b={}





local c=game:GetService"Players"
local d=game:GetService"ReplicatedStorage"
local e=game:GetService"RunService"
local f=game:GetService"UserInputService"
local g=game:GetService"VirtualUser"
local h=game:GetService"HttpService"

local i=c.LocalPlayer






local j={
Easy="1",
Normal="2",
Hard="3"
}


local k={1,4,2,6,5,3,7}


local l={
['1']={ID='1',eng="Shooting",SkillType='1',Index=1},
['2']={ID='2',eng="Grenade",SkillType='2',Index=2},
['3']={ID='3',eng="Ice Arrow",SkillType='3',Index=3},
['4']={ID='4',eng="Lightning Strike",SkillType='4',Index=4},
['5']={ID='5',eng="Laser Beam",SkillType='5',Index=6},
['6']={ID='6',eng="Tornado",SkillType='6',Index=7},
['7']={ID='7',eng="Rock Car",SkillType='7',Index=5},
}


local m={
["rbxassetid://107571287433626"]="Gold",
["rbxassetid://117871933148749"]="Crystal",
["rbxassetid://80703842125213"]="XP",
}




local n={
CARD_CONTAINER="Assets.SelectCard.Main.MainContainer.Card.Content.CardContainer",
RESULT_FRAME="Assets.Result.Main.Container.Main",
LEVEL_SELECTION="LevelSelection.Main.MainContainer.Difficult.Main.LevelSelectionContainer",
HUD_UI="Assets.HUD.Main.Top.1",
ASSETS="Assets"
}





local o={

selectedMap=nil,
selectedMode=nil,


autoCardSelectEnabled=false,
autoRetryEnabled=false,
autoNextLevelEnabled=false,
exitGameEnabled=false,
antiAfkEnabled=false,
webhookEnabled=false,


webhookUrl="",
priorityOrder=table.clone(k),
cardDelay=1,


sessionReward={},


connections={
idled=nil,
resultFrame=nil,
autoSelect=nil,
windowFocusReleased=nil
},


listeners={}
}





local p={}

function p.getModeNumber(q)
return j[q]or"1"
end

local function emit(q,r)
local s=o.listeners[q]
if not s then return end
for t,u in ipairs(s)do
p.safeCall(u,r)
end
end


function p.safeCall(q,...)
local r,s=pcall(q,...)
if not r then
warn("[GameModule] Error:",s)
return false,s
end
return true,s
end



function p.getGuiPath(q)
local r=string.split(q,".")
local s=i.PlayerGui

for t,u in ipairs(r)do
s=s:FindFirstChild(u)
if not s then
return nil
end
end

return s
end

function p.connectButton(q)
if not q or not typeof(q)=="Instance"then
return false
end

local r={"Activated","MouseButton1Down","MouseButton1Click","MouseButton1Up"}
local s=false

for t,u in ipairs(r)do
local v=q[u]
if v then
local w,x=pcall(getconnections,v)
if w and x then
for y,z in ipairs(x)do
if z.Function then
p.safeCall(z.Function)
s=true
end
end
end
end
end

return s
end





local q={}

function q.autoSelect()

local r={}
for s,t in ipairs(o.priorityOrder)do
local u=l[tostring(t)]
if u and u.eng then
table.insert(r,string.format("%s (%s)",u.eng,tostring(t)))
else
table.insert(r,tostring(t))
end
end


local s=p.getGuiPath(n.CARD_CONTAINER)
if not s then
warn"[GameModule] Card container not found"
return
end

local t={}

for u,v in ipairs(s:GetChildren())do
local w=v:FindFirstChild"Top"
if w then
local x=w:FindFirstChild"DescText"
if x then
local y=tostring(v.Name)
for z,A in pairs(l)do
if tostring(A.SkillType)==y then
table.insert(t,{
index=v.LayoutOrder,
skillType=tostring(A.SkillType),
eng=A.eng
})
break
end
end
end
end
end


table.sort(t,function(u,v)
return u.index<v.index
end)

local u={}
for v,w in ipairs(t)do
local x=w.skillType
if not u[x]or w.index<u[x].index then
u[x]=w
end
end

local v
for w,x in ipairs(o.priorityOrder)do
local y=u[tostring(x)]
if y then
v=y
break
end
end

if not v and#t>0 then
v=t[1]
end

if not v then return end




task.wait(0.1)

local w,x=pcall(function()










local w=d.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.AbilityShopService.RE.Learn

w:FireServer(v.index)

end)

if w then
local y=l[tostring(v.skillType)]
if y then
local z=(function()
local z={}
for A,B in ipairs(t)do
table.insert(z,B.index..". "..B.eng)
end
return z
end)()
print("[GameModule] autoSelect -> Card this Round: "..table.concat(z,", "))
print("[GameModule] autoSelect -> Upgraded: "..v.skillType.." "..y.eng.." at position "..v.index)

emit("game_log",{
type="cards",
cards=z
})
emit("game_log",{
type="upgrade",
skillType=tostring(v.skillType),
name=y.eng,
index=v.index
})
end
else
warn("[GameModule] autoSelect -> FireServer failed:",x)
end
end





local r={}

function r.requestHttp(s)
local t=(syn and syn.request)or http_request or(http and http.request)
if not t then
return false,nil
end

return p.safeCall(t,s)
end

function r.getRobloxThumbnail()
local s,t=r.requestHttp{
Url="https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds="..i.UserId.."&size=100x100&format=Png",
Method="GET",
Headers={["Content-Type"]="application/json"},
}

if s and t and t.StatusCode==200 then
local u,v=p.safeCall(h.JSONDecode,h,t.Body)
if u and v and v.data and v.data[1]and v.data[1].imageUrl then
return v.data[1].imageUrl
end
end

return"https://sky.coflnet.com/logo512.png"
end

function r.getRewards()
local s=p.getGuiPath"Assets.Result.Main.Container.Main.Bottom.1.RewardContainer"
if not s then return{}end

local t={}
for u,v in pairs(s:GetChildren())do
if v:IsA"Frame"and v:FindFirstChild"Container"then
local w=v.Container
if w:FindFirstChild"Icon"and w:FindFirstChild"RewardCount"then
local x=w.Icon.Image
local y=m[x]
if y then
local z=string.gsub(w.RewardCount.Text,"x",""):match"^%s*(.-)%s*$"
if z and z~=""then
local A=tonumber(z)
if A then
t[y]=A
end
end
end
end
end
end
return t
end

function r.updateSessionRewards(s)
for t,u in pairs(s)do
if not o.sessionReward[t]then
o.sessionReward[t]=0
end
o.sessionReward[t]=o.sessionReward[t]+u
end
end

function r.getPlayerStatus()
local s=p.getGuiPath"Assets.Result.Main.Container.Main.Bottom.1.Statistics.a1"
if not s then return{}end

local t={}
for u,v in pairs(s:GetChildren())do
if v:IsA"Frame"and v.Name=="PlayerStatsElement"and v:FindFirstChild"Main"then
local w=v.Main
local x=w:FindFirstChild"Player"
local y=w:FindFirstChild"Damage"

if x and x:FindFirstChild"NameFrame"and x.NameFrame:FindFirstChild"NameText"
and y and y:FindFirstChild"DamageText"then
local z=x.NameFrame.NameText.Text
local A=y.DamageText.Text
if z and z~=""and A and A~=""then
t[z]=A
end
end
end
end
return t
end

function r.getWinResult()
local s=p.getGuiPath"Assets.Result.Main.Container.Main"
if not s then return"Unknown"end

local t=s:FindFirstChild"Top"
if t and t:FindFirstChild"LoseWin"and t.LoseWin:FindFirstChild"Win"then
return t.LoseWin.Win.Visible and"Win"or"Lose"
end
return"Unknown"
end

function r.formatRewards()
local s={}
for t,u in pairs(o.sessionReward)do
table.insert(s,"- "..t..": "..tostring(u))
end
return#s>0 and("```\n"..table.concat(s,"\n").."\n```")or"```\nNo rewards\n```"
end

function r.formatPlayerStatus(s)
local t={}
for u,v in pairs(s)do
table.insert(t,u..", Damage: "..v)
end
return#t>0 and("```\n"..table.concat(t,"\n").."\n```")or"```\nNo players\n```"
end

function r.execute()
if not o.webhookEnabled or o.webhookUrl==""then
return
end

local s=r.getRewards()
r.updateSessionRewards(s)

local t=p.getGuiPath(n.HUD_UI)
local u=p.getGuiPath(n.RESULT_FRAME)

if not t or not u then
warn"[GameModule] Failed to get UI elements for webhook"
return
end

local v=t.Levels.Level.Text
local w=t.Time.Time.Text
local x=tostring(math.floor(u.Top.HP["1"].Bar.Zombie.Position.X.Scale*100)).."%"
local y=r.getWinResult()
local z=r.getPlayerStatus()
local A=r.formatRewards()
local B=r.formatPlayerStatus(z)
local C=r.getRobloxThumbnail()

local D={
color=(y=="Win")and 0x00FF00 or 0xFF0000,
author={name=v},
thumbnail={url=C},
fields={
{name="Successfully completed a round!",value=" ",inline=false},
{name="Time Taken",value=w,inline=true},
{name="Result",value=y,inline=true},
{name="Last HP",value=x,inline=true},
{name="Player",value=B,inline=false},
{name="Your Reward",value=A,inline=false},
},
}

local E={
username="DDoS Hub",
avatar_url="https://sky.coflnet.com/logo512.png",
embeds={D},
}

local F,G=r.requestHttp{
Url=o.webhookUrl,
Method="POST",
Headers={["Content-Type"]="application/json"},
Body=h:JSONEncode(E),
}

if F and G and(G.StatusCode==200 or G.StatusCode==204)then
print"[GameModule] Webhook sent successfully."
else
warn"[GameModule] Failed to send webhook"
end
end





local s={}

function s.disconnect(t)
if o.connections[t]then
o.connections[t]:Disconnect()
o.connections[t]=nil
end
end

function s.setupResultFrameListener()
s.disconnect"resultFrame"

if o.autoRetryEnabled or o.autoNextLevelEnabled or o.exitGameEnabled or o.webhookEnabled then
local t=p.getGuiPath(n.RESULT_FRAME)
if t then
o.connections.resultFrame=t:GetPropertyChangedSignal"Visible":Connect(function()
if t.Visible then

emit"game_log_reset"
if o.webhookEnabled then
r.execute()
end

task.wait(1)

if o.exitGameEnabled then
p.connectButton(t.Button.Return.Button)
elseif o.autoNextLevelEnabled then
p.connectButton(t.Button.NextLevel.Button)
elseif o.autoRetryEnabled then
p.connectButton(t.Button['Once Again'].Button)
end
end
end)
end
end
end

function s.setupAntiAfk()
s.disconnect"idled"
s.disconnect"windowFocusReleased"

if o.antiAfkEnabled then
o.connections.idled=i.Idled:Connect(function()
g:Button2Down(Vector2.new(0,0))
task.wait(1)
g:Button2Up(Vector2.new(0,0))
end)


e.Stepped:Wait()
p.safeCall(function()
assert(firesignal,'Your exploit does not support firesignal.')
o.connections.windowFocusReleased=f.WindowFocusReleased:Connect(function()
e.Stepped:Wait()
pcall(firesignal,f.WindowFocused)
end)
end)
end
end

function s.setupAutoCardSelect()
s.disconnect"autoSelect"

if o.autoCardSelectEnabled then
local t=d
:WaitForChild"Packages":WaitForChild"_Index"
:WaitForChild"sleitnick_knit@1.7.0":WaitForChild"knit"
:WaitForChild"Services":WaitForChild"AbilityShopService"
:WaitForChild"RE":WaitForChild"Shop"

o.connections.autoSelect=t.OnClientEvent:Connect(function()
p.safeCall(function()

task.wait(o.cardDelay)
q.autoSelect()
end)
end)

local u=p.getGuiPath(n.CARD_CONTAINER)
if u then

if u.Visible then
q.autoSelect()
end
end
end
end







function b.setMap(t)
o.selectedMap=t
end

function b.setMode(t)
o.selectedMode=t
end


function b.setAutoSelectCard(t)
o.autoCardSelectEnabled=t and true or false
s.setupAutoCardSelect()
end


function b.setAutoRetry(t)
o.autoRetryEnabled=t and true or false
s.setupResultFrameListener()
end

function b.setAutoNextLevel(t)
o.autoNextLevelEnabled=t and true or false
s.setupResultFrameListener()
end

function b.setExitGame(t)
o.exitGameEnabled=t and true or false
s.setupResultFrameListener()
end

function b.setAntiAfk(t)
o.antiAfkEnabled=t and true or false
s.setupAntiAfk()
end

function b.setWebhookEnabled(t)
o.webhookEnabled=t and true or false
s.setupResultFrameListener()
end

function b.setWebhookUrl(t)
o.webhookUrl=typeof(t)=="string"and t or""
end


function b.setPriorityOrder(t)
if type(t)~="table"then return end

local u={}
for v,w in ipairs(t)do
local x=tonumber(w)
if x then
table.insert(u,x)
end
end

if#u>0 then
o.priorityOrder=u
end
end

function b.setCardDelay(t)
local u=tonumber(t)
if u and u>=1 and u<=10 then
o.cardDelay=u
end
end


function b.autoJoin()
p.safeCall(function()
local t=i.Character
if t and t:FindFirstChild"HumanoidRootPart"then
t.HumanoidRootPart.CFrame=workspace.Scene['\228\184\187\231\186\191\230\142\146\233\152\159'].Part.CFrame
end

task.wait(0.5)

local u=workspace.Scene.Match.Regular:GetChildren()
for v,w in pairs(u)do
local x=w:FindFirstChild'UI'
if x and x:FindFirstChild'StatsUI'and x.StatsUI:FindFirstChild'Main'
and x.StatsUI.Main:FindFirstChild'WaitingHint'and x.StatsUI.Main.WaitingHint:FindFirstChild'Desc'then

if x.StatsUI.Main.WaitingHint.Desc.Text=='Waiting for players ...'then
local y=w:FindFirstChildOfClass'Part'
if y and t and t:FindFirstChild"HumanoidRootPart"then
t.HumanoidRootPart.CFrame=y.CFrame
end

task.wait(0.5)

if o.selectedMap and o.selectedMode then
local z=p.getGuiPath(n.LEVEL_SELECTION)
if z then
p.connectButton(z[o.selectedMap].Button)
task.wait(0.3)

local A=p.getModeNumber(o.selectedMode)
local B=o.selectedMap:gsub(' $','')
local C=B..' Expand'
local D=B..' '..A

p.connectButton(z[C][D].Button)
end
end

task.wait(0.2)
local z=p.getGuiPath"LevelSelection.Main.MainContainer.Difficult.Main"
if z then
p.connectButton(z.Buttons.Friends.Button)
task.wait(0.2)

local A=p.getGuiPath"LevelSelection.Main.MainContainer.Level.Main"
if A then
p.connectButton(A.Buttons.Create.Button)
end
end
break
end
end
end
end)
end


function b.getAbilitiesInfo()
return l
end

function b.getState()
return{
selectedMap=o.selectedMap,
selectedMode=o.selectedMode,
priorityOrder=table.clone(o.priorityOrder),
sessionReward=table.clone(o.sessionReward)
}
end


function b.on(t,u)
if typeof(t)~="string"or type(u)~="function"then
return function()end
end
if not o.listeners[t]then
o.listeners[t]={}
end
table.insert(o.listeners[t],u)
local v=o.listeners[t]
local w=#v
return function()
if v[w]==u then
table.remove(v,w)
end
end
end

return b end function a.b()
local b=game:GetService"Players"
local c=b.LocalPlayer
local d
pcall(function()
d=c.PlayerGui
and c.PlayerGui:FindFirstChild"Achievement"
and c.PlayerGui.Achievement:FindFirstChild"Main"
and c.PlayerGui.Achievement.Main:FindFirstChild"Container"
and c.PlayerGui.Achievement.Main.Container:FindFirstChild"Content"
and c.PlayerGui.Achievement.Main.Container.Content:FindFirstChild"Right"
and c.PlayerGui.Achievement.Main.Container.Content.Right:FindFirstChild"Container"
and c.PlayerGui.Achievement.Main.Container.Content.Right.Container:FindFirstChild"AllAchievementContainer"
end)

local function autoClaimAchievement()
if not d then warn"Achievement not found"return end

for e,f in ipairs(d:GetDescendants())do
local g=f:FindFirstChild"Locked"
if f:IsA"Frame"and g and g:FindFirstChild"Claimed"and g:FindFirstChild"Lock"then
local h=g:FindFirstChild"Claimed"
local i=g:FindFirstChild"Lock"
if h.Visible==false and i.Visible==false then
print("Claiming achievement: "..f.Name)
local j=f
for k=1,4 do
j=j.Parent
if not j then
break
end
end
if j and j:IsA"Frame"then
local k=j:FindFirstChild"Button"
if k and(k:IsA"TextButton"or k:IsA"ImageButton")then
pcall(firesignal,k.MouseButton1Click)
end
end
end
end
end
end

local function ClaimAllMapLEVELS()
local e=game:GetService"ReplicatedStorage"
local f=e.Packages._Index["sleitnick_knit@1.7.0"].knit.Services.LevelIndexBookService.RE.ClaimAllChestSignal
f:FireServer()

end











return{
claimAll=function()
autoClaimAchievement()
end,
claimAllMapLEVELS=function()
ClaimAllMapLEVELS()
end
}end end





repeat task.wait()until game:IsLoaded()





local b=game:GetService"MarketplaceService"
local c=a.load'a'
local d=a.load'b'
local e=loadstring(game:HttpGet"https://github.com/Footagesus/WindUI/releases/latest/download/main.lua")()






local f={
WINDOW={
Title="ATOM HUB",
Icon="rbxassetid://107571287433626",
Author="v0.1.0",
Folder="xDosHub",
Size=UDim2.fromOffset(580,460),
MinSize=Vector2.new(560,350),
MaxSize=Vector2.new(850,560),
Theme="Dark",
ToggleKey=Enum.KeyCode.G
},

MAPS={
'1-1 Desert Oasis ',
'1-2 Desert Oasis ',
'1-3 Desert Oasis ',
'2-1 Desert ',
'2-2 Desert ',
'2-3 Desert ',
'3-1 Desert Haven ',
'3-2 Desert Haven ',
'3-3 Desert Haven ',
'4-1 Desert Sanctum ',
'4-2 Desert Sanctum ',
'4-3 Desert Sanctum ',
'5-1 Forest ',
'5-2 Forest ',
'5-3 Forest ',
},

MODES={"Easy","Normal","Hard"},

ABILITIES={
"Shooting",
"Grenade",
"Ice Arrow",
"Lightning Strike",
"Laser Beam",
"Tornado",
"Rock Car"
}
}





local g={

gameName="Unknown",
creatorName="Unknown",
maxPlayers=0,


priorityData={},


webhookUrl="",


window=nil,
sections={},
tabs={},
elements={},


configName="xDosHub",
configFile=nil
}





local h={}

function h.safeCall(i,...)
local j,k=pcall(i,...)
if not j then
warn("[GUI] Error:",k)
return false,k
end
return true,k
end

function h.notify(i,j,k,l)
e:Notify{
Title=i or"Notification",
Content=j or"",
Duration=k or 3,
Icon=l or"info"
}
end

function h.getGameInfo()
h.safeCall(function()
local i=b:GetProductInfo(game.PlaceId)
g.gameName=i.Name or"Unknown"
g.creatorName=i.Creator.Name or"Unknown"
g.maxPlayers=i.MaxPlayers or 1
end)
end





local i={}

function i.getSkillData()
return c.getAbilitiesInfo()
end

function i.buildSkillTypeLookup()
local j={}
local k=i.getSkillData()

for l,m in pairs(k)do
j[m.eng]=tostring(m.SkillType)
end

return j
end

function i.formatPriorityDisplay()
local j={}
for k=1,7 do
local l=g.priorityData[k]
if l and l~=""then
table.insert(j,tostring(k)..". "..l)
end
end

local k=table.concat(j," -> ")
if g.elements.priorityParagraph then
g.elements.priorityParagraph:SetDesc(k)
end
end

function i.pushToModule()
local j=i.buildSkillTypeLookup()
local k={}

for l=1,7 do
local m=g.priorityData[l]
if m and m~=""then
local n=j[m]
if n then
table.insert(k,n)
end
end
end

if#k>0 then
c.setPriorityOrder(k)
end
end

function i.handleSelection(j,k)

if not k or k==""then
g.priorityData[j]=nil
_G["Priority"..j]=nil
i.formatPriorityDisplay()
return
end


for l=1,7 do
if l~=j and g.priorityData[l]==k then
h.notify("Alert","Priority Can't be the same",5,"triangle-alert")


g.priorityData[j]=nil
_G["Priority"..j]=nil

if g.elements.priorityDropdowns[j]then
g.elements.priorityDropdowns[j]:Select""
end

i.formatPriorityDisplay()
return
end
end


g.priorityData[j]=k
_G["Priority"..j]=k
i.formatPriorityDisplay()
i.pushToModule()
end

function i.syncFromDropdowns()
local j={}

for k=1,7 do
local l=g.elements.priorityDropdowns[k]
local m=l and l.Value or nil

if m and m~=""then
if j[m]then

g.priorityData[k]=nil
_G["Priority"..k]=nil
if l and l.Select then
l:Select""
end
else
j[m]=true
g.priorityData[k]=m
_G["Priority"..k]=m
end
else
g.priorityData[k]=nil
_G["Priority"..k]=nil
end
end

i.formatPriorityDisplay()
i.pushToModule()
end





local j={}

function j.registerElements()
if not g.configFile then return end

local k=g.elements


if k.mapDropdown then g.configFile:Register("mapDropdown",k.mapDropdown)end
if k.modeDropdown then g.configFile:Register("modeDropdown",k.modeDropdown)end
if k.autoJoinToggle then g.configFile:Register("autoJoinToggle",k.autoJoinToggle)end
if k.autoSelectCardToggle then g.configFile:Register("autoSelectCardToggle",k.autoSelectCardToggle)end
if k.cardDelaySlider then g.configFile:Register("cardDelaySlider",k.cardDelaySlider)end
if k.autoPlayAgainToggle then g.configFile:Register("autoPlayAgainToggle",k.autoPlayAgainToggle)end
if k.autoNextLevelToggle then g.configFile:Register("autoNextLevelToggle",k.autoNextLevelToggle)end

if k.antiAfkToggle then g.configFile:Register("antiAfkToggle",k.antiAfkToggle)end
if k.webhookToggle then g.configFile:Register("webhookToggle",k.webhookToggle)end
if k.webhookUrlInput then g.configFile:Register("webhookUrlInput",k.webhookUrlInput)end


for l=1,7 do
if k.priorityDropdowns and k.priorityDropdowns[l]then
g.configFile:Register("priority"..l,k.priorityDropdowns[l])
end
end
end

function j.load()
if not g.configFile then return false end

local k=g.configFile:Load()
if k then

g.webhookUrl=k.webhookUrl or g.webhookUrl
if g.elements.webhookUrlInput and g.webhookUrl then
g.elements.webhookUrlInput:Set(g.webhookUrl)
c.setWebhookUrl(g.webhookUrl)
end


if k.cardDelay then
_G.CardDelay=k.cardDelay
c.setCardDelay(k.cardDelay)
end


if g.elements.mapDropdown and g.elements.mapDropdown.Value then
c.setMap(g.elements.mapDropdown.Value)
end
if g.elements.modeDropdown and g.elements.modeDropdown.Value then
c.setMode(g.elements.modeDropdown.Value)
end

h.notify("Config Loaded","Loaded: "..g.configName,3,"refresh-cw")


i.syncFromDropdowns()
i.pushToModule()

return true
end

return false
end

function j.save()
if not g.configFile then return false end

g.configFile:Set("webhookUrl",g.webhookUrl)
g.configFile:Set("cardDelay",_G.CardDelay or 1)
g.configFile:Set("lastSave",os.date"%Y-%m-%d %H:%M:%S")

return g.configFile:Save()
end





local k={}

function k.createWindow()
g.window=e:CreateWindow{
Title=f.WINDOW.Title,
Icon=f.WINDOW.Icon,
Author=f.WINDOW.Author,
Folder=f.WINDOW.Folder,
Size=f.WINDOW.Size,
MinSize=f.WINDOW.MinSize,
MaxSize=f.WINDOW.MaxSize,
Transparent=true,
Theme=f.WINDOW.Theme,
Resizable=true,
SideBarWidth=200,
BackgroundImageTransparency=0.42,
HideSearchBar=true,
ScrollBarEnabled=false,
User={
Enabled=true,
Anonymous=false,
Callback=function()
print"[GUI] User button clicked"
end,
},










}

g.window:SetToggleKey(f.WINDOW.ToggleKey)


g.window:CreateTopbarButton("theme-switcher","moon",function()
e:SetTheme(e:GetCurrentTheme()=="Dark"and"Light"or"Dark")
h.notify("Theme Changed","Current theme: "..e:GetCurrentTheme(),2)
end,990)


g.window:Tag{
Title=g.gameName,
Color=Color3.fromHex"#031f05",
Radius=13,
}
end

function k.createSections()
g.sections={
Main=g.window:Section{Title="FEATURES",Opened=true},
Utilities=g.window:Section{Title="UTILITIES",Opened=true},
}
end

function k.createTabs()
g.tabs={
Lobby=g.sections.Main:Tab{Title="In Lobby",Icon="house"},
InGame=g.sections.Main:Tab{Title="In Game",Icon="gamepad"},
GameLog=g.sections.Main:Tab{Title="Game Log",Icon="scroll-text"},
Misc=g.sections.Utilities:Tab{Title="Misc",Icon="book-alert"},
Webhook=g.sections.Utilities:Tab{Title="Webhook",Icon="clock-alert"},
}
end

function k.createLobbyControls()
local l=g.elements

l.mapDropdown=g.tabs.Lobby:Dropdown{
Title="Map select",
Values=f.MAPS,
Value=_G.SelectMap,
Callback=function(m)
_G.SelectMap=m
c.setMap(m)

j.save()
end
}

l.modeDropdown=g.tabs.Lobby:Dropdown{
Title="Select Mode",
Values=f.MODES,
Value=_G.SelectMode,
Callback=function(m)
_G.SelectMode=m
c.setMode(m)

j.save()
end
}

l.autoJoinToggle=g.tabs.Lobby:Toggle{
Title="Auto Join",
Icon="check",
Type="Checkbox",
Default=false,
Callback=function(m)
_G.AutoJoinRoom=m
if m then
c.autoJoin()
end
end
}

l.claimAllAchievementButton=g.tabs.Lobby:Button{
Title="Claim All Achievement",
Icon="trophy",
Callback=function()
if d and d.claimAll then
d.claimAll()
h.notify("Achievement","Claimed all available achievements",3,"trophy")
else
h.notify("Achievement","Module not ready",3,"triangle-alert")
end
end
}

l.claimAllMapLevelsButton=g.tabs.Lobby:Button{
Title="Claim All Map Levels",
Icon="trophy",
Callback=function()
if d and d.claimAllMapLEVELS then
d.claimAllMapLEVELS()
h.notify("Map Levels","Claimed all map levels",3,"trophy")
else
h.notify("Map Levels","Module not ready",3,"triangle-alert")
end
end
}
end

function k.createInGameControls()
local l=g.elements


l.priorityParagraph=g.tabs.InGame:Paragraph{
Title="Priority Step",
Desc="",
ImageSize=20,
}

local m=g.tabs.InGame:Section{
Title="Card Priority",
Icon="between-horizontal-start",
Opened=true,
}

l.priorityDropdowns={}

for n=1,7 do
l.priorityDropdowns[n]=m:Dropdown{
Title="Priority: "..n,
Values=f.ABILITIES,
Callback=function(o)
i.handleSelection(n,o)

j.save()
end
}
end


l.autoSelectCardToggle=g.tabs.InGame:Toggle{
Title="Auto Select Card",
Icon="check",
Type="Checkbox",
Default=false,
Callback=function(n)
_G.AutoSelectCard=n
c.setAutoSelectCard(n)
end
}

l.cardDelaySlider=g.tabs.InGame:Slider{
Title="Card Selection Delay",
Step=1,
Value={
Min=1,
Max=10,
Default=_G.CardDelay or 1,
},
Callback=function(n)
_G.CardDelay=n
c.setCardDelay(n)

j.save()
end
}

l.autoPlayAgainToggle=g.tabs.InGame:Toggle{
Title="Auto Play Again",
Icon="check",
Type="Checkbox",
Default=false,
Callback=function(n)
_G.AutoPlayAgain=n
c.setAutoRetry(n)
end
}

l.autoNextLevelToggle=g.tabs.InGame:Toggle{
Title="Auto Next Level",
Icon="check",
Type="Checkbox",
Default=false,
Callback=function(n)
_G.AutoNextLevel=n
c.setAutoNextLevel(n)
end
}

l.exitGameToggle=g.tabs.InGame:Toggle{
Title="Exit Game",
Icon="check",
Type="Checkbox",
Default=false,
Callback=function(n)
_G.ExitGame=n
c.setExitGame(n)
end
}
end

function k.createUtilityControls()
local l=g.elements


l.antiAfkToggle=g.tabs.Misc:Toggle{
Title="Anti AFK",
Icon="check",
Type="Checkbox",
Default=false,
Callback=function(m)
_G.AntiAFK=m
c.setAntiAfk(m)
end
}


l.webhookUrlInput=g.tabs.Webhook:Input{
Title="Webhook URL",
Desc="Webhook URL",
Value="",
InputIcon="link",
Type="Input",
Placeholder="Enter url...",
Callback=function(m)
g.webhookUrl=m or""
c.setWebhookUrl(g.webhookUrl)

j.save()
end
}

l.webhookToggle=g.tabs.Webhook:Toggle{
Title="Webhook",
Icon="check",
Type="Checkbox",
Default=false,
Callback=function(m)
_G.Webhook=m
c.setWebhookEnabled(m)
end
}
end

function k.createGameLogControls()
local l=g.elements
g.logLines={}

l.gameLogParagraph=g.tabs.GameLog:Paragraph{
Title="Round Log",
Desc="",
ImageSize=20,
}

g.tabs.GameLog:Button{
Title="Clear Log",
Icon="trash-2",
Callback=function()
g.logLines={}
if l.gameLogParagraph then
l.gameLogParagraph:SetDesc""
end
end
}

local function append(m)
table.insert(g.logLines,m)
if#g.logLines>100 then
table.remove(g.logLines,1)
end
if l.gameLogParagraph then
l.gameLogParagraph:SetDesc(table.concat(g.logLines,"\n"))
end
end


if c and c.on then
c.on("game_log",function(m)
if not m or type(m)~="table"then return end
if m.type=="cards"and m.cards then
append("Cards: "..table.concat(m.cards,", "))
elseif m.type=="upgrade"and m.name then
local n=m.index and(" at "..tostring(m.index))or""
append("Upgraded: "..m.name..n)
end
end)
c.on("game_log_reset",function()
g.logLines={}
if l.gameLogParagraph then
l.gameLogParagraph:SetDesc""
end
end)
end
end

function k.setupEventHandlers()

g.window:OnClose(function()
print"[GUI] Window OnClose"
j.save()
end)
end





local function initialize()
print"[GUI] Initializing xDos Hub..."


h.getGameInfo()


k.createWindow()
k.createSections()
k.createTabs()
k.createLobbyControls()
k.createInGameControls()
k.createGameLogControls()
k.createUtilityControls()
k.setupEventHandlers()


local l=g.window.ConfigManager
if l then
l:Init(g.window)
g.configFile=l:CreateConfig(g.configName)

j.registerElements()
j.load()
else
warn"[GUI] ConfigManager not available"
end

print"[GUI] xDos Hub initialized successfully!"
end


initialize()