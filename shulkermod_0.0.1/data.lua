-- Shulker Box Mod - Data Definitions

-- ============================================================================
-- ITEM 1: Portable Shulker (item-with-inventory)
-- Can be opened in inventory with right-click
-- ============================================================================
local shulker_portable = {
  type = "item-with-inventory",
  name = "shulker-box",
  icon = "__base__/graphics/icons/wooden-chest.png",
  icon_size = 64,
  subgroup = "storage",
  order = "a[items]-c[shulker-box]-a",
  stack_size = 1,
  inventory_size = 27,
  extends_inventory_by_default = true,
  flags = {"not-stackable"}
}

-- Recipe for portable shulker
local shulker_portable_recipe = {
  type = "recipe",
  name = "shulker-box",
  enabled = true,
  energy_required = 5,
  ingredients = {
    {type = "item", name = "wooden-chest", amount = 1},
    {type = "item", name = "iron-plate", amount = 10}
  },
  results = {{type = "item", name = "shulker-box", amount = 1}}
}

-- ============================================================================
-- ITEM 2: Placeable Shulker (regular item with place_result)
-- Can be placed on ground, crafted from portable shulker
-- ============================================================================
local shulker_placer = {
  type = "item",
  name = "shulker-box-placer",
  icon = "__base__/graphics/icons/iron-chest.png",
  icon_size = 64,
  subgroup = "storage",
  order = "a[items]-c[shulker-box]-b",
  stack_size = 10,
  place_result = "shulker-box-placed"
}

-- Recipe: portable -> placer (WARNING: only use with empty shulker!)
local shulker_placer_recipe = {
  type = "recipe",
  name = "shulker-box-placer",
  enabled = true,
  energy_required = 0.5,
  ingredients = {
    {type = "item", name = "shulker-box", amount = 1}
  },
  results = {{type = "item", name = "shulker-box-placer", amount = 1}}
}

-- Recipe: placer -> portable
local shulker_portable_from_placer = {
  type = "recipe",
  name = "shulker-box-from-placer",
  enabled = true,
  energy_required = 0.5,
  ingredients = {
    {type = "item", name = "shulker-box-placer", amount = 1}
  },
  results = {{type = "item", name = "shulker-box", amount = 1}}
}

-- ============================================================================
-- ENTITY: Placed Shulker Box (container on the ground)
-- When mined, gives back portable shulker with contents
-- ============================================================================
local shulker_entity = {
  type = "container",
  name = "shulker-box-placed",
  icon = "__base__/graphics/icons/iron-chest.png",
  icon_size = 64,
  flags = {"placeable-neutral", "player-creation"},
  minable = {mining_time = 0.5, result = "shulker-box"}, -- Returns portable version!
  max_health = 200,
  corpse = "iron-chest-remnants",
  dying_explosion = "iron-chest-explosion",
  collision_box = {{-0.35, -0.35}, {0.35, 0.35}},
  selection_box = {{-0.5, -0.5}, {0.5, 0.5}},
  inventory_size = 27,
  open_sound = {filename = "__base__/sound/metallic-chest-open.ogg", volume = 0.6},
  close_sound = {filename = "__base__/sound/metallic-chest-close.ogg", volume = 0.6},
  picture = {
    layers = {
      {
        filename = "__base__/graphics/entity/iron-chest/iron-chest.png",
        priority = "extra-high",
        width = 66,
        height = 76,
        shift = util.by_pixel(-0.5, -0.5),
        scale = 0.5
      },
      {
        filename = "__base__/graphics/entity/iron-chest/iron-chest-shadow.png",
        priority = "extra-high",
        width = 110,
        height = 46,
        shift = util.by_pixel(10.5, 6),
        draw_as_shadow = true,
        scale = 0.5
      }
    }
  },
  circuit_connector = nil,
  circuit_wire_max_distance = 0
}

data:extend{
  shulker_portable,
  shulker_portable_recipe,
  shulker_placer,
  shulker_placer_recipe,
  shulker_portable_from_placer,
  shulker_entity
}
