SuikaLatro.f.unlock_all = function()
    for k, v in pairs(G.P_CENTERS) do
        if not (v.rarity and v.rarity == 4) then 
            v.unlocked = true
        end
    end
    set_profile_progress()
    set_discover_tallies()
    G:save_progress()
end

local reset_game_globals_ref = SMODS.current_mod.reset_game_globals
function SMODS.current_mod.reset_game_globals(run_start) 
    reset_game_globals_ref(run_start)
    SuikaLatro.f.unlock_all()
end