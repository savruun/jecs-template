--!strict
--!optimize 2

--[[
  Network routes for component replication.

  YetAnotherNet gives each route an id from an incrementing counter, so the
  client and the server only agree on which route is which when both create
  them in the same order. Declaring every route here, in one shared module,
  is what keeps that true. Add new routes at the bottom of the table.

  `beginFrame` and `endFrame` bracket the frame. Both have to run, every
  frame, or no packet ever moves: `beginFrame` publishes the packets that
  arrived since the last frame, and `endFrame` flushes everything a system
  queued during this one.
]]

const Net = require('@pkg/yetanothernet')
const Route = Net.Route

--[[
  The payload every update route carries: a serialized buffer plus its
  variant tables. `Route.new` cannot infer it from the configuration table,
  so the routes are pinned with a cast.
]]
const ReliableUpdates: Net.Route<buffer, { { any } }> = Route.new({ Channel = 'Reliable' })
const UnreliableUpdates: Net.Route<buffer, { { any } }> = Route.new({ Channel = 'Unreliable' })

const beginFrame, endFrame = Net.createHook({ ReliableUpdates, UnreliableUpdates })

return table.freeze({
  ReliableUpdates = ReliableUpdates,
  UnreliableUpdates = UnreliableUpdates,
  beginFrame = beginFrame,
  endFrame = endFrame,
})
