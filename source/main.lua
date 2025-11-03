-- SOFT MOD
meta = {
  name = "Soft",
  version = "0.1",
  description = "A gentler Spelunky experience",
  author = "Quasar",
}

-- ==============================================================================

local TICS_PER_SECOND <const> = 60
local SECONDS_PER_MINUTE <const> = 60

local GHOST_TIME <const> = {
  DEFAULT = 4,
  MIN = 0.5,
  MAX = 10,
}

local DISCOUNT <const> = {
  DEFAULT = 10,
  MIN = 0,
  MAX = 100,
}

local STARTING_HEALTH <const> = {
  DEFAULT = 1,
  MIN = 0,
  MAX = 99,
}

local STARTING_BOMBS <const> = {
  DEFAULT = 1,
  MIN = 0,
  MAX = 99,
}

local STARTING_ROPES <const> = {
  DEFAULT = 1,
  MIN = 0,
  MAX = 99,
}

-- ==============================================================================

---@param save_context SaveContext
local function save_options(save_context)
  save_context:save(json.encode(options))
end

---@param load_context LoadContext
local function load_options(load_context)
  local options_str = load_context:load()
  if options_str ~= '' then
    options = json.decode(options_str)
  end
end

local function on_start()
  for _, player in ipairs(get_local_players()) do
    player.health = player.health + options.starting_health
    player.inventory.bombs = player.inventory.bombs + options.starting_bombs
    player.inventory.ropes = player.inventory.ropes + options.starting_ropes
  end
end

local function on_level()
  local TIME_LIMIT <const> =
      math.tointeger(options.ghost_time_limit * SECONDS_PER_MINUTE * TICS_PER_SECOND)
  set_ghost_spawn_times(
    TIME_LIMIT --[[@as integer]],
    9000 --[[this arg doesn't do anything]])

  for _, item_id in ipairs(get_entities_by(0, MASK.ITEM, LAYER.BOTH)) do
    local item = get_entity(item_id) --[[@as Movable]]
    if test_flag(item.flags, ENT_FLAG.SHOP_ITEM) then
      item.price = math.floor(item.price * (1.0 - options.discount / 100.0))
    end
  end
end

-- ==============================================================================

register_option_float(
  "discount",
  "Percentage discount on all shop items",
  DISCOUNT.DEFAULT,
  DISCOUNT.MIN,
  DISCOUNT.MAX)

register_option_float(
  "ghost_time_limit",
  "Time until the ghost spaws (in minutes)",
  GHOST_TIME.DEFAULT,
  GHOST_TIME.MIN,
  GHOST_TIME.MAX)

register_option_int(
  "starting_health",
  "Number of additional hit points each player starts with",
  STARTING_HEALTH.DEFAULT,
  STARTING_HEALTH.MIN,
  STARTING_HEALTH.MAX)

register_option_int(
  "starting_bombs",
  "Number of additional bombs each player starts with",
  STARTING_BOMBS.DEFAULT,
  STARTING_BOMBS.MIN,
  STARTING_BOMBS.MAX)

register_option_int(
  "starting_ropes",
  "Number of additional ropes each player starts with",
  STARTING_ROPES.DEFAULT,
  STARTING_ROPES.MIN,
  STARTING_ROPES.MAX)

set_callback(save_options, ON.SAVE)
set_callback(load_options, ON.LOAD)

set_callback(on_start, ON.START)
set_callback(on_level, ON.LEVEL)
