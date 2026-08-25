--!strict
--!optimize 2

-- Boots jecs and replecs, and hands the frame loop to Planck.

const PlanckRunService = require('@pkg/planck_runservice')

const replication = require('@ssystems/replication')
const scheduler = require('@server/scheduler')

const ECSProvider = {
  --[[
    Boots ahead of the gameplay providers, so the world and the replicator
    are ready by the time anything touches them.
  ]]
  Priority = 1000,
}

function ECSProvider.Init (self: Self)
  --[[
    Runs the Startup phase and the replication system's initializer now, so
    the replicator and the snapshot endpoint exist before the players
    system touches replecs or a client asks for its snapshot.
  ]]
  scheduler:run(replication.system)
end

function ECSProvider.Start (self: Self)
  --[[
    Connects the phases to RunService; from here on the systems run every
    frame.
  ]]
  scheduler:addPlugin(PlanckRunService.Plugin.new())
end

type Self = typeof(ECSProvider)
return ECSProvider
