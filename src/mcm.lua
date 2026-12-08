if mcm_registry and mcm_registry.register then
    mcm_registry.register({
        id = "going_ghost",
        title = "Going Ghost",
        subtitle = "Instant death on detection, Alert 3, or combat",
        items = {
            { type = "header", label = "Triggers (cam_user.cfg)" },
            {
                type = "bool",
                var = "gg_enabled",
                label = "Enable Going Ghost",
                default = 1,
                desc = "Kill Garrett when any enabled stealth failure condition triggers."
            },
            {
                type = "bool",
                var = "gg_on_detected",
                label = "Die on Detection",
                default = 1,
                desc = "Kill Garrett when detected (matches the Detected? stat and Ghost achievement)."
            },
            {
                type = "bool",
                var = "gg_on_alert3",
                label = "Die on Alert Level 3",
                default = 1,
                desc = "Kill Garrett when an active hostile enemy reaches Alert Level 3."
            },
            {
                type = "bool",
                var = "gg_on_combat",
                label = "Die on Combat",
                default = 1,
                desc = "Kill Garrett when an active hostile enemy enters combat against you."
            },

            { type = "header", label = "Exceptions & Feedback (cam_user.cfg)" },
            {
                type = "bool",
                var = "gg_ignore_rival_fights",
                label = "Ignore Rival Faction Fights",
                default = 1,
                desc = "Ignore Alert 3 and combat caused solely by rival enemy factions fighting each other."
            },
            {
                type = "bool",
                var = "gg_show_reason",
                label = "Show Trigger Reason",
                default = 1,
                desc = "Display a brief HUD message naming the trigger and enemy on death."
            }
        }
    })
end
