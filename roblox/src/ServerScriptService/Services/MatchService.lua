--!strict
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local HttpService=game:GetService("HttpService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Config=require(ReplicatedStorage.Shared.Config)
local PlayerState=require(script.Parent.PlayerStateService)
local Service={}
local match={Id="expedition-"..HttpService:GenerateGUID(false),Status="Lobby",Players={},StartedAt=0,Era="Jurassic"}
function Service.GetState() return match end
function Service.Join(player:Player):(boolean,string)
 if match.Status~="Lobby" and match.Status~="Preparing" then return false,"La expedición ya comenzó." end
 if #match.Players>=Config.Game.MaxPlayers then return false,"La expedición está completa." end
 for _,id in match.Players do if id==player.UserId then return true,"Ya estás anotado." end end
 local state=PlayerState.Get(player); if not state then return false,"Se está preparando tu perfil." end
 table.insert(match.Players,player.UserId); state.MatchId=match.Id; state.Status="Preparing"; match.Status="Preparing"
 return true,"Te anotaste a la expedición."
end
function Service.Start(era:string):(boolean,string)
 if match.Status~="Lobby" and match.Status~="Preparing" then return false,"Ya hay una expedición activa." end
 if #match.Players<Config.Game.MinPlayers and not ((RunService:IsStudio() and Config.Game.StudioSoloStart and #Players:GetPlayers() == 1)) then
  return false,"Faltan participantes para iniciar la expedición."
 end
 if #match.Players<1 then return false,"No hay participantes." end
 match.Era=era; match.StartedAt=os.time()
 for _,id in match.Players do
  local player=Players:GetPlayerByUserId(id)
  if player then PlayerState.ResetForMatch(player,match.Id) end
 end
 match.Status="Active"; return true,"La expedición comenzó."
end
function Service.RemovePlayer(player:Player)
 for i=#match.Players,1,-1 do if match.Players[i]==player.UserId then table.remove(match.Players,i); break end end
 if #match.Players==0 then
  match.Id="expedition-"..HttpService:GenerateGUID(false); match.Status="Lobby"
  match.StartedAt=0; match.Era="Jurassic"
 end
end
return Service