--[[
  The server's Planck scheduler and the systems on it.

  Nothing runs until `@server/Providers/ECSProvider` attaches the RunService
  plugin. The systems are discovered, not listed: every ModuleScript under
  the shared and server Systems folders is a system. Discovery order is not
  the run order: each system module carries its phase, and Planck orders
  the phases.
]]

const ReplicatedStorage = game:GetService('ReplicatedStorage')

const planck = require('@pkg/planck')

const debugger = require('@shared/debugger')
const world = require('@shared/world')

local systems = {}

for _, folder in { ReplicatedStorage.Shared.Systems, script.Parent.Systems } do
  for _, module in folder:GetDescendants() do
    if module:IsA('ModuleScript') then
      table.insert(systems, require(module) :: any)
    end
  end
end

const scheduler = planck.Scheduler.new(world):addSystems(systems)

-- In Studio, publishes the world and the systems to jabby.
debugger.attach(scheduler)

return scheduler
