--!optimize 2

const jecs = require('@pkg/jecs')
const world = require('@shared/world')

local refs: { [any]: any } = {}

--[[
  Gets an entity the given key references to.
  If the key is nil, an entirely new entity is created and returned.
  If the key doesn't reference an entity, a new entity is made for it to reference and returned.
  The returned entity is typed after the key: `ref(player)` returns a `jecs.Entity<Player>`.
  @param key T?
]]
local function ref<T> (key: T?, initer: ((entity: jecs.Entity<T>) -> ())?): jecs.Entity<T>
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
local function __call<T> (_, key: T?, initer: ((entity: jecs.Entity<T>) -> ())?): jecs.Entity<T>
  return ref(key, initer)
end

--[[
  Looks up the entity the given key references, without creating one.
  Returns nil if the key is nil or nothing is listed under it.
  @param key any
]]
local function search<T> (key: any): jecs.Entity<T>?
  if not key then
    return nil
  end

  const entity = refs[key]
  if not entity then
    return nil
  end

  return entity
end

--[[
  Lists an existing entity under the given key, overwriting any previous reference.
  @param key any
]]
function set<T> (key: any, entity: jecs.Entity<T>)
  refs[key] = entity
end

--[[
  Removes the reference listed under the given key, if any.
  The entity itself is untouched.
  @param key any
]]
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

const REF: setmetatable<typeof(lib), typeof(metatable)> = setmetatable(lib, metatable)

return REF
