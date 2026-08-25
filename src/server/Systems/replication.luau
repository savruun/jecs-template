--!strict
--!optimize 2

--[[
  Collects what changed in the world and queues it for each player.

  The system is an initializer: the outer function runs only once, wires the
  replicator and the snapshot endpoint, and returns the function Planck runs
  every frame. The ECS provider runs it during Init, so both exist before
  the first player asks for a snapshot.
]]

const PlanckRunService = require('@pkg/planck_runservice')

const net = require('@server/net')
const replicator = require('@server/replicator')
const routes = require('@shared/routes')
const interval = require('@shared/interval')

local function REPLICATION ()
  replicator:init()

  net.RecieveFull.On(
    function (player)
      --[[
        One snapshot per player. Replaying it would duplicate every entity
        the client already holds.
      ]]
      if replicator:is_player_ready(player) then
        return nil, nil
      end

      replicator:mark_player_ready(player)
      return replicator:get_full(player)
    end
  )

  --[[
    Sending every frame wastes bandwidth on state that barely moves. 20 Hz
    for reliable state, 30 Hz for unreliable state that tolerates loss.
  ]]
  const reliableTick = interval(1 / 20)
  const unreliableTick = interval(1 / 30)

  --[[
    Runs on PostUpdate, after the gameplay systems, so it picks up what they
    changed this frame rather than next frame. Replecs only produces packets
    for players it has marked ready, so a client that has not asked for its
    snapshot yet receives nothing here.
  ]]
  return function ()
    if reliableTick() then
      for player, buf, variants in replicator:collect_updates() do
        routes.ReliableUpdates:send(buf, variants):to(player)
      end
    end

    if unreliableTick() then
      for player, buf, variants in replicator:collect_unreliable() do
        routes.UnreliableUpdates:send(buf, variants):to(player)
      end
    end
  end
end

return {
  name = 'replication',
  system = REPLICATION,
  phase = PlanckRunService.Phases.PostUpdate,
}
