--!nocheck
if true then
    return print("--ignore that shit, but remove when use data")
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local safeplayerAdded = require(ReplicatedStorage.env.packages.safeplayerAdded)
local typedpromise = require(ReplicatedStorage.env.packages.typedpromise)
local profilestore = require(ServerStorage.serverPackages.profilestore)

local Settings = table.freeze{
    Version = 1,
    DataTemplate = {}
}

local DataStore = profilestore.New("PlayersData"..Settings.Version, Settings.DataTemplate)

local function LoadPlayerData(player: Player)
    local profile = DataStore:StartSessionAsync(`{player.UserId}`, {
        Steal = false,
    })
    
    if player:IsDescendantOf(Players) then
        profile:AddUserId(player.UserId)
        profile:Reconcile()
    else
        profile:EndSession()
    end

    return profile
end

safeplayerAdded(function(player: Player) 
    typedpromise.try(LoadPlayerData, player):andThen(function(playerData)
        local profileData = playerData.Data

        
    end)
end)