--!strict
--!optimize 2

--[[
  Every component the game replicates or queries.

  Declarations only. Registering them with replecs (names, serdes, custom
  ids) happens once in the Startup systems under `@systems/Setup`.

  Both sides require this module, so both sides declare the same names.
]]

const jecs = require('@pkg/jecs')
const world = require('@shared/world')
const ct = {
  --[[
    The player an entity belongs to. Replicated through a custom id, so the
    client resolves it to the same entity the server used.
  ]]
  player = world:component() :: jecs.Entity<Player>,
  -- Marks the entity of the player running this client. Client only.
  Client = world:entity(),
  transform = world:component() :: jecs.Entity<CFrame>,
  size = world:component() :: jecs.Entity<Vector3>,
  color = world:component() :: jecs.Entity<Color3>,
  -- The part that renders an entity. Client only, never replicated.
  model = world:component() :: jecs.Entity<BasePart>,
  -- Seconds the entity lives for, counted from `spawned_at`.
  lifetime = world:component() :: jecs.Entity<number>,
  spawned_at = world:component() :: jecs.Entity<number>,
  -- Runs once when the entity is deleted. Use it to release instances.
  cleanup = world:component() :: jecs.Entity<(entity: jecs.Entity) -> ()>,
}

return table.freeze(ct)
