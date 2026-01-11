-- Shulker Box Mod - Control Script
-- Handles inventory preservation when mining placed shulker boxes

-- ============================================================================
-- GLOBAL STATE
-- ============================================================================

local pending_inventories = {}  -- Store contents when mining placed shulkers

-- ============================================================================
-- UTILITY FUNCTIONS
-- ============================================================================

local function get_player(player_index)
  local player = game.get_player(player_index)
  if player and player.valid then
    return player
  end
  return nil
end

-- Safely copy item stack data
local function copy_stack_data(stack)
  if not stack or not stack.valid_for_read then return nil end
  return {
    name = stack.name,
    count = stack.count
  }
end

-- ============================================================================
-- PLACED SHULKER MINING - Save and restore contents
-- ============================================================================

-- When a placed shulker is about to be mined, save its contents
script.on_event(defines.events.on_pre_player_mined_item, function(event)
  local entity = event.entity
  if not entity or not entity.valid then return end
  if entity.name ~= "shulker-box-placed" then return end

  local inventory = entity.get_inventory(defines.inventory.chest)
  if not inventory then return end

  -- Save contents even if empty (to track that we need to fill the result)
  local contents = {}
  local has_items = false

  for i = 1, #inventory do
    local stack = inventory[i]
    if stack and stack.valid_for_read then
      contents[i] = copy_stack_data(stack)
      has_items = true
    end
  end

  -- Store the contents with entity's unit number as key
  pending_inventories[entity.unit_number] = {
    contents = contents,
    has_items = has_items,
    player_index = event.player_index,
    tick = event.tick
  }
end)

-- After mining, transfer contents to the shulker-box item player received
script.on_event(defines.events.on_player_mined_entity, function(event)
  local entity = event.entity
  if not entity or entity.name ~= "shulker-box-placed" then return end

  -- Find our saved data
  local saved_data = nil
  local saved_unit = nil

  for unit_number, data in pairs(pending_inventories) do
    if data.player_index == event.player_index and (event.tick - data.tick) < 10 then
      saved_data = data
      saved_unit = unit_number
      break
    end
  end

  if not saved_data or not saved_data.has_items then
    if saved_unit then
      pending_inventories[saved_unit] = nil
    end
    return
  end

  local player = get_player(event.player_index)
  if not player then
    pending_inventories[saved_unit] = nil
    return
  end

  -- Find the shulker-box we just received in player's inventory
  local main_inventory = player.get_main_inventory()
  if not main_inventory then
    pending_inventories[saved_unit] = nil
    return
  end

  -- Look for an empty shulker-box to fill with our saved contents
  for i = 1, #main_inventory do
    local stack = main_inventory[i]
    if stack and stack.valid_for_read and stack.name == "shulker-box" then
      local shulker_inv = stack.get_inventory(defines.inventory.item_main)
      if shulker_inv and shulker_inv.is_empty() then
        -- Found an empty shulker - fill it with saved contents
        for slot, item_data in pairs(saved_data.contents) do
          if item_data and shulker_inv[slot] then
            shulker_inv[slot].set_stack({
              name = item_data.name,
              count = item_data.count
            })
          end
        end
        break
      end
    end
  end

  pending_inventories[saved_unit] = nil
end)

-- ============================================================================
-- CLEANUP
-- ============================================================================

-- Periodic cleanup of old pending data
script.on_event(defines.events.on_tick, function(event)
  if event.tick % 600 == 0 then  -- Every 10 seconds
    local current_tick = event.tick
    for unit_number, data in pairs(pending_inventories) do
      if data.tick and (current_tick - data.tick) > 600 then
        pending_inventories[unit_number] = nil
      end
    end
  end
end)

-- ============================================================================
-- CRAFTING WARNING - Warn player if converting non-empty shulker
-- ============================================================================

script.on_event(defines.events.on_player_crafted_item, function(event)
  if event.recipe.name ~= "shulker-box-placer" then return end

  local player = get_player(event.player_index)
  if player then
    player.create_local_flying_text{
      text = "Shulker converted. Items inside were lost!",
      position = player.position,
      color = {r = 1, g = 0.5, b = 0}
    }
  end
end)
