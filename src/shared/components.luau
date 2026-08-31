--[[
  Every component the game replicates or queries.

  Declarations only. Registering them with replecs (names, serdes, custom
  ids) happens once in the Startup systems under `@systems/Setup`.

  Both sides require this module, so both sides declare the same names.
]]

const jecs = require('@pkg/jecs')

const ct = {
  player = jecs.component<<Player>>(),
  Client = jecs.tag(),
  transform = jecs.component<<CFrame>>(),
  size = jecs.component<<Vector3>>(),
  color = jecs.component<<Color3>>(),
  model = jecs.component<<BasePart>>(),
  lifetime = jecs.component<<number>>(),
  spawned_at = jecs.component<<number>>(),
  cleanup = jecs.component<<(entity: jecs.Entity) -> ()>>(),
}

for name, component in ct do
  jecs.meta(component, jecs.Name, name)
end

return table.freeze(ct)
