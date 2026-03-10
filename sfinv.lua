-- ia_missionary/sfinv.lua

assert(sfinv ~= nil)
assert(ia_missionary ~= nil)

local S = minetest.get_translator(minetest.get_current_modname())

-- Helper to generate the "pocket" slots UI
-- We use coordinates that align with the standard sfinv layout
local function get_missionary_formspec(player)
    return "label[0,0;" .. S("Missionary Pockets") .. "]" ..
           -- Bible slot: label + box
           "label[1,1;" .. S("Bible") .. "]" ..
           "list[current_player;bible;1,1.5;1,1;]" ..
           -- Trinket slot: label + box
           "label[3,1;" .. S("Trinket") .. "]" ..
           "list[current_player;trinket;3,1.5;1,1;]" ..
           -- Add listrings for shift-clicking convenience
           "listring[current_player;main]" ..
           "listring[current_player;bible]" ..
           "listring[current_player;main]" ..
           "listring[current_player;trinket]"
end

-- Register the page with sfinv
sfinv.register_page("ia_missionary:pockets", {
    title = S("Missionary"),
    get = function(self, player, context)
        assert(player ~= nil)
        -- sfinv.make_formspec wraps our content in the standard tab theme
        -- the 'true' parameter ensures the player's main inventory (32 slots) is shown below
        return sfinv.make_formspec(player, context, get_missionary_formspec(player), true)
    end,
})
