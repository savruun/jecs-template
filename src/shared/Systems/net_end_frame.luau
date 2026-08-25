--!strict
--!optimize 2

--[[
  Flushes everything the systems queued this frame. Runs on Last, so a
  packet sent this frame leaves this frame instead of waiting for the next
  one.
]]

const PlanckRunService = require('@pkg/planck_runservice')

const routes = require('@shared/routes')

local function NET_END_FRAME ()
  routes.endFrame()
end

return {
  name = 'net_end_frame',
  system = NET_END_FRAME,
  phase = PlanckRunService.Phases.Last,
}
