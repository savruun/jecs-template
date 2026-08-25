--!strict
--!optimize 2

--[[
  Applies the component updates the server sends.

  The system is an initializer: the outer function runs only once, wires the
  replicator, and returns the function Planck runs every frame. The ECS
  provider runs it during Init, so the one-time half is done before the
  first snapshot arrives.
]]

const PlanckRunService = require('@pkg/planck_runservice')

const replicator = require('@client/replicator')
const routes = require('@shared/routes')
const ref = require('@shared/ref')

local function REPLICATION ()
  replicator:init()

  --[[
    A global entity is one the server declares once and every client shares,
    addressed by number rather than by a replicated id.
  ]]
  replicator:handle_global(function (id: number): any
    return ref(`global-{id}`)
  end)

  --[[
    Runs on PreUpdate, before the gameplay systems, so they read this frame's
    replicated state rather than the last frame's.
  ]]
  return function ()
    for _, buf, variants in routes.ReliableUpdates:query():client():iter() do
      replicator:apply_updates(buf, variants)
    end

    for _, buf, variants in routes.UnreliableUpdates:query():client():iter() do
      replicator:apply_unreliable(buf, variants)
    end
  end
end

return {
  name = 'replication',
  system = REPLICATION,
  phase = PlanckRunService.Phases.PreUpdate,
}
