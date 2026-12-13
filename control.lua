local MOD_PREFIX = "spp_"
local GUI_ROOT = MOD_PREFIX .. "relative_root"
local GUI_WINDOW = MOD_PREFIX .. "window"
local GUI_TOGGLE = MOD_PREFIX .. "toggle"
local GUI_CONTENT = MOD_PREFIX .. "content"
local GUI_REFRESH = MOD_PREFIX .. "refresh"
local GUI_CLOSE = MOD_PREFIX .. "close"

local FIELD_NAMES = {
  minutes = MOD_PREFIX .. "minutes",
  reserve = MOD_PREFIX .. "reserve",
  steam_kj = MOD_PREFIX .. "steam_kj",
  tank_capacity = MOD_PREFIX .. "tank_capacity",
  wagon_capacity = MOD_PREFIX .. "wagon_capacity",
  wagons = MOD_PREFIX .. "wagons",
  turbine_mw = MOD_PREFIX .. "turbine_mw"
}

local VALUE_NAMES = {
  current = MOD_PREFIX .. "value_current",
  average = MOD_PREFIX .. "value_average",
  median = MOD_PREFIX .. "value_median",
  peak = MOD_PREFIX .. "value_peak",
  theoretical = MOD_PREFIX .. "value_theoretical",
  steam_minute = MOD_PREFIX .. "value_steam_minute",
  storage = MOD_PREFIX .. "value_storage",
  tanks = MOD_PREFIX .. "value_tanks",
  trainloads = MOD_PREFIX .. "value_trainloads",
  turbine_current = MOD_PREFIX .. "value_turbine_current",
  turbine_average = MOD_PREFIX .. "value_turbine_average",
  turbine_median = MOD_PREFIX .. "value_turbine_median",
  turbine_peak = MOD_PREFIX .. "value_turbine_peak",
  turbine_full = MOD_PREFIX .. "value_turbine_full",
  turbine_existing = MOD_PREFIX .. "value_turbine_existing",
  turbine_peak_balance = MOD_PREFIX .. "value_turbine_peak_balance",
  turbine_full_balance = MOD_PREFIX .. "value_turbine_full_balance",
  consumers = MOD_PREFIX .. "value_consumers",
  note = MOD_PREFIX .. "value_note"
}

local DEFAULTS = {
  minutes = 30,
  reserve = 25,
  steam_kj = 97,
  tank_capacity = 25000,
  wagon_capacity = 50000,
  wagons = 4,
  turbine_mw = 5.82
}

local function ensure_storage()
  storage.spp = storage.spp or {}
  storage.spp.players = storage.spp.players or {}
end

local function player_state(player_index)
  ensure_storage()
  local state = storage.spp.players[player_index]
  if not state then
    state = {options = {}}
    storage.spp.players[player_index] = state
  end
  state.options = state.options or {}
  for key, value in pairs(DEFAULTS) do
    if state.options[key] == nil then state.options[key] = value end
  end
  return state
end

local function format_number(value, decimals)
  value = value or 0
  decimals = decimals or 1
  local factor = 10 ^ decimals
  local rounded = math.floor(value * factor + 0.5) / factor
  local integer, fraction = string.format("%." .. decimals .. "f", rounded):match("^(%-?%d+)%.?(%d*)$")
  local sign = ""
  if integer:sub(1, 1) == "-" then
    sign = "-"
    integer = integer:sub(2)
  end
  -- A space is used as an unambiguous thousands separator. A comma remains
  -- the decimal separator: 1 234,500 means one thousand two hundred thirty-four.
  integer = integer:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
  if decimals > 0 then return sign .. integer .. "," .. fraction end
  return sign .. integer
end

local function format_signed_integer(value)
  if value > 0 then return "+" .. format_number(value, 0) end
  return format_number(value, 0)
end

local function is_valid_pole(entity)
  return entity and entity.valid and entity.type == "electric-pole"
end

local function add_value_row(table_element, caption, name)
  table_element.add{type = "label", caption = caption}
  local value = table_element.add{type = "label", name = name, caption = "–"}
  value.style.font = "default-bold"
  value.style.horizontal_align = "right"
end

local function add_input_row(table_element, caption, name, value)
  table_element.add{type = "label", caption = caption}
  local field = table_element.add{
    type = "textfield",
    name = name,
    text = tostring(value),
    numeric = true,
    allow_decimal = true,
    allow_negative = false
  }
  field.style.width = 100
end

local function populate_content(parent, player)
  local content = parent.add{type = "flow", name = GUI_CONTENT, direction = "vertical"}
  content.style.padding = 8
  content.style.vertical_spacing = 8

  content.add{type = "label", caption = {"spp-gui.measurement-heading"}, style = "heading_2_label"}
  local measurement = content.add{type = "table", column_count = 2}
  measurement.style.horizontal_spacing = 18
  measurement.style.horizontally_stretchable = true
  add_value_row(measurement, {"spp-gui.current"}, VALUE_NAMES.current)
  add_value_row(measurement, {"spp-gui.average"}, VALUE_NAMES.average)
  add_value_row(measurement, {"spp-gui.median"}, VALUE_NAMES.median)
  add_value_row(measurement, {"spp-gui.peak"}, VALUE_NAMES.peak)
  add_value_row(measurement, {"spp-gui.theoretical"}, VALUE_NAMES.theoretical)
  add_value_row(measurement, {"spp-gui.consumers"}, VALUE_NAMES.consumers)
  local number_note = content.add{type = "label", caption = {"spp-gui.number-format-note"}}
  number_note.style.single_line = false
  number_note.style.maximal_width = 350

  content.add{type = "line"}
  content.add{type = "label", caption = {"spp-gui.parameters-heading"}, style = "heading_2_label"}
  local state = player_state(player.index)
  local inputs = content.add{type = "table", column_count = 2}
  inputs.style.horizontal_spacing = 18
  inputs.style.horizontally_stretchable = true
  add_input_row(inputs, {"spp-gui.minutes"}, FIELD_NAMES.minutes, state.options.minutes)
  add_input_row(inputs, {"spp-gui.reserve"}, FIELD_NAMES.reserve, state.options.reserve)
  add_input_row(inputs, {"spp-gui.steam-kj"}, FIELD_NAMES.steam_kj, state.options.steam_kj)
  add_input_row(inputs, {"spp-gui.tank-capacity"}, FIELD_NAMES.tank_capacity, state.options.tank_capacity)
  add_input_row(inputs, {"spp-gui.wagon-capacity"}, FIELD_NAMES.wagon_capacity, state.options.wagon_capacity)
  add_input_row(inputs, {"spp-gui.wagons"}, FIELD_NAMES.wagons, state.options.wagons)
  add_input_row(inputs, {"spp-gui.turbine-mw"}, FIELD_NAMES.turbine_mw, state.options.turbine_mw)

  content.add{type = "line"}
  content.add{type = "label", caption = {"spp-gui.results-heading"}, style = "heading_2_label"}
  local results = content.add{type = "table", column_count = 2}
  results.style.horizontal_spacing = 18
  results.style.horizontally_stretchable = true
  add_value_row(results, {"spp-gui.steam-minute"}, VALUE_NAMES.steam_minute)
  add_value_row(results, {"spp-gui.storage"}, VALUE_NAMES.storage)
  add_value_row(results, {"spp-gui.tanks"}, VALUE_NAMES.tanks)
  add_value_row(results, {"spp-gui.trainloads"}, VALUE_NAMES.trainloads)

  content.add{type = "line"}
  content.add{type = "label", caption = {"spp-gui.turbine-heading"}, style = "heading_2_label"}
  local turbines = content.add{type = "table", column_count = 2}
  turbines.style.horizontal_spacing = 18
  turbines.style.horizontally_stretchable = true
  add_value_row(turbines, {"spp-gui.turbine-current"}, VALUE_NAMES.turbine_current)
  add_value_row(turbines, {"spp-gui.turbine-average"}, VALUE_NAMES.turbine_average)
  add_value_row(turbines, {"spp-gui.turbine-median"}, VALUE_NAMES.turbine_median)
  add_value_row(turbines, {"spp-gui.turbine-peak"}, VALUE_NAMES.turbine_peak)
  add_value_row(turbines, {"spp-gui.turbine-full"}, VALUE_NAMES.turbine_full)
  add_value_row(turbines, {"spp-gui.turbine-existing"}, VALUE_NAMES.turbine_existing)
  add_value_row(turbines, {"spp-gui.turbine-peak-balance"}, VALUE_NAMES.turbine_peak_balance)
  add_value_row(turbines, {"spp-gui.turbine-full-balance"}, VALUE_NAMES.turbine_full_balance)
  local turbine_note = content.add{type = "label", caption = {"spp-gui.turbine-existing-note"}}
  turbine_note.style.single_line = false
  turbine_note.style.maximal_width = 350

  local note = content.add{type = "label", name = VALUE_NAMES.note, caption = {"spp-gui.initial-note"}}
  note.style.single_line = false
  note.style.maximal_width = 350
end

local function build_gui(player)
  local old = player.gui.relative[GUI_ROOT]
  if old and old.valid then old.destroy() end
  local old_window = player.gui.screen[GUI_WINDOW]
  if old_window and old_window.valid then old_window.destroy() end

  local root = player.gui.relative.add{
    type = "frame",
    name = GUI_ROOT,
    direction = "horizontal",
    anchor = {
      gui = defines.relative_gui_type.electric_network_gui,
      position = defines.relative_gui_position.right
    }
  }
  root.add{
    type = "button",
    name = GUI_TOGGLE,
    caption = {"spp-gui.open-calculator"},
    tooltip = {"spp-gui.open-calculator-tooltip"}
  }
end

local function open_window(player)
  local resolution = player.display_resolution
  local scale = player.display_scale
  local logical_width = resolution.width / scale
  local logical_height = resolution.height / scale
  local window_width = math.floor(math.min(390, math.max(310, logical_width - 80)))
  local scroll_height = math.floor(math.max(280, logical_height - 170))

  local window = player.gui.screen.add{
    type = "frame",
    name = GUI_WINDOW,
    direction = "vertical"
  }
  window.style.width = window_width

  local titlebar = window.add{type = "flow", direction = "horizontal"}
  titlebar.style.horizontally_stretchable = true
  titlebar.drag_target = window
  local title = titlebar.add{type = "label", caption = {"spp-gui.title"}, style = "frame_title"}
  title.drag_target = window
  local drag_space = titlebar.add{type = "empty-widget", style = "draggable_space_header"}
  drag_space.style.horizontally_stretchable = true
  drag_space.style.height = 24
  drag_space.drag_target = window
  titlebar.add{type = "button", name = GUI_REFRESH, caption = {"spp-gui.refresh"}}
  titlebar.add{
    type = "sprite-button",
    name = GUI_CLOSE,
    sprite = "utility/close",
    style = "frame_action_button",
    tooltip = {"spp-gui.close"}
  }

  local scroll = window.add{
    type = "scroll-pane",
    direction = "vertical",
    horizontal_scroll_policy = "never",
    vertical_scroll_policy = "auto"
  }
  scroll.style.width = window_width - 16
  scroll.style.maximal_height = scroll_height
  populate_content(scroll, player)
  window.force_auto_center()
end

local function get_open_pole(player)
  local state = player_state(player.index)
  local opened = player.opened
  local candidate = nil
  if is_valid_pole(opened) then
    candidate = opened
  elseif is_valid_pole(player.selected) then
    candidate = player.selected
  end
  if candidate then
    if state.pole ~= candidate then
      state.peak_mw = nil
      state.theoretical_mw = nil
      state.consumer_count = nil
      state.uncertain_count = nil
    end
    state.pole = candidate
    return candidate
  end
  if is_valid_pole(state.pole) then return state.pole end
  return nil
end

local function safe_property(object, property)
  local ok, value = pcall(function() return object[property] end)
  if ok then return value end
  return nil
end

local function statistics_ids(stats)
  local result = {}
  local quality_counts = safe_property(stats, "input_quality_counts")
  if quality_counts then
    local found = false
    for quality, counts in pairs(quality_counts) do
      for name, _ in pairs(counts) do
        result[#result + 1] = {name = name, quality = quality}
        found = true
      end
    end
    if found then return result end
  end
  local counts = safe_property(stats, "input_counts") or {}
  for name, _ in pairs(counts) do result[#result + 1] = name end
  return result
end

local function flow_value(stats, id, precision, sample_index)
  local params = {name = id, category = "input", precision_index = precision}
  if sample_index then params.sample_index = sample_index end
  local ok, value = pcall(function() return stats.get_flow_count(params) end)
  if not ok then
    -- This fallback makes quality-aware IDs degrade gracefully to the base
    -- prototype if a mod exposes incomplete quality statistics.
    if type(id) == "table" and id.name then
      params.name = id.name
      ok, value = pcall(function() return stats.get_flow_count(params) end)
    end
  end
  if ok and type(value) == "number" then return value end
  return 0
end

local function parent_electric_network(entity)
  local ok, sub_network = pcall(function() return entity.electric_network end)
  if not ok or not sub_network or not sub_network.valid then return nil end
  local parent_ok, parent = pcall(function() return sub_network.parent_network end)
  if parent_ok and parent and parent.valid then return parent end
  return nil
end

local function measured_power(pole, include_peak)
  local network = parent_electric_network(pole)
  local stats = network and network.statistics or pole.electric_network_statistics
  local ids = statistics_ids(stats)
  local current_jpt = 0
  local average_jpt = 0
  for _, id in pairs(ids) do
    current_jpt = current_jpt + flow_value(stats, id, defines.flow_precision_index.five_seconds, 1)
    average_jpt = average_jpt + flow_value(stats, id, defines.flow_precision_index.ten_minutes)
  end

  local peak_jpt = nil
  local median_jpt = nil
  if include_peak then
    peak_jpt = 0
    local samples = {}
    for sample = 1, 300 do
      local total = 0
      for _, id in pairs(ids) do
        total = total + flow_value(stats, id, defines.flow_precision_index.ten_minutes, sample)
      end
      samples[#samples + 1] = total
      if total > peak_jpt then peak_jpt = total end
    end
    table.sort(samples)
    median_jpt = (samples[150] + samples[151]) / 2
  end

  return current_jpt * 60 / 1000000,
         average_jpt * 60 / 1000000,
         peak_jpt and peak_jpt * 60 / 1000000 or nil,
         median_jpt and median_jpt * 60 / 1000000 or nil
end

local function belongs_to_network(entity, target_network)
  local ok, networks = pcall(function() return entity.electric_networks end)
  if ok and networks then
    for _, sub_network in pairs(networks) do
      if sub_network and sub_network.valid and sub_network.parent_network == target_network then
        return true
      end
    end
  end
  return parent_electric_network(entity) == target_network
end

local function theoretical_maximum(pole)
  local target_network = parent_electric_network(pole)
  if not target_network then return 0, 0, 0, {} end

  local watts = 0
  local consumers = 0
  local uncertain = 0
  local generator_outputs = {}
  local entities = pole.surface.find_entities_filtered{force = pole.force}

  for _, entity in pairs(entities) do
    if entity.valid and belongs_to_network(entity, target_network) then
      local prototype = entity.prototype
      local quality = safe_property(entity, "quality")
      local quality_name = quality and safe_property(quality, "name") or nil

      local production_ok, max_production = pcall(function()
        if quality_name then
          return prototype.get_max_energy_production(quality_name)
        end
        return prototype.get_max_energy_production()
      end)
      if production_ok and (max_production or 0) > 0 then
        generator_outputs[#generator_outputs + 1] = max_production * 60 / 1000000
      end

      local source = safe_property(prototype, "electric_energy_source_prototype")
      local priority = source and safe_property(source, "usage_priority") or nil
      if source and priority and string.find(priority, "input", 1, true) then
        -- Accumulators are intentionally excluded: their charging demand is
        -- storage demand rather than the machines' theoretical full load.
        if entity.type ~= "accumulator" then
          local max_ok, base = pcall(function()
            if quality_name then
              return prototype.get_max_energy_usage(quality_name)
            end
            return prototype.get_max_energy_usage()
          end)
          if not max_ok then
            base = safe_property(prototype, "energy_usage") or 0
          end

          local drain = safe_property(source, "drain") or 0
          local bonus = safe_property(entity, "consumption_bonus") or 0
          local multiplier = math.max(0, 1 + bonus)
          local entity_jpt = base * multiplier + drain
          if base > 0 then
            watts = watts + entity_jpt * 60
            consumers = consumers + 1
          else
            -- A drain can still be counted, but it does not describe the
            -- device's active maximum. Mark this consumer as uncertain.
            if drain > 0 then watts = watts + drain * 60 end
            local ok, input_limit = pcall(function()
              if source.get_input_flow_limit then
                return source.get_input_flow_limit(quality_name)
              end
              return 0
            end)
            if drain > 0 or (ok and (input_limit or 0) > 0) then
              uncertain = uncertain + 1
            end
          end
        end
      end
    end
  end
  return watts / 1000000, consumers, uncertain, generator_outputs
end

local function find_descendant(parent, name)
  if parent.name == name then return parent end
  for _, child in pairs(parent.children) do
    local found = find_descendant(child, name)
    if found then return found end
  end
  return nil
end

local function set_caption(content, name, caption)
  -- Named GUI elements inside tables are grandchildren of the content flow;
  -- LuaGuiElement indexing only searches direct children.
  local element = find_descendant(content, name)
  if element and element.valid then element.caption = caption end
end

local function refresh(player, expensive)
  local window = player.gui.screen[GUI_WINDOW]
  if not window or not window.valid then return end
  local content = find_descendant(window, GUI_CONTENT)
  if not content or not content.valid then return end

  local pole = get_open_pole(player)
  if not pole then
    set_caption(content, VALUE_NAMES.note, {"spp-gui.no-pole"})
    return
  end

  local state = player_state(player.index)
  local current, average, peak, median = measured_power(pole, expensive)
  if peak then state.peak_mw = peak end
  if median then state.median_mw = median end
  if expensive or state.theoretical_mw == nil then
    state.theoretical_mw, state.consumer_count, state.uncertain_count, state.generator_outputs = theoretical_maximum(pole)
  end

  local calculated_theoretical = state.theoretical_mw or 0
  local measured_floor = math.max(current, average, state.peak_mw or 0)
  -- A calculated technical maximum below an already observed load is
  -- impossible. In that case the measured value becomes the safe lower bound.
  local theoretical = math.max(calculated_theoretical, measured_floor)
  local measured_floor_used = measured_floor > calculated_theoretical + 0.0005
  local options = state.options
  local steam_per_minute = options.steam_kj > 0 and average * 60000 / options.steam_kj or 0
  local required_storage = steam_per_minute * options.minutes * (1 + options.reserve / 100)
  local tanks = options.tank_capacity > 0 and math.ceil(required_storage / options.tank_capacity) or 0
  local train_capacity = options.wagon_capacity * options.wagons
  local trainloads = train_capacity > 0 and required_storage / train_capacity or 0
  local turbine_current = options.turbine_mw > 0 and math.ceil(current / options.turbine_mw) or 0
  local turbine_average = options.turbine_mw > 0 and math.ceil(average / options.turbine_mw) or 0
  local turbine_median = options.turbine_mw > 0 and math.ceil((state.median_mw or average) / options.turbine_mw) or 0
  local turbine_peak = options.turbine_mw > 0 and math.ceil((state.peak_mw or measured_floor) / options.turbine_mw) or 0
  local turbine_full = options.turbine_mw > 0 and math.ceil(theoretical / options.turbine_mw) or 0
  local turbine_existing = 0
  if options.turbine_mw > 0 then
    local tolerance = math.max(0.001, options.turbine_mw * 0.02)
    for _, output_mw in pairs(state.generator_outputs or {}) do
      if math.abs(output_mw - options.turbine_mw) <= tolerance then
        turbine_existing = turbine_existing + 1
      end
    end
  end

  set_caption(content, VALUE_NAMES.current, format_number(current, 3) .. " MW")
  set_caption(content, VALUE_NAMES.average, format_number(average, 3) .. " MW")
  set_caption(content, VALUE_NAMES.median, state.median_mw and format_number(state.median_mw, 3) .. " MW" or "–")
  set_caption(content, VALUE_NAMES.peak, state.peak_mw and format_number(state.peak_mw, 3) .. " MW" or "–")
  set_caption(content, VALUE_NAMES.theoretical, format_number(theoretical, 3) .. " MW")
  set_caption(content, VALUE_NAMES.consumers, format_number(state.consumer_count or 0, 0) .. " Stück")
  set_caption(content, VALUE_NAMES.steam_minute, format_number(steam_per_minute, 0) .. " Dampf/min")
  set_caption(content, VALUE_NAMES.storage, format_number(required_storage, 0) .. " Dampf")
  set_caption(content, VALUE_NAMES.tanks, format_number(tanks, 0) .. " Stück")
  set_caption(content, VALUE_NAMES.trainloads, format_number(trainloads, 2) .. " Zugladungen")
  set_caption(content, VALUE_NAMES.turbine_current, format_number(turbine_current, 0) .. " Stück")
  set_caption(content, VALUE_NAMES.turbine_average, format_number(turbine_average, 0) .. " Stück")
  set_caption(content, VALUE_NAMES.turbine_median, format_number(turbine_median, 0) .. " Stück")
  set_caption(content, VALUE_NAMES.turbine_peak, format_number(turbine_peak, 0) .. " Stück")
  set_caption(content, VALUE_NAMES.turbine_full, format_number(turbine_full, 0) .. " Stück")
  set_caption(content, VALUE_NAMES.turbine_existing, format_number(turbine_existing, 0) .. " Stück")
  set_caption(content, VALUE_NAMES.turbine_peak_balance, format_signed_integer(turbine_existing - turbine_peak) .. " Stück")
  set_caption(content, VALUE_NAMES.turbine_full_balance, format_signed_integer(turbine_existing - turbine_full) .. " Stück")

  if measured_floor_used and (state.uncertain_count or 0) > 0 then
    set_caption(content, VALUE_NAMES.note, {"spp-gui.uncertain-floor-note", state.uncertain_count})
  elseif measured_floor_used then
    set_caption(content, VALUE_NAMES.note, {"spp-gui.measured-floor-note"})
  elseif (state.uncertain_count or 0) > 0 then
    set_caption(content, VALUE_NAMES.note, {"spp-gui.uncertain-note", state.uncertain_count})
  else
    set_caption(content, VALUE_NAMES.note, {"spp-gui.maximum-note"})
  end
end

local function reset_cached_analysis(state)
  state.peak_mw = nil
  state.median_mw = nil
  state.theoretical_mw = nil
  state.consumer_count = nil
  state.uncertain_count = nil
  state.generator_outputs = nil
end

script.on_init(function()
  ensure_storage()
  for _, player in pairs(game.players) do build_gui(player) end
end)

script.on_configuration_changed(function()
  ensure_storage()
  for _, player in pairs(game.players) do build_gui(player) end
end)

script.on_event(defines.events.on_player_created, function(event)
  build_gui(game.get_player(event.player_index))
end)

script.on_event(defines.events.on_gui_opened, function(event)
  if is_valid_pole(event.entity) then
    local state = player_state(event.player_index)
    if state.pole ~= event.entity then reset_cached_analysis(state) end
    state.pole = event.entity
  end
end)

script.on_event(defines.events.on_selected_entity_changed, function(event)
  local player = game.get_player(event.player_index)
  if player and is_valid_pole(player.selected) then
    local state = player_state(event.player_index)
    if state.pole ~= player.selected then reset_cached_analysis(state) end
    state.pole = player.selected
  end
end)

script.on_event(defines.events.on_gui_click, function(event)
  local element = event.element
  if not element or not element.valid then return end
  local player = game.get_player(event.player_index)
  if element.name == GUI_TOGGLE then
    local window = player.gui.screen[GUI_WINDOW]
    if window and window.valid then
      window.destroy()
    else
      open_window(player)
      refresh(player, true)
    end
  elseif element.name == GUI_REFRESH then
    local state = player_state(player.index)
    reset_cached_analysis(state)
    refresh(player, true)
  elseif element.name == GUI_CLOSE then
    local window = player.gui.screen[GUI_WINDOW]
    if window and window.valid then window.destroy() end
  end
end)

script.on_event(defines.events.on_gui_text_changed, function(event)
  local element = event.element
  if not element or not element.valid then return end
  local key = nil
  for option_key, element_name in pairs(FIELD_NAMES) do
    if element.name == element_name then key = option_key break end
  end
  if not key then return end

  local value = tonumber(element.text)
  if not value or value < 0 then return end
  local state = player_state(event.player_index)
  state.options[key] = value
  refresh(game.get_player(event.player_index), false)
end)

script.on_nth_tick(60, function()
  for _, player in pairs(game.connected_players) do refresh(player, false) end
end)
