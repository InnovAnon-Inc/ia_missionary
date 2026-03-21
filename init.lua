-- ia_missionary/init.lua

assert(minetest.get_modpath('ia_util'))
assert(ia_util ~= nil)
local modname                    = minetest.get_current_modname() or "ia_missionary"
local storage                    = minetest.get_mod_storage()
ia_missionary                    = {}
ia_missionary.mod                = 'ia'

-- Configuration for the specialized "pocket" slots
ia_missionary.slots  = {
    ['bible']   = { size = 1, group = "book"    },
    ['trinket'] = { size = 1, group = "trinket" },
}

local modpath, S                 = ia_util.loadmod(modname)
local log                        = ia_util.get_logger(modname)
local assert                     = ia_util.get_assert(modname)

-- Helper to validate if an item belongs to a specific group
local function item_has_group(itemstack, group)
    local name = itemstack:get_name()
    return minetest.get_item_group(name, group) > 0
end

-- logic to handle inventory move constraints
local function allow_put(pos, listname, index, stack, player)
    assert(player ~= nil)
    local def = ia_missionary.slots[listname]

    -- If it's one of our special slots, enforce the group restriction
    if def then
        if item_has_group(stack, def.group) then
            return stack:get_count()
        end
        return 0
    end

    return stack:get_count()
end

-- Create the detached inventory or player-linked inventory
-- For this vestigial implementation, we attach them to the player's main metadata
local function init_missionary_inv(player)
    assert(player ~= nil)
    minetest.log('ia_missionary.init_missionary_inv(player='..player:get_player_name()..')')
    local inv = player:get_inventory()
    assert(inv ~= nil)

    for listname, def in pairs(ia_missionary.slots) do
        -- Ensure the list exists and is the correct size
        local current_size = inv:get_size(listname)
	minetest.log('ia_missionary.init_missionary_inv current_size='..tostring(current_size))
        if current_size ~= def.size then
            inv:set_size(listname, def.size)
	    minetest.log('ia_missionary.init_missionary_inv new size='..tostring(inv:get_size(listname)))
        end
        assert(inv:get_size(listname) == def.size)
    end
end

-- Downstream API to register a trinket manually if groups aren't enough
-- Though the prompt suggests using the {trinket=1} group, this provides a hook.
function ia_missionary.register_trinket(name)
    assert(name ~= nil)
    assert(minetest.registered_items[name] ~= nil)

    local def = minetest.registered_items[name]
    local groups = def.groups or {}
    groups.trinket = 1

    -- Override registration to include the group
    minetest.override_item(name, { groups = groups })
    assert(minetest.get_item_group(name, "trinket") == 1)
end

ia_missionary.on_joinplayer = function(player)
    assert(player ~= nil)
    minetest.log('ia_missionary.on_joinplayer(player='..player:get_player_name()..')')
    init_missionary_inv(player)
end

-- Register the join hook
minetest.register_on_joinplayer(ia_missionary.on_joinplayer)

-- Inventory move callbacks to enforce the "pocket" rules
minetest.register_allow_player_inventory_action(function(player, action, inventory, info)
    if action == "put" then
        return allow_put(nil, info.listname, info.index, info.stack, player)
    elseif action == "move" then
        -- Enforce rules when moving between internal lists (e.g., main to bible)
        return allow_put(nil, info.to_list, info.to_index, player:get_inventory():get_stack(info.from_list, info.from_index), player)
    end
    return info.stack:get_count()
end)
