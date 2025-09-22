#include <amxmodx>
#include <hamsandwich>
#include <fakemeta_util>
#include <engine>
#include <nrs_main>
#include <nrs_const>

#define	CLASS_NAME				"npc_cso_dione"
#define	CLASS_TIP				"CSO Dione( Boss )"
#define NPC_HEALTH 				50000.0
#define NPC_SPEED 				267.0
#define NPC_GRAVITY 				0.5
#define NPC_KNOCKBACK				0.0


#define NPC_ANI_IDLE				4.0
#define NPC_ANI_MADNESS				4.0
#define NPC_ANI_DEATH_HEADSHOT			0.0
#define NPC_ANI_DEATH_NORMAL_SIMPLE 		0.0
#define NPC_ANI_DEATH_NORMAL_BACK		0.0
#define NPC_ANI_DEATH_NORMAL_FORWARD 		0.0
#define NPC_ANI_DEATH_NORMAL_SPECIAL 		0.0
#define NPC_ANI_ATTACKED			6.0
#define NPC_ANI_RUN				6.0
#define NPC_ANI_WALK				5.0
#define NPC_ANI_JUMP				6.0
#define NPC_EVENT				1.0


#define NPC_ATTACK 				55.0
#define NPC_ANI_ATTACK				8.0
#define NPC_ATTACK_RELOADING			3.36666666666
#define NPC_ATTACK_RELOADING_WAITTIME		3.8


new g_class_modelindex
new g_class_pmodel[164] = "models/dione/nrs_dione.mdl"

#define UPDATE_TIME	0.1
#define ENTITY_CLASS	"env_dione_tasker"
new const npc_attack_sound[] = "npc_dione/zbs_attack_bite.wav"
new const npc_attackSwing_sound[] = "npc_dione/zbs_attack_swing.wav"


stock zombie_sound_precache()
{
	engfunc(EngFunc_PrecacheSound, npc_attack_sound)
	engfunc(EngFunc_PrecacheSound, npc_attackSwing_sound)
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


new Last_Dione, g_npc_id, g_Created_Npc = 0, waitPointer, cvar_ability_chanse, g_ability_chanse, cvar_ability_radius, Float:g_ability_radius, cvar_ability_power, Float:g_ability_power, g_npc_ids[550], bool:free_ability[550], Float:g_ability_dmgtime[550]
new Float:g_ability_time[550], bool:g_berserker[550], Float:global_spell_cooldown[550]

new cvar_ability_roll, g_ability_roll, Float:g_rollIN_time[550], Float:g_rollOUT_time[550], bool:g_ent_rolling[550], Float:maxOrigin[550][3], Float:g_extraOUTROLL[550]

public plugin_init() 
{         
	register_plugin("CSO : NPC Dione","1.1","Good_Hash")
	register_clcmd("say /skill", "dione_do_skill") 
	register_clcmd("say /roll", "dione_do_roll") 
	cvar_ability_chanse = register_cvar("dione_ability_chanse", "30")
	cvar_ability_radius = register_cvar("dione_ability_radius", "350.0")
	cvar_ability_power = register_cvar("dione_ability_power", "75.0")
	cvar_ability_roll = register_cvar("dione_ability_roll", "30")
	
	g_ability_chanse = 30
	g_ability_radius = 350.0
	g_ability_power = 75.0
	g_ability_roll = 30
	
	waitPointer = get_cvar_pointer("nrs_survival_starttime")
	if ( waitPointer ) set_task(2.0, "check_cvars")
	else set_task( random_float(2.0,4.0), "checkTimeleft" );
}

public dione_do_skill(id)
{
	Cast_Swing(Last_Dione)
}
public dione_do_roll(id)
{
	Cast_Roll(Last_Dione)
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

public event_npc_damage_start(ent)
{
	if ( get_npc_id(ent) != g_npc_id )
		return
	emit_sound(ent, CHAN_AUTO, npc_attack_sound, 0.8, ATTN_NORM, 0, PITCH_NORM)
	global_spell_cooldown[ent] = get_gametime()+NPC_ATTACK_RELOADING_WAITTIME
}


public event_gamestarted()
{
	g_ability_chanse = get_pcvar_num(cvar_ability_chanse)
	if ( g_ability_chanse > 100 ) g_ability_chanse = 100
	
	g_ability_roll = get_pcvar_num(cvar_ability_roll)
	if ( g_ability_roll > 100 ) g_ability_roll = 100
	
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
		
	new i,ent, Float:fOrigin[3];
	
	for ( i = 0; i < g_Created_Npc; i++ )
	{
		ent = g_npc_ids[i]
		
		if ( !pev_valid(ent) || !is_nrs_npc(ent) || ( get_npc_id(ent) != g_npc_id ) )
			continue
		
		if ( g_berserker[ent] )
		{
			pev(ent, pev_origin, fOrigin)
			Colored_Aura(fOrigin, 15, 150, 0, 0, 2)
		}
		
		if ( global_spell_cooldown[ent] )
		{
			if ( global_spell_cooldown[ent] > get_gametime() )
			{
				continue
			}
			else
			if ( global_spell_cooldown[ent] <= get_gametime() )
			{
				global_spell_cooldown[ent] = 0.0
			}
		}
		
		if ( g_rollIN_time[ent] && g_rollIN_time[ent] <= get_gametime() )
		{
			npc_set_animation(ent,14, 0.033333)
			new i, Float:fOrigin[3], Float:tempOrigin[3], Float:tempMaxDist
			
			pev(ent, pev_origin, fOrigin)
			tempMaxDist = maxOrigin[ent][0] = maxOrigin[ent][1] = maxOrigin[ent][2] = 0.0
			
			for ( i = 1; i < get_maxplayers(); i++ )
			{
				if ( is_user_alive(i) )
				{
					pev(i, pev_origin, tempOrigin)
					if ( vector_distance(fOrigin, tempOrigin) >= tempMaxDist )
						maxOrigin[ent] = tempOrigin
				}
			}
			npc_set_move(ent, 600.0,maxOrigin[ent][0], maxOrigin[ent][1], maxOrigin[ent][2])
			g_ent_rolling[ent] = true
			g_extraOUTROLL[ent] = get_gametime() + 5.0
			g_rollIN_time[ent] = 0.0
		}
		
		if ( g_extraOUTROLL[ent] && g_extraOUTROLL[ent] <= get_gametime() )
		{
			g_rollOUT_time[ent] = get_gametime() + 1.7
			npc_set_animation(ent,15, 0.03333)//npc_set_animation(ent,15, 1.7)
			npc_reset_move(ent)
			g_extraOUTROLL[ent] = 0.0
			g_ent_rolling[ent] = false
		}
		
		if ( g_rollOUT_time[ent] && g_rollOUT_time[ent] <= get_gametime() )
		{
			g_rollOUT_time[ent] = 0.0
			Ability_Reload(ent)
			set_npc_events(ent, EVENT_AGRESSION)
			npc_reset_move(ent)
			npc_reset_move(ent)
		}
		
		if ( g_ent_rolling[ent] )
		{
			new Float:fOrigin[3]
			pev(ent, pev_origin, fOrigin)
			npc_take_aoe_damage(ent, 130.0, 100.0)
			npc_do_aoe_damage(ent, 130.0, 14.0)
			npc_set_animation(ent,14, 1.033333)
			
			if ( vector_distance(maxOrigin[ent], fOrigin) <= 100.0 )
			{
				g_ent_rolling[ent] = false
				npc_reset_move(ent)
				g_rollOUT_time[ent] = get_gametime() + 1.7
				npc_set_animation(ent,15, 1.7)
			}
		}
		
		if ( g_ability_dmgtime[ent] && g_ability_dmgtime[ent] <= get_gametime() )
		{
			emit_sound(ent, CHAN_AUTO, npc_attackSwing_sound, 1.0, ATTN_NORM, 0, PITCH_NORM)
			npc_take_aoe_damage(ent, g_ability_radius, g_ability_power)
			npc_do_aoe_damage(ent, g_ability_radius, g_ability_power)
			
			g_ability_dmgtime[ent] = 0.0
		}
		if ( g_ability_time[ent] && g_ability_time[ent] <= get_gametime() )
		{
			Ability_Reload(ent)
			g_ability_time[ent] = 0.0
			set_npc_events(ent, EVENT_AGRESSION)
			
		}
		else
		{
			switch(random_num(0,1))
			{
				case 0 : if ( Ability_Casting_Check(ent) && random_num(1,100) >= 100-g_ability_chanse && Check_Entity_Near(ent) ) Cast_Swing(ent)
				case 1 : if ( Ability_Casting_Check(ent) && random_num(1,100) >= 100-g_ability_roll ) Cast_Roll(ent)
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
	
	if ( g_Created_Npc > 0 ) g_Created_Npc--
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
		npc_set_attack_delay(ent, 0.5)
		set_npc_boss(ent, HEALTHBAR_NONE, 100)
    
		g_npc_ids[g_Created_Npc] = ent;
		g_berserker[ent] = false
		free_ability[ent] = true
		g_Created_Npc += 1;
		
		set_npc_events(ent, EVENT_AGRESSION)
		Last_Dione = ent
	}
}




public event_npc_damage(ent, victim, Float:damage)
{
	if ( pev_valid(ent) )
		if ( get_npc_id(ent) == g_npc_id  )
		{
			if ( pev(ent, pev_health) <= get_npc_data(g_npc_id, DATA_HEALTH)*0.5 )
			if ( !g_berserker[ent] )
			{
				npc_set_berserker(ent, 1)
				g_berserker[ent] = true
			}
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
		
		// New! Set Size!
		set_npc_data(g_npc_id, DATA_MIN_MAX_XY_MIN, -60.0)
		set_npc_data(g_npc_id, DATA_MIN_MAX_XY_MAX, 50.0)
		set_npc_data(g_npc_id, DATA_MIN_MAX_Z_MIN, -30.0)
		set_npc_data(g_npc_id, DATA_MIN_MAX_Z_MAX, 60.0)

		
		// Attack Custom
		set_npc_data(g_npc_id, DATA_ATTACK_DISTANCE, 300.0)
		
		set_npc_model(g_npc_id, g_class_pmodel)
	}
	
	zombie_sound_precache()
}



Cast_Swing(ent)
{
	if ( Ability_Use(ent) )
	{
		
		new Float:timer = 3.53333333 // time for casting
		g_ability_time[ent] = get_gametime()+timer
		g_ability_dmgtime[ent] = get_gametime()+0.63333333
		
		set_npc_events(ent, EVENT_CUSTOM)
		npc_set_animation(ent,7, timer)
		
		//global_spell_cooldown[ent] = get_gametime()+gcd
	}
}

Cast_Roll(ent)
{
	if ( Ability_Use(ent) )
	{
		
		new Float:timer = 0.9 // time for casting
		g_rollIN_time[ent] = get_gametime()+timer
		
		set_npc_events(ent, EVENT_CUSTOM)
		npc_set_animation(ent,13, timer)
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

stock Check_Entity_Near(ent)
{
	new enemy;
	for (enemy=1; enemy<32; enemy++)
	{
		if ((1 <= enemy <= 32) && is_user_alive(enemy))
		{
			if (fm_entity_range(ent, enemy) <= g_ability_radius)
			{
				return true
			}
		}
	}
	return false
}
