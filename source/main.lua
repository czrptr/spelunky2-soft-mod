-- SOFT MOD
meta = {
  name = "Soft",
  version = "0.1",
  description = "A gentler Spelunky experience",
  author = "Quasar",
}

-- ==============================================================================

local TICS_PER_SECOND <const> = 60

local GHOST_TIME <const> = {
  DEFAULT = 180,
  MIN = 1,
  MAX = 600,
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

local function on_level()
  set_ghost_spawn_times(
    options.ghost_time_limit * TICS_PER_SECOND,
    9000 --[[this arg doesn't do anything]])
end

-- ==============================================================================

register_option_int(
  "ghost_time_limit",
  "Time until the ghost spaws (in seconds)",
  GHOST_TIME.DEFAULT,
  GHOST_TIME.MIN,
  GHOST_TIME.MAX)

set_callback(save_options, ON.SAVE)
set_callback(load_options, ON.LOAD)

set_callback(on_level, ON.LEVEL);
