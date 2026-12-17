//------------------------------
// Functions for processing the checks we send/receive from Archipelago.
//------------------------------

// Grace period for deathlinks
int g_deathLinkGraceTime;

//----------------------------------
// Process incoming messages if we aren't processing a message already.
void ProcessIncomingMessages(void)
{
	if (g_AP.IncomingStatus != AP_PROCESSING)
	{
		return;
	}
	
	ProcessMessage(g_AP.IncomingMessageData, g_AP.IncomingMessageType);
	
	// Set this back to ready so AP knows it can send more
	g_AP.IncomingMessageType = AP_MSGTYPE_NONE;
	g_AP.IncomingMessageData = 0;
	
	// Set the index so we know what was processed last
	g_AP.OutgoingLastProcessedItemIdx = g_AP.IncomingLastProcessedItemIdx;
	g_AP.IncomingStatus = AP_READY;
	
	//Sys.Print("Updated last processed index: " + g_AP.OutgoingLastProcessedItemIdx);
}

//----------------------------------
// Handles giving the player the item from the given data and type.
void ProcessMessage(
	const int &in data, 
	const int &in type = AP_IN_MSGTYPE_LOCAL)
{
	int typeToUse = type;
	if (type == AP_IN_MSGTYPE_LOCAL)
	{
		typeToUse = GetAPInTypeFromData(data);
	}

	switch(typeToUse)
	{
		case AP_MSGTYPE_NONE:
			// Do nothing if there's no message type!
			break;
		case AP_IN_MSGTYPE_GET_PICKUP:
			HandleGetPickup(data);
			break;
		case AP_IN_MSGTYPE_GET_WEAPON:
			TryGivePlayerWeapon(data);
			break;
		case AP_IN_MSGTYPE_GET_AMMO:
			GetAmmoInRandomWeapon();
			break;
		case AP_IN_MSGTYPE_GET_INVENTORY_ITEM:
			TryGetInventoryItem(data);
			break;
		case AP_IN_MSGTYPE_GET_TRAP:
			TryTriggerTrap(data);
			break;
		default:
			Sys.Print("Did not handle incoming message: " + g_AP.IncomingMessageType + ". Data: " + data);
	}
}

//----------------------------------
// Gets the AP message type from the type of actor.
// Used for local rewards from ActionObjects.
int GetAPInTypeFromData(const int &in data)
{
	// This is an event, we don't want to give the player anything
	if (data == 0)
	{
		return AP_MSGTYPE_NONE;
	}

	if (data == kActor_Item_RandomAmmo)
	{
		return AP_IN_MSGTYPE_GET_AMMO;
	}
	
	kDictMem@ actorDef = g_indexDefManager.GetEntry(data);
	if (actorDef is null)
	{
		return AP_IN_MSGTYPE_LOCAL;
	}
	
	int trapType;
	if (actorDef.GetInt("rando.trapType", trapType))
	{
		return AP_IN_MSGTYPE_GET_TRAP;
	}
	
	kStr className;
	actorDef.GetString("className", className);
	
	if (className == "kexInventoryPickup")
	{
		return AP_IN_MSGTYPE_GET_INVENTORY_ITEM;
	}
	
	if (className == "kexWeaponPickup")
	{
		return AP_IN_MSGTYPE_GET_WEAPON;
	}
	
	if (className == "kexLifeForcePickup" ||
		className == "kexHealthPickup")
	{
		return AP_IN_MSGTYPE_GET_PICKUP;
	}
	
	// Couldn't match anything...
	return AP_IN_MSGTYPE_LOCAL;
}

//----------------------------------
// This includes health and life forces.
// Health will be given directly.
// Life forces have no way of being given, so they will be spawned in.
void HandleGetPickup(int &in data)
{
	kDictMem@ entry = g_indexDefManager.GetEntry(data);
	
	// ALL actors will have an entry here
	if (entry is null)
	{
		Sys.Print("Tried to use non-existant actor: " + data);
		return;
	}
	
	kStr className;
	entry.GetString("className", className);
	
	if (TryGivePlayerHealth(data))
	{
		return;
	}
	
	if (className == "kexLifeForcePickup")
	{
		SpawnActorOnPlayer(data);
	}
}

//----------------------------------
// Process messages to send to AP.
//
// We keep track of whether we're currently waiting for the server to process a message.
// Once it's processed, we remove it from the queue and unset that flag.
//
// Once the server is ready (and we aren't waiting for it anymore), we grab the
// next message from the queue and set it to the message data and type and set the
// flags so the client knows there's a new message.
//
// This is done this way so we can seriaize the outgoing message queue and reload it if
// not everything was synced before saving.
void ProcessOutgoingMessages(void)
{
	// If something is sent but not confirmed, wait
	if (g_outgoingMessageInFlight)
	{
		// If the client finished processing it, remove the message
		if (g_AP.OutgoingStatus == AP_READY)
		{
			g_outgoingMessageQueue.removeAt(0);
			g_outgoingMessageInFlight = false;
		}
	}
	
	// Do not process if AP is still processing the last message
	if (g_outgoingMessageInFlight ||
		g_AP.OutgoingStatus != AP_READY || 
		g_outgoingMessageQueue.length() == 0)
	{
		return;
	}
	
	int apId = g_outgoingMessageQueue[0];
	g_AP.OutgoingMessageData = apId;
	//Sys.Print("Sent check to AP: " + apId);
	
	// Now the python script knows it can read the data we set
	g_AP.OutgoingStatus = AP_PROCESSING;
	
	// Mark as in-flight, but don't remove yet
	g_outgoingMessageInFlight = true;
}

//----------------------------------
// Processes any pending death links.
// We don't queue these up. The most recent one received will be used if there are
// multiple sent before they can all be processed.
//
// If we are in our grace period, it will eat any received death links.
void ProcessDeathLink()
{
	if (g_deathLinkGraceTime > 0)
	{
		g_deathLinkGraceTime--;
		g_AP.ReceivedDeath = 0;
		return;
	}

	if (g_AP.ReceivedDeath == 0 || OPTION_DEATH_LINK_SEVERITY == 0)
	{
		return;
	}
	
	kActor@ player = LocalPlayer.Actor().CastToActor();
	kDamageInfo damageInfo;
	
	if (OPTION_DEATH_LINK_SEVERITY == AP_DEATH_LINK_RANDOM)
	{
		player.Health() = RandomInt(0, int(Math::Ceil(player.Health())) - 1);
	}
	else if (OPTION_DEATH_LINK_SEVERITY == AP_DEATH_LINK_RANDOM_NO_DEATH)
	{
		player.Health() = RandomInt(1, int(Math::Ceil(Math::Max(player.Health() - 1, 1))));
	}
	else if (OPTION_DEATH_LINK_SEVERITY < 100)
	{
		float damageToTake = player.Health() * (OPTION_DEATH_LINK_SEVERITY / 100.0f);
		float newHealth = player.Health() - damageToTake;
		player.Health() = Math::Max(newHealth, 1);
	}
	
	if (player.Health() <= 0 || OPTION_DEATH_LINK_SEVERITY >= 100)
	{
		// We really need to avoid setting the health to 0 and not damaging the player
		// because that puts the game in a weird glitched state. Here, we set the health
		// to 1, and damage the player for 10 to guarantee death and to invoke the death
		// handling like the game normally does.
		player.Health() = 1;
	
		damageInfo.flags |= DF_NORMAL | DF_DEATH_LINK;
		@damageInfo.target = @LocalPlayer.Actor().CastToActor();
		damageInfo.hits = 10;
		Hud.AddMessage("A mysterious force has killed you!");
	}
	else
	{
		Hud.AddMessage("A mysterious force has damaged you!");
	}
	
	// Only plays the damage sound if not actually dying
	player.InflictDamage(damageInfo);
	HandleAdonTrap();
	g_AP.ReceivedDeath = 0;
}

//----------------------------------
// Set to ~10 seconds. Will eat any received death links during this time.
// Expected to be called on a new game, loaded game, and dying in any way.
void ResetDeathLinkGracePeriod()
{
	g_deathLinkGraceTime = 600;
}