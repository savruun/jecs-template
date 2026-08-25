--!strict
--!optimize 2

--[[
  The replecs instance both sides share.

  `replecs.create` only fills in the half that matches the context, so read
  it through `@client/replicator` or `@server/replicator` instead of taking
  `.client` or `.server` from here.
]]

const replecs = require('@pkg/replecs')
const world = require('@shared/world')

return replecs.create(world)
