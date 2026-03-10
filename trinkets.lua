-- ia_missionary/trinkets.lua

assert(ia_missionary ~= nil)
assert(minetest.get_modpath("keys"))

local S = minetest.get_translator(minetest.get_current_modname())

-- Silver colorization constants
local silver_color  = "#C0C0C0"
local silver_alpha  = "200"
local silver_suffix = "^[colorize:" .. silver_color .. ":" .. silver_alpha

-- 1. Create the trinket by cloning the skeleton key
local base_key_def  = minetest.registered_items["keys:skeleton_key"]
assert(base_key_def ~= nil)

local key_def       = table.copy(base_key_def)
key_def.description = S("Silver Trinket Key")
-- Apply colorization to the inventory image based on the reference code logic
key_def.inventory_image = "keys_key_skeleton.png" .. silver_suffix

-- 2. Add to the trinket group so ia_missionary recognizes it
key_def.groups = key_def.groups or {}
key_def.groups.trinket = 1

-- 3. Register the new item
local item_name = "ia_missionary:trinket_key"
minetest.register_craftitem(item_name, key_def)

-- 4. Final Assertion to ensure the registry logic worked
assert(minetest.get_item_group(item_name, "trinket") == 1)

-- Optional: If you want to use the manual registry method you wrote earlier
-- ia_missionary.register_trinket(item_name)

assert(minetest.registered_items["ia_missionary:trinket_key"])

-- Ensure we have a silver source (commonly from 'moreores' or 'basic_materials')
-- If silver isn't found, we'll fall back to steel for compatibility.

local silver_ingot
if minetest.get_modpath('moreores') then
    silver_ingot = "moreores:silver_ingot"
else
    silver_ingot = "default:tin_ingot"
end
assert(minetest.registered_items[silver_ingot])

minetest.register_craft({
    output = "ia_missionary:trinket_key",
    type   = "shapeless",
    recipe = {
        "keys:skeleton_key",
        silver_ingot,
    },
})

-- Assertion to verify recipe registration (indirectly)
assert(minetest.get_craft_result({method="normal", width=1, items={
    ItemStack("keys:skeleton_key"),
    ItemStack(silver_ingot)
}}).item:get_name() == "ia_missionary:trinket_key")
