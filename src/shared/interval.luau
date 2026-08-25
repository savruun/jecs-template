--!strict
--!optimize 2

--[[
  Returns a function that is true once every `period` seconds.
  Use it to throttle a system that must not run every frame.
]]
local function interval (period: number): () -> boolean
  local last: number? = nil

  return function (): boolean
    const now = os.clock()

    if not last then
      last = now
      return false
    end

    if now - (last :: number) < period then
      return false
    end

    last = now
    return true
  end
end

return interval
