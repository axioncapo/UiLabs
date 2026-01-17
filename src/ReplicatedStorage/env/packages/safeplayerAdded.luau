local Players = game:GetService("Players")
return function(callback: (player: Player)->())
    for _, user in Players:GetPlayers() do
        task.spawn(callback, user)
    end
    
    Players.PlayerAdded:Connect(callback)
end
