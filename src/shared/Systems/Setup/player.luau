--!strict
--!optimize 2

--[[
  Resolves a Player to the same entity on both sides.

  Entity ids are local to each world, so the server cannot send one and
  expect it to mean anything. The Player component travels as a Player
  instance instead, and the receiving side looks up its own entity for it:
  through the custom handler when it rides along another entity, and through
  the `player` custom id when it addresses the player's own entity.
]]

const planck = require('@pkg/planck')
const jecs = require('@pkg/jecs')
const replecs = require('@pkg/replecs')

const ct = require('@shared/components')
const replicator = require('@shared/replicator')
const world = require('@shared/world')
const ref = require('@shared/ref')

local function PLAYER ()
  world:set(
    ct.player,
    replecs.custom_handler,
    function (player: Player): jecs.Entity<any>
      return ref(player)
    end
  )

  replicator:register_custom_id(
    replecs.create_custom_id(
      'player',
      function (ctx): jecs.Entity<any>
        return ref(ctx.component(ct.player))
      end
    )
  )
end

return {
  name = 'player',
  system = PLAYER,
  phase = planck.Phase.Startup,
}
