--!strict
--!optimize 2

-- Boots jecs and replecs, and hands the frame loop to Planck.

const replecs = require('@pkg/replecs')
const PlanckRunService = require('@pkg/planck_runservice')

const replicator = require('@server/replicator')
const replication = require('@ssystems/replication')
const scheduler = require('@server/scheduler')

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
    Runs the Startup phase and the replication system's initializer now, so
    the replicator and the snapshot endpoint exist before the PlayerAdded
    lifecycle below touches replecs or a client asks for its snapshot.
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

--[[
  Chief fires this for players who were already in the game when the
  lifecycle wired up, so the loop that catches existing players is not
  needed here.
]]
function ECSProvider.PlayerAdded (self: Self, player: Player)
  const entity = ref(player)

  world:set(entity, ct.player, player)
  world:add(entity, replecs.networked)

  --[[
    The client cannot read a raw entity id, so the Player component travels
    as a custom id and the client resolves it to its own entity.
  ]]
  replicator:set_custom(entity, ct.player)
  replicator:set_reliable(entity, ct.player)
end

function ECSProvider.PlayerRemoving (self: Self, player: Player)
  const entity = ref.search(player)

  if entity then
    world:delete(entity)
    ref.unlist(player)
  end
end

type Self = typeof(ECSProvider)
return ECSProvider
