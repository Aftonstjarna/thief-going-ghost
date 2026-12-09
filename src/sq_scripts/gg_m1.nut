if ("g_GoingGhostM1Overlay" in getroottable() && g_GoingGhostM1Overlay != null) {
	try {
		DarkOverlay.RemoveHandler(g_GoingGhostM1Overlay);
	} catch (e) {
	}
	g_GoingGhostM1Overlay = null;
}

g_GoingGhostSuspend <- false;

g_GoingGhostM1State <- {
	initialized = false,
	lastPlayer = 0,
	lastSimTime = -1,
	killed = false,
	endAt = -1,
	ended = false
};

class GoingGhostM1Overlay extends IDarkOverlayHandler {
	function GetConfigInt(name, defaultVal) {
		if (Engine.ConfigIsDefined(name)) {
			local v = int_ref();
			Engine.ConfigGetInt(name, v);
			return v.tointeger();
		}
		return defaultVal;
	}

	function IsBaseCampaign() {
		try {
			local fm = string();
			Version.GetCurrentFM(fm);
			return fm.tostring() == "";
		} catch (e) {
			return false;
		}
	}

	function IsM1() {
		return IsBaseCampaign() && DarkGame.GetCurrentMission() == 1;
	}

	function TriggerFail(testObj) {
		if (g_GoingGhostM1State.killed || GetConfigInt("gg_enabled", 1) == 0) {
			return;
		}
		local player = Object.Named("Player");
		if (!player || !Object.Exists(player)) {
			return;
		}
		if (Property.Possessed(player, "HitPoints") && Property.Get(player, "HitPoints") <= 0) {
			return;
		}

		g_GoingGhostM1State.killed = true;
		g_GoingGhostM1State.ended = false;
		g_GoingGhostM1State.endAt = Engine.SimTime() + 4500;
		local isHearing = (testObj == Object.Named("HearingStealthTest"));
		local culprit = isHearing ? Object.Named("HearingDetector") : Object.Named("SightDetector");
		local reason = isHearing ? "[GOING GHOST] Failed Hearing Stealth Test" : "[GOING GHOST] Failed Visual Stealth Test";

		if (GetConfigInt("gg_show_reason", 1) != 0) {
			DarkUI.TextMessage(reason, 4000);
		}
		print("[GoingGhost] " + reason);

		try {
			Quest.Set("MISSION_COMPLETE", 0);
		} catch (e) {
		}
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
		try {
			DarkGame.FadeToBlack(4.5);
		} catch (e) {
		}
	}

	function DrawHUD() {
		try {
			if (!IsM1()) {
				getroottable().g_GoingGhostSuspend = false;
				return;
			}

			getroottable().g_GoingGhostSuspend = true;

			local player = Object.Named("Player");
			if (!player || !Object.Exists(player)) {
				return;
			}

			local st = g_GoingGhostM1State;
			local simTime = Engine.SimTime();
			local reloaded = (!st.initialized || player != st.lastPlayer || simTime < st.lastSimTime || (st.lastSimTime >= 0 && simTime - st.lastSimTime > 5000));
			st.lastPlayer = player;
			st.lastSimTime = simTime;

			if (reloaded) {
				st.initialized = true;
				st.killed = false;
				st.endAt = -1;
				st.ended = false;
			}
			if (st.killed && !st.ended && st.endAt >= 0 && simTime >= st.endAt) {
				st.ended = true;
				try {
					DarkGame.EndMission();
				} catch (e) {
				}
			}
		} catch (e) {
			print("[GoingGhost] Error in M1 DrawHUD: " + e);
		}
	}
}

g_GoingGhostM1Overlay <- GoingGhostM1Overlay();
DarkOverlay.AddHandler(g_GoingGhostM1Overlay);

class GoingGhostM1Hook extends SqRootScript {
	function OnBeginScript() {
		try {
			if (g_GoingGhostM1Overlay != null && g_GoingGhostM1Overlay.IsM1()) {
				getroottable().g_GoingGhostSuspend = true;
			}
		} catch (e) {
		}
	}

	function OnTimer() {
		try {
			if (message().name == "Retry" && g_GoingGhostM1Overlay != null) {
				g_GoingGhostM1Overlay.TriggerFail(self);
			}
		} catch (e) {
			print("[GoingGhost] Error in GoingGhostM1Hook::OnTimer: " + e);
		}
	}

	function OnSchemaDone() {
		try {
			local name = message().name;
			if ((name == "KE2TR001" || name == "KE2TR003") && g_GoingGhostM1Overlay != null) {
				g_GoingGhostM1Overlay.TriggerFail(self);
			}
		} catch (e) {
			print("[GoingGhost] Error in GoingGhostM1Hook::OnSchemaDone: " + e);
		}
	}
}
