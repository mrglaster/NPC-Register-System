#include <amxmodx>
#include <hamsandwich>
#include <fakemeta_util>
#include <engine>
#include <nrs_main>
#include <nrs_const>

#define	CLASS_NAME				"npc_cso_zm7"
#define	CLASS_TIP				"CSO Zombie 7(Heal)"
#define NPC_HEALTH 				250.0
#define NPC_SPEED 				247.0
#define NPC_GRAVITY 				0.5
#define NPC_KNOCKBACK				1.0


#define NPC_ANI_IDLE				0.0
#define NPC_ANI_MADNESS				0.0
#define NPC_ANI_DEATH_HEADSHOT			5.0
#define NPC_ANI_DEATH_NORMAL_SIMPLE 		6.0
#define NPC_ANI_DEATH_NORMAL_BACK		6.0
#define NPC_ANI_DEATH_NORMAL_FORWARD 		6.0
#define NPC_ANI_DEATH_NORMAL_SPECIAL 		6.0
#define NPC_ANI_ATTACKED			4.0
#define NPC_ANI_RUN				2.0
#define NPC_ANI_WALK				2.0
#define NPC_ANI_JUMP				2.0
#define NPC_EVENT				1.0


#define NPC_ATTACK 				10.0
#define NPC_ANI_ATTACK				3.0
#define NPC_ATTACK_RELOADING			1.03333
#define NPC_ATTACK_RELOADING_WAITTIME		1.8


new g_class_modelindex, g_SprHeal
new g_class_pmodel[164] = "models/player/nrs_cso_healing/nrs_cso_healing.mdl"

#define UPDATE_TIME	1.0
#define ENTITY_CLASS	"env_healing_tasker"
new const zombie_special_sound[] = "npc_shared_sounds/zombi_heal.wav"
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
		
	g_SprHeal = precache_model("sprites/npc/zp_restore_health.spr")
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


new g_npc_id, g_Created_Npc = 0, waitPointer, cvar_ability_chanse, g_ability_chanse, cvar_ability_radius, Float:g_ability_radius, cvar_ability_power, Float:g_ability_power,
	g_npc_ids[550], bool:free_ability[550]
new Float:g_pain_delay[550], Float:g_ability_time[550]


public plugin_init() 
{         
	register_plugin("CSO : NPC Healer Zombie","1.0","Good_Hash + Vendetta")
	cvar_ability_chanse = register_cvar("healer_ability_chanse", "10")
	cvar_ability_radius = register_cvar("healer_ability_radius", "300.0")
	cvar_ability_power = register_cvar("healer_ability_power", "25.0")
	g_ability_chanse = 10
	g_ability_radius = 300.0
	g_ability_power = 25.0
	
	waitPointer = get_cvar_pointer("nrs_survival_starttime")
	if ( waitPointer ) set_task(2.0, "check_cvars")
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
	
	g_ability_radius = get_pcvar_float(cvar_ability_radius)
	if ( g_ability_radius > 900.0 ) g_ability_radius = 900.0
	
	g_ability_power = get_pcvar_float(cvar_ability_power)
	if ( g_ability_power < 1.0 ) g_ability_power = 1.0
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
			
		if ( g_ability_time[ent] && g_ability_time[ent] <= get_gametime() )
		{
			Ability_Reload(ent)
			g_ability_time[ent] = 0.0
		}
		else if ( Ability_Casting_Check(ent) && random_num(1,100) >= 100-g_ability_chanse ) Cast_Heal(ent)
	}

	entity_set_float( iEntity, EV_FL_nextthink, get_gametime() + UPDATE_TIME );
	
	return;
}


public event_npc_death(dead_ent, killer)
{
	if ( !pev_valid(dead_ent) || ( get_npc_id(dead_ent) != g_npc_id ))
		return;
	
	if ( g_Created_Npc > 0 ) g_Created_Npc--
	
	emit_sound(dead_ent, CHAN_AUTO, zombie_death[random_num(0, charsmax(zombie_death))], 0.8, ATTN_NORM, 0, PITCH_NORM)
	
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



Cast_Heal(ent)
{
	if ( Ability_Use(ent) )
	{
		new Float:HP , Float:MAX_HP, Float:fOrigin[3], Float:timer = random_float(5.0, 9.0) // time for placing a trap
		g_ability_time[ent] = get_gametime()+timer 
		
		new i
		for ( i=32; i<550; i++ )
		{
			if ( !is_nrs_npc(i) || !pev_valid(i) )
				continue
			if ( pev(i, pev_health) && (get_entity_distance(ent, i) <= g_ability_radius) )
			{
				MAX_HP = get_npc_data(get_npc_id(i), DATA_HEALTH)
				pev(i, pev_health, HP)
				if ( HP < MAX_HP )
				{
					pev(i, pev_origin, fOrigin)
					Colored_Aura(fOrigin, 5, 0, 50, 0, 4)
					Healing_Sprite(fOrigin)

					if ( HP + g_ability_power >= MAX_HP )
						HP = MAX_HP
					else
						HP += g_ability_power
						
					set_pev(i, pev_health, HP)
				}
				
			}
		}
		
		pev(ent, pev_origin, fOrigin)
		Healing_Sprite(fOrigin)
		Colored_Aura(fOrigin, 15, 0, 150, 0, 4)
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

stock Colored_Aura(Float:originF[3], radius, red, green, blue, life)
{
	// Colored Aura
	engfunc(EngFunc_MessageBegin, MSG_PVS, SVC_TEMPENTITY, originF, 0)
	write_byte(TE_DLIGHT) // TE id
	engfunc(EngFunc_WriteCoord, originF[0]) // x
	engfunc(EngFunc_WriteCoord, originF[1]) // y
	engfunc(EngFunc_WriteCoord, originF[2]) // z
	write_byte(radius) // radius
	write_byte(red) // r
	write_byte(green) // g
	write_byte(blue)  // b 
	write_byte(life) // life
	write_byte(0) // decay rate
	message_end()
}
stock Healing_Sprite(Float:fOrigin[3])
{
	fOrigin[2] = fOrigin[2] + 20.0
				
	message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
	write_byte(TE_SPRITE)
	engfunc(EngFunc_WriteCoord, fOrigin[0])
	engfunc(EngFunc_WriteCoord, fOrigin[1])
	engfunc(EngFunc_WriteCoord, fOrigin[2])
	write_short(g_SprHeal) 
	write_byte(0) 
	write_byte(200)
	message_end()
}
