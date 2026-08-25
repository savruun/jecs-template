--!strict
--!optimize 2

--[[
  The client's Planck scheduler and the systems on it.

  Nothing runs until `@client/Providers/ECSProvider` attaches the RunService
  plugin. The list is not the run order: each system module carries its
  phase, and Planck orders the phases.
]]

const planck = require('@pkg/planck')

const world = require('@shared/world')

const scheduler = planck.Scheduler.new(world):addSystems({
  require('@systems/Setup/components'),
  require('@systems/Setup/transform'),
  require('@systems/Setup/player'),
  require('@systems/Setup/cleanup'),
  require('@systems/net_begin_frame'),
  require('@csystems/replication'),
  require('@systems/lifetime'),
  require('@csystems/transform'),
  require('@systems/net_end_frame'),
})

return scheduler
