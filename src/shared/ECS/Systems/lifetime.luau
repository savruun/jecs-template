--!strict
--!optimize 2

--- Deletes entities that outlived their Lifetime.

const ct = require('@ecs/components')
const scheduler = require('@ecs/scheduler')
const world = require('@ecs/world')

const query = world:query(ct.SpawnedAt, ct.Lifetime):cached()

local function LIFETIME ()
  const now = os.clock()

  for entity, spawnedAt, lifetime in query:iter() do
    if now - spawnedAt > lifetime then
      world:delete(entity)
    end
  end
end

scheduler.System(LIFETIME)
return LIFETIME
