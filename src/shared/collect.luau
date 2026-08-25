--!optimize 2

--[[
  From the official jecs repo (modules/collect.luau).

  Collects a signal's firings into a queue and returns an iterator that
  drains it, plus the connection. A system drains the queue on its own
  schedule, so the world is only modified from inside systems instead of
  signal callbacks.
]]

local function collect (signal)
  local enqueued = {}

  local i = 0

  const connection = signal:Connect(function (...)
    table.insert(enqueued, { ... })
    i += 1
  end)

  return function (): any
    if i == 0 then
      return
    end

    i -= 1

    const args: any = table.remove(enqueued, 1)

    return unpack(args)
  end, connection
end

type Signal<T... = ...any> = {
  Connect: (self: Signal<T...>, callback: (T...) -> ()) -> RBXScriptConnection,
  ConnectParallel: (self: Signal<T...>, callback: (T...) -> ()) -> RBXScriptConnection,
  Once: (self: Signal<T...>, callback: (T...) -> ()) -> RBXScriptConnection,
  Wait: (self: Signal<T...>) -> (T...),
}

return collect :: <T...>(Signal<T...>) -> (() -> (T...), RBXScriptConnection)
