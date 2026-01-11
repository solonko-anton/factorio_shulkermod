-- Shulker Box - Portable Storage Container
-- An item that keeps its inventory when picked up

-- Define the shulker item using item-with-inventory prototype
local shulker = {
  type = "item-with-inventory",
  name = "shulker-box",
  icon = "__base__/graphics/icons/wooden-chest.png",
  icon_size = 64,
  subgroup = "storage",
  order = "a[items]-c[shulker-box]",
  stack_size = 1, -- item-with-inventory always has stack_size = 1
  inventory_size = 27, -- 27 slots like Minecraft shulker
  extends_inventory_by_default = true,
  flags = {"not-stackable"}
}

-- Recipe to craft the shulker box
local shulker_recipe = {
  type = "recipe",
  name = "shulker-box",
  enabled = true, -- available from start
  energy_required = 5, -- 5 seconds to craft
  ingredients = {
    {type = "item", name = "wooden-chest", amount = 1},
    {type = "item", name = "iron-plate", amount = 10}
  },
  results = {{type = "item", name = "shulker-box", amount = 1}}
}

-- Also create a placeable container entity version (for placing on the ground)
local shulker_entity = {
  type = "container",
  name = "shulker-box-placed",
  icon = "__base__/graphics/icons/wooden-chest.png",
  icon_size = 64,
  flags = {"placeable-neutral", "player-creation"},
  minable = {mining_time = 0.5, result = "shulker-box"},
  max_health = 200,
  corpse = "wooden-chest-remnants",
  dying_explosion = "wooden-chest-explosion",
  collision_box = {{-0.35, -0.35}, {0.35, 0.35}},
  selection_box = {{-0.5, -0.5}, {0.5, 0.5}},
  inventory_size = 27,
  open_sound = {filename = "__base__/sound/wooden-chest-open.ogg", volume = 0.6},
  close_sound = {filename = "__base__/sound/wooden-chest-close.ogg", volume = 0.6},
  picture = {
    layers = {
      {
        filename = "__base__/graphics/entity/wooden-chest/wooden-chest.png",
        priority = "extra-high",
        width = 62,
        height = 72,
        shift = util.by_pixel(0.5, -2),
        scale = 0.5
      },
      {
        filename = "__base__/graphics/entity/wooden-chest/wooden-chest-shadow.png",
        priority = "extra-high",
        width = 104,
        height = 40,
        shift = util.by_pixel(10, 6.5),
        draw_as_shadow = true,
        scale = 0.5
      }
    }
  },
  circuit_connector = nil,
  circuit_wire_max_distance = 0
}

-- Item to place the entity
local shulker_place_item = {
  type = "item",
  name = "shulker-box-placer",
  icon = "__base__/graphics/icons/wooden-chest.png",
  icon_size = 64,
  subgroup = "storage",
  order = "a[items]-d[shulker-box-placer]",
  stack_size = 50,
  place_result = "shulker-box-placed"
}

-- Recipe to convert shulker-box to placeable version
local placer_recipe = {
  type = "recipe",
  name = "shulker-box-placer",
  enabled = true,
  energy_required = 0.5,
  ingredients = {
    {type = "item", name = "shulker-box", amount = 1}
  },
  results = {{type = "item", name = "shulker-box-placer", amount = 1}}
}

-- Recipe to convert back
local unplacer_recipe = {
  type = "recipe",
  name = "shulker-box-from-placer",
  enabled = true,
  energy_required = 0.5,
  ingredients = {
    {type = "item", name = "shulker-box-placer", amount = 1}
  },
  results = {{type = "item", name = "shulker-box", amount = 1}}
}

data:extend{shulker, shulker_recipe, shulker_entity, shulker_place_item, placer_recipe, unplacer_recipe}
