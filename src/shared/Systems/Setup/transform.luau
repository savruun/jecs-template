--!strict
--!optimize 2

--[[
  Custom encoding for Transform: 24 bytes instead of the default variant
  encoding. Position and rotation both survive the round trip.
]]

const planck = require('@pkg/planck')
const replecs = require('@pkg/replecs')

const ct = require('@shared/components')
const world = require('@shared/world')

local function SERIALIZE_TRANSFORM ()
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
end

return {
  name = 'serialize_transform',
  system = SERIALIZE_TRANSFORM,
  phase = planck.Phase.Startup,
}
