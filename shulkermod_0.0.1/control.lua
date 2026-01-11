-- Shulker Box Mod - Control Script
-- Handles inventory preservation when mining placed shulker boxes

-- Store entity inventories before they are destroyed
local pending_inventories = {}

-- When a placed shulker box is about to be mined, save its contents
script.on_event(defines.events.on_pre_player_mined_item, function(event)
  local entity = event.entity
  if entity and entity.valid and entity.name == "shulker-box-placed" then
    local inventory = entity.get_inventory(defines.inventory.chest)
    if inventory and not inventory.is_empty() then
      local contents = {}
      for i = 1, #inventory do
        local stack = inventory[i]
        if stack and stack.valid_for_read then
          contents[i] = {
            name = stack.name,
            count = stack.count,
            health = stack.health,
            durability = stack.durability
          }
          -- Handle items with inventory (nested shulkers)
          if stack.is_item_with_inventory then
            local inner = stack.get_inventory(defines.inventory.item_main)
            if inner then
              contents[i].inner_contents = {}
              for j = 1, #inner do
                local inner_stack = inner[j]
                if inner_stack and inner_stack.valid_for_read then
                  contents[i].inner_contents[j] = {
                    name = inner_stack.name,
                    count = inner_stack.count
                  }
                end
              end
            end
          end
        end
      end
      pending_inventories[entity.unit_number] = {
        contents = contents,
        player_index = event.player_index
      }
    end
  end
end)

-- After mining, insert contents into the player's new shulker-box item
script.on_event(defines.events.on_player_mined_entity, function(event)
  local entity = event.entity
  if entity and entity.name == "shulker-box-placed" then
    local unit_number = event.buffer and event.entity.unit_number
    -- The entity might not have a unit_number at this point, try to find pending data
    for saved_unit, data in pairs(pending_inventories) do
      if data.player_index == event.player_index then
        local player = game.get_player(event.player_index)
        if player then
          -- Find the shulker-box in player inventory or buffer
          local main_inventory = player.get_main_inventory()
          if main_inventory then
            for i = 1, #main_inventory do
              local stack = main_inventory[i]
              if stack and stack.valid_for_read and stack.name == "shulker-box" then
                local shulker_inv = stack.get_inventory(defines.inventory.item_main)
                if shulker_inv and shulker_inv.is_empty() then
                  -- This is likely our newly mined shulker - fill it
                  for slot, item_data in pairs(data.contents) do
                    if shulker_inv[slot] then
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
          end
        end
        pending_inventories[saved_unit] = nil
        break
      end
    end
  end
end)

-- Clean up old pending inventories periodically
script.on_event(defines.events.on_tick, function(event)
  if event.tick % 300 == 0 then -- Every 5 seconds
    pending_inventories = {}
  end
end)

-- When player dies, shulker boxes drop with contents preserved (handled automatically by Factorio)
-- The item-with-inventory type preserves its contents when dropped
