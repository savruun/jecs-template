--!strict
--!optimize 2

--[[
  The server's Planck scheduler and the systems on it.

  Nothing runs until `@server/Providers/ECSProvider` attaches the RunService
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
  require('@ssystems/players'),
  require('@systems/lifetime'),
  require('@ssystems/replication'),
  require('@systems/net_end_frame'),
})

return scheduler
