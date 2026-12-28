--!strict
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local HttpService=game:GetService("HttpService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Config=require(ReplicatedStorage.Shared.Config)
local PlayerState=require(script.Parent.PlayerStateService)

local Service={}
local function newMatch()
 return {
  Id="expedition-"..HttpService:GenerateGUID(false),
  Status="Lobby",
  Players={},
  StartedAt=0,
  FinishedAt=0,
  Era="Jurassic",
  Resolved={},
  Outcomes={},
 }
end
local currentMatch=newMatch()

function Service.GetState()
 return currentMatch
end

function Service.Join(player:Player):(boolean,string)
 if currentMatch.Status=="Finished" then currentMatch=newMatch() end
 if currentMatch.Status~="Lobby" and currentMatch.Status~="Preparing" then
  return false,"La expedición ya comenzó."
 end
 if #currentMatch.Players>=Config.Game.MaxPlayers then
  return false,"La expedición está completa."
 end
 for _,userId in currentMatch.Players do
  if userId==player.UserId then return true,"Ya estás anotado." end
 end
 local state=PlayerState.Get(player)
 if not state then return false,"Se está preparando tu perfil." end
 if state.ProfileLoaded~=true then return false,"Estamos cargando tu progreso. Probá de nuevo en unos segundos." end
 if state.ProfileLoadFailed then return false,"No pudimos verificar tu progreso. Reconectate antes de iniciar una expedición." end
 table.insert(currentMatch.Players,player.UserId)
 state.MatchId=currentMatch.Id
 state.Status="Preparing"
 currentMatch.Status="Preparing"
 return true,"Te anotaste a la expedición."
end

function Service.Start(era:string):(boolean,string)
 if currentMatch.Status~="Lobby" and currentMatch.Status~="Preparing" then
  return false,"Ya hay una expedición activa."
 end
 local studioSolo=RunService:IsStudio() and Config.Game.StudioSoloStart and #Players:GetPlayers()==1
 if #currentMatch.Players<Config.Game.MinPlayers and not studioSolo then
  return false,"Faltan participantes para iniciar la expedición."
 end
 if #currentMatch.Players<1 then return false,"No hay participantes." end

 currentMatch.Era=era
 currentMatch.StartedAt=os.time()
 currentMatch.FinishedAt=0
 currentMatch.Resolved={}
 currentMatch.Outcomes={}
 for _,userId in currentMatch.Players do
  local player=Players:GetPlayerByUserId(userId)
  if player then PlayerState.ResetForMatch(player,currentMatch.Id) end
 end
 currentMatch.Status="Active"
 return true,"La expedición comenzó."
end

function Service.Resolve(player:Player,outcome:string):boolean
 if currentMatch.Status~="Active" then return false end
 local isParticipant=false
 for _,userId in currentMatch.Players do
  if userId==player.UserId then isParticipant=true; break end
 end
 if not isParticipant or currentMatch.Resolved[player.UserId] then return false end

 currentMatch.Resolved[player.UserId]=true
 currentMatch.Outcomes[player.UserId]=outcome
 PlayerState.SetStatus(player,outcome)

 for _,userId in currentMatch.Players do
  if not currentMatch.Resolved[userId] then return false end
 end
 currentMatch.Status="Finished"
 currentMatch.FinishedAt=os.time()
 return true
end

function Service.IsParticipant(player:Player):boolean
 for _,userId in currentMatch.Players do
  if userId==player.UserId then return true end
 end
 return false
end

function Service.RemovePlayer(player:Player)
 for i=#currentMatch.Players,1,-1 do
  if currentMatch.Players[i]==player.UserId then
   table.remove(currentMatch.Players,i)
   break
  end
 end
 currentMatch.Resolved[player.UserId]=true
 currentMatch.Outcomes[player.UserId]="Disconnected"

 if #currentMatch.Players==0 then
  currentMatch=newMatch()
 elseif currentMatch.Status=="Active" then
  for _,userId in currentMatch.Players do
   if not currentMatch.Resolved[userId] then return end
  end
  currentMatch.Status="Finished"
  currentMatch.FinishedAt=os.time()
 end
end

return Service