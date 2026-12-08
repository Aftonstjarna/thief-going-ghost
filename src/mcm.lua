if mcm_registry and mcm_registry.register then
    mcm_registry.register({
        id = "going_ghost",
        title = "Going Ghost",
        subtitle = "Instant death on detection, enemy alerts, or combat",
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
                type = "enum",
                var = "gg_alert_level",
                label = "Alert Level Threshold",
                default = 3,
                options = {
                    { 0, "Off" },
                    { 1, "1: Suspicious" },
                    { 2, "2: Searching" },
                    { 3, "3: High Alert" }
                },
                desc = "Minimum hostile enemy alert level that kills Garrett (Off disables alert-level triggers)."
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
                desc = "Ignore enemy alerts and combat caused solely by rival enemy factions fighting each other."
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
