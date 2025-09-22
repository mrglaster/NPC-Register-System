#include <amxmodx>
#include <amxmisc>
#include <cstrike>
#include <engine>
#include <fakemeta>
#include <fakemeta_util>
#include <hamsandwich>
#include <xs> 
#include <dhudmessage>
#tryinclude "nrs_main.cfg"


#define PLUGIN 							"NPC REGISTER SYSTEM : Public Edition"
#define	TITLE							"[NRS]"
#define VERSION 						"3.2"
#define AUTHOR 							"Good_Hash"
//#define L4D							1

#if defined L4D
#include <biohazard>
#endif

#define MAX_NPC  1024
#define MAX_CLASSES 10
#define MAX_DATA 28

#include <nrs_const>

#define GetPlayerHullSize(%1)  ( ( pev ( %1, pev_flags ) & FL_DUCKING ) ? HULL_HEAD : HULL_HUMAN )
    
// some engine ways to do..
enum
{
	THINK_DEATH = 1,
	THINK_REMOVE,
	THINK_DESTROY = 3
}


enum
{
	TASK_INIT = 1044,
	TASK_WAKEUP
}

new const bullet_gib[][] = {
	"npc_shared_sounds/bullet_gib_01.wav",
	"npc_shared_sounds/bullet_gib_02.wav",
	"npc_shared_sounds/bullet_gib_03.wav",
	"npc_shared_sounds/bullet_gib_04.wav",
	"npc_shared_sounds/bullet_gib_05.wav",
	"npc_shared_sounds/bullet_gib_06.wav"
}



new bool:g_roundstarted, bool:g_roundended, bool:g_gamestarted, g_maxplayers, g_hamnpc, g_fwd_death, g_fwd_casting_range, g_fwd_casting_outrange, g_fwd_npc_kills, g_fwd_npc_damage, g_fwd_initiation, g_fwd_gamestart, g_fwd_roundend, g_fwd_result, 
	g_sprite, cache_blood, cache_bloodspray, 
	Float:g_fRemovecheck_timer, g_class_name[MAX_CLASSES+1][MAX_NPC], g_classcount, g_class_desc[MAX_CLASSES+1][MAX_NPC], g_class_pmodel[MAX_CLASSES+1][164], 
	bool:g_npc_inattack[MAX_NPC], bool:g_valid_npc[MAX_NPC], Float:g_class_data[MAX_CLASSES+1][MAX_DATA], bool:g_summoned_npc[MAX_NPC]
    
new g_Created_Npc = 0, g_To_Remove[MAX_NPC][2], g_Remover_Eng = 0, bool:g_disabled_Ent_Forwards, HamHook:g_entTrace, HamHook:g_entTakeDamage, HamHook:g_entThink, HamHook:g_entTouch,
	Float:g_fGetWay[MAX_NPC][3], g_Entity_HIT_PLACE[MAX_NPC][33], g_madness[MAX_NPC], g_class_id[MAX_NPC], Float:g_ent_events[MAX_NPC], g_think[MAX_NPC], npc_victim[MAX_NPC],
	Float:g_Ent_Last_Origin[MAX_NPC][3], Float:g_Ent_Jumped[MAX_NPC], Float:g_last_attack_reloadtime[MAX_NPC],  Float:g_Ent_Jump[MAX_NPC], Float:g_last_jump_anim[MAX_NPC],
	g_drag_i[MAX_NPC], g_hooked[MAX_NPC], bool:g_unable2move[MAX_NPC], bool:g_mage[MAX_NPC], bool:g_boss[MAX_NPC]
    
new Float:g_last_enemy_seek[MAX_NPC], Float:g_last_attack_time[MAX_NPC], Float:g_last_freewalk[MAX_NPC], Float:npc_hudinfo_delay[33]
new g_SyncHUD[2]


// Spawn-system
new const SPAWNS_FILE[] = "%s/nrs_configs/npc_%s.cfg"
const MAX_SPAWNS = 128
new Float:g_spawns[MAX_SPAWNS][3], g_total_spawns, Float:g_spawns_boss[MAX_SPAWNS][3], g_total_spawns_boss

public plugin_init()
{
	register_plugin(PLUGIN, VERSION, AUTHOR)
	register_dictionary("nrs_main.txt")
	
	g_disabled_Ent_Forwards = true;
	g_SyncHUD[0] = CreateHudSyncObj( 1 );
	g_SyncHUD[1] = CreateHudSyncObj( 2 );
	
	new file[64]
	get_configsdir(file, 63)
	format(file, 63, "%s/bh_cvars.cfg", file)
	
	if(file_exists(file)) 
		server_cmd("exec %s", file)
		
	
	register_clcmd("say /npc", "NRS_Admin_Menu")
	
	register_forward(FM_TraceLine,			"traceline"		, 1						);
	register_event("DeathMsg",			"hook_death"		,"a"						);
	register_logevent("logevent_round_start", 2, "1=Round_Start")
	register_logevent("logevent_round_end", 2, "1=Round_End")
	
	g_fwd_initiation = CreateMultiForward("event_npc_init", ET_IGNORE, FP_CELL)
	g_fwd_npc_kills = CreateMultiForward("event_npc_kills", ET_IGNORE, FP_CELL, FP_CELL)
	g_fwd_death = CreateMultiForward("event_npc_death", ET_IGNORE, FP_CELL, FP_CELL)
	g_fwd_casting_range = CreateMultiForward("event_npc_casting_range", ET_IGNORE, FP_CELL, FP_CELL, FP_FLOAT)
	g_fwd_casting_outrange = CreateMultiForward("event_npc_casting_outrange", ET_IGNORE, FP_CELL)
	g_fwd_npc_damage = CreateMultiForward("event_npc_damage", ET_IGNORE, FP_CELL, FP_CELL, FP_FLOAT)
	g_fwd_gamestart = CreateMultiForward("event_gamestarted", ET_IGNORE)
	g_fwd_roundend = CreateMultiForward("event_round_ended", ET_IGNORE)
}


public plugin_natives()
{
	register_library("npc_register_system")
	//register_native("l4d_class_tank_set", "native_infection_tank", 1)
	//register_native("l4d_class_tank_get", "native_is_infection_tank", 1)
	
	register_native("register_npc", "native_register_npc", 1)
	register_native("create_npc", "native_create_npc", 1);
	register_native("get_npc_id", "native_get_npc_id", 1)
	register_native("get_npc_classname_id", "native_get_npc_classname_id", 1)
	register_native("set_npc_model", "native_set_npc_model", 1)
	register_native("set_npc_data", "native_set_npc_data", 1)
	register_native("get_npc_data", "native_get_npc_data", 1)
	register_native("get_npc_classum", "native_get_npc_classum", 1)
	register_native("npc_game_started", "native_game_started", 1)
	register_native("set_npc_think", "native_set_npc_think", 1)
	register_native("set_npc_events", "native_set_npc_events", 1)
	register_native("get_npc_events", "native_get_npc_events", 1)
	register_native("set_npc_mage", "native_set_npc_mage", 1)
	register_native("set_npc_boss", "native_set_npc_boss", 1)
	register_native("npc_do_damage", "native_npc_do_damage", 1)
	
	// Left 4 Dead natives..
	//register_native("l4d_npc_call", "native_npc_call", 1)
	register_native("npc_timecall", "native_npc_timecall", 1)
	// Left 4 Dead natives..
}


public plugin_precache()
{
	load_spawn_points();
	
	new i
	for(i = 0; i < g_classcount; i++)
	{
		engfunc(EngFunc_PrecacheModel, g_class_pmodel[i])
	}
	for(i = 0; i < sizeof(bullet_gib); i++)
		engfunc(EngFunc_PrecacheSound, bullet_gib[i])	
		
	cache_blood = engfunc(EngFunc_PrecacheModel, "sprites/blood.spr")
	cache_bloodspray = engfunc(EngFunc_PrecacheModel, "sprites/bloodspray.spr")
	g_sprite = engfunc(EngFunc_PrecacheModel, "sprites/zbeam4.spr");
}



load_spawn_points()
{
	// Check for spawns points of the current map
	new cfgdir[32], mapname[32], filepath[100], linedata[64]
	get_configsdir(cfgdir, charsmax(cfgdir))
	get_mapname(mapname, charsmax(mapname))
	formatex(filepath, charsmax(filepath), SPAWNS_FILE, cfgdir, mapname)
	
	// Load spawns points
	if (file_exists(filepath))
	{
		new file = fopen(filepath,"rt"), row[4][6], boss
		
		while (file && !feof(file))
		{
			fgets(file, linedata, charsmax(linedata))
			
			// invalid spawn
			if(!linedata[0] || str_count(linedata,' ') < 2) continue;
			
			// get spawn point data
			parse(linedata,row[0],5,row[1],5,row[2],5,row[3],5)
			
			// origin
			boss = str_to_num(row[0])
			if (boss && g_total_spawns_boss<MAX_SPAWNS)
			{
				g_spawns_boss[g_total_spawns_boss][0] = floatstr(row[1])
				g_spawns_boss[g_total_spawns_boss][1] = floatstr(row[2])
				g_spawns_boss[g_total_spawns_boss][2] = floatstr(row[3])
				g_total_spawns_boss++
			}
			else if (g_total_spawns<MAX_SPAWNS)
			{
				g_spawns[g_total_spawns][0] = floatstr(row[1])
				g_spawns[g_total_spawns][1] = floatstr(row[2])
				g_spawns[g_total_spawns][2] = floatstr(row[3])
				g_total_spawns++
			}
		}
		if (file) fclose(file)
	}
}
stock str_count(const str[], searchchar)
{
	new count, i, len = strlen(str)
	
	for (i = 0; i <= len; i++)
	{
		if(str[i] == searchchar)
			count++
	}
	
	return count;
}



public hook_death()
{
	new killer = read_data(1);
	new victim = read_data(2);
	
	if(!pev_valid(killer) || !pev_valid(victim) )
		return;
	
	if ( is_user_connected ( victim ) )
	{
		new i;
		for ( i = 1; i < MAX_NPC; ++i )
			if ( pev_valid(i) )
				if ( pev(i, pev_owner) == victim )
					fake_take_damage(i, i, 666666.0)
	}
}




public L4D_create_npc_spawnpoint(Float:vf_OriginalOrigin[3], ent)
{
	new Float:vf_NewOrigin[ 3 ];
	static i_Attempts, i_Distance;
	i_Distance = 632;
	
	while ( i_Distance < 1000 )
	{
		i_Attempts = 128;
		
		while ( i_Attempts-- )
		{
			vf_NewOrigin[ 0 ] = random_float ( vf_OriginalOrigin[ 0 ] - i_Distance, vf_OriginalOrigin[ 0 ] + i_Distance );
			vf_NewOrigin[ 1 ] = random_float ( vf_OriginalOrigin[ 1 ] - i_Distance, vf_OriginalOrigin[ 1 ] + i_Distance );
			vf_NewOrigin[ 2 ] = random_float ( vf_OriginalOrigin[ 2 ] - i_Distance, vf_OriginalOrigin[ 2 ] + i_Distance );
			
			engfunc ( EngFunc_TraceHull, vf_NewOrigin, vf_NewOrigin, DONT_IGNORE_MONSTERS, GetPlayerHullSize ( ent ), ent, 0 );
			
			// --| Free space found.
			if ( get_tr2 ( 0, TR_InOpen ) && !get_tr2 ( 0, TR_AllSolid ) && !get_tr2 ( 0, TR_StartSolid ) )
			{
				// --| Set the new origin .
				entity_set_origin(ent, vf_NewOrigin)//engfunc ( EngFunc_SetOrigin, ent, vf_NewOrigin );
				return 1;
			}
		}
		
		i_Distance += 32;
	}
	
	// --| Could not be found.
	return 0;
}

stock Float:NRS_point_create(ent, Float:vf_OriginalOrigin[3])
{
	new Float:vf_NewOrigin[ 3 ];
	static i_Attempts, i_Distance;
	i_Distance = 250;
	
	while ( i_Distance < 2000 )
	{
		i_Attempts = 128;
		
		while ( i_Attempts-- )
		{
			vf_NewOrigin[ 0 ] = random_float ( vf_OriginalOrigin[ 0 ] - i_Distance, vf_OriginalOrigin[ 0 ] + i_Distance );
			vf_NewOrigin[ 1 ] = random_float ( vf_OriginalOrigin[ 1 ] - i_Distance, vf_OriginalOrigin[ 1 ] + i_Distance );
			vf_NewOrigin[ 2 ] = random_float ( vf_OriginalOrigin[ 2 ] - i_Distance, vf_OriginalOrigin[ 2 ] + i_Distance );
			
			engfunc ( EngFunc_TraceHull, vf_NewOrigin, vf_NewOrigin, DONT_IGNORE_MONSTERS, GetPlayerHullSize ( ent ), ent, 0 );
			
			// --| Free space found.
			if ( get_tr2 ( 0, TR_InOpen ) && !get_tr2 ( 0, TR_AllSolid ) && !get_tr2 ( 0, TR_StartSolid ) )
			{
				// --| Set the new origin .
				return vf_NewOrigin;
			}
		}
		
		i_Distance += 32;
	}
	
	// --| Could not be found.
	return vf_OriginalOrigin;
}

public NRS_create_npc(Float:myOrigin[3],class_id)
{
	if ( g_roundended )
		return -1;
	
	g_Created_Npc += 1;
	
	if ( g_Created_Npc >= MAX_NPC )
		return -1;
	
	new ent = create_entity("info_target")
	if ( ent > MAX_NPC )
	{
		if ( !pev_valid ( ent ) )
			return -1;
		else
		{
			remove_entity(ent);
			return -1;
		}
	}
	
	dllfunc(DLLFunc_Spawn, ent)

	entity_set_string(ent, EV_SZ_classname, g_class_name[class_id])
	
	set_pev(ent, pev_health, g_class_data[class_id][DATA_HEALTH])
	
	entity_set_model(ent, g_class_pmodel[class_id])
	entity_set_int(ent, EV_INT_modelindex, floatround(g_class_data[class_id][DATA_MODEL_INDEX]))	
	
	entity_set_int(ent, EV_INT_solid, SOLID_BBOX)
	entity_set_int(ent, EV_INT_movetype, MOVETYPE_PUSHSTEP)
	
	entity_set_float(ent, EV_FL_animtime, get_gametime())
	entity_set_float(ent, EV_FL_framerate,1.0)
	entity_set_float(ent, EV_FL_gravity, g_class_data[class_id][DATA_GRAVITY])
	entity_set_float(ent, EV_FL_takedamage, 1.0)
	entity_set_float(ent, EV_FL_nextthink, halflife_time() + 0.1)
	
	new Float:maxs[3] = {16.0,16.0,36.0}
	new Float:mins[3] = {-16.0,-16.0,-36.0}
	entity_set_size(ent, mins, maxs)
	
	entity_set_byte(ent, EV_BYTE_controller1, 125)
	entity_set_byte(ent, EV_BYTE_controller2, 125)
	entity_set_byte(ent, EV_BYTE_controller3, 125)
	entity_set_byte(ent, EV_BYTE_controller4, 125)	
	set_pev(ent, pev_owner, 0)
	
	g_madness[ent] = 0
	g_think[ent] = 0
	g_mage[ent] = false
	g_boss[ent] = false
	npc_victim[ent] = 0
	g_class_id[ent] = class_id
	g_valid_npc[ent] = true;
	
	if ( g_total_spawns < 1 )
	{
		if ( !L4D_create_npc_spawnpoint(myOrigin, ent) )
		{
			remove_entity(ent);
			return -1;
		}
	}
	else
	{
		if (!collect_spawn(ent))
		{
			remove_entity(ent);
			return -1;
		}
	}
	
	drop_to_floor(ent)
	
	if (!g_hamnpc)
	{
		g_entTakeDamage = RegisterHamFromEntity(Ham_TakeDamage, ent, "fw_TakeDamage")
		g_entThink = RegisterHamFromEntity(Ham_Think, ent, "fw_think")
		g_entTouch = RegisterHamFromEntity(Ham_Touch, ent, "fw_touch")
		g_entTrace = RegisterHamFromEntity(Ham_TraceAttack, ent, "fw_tTraceAttack")
		g_hamnpc = 1
	}
	else
	{
		if ( g_disabled_Ent_Forwards )
		{
			EnableHamForward( g_entTakeDamage ) 
			EnableHamForward( g_entThink ) 
			EnableHamForward( g_entTouch ) 
			EnableHamForward( g_entTrace ) 
			g_disabled_Ent_Forwards = false;
		}
	}
	
	g_ent_events[ent] = g_class_data[g_class_id[ent]][DATA_EVENT];
	ExecuteForward(g_fwd_initiation, g_fwd_result, ent)
	
	return ent;
}


new Float:npc_size_width = 16.0,
Float:npc_size_height = 75.0
stock collect_spawn(ent)
{
	new Float:origin[3];
	for (new i=1; i<=g_total_spawns*3; i++)
	{
		if ( g_boss[ent] )
			origin = g_spawns_boss[random(g_total_spawns_boss)]
		else
			origin = g_spawns[random(g_total_spawns)]
		if (check_spawn(origin)) 
		{
			entity_set_origin(ent, origin)//engfunc ( EngFunc_SetOrigin, ent, vf_NewOrigin );
		}
		return 1;
	}
	
	return 0;
}
stock check_spawn(Float:origin[3])
{
	new Float:originE[3], Float:origin1[3], Float:origin2[3]
	new ent = -1
	new i;
	for( i = 0; i < g_classcount; ++i )
	{
		while ((ent = engfunc(EngFunc_FindEntityByString, ent, "classname", g_class_name[i])) != 0)
		{	
			pev(ent, pev_origin, originE)
			
			// xoy
			origin1 = origin
			origin2 = originE
			origin1[2] = origin2[2] = 0.0
			if (vector_distance(origin1, origin2)<=2*npc_size_width)
			{
				// oz
				origin1 = origin
				origin2 = originE
				origin1[0] = origin2[0] = origin1[1] = origin2[1] = 0.0
				if (vector_distance(origin1, origin2)<=npc_size_height) return 0;
			}
		}
	}
	return 1;
}



public fw_tTraceAttack(iEnt, attacker, Float: damage, Float: direction[3], trace, damageBits) 
{ 
	if(!is_valid_ent(iEnt)) 
		return; 
	
	if ( !g_valid_npc[iEnt] )
		return
	
	//Get the end of the trace 
	new Float: end[3]// , i_end[3];
	get_tr2(trace, TR_vecEndPos, end); 
	
	//This message will draw blood sprites at the end of the trace 
	//FVecIVec ( end, i_end )
	create_blood(end)
	
	
	// Get victim's velocity
	static Float:velocity[3]
	pev(iEnt, pev_velocity, velocity)
	
	// Use weapon power on knockback calculation
	xs_vec_mul_scalar(direction, damage, direction)
	xs_vec_mul_scalar(direction, g_class_data[g_class_id[iEnt]][DATA_KNOCKBACK], direction)
	xs_vec_add(velocity, direction, direction)
	
	// Set the knockback'd victim's velocity
	set_pev(iEnt, pev_velocity, direction)
	
	//This message will draw sparks instead. This works well if our NPC is a hologram instead of just flesh 
	// message_begin(MSG_BROADCAST,SVC_TEMPENTITY) 
	// write_byte(TE_SPARKS) 
	// engfunc(EngFunc_WriteCoord, end[0]) 
	// engfunc(EngFunc_WriteCoord, end[1]) 
	// engfunc(EngFunc_WriteCoord, end[2]) 
	// message_end() 
} 


stock create_blood(const Float:origin[3])
{
	message_begin(MSG_BROADCAST,SVC_TEMPENTITY) 
	write_byte(TE_BLOODSPRITE) 
	engfunc(EngFunc_WriteCoord, origin[0]) 
	engfunc(EngFunc_WriteCoord, origin[1]) 
	engfunc(EngFunc_WriteCoord, origin[2]) 
	write_short(cache_bloodspray) 
	write_short(cache_blood) 
	write_byte(247) // color index 
	write_byte(20) // size 
	message_end() 
}


public traceline(Float:v1[3], Float:v2[3], noMonsters, pentToSkip)
{
	new entity1 = pentToSkip;
	new entity2 = get_tr(TR_pHit); // victim
	
	if(!is_valid_ent(entity2)) 
		return;
	
	if(is_user_alive(entity1))
	{
		new hitbox = get_tr(TR_iHitgroup)
		g_Entity_HIT_PLACE[entity2][entity1] = hitbox;	
		if ( hitbox == 8 )
			set_tr( TR_iHitgroup, random_num(1,5) );
		
		//static phit, hitgroup, Float:dist
		//dist = get_user_aiming(entity1, phit, hitgroup)
		
		//if ( g_flashlight[entity1] )
		//	flash_player(entity1, phit, dist)
		
		//#if defined DEBUG
		if( g_summoned_npc[entity2] && npc_hudinfo_delay[entity1] < get_gametime() )
		{
			if ( get_user_team(entity1) != get_user_team(pev(entity2, pev_owner)))
				set_hudmessage(255, 0, 0, 0.56, 0.69, 0, 0.5+0.1, 0.5, 0.3, 1.0, -1)
			else
				set_hudmessage(0, 255, 0, 0.56, 0.69, 0, 0.5+0.1, 0.5, 0.3, 1.0, -1)
			ShowSyncHudMsg(entity1, g_SyncHUD[0], "%L", LANG_PLAYER, "NRS_NPC_INFO_SUMMONED", pev(entity2, pev_health));
			npc_hudinfo_delay[entity1] = get_gametime()+0.5;
		}
		else if ( g_boss[entity2] && npc_hudinfo_delay[entity1] < get_gametime())
		{
			set_hudmessage(0, 0, 255, 0.56, 0.69, 0, 0.5+0.1, 0.5, 0.3, 1.0, -1)
			ShowSyncHudMsg(entity1, g_SyncHUD[0], "%L", LANG_PLAYER, "NRS_NPC_INFO_SUMMONED", pev(entity2, pev_health));
			npc_hudinfo_delay[entity1] = get_gametime()+0.5;
		}
		//#endif
	}
	
	return;
}


public fw_TakeDamage(victim, inflictor, attacker, Float:damage, damage_type)
{	
	if (victim == attacker)
		return HAM_IGNORED
	
	if (!pev_valid(victim) )
		return HAM_IGNORED
		
	if ( !pev_valid(attacker) )
		return HAM_IGNORED
	
	if (is_user_connected(victim) && is_user_connected(attacker))
		return HAM_SUPERCEDE
	
	if ( !is_user_alive(attacker) )
		return HAM_IGNORED;
	
	if( g_summoned_npc[victim] )
		if ( get_user_team(attacker) == get_user_team(pev(victim, pev_owner)) )
			return HAM_SUPERCEDE
		
		
	#if defined L4D
		if ( is_user_connected(attacker) && is_user_zombie(attacker) ) return HAM_SUPERCEDE
	#endif
	
	if (g_think[victim] == THINK_DEATH ) return HAM_SUPERCEDE
		
	// get attacker aim
	new aimOrigin[3], Float:origin[3];
	get_user_origin(attacker, aimOrigin, 3)
	pev(victim, pev_origin, origin);
	new hitpart = g_Entity_HIT_PLACE[victim][attacker];
	if ( hitpart == HIT_HEAD )
	{
		new iOrigin[3];
		FVecIVec ( origin, iOrigin );
		NPC_HEADSHOT_BLOOD(iOrigin);
	}
		
	// fix hit body damage
	if (damage_type & DMG_BULLET)
	{
		emit_sound(victim, CHAN_AUTO, bullet_gib[random_num(0, charsmax(bullet_gib))], 0.8, ATTN_NORM, 0, PITCH_NORM)
	}
		
	damage = float(get_damage_body(hitpart, damage))
		
	// set new damage
	SetHamParamFloat(4, damage)
	ExecuteForward(g_fwd_npc_damage, g_fwd_result, victim, attacker, damage)
		
	#if defined DEBUG 
	ChatColor(attacker, "*fw_Damage :%i, last_hit_place = %i", floatround(damage) ,hitpart);
	#endif 
		
	// NPC die
	if (0.0 < pev(victim, pev_health) <= damage)
	{
		cs_set_user_money(attacker, cs_get_user_money(attacker)+300);
		if (damage_type & DMG_BULLET) 
		{
			new i_ammo, i_clip
			new idgun = get_user_weapon(attacker, i_clip, i_ammo)
			new x_ammo = AMMO_TO_GIVE;
			if ( pev_valid(idgun) && idgun != 29)
			{
				cs_set_user_bpammo(attacker, idgun, i_ammo+x_ammo)
			}
		}	
		NRS_killed_Npc(victim, floatround(damage), hitpart)
		
		ExecuteForward(g_fwd_death, g_fwd_result, victim, attacker)
		
		return HAM_SUPERCEDE
	}
	else
	{
		g_last_enemy_seek[victim] = 0.0;
		new parm[3];
		parm[0] = victim;
		parm[1] = attacker;
		//NPC_return_target(parm);
	}
	
	return HAM_IGNORED
}


NRS_killed_Npc(ent, damage, hitpart)
{
	set_pev(ent, pev_health, 0.0)
	
	static Float:reset[3]
	entity_set_size(ent, reset, reset)
	entity_set_vector(ent, EV_VEC_velocity, reset)
			
	NRS_PlayDeath(ent, damage, hitpart );
	g_Created_Npc -= 1;
			
	g_think[ent] = THINK_DEATH
}


NRS_PlayDeath(ent,damage, hitpart )
{
	new class_id = g_class_id[ent];
	
	if ( hitpart == HIT_HEAD )
		NRS_set_animation( ent, floatround(g_class_data[class_id][DATA_ANI_DEATH_HEADSHOT]) )
	else
	if ( damage > 100 )
	{
		if ( hitpart == HIT_HEAD )
			NRS_set_animation( ent, floatround(g_class_data[class_id][DATA_ANI_DEATH_HEADSHOT]) )
		else
			NRS_set_animation( ent, floatround(g_class_data[class_id][DATA_ANI_DEATH_NORMAL_BACK]) )
	}
	else
	{
		if ( hitpart == HIT_HEAD )
			NRS_set_animation( ent, floatround(g_class_data[class_id][DATA_ANI_DEATH_HEADSHOT]) )
		else
		{
			new My_anim = random_num(1,3)
			switch ( My_anim)
			{
				case 1 : NRS_set_animation( ent, floatround(g_class_data[class_id][DATA_ANI_DEATH_NORMAL_SIMPLE]) );
				case 2 : NRS_set_animation( ent, floatround(g_class_data[class_id][DATA_ANI_DEATH_NORMAL_SPECIAL]) );
				case 3 : NRS_set_animation( ent, floatround(g_class_data[class_id][DATA_ANI_DEATH_NORMAL_FORWARD]) );
			}
		}
	}
}


stock get_damage_body(body, Float:damage)
{
	switch (body)
	{
		case HIT_HEAD: damage *= 4.0
			case HIT_STOMACH: damage *= 1.25
			case HIT_LEFTLEG: damage *= 0.75
			case HIT_RIGHTLEG: damage *= 0.75
			case HIT_LEFTARM: damage *= 0.75
			case HIT_RIGHTARM: damage *= 0.75
			default: damage *= 1.0
	}
	
	return floatround(damage);
}


public NPC_HEADSHOT_BLOOD ( iOrigin[3] )
{
	message_begin( MSG_PVS, SVC_TEMPENTITY, iOrigin );
	write_byte( TE_BLOODSTREAM );
	write_coord( iOrigin[ 0 ] );
	write_coord( iOrigin[ 1 ] );
	write_coord( iOrigin[ 2 ] + 30 );
	write_coord( random_num( -20, 20 ) );
	write_coord( random_num( -20, 20 ) );
	write_coord( random_num( 50, 300 ) );
	write_byte( 70 );
	write_byte( random_num( 100, 200 ) );
	message_end();
	
	message_begin( MSG_PVS, SVC_TEMPENTITY, iOrigin );
	write_byte( TE_BLOODSTREAM );
	write_coord( iOrigin[ 0 ] );
	write_coord( iOrigin[ 1 ] );
	write_coord( iOrigin[ 2 ] + 10 );
	write_coord( random_num( -360, 360 ) );
	write_coord( random_num( -360, 360 ) );
	write_coord( -10 );
	write_byte( 70 );
	write_byte( random_num( 50, 100 ) );
	message_end();
}



public fw_think(ent)
{
	if ( !pev_valid(ent) )
	{
		remove_entity(ent);
		return HAM_IGNORED;
	}
	
	if ( !g_valid_npc[ent] )
		return HAM_IGNORED;
		
	if(g_think[ent] == THINK_DEATH )
	{
		g_think[ent] = THINK_REMOVE
		entity_set_float(ent, EV_FL_nextthink, halflife_time() + 10.0)
		return HAM_IGNORED
	}
	if (g_think[ent] == THINK_REMOVE)
	{
		NRS_Npc_Remove(ent)
		return HAM_IGNORED
	}
	
	if ( get_gametime() >= g_fRemovecheck_timer )
	{
		new i;
		for ( i = 0; i < g_Remover_Eng; ++i )
		{
			if ( g_To_Remove[g_Remover_Eng][0] == ent )
				if ( time() >= g_To_Remove[g_Remover_Eng][1])
				{
					g_To_Remove[g_Remover_Eng][0] = -1;
					g_To_Remove[g_Remover_Eng][1] = 0;
					//NRS_killed_Npc(ent, pev(ent, pev_health), HIT_GENERIC)
					fake_take_damage(ent, ent, 666666.0)
					g_Remover_Eng--;
				}
		}
		g_fRemovecheck_timer = get_gametime() + 1.5;
	}
	
	new class_id = g_class_id[ent];
	
	if ( g_last_attack_time[ent] < get_gametime() ) 
		if ( g_npc_inattack[ent] )
			g_npc_inattack[ent] = false;
	
	switch( g_ent_events[ent] )
	{
		case EVENT_SLEEP:
		{
			NRS_set_animation(ent, floatround(g_class_data[class_id][DATA_ANI_IDLE]) );
		}
		case EVENT_ZOMBIE_VOID:
		{
			//NRS_FreeWalk(ent)
		}
		case EVENT_WAKEUP:
		{
			NRS_WakeUp(ent)
		}
		case EVENT_AGRESSION:
		{
			NRS_Agression_Loop(ent)
		}
		case EVENT_SUPPORT:
		{
			NRS_FollowCreator(ent)
		}
		default:
		{
			if ( g_mage[ent] )
				NRS_set_animation(ent, floatround(g_class_data[class_id][DATA_ANI_CASTING]) );
			else
				NRS_set_animation(ent, floatround(g_class_data[class_id][DATA_ANI_IDLE]) );
		}
	}
	/*new THIS_ZM = LA2A_GetClass(ent);
	
	switch ( THIS_ZM )
	{
		case ZOMBIE_WITCH:
		{
			if(g_madness[ent] == 2)
			{
				set_anim( ent, ANI_NPC_MADNESS) // 1
			} 
			else if(g_madness[ent] == 1) 
			{	
				static victim
				victim = FindVictim(ent)
				
				static Float:Origin[3], Float:VicOrigin[3], Float:distance
				
				pev(ent, pev_origin, Origin)
				pev(victim, pev_origin, VicOrigin)
				
				distance = get_distance_f(Origin, VicOrigin)		
				
				if(is_user_alive(victim) && g_EnemyArray[ent][victim])
				{
					if(distance <= 60.0)
					{
						new Float:Ent_Origin[3], Float:Vic_Origin[3]
						
						pev(ent, pev_origin, Ent_Origin)
						pev(victim, pev_origin, Vic_Origin)			
						
						npc_turntotarget(ent, Ent_Origin, victim, Vic_Origin, THIS_ZM)
						witch_attack(ent, victim)
						
					} 
					else 
					{
						new Float:Ent_Origin[3], Float:Vic_Origin[3]
						
						pev(ent, pev_origin, Ent_Origin)
						pev(victim, pev_origin, Vic_Origin)
						
						npc_turntotarget(ent, Ent_Origin, victim, Vic_Origin, THIS_ZM)
						
						entity_set_float(ent, EV_FL_nextthink, get_gametime() + 0.05)
					}
					
					g_last_enemy_seek[ent] =get_gametime()+10.5;
				} 
				else
				{	
					if ( g_EnemyCounter[ent] < 1 )
					{
						if ( g_last_enemy_seek[ent] < get_gametime() )
						{			
							g_madness[ent] = 0
							set_task(5.0, "witch_do_cry", ent+TASK_CRY, _, _, "b")
							remove_task(ent+TASK_ATTACKING)
						}
						else
						{
							set_anim( ent, ANI_NPC_MADNESS) // 1
						}
					}
					
					
				}
			} 
			else if(!g_madness[ent]) 
			{
				set_anim(ent, ANI_NPC_DEFAULT) // 0
			
				for( new i = 1; i <= 33; i++ )
				{
					if( is_user_alive( i ) )
					{
						new Distance; Distance = get_entity_distance( i, ent )
						if( Distance  >= NPC_ANGRY_DIST && Distance <= NPC_ANGRY_MAXDIST && fm_is_ent_visible( ent, i ) ) 
						{
							if ( g_last_angry_sound[ent] < get_gametime() ) 
							{
								set_dhudmessage ( 204, 102, 204, 0.47, 0.74, 1, DHUD_HOLDTIME+0.1, DHUD_HOLDTIME, 0.3, 1.0, true)
								show_dhudmessage(i, "%L", i, "HUD_CHAT_HUMAN_REACT");
								g_last_angry_sound[ent] =get_gametime()+0.9;
							}
						}
						else
							if( Distance <= NPC_ANGRY_DIST && fm_is_ent_visible( ent, i ) ) 
							{
								if ( g_last_angry_sound[ent] < get_gametime() ) 
								{
									set_dhudmessage ( 204, 102, 204, 0.47, 0.74, 1, DHUD_HOLDTIME+0.1, DHUD_HOLDTIME, 0.3, 1.0, true)
									show_dhudmessage(i, "%L", i, "HUD_CHAT_ANGRY");
									emit_sound(ent, CHAN_STREAM, witch_growl[random_num(0, charsmax(witch_growl))], 1.0, ATTN_NORM, 0, PITCH_HIGH )
									g_last_angry_sound[ent] =get_gametime()+0.9;
								}
							}
					}
				}
			}
		}
		case ZOMBIE_CLASSIC .. ZOMBIE_TANK:
		{
			if(g_madness[ent] == 1) 
			{	
				static victim
				victim = FindVictim(ent)
				
				static Float:Origin[3], Float:VicOrigin[3], Float:distance
				
				pev(ent, pev_origin, Origin)
				pev(victim, pev_origin, VicOrigin)
				
				distance = get_distance_f(Origin, VicOrigin)		
				
				if(is_user_alive(victim))
				{
					if(distance <= 550.0)
					{
						if ( g_last_enemy_seek[ent] < get_gametime() ) 
						{
							switch(THIS_ZM)
							{
								case ZOMBIE_CLASSIC : emit_sound(ent, CHAN_STREAM, classic_growl[random_num(0, charsmax(classic_growl))], 1.0, ATTN_NORM, 0, PITCH_HIGH )
									case ZOMBIE_TANK : emit_sound(ent, CHAN_STREAM, tank_growl[random_num(0, charsmax(tank_growl))], 1.0, ATTN_NORM, 0, PITCH_HIGH )
								}
							g_last_enemy_seek[ent] =get_gametime()+random_float(1.5, 6.0);
						}
					}
					if(distance <= 60.0)
					{
						new Float:Ent_Origin[3], Float:Vic_Origin[3]
						
						pev(ent, pev_origin, Ent_Origin)
						pev(victim, pev_origin, Vic_Origin)			
						
						npc_turntotarget(ent, Ent_Origin, victim, Vic_Origin, THIS_ZM)
						witch_attack(ent, victim)
						
					} 
					else 
					{
						new Float:Ent_Origin[3], Float:Vic_Origin[3]
						
						pev(ent, pev_origin, Ent_Origin)
						pev(victim, pev_origin, Vic_Origin)
						
						npc_turntotarget(ent, Ent_Origin, victim, Vic_Origin, THIS_ZM) 
						
						entity_set_float(ent, EV_FL_nextthink, get_gametime() + 0.05)
					}
				} 
				else
				{	
					LA2A_ways(ent, THIS_ZM)//set_anim(ent, ANI_TANK_NPC_DEFAULT);
				}
			} 
			else if(!g_madness[ent]) 
			{
				LA2A_ways(ent, THIS_ZM)//set_anim(ent, ANI_TANK_NPC_DEFAULT)
			}
		}
	}*/
	
	
	if ( !g_npc_inattack[ent] )
		entity_set_float(ent, EV_FL_nextthink, halflife_time() + 0.1)
	
	return HAM_HANDLED
}


stock is_move_complete(Float:ent_origin[3], Float:point_origin[3])
{
	// check dist
	if (vector_distance(ent_origin, point_origin)<=50.0) return 1
	
	return 0
}


stock NRS_Agression_Loop ( ent )
{
	static victim
	victim = FindVictim(ent)
				
	static Float:Origin[3], Float:VicOrigin[3], Float:distance
				
	pev(ent, pev_origin, Origin)
	pev(victim, pev_origin, VicOrigin)
				
	distance = get_distance_f(Origin, VicOrigin)		
				
	if(is_user_alive(victim))
	{
		if(distance <= 550.0)
		{
			if ( g_last_enemy_seek[ent] < get_gametime() ) 
			{
				// sounds..
				g_last_enemy_seek[ent] =get_gametime()+random_float(1.5, 6.0);
			}
		}
		if(distance <= 60.0)
		{
			//new Float:Ent_Origin[3], Float:Vic_Origin[3]
					
			//pev(ent, pev_origin, Ent_Origin)
			//pev(victim, pev_origin, Vic_Origin)			
						
			witch_attack(ent, victim)
			new Float:ftime = g_class_data[g_class_id[ent]][DATA_ATTACK_WAITTIME];
			entity_set_float(ent, EV_FL_nextthink, get_gametime() + ftime);
			g_last_attack_reloadtime[ent] =get_gametime()+ ftime
						
		} 
		else 
		{
			entity_set_float(ent, EV_FL_nextthink, get_gametime() + 0.05)
		}
		
		npc_move(ent, VicOrigin)
	} 
	else
	{	
		NRS_FollowCreator ( ent )//NRS_FreeWalk(ent)
	}
}


stock NRS_FollowCreator ( ent )
{
	static owner, bool:moving = true;
	owner = pev(ent, pev_owner)
	
	if ( !owner )
	{
		g_ent_events[ent] = EVENT_AGRESSION
		return;
	}
				
	static Float:Origin[3], Float:VicOrigin[3], Float:distance
				
	pev(ent, pev_origin, Origin)
	pev(owner, pev_origin, VicOrigin)
				
	distance = get_distance_f(Origin, VicOrigin)		
				
	if(is_user_alive(owner))
	{
		moving = true;
		
		if(distance <= 550.0)
		{
			if ( g_last_enemy_seek[ent] < get_gametime() ) 
			{
				// sounds..
				g_last_enemy_seek[ent] =get_gametime()+random_float(1.5, 6.0);
			}
		}
		if(distance <= 150.0)
		{
			if ( g_last_enemy_seek[ent] > get_gametime() ) 
				ExecuteForward(g_fwd_casting_range, g_fwd_result, ent, owner, distance)
			moving = false;
		} 
		else 
		{
			if ( g_last_enemy_seek[ent] > get_gametime() ) 
				ExecuteForward(g_fwd_casting_outrange, g_fwd_result, ent)
			entity_set_float(ent, EV_FL_nextthink, get_gametime() + 0.05)
		}
		
		//g_last_enemy_seek[ent] =get_gametime()+random_float(1.5, 6.0);
		
		if ( moving ) 
			npc_move(ent, VicOrigin) 
		else 
			NRS_set_animation( ent, floatround(g_class_data[g_class_id[ent]][DATA_ANI_IDLE]) );
	} 
	else
	{	
		NRS_FreeWalk(ent)
	}
}


public witch_attack(ent, victim)
{
	if ( !fm_is_ent_visible( ent, victim ) || !pev(victim, pev_health))
		return;
	
	#if defined L4D
		if ( is_user_zombie(victim) || is_user_bot(victim)) return;
	#endif
	
	
	new class_id = g_class_id[ent];
	if ( g_last_attack_time[ent] < get_gametime() ) 
	{
		g_npc_inattack[ent] = true;
		NRS_set_animation(ent, floatround(g_class_data[class_id][DATA_ANI_ATTACK]) );
		fake_take_damage(ent, victim, g_class_data[class_id][DATA_ATTACK])
		/*if ( pev(victim, pev_health) <= g_class_data[class_id][DATA_ATTACK] )
		{
			//static name[32]
		}
		else
		{
			//fm_fakedamage(victim, g_zombie_weapname, g_class_data[class_id][DATA_ATTACK], DMG_SLASH);
			client_print(victim, print_chat, "---+++ NPC MODE : there is damage for you!")
		}*/
		g_last_attack_time[ent] =get_gametime()+g_class_data[class_id][DATA_ATTACK_RELOADING];
	}
	
	return;
}


public native_npc_do_damage(npc, victim, Float:damage)
{
	fake_take_damage(npc, victim, Float:damage)
	return 1;
}


stock fake_take_damage(attacker, victim, Float:damage)
{
	if (g_roundended) return;

	if (!pev_valid(attacker) || !damage) return;
	if ( !g_valid_npc[attacker] ) return
		
	new Float:got_health;
	pev(victim, pev_health, got_health)
	
	if (got_health)
	{
		// damage when attack ent
		//if (victim>g_maxplayers) damage = g_class_data[class_id][DATA_ATTACK]//pev(victim, pev_health)
		
		// fake take damage
		if ( got_health-damage < 1.0 )
			ExecuteForward(g_fwd_npc_kills, g_fwd_result, attacker, victim)
		ExecuteHam(Ham_TakeDamage, victim, attacker, attacker, damage, DMG_SLASH)
	}
}


stock NRS_WakeUp(ent)
{
	if ( !task_exists( ent + TASK_WAKEUP ) && g_ent_events[ent] != EVENT_AGRESSION)
	{
		set_task(3.0, "NRS_WakeUp_Time", ent + TASK_WAKEUP)
		NRS_set_animation( ent, floatround(g_class_data[g_class_id[ent]][DATA_ANI_MADNESS]) )
	}
}


public NRS_WakeUp_Time(ent)
{
	ent -= TASK_WAKEUP;
	if ( !pev_valid(ent) )
		return;
	g_ent_events[ent] = EVENT_AGRESSION
}


FindVictim(ent) 
{ 
	new victim, owner 
	new Float:dist = 9999.0; 
	new Float:tmp; 
	
	owner = pev(ent, pev_owner)
	
	for( new client = 1; client <= 33; client++ ) 
	{ 
		if ( !is_user_alive(client) )	 continue; 
		if ( g_summoned_npc[ent] )
			if ( get_user_team(owner) == get_user_team(client) )
				continue
			else if( !fm_is_ent_visible(ent, client) ) continue; 
				
		#if defined L4D
			if ( is_user_zombie(client) || is_user_bot(client)) continue;
		#endif
		//if ( g_think[ent] != THINK_DESTROY )
		//	if ( !g_EnemyArray[ent][client] ) 	 
		//		continue;
		//if ( g_Bad_target[ent][client] )	 continue;
		//if ( LA2A_GetClass(ent) == ZOMBIE_CLASSIC )
		//	if( !fm_is_ent_visible(ent, client) ) continue; 
		
		tmp = fm_entity_range(ent, client); 
		
		if( tmp < dist ) 
		{ 
			dist = tmp; 
			victim = client; 
		} 
	} 
	
	return victim; 
} 


public fw_touch(witch, id)
{
	if ( !pev_valid ( witch ) || witch > MAX_NPC )
		return HAM_IGNORED;
	
	if(!is_user_alive(id))
		return HAM_IGNORED
	
	if(g_think[witch] != THINK_DESTROY || g_madness[witch] != 1)
		return HAM_IGNORED
	
	if(g_think[witch] == THINK_DEATH )
		return HAM_IGNORED
		
	#if defined L4D
		if ( is_user_zombie(id) || is_user_bot(id)) return HAM_IGNORED;
	#endif
	
	witch_attack(witch, id)
	
	return HAM_HANDLED
}



stock NRS_FreeWalk(ent)
{
	if ( g_last_freewalk[ent] < get_gametime() ) 
	{
		g_last_freewalk[ent] =get_gametime()+random_float(3.5, 10.5);
		new try = 5, Float:fOrigin[3]
		pev(ent, pev_origin, fOrigin);
		
		g_fGetWay[ent] = NRS_point_create(ent, fOrigin);
		while( !( get_can_see(fOrigin, g_fGetWay[ent])) && try > 1 )
		{
			g_fGetWay[ent] = NRS_point_create(ent, fOrigin);
			try += 1;
		}
	}
	new Float:fOrigin[3]
	pev(ent, pev_origin, fOrigin);
	if ( !is_move_complete(fOrigin, g_fGetWay[ent]) && get_can_see(fOrigin, g_fGetWay[ent]) )
		npc_move(ent, g_fGetWay[ent])
	else
		NRS_set_animation(ent, floatround(g_class_data[g_class_id[ent]][DATA_ANI_IDLE]) );
}


stock get_can_see(Float:ent_origin[3], Float:target_origin[3])
{
	new Float:hit_origin[3]
	trace_line(-1, ent_origin, target_origin, hit_origin)						
	
	if (!vector_distance(hit_origin, target_origin)) return 1;
	
	return 0;
}


npc_move(ent, Float:target[3])
{
	// move
	ent_move_to(ent, target)
	if ( !g_npc_inattack[ent] )
		if ( g_ent_events[ent] == EVENT_AGRESSION )
			NRS_set_animation(ent, floatround(g_class_data[g_class_id[ent]][DATA_ANI_RUN]) );
		else
			NRS_set_animation(ent, floatround(g_class_data[g_class_id[ent]][DATA_ANI_WALK]) );
}


public drag_start(ent)
{
	if ( !pev_valid(ent) )
		return
	
	if ( !g_drag_i[ent] )
	{	
		new hooktarget, body
		get_user_aiming(ent, hooktarget, body)
		
		if (is_user_alive(hooktarget)) 
		{
			g_hooked[ent] = hooktarget
			//emit_sound(id, CHAN_STREAM, smoker_start_attack[random_num(0, sizeof smoker_start_attack -1)], 1.0, ATTN_NORM, 0, PITCH_HIGH)
			
			new parm[2]
			parm[0] = ent
			parm[1] = hooktarget
			
			set_task(0.1, "smoker_reelin", ent, parm, 2, "b")
			harpoon_target(parm)
			
			g_drag_i[ent] = true
			g_unable2move[hooktarget] = true
			g_unable2move[ent] = true
		} 
		else 
		{
			//emit_sound(id, CHAN_STATIC, smoker_end_attack[random_num(0, sizeof smoker_end_attack -1)], 1.0, ATTN_NORM, 0, PITCH_HIGH)
			g_hooked[ent] = -1
			noTarget(ent)
			g_drag_i[ent] = true
		}
	}
}


public smoker_reelin(parm[]) // dragging player to npc
{
	new ent = parm[0]
	new victim = parm[1]

	if ( !g_hooked[ent] || !is_user_alive(victim) )
	{
		drag_end(ent)
		return
	}

	new Float:fl_Velocity[3]
	new idOrigin[3], vicOrigin[3]
	
	new Float:speed = 900.0
	
	get_user_origin(victim, vicOrigin)
	get_user_origin(ent, idOrigin)

	new distance = get_distance(idOrigin, vicOrigin)

	if (distance > 1) 
	{
		new Float:fl_Time = distance / speed

		fl_Velocity[0] = (idOrigin[0] - vicOrigin[0]) / fl_Time
		fl_Velocity[1] = (idOrigin[1] - vicOrigin[1]) / fl_Time
		fl_Velocity[2] = (idOrigin[2] - vicOrigin[2]) / fl_Time
	} else
	{
		fl_Velocity[0] = 0.0
		fl_Velocity[1] = 0.0
		fl_Velocity[2] = 0.0
	}

	entity_set_vector(victim, EV_VEC_velocity, fl_Velocity) //<- rewritten. now uses engine
}

public harpoon_target(parm[]) // set beam (ex. tongue:) if target is player
{
	new ent = parm[0]
	new hooktarget = parm[1]

	message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
	write_byte(8)    // TE_BEAMENTS
	write_short(ent)
	write_short(hooktarget)
	write_short(g_sprite)    // sprite index
	write_byte(0)    // start frame
	write_byte(0)    // framerate
	write_byte(500)    // life
	write_byte(56)    // width
	write_byte(1)    // noise
	write_byte(155)    // r, g, b
	write_byte(155)    // r, g, b
	write_byte(55)    // r, g, b
	write_byte(90)    // brightness
	write_byte(10)    // speed
	message_end()
}


public drag_end(ent) // drags end function
{
	g_hooked[ent] = 0
	beam_remove(ent)
	remove_task(ent)

	g_drag_i[ent] = false
	g_unable2move[ent] = false
}


public beam_remove(ent) // remove beam
{
	message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
	write_byte(99)    //TE_KILLBEAM
	write_short(ent)    //entity
	message_end()
}


public noTarget(ent) // set beam if target isn't playger
{
	new endorigin[3]

	get_user_origin(ent, endorigin, 3)

	message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
	write_byte( TE_BEAMENTPOINT ); // TE_BEAMENTPOINT
	write_short(ent)
	write_coord(endorigin[0])
	write_coord(endorigin[1])
	write_coord(endorigin[2])
	write_short(g_sprite) // sprite index
	write_byte(0)    // start frame
	write_byte(0)    // framerate
	write_byte(200)    // life
	write_byte(16)    // width
	write_byte(1)    // noise
	write_byte(155)    // r, g, b
	write_byte(155)    // r, g, b
	write_byte(55)    // r, g, b
	write_byte(75)    // brightness
	write_byte(0)    // speed
	message_end()
}



stock ent_move_to(ent, Float:target[3])
{
	// set vel
	static Float:vec[3]
	static Float:Torigin[3];
	pev(ent, pev_origin, Torigin);
	aim_at_origin(ent,target,vec)
	engfunc(EngFunc_MakeVectors, vec)
	global_get(glb_v_forward, vec)
	
	// turn to target
	new Float:angle[3]
	aim_at_origin(ent, target, angle)
	angle[0] = 0.0
	entity_set_vector(ent, EV_VEC_angles, angle)
	
	set_coord_velocity(ent, angle, Torigin, target)
}


stock aim_at_origin(id, Float:target[3], Float:angles[3])
{
	static Float:vec[3]
	pev(id,pev_origin,vec)
	vec[0] = target[0] - vec[0]
	vec[1] = target[1] - vec[1]
	vec[2] = target[2] - vec[2]
	engfunc(EngFunc_VecToAngles,vec,angles)
	angles[0] *= -1.0, angles[2] = 0.0
}


set_coord_velocity(ent, Float:angle[3], Float:Torigin[3], Float:got_origin[3]) // 1 = ent origin, 2 = target origin;
{
	static Float:Direction[3]
	new bool:walk = true;

	angle_vector(angle, ANGLEVECTOR_FORWARD, Direction);
	
	new Float:speed;
	if ( g_ent_events[ent] == EVENT_AGRESSION )
		speed = g_class_data[g_class_id[ent]][DATA_SPEED]
	else
		speed = g_class_data[g_class_id[ent]][DATA_SPEED] * 0.5;
		
	xs_vec_mul_scalar(Direction, speed, Direction)
	
	new Float:distance;
	distance = get_distance_f(Torigin, got_origin)
	if ( distance > 60 )   
		walk = true;
	
	new bool:true_jump = false, bool:Stuck_Move = false;
	
	if ( (g_Ent_Last_Origin[ent][2] - Torigin[2] >= 0.0 && g_Ent_Last_Origin[ent][2] - Torigin[2] <= 20.0) && ( got_origin[2]-Torigin[2] < 0.0 ) )
	{
		Stuck_Move = true;
	}
	else if ( (g_Ent_Last_Origin[ent][0] - Torigin[0] == 0.0 && g_Ent_Last_Origin[ent][1] - Torigin[1] == 0.0 && got_origin[2]-Torigin[2] == 0.0 ) )
		true_jump = true;
		
	
	if ( (Torigin[2] - got_origin[2] <= -60.0 || got_origin[2]  - Torigin[2] <= -160.0 || Stuck_Move ) && g_last_jump_anim[ent] < get_gametime() )
	{
		if (pev(ent,pev_flags)&FL_ONGROUND  && g_Ent_Jump[ent] < 1.0)
		{
			if ( walk && Stuck_Move || true_jump )
			{
				if ( random_num(1,10) < 5  || true_jump)
				{
					NRS_set_animation(ent, floatround(g_class_data[g_class_id[ent]][DATA_ANI_JUMP]) );
					g_Ent_Jump[ent] = random_float(550.0, 750.0);
					g_Ent_Jumped[ent] = 0.0;
					g_last_jump_anim[ent] =get_gametime()+3.5;
					true_jump = false;
				}
			}
			else
			{
				NRS_set_animation(ent, floatround(g_class_data[g_class_id[ent]][DATA_ANI_JUMP]) );
				g_Ent_Jump[ent] = random_float(450.0, 950.0);
				g_Ent_Jumped[ent] = 0.0;
				g_last_jump_anim[ent] =get_gametime()+3.5;
			}
		}
	}
	
	if ( g_Ent_Jump[ent] > 1.0 )
	{
		Direction[2] += g_Ent_Jumped[ent];
		g_Ent_Jumped[ent] += 250.0
		g_Ent_Jump[ent] -= 250.0;
	}
	
	if ( !walk && g_last_jump_anim[ent] < get_gametime() ||
	g_last_attack_reloadtime[ent] < get_gametime() )//|| !g_npc_inattack[ent] )
		NRS_set_animation(ent, floatround(g_class_data[g_class_id[ent]][DATA_ANI_RUN]) );
	// Jump logic ends here..
		
	if ( walk )   set_pev(ent, pev_velocity, Direction)
	
	g_Ent_Last_Origin[ent] = Torigin;
	
	/* ..Stucked?

	new diff_1,diff_2,diff_3;
	if ( floatround(g_NPC_oldOrigin[ent][0]) > floatround(Torigin[0]) )
		diff_1 = floatround ( g_NPC_oldOrigin[ent][0] - Torigin[0] );
	else
		diff_1 = floatround ( Torigin[0] - g_NPC_oldOrigin[ent][0] );
	if ( floatround(g_NPC_oldOrigin[ent][1]) > floatround(Torigin[1]) )
		diff_2 = floatround ( g_NPC_oldOrigin[ent][1] - Torigin[1] );
	else
		diff_2 = floatround ( Torigin[1] - g_NPC_oldOrigin[ent][1] );
	if ( floatround(g_NPC_oldOrigin[ent][2]) > floatround(Torigin[2]) )
		diff_3 = floatround ( g_NPC_oldOrigin[ent][2] - Torigin[2] );
	else
		diff_3 = floatround ( Torigin[2] - g_NPC_oldOrigin[ent][2] );
	
	
	
	
	new STOP =0, STUCKED = 0;
	//xs_vec_mul_scalar(Direction, LA2A_GetSpeed(ZM), Direction)
	
	
	if ( diff_1 < 10 && diff_2 < 10 && diff_3 < 10 )
	{
		new random_int = random_num(0,40);
		if ( diff_1 == 0 && diff_2 == 0 )
			random_int = 1;
		
		static Float:distance
		
		distance = get_distance_f(Torigin, got_origin)		
		if(distance <= 70.0)
		{
			random_int = 2;
			STOP = 1;
		}
		
		if ( STUCKED && distance > 65)
		{
			STOP = 0;
			random_int = 1;
		}
		
		switch(random_int)
		{
			case 1:	//..Try Jumping!
			{
				if (pev(ent,pev_flags)&FL_ONGROUND  && g_Ent_Jump[ent] < 1.0)
				{
					LA2A_SetAnim(ent, ZM, 0)
					g_Ent_Jump[ent] = random_float(450.0, 950.0);
					g_Ent_Jumped[ent] = 0.0;
					g_last_jump_anim[ent] =get_gametime()+0.5;
				}
			}
		}
	}
	
	if ( g_Ent_Jump[ent] > 1.0 )
	{
		Direction[2] += g_Ent_Jumped[ent];
		g_Ent_Jumped[ent] += 250.0
		g_Ent_Jump[ent] -= 250.0;
	}
	
	if ( !STOP && g_last_jump_anim[ent] < get_gametime() )
	{
		LA2A_SetAnim(ent, ZM, 1)
		if ( ZM == ZOMBIE_TANK )
		{
			if ( g_last_tank_shake[ent] < get_gametime() )
			{
				round_start_effects()
				g_last_tank_shake[ent] = get_gametime()+1.4;//0.9
			}
		}
	}
	
	//if ( !STOP )*/ 
	//g_NPC_oldOrigin[ent] = Torigin;
}


stock NRS_set_animation(ent, sequence )
{
	if (pev(ent, pev_sequence) != sequence)
	{
		entity_set_float(ent, EV_FL_animtime, get_gametime())
		entity_set_int(ent, EV_INT_sequence, sequence)
	}
}


public NRS_Npc_Remove(ent)
{
	task_exists ( ent+TASK_INIT ) ? remove_task(ent+TASK_INIT) : 0;
	remove_entity(ent)  
}


public logevent_round_start()
{
	g_roundended = false
	g_roundstarted = true
	
	ExecuteForward(g_fwd_gamestart, g_fwd_result) 
	
	new i, ent = -1;
	for ( i=0; i< g_classcount; ++i )
	{
		while ((ent = find_ent_by_class(ent, g_class_name[i])))  
			if(pev_valid(ent)) 
				NRS_Npc_Remove(ent)
	}
	if ( !g_disabled_Ent_Forwards )
	{
		DisableHamForward( g_entTakeDamage ) 
		DisableHamForward( g_entThink ) 
		DisableHamForward( g_entTouch ) 
		DisableHamForward( g_entTrace ) 
		g_disabled_Ent_Forwards = true;
	}
	
	g_Created_Npc = 0;
}


public logevent_round_end()
{
	ExecuteForward(g_fwd_roundend, g_fwd_result) 
	
	g_gamestarted = false 
	g_roundstarted = false 
	g_roundended = true
}


public native_create_npc(Float:fOrigin[3], class_id)
{
	NRS_create_npc(fOrigin,class_id)
}


public native_game_started()
	return g_gamestarted
	
public native_set_npc_model(classid, player_model[])
{
	param_convert(2)
	copy(g_class_pmodel[classid], 163, player_model)
}

public Float:native_get_npc_data(classid, dataid)
	return g_class_data[classid][dataid]

public native_set_npc_data(classid, dataid, Float:value)
	g_class_data[classid][dataid] = value

public native_set_npc_think(ent_id, value)
	g_think[ent_id] = value;

public native_set_npc_mage(ent_id, bool:value)
	g_mage[ent_id] = value

public native_set_npc_boss(ent_id, bool:value)
	g_boss[ent_id] = value
	
public native_set_npc_events(ent_id, Float:value)
{
	g_ent_events[ent_id] = value
	//client_print(0, print_chat, "***-=-=>> Ent is evented for %i!!", (value))
}

public Float:native_get_npc_events(ent_id)
{
	return g_ent_events[ent_id]
}

public native_get_npc_id ( ent_id )
{
	return g_class_id[ent_id]
}
	
public native_get_npc_classname_id(classname[])
{
	param_convert(1)
	
	static i
	for(i = 0; i < g_classcount; i++)
	{
		if(equali(classname, g_class_name[i]))
			return i
	}
	return -1
}

public native_get_npc_classum()
	return g_classcount;

public native_npc_timecall( caster, Float:fOrigin[3], class_id, counter, itime )
{
	new ent = NRS_create_npc(fOrigin,class_id)
	if ( !ent )
		return;
	g_To_Remove[g_Remover_Eng][0] = ent;
	g_To_Remove[g_Remover_Eng++][1] = time() + itime;
	g_summoned_npc[ent] = true;
	set_pev(ent, pev_owner, caster);
}

public NRS_Admin_Menu(id)
{
	new i;
	if(g_classcount == 0)
	{
		ChatColor(id, "%L",id, "NO_CLASSES_CREATED", TITLE );
		return PLUGIN_HANDLED		
	}
	
	if ( !is_user_admin(id) )
		return PLUGIN_CONTINUE;
	
	static temp_menu[64], menu_title[100];
	static menu, temp_string3[5]
	
	formatex(menu_title, charsmax(menu_title), "%L",id, "SHOP_TITLE_CREATOR" );
	menu = menu_create(menu_title, "menu1_handle_admin")
	
	for ( i=0; i<g_classcount; ++i )
	{
		formatex(temp_menu, sizeof(temp_menu), "\r%s", g_class_desc[i])
		num_to_str(i, temp_string3, sizeof(temp_string3))
		menu_additem(menu, temp_menu, temp_string3)
	}
		
	menu_setprop(menu, MPROP_EXIT, MEXIT_ALL)
	menu_display(id, menu, 0)	
	
	return PLUGIN_CONTINUE
}


public menu1_handle_admin(id, menu, item)
{
	if(item == MENU_EXIT || !is_user_admin(id))
	{
		menu_destroy(menu)
		return PLUGIN_HANDLED
	}
	
	static data[6], szName[64], access, callback
	static temp_integer1
	menu_item_getinfo(menu, item, access, data, charsmax(data), szName, charsmax(szName), callback)
	
	temp_integer1 = str_to_num(data)
	new Float:fOrigin[3];
	pev(id, pev_origin, fOrigin);
	NRS_create_npc(fOrigin, temp_integer1);
	NRS_Admin_Menu(id)
		
	return PLUGIN_CONTINUE
}


public native_register_npc(classname[], description[])
{
	param_convert(1)
	param_convert(2)
	
	static classid
	classid = register_npc(classname)
	
	//formatex(description, 31, "%s%s", "nrs_", description);
	if(classid != -1)
		copy(g_class_desc[classid], 31, description)

	return classid
}

public register_npc(classname[])
{
	if(g_classcount >= MAX_CLASSES)
		return -1
	
	copy(g_class_name[g_classcount], 31, classname)
	copy(g_class_pmodel[g_classcount], 63, DEFAULT_PMODEL)
	//copy(g_class_wmodel[g_classcount], 63, DEFAULT_WMODEL)
		
	g_class_data[g_classcount][DATA_HEALTH] = DEFAULT_HEALTH
	g_class_data[g_classcount][DATA_SPEED] = DEFAULT_SPEED	
	g_class_data[g_classcount][DATA_GRAVITY] = DEFAULT_GRAVITY
	g_class_data[g_classcount][DATA_ATTACK] = DEFAULT_ATTACK
	g_class_data[g_classcount][DATA_DEFENCE] = DEFAULT_DEFENCE
	g_class_data[g_classcount][DATA_HEDEFENCE] = DEFAULT_HEDEFENCE
	g_class_data[g_classcount][DATA_HITSPEED] = DEFAULT_HITSPEED
	g_class_data[g_classcount][DATA_HITDELAY] = DEFAULT_HITDELAY
	g_class_data[g_classcount][DATA_REGENDLY] = DEFAULT_REGENDLY
	g_class_data[g_classcount][DATA_HITREGENDLY] = DEFAULT_HITREGENDLY
	g_class_data[g_classcount][DATA_KNOCKBACK] = DEFAULT_KNOCKBACK
	g_class_data[g_classcount][DATA_ANI_DEATH_HEADSHOT] = DEFAULT_KNOCKBACK
	g_class_data[g_classcount][DATA_ANI_DEATH_NORMAL_SIMPLE] = DEFAULT_KNOCKBACK
	g_class_data[g_classcount][DATA_ANI_DEATH_NORMAL_BACK] = DEFAULT_KNOCKBACK
	g_class_data[g_classcount][DATA_ANI_DEATH_NORMAL_FORWARD] = DEFAULT_KNOCKBACK
	g_class_data[g_classcount][DATA_ANI_DEATH_NORMAL_SPECIAL] = DEFAULT_KNOCKBACK
	g_class_data[g_classcount][DATA_ANI_ATTACKED] = DEFAULT_KNOCKBACK
	g_class_data[g_classcount][DATA_ANI_IDLE] = DEFAULT_KNOCKBACK
	g_class_data[g_classcount][DATA_ANI_MADNESS] = DEFAULT_KNOCKBACK
	g_class_data[g_classcount][DATA_ANI_ATTACK] = DEFAULT_KNOCKBACK
	g_class_data[g_classcount][DATA_ANI_RUN] = DEFAULT_KNOCKBACK
	g_class_data[g_classcount][DATA_ANI_WALK] = DEFAULT_KNOCKBACK
	g_class_data[g_classcount][DATA_ANI_JUMP] = DEFAULT_KNOCKBACK
	g_class_data[g_classcount][DATA_EVENT] = DEFAULT_KNOCKBACK
	g_class_data[g_classcount][DATA_MODEL_INDEX] = 0.0
	g_class_data[g_classcount][DATA_ATTACK_RELOADING] = DEFAULT_KNOCKBACK
	g_class_data[g_classcount][DATA_ATTACK_WAITTIME] = DEFAULT_KNOCKBACK
	g_class_data[g_classcount++][DATA_ANI_CASTING] = DEFAULT_KNOCKBACK
	
	
	return (g_classcount - 1)
}
