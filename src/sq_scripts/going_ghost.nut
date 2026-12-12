// Going Ghost mod (ae_gg.kpf)
// Kills Garrett immediately when detected, when a hostile enemy reaches
// the configured alert level (default 3), when a hostile enemy enters combat
// against you, or when campaign damage dealt reaches an optional limit.

if ("g_GoingGhostOverlay" in getroottable() && g_GoingGhostOverlay != null) {
	try {
		DarkOverlay.RemoveHandler(g_GoingGhostOverlay);
	} catch (e) {
	}
	g_GoingGhostOverlay = null;
}

g_GoingGhostState <- {
	initialized = false,
	lastPlayer = 0,
	lastSimTime = -1,
	lastLinkCheck = -1,
	wasDrAchDetected = false,
	ignoredDrAchDetected = false,
	killed = false
};

class GoingGhostOverlay extends IDarkOverlayHandler {
	function GetConfigInt(name, defaultVal) {
		if (Engine.ConfigIsDefined(name)) {
			local v = int_ref();
			Engine.ConfigGetInt(name, v);
			return v.tointeger();
		}
		return defaultVal;
	}

	function GetAlertThreshold() {
		if (Engine.ConfigIsDefined("gg_alert_level")) {
			local lvl = GetConfigInt("gg_alert_level", 3);
			if (lvl < 0) {
				return 0;
			}
			if (lvl > 3) {
				return 3;
			}
			return lvl;
		}
		if (Engine.ConfigIsDefined("gg_on_alert3")) {
			return (GetConfigInt("gg_on_alert3", 1) != 0) ? 3 : 0;
		}
		return 3;
	}

	function HasMetaPropSafe(obj, name) {
		local mp = Object.Named(name);
		if (mp == 0) {
			return false;
		}
		return Object.HasMetaProperty(obj, mp);
	}

	function DescribeObj(obj) {
		if (obj <= 0 || !Object.Exists(obj)) {
			return "obj(" + obj + ")";
		}
		local name = Object.GetName(obj);
		if (name == null || name == "") {
			local arch = Object.Archetype(obj);
			if (arch != 0) {
				name = Object.GetName(arch);
			}
		}
		if (name == null || name == "") {
			name = "obj";
		}
		return name + " (" + obj + ")";
	}

	function IsExemptFriendlyNPC(ai) {
		if (Property.Possessed(ai, "NoStatDetect") && Property.Get(ai, "NoStatDetect")) {
			return true;
		}
		if (Property.Possessed(ai, "AI_Team") && Property.Get(ai, "AI_Team") <= 1) {
			return true;
		}
		if (HasMetaPropSafe(ai, "M-GoodGuy")) {
			return true;
		}
		if ((Object.Named("Murus") != 0 && Object.InheritsFrom(ai, "Murus")) ||
			(Object.Named("Hermit") != 0 && Object.InheritsFrom(ai, "Hermit"))) {
			return true;
		}
		local name = Object.GetName(ai);
		if (name == "Cutty" || name == "JackTheBoxman" || name == "Brother Murus" ||
			name == "HostagePriest" || name == "TakeOutGuy" || name == "BeastStooge") {
			return true;
		}
		return false;
	}

	function IsActiveHostileAI(ai, player) {
		if (ai <= 0 || ai == player || !Object.Exists(ai)) {
			return false;
		}
		if (HasMetaPropSafe(ai, "M-KnockedOut") || HasMetaPropSafe(ai, "M-AI-Stasis")) {
			return false;
		}
		if (Property.Possessed(ai, "AI_Mode")) {
			local mode = Property.Get(ai, "AI_Mode");
			// 0 = Asleep, 5 = Dead
			if (mode == 0 || mode == 5) {
				return false;
			}
		}
		if (Property.Possessed(ai, "HitPoints") && Property.Get(ai, "HitPoints") <= 0) {
			return false;
		}
		if (IsExemptFriendlyNPC(ai)) {
			return false;
		}
		return true;
	}

	function IsLivingRivalAI(ai, dest, player) {
		if (dest == player || dest <= 0 || !Object.Exists(dest)) {
			return false;
		}
		if (!Property.Possessed(dest, "AI_Team")) {
			return false;
		}
		local aiTeam = Property.Possessed(ai, "AI_Team") ? Property.Get(ai, "AI_Team") : 2;
		local destTeam = Property.Get(dest, "AI_Team");
		if (destTeam <= 1 || destTeam == aiTeam) {
			return false;
		}
		if (HasMetaPropSafe(dest, "M-KnockedOut")) {
			return false;
		}
		if (Property.Possessed(dest, "AI_Mode") && Property.Get(dest, "AI_Mode") == 5) {
			return false;
		}
		return true;
	}

	function HasExclusiveOtherAttack(ai, player) {
		local hasPlayerAttack = false;
		local hasOtherAttack = false;
		foreach (l in Link.GetAll("AIAttack", ai, 0)) {
			if (sLink(l).dest == player) {
				hasPlayerAttack = true;
			} else {
				hasOtherAttack = true;
			}
		}
		return (hasOtherAttack && !hasPlayerAttack);
	}

	function IsAwareDetector(ai, link, player) {
		if (ai <= 0 || ai == player || !Object.Exists(ai)) {
			return false;
		}
		if (!Object.InheritsFrom(ai, "Creature")) {
			return false;
		}
		if (HasMetaPropSafe(ai, "M-KnockedOut") || HasMetaPropSafe(ai, "M-AI-Stasis")) {
			return false;
		}
		if (Property.Possessed(ai, "AI_Mode") && Property.Get(ai, "AI_Mode") == 5) {
			return false;
		}
		if (Property.Possessed(ai, "HitPoints") && Property.Get(ai, "HitPoints") <= 0) {
			return false;
		}
		return LinkTools.LinkGetData(link, "Level") >= 3 && AI.GetAlertLevel(ai) >= 3;
	}

	function FindLiveDetector(player) {
		foreach (l in Link.GetAll("AIAwareness", 0, player)) {
			local ai = sLink(l).source;
			if (!IsAwareDetector(ai, l, player) || IsExemptFriendlyNPC(ai)) {
				continue;
			}
			return {
				ai = ai,
				reason = "[GOING GHOST] Detected by " + DescribeObj(ai)
			};
		}
		return null;
	}

	function HasExemptDetector(player) {
		foreach (l in Link.GetAll("AIAwareness", 0, player)) {
			local ai = sLink(l).source;
			if (IsAwareDetector(ai, l, player) && IsExemptFriendlyNPC(ai)) {
				return true;
			}
		}
		return false;
	}

	function CheckCombat(player, ignoreRival) {
		foreach (l in Link.GetAll("AIAttack", 0, player)) {
			local src = sLink(l).source;
			if (IsActiveHostileAI(src, player)) {
				return {
					ai = src,
					reason = "[GOING GHOST] Combat: " + DescribeObj(src)
				};
			}
		}

		foreach (l in Link.GetAll("AITarget", 0, player)) {
			local src = sLink(l).source;
			if (IsActiveHostileAI(src, player)) {
				return {
					ai = src,
					reason = "[GOING GHOST] Combat: " + DescribeObj(src)
				};
			}
		}

		foreach (l in Link.GetAll("AIAwareness", 0, player)) {
			local ai = sLink(l).source;
			if (!IsActiveHostileAI(ai, player)) {
				continue;
			}
			local aiMode = Property.Possessed(ai, "AI_Mode") ? Property.Get(ai, "AI_Mode") : 0;
			if (aiMode == 4 && !(ignoreRival && HasExclusiveOtherAttack(ai, player))) {
				return {
					ai = ai,
					reason = "[GOING GHOST] Combat: " + DescribeObj(ai)
				};
			}
		}

		return null;
	}

	function CheckAlert(player, minAlert, ignoreRival) {
		foreach (l in Link.GetAll("AIAwareness", 0, player)) {
			local ai = sLink(l).source;
			if (!IsActiveHostileAI(ai, player)) {
				continue;
			}
			if (ignoreRival && HasExclusiveOtherAttack(ai, player)) {
				continue;
			}
			local alertLvl = AI.GetAlertLevel(ai);
			if (alertLvl < minAlert) {
				continue;
			}
			if (minAlert < 3 && LinkTools.LinkGetData(l, "Level") < minAlert) {
				continue;
			}
			return {
				ai = ai,
				reason = "[GOING GHOST] Alert " + alertLvl + ": " + DescribeObj(ai)
			};
		}

		foreach (l in Link.GetAll("AIInvest", 0, 0)) {
			local ai = sLink(l).source;
			local dest = sLink(l).dest;
			if (!IsActiveHostileAI(ai, player)) {
				continue;
			}
			if (ignoreRival && (IsLivingRivalAI(ai, dest, player) || HasExclusiveOtherAttack(ai, player))) {
				continue;
			}
			local alertLvl = AI.GetAlertLevel(ai);
			if (alertLvl >= minAlert) {
				return {
					ai = ai,
					reason = "[GOING GHOST] Alert " + alertLvl + ": " + DescribeObj(ai)
				};
			}
		}

		foreach (l in Link.GetAll("AIAttack", 0, 0)) {
			local ai = sLink(l).source;
			local dest = sLink(l).dest;
			if (!IsActiveHostileAI(ai, player)) {
				continue;
			}
			if (ignoreRival && IsLivingRivalAI(ai, dest, player)) {
				continue;
			}
			local alertLvl = AI.GetAlertLevel(ai);
			if (alertLvl >= minAlert) {
				return {
					ai = ai,
					reason = "[GOING GHOST] Alert " + alertLvl + ": " + DescribeObj(ai)
				};
			}
		}

		return null;
	}

	function TriggerDeath(player, culprit, reason) {
		if (g_GoingGhostState.killed) {
			return;
		}
		g_GoingGhostState.killed = true;
		if (GetConfigInt("gg_show_reason", 1) != 0) {
			DarkUI.TextMessage(reason, 4000);
		}
		print("[GoingGhost] " + reason);

		local slayer = (culprit > 0 && Object.Exists(culprit)) ? culprit : player;
		try {
			Damage.Slay(player, slayer);
		} catch (e) {
		}
		if (!Property.Possessed(player, "HitPoints") || Property.Get(player, "HitPoints") > 0) {
			try {
				DarkGame.KillPlayer();
			} catch (e) {
			}
		}
	}

	function DrawHUD() {
		try {
			if ("g_GoingGhostSuspend" in getroottable() && g_GoingGhostSuspend) {
				return;
			}
			local player = Object.Named("Player");
			if (!player || !Object.Exists(player)) {
				return;
			}

			local st = g_GoingGhostState;
			local simTime = Engine.SimTime();
			local reloaded = (!st.initialized || player != st.lastPlayer || simTime < st.lastSimTime || (st.lastSimTime >= 0 && simTime - st.lastSimTime > 5000));
			st.lastPlayer = player;
			st.lastSimTime = simTime;

			if (reloaded) {
				st.initialized = true;
				st.killed = false;
				st.lastLinkCheck = -1;
				st.wasDrAchDetected = false;
				st.ignoredDrAchDetected = false;
			}

			if (st.killed) {
				return;
			}
			if (Property.Possessed(player, "HitPoints") && Property.Get(player, "HitPoints") <= 0) {
				return;
			}
			if (GetConfigInt("gg_enabled", 1) == 0) {
				return;
			}

			local onDetected = GetConfigInt("gg_on_detected", 1) != 0;
			local onCombat = GetConfigInt("gg_on_combat", 1) != 0;
			local minAlert = GetAlertThreshold();
			local ignoreRival = GetConfigInt("gg_ignore_rival_fights", 1) != 0;
			local dmgLimit = GetConfigInt("gg_damage_limit", 0);

			local drDetected = Quest.Exists("DrAchDetected") && Quest.Get("DrAchDetected") != 0;
			if (!drDetected) {
				st.wasDrAchDetected = false;
				st.ignoredDrAchDetected = false;
			}

			if (onDetected && drDetected) {
				local liveHit = FindLiveDetector(player);
				if (liveHit != null) {
					TriggerDeath(player, liveHit.ai, liveHit.reason);
					return;
				}
				if (!st.wasDrAchDetected && HasExemptDetector(player)) {
					st.ignoredDrAchDetected = true;
				}
				st.wasDrAchDetected = true;
				if (!st.ignoredDrAchDetected) {
					TriggerDeath(player, 0, "[GOING GHOST] Detected");
					return;
				}
			}

			if (dmgLimit > 0) {
				local cmDmg = Quest.Exists("DrSCmDmgDeal") ? Quest.Get("DrSCmDmgDeal") : 0;
				local misDmg = Quest.Exists("DrSDmgDealt") ? Quest.Get("DrSDmgDealt") : 0;
				local totalDmg = cmDmg + misDmg;
				if (totalDmg >= dmgLimit) {
					TriggerDeath(player, 0, "[GOING GHOST] Damage Dealt (" + totalDmg + "/" + dmgLimit + ")");
					return;
				}
			}

			if (st.lastLinkCheck >= 0 && simTime - st.lastLinkCheck < 50) {
				return;
			}
			st.lastLinkCheck = simTime;

			if (onDetected) {
				local hit = FindLiveDetector(player);
				if (hit != null) {
					TriggerDeath(player, hit.ai, hit.reason);
					return;
				}
			}
			if (onCombat) {
				local hit = CheckCombat(player, ignoreRival);
				if (hit != null) {
					TriggerDeath(player, hit.ai, hit.reason);
					return;
				}
			}
			if (minAlert >= 1) {
				local hit = CheckAlert(player, minAlert, ignoreRival);
				if (hit != null) {
					TriggerDeath(player, hit.ai, hit.reason);
					return;
				}
			}
		} catch (e) {
			print("[GoingGhost] Error in DrawHUD: " + e);
		}
	}
}

g_GoingGhostOverlay <- GoingGhostOverlay();
DarkOverlay.AddHandler(g_GoingGhostOverlay);
print("[GoingGhost] Going Ghost v1.1.0-beta.1 registered.");
