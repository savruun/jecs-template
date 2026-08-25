--!strict
--!optimize 2

--[[
  Runs an entity's Cleanup callback when the component leaves the world,
  which includes the entity being deleted. Use it to release instances.
]]

const planck = require('@pkg/planck')
const jecs = require('@pkg/jecs')

const ct = require('@shared/components')
const world = require('@shared/world')

local function CLEANUP ()
  world:removed(
    ct.cleanup,
    function (entity: jecs.Entity)
      const cleanup = world:get(entity, ct.cleanup)

      if cleanup then
        cleanup(entity)
      end
    end
  )
end

return {
  name = 'cleanup',
  system = CLEANUP,
  phase = planck.Phase.Startup,
}
