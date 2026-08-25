--!strict
--!optimize 2

--[[
  Boots jecs and replecs, pulls the first world snapshot, then hands the
  frame loop to Planck.
]]

const Players = game:GetService('Players')

const PlanckRunService = require('@pkg/planck_runservice')

const net = require('@client/net')
const replicator = require('@client/replicator')
const replication = require('@csystems/replication')
const scheduler = require('@client/scheduler')

const ct = require('@shared/components')
const world = require('@shared/world')
const ref = require('@shared/ref')

const ECSProvider = {
  --[[
    Boots ahead of the gameplay providers, so the world and the replicator
    are ready by the time anything touches them.
  ]]
  Priority = 1000,
}

function ECSProvider.Init (self: Self)
  --[[
    Runs the Startup phase and the replication system's initializer now,
    ahead of the snapshot round trip below: replecs can only decode the
    snapshot once the component metadata and the global handler exist.
  ]]
  scheduler:run(replication.system)
end

function ECSProvider.Start (self: Self)
  --[[
    Yields. Chief spawns each Start on its own thread, so the other providers
    are not held up by the round trip.
  ]]
  const buf, variants = net.RecieveFull.Invoke()

  if buf then
    replicator:apply_full(buf, variants)
  end

  world:add(ref(Players.LocalPlayer), ct.Client)

  --[[
    Connects the phases to RunService; from here on the systems run every
    frame. Updates that landed during the round trip waited in the routes'
    queue and are published on the first frame.
  ]]
  scheduler:addPlugin(PlanckRunService.Plugin.new())
end

type Self = typeof(ECSProvider)
return ECSProvider
