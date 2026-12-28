--!strict
local Players=game:GetService("Players")
local HttpService=game:GetService("HttpService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Config=require(ReplicatedStorage.Shared.Config)
local PlayerState=require(script.Parent.PlayerStateService)
local Service={}

type AllianceData={
 LeaderUserId:number,
 Members:{[number]:boolean},
 JoinOrder:{number},
 CreatedAt:number,
}
type InviteData={
 AllianceId:string,
 InvitedBy:number,
 ExpiresAt:number,
}
local alliances:{[string]:AllianceData}={}
local invitations:{[number]:InviteData}={}

local function memberCount(group:AllianceData):number
 local count=0
 for _ in pairs(group.Members) do count+=1 end
 return count
end

local function clearInvitesForAlliance(id:string)
 for userId,invite in pairs(invitations) do
  if invite.AllianceId==id then invitations[userId]=nil end
 end
end

function Service.Create(player:Player):(boolean,string?)
 local state=PlayerState.Get(player)
 if not state or state.Status~="Alive" or not state.MatchId then return false,nil end
 if state.AllianceId then return false,nil end
 local id=HttpService:GenerateGUID(false)
 alliances[id]={
  LeaderUserId=player.UserId,
  Members={[player.UserId]=true},
  JoinOrder={player.UserId},
  CreatedAt=os.time(),
 }
 state.AllianceId=id
 return true,id
end

function Service.InviteMember(leader:Player,target:Player):(boolean,string)
 if leader==target then return false,"No podés invitarte a vos mismo." end
 local a=PlayerState.Get(leader)
 local b=PlayerState.Get(target)
 if not a or not b or not a.AllianceId then return false,"Primero creá una alianza." end
 if a.Status~="Alive" or b.Status~="Alive" then return false,"Los dos jugadores deben estar activos." end
 if not a.MatchId or a.MatchId~=b.MatchId then return false,"Solo podés invitar a alguien de tu expedición." end
 if b.AllianceId then return false,"Ese jugador ya está en una alianza." end
 local group=alliances[a.AllianceId]
 if not group then return false,"La alianza ya no existe." end
 if group.LeaderUserId~=leader.UserId then return false,"Solo quien creó la alianza puede invitar." end
 if memberCount(group)>=Config.Game.MaxAllianceSize then return false,"La alianza está completa." end
 local pending=invitations[target.UserId]
 if pending and pending.ExpiresAt>os.time() then return false,"Ese jugador ya tiene una invitación pendiente." end
 invitations[target.UserId]={
  AllianceId=a.AllianceId,
  InvitedBy=leader.UserId,
  ExpiresAt=os.time()+Config.Game.AllianceInviteDurationSeconds,
 }
 return true,"Invitación enviada."
end

function Service.Accept(player:Player):(boolean,string,number?)
 local invite=invitations[player.UserId]
 if not invite then return false,"No tenés invitaciones pendientes.",nil end
 invitations[player.UserId]=nil
 if invite.ExpiresAt<os.time() then return false,"La invitación venció.",nil end
 local group=alliances[invite.AllianceId]
 local state=PlayerState.Get(player)
 local leader=Players:GetPlayerByUserId(invite.InvitedBy)
 local leaderState=leader and PlayerState.Get(leader)
 if not group or not state or not leader or not leaderState then
  return false,"La invitación ya no está disponible.",nil
 end
 if state.Status~="Alive" or leaderState.Status~="Alive" or state.MatchId~=leaderState.MatchId
  or leaderState.AllianceId~=invite.AllianceId or group.LeaderUserId~=leader.UserId then
  return false,"La expedición cambió y la invitación ya no sirve.",nil
 end
 if state.AllianceId then return false,"Ya pertenecés a una alianza.",nil end
 if memberCount(group)>=Config.Game.MaxAllianceSize then return false,"La alianza se completó.",nil end
 group.Members[player.UserId]=true
 table.insert(group.JoinOrder,player.UserId)
 state.AllianceId=invite.AllianceId
 return true,"Te uniste a la alianza.",invite.InvitedBy
end

function Service.Decline(player:Player):boolean
 local had=invitations[player.UserId]~=nil
 invitations[player.UserId]=nil
 return had
end

function Service.Leave(player:Player,betrayed:boolean?):(boolean,string)
 local state=PlayerState.Get(player)
 if not state or not state.AllianceId then return false,"No tenés una alianza." end
 local id=state.AllianceId
 local group=alliances[id]
 if group then
  group.Members[player.UserId]=nil
  for i=#group.JoinOrder,1,-1 do
   if group.JoinOrder[i]==player.UserId then table.remove(group.JoinOrder,i) end
  end
  state.AllianceId=nil
  if group.LeaderUserId==player.UserId then
   group.LeaderUserId=group.JoinOrder[1] or 0
  end
  if memberCount(group)==0 then
   alliances[id]=nil
   clearInvitesForAlliance(id)
  end
 else
  state.AllianceId=nil
 end
 return true,betrayed and "Rompiste la alianza. Tus excompañeros ya no son aliados." or "Saliste de la alianza."
end

function Service.GetInvite(player:Player)
 local invite=invitations[player.UserId]
 if not invite then return nil end
 if invite.ExpiresAt<os.time() then invitations[player.UserId]=nil; return nil end
 local inviter=Players:GetPlayerByUserId(invite.InvitedBy)
 if not inviter then invitations[player.UserId]=nil; return nil end
 return {FromUserId=invite.InvitedBy,FromName=inviter.DisplayName,ExpiresAt=invite.ExpiresAt}
end

function Service.AreAllies(playerA:Player,playerB:Player):boolean
 local a,b=PlayerState.Get(playerA),PlayerState.Get(playerB)
 return a~=nil and b~=nil and a.AllianceId~=nil and a.AllianceId==b.AllianceId
end

function Service.RemovePlayer(player:Player)
 invitations[player.UserId]=nil
 for targetUserId,invite in pairs(invitations) do
  if invite.InvitedBy==player.UserId then invitations[targetUserId]=nil end
 end

 -- Limpieza por UserId: PlayerStateService también recibe PlayerRemoving,
 -- por eso no dependemos de que el perfil siga en memoria en este callback.
 for id,group in pairs(alliances) do
  if group.Members[player.UserId] then
   group.Members[player.UserId]=nil
   for i=#group.JoinOrder,1,-1 do
    if group.JoinOrder[i]==player.UserId then table.remove(group.JoinOrder,i) end
   end
   if group.LeaderUserId==player.UserId then group.LeaderUserId=group.JoinOrder[1] or 0 end
   if memberCount(group)==0 then
    alliances[id]=nil
    clearInvitesForAlliance(id)
   end
  end
 end
end

return Service