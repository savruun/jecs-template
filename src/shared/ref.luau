--!optimize 2

const jecs = require('@pkg/jecs')
const world = require('@shared/world')

local refs: { [any]: any } = {}

--[[
  Gets an entity the given key references to.
  If the key is nil, an entirely new entity is created and returned.
  If the key doesn't reference an entity, a new entity is made for it to reference and returned.
  @param key any
]]
local function ref (key: any, initer: ((entity: jecs.Entity) -> ())?): jecs.Entity
  if not key then
    return world:entity()
  end

  local entity = refs[key]
  if not entity then
    entity = world:entity()

    if initer then
      initer(entity)
    end

    refs[key] = entity
  end

  return entity
end

-- For the `__call`` metamethod
local function __call (_, key: any, initer: (entity: jecs.Entity) -> ())
  return ref(key, initer)
end

local function search (key: any)
  if not key then
    return nil
  end
  const entity = refs[key]

  if not entity then
    return nil
  end

  return entity
end

function set (key: any, entity: jecs.Entity)
  refs[key] = entity
end

function unlist (key: any)
  if not key then
    return
  end
  refs[key] = nil
end

const metatable = {
  __call = __call,
}

const lib = {
  set = set,
  search = search,
  unlist = unlist,
}

const REF = (setmetatable :: any)(lib, metatable) :: typeof(ref) & typeof(setmetatable(lib, metatable))

return REF
