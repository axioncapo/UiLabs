local ReplicatedStorage = game:GetService("ReplicatedStorage")

local testez = require(ReplicatedStorage.env.testez)
local active = true

testez.run(ReplicatedStorage.labs.easing["easingTest.spec"], warn)