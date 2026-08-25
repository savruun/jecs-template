--!strict
--!optimize 2

--[[
  Publishes the packets that arrived since the last frame. Runs on First,
  ahead of everything else, so every system this frame reads the same
  snapshot.
]]

const PlanckRunService = require('@pkg/planck_runservice')

const routes = require('@shared/routes')

local function NET_BEGIN_FRAME ()
  routes.beginFrame()
end

return {
  name = 'net_begin_frame',
  system = NET_BEGIN_FRAME,
  phase = PlanckRunService.Phases.First,
}
