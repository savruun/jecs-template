--!strict
--!optimize 2

--[[
  Registers every shared component with replecs, once, on the Startup phase.

  Every component carries its name, because replecs matches components
  across the network by name. `shared` puts them in that lookup; it does not
  by itself replicate anything.
]]

const planck = require('@pkg/planck')
const jecs = require('@pkg/jecs')
const replecs = require('@pkg/replecs')

const ct = require('@shared/components')
const world = require('@shared/world')

local function COMPONENTS ()
  for name, component in (ct :: any) :: { [string]: jecs.Entity } do
    world:set(component, jecs.Name, name)
    world:add(component, replecs.shared)
  end
end

return {
  name = 'components',
  system = COMPONENTS,
  phase = planck.Phase.Startup,
}
