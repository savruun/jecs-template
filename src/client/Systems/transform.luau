--!strict
--!optimize 2

--[[
  Pushes every entity's Transform onto the part that renders it. Runs on
  PostUpdate, after the gameplay systems have moved things.

  The parts and the CFrames come straight out of the archetype columns, so
  BulkMoveTo receives two arrays that are already aligned. That is one engine
  call per archetype instead of one property write per entity.
]]

const Workspace = game:GetService('Workspace')

const PlanckRunService = require('@pkg/planck_runservice')

const ct = require('@shared/components')
const world = require('@shared/world')

const query = world:query(ct.model, ct.transform):cached()

local function TRANSFORM ()
  for _, archetype in query:archetypes() do
    const models = archetype.columns[world.component_index[ct.model].records[archetype.id]]
    const transforms = archetype.columns[world.component_index[ct.transform].records[archetype.id]]

    Workspace:BulkMoveTo(models, transforms)
  end
end

return {
  name = 'transform',
  system = TRANSFORM,
  phase = PlanckRunService.Phases.PostUpdate,
}
