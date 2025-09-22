#include <amxmodx>
#include <hamsandwich>
#include <fakemeta_util>
#include <engine>
#include <nrs_main>
#include <nrs_const>

#define	CLASS_NAME				"npc_cso_zm5"
#define	CLASS_TIP				"CSO Zombie 5(Light)"
#define NPC_HEALTH 				70.0
#define NPC_SPEED 				250.0
#define NPC_GRAVITY 				0.5
#define NPC_KNOCKBACK				20.0


#define NPC_ANI_DEATH_HEADSHOT			104.0
#define NPC_ANI_DEATH_NORMAL_SIMPLE 		101.0
#define NPC_ANI_DEATH_NORMAL_BACK		107.0
#define NPC_ANI_DEATH_NORMAL_FORWARD 		109.0
#define NPC_ANI_DEATH_NORMAL_SPECIAL 		103.0
#define NPC_ANI_ATTACKED			100.0
#define NPC_ANI_IDLE				1.0
#define NPC_ANI_MADNESS				75.0
#define NPC_ANI_RUN				5.0
#define NPC_ANI_WALK				3.0
#define NPC_ANI_JUMP				6.0
#define NPC_EVENT				1.0


#define NPC_ATTACK 				19.0
#define NPC_ANI_ATTACK				76.0
#define NPC_ATTACK_RELOADING			2.04
#define NPC_ATTACK_RELOADING_WAITTIME		2.7


new g_class_modelindex
new g_class_pmodel[164] = "models/player/nrs_cso_speed/nrs_cso_speed.mdl"


#define UPDATE_TIME	1.0
#define ENTITY_CLASS	"env_light_tasker"
new const zombie_special_sound[] = "npc_cso_light/zombi_pressure_female.wav"
new const zombie_death[][] = {
	"npc_cso_light/death_01.wav",
	"npc_cso_light/death_02.wav",
	"npc_cso_light/death_03.wav"
}
new const zombie_pain[][] = {
	"npc_cso_light/pain_01.wav",
	"npc_cso_light/pain_02.wav",
	"npc_cso_light/pain_03.wav"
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


new g_npc_id, waitPointer, cvar_invis_chanse, g_invis_chanse, bool:my_zm[550], Float:g_invis_time[550], bool:g_invisible[550]


public plugin_init() 
{         
	register_plugin("CSO : NPC Light Zombie","1.0","Good_Hash")
	cvar_invis_chanse = register_cvar("lightzombie_invis_chanse", "5")
	g_invis_chanse = 5
	
	waitPointer = get_cvar_pointer("nrs_survival_starttime")
	if ( waitPointer ) set_task(2.0, "check_cvars")
}

public check_cvars()
{
	new Float:wait = get_pcvar_float(waitPointer)
	
	if ( !wait ) wait = 2.7
	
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
	g_invis_chanse = get_pcvar_num(cvar_invis_chanse)
	if ( g_invis_chanse > 100 ) g_invis_chanse = 100
}
	
public fwdThink_Updater( iEntity ) 
{
	new i;
	
	for ( i = 1; i < 516; ++i )
	{
		if ( my_zm[i] )
		{
			if ( !pev_valid(i) || !pev(i, pev_health) || get_npc_id(i) != g_npc_id )
				continue
				
			if ( g_invis_time[i] > get_gametime() )
			{
				if ( !g_invisible[i] )
				{
					emit_sound(i, CHAN_AUTO, zombie_special_sound, 1.0, ATTN_NORM, 0, PITCH_NORM)
					g_invisible[i] = true
					set_rendering(i,kRenderFxGlowShell,0,0,0,kRenderTransAlpha, 0)
				}
			}
			else
			{
				if ( random_num(1,100) >= 100-g_invis_chanse ) g_invis_time[i] = get_gametime() + 11.0
				if ( g_invisible[i] ) 
				{
					set_rendering(i)
					g_invisible[i] = false
				}
			}
		}
	}

	entity_set_float( iEntity, EV_FL_nextthink, get_gametime() + UPDATE_TIME );
	
	return;
}



public event_npc_death(dead_ent, killer)
{
	if ( !pev_valid(dead_ent) || ( get_npc_id(dead_ent) != g_npc_id ))
		return;
	
	emit_sound(dead_ent, CHAN_AUTO, zombie_death[random_num(0, charsmax(zombie_death))], 0.8, ATTN_NORM, 0, PITCH_NORM)
	set_rendering(dead_ent)
	
	my_zm[dead_ent] = false
	
	#if defined WAR3FT_SUPPORT
		new to_give = random_num(35, 75)
		change_user_xp(killer, to_give )
		ChatColor(killer, "!gЗа убийство зомби !r+%i!g опыта!", to_give)
	#endif
}
	

public event_npc_reset()
{
	new i;
	
	for ( i = 1; i < 516; ++i )
	{
		my_zm[i] = false
	}
}


public event_npc_init(ent)
{
	if ( !pev_valid(ent) )
		return;
	if ( get_npc_id(ent) == g_npc_id )
	{
		my_zm[ent] = true
		set_npc_events(ent, EVENT_AGRESSION)
		npc_set_attack_delay(ent, 0.3)
		if ( random_num(0,1) )
			npc_set_berserker(ent, 1)
	}
}




public event_npc_damage(ent, victim, Float:damage)
	if ( pev_valid(ent) )
		if ( get_npc_id(ent) == g_npc_id )
		{
			if ( is_user_alive(victim) )
				if ( random_num(0,10) <= 3 )
					npc_set_berserker(ent, 1)
			emit_sound(victim, CHAN_AUTO, zombie_pain[random_num(0, charsmax(zombie_pain))], damage > 50.0 ? 1.0 : 0.8, ATTN_NORM, 0, PITCH_NORM)
			//if ( g_invis_time[ent] >= get_gametime() )
			//	makeit_please(ent)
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
