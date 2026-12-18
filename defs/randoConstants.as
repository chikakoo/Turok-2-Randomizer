// Undefined flags
#define PF_NOWEAPON 1 << 21
#define DF_SWAMP 1 << 8
#define DF_VOID 1 << 7

// Custom flags
#define DF_DEATH_LINK 1 << 31

// Voices
#define ADON_VOICE_START 10000
#define ADON_VOICE_END 10035

// Custom particles
#define kParticle_NoSoulDeath 10003

// Inventory items add 400000 to the existing id to get
// the "how many have I ever collected" value
#define RANDO_INVENTORY_ITEM_OFFSET 400000

// Called in UserEvent to get the script object back
#define RANDO_MSG_GET_SCRIPT 100

#define kWpn_ShotgunAlt 23 //kWpn_RaptorClaws
#define kWpn_ShredderAlt 24 //kWpn_Crossbow_MP
#define kWpn_TekBowAlt 25 //kWpn_Plasma_MP

// ---------
// Undefined actors
// ---------
#define kActor_ThrowableBoulder 1150

// Ammo
#define kActor_Item_APItemProgression 100000
#define kActor_Item_APItemUseful 100001
#define kActor_Item_APItemNonProgression 100002
#define kActor_Hub_PrimagenKeyTrigger 200000

#define kActor_ProgressionBlocker_WarpBarrier 200100
#define kActor_ProgressionBlocker_Level1Barrier 200200
#define kActor_ProgressionBlocker_WeaponBarrier 200300
#define kActor_Collider_MapDetection 200400
#define kActor_InventoryItem_ProgressiveWarpL1 201001
#define kActor_InventoryItem_ProgressiveWarpL2 201002
#define kActor_InventoryItem_ProgressiveWarpL3 201003
#define kActor_InventoryItem_ProgressiveWarpL4 201004
#define kActor_InventoryItem_ProgressiveWarpL5 201005
#define kActor_InventoryItem_ProgressiveWarpL6 201006

// Dumb way to detect that you should be able to warp back to bosses if you leave
#define kActor_InventoryItem_VisitedPrimagen 202000
#define kActor_InventoryItem_VisitedL1Boss 202001
#define kActor_InventoryItem_VisitedL2Boss 202002
#define kActor_InventoryItem_VisitedL3Boss 202003
#define kActor_InventoryItem_VisitedL4Boss 202004
#define kActor_InventoryItem_VisitedL5Boss 202005
#define kActor_InventoryItem_VisitedL6Boss 202006

#define kActor_InventoryItem_FinishedLevel1 203001
#define kActor_InventoryItem_FinishedLevel2 203002
#define kActor_InventoryItem_FinishedLevel3 203003
#define kActor_InventoryItem_FinishedLevel4 203004
#define kActor_InventoryItem_FinishedLevel5 203005
#define kActor_InventoryItem_FinishedLevel6 203006

#define kActor_Item_RandomAmmo 30000 // Limited to int16 for generators
#define kActor_Generator_RandomAmmo 30100
#define kActor_Generator_FullHealth 30101

#define RANDO_TRAP_TYPE_ENEMY 0
#define RANDO_TRAP_TYPE_DAMAGE 1
#define RANDO_TRAP_TYPE_SPAM 2
#define RANDO_TRAP_TYPE_ADON 3

#define kActor_Trap_Enemy_Silver_Health 900000
#define kActor_Trap_Enemy_Blue_Health 900001
#define kActor_Trap_Enemy_Full_Health 900002
#define kActor_Trap_Enemy_Ultra_Health 900003

#define kActor_Trap_Damage_Silver_Health 900010
#define kActor_Trap_Damage_Blue_Health 900011
#define kActor_Trap_Damage_Full_Health 900012
#define kActor_Trap_Damage_Ultra_Health 900013

#define kActor_Trap_Spam_Silver_Health 900020
#define kActor_Trap_Spam_Blue_Health 900021
#define kActor_Trap_Spam_Full_Health 900022
#define kActor_Trap_Spam_Ultra_Health 900023

#define kActor_Trap_Adon_Silver_Health 900030
#define kActor_Trap_Adon_Blue_Health 900031
#define kActor_Trap_Adon_Full_Health 900032
#define kActor_Trap_Adon_Ultra_Health 900033

#define kActor_InventoryItem_Level1Key 4300
#define kActor_InventoryItem_Level2Key 4310
#define kActor_InventoryItem_Level3Key 4320
#define kActor_InventoryItem_Level4Key 4330
#define kActor_InventoryItem_Level5Key 4340
#define kActor_InventoryItem_Level6Key 4350

#define kActor_MissionItem_PowerCell 4200
#define kActor_MissionItem_GateKey 4030
#define kActor_MissionItem_GraveyardKey 4025
#define kActor_MissionItem_CaveDoorKey 4020
#define kActor_MissionItem_IonCapacitor 4231
#define kActor_MissionItem_BlueLaserCell 4230
#define kActor_MissionItem_RedLaserCell 4229

#define kActor_MissionItem_L3SatchelCharge 4100
#define kActor_MissionItem_L4SatchelCharge 4111
#define kActor_MissionItem_L5SatchelCharge 4110

#define kActor_InventoryItem_NukePart 4500

#define kActor_Feather_3 4400
#define kActor_Feather_6 4401
#define kActor_Feather_2 4402
#define kActor_Feather_5 4403
#define kActor_Feather_4 4404

#define kActor_Talisman_BreathOfLife 4380
#define kActor_Talisman_EyeOfTruth 4381
#define kActor_Talisman_LeapOfFaith 4382
#define kActor_Talisman_Whispers 4383
#define kActor_Talisman_HeartOfFire 4384

#define kActor_PrimagenKey_1 4360
#define kActor_PrimagenKey_2 4361
#define kActor_PrimagenKey_3 4362
#define kActor_PrimagenKey_4 4363
#define kActor_PrimagenKey_5 4364
#define kActor_PrimagenKey_6 4365

// ---------
// UI
#define kActor_UI_Element 300000
#define RANDO_UI_TEXTURE_CURSOR 1
#define RANDO_UI_TEXTURE_BACKGROUND 2
#define RANDO_UI_TEXTURE_INCOMPLETE 3
#define RANDO_UI_TEXTURE_COMPLETE 4
#define RANDO_UI_TEXTURE_TEXT_START 5 // 14 is the last
#define RANDO_UI_TEXTURE_TEXT_GREEN_START 15 // 24 is the last
#define RANDO_UI_TEXTURE_TEXT_LEFT 25
#define RANDO_UI_TEXTURE_WARP_HUB 26
#define RANDO_UI_TEXTURE_WARP_BOSS 27
#define RANDO_UI_TEXTURE_TOGGLE_IMPORTANT_PICKUPS 28
#define RANDO_UI_TEXTURE_TOGGLE_IMPORTANT_ENEMIES 29
#define RANDO_UI_TEXTURE_SOULS_BACKGROUND 30

// ---------
// Missing enemies
#define kActor_AI_Compy 5000 // Not the real id because they share it with leapers (1000)

#define kActor_AI_LordOfTheDead 803
#define kActor_AI_SisterOfDespair 804

#define kActor_AI_WarClub 600

#define kActor_AI_CaveSpider 503
#define kActor_AI_Nala 507
#define kActor_AI_Fireborn 203

#define kActor_AI_Soldier 710

#define kActor_AI_Trooper 900
#define kActor_AI_BioBot 901
#define kActor_AI_EliteGuard 902

#define kActor_AI_FleshSentinel 400
#define kActor_AI_DeathGuard 401
#define kActor_AI_LordOfTheFlesh 402

// ---------
// Enemy souls level id
#define kLevel_NonSpecific 0

// ---------
// Enemy souls (actor id + RANDO_INVENTORY_ITEM_OFFSET)
#define kActor_InventoryItem_RaptoidSoul 400200
#define kActor_InventoryItem_EndtrailSoul 400201
#define kActor_InventoryItem_CompySoul 405000
#define kActor_InventoryItem_RaptorSoul 400300

#define kActor_InventoryItem_LeaperSoul 401000
#define kActor_InventoryItem_SpiderHatchlingSoul 400502
#define kActor_InventoryItem_DeadmanSoul 400800
#define kActor_InventoryItem_LordOfTheDeadSoul 400803
#define kActor_InventoryItem_SisterOfDespairSoul 400804

#define kActor_InventoryItem_WarClubSoul 400600
#define kActor_InventoryItem_GunnerSoul 400602
#define kActor_InventoryItem_JuggernautSoul 400603
#define kActor_InventoryItem_CaveWormSoul 400505
#define kActor_InventoryItem_WaspSoul 400604

#define kActor_InventoryItem_BlindSentinelSoul 400500
#define kActor_InventoryItem_GuardianSoul 400501
#define kActor_InventoryItem_NalaSoul 400507
#define kActor_InventoryItem_CaveSpiderSoul 400503
#define kActor_InventoryItem_FirebornSoul 400203

#define kActor_InventoryItem_DroneSoul 400709
#define kActor_InventoryItem_WorkerSoul 400708
#define kActor_InventoryItem_MiteSoul 400707
#define kActor_InventoryItem_SoldierSoul 400710

#define kActor_InventoryItem_BioBotSoul 400901
#define kActor_InventoryItem_TrooperSoul 400900
#define kActor_InventoryItem_EliteGuardSoul 400902

#define kActor_InventoryItem_FleshSentinelSoul 400400
#define kActor_InventoryItem_DeathGuardSoul 400401
#define kActor_InventoryItem_LordOfTheFleshSoul 400402

// ---------
// Map intros without constants
#define kLevel_Intro_RiverOfSouls 34
#define kLevel_Intro_DeathMarshes 12
#define kLevel_Intro_Blind 18
#define kLevel_Intro_Hive 31
#define kLevel_Intro_Lightship 138

// ---------
// Warp IDs
#define Warp_Id_HubCheckpoint 10099
#define Warp_Id_RiverOfSoulsStart 12000
#define Warp_Id_DeathMarshesStart 13000
#define Warp_Id_BlindStart 14000
#define Warp_Id_HiveStart 15000
#define Warp_Id_LightshipStart 16000

// ---------
// Warp Indexes
#define WarpIndex_Level1_3To2b 1302
#define WarpIndex_Level1_4To2b 1115
#define WarpIndex_Level1_CheckpointTo3 487
#define WarpIndex_Level1_2bTo3 605
#define WarpIndex_Level1_OTo9 710
#define WarpIndex_Level2_6aTo6b 1395
#define WarpIndex_Level2_GY1To6b 3381
#define WarpIndex_Level2_GY1To6c 3814
#define WarpIndex_Level2_7To6c 358
#define WarpIndex_Level4_8And6aTo6b 4
#define WarpIndex_Level5_10To9 718
#define WarpIndex_Level5_E3To9 1323
#define WarpIndex_Level5_9BottomTo9Top 585
#define WarpIndex_Level5_9TopTo9Bottom 265