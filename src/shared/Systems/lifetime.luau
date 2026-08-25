--!strict
--!optimize 2

-- Deletes entities that outlived their Lifetime.

const PlanckRunService = require('@pkg/planck_runservice')

const ct = require('@shared/components')
const world = require('@shared/world')

const query = world:query(ct.spawned_at, ct.lifetime):cached()

local function LIFETIME ()
  const now = os.clock()

  for entity, spawnedAt, lifetime in query do
    if now - spawnedAt > lifetime then
      world:delete(entity)
    end
  end
end

return {
  name = 'lifetime',
  system = LIFETIME,
  phase = PlanckRunService.Phases.Update,
}
