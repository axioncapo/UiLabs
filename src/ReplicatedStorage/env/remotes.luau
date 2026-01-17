local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remo = require(ReplicatedStorage.env.packages.remo)
type RemoteTemplate = typeof(remo.remote())

return remo.createRemotes({
    template = remo.remote(1,2,3,4)
}) :: {
}