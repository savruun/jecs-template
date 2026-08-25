const Chief = require('@pkg/Core')
const Lifecycles = require('@pkg/Lifecycles')
const Dependencies = require('@pkg/Dependencies')

Chief.new():AddModules(script.Providers:GetChildren()):AddExtensions({
  Lifecycles.new({
    -- Add lifecycles here.
    Lifecycles.Local.CharacterAdded,
  }),
  Dependencies.new(),
}):Start()
