//----------------------------------
// A script for all enemies that can be randomized.
//----------------------------------
class RandoEnemy : ScriptActor
{
	// The original actor (that this one replaced; null if not replaced)
	kActor@ originalActor;
	
	// The ap actor location this is associated with
	// If null, either enemysanity is off, or this isn't a check anymore
	APActorLocation@ apEntry;
	
	// Whether this is the replaced actor (i.e. not the original)
	bool isReplacedActor;
	
	// Whether this is an actor that is never replaced in enemizer
	// Used by some Mites in level 5 and Sisters of Despair in level 2
	bool neverReplacedActor;
	
	// Whether the original actor wouldn't be visible
	// Used to show the replacement when necessary
	bool isNotYetShown;
	
	// Whether this was a spawn that we processed
	bool processedSpawn;
	
	// Whether this was a spawned by an enemy trap
	bool isEnemyTrapSpawn;
	
	// Whether the important indicator was shown
	// Used for performance reasons
	bool importantShown;
	
	// Whether the player has this enemy's soul
	bool hasSoul;
	
	// Whether the enemy has been killed without a soul
	bool soullessDeath;
	
	// Used to only run the fx effect once
	bool runningSoulFxEffect;

	//----------------------------------
	// Constructor
	// @actor: The actor that was loaded
    RandoEnemy(kActor @actor)
    {
		super(@actor);
		
		// Leapers and Compies share the same type
		// Reassign the Compy type based on the initial Health value
		if (actor.Type() == kActor_AI_Leaper && actor.Health() <= 2.0f)
		{
			actor.Type() = kActor_AI_Compy;
		}
		
		SetApEntry();
		RandomizeScale();
		InitializeSoul();
	}
	
	//----------------------------------
	// Sets a pointer to the original actor.
	// Marks this one as replaced.
	// Unsets the AP entry from the original actor so the kill/important marker can be properly handled.
	void SetOriginalActor(kActor@ actor)
	{
		@originalActor = actor;
		this.isReplacedActor = true;
		SetApEntry();
		InitializeSoul();
	}
	
	//----------------------------------
	// Marks the enemy as an enemy trap.
	// Marks processed spawn to true, as it has a tag id of -1, but shouldn't be processed.
	// Sets the enemy trap flag as well.
	void MarkAsEnemyTrap()
	{
		this.processedSpawn = true;
		this.isEnemyTrapSpawn = true;
		if (processedSpawn)
		{
			@apEntry = null;
		}
		hasSoul = true;
		soullessDeath = false;
		self.Flags() &= ~AF_HIDDEN;
	}
	
	//----------------------------------
	// Sets whether the original actor wouldn't yet be visible to the player
	void SetIsNotYetShown(const bool &in isNotYetShown)
	{
		this.isNotYetShown = isNotYetShown;
		if (isNotYetShown)
		{
			self.Flags() |= AF_HIDDEN;
		}
	}
	
	//----------------------------------
	// Sets whether the actor is never replaced in enemizer
	// Also tries to set the ApEntry, because this would change whether this gets a value
	void SetNeverReplacedActor(const bool &in neverReplacedActor)
	{
		this.neverReplacedActor = neverReplacedActor;
		SetApEntry();
	}
	
	//----------------------------------
	// Looks up the AP entry so it can be processed when the enemy dies.
	// Sets to null if it's already checked or there is no entry.
	//
	// We'll only use AP entries for replacements when enemizer is in use so the important icon
	// is only placed on enemies that are visible.
	//
	// We'll also only use AP entries for enemies that are available for all difficulties.
	void SetApEntry()
	{
		@apEntry = null;
		if (!neverReplacedActor && ( // Always try to look up the entry if it's never replaced
				(OPTION_ENEMIZER != 0 && !isReplacedActor) ||  // Skip original enemizer enemies
				processedSpawn || // Already processed, so there'll be no entry
				
				// Only process enemies present in all difficulties
				((self.Flags() & (1 << 10)) == 0) || // easy
				((self.Flags() & (1 << 11)) == 0) || // normal
				((self.Flags() & (1 << 12)) == 0) || // hard
				((self.Flags() & (1 << 13)) == 0)) // hardcore
			)
		{
			return;
		}
		
		APActorLocation@ apActorLocation;
		TryGetAPActorLocationForCurrentMap(self.TID(), apActorLocation);
		if (apActorLocation !is null && !apActorLocation.isSentToAP && apActorLocation.apId > 0)
		{
			@apEntry = apActorLocation;
		}
	}
	
	//----------------------------------
	// Initializes the enemy soul flag based on the enemy and settings.
	// Also plays the FxEffect to make it transparent/blue
	// If no soul, remove the actor if set to No Spawn.
	void InitializeSoul()
	{
		hasSoul = false;
		if (!UsingEnemySouls())
		{
			hasSoul = true;
			return;
		}
		
		// Very important for enemizer with no spawns, else enemies may not appear
		self.Flags() &= ~AF_HIDDEN;
		soullessDeath = false; 
		
		// Get the enemy type based on the original enemy
		int enemyType = isReplacedActor && originalActor !is null
			? originalActor.Type()
			: self.Type();
			
		hasSoul = HasEnemySoul(enemyType);
		if (!hasSoul && OPTION_ENEMY_SOULS == ENEMY_SOULS_NO_SPAWNS)
		{
			if (originalActor !is null)
			{
				originalActor.Flags() |= AF_HIDDEN;
			}
			self.Flags() |= AF_HIDDEN;
			soullessDeath = true;
		}
	}
	
	//----------------------------------
	// Randomizes the scale of the given actor based on the settings
	// 0: No adjustment
	// 1: Proportional
	// 2: Random proportions
	void RandomizeScale()
	{
		if (OPTION_RANDOMIZE_ENEMY_SIZES == 0)
		{
			return;
		}
		
		kVec3 scale = self.Scale();
		if (OPTION_RANDOMIZE_ENEMY_SIZES == 1)
		{
			float multiplier = RandomPercentageMultiplier(OPTION_ENEMY_SIZE_MAX_PERCENTAGE);
			self.Scale().Set(scale.x * multiplier, scale.y * multiplier, scale.z * multiplier);
		}
		else if (OPTION_RANDOMIZE_ENEMY_SIZES == 2)
		{
			self.Scale().Set(
				scale.x * RandomPercentageMultiplier(OPTION_ENEMY_SIZE_MAX_PERCENTAGE),
				scale.y * RandomPercentageMultiplier(OPTION_ENEMY_SIZE_MAX_PERCENTAGE),
				scale.z * RandomPercentageMultiplier(OPTION_ENEMY_SIZE_MAX_PERCENTAGE));
		}
	}
	
	//----------------------------------
	// Serializes the instance data
	void OnSerialize(kDict &out dict)
    {
		SERIALIZE(isReplacedActor);
		SERIALIZE(isNotYetShown);
		SERIALIZE(processedSpawn);
		SERIALIZE(isEnemyTrapSpawn);
		SERIALIZE(neverReplacedActor);
		SERIALIZE(importantShown);
		SERIALIZE(hasSoul);
		SERIALIZE(soullessDeath);
	}
	
	//----------------------------------
	// Deserializes the instance data.
	// Finds the AP entry.
	// Finds the original actor based on the tag ids.
	void OnDeserialize(kDict &in dict)
    {
		DESERIALIZE_BOOL(isReplacedActor);
		DESERIALIZE_BOOL(isNotYetShown);
		DESERIALIZE_BOOL(processedSpawn);
		DESERIALIZE_BOOL(isEnemyTrapSpawn);
		DESERIALIZE_BOOL(neverReplacedActor);
		DESERIALIZE_BOOL(importantShown);
		DESERIALIZE_BOOL(hasSoul);
		DESERIALIZE_BOOL(soullessDeath);
		SetApEntry();
		
		if (!isReplacedActor)
		{
			return;
		}
		
		kActorIterator actorIterator;
		kActor@ actor;
		while((@actor = actorIterator.GetNext()) !is null)
		{
			if (actor.TID() == self.TID() &&
				actor.EnemyAIComponent() !is null)
			{
				RandoEnemy@ enemyScript = cast<RandoEnemy@>(GetScript(actor));
				if (enemyScript !is null && !enemyScript.isReplacedActor)
				{
					@originalActor = actor;
					return;
				}
			}
		}
	}
	
	//----------------------------------
	// If you don't have enemy's soul...
	// - If the enemy would die, hide them and make sure they don't die
	// - We cannot remove normal enemies, as it triggers events when loading saves
	// - Remove spawned enemies so new ones can spawn
	void OnPreDamage(kDamageInfo& in dmgInfo)
	{
		if (!hasSoul && (self.Health() - dmgInfo.hits <= 0.0f))
		{
			float halfHeight = self.WorldComponent().Height() / 2;
			kVec3 spawnPosition = kVec3(
				self.Origin().x, 
				self.Origin().y, 
				self.Origin().z + halfHeight);
			ParticleFactory.Spawn(kParticle_NoSoulDeath, self, spawnPosition, kQuat(0, 0, 0), Math::vecZero);
			
			soullessDeath = true;
			if (self.TID() > 0)
			{
				dmgInfo.hits = 0;
				self.Health() = 100.0f;
				self.Flags() |= AF_HIDDEN;
				
				// Disable all hotpoints to delete lingering particles
				if (self.RenderMeshComponent() !is null)
				{
					for (uint i = 0; i < 32; i++)
					{
						self.RenderMeshComponent().ToggleHotPoint(i, false);
					}
				}
			}
			else
			{
				self.Remove();
				if (originalActor !is null)
				{
					originalActor.Remove();
				}
			}
		}
	}
	
	//----------------------------------
	// When the replacement dies...
	// - Send the actor to AP, if applicable
	// - Send the soul check, if applicable
	// - Kill the original actor to trigger any events.
	//   (setting Health to 0 does not work)
	void OnDeath(kDamageInfo& in dmgInfo)
	{
		if (apEntry !is null)
		{
			apEntry.SendCheckToAP();
			self.Flags() &= ~AF_IMPORTANT;
			@apEntry = null;
		}
		
		if (!isReplacedActor)
        {
			if (!isEnemyTrapSpawn)
			{
				TrySendEnemySoulCheck(self);
			}
            return;
        }
		
		// Don't kill the original actor if it's stale to avoid crashes
		// Also check for other death conditions, just in case
		bool isSpawn = self.TID() < 0;
		if (originalActor !is null && 
			!originalActor.IsStale() &&
			originalActor.Health() > 0 &&
			((originalActor.Flags() & AF_DEAD) == 0))
		{
			// Spawns can be removed, but also try to send the soul check
			if (isSpawn)
			{
				TrySendEnemySoulCheck(originalActor);
				originalActor.Remove();
			}
			
			// Others should be killed so linked events trigger
			else
			{
				kDamageInfo damageInfo;
				damageInfo.hits = originalActor.Health() * 10.0f;
				@damageInfo.source = LocalPlayer.Actor().CastToActor();
				originalActor.InflictDamage(damageInfo);
			}
		}
		
		// Fade spawns to clear up any actor space
		if (isSpawn)
		{
			self.RunFxEvent("Hostage_Fade");
		}
	}
	
	//----------------------------------
	// Handle visiblity every tick for replacement actors
	// - If the original wouldn't be visible, check if that changed, and if so,
	//   hide it and show the replacement
	// - Else, set the original to hidden if it's ever shown for some reason
	void OnTick(void)
	{
		// If they are "dead", they should stay hidden
		if (soullessDeath)
		{
			self.Flags() |= AF_HIDDEN;
			return;
		}
		
		// Show the FX effect if the enemy doesn't have a soul
		// No spawn shouldn't be affected because it's not visible anyway
		if (!hasSoul && !runningSoulFxEffect)
		{
			self.RunFxEvent("NoSoulTransparent");
			runningSoulFxEffect = true;
		}
	
		// If this enemy is a check and we have the soul, show the important indicator when it's visible
		if (hasSoul && 
			(self.Flags() & AF_HIDDEN) == 0 && 
			g_markEnemies && 
			!importantShown && 
			apEntry !is null)
		{
			self.Flags() |= AF_IMPORTANT;
			importantShown = true;
		}
		
		// Handles enemies sharing the same ap entry
		if (apEntry !is null && apEntry.isSentToAP)
		{
			self.Flags() &= ~AF_IMPORTANT;
		}
	
		if (OPTION_ENEMIZER == ENEMIZER_NONE)
		{
			return;
		}
		
		if (self.TID() <= 0)
		{
			// This is a processed enemy, so no need to replace them
			if (processedSpawn || isReplacedActor)
			{
				return;
			}
			
			// If we're not processing spawned enemies, don't replace them
			// Totems will be replaced based on the enemizer setting itself, so handle that separately
			if (OPTION_ENEMIZER_SPAWNERS == ENEMIZER_SPAWNER_NONE && 
				!IsTotemLevel(Game.ActiveMapID()))
			{
				processedSpawn = true;
				return;
			}
			
			processedSpawn = true;
			ReplaceEnemyActor(self, true);
			self.Flags() |= AF_HIDDEN;
			return;
		}
		
		if (!isReplacedActor || originalActor is null)
		{
			return;
		}
		
		bool isOriginalVisible = (originalActor.Flags() & AF_HIDDEN) == 0;
		if (isNotYetShown)
		{
			if (isOriginalVisible)
			{
				isNotYetShown = false;
				originalActor.Flags() |= AF_HIDDEN;
				self.Flags() &= ~AF_HIDDEN;
			}
		}
		else if (isOriginalVisible)
		{
			originalActor.Flags() |= AF_HIDDEN;
		}
	}
}

enum EnemySoulsType
{
	ENEMY_SOULS_NONE = 0,
	ENEMY_SOULS_NONE_INCLUDE_CHECKS = 1,
	ENEMY_SOULS_NO_SPAWNS = 2,
	ENEMY_SOULS_NO_TRIGGERS = 3
}

//----------------------------------
// Returns whether the first unique enemy killed sends a check.
// Meaning, the setting is any value besides none.
bool UniqueEnemiesSendChecks()
{
	return OPTION_ENEMY_SOULS != ENEMY_SOULS_NONE;
}

//----------------------------------
// Returns whether enemy souls are on.
bool UsingEnemySouls()
{
	return OPTION_ENEMY_SOULS == ENEMY_SOULS_NO_SPAWNS ||
		OPTION_ENEMY_SOULS == ENEMY_SOULS_NO_TRIGGERS;
}

//----------------------------------
// Returns whether the player has the given enemy's soul
// A few RandoEnemy types don't have soul items, so we'll always return true for those.
bool HasEnemySoul(const int &in enemyType)
{
	return enemyType == kActor_AI_FleshWorm ||
		enemyType == kActor_AI_Grub ||
		enemyType == kActor_AI_MotherGrub ||
		GetInventoryItemCollectedTotal(enemyType) > 0;
}