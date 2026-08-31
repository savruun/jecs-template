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
const ref = require('@lib/ref')

local function REPLICATION ()
  --[[ Hooks ]]
  world:set(
    ct.player,
    replecs.custom_handler,
    function (player: Player): jecs.Entity<any>
      return ref(player)
    end
  )

  --[[ Custom Serialization ]]
  world:set(
    ct.transform,
    replecs.serdes,
    {
      bytespan = 24,
      serialize = function (transform: CFrame): buffer
        const buf = buffer.create(24)
        const x, y, z = transform.X, transform.Y, transform.Z
        const rx, ry, rz = transform:ToEulerAnglesXYZ()

        buffer.writef32(buf, 0, x)
        buffer.writef32(buf, 4, y)
        buffer.writef32(buf, 8, z)
        buffer.writef32(buf, 12, rx)
        buffer.writef32(buf, 16, ry)
        buffer.writef32(buf, 20, rz)

        return buf
      end,
      deserialize = function (buf: buffer): CFrame
        const position = CFrame.new(buffer.readf32(buf, 0), buffer.readf32(buf, 4), buffer.readf32(buf, 8))
        const rotation = CFrame.Angles(buffer.readf32(buf, 12), buffer.readf32(buf, 16), buffer.readf32(buf, 20))

        return position * rotation
      end,
    }
  )

  --[[ Custom IDs ]]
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
  name = 'setup_replication',
  system = REPLICATION,
  phase = planck.Phase.Startup,
}
