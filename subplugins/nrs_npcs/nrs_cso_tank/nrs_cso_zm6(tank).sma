#include <amxmodx>
#include <hamsandwich>
#include <fakemeta_util>
#include <engine>
#include <nrs_main>
#include <nrs_const>

#define	CLASS_NAME				"npc_cso_zm6"
#define	CLASS_TIP				"CSO Zombie 6(Tank)"
#define NPC_HEALTH 				200.0
#define NPC_SPEED 				230.0
#define NPC_GRAVITY 				0.5
#define NPC_KNOCKBACK				5.0


#define NPC_ANI_IDLE				1.0
#define NPC_ANI_MADNESS				1.0
#define NPC_ANI_DEATH_HEADSHOT			102.0
#define NPC_ANI_DEATH_NORMAL_SIMPLE 		102.0
#define NPC_ANI_DEATH_NORMAL_BACK		102.0
#define NPC_ANI_DEATH_NORMAL_FORWARD 		102.0
#define NPC_ANI_DEATH_NORMAL_SPECIAL 		102.0
#define NPC_ANI_ATTACKED			99.0
#define NPC_ANI_RUN				4.0
#define NPC_ANI_WALK				3.0
#define NPC_ANI_JUMP				6.0
#define NPC_EVENT				1.0


#define NPC_ATTACK 				20.0
#define NPC_ANI_ATTACK				76.0
#define NPC_ATTACK_RELOADING			1.7
#define NPC_ATTACK_RELOADING_WAITTIME		2.3


new g_class_modelindex, trail
new g_class_pmodel[164] = "models/player/nrs_cso_tank/nrs_cso_tank.mdl"

#define m_fInReload				54
#define m_fInSpecialReload			55
#define m_flTimeWeaponIdle			48//37

#define UPDATE_TIME	0.5
#define ENTITY_CLASS	"env_tank_tasker"
new const zombie_special_sound[] = "npc_cso_tank/zombi_pressure.wav"
new const zombie_death[][] = {
	"npc_shared_sounds/zombi_death_1.wav",
	"npc_shared_sounds/zombi_death_2.wav"
}
new const zombie_pain[][] = {
	"npc_shared_sounds/zombi_hurt_01.wav",
	"npc_shared_sounds/zombi_hurt_02.wav"
}
stock zombie_sound_precache()
{
	new i;
	engfunc(EngFunc_PrecacheSound, zombie_special_sound)
	for(i = 0; i < sizeof(zombie_death); i++)
		engfunc(EngFunc_PrecacheSound, zombie_death[i])
	for(i = 0; i < sizeof(zombie_pain); i++)
		engfunc(EngFunc_PrecacheSound, zombie_pain[i])
}


stock ChatColor(const id, const input[], any:...)
{
	new count = 1, players[32]
	static msg[191]
	vformat(msg, 190, input, 3)
    
	replace_all(msg, 190, "!g", "^4") 
	replace_all(msg, 190, "!y", "^1") 
	replace_all(msg, 190, "!r", "^3") 
	replace_all(msg, 190, "!b", "^0")
    
	if (id) players[0] = id; else get_players(players, count, "ch")
	{
		for (new i = 0; i < count; i++)
		{
			if (is_user_connected(players[i]))
			{
				message_begin(MSG_ONE_UNRELIABLE, get_user_msgid("SayText"), {0,0,0}, players[i])
				write_byte(players[i]);
				write_string(msg);
				message_end();
			}
		}
	}
}


new g_npc_id, g_Created_Npc = 0, waitPointer, cvar_ability_chanse, g_ability_chanse, g_npc_ids[550], bool:free_ability[550]
new Float:g_pain_delay[550], Float:g_ability_time[550]


public plugin_init() 
{         
	register_plugin("CSO : NPC Tank Zombie","1.0","Good_Hash")
	cvar_ability_chanse = register_cvar("tank_speed_chanse", "5")
	g_ability_chanse = 5
	
	waitPointer = get_cvar_pointer("nrs_survival_starttime")
	if ( waitPointer ) set_task(2.0, "check_cvars")
	
	
	
	/*
	* Credits 2 xPaw for Event : Reload ( https://forums.alliedmods.net/showthread.php?t=123645 )
	*/
	
	new const NO_RELOAD = ( 1 << 2 ) | ( 1 << CSW_KNIFE ) | ( 1 << CSW_C4 ) | ( 1 << CSW_M3 ) |
	( 1 << CSW_XM1014 ) | ( 1 << CSW_HEGRENADE ) | ( 1 << CSW_FLASHBANG ) | ( 1 << CSW_SMOKEGRENADE );
    
	new szWeaponName[ 20 ];
	for( new i = CSW_P228; i <= CSW_P90; i++ ) 
	{
		// If its no-reload weapon or shotgun skip it
		if( NO_RELOAD & ( 1 << i ) )
			continue;
		
		// Get weapon name
		get_weaponname( i, szWeaponName, 19 );
		
		// Register forward
		RegisterHam( Ham_Weapon_Reload, szWeaponName, "FwdHamWeaponReload", 1 );
	}
    
	// Register shotguns, we need different function for additional checks
	RegisterHam( Ham_Weapon_Reload, "weapon_m3",     "FwdHamShotgunReload", 1 );
	RegisterHam( Ham_Weapon_Reload, "weapon_xm1014", "FwdHamShotgunReload", 1 );
}

public FwdHamWeaponReload( const iWeapon ) 
{
	if ( pev_valid(iWeapon) != 2 )
		return
	// m_fInReload is set to TRUE in DefaultReload( )
	// We are only checking if this offset is set to true because
	// Ham_Weapon_Reload is being called as long as player holds the reload key
	// But its only called once if weapon is being reloaded, and doesnt call more while its reloading
	
	if( get_pdata_int( iWeapon, m_fInReload, 4 ) ) 
	{
		// Weapon has started reload
		// To check if its reload by player or auto (0 ammo) you can do this:
		//  Check !( get_user_button( id ) & IN_BUTTON ) 
		//  Or check if clip ammo equals to 0
		new id = pev(iWeapon, pev_owner)
		if (!is_user_alive(id))
			return;
		Cast_Haste_Near(id)
	}
}

public FwdHamShotgunReload( const iWeapon ) 
{
	if ( pev_valid(iWeapon) != 2 )
		return
	// in Reload( ) there is switch of this offset
	// On case 0 it is being set to 1 and some weapon idle/nextattacks are being set to 0.55
	// case 1: bullet input animation
	// case 2: adding bullet to clip itself
	// this case 1-2-1 is being looped while the shotgun is reloading
	if( get_pdata_int( iWeapon, m_fInSpecialReload, 4 ) != 1 )
		return;
    
	// If you will remove the check below, you will be able to hook when engine
	// sets animation (M3_INSERT) bullet
    
	// The first set of m_fInSpecialReload to 1. m_flTimeWeaponIdle remains 0.55 set from Reload( )
	new Float:flTimeWeaponIdle = get_pdata_float( iWeapon, m_flTimeWeaponIdle, 4 );
    
	if( flTimeWeaponIdle != 0.55 )
		return;
    
	// Shotgun has started reload
	new id = pev(iWeapon, pev_owner)
	if (!is_user_alive(id))
		return;
	Cast_Haste_Near(id)
}



public check_cvars()
{
	new Float:wait = get_pcvar_float(waitPointer)
	
	if ( !wait ) wait = random_float(2.0, 4.0)
	
	set_task( wait, "checkTimeleft" );
}


public checkTimeleft( ) 
{
	register_think( ENTITY_CLASS, "fwdThink_Updater" );
	
	// initialize thinking entity...
	new iEntityTimer = create_entity( "info_target" );
	entity_set_string( iEntityTimer, EV_SZ_classname, ENTITY_CLASS );
	entity_set_float( iEntityTimer, EV_FL_nextthink, get_gametime() + UPDATE_TIME );
}


public event_gamestarted()
{
	g_ability_chanse = get_pcvar_num(cvar_ability_chanse)
	if ( g_ability_chanse > 100 ) g_ability_chanse = 100
}
	
	
public fwdThink_Updater( iEntity ) 
{
	if ( !g_Created_Npc )
	{
		entity_set_float( iEntity, EV_FL_nextthink, get_gametime() + UPDATE_TIME );
		return
	}
		
	new i,ent;
	
	for ( i = 0; i < g_Created_Npc; i++ )
	{
		ent = g_npc_ids[i]
		
		if ( !pev_valid(ent) || !is_nrs_npc(ent) || ( get_npc_id(ent) != g_npc_id ) )
			continue
			
		if ( g_ability_time[ent] <= get_gametime() )
		{
			Ability_Reload(ent)
			set_rendering(ent)
			npc_set_berserker(ent, 0)
			beam_remove(ent)
			g_ability_time[ent] = 0.0
		}
	}

	entity_set_float( iEntity, EV_FL_nextthink, get_gametime() + UPDATE_TIME );
	
	return;
}


public Cast_Haste_Near(id)
{
	if ( !g_Created_Npc )
		return
	
	new i,ent, Float:myOrigin[3], Float:fOrigin[3], last_npc_id = 0, best_id = 0, Float:temp_dist, Float:temp_best_distance = 99999.99;
	pev(id, pev_origin, myOrigin)
	
	for ( i = 0; i < g_Created_Npc; i++ )
	{
		ent = g_npc_ids[i]
		
		if ( !pev_valid(ent) || !is_nrs_npc(ent) || ( get_npc_id(ent) != g_npc_id ) )
			continue
			
		if ( Ability_Casting_Check(ent) )
		{
			pev(ent, pev_origin, fOrigin);
			temp_dist = vector_distance(myOrigin, fOrigin);
			
			if (temp_dist<=temp_best_distance)
			{
				last_npc_id = best_id;
				best_id = ent;
				temp_best_distance = temp_dist
			}
		}
	}
	
	if ( best_id ) Cast_Haste(best_id)
	if ( last_npc_id != best_id && last_npc_id ) Cast_Haste(last_npc_id)
}
	


public event_npc_death(dead_ent, killer)
{
	if ( !pev_valid(dead_ent) || ( get_npc_id(dead_ent) != g_npc_id ))
		return;
	
	if ( g_Created_Npc > 0 ) g_Created_Npc--
	
	emit_sound(dead_ent, CHAN_AUTO, zombie_death[random_num(0, charsmax(zombie_death))], 0.8, ATTN_NORM, 0, PITCH_NORM)
	set_rendering(dead_ent)
	
}
	

public event_npc_reset()
{
	g_Created_Npc = 0
}


public event_npc_init(ent)
{
	if ( !pev_valid(ent) )
		return;
	if ( get_npc_id(ent) == g_npc_id )
	{
		g_npc_ids[g_Created_Npc] = ent;
		free_ability[ent] = true
		g_Created_Npc += 1;
		set_npc_events(ent, EVENT_AGRESSION)
		npc_set_attack_delay(ent, 0.49)
		if ( random_num(1,100) >= 100-g_ability_chanse ) Cast_Haste(ent)
	}
}




public event_npc_damage(ent, victim, Float:damage)
{
	if ( pev_valid(ent) )
		if ( get_npc_id(ent) == g_npc_id && get_gametime() >= g_pain_delay[ent] )
		{
			g_pain_delay[ent] = get_gametime()+0.7
			emit_sound(victim, CHAN_AUTO, zombie_pain[random_num(0, charsmax(zombie_pain))], damage > 50.0 ? 1.0 : 0.8, ATTN_NORM, 0, PITCH_NORM)
		}
}
		


public plugin_precache()
{
	g_class_modelindex = precache_model(g_class_pmodel);
	trail = precache_model("sprites/zbeam4.spr");
	
	g_npc_id = register_npc(CLASS_NAME, CLASS_TIP)
	
	if(g_npc_id != -1)
	{
		set_npc_data(g_npc_id, DATA_HEALTH, NPC_HEALTH)
		set_npc_data(g_npc_id, DATA_SPEED, NPC_SPEED)
		set_npc_data(g_npc_id, DATA_ATTACK, NPC_ATTACK)
		set_npc_data(g_npc_id, DATA_SPEED, NPC_SPEED)
		set_npc_data(g_npc_id, DATA_KNOCKBACK, NPC_KNOCKBACK)
		set_npc_data(g_npc_id, DATA_ANI_DEATH_HEADSHOT, NPC_ANI_DEATH_HEADSHOT)
		set_npc_data(g_npc_id, DATA_ANI_DEATH_NORMAL_SIMPLE, NPC_ANI_DEATH_NORMAL_SIMPLE)
		set_npc_data(g_npc_id, DATA_ANI_DEATH_NORMAL_BACK, NPC_ANI_DEATH_NORMAL_BACK)
		set_npc_data(g_npc_id, DATA_ANI_DEATH_NORMAL_FORWARD, NPC_ANI_DEATH_NORMAL_FORWARD)
		set_npc_data(g_npc_id, DATA_ANI_DEATH_NORMAL_SPECIAL, NPC_ANI_DEATH_NORMAL_SPECIAL)
		set_npc_data(g_npc_id, DATA_ANI_ATTACKED, NPC_ANI_ATTACKED)
		set_npc_data(g_npc_id, DATA_ANI_IDLE, NPC_ANI_IDLE)
		set_npc_data(g_npc_id, DATA_ANI_MADNESS, NPC_ANI_MADNESS)
		set_npc_data(g_npc_id, DATA_ANI_ATTACK, NPC_ANI_ATTACK)
		set_npc_data(g_npc_id, DATA_ANI_RUN, NPC_ANI_WALK)
		set_npc_data(g_npc_id, DATA_ANI_WALK, NPC_ANI_WALK)
		set_npc_data(g_npc_id, DATA_EVENT, NPC_EVENT)
		set_npc_data(g_npc_id, DATA_ATTACK_RELOADING, NPC_ATTACK_RELOADING)
		set_npc_data(g_npc_id, DATA_MODEL_INDEX, float(g_class_modelindex))
		set_npc_data(g_npc_id, DATA_ATTACK_WAITTIME, NPC_ATTACK_RELOADING_WAITTIME)
		
		// Berserker ability..
		set_npc_data(g_npc_id, DATA_MADANI_ATTACK, NPC_ANI_ATTACK)
		set_npc_data(g_npc_id, DATA_MADANI_ATTACK_TIME, NPC_ATTACK_RELOADING)
		set_npc_data(g_npc_id, DATA_MADANI_ATTACK_WAIT, NPC_ATTACK_RELOADING_WAITTIME)
		set_npc_data(g_npc_id, DATA_MADANI_IDLE, NPC_ANI_IDLE)
		set_npc_data(g_npc_id, DATA_MADANI_WALK, NPC_ANI_RUN)
		set_npc_data(g_npc_id, DATA_MADANI_RUN, NPC_ANI_RUN)
		
		set_npc_model(g_npc_id, g_class_pmodel)
		set_npc_data(g_npc_id, DATA_BLOOD_COLOR, 194.0)
	}
	
	zombie_sound_precache()
}



Cast_Haste(ent)
{
	if ( Ability_Use(ent) )
	{
		new Float:timer = random_float(5.0, 9.0)
		g_ability_time[ent] = get_gametime()+timer
		glow_and_trail(ent, floatround(timer))
		npc_set_berserker(ent, 1)
		emit_sound(ent, CHAN_AUTO, zombie_special_sound, 1.0, ATTN_NORM, 0, PITCH_NORM)
	}
}



public Ability_Use(ent)
{
	if (free_ability[ent])
	{
		free_ability[ent] = false
		return true
	}
	return false
}
public Ability_Reload(ent)
{
	free_ability[ent] = true
}
public Ability_Casting_Check(ent)
{
	if (!free_ability[ent])
	{
		return false
	}
	return true
}
	
	
public glow_and_trail(ent, iTime)
{
	set_rendering(ent, kRenderFxGlowShell, 150, 0, 0, kRenderNormal, 30 )
	
	message_begin( MSG_BROADCAST, SVC_TEMPENTITY ) 
	write_byte( 22 ) // TE_BEAMFOLLOW 
	write_short( ent ) // Entity 
	write_short( trail ) // Precached in "plugin_precache" 
	write_byte( iTime > 0 ? iTime : 1 ) // Life 
	write_byte( 25 ) // Width 
	
	write_byte( 255 ) // red
	write_byte( 0 ) // green
	write_byte( 0 ) // blue
	
	write_byte( 192 ) // Brightness 
	message_end()
	
	return PLUGIN_HANDLED
}

public beam_remove(ent) // remove beam
{
	message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
	write_byte(TE_KILLBEAM)
	write_short(ent)    //entity
	message_end()
}
