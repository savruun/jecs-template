--[[
  Wires the jabby debugger.

  `attach` registers the world applet and adds the planck-jabby plugin to
  the given scheduler. The plugin publishes every system to jabby's
  scheduler applets. Outside Studio `attach` does nothing, and jabby's own
  traffic check also rejects players outside Studio.

  On the client, F4 opens the jabby home widget.
]]

const ContextActionService = game:GetService('ContextActionService')
const RunService = game:GetService('RunService')

const jabby = require('@pkg/jabby')
const planck = require('@pkg/planck')
const planck_jabby = require('@pkg/planck_jabby')

const world = require('@shared/world')

const debugger = {}

function debugger.attach<U...> (scheduler: planck.Scheduler<U...>)
  if not RunService:IsStudio() then
    return
  end

  jabby.register({
    applet = jabby.applets.world,
    name = if RunService:IsServer()
      then
        'server'
      else
        'client',
    configuration = { world = world },
  })

  scheduler:addPlugin(planck_jabby.new())

  if RunService:IsClient() then
    const client = jabby.obtain_client()

    local function open_home (_, state: Enum.UserInputState)
      if state == Enum.UserInputState.Begin then
        client.spawn_app(client.apps.home, nil)
      end
    end

    ContextActionService:BindAction('Open Jabby Home', open_home, false, Enum.KeyCode.F4)
  end
end

return debugger
