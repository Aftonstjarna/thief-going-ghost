# Going Ghost (`ae_gg.kpf`)

**Author:** Aftonstjarna

Kills Garrett immediately if he is detected (`DrAchDetected`), if an active hostile enemy reaches the configured alert level (default Alert Level 3), if an active hostile enemy enters combat against you, or if campaign damage dealt reaches an optional limit.

Self-contained in a single `.kpf` archive with no `-local` setup required.

> [!NOTE]
> Loop prevention is left to the player. If you load a save made after detection or while a hostile enemy is already at or above the configured alert level or in combat against you, Going Ghost will kill Garrett immediately unless that trigger or the mod is turned off.

## Installation

1. Open your *Thief: The Dark Project Remastered* install folder
   (In Steam: right-click the game → **Manage** → **Browse local files**).
2. Copy `ae_gg.kpf` into `$GAME_DIR/mods/`. *(If upgrading from `v1.0.0`, remove the old `going_ghost.kpf` file first.)*
3. Launch the game, open **Extras** → **Mods**, enable **Going Ghost**, and click **Apply**. *(Alternatively, add `kpf:/mods/ae_gg` to `mod_path` in `cam_user.cfg`.)*

## Configuration (Optional)

If you have **[Mod Configuration Menu (MCM)](https://github.com/Aftonstjarna/thief-mcm)** installed, all settings below appear automatically under **Extras** → **Mod Config** → **Going Ghost** (no extra files needed).

You can also configure them manually in `cam_user.cfg` or `user.cfg` inside your Saved Games config folder (one per line, space-separated):

- **Windows:**
  ```text
  %USERPROFILE%\Saved Games\Nightdive Studios\Thief Remastered\
  ```
- **Linux / SteamOS (Proton):**
  ```text
  ~/.local/share/Steam/steamapps/compatdata/4200960/pfx/drive_c/users/steamuser/Saved Games/Nightdive Studios/Thief Remastered/
  ```

Available settings:

| Setting | Default | Description |
|---|---|---|
| `gg_enabled <0\|1>` | `1` | `1` = Enable Going Ghost<br>`0` = Disable all death triggers |
| `gg_on_detected <0\|1>` | `1` | `1` = Kill Garrett on detection (matches `DrAchDetected` and Steam Ghost checks)<br>`0` = Ignore detection trigger |
| `gg_alert_level <0\|1\|2\|3>` | `3` | Minimum hostile enemy alert level that kills Garrett:<br>`0` = Off (disable alert-level triggers)<br>`1` = Alert 1 (Low / Suspicious)<br>`2` = Alert 2 (Moderate / Searching)<br>`3` = Alert 3 (High)<br>*(Legacy `gg_on_alert3 <0\|1>` is still respected as a fallback when `gg_alert_level` is unset.)* |
| `gg_on_combat <0\|1>` | `1` | `1` = Kill Garrett when an active hostile enemy enters combat against you<br>`0` = Ignore combat trigger |
| `gg_damage_limit <0-20>` | `0` | Fail when campaign damage dealt to enemies (`DrSCmDmgDeal + DrSDmgDealt`) reaches or exceeds this value:<br>`0` = Off (disabled)<br>`20` = Fail at 20+ damage (matches Steam Pacifist `< 20`)<br>`1` = Fail on any damage dealt (`>= 1`) |
| `gg_ignore_rival_fights <0\|1>` | `1` | `1` = Ignore enemy alerts and combat caused solely by rival enemy factions fighting each other<br>`0` = Trigger on all hostile alert / combat states |
| `gg_show_reason <0\|1>` | `1` | `1` = Show a brief HUD notice naming the trigger and enemy on death<br>`0` = Kill without showing an on-screen notice |

Example `.cfg` snippet:

```text
gg_enabled 1
gg_on_detected 1
gg_alert_level 3
gg_on_combat 1
gg_damage_limit 0
gg_ignore_rival_fights 1
gg_show_reason 1
```

## Changelog

### v1.1.0-beta.1
- Added configurable Alert Level threshold (`gg_alert_level`: `Off`, `1: Suspicious`, `2: Searching`, `3: High Alert`, default `3`; preserves `gg_on_alert3` fallback when `gg_alert_level` is unset).
- Added optional campaign enemy damage dealt fail condition (`gg_damage_limit`: `Off` or `20` down to `1`, tracking `DrSCmDmgDeal + DrSDmgDealt`, with `20` matching Steam Pacifist `< 20` and `1` failing on any damage dealt).
- Shortened packaged mod filename to `ae_gg.kpf`.
- Fixed a stability issue during HUD updates on mission load.

### v1.0.0
- Initial release: instant player death on detection (`DrAchDetected` / full player awareness), Alert Level 3, or combat, with rival-faction filtering, HUD trigger reason notice, and MCM configuration support.

## AI Notice

This mod and its documentation were created with AI assistance. All behavior and configuration options were reviewed and playtested by the maintainer.
