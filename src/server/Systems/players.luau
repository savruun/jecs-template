--!strict
--!optimize 2

--[[
  Mirrors Players into the world.

  PlayerAdded and PlayerRemoving fire between frames, so the system is an
  initializer: the outer function connects the signals into queues once,
  and the returned function drains them every frame. The world is only
  modified from inside systems.
]]

const Players = game:GetService('Players')

const jecs = require('@pkg/jecs')
const replecs = require('@pkg/replecs')
const PlanckRunService = require('@pkg/planck_runservice')

const replicator = require('@server/replicator')

const ct = require('@shared/components')
const collect = require('@shared/collect')
const world = require('@shared/world')
const ref = require('@shared/ref')

local function addPlayer (player: Player)
  const entity = ref(player)

  world:set(entity, ct.player, player)
  world:add(entity, replecs.networked)

  --[[
    The client cannot read a raw entity id, so the Player component travels
    as a custom id and the client resolves it to its own entity.
  ]]
  -- replecs isn't generic over the entity's phantom type, so the typed
  -- entity narrows through `Entity<any>` at its boundary.
  replicator:set_custom(entity :: jecs.Entity<any>, ct.player)
  replicator:set_reliable(entity :: jecs.Entity<any>, ct.player)
end

local function removePlayer (player: Player)
  const entity = ref.search<<Player>>(player)

  if entity then
    world:delete(entity)
    ref.unlist(player)
  end
end

local function PLAYERS ()
  const playerAdded = collect(Players.PlayerAdded)
  const playerRemoving = collect(Players.PlayerRemoving)

  --[[
    Players who joined before the signals connected never reach the queues,
    so the first run picks them up directly.
  ]]
  for _, player in Players:GetPlayers() do
    addPlayer(player)
  end

  return function ()
    for player in playerAdded do
      addPlayer(player)
    end

    for player in playerRemoving do
      removePlayer(player)
    end
  end
end

return {
  name = 'players',
  system = PLAYERS,
  phase = PlanckRunService.Phases.PreUpdate,
}
