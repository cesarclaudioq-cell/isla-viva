--!strict
local Config = {}
Config.Game = {
    Title = "ISLA VIVA: El desafío de los millonarios",
    Version = "0.6.0-dev",
    MinPlayers = 8, MaxPlayers = 12, MaxAllianceSize = 4,
    MatchDurationSeconds = 30 * 60, SafeSpawnDurationSeconds = 20,
    RealSecondsPerGameHour = 5 * 60, StartingGameHour = 16.3, StudioSoloStart = true,
    AllianceInviteDurationSeconds = 30,
    ExtractionReward = { Petals = 60, XP = 40 },
}
Config.Survival = {
    MaxHealth = 100, MaxHydration = 100, MaxFood = 100, MaxEnergy = 100,
    MaxTemperature = 100, MinTemperature = 0,
    HydrationLossPerGameHour = 5, FoodLossPerGameHour = 3,
    EnergyRecoveryPerGameHour = 2, DamageWhenCriticalPerTick = 2,
    CriticalThreshold = 10, TickSeconds = 30,
    TemperatureChangePerGameHour = 1.5,
    HeatThreshold = 62, HeatHydrationLossPerGameHour = 2,
    HeatEnergyLossPerGameHour = 1,
    ColdThreshold = 18, ColdEnergyLossPerGameHour = 1.5,
    ExtremeHotThreshold = 88, ExtremeColdThreshold = 12,
    ExtremeTemperatureDamagePerTick = 1,
}
Config.Loot = {
    DropPercentOnElimination = 0.60, ProtectedPermanentEntitlements = true,
    LootPickupLockSeconds = 3, DownedDurationSeconds = 45,
}
Config.Dinosaur = {
    AcquisitionRange = 90,
    AttackRange = 5,
    Damage = 14,
    AttackCooldown = 2.5,
    WalkSpeed = 10,
    ChaseSpeed = 18,
    PatrolRadius = 32,
    ThinkSeconds = 1.25,
}
Config.Rescue = {
    Distance = 10,
    HoldSeconds = 3,
    ReviveHealth = 35,
    ReviveEnergy = 20,
    PostReviveProtectionSeconds = 8,
}
Config.Security = { ActionMaxDistance = 18, RemoteRequestsPerSecond = 6 }
return Config