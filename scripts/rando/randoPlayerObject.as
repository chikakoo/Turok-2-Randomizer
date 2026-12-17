// Settings to be serialized on the player
// The player seems to be recreated, so we can't really set these as properties
//---------------------------
bool g_markPickups;
bool g_markEnemies;

// The validation seed the file was saved with (matched against the patch file)
int g_savedValidationSeed;

// Whether there is a seed/slot mismatch (not serialized)
bool g_seedError;

// Used to know whether to show the reconnected message
bool g_wasDisconnected;

class RandoPlayerObject : ScriptObject
{
    kActor@ self;
	RandoUI@ ui;
	
	// An array of ascii characters so we can get the index easily
	array<kStr> m_asciiChars = {
		"", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "",
		"", "", ' ', '!', '"', "", "", '%', '&', '\'', '(', ')', '*', '+', ',', '-', ".", "/", '0', '1', '2', '3', '4', '5', '6',
		'7', '8', '9', ':', ';', '<', '=', '>', '?', '@', 'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N',
		'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z', '[', '\\', ']', '^', '_', '`', 'a', 'b', 'c', 'd', 'e', 'f',
		'g', 'h', 'i', 'j', 'k', 'l', 'm', 'n', 'o', 'p', 'q', 'r', 's', 't', 'u', 'v', 'w', 'x', 'y', 'z', '{', '|', '}', '~', ""
	};
	
	//---------------------------
	// Constructor
	// @actor: The actor that was loaded
    RandoPlayerObject(kActor @actor)
    {
		@self = actor;
    }
	
	//---------------------------
	// If the player isn't scoped...
	// ZOOM IN: Show game status UI
	// ZOOM OUT: Display level progress message
	void TryDisplayProgressMenu()
	{
		if (g_messageCooldown > 0) 
		{
			g_messageCooldown--;
		}
		else if ((LocalPlayer.Buttons() & BC_SCOPEZOOMOUT) != 0 && !IsScoped())
		{
			ui.DisplayLevelProgress();
			g_messageCooldown = g_progressMenuDisplayTime + 30;
		}
	
		if (LocalPlayer.ButtonHeldTime(8) == 1 && !IsScoped())
		{
			ui.Activate();
		}
	}
	
	//---------------------------
	// Resets the state of the globals on a save load.
	// Also handles actor replacements.
	void OnSpawn(void)
	{
		if (ui !is null)
		{
			ui.Deactivate();
		}
		
		// On a seed error, don't continue
		// But also, ignore seed errors if starting a new game
		int16 mapId = Game.ActiveMapID();
		if (g_seedError && mapId != kLevel_Level1Intro_1)
		{
			g_errorMessageCooldown = 0;
			return;
		}
		
		// Show level progress on spawn as a convenience
		DisplayCollectedLocationsForCurrentMap();
		
		SetCurrentMapId(mapId);
		switch(mapId)
		{			
			// Stop all intro cinemas early (level 1 is handled in new game)
			case kLevel_Intro_RiverOfSouls:
			case kLevel_Intro_DeathMarshes:
			case kLevel_Intro_Blind:
			case kLevel_Intro_Hive:
			case kLevel_Intro_Lightship:
				SkipCutscene(mapId);
				break;
		
			// If the map is the intro map, it's a new game, so reset everything
			case kLevel_Level1Intro_1:
				HandleNewGame();
				break;
				
			// Handle goals that are checked at the hub
			case kLevel_Hub:
				HandleHubGoals();
				break;
				
			// Show the riding gun warning, if necessary
			case kLevel_RiverOfSouls_1:
				TryShowRidingGunWarning();
				break;
				
			// Set the boss entry flags so it can be re-entered later
			case kLevel_PortOfAdia_Totem:
				OnBossEntry(kActor_InventoryItem_VisitedL1Boss);
				break;
			case kLevel_RiverOfSouls_Totem:
				OnBossEntry(kActor_InventoryItem_VisitedL2Boss);
				break;
			case kLevel_DeathMarsh_Totem:
				OnBossEntry(kActor_InventoryItem_VisitedL3Boss);
				break;
			case kLevel_BlindLair_Totem:
				OnBossEntry(kActor_InventoryItem_VisitedL4Boss);
				break;
			case kLevel_Hive_Totem:
				OnBossEntry(kActor_InventoryItem_VisitedL5Boss);
				break;
			case kLevel_MotherBoss:
				OnBossEntry(kActor_InventoryItem_VisitedL6Boss);
				break;
			case kLevel_PrimagenBoss:
				OnBossEntry(kActor_InventoryItem_VisitedPrimagen);
				
				// If the goal is to get to the lair, then it was reached
				if (OPTION_GOAL_PRIMAGEN_LAIR)
				{
					g_AP.IsGoalReached = 1;
				}
				break;
			
			// Check if the goal was to defeat the primagen, and set it if so
			case kLevel_Ending:
			case kLevel_EndingB:
				if (OPTION_GOAL_DEFEAT_PRIMAGEN)
				{
					g_AP.IsGoalReached = 1;
				}
				break;
		}
		
		// Handle the actor replacements
		DoActorReplacementsOnPlayerSpawn();
		
		// Recompute owned weapons in case of desyncs
		ComputeNumberOfOwnedProgressionWeapons();
	}
	
	//---------------------------
	// Sets the current map id based on the map id and player position
	void SetCurrentMapId(const int16 &in mapId)
	{
		// Don't set the map id on deserialize or we'll overwrite our value
		if (LocalPlayer.Actor().Deserialized())
		{
			return;
		}
		
		int16 modifier = 0;
		int regionIndex = LocalPlayer.Actor().WorldComponent().RegionIndex();
		
		switch(mapId)
		{
			case kLevel_PortOfAdia_2:
				if (regionIndex == WarpIndex_Level1_3To2b || 
					regionIndex == WarpIndex_Level1_4To2b)
				{
					modifier = 1;
				}
				break;
			case kLevel_PortOfAdia_3:
				if (regionIndex == WarpIndex_Level1_CheckpointTo3 || 
					regionIndex == WarpIndex_Level1_2bTo3)
				{
					modifier = 1;
				}
				break;
			case kLevel_PortOfAdia_9:
				if (regionIndex == WarpIndex_Level1_OTo9)
				{
					modifier = 1;
				}
				break;
			case kLevel_RiverOfSouls_6:
				if (regionIndex == WarpIndex_Level2_6aTo6b ||
					regionIndex == WarpIndex_Level2_GY1To6b)
				{
					modifier = 1;
				}
				else if (regionIndex == WarpIndex_Level2_GY1To6c ||
					regionIndex == WarpIndex_Level2_7To6c)
				{
					modifier = 2;
				}
				break;
			case kLevel_BlindLair_6:
				if (regionIndex == WarpIndex_Level4_8And6aTo6b)
				{
					modifier = 1;
				}
				break;
			case kLevel_Hive_8:
				if (regionIndex == WarpIndex_Level5_10To9 ||
					regionIndex == WarpIndex_Level5_E3To9 ||
					regionIndex == WarpIndex_Level5_9BottomTo9Top ||
					regionIndex == WarpIndex_Level5_9TopTo9Bottom)
				{
					modifier = 1;
				}
				break;
		}
			
		g_AP.CurrentMapId = (mapId * 100) + modifier;
	}
	
	//---------------------------
	// Skips the current cutscene for the given map
	// Warps the player instantly to the given warp id on that map
	// Does nothing if the map is not handled
	void SkipCutscene(const int16 &in mapId)
	{
		// Use the hub as a fallback
		int warpId = Warp_Id_HubCheckpoint;
		int warpMapId = kLevel_Hub;
		switch (mapId)
		{
			case kLevel_Hub:
				break;
			case kLevel_Intro_RiverOfSouls:
				warpId = Warp_Id_RiverOfSoulsStart;
				warpMapId = kLevel_RiverOfSouls_1;
				break;
			case kLevel_Intro_DeathMarshes:
				warpId = Warp_Id_DeathMarshesStart;
				warpMapId = kLevel_DeathMarsh_1;
				break;
			case kLevel_Intro_Blind:
				warpId = Warp_Id_BlindStart;
				warpMapId = kLevel_BlindLair_1;
				break;
			case kLevel_Intro_Hive:
				warpId = Warp_Id_HiveStart;
				warpMapId = kLevel_HiveTop;
				break;
			case kLevel_Intro_Lightship:
				warpId = Warp_Id_LightshipStart;
				warpMapId = kLevel_Lightship_1;
				break;
			default:
				Sys.Print("WARNING: Tried to skip cutscene on unexpected map: " + mapId);
				return;
		}
		
		CinemaPlayer.StopCinema();
		DoPlayerWarp(0, warpId, warpMapId, false);
	}
	
	//---------------------------
	// Reset everything on a new game.
	void HandleNewGame()
	{
		// No seed errors on a new game
		g_seedError = false;
	
		// IsCollected and IsSentToAP should be false for every location
		ResetCollectedStatuses();
		
		// Don't process death links for a bit
		ResetDeathLinkGracePeriod();
		
		// Set the default settings
		g_markPickups = OPTION_MARK_PICKUPS;
		g_markEnemies = OPTION_MARK_ENEMIES;
		
		// Reset the messages in flight and unset the queue
		g_outgoingMessageInFlight = false;
		g_outgoingMessageQueue.resize(0);
		g_AP.IsGoalReached = 0;
		
		// Set outgoing index to 0 to receive all items from AP
		ResetAPForLoadData(0);
		
		// For some reason, the bow no longer has starting ammo
		LocalPlayer.GiveWeapon(kWpn_Bow, 1000);
		
		// Give the starting inventory if in offline mode
		// Online mode will receive it from the server
		if (OPTION_OFFLINE_MODE)
		{
			array<int> startingInventoryItems = { OPTION_STARTING_INVENTORY_ITEMS };
			for (uint i = 0; i < startingInventoryItems.length(); i++)
			{
				TryGetInventoryItem(startingInventoryItems[i], true);
			}
			
			array<int> startingWeapons = { OPTION_STARTING_WEAPONS };
			for (uint i = 0; i < startingWeapons.length(); i++)
			{
				TryGivePlayerWeapon(startingWeapons[i], 1000, true);
			}
		}
		
		SkipCutscene(kLevel_Hub);
	}
	
	//---------------------------
	// Give all Primagen keys if set to all keys and level requirements are met
	// If the goal is only level requirements, check whether the goal is reached and set it if so
	void HandleHubGoals()
	{
		bool levelRequirementsUsedAndMet = AreLevelRequirementsUsedAndMet();
			
		if (OPTION_GOAL_LEVELS_GIVE_PRIMAGEN_KEYS &&
			levelRequirementsUsedAndMet &&
			GetInventoryItemCollectedTotal(kActor_PrimagenKey_1) == 0)
		{
			AllPrimagenKeys();
		}
		
		if (!ArePrimagenRequirementsUsed() && levelRequirementsUsedAndMet)
		{
			g_AP.IsGoalReached = 1;
		}
	}
	
	//---------------------------
	// If auto switch new weapon is off, show the riding gun warning.
	void TryShowRidingGunWarning()
	{
		kStr autoSwitchValue;
		if (Sys.GetCvarValue("g_autoswitchnewweapon", autoSwitchValue))
		{
			if (autoSwitchValue == "1")
			{
				Hud.AddMessage("!!! If softlocked, press Tilde, then type warp 125 !!!", 600);
				Hud.AddMessage("!!! Disable Auto-Switch new weapon before getting on the mount !!!", 600);
			}
		}
	}
	
	//---------------------------
	// Give a "token" indicating whether you've visited the associated map.
	// This is so we know whether to allow the player to re-enter boss fights.
	void OnBossEntry(const int &in inventoryItem)
	{
		if (!LocalPlayer.Inventory().HasBeenPickedUpBefore(inventoryItem))
		{
			LocalPlayer.Inventory().Give(inventoryItem);
		}
	}
	
	//---------------------------
	// Serializes the collectedLocations, sentToAPLocations, and g_outgoingMessageQueue by converting it to a trailing-pipe string
	// e.g. "51001|51002" for two locations
	void OnSerialize(kDict &out dict)
    {
		// We never want to save the UI, so close it out on a save
		if (ui !is null)
		{
			ui.Deactivate();
		}
		
		// Collected locations/sent to AP locations (pickups)
		kStr collectedLocations;
		kStr sentToAPLocations;
		for (uint i = 0; i < g_mapReplacements.length(); i++)
		{
			array<ReplacementEntry@>@ locations = g_mapReplacements[i];
			for (uint j = 0; j < locations.length(); j++)
			{
				if (locations[j].isCollected)
				{
					collectedLocations += "" + locations[j].apId + "|";
				}
				
				if (locations[j].isSentToAP)
				{
					sentToAPLocations += "" + locations[j].apId + "|";
				}
			}
		}
		
		// AP actor locations sent to AP
		kStr sentToAPActorLocations;
		for (uint i = 0; i < g_apActorLocations.length(); i++)
		{
			array<APActorLocation@>@ locations = g_apActorLocations[i];
			for (uint j = 0; j < locations.length(); j++)
			{
				if (locations[j].isSentToAP)
				{
					sentToAPActorLocations += "" + locations[j].apId + "|";
				}
			}
		}
		
		if (collectedLocations.Length() > 0)
		{
			SERIALIZE(collectedLocations);
		}
		
		if (sentToAPLocations.Length() > 0)
		{
			SERIALIZE(sentToAPLocations);
		}
		
		if (sentToAPActorLocations.Length() > 0)
		{
			SERIALIZE(sentToAPActorLocations);
		}
		
		// Outgoing message queue
		kStr outgoingMessageQueue;
		for (uint i = 0; i < g_outgoingMessageQueue.length(); i++)
		{
			outgoingMessageQueue += "" + g_outgoingMessageQueue[i] + "|";
		}
		
		if (outgoingMessageQueue.Length() > 0)
		{
			SERIALIZE(outgoingMessageQueue);
		}
	
		SERIALIZE(g_AP.OutgoingLastProcessedItemIdx);
		//Sys.Print("Saved last processed index: " + g_AP.OutgoingLastProcessedItemIdx);
		
		SERIALIZE(g_markPickups);
		SERIALIZE(g_markEnemies);
		SERIALIZE(g_AP.CurrentMapId);
		
		// Serialize the patch file value, as that's what we'll check against
		dict.Add("g_savedValidationSeed", "" + AP_VALIDATION_SEED);
	}

	//---------------------------
	// Deserializes the saved data on the player object:
	// - Writes the collected locations (see below)
	// - Writes the highest processed item index into the outgoing one so the client can read it
	// - Clears out any incoming/outgoing data because it's invalid at this point
	void OnDeserialize(kDict &in dict)
    {
		if (ui !is null)
		{
			ui.Deactivate();
		}
		
		ResetCollectedStatuses();
		ResetDeathLinkGracePeriod();
		g_AP.IsGoalReached = 0;
		
		DeserializeLocationFlags(dict, "collectedLocations");
		DeserializeLocationFlags(dict, "sentToAPLocations");
		DeserializeAPActorLocationFlags(dict);
		
		// Reset the messages in flight and unset the queue
		g_outgoingMessageInFlight = false;
		g_outgoingMessageQueue.resize(0);
		DeserializeOutgoingMessageQueue(dict);
		
		// We are now ready to receive data, so reset everything
		DESERIALIZE_INT(g_AP.OutgoingLastProcessedItemIdx);
		ResetAPForLoadData(g_AP.OutgoingLastProcessedItemIdx);
		
		//Sys.Print("Loaded last processed index: " + g_AP.OutgoingLastProcessedItemIdx);
		
		DESERIALIZE_BOOL(g_markPickups);
		DESERIALIZE_BOOL(g_markEnemies);
		DESERIALIZE_INT(g_AP.CurrentMapId);
		
		DESERIALIZE_INT(g_savedValidationSeed);
		g_seedError = g_savedValidationSeed != AP_VALIDATION_SEED;
		
		if (g_seedError)
		{
			Sys.Print("!!! UNMATCHING SEED LOADED !!!");
			Sys.Print("Expected: " + AP_VALIDATION_SEED + " (" + AP_SLOT_NAME + ")");
			Sys.Print("Deserialized: " + g_savedValidationSeed);
		}
	}
	
	//---------------------------
	// Deserializes the saved location data on the player object:
	// - Reads the collected locations by converting the trailing pipe string
	//   and setting the flags on the replacement objects.
	void DeserializeLocationFlags(
		kDict &in dict,
		const kStr &in key)
	{
		kStr data;
		if (!dict.GetString(key, data))
		{
			return;
		}
	
		kStr current = "";
		for (uint i = 0; i < data.Length(); i++)
		{
			int8 c = data[i];
			if (c == "|"[0])
			{
				int apId = current.Atoi();
				int mapId = ConvertMapIdFromApId(apId);
				if (key == "collectedLocations")
				{
					CollectLocation(apId, mapId);
				}
				else
				{
					MarkSentToAP(apId, mapId);
				}
				
				current = "";
			}
			else
			{
				current += m_asciiChars[c];
			}
		}
	}
	
	//---------------------------
	// Deserializes the saved location data on the player object:
	// - Reads the collected locations by converting the trailing pipe string
	//   and setting the flags on the replacement objects.
	void DeserializeAPActorLocationFlags(kDict &in dict)
	{
		kStr data;
		if (!dict.GetString("sentToAPActorLocations", data))
		{
			return;
		}
	
		kStr current = "";
		for (uint i = 0; i < data.Length(); i++)
		{
			int8 c = data[i];
			if (c == "|"[0])
			{
				int apId = current.Atoi();
				int mapId = ConvertMapIdFromApId(apId);
				MarkAPActorLocationSentToAP(apId, mapId);
				
				current = "";
			}
			else
			{
				current += m_asciiChars[c];
			}
		}
	}
	
	//---------------------------
	// Deserializes the saved outgoing message queue data on the player object:
	// - Reads the items to sync by converting the trailing pipe string
	//   and then places them into the array.
	void DeserializeOutgoingMessageQueue(kDict &in dict)
	{
		kStr data;
		if (!dict.GetString("outgoingMessageQueue", data))
		{
			return;
		}
	
		kStr current = "";
		for (uint i = 0; i < data.Length(); i++)
		{
			int8 c = data[i];
			if (c == "|"[0])
			{		
				g_outgoingMessageQueue.insertLast(current.Atoi());
				current = "";
			}
			else
			{
				current += m_asciiChars[c];
			}
		}
	}

	//---------------------------
	// Checks for incoming and outgoing messages if there's no seed error, where it will
	// instead continuously display error messages.
	//
	// Also handles UI display.
	void OnTick(void)
	{	
		if (g_seedError)
		{
			HandleSeedError();
		}
		else if (!CinemaPlayer.Playing())
		{	
			HandleClientPing();
			ProcessIncomingMessages();
			ProcessOutgoingMessages();
			ProcessDeathLink();
		}
		
		if (ui is null)
        {
            @ui = RandoUI();
        }
		ui.OnTick();
		
		if (g_pickupMessageCooldown > 0)
		{
			g_pickupMessageCooldown--;
		}
		
		TryDisplayProgressMenu();
	}
	
	//---------------------------
	// Pings the client by setting g_AP.ClientPingPending to true.
	// If the client did not and displays an error if it didn't reset the ping flag in time.
	void HandleClientPing()
	{
		if (OPTION_OFFLINE_MODE)
		{
			return;
		}
		
		if (g_clientPingWaitTime > 0)
		{
			g_clientPingWaitTime--;
		}
		else if (g_AP.ClientPingPending == 0)
		{
			if (g_wasDisconnected)
			{
				g_wasDisconnected = false;
				Hud.AddMessage("Client connected!", 300);
			}
		
			g_AP.ClientPingPending = 1;
			g_clientPingWaitTime = 300;
		}
		else
		{
			g_clientPingWaitTime = 300;
			g_wasDisconnected = true;
			Hud.AddMessage("Please connect the Turok 2 AP client.", 300);
			Hud.AddMessage("Client not responding!", 300);
		}
	}
	
	//---------------------------
	// If there's a seed error, display an error message on a cooldown.
	void HandleSeedError()
	{
		if (g_errorMessageCooldown > 0)
		{
			g_errorMessageCooldown--;
		}
		else 
		{
			Hud.AddMessage("Expected slot name: " + AP_SLOT_NAME, 360);
			Hud.AddMessage("Check that you loaded the correct save/patch file.", 360);
			Hud.AddMessage("Seed mismatch! Not processing AP checks...", 360);
			g_errorMessageCooldown = 360;
		}
	}
	
	//---------------------------
	// Used to send death links if the setting is on.
	// We will always set it in case the client is overriding the setting.
	void OnDeath(kDamageInfo& in damageInfo)
	{
		ResetDeathLinkGracePeriod();
		
		if ((damageInfo.flags & DF_DEATH_LINK) != 0)
		{
			return;
		}

		// No source doesn't usually happen... use a generic message
		if (damageInfo.source is null)
		{
			g_AP.SendDeathType = AP_DEATH_GENERIC;
			return;
		}
		
		switch (damageInfo.source.Type())
		{
			case kActor_Player:
				if ((damageInfo.flags & DF_LAVA) != 0)
				{
					g_AP.SendDeathType = AP_DEATH_LAVA;
					return;
				}
				if ((damageInfo.flags & DF_VOID) != 0)
				{
					g_AP.SendDeathType = AP_DEATH_VOID;
					return;
				}
				if ((damageInfo.flags & DF_DROWN) != 0)
				{
					// River of souls is covered here too
					g_AP.SendDeathType = AP_DEATH_WATER;
					return;
				}
				if ((damageInfo.flags & DF_SWAMP) != 0)
				{
					g_AP.SendDeathType = AP_DEATH_SWAMP;
					return;
				}
				
				g_AP.SendDeathType = AP_DEATH_PLAYER_GENERIC;
				return;
			case kActor_Misc_Turret:
				g_AP.SendDeathType = AP_DEATH_TURRET;
				return;
		}
		
		if (damageInfo.particle !is null)
		{
			switch(damageInfo.particle.ParticleType())
			{
				case 256:
					g_AP.SendDeathType = AP_DEATH_EMBER;
					return;
				case 259:
					g_AP.SendDeathType = AP_DEATH_ROCK;
					return;
			}
			
			g_AP.SendDeathType = AP_DEATH_ENEMY_SHOT;
			return;
		}
		
		// Source not a player without a particle = melee death
		g_AP.SendDeathType = AP_DEATH_ENEMY_MELEE;
	}
}

//---------------------------
// Checks if the player is using their scope
bool IsScoped(void)
{
	return LocalPlayer.WeaponActor() !is null && LocalPlayer.WeaponActor().ScopeReady();
}

//---------------------------
// Gets the number of levels the player has finished
int16 GetNumberOfFinishedLevels(void)
{
	int16 finishedLevels = 0;
	if (GetInventoryItemCurrentTotal(kActor_InventoryItem_FinishedLevel1) > 0) { finishedLevels++; }
	if (GetInventoryItemCurrentTotal(kActor_InventoryItem_FinishedLevel2) > 0) { finishedLevels++; }
	if (GetInventoryItemCurrentTotal(kActor_InventoryItem_FinishedLevel3) > 0) { finishedLevels++; }
	if (GetInventoryItemCurrentTotal(kActor_InventoryItem_FinishedLevel4) > 0) { finishedLevels++; }
	if (GetInventoryItemCurrentTotal(kActor_InventoryItem_FinishedLevel5) > 0) { finishedLevels++; }
	if (GetInventoryItemCurrentTotal(kActor_InventoryItem_FinishedLevel6) > 0) { finishedLevels++; }
	
	return finishedLevels;
}

//---------------------------
// A cache of all weapon ids that are considered progression.
// These are all weapons excluding the Talon, Bow, Nuke, Harpoon Gun, and Torpedo Launcher.
array<int> g_progressionWeaponIds = {
	kWpn_Blade,
	kWpn_TekBow,
	kWpn_Pistol,
	kWpn_Magnum,
	kWpn_Tranq,
	kWpn_ChargeDart,
	kWpn_Shotgun,
	kWpn_Shredder,
	kWpn_PlasmaRifle,
	kWpn_Firestorm,
	kWpn_SunfirePod,
	kWpn_Bore,
	kWpn_PFM,
	kWpn_GrenadeLauncher,
	kWpn_MissileLauncher,
	kWpn_FlameThrower,
	kWpn_RazorWind
};

//---------------------------
// A variable storing the number of owned progression weapons.
// This is recalculated when a new weapon is received, and when the player spawns.
int g_numberOfOwnedProgressionWeapons = 0;

//---------------------------
// Computes the number of owned progression weapons and stores it in the global.
// These are all weapons excluding the Talon, Bow, and Nuke
void ComputeNumberOfOwnedProgressionWeapons(void)
{
	int count = 0;
	for (uint i = 0; i < g_progressionWeaponIds.length(); i++)
	{
		if (LocalPlayer.HasWeapon(g_progressionWeaponIds[i]))
		{
			count++;
		}
	}
	g_numberOfOwnedProgressionWeapons = count;
}