--[[
  The jecs world.

  Replecs preregisters its own ids through `jecs.component()` when it is
  required, and `jecs.world()` only reserves the ids that exist at the moment
  it runs. Requiring replecs here, before the world is built, is what stops
  the order from depending on which module happens to load first.
]]

const jecs = require('@pkg/jecs')

require('@pkg/replecs')
require('@shared/components')

return jecs.world()
