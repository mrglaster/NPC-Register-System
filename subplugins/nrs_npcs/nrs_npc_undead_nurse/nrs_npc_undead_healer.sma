#include <amxmodx>
#include <hamsandwich>
#include <fakemeta_util>
#include <engine>
#include <nrs_main>
#include <nrs_const>

#define WAR3FT_SUPPORT	1

#if defined WAR3FT_SUPPORT
#include <la2a>
#endif

#define	CLASS_NAME				"npc_witch_healer"
#define	CLASS_TIP				"Witch Healer ( For War3ft undead ONLY )"
#define NPC_HEALTH 				550.0
#define NPC_SPEED 				300.0
#define NPC_GRAVITY 				1.5
#define NPC_ATTACK 				15.0
#define NPC_DEFENCE 				1.0
#define NPC_HEDEFENCE 				0.0
#define NPC_HITSPEED 				0.0
#define NPC_HITDELAY				0.0
#define NPC_REGENDLY				0.0
#define NPC_HITREGENDLY				0.0
#define NPC_KNOCKBACK				1.0
#define NPC_ANI_DEATH_HEADSHOT			104.0
#define NPC_ANI_DEATH_NORMAL_SIMPLE 		101.0
#define NPC_ANI_DEATH_NORMAL_BACK		107.0
#define NPC_ANI_DEATH_NORMAL_FORWARD 		109.0
#define NPC_ANI_DEATH_NORMAL_SPECIAL 		103.0
#define NPC_ANI_ATTACKED			100.0
#define NPC_ANI_IDLE				1.0
#define NPC_ANI_MADNESS				2.0
#define NPC_ANI_ATTACK				76.0
#define NPC_ANI_RUN				3.0
#define NPC_ANI_WALK				3.0
#define NPC_ANI_JUMP				6.0
#define NPC_EVENT				0.0
#define NPC_ATTACK_RELOADING			3.0
#define NPC_ATTACK_RELOADING_WAITTIME		1.0
#define NPC_ANI_CASTING				75.0


new g_class_modelindex
new g_class_pmodel[164] = "models/player/nrs_undead_nurse/nrs_undead_nurse.mdl"
new g_mana[516], MAX_MANA = 100, CASTING_MANA = 30;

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


new g_npc_id, Float:g_Place[33][3]

public plugin_init() 
{         
	register_plugin("L4D : NPC Undead nurse","1.0","Good_Hash")
}



public event_npc_death(dead_ent, killer)
{
	if ( !pev_valid(dead_ent) || ( get_npc_id(dead_ent) != g_npc_id ))
		return;
}
	
public event_npc_init(ent)
{
	if ( !pev_valid(ent) )
		return;
	if ( get_npc_id(ent) == g_npc_id )
	{
		set_rendering(ent,kRenderFxGlowShell,0,150,0,kRenderNormal,0)
		set_npc_events(ent, EVENT_SUPPORT)//EVENT_ZOMBIE_VOID)
		g_mana[ent] = MAX_MANA;
		set_task(1.0, "mana_regeneration", ent+5017)
		set_task(1.0, "npc_put_to_owner", ent)
	}
}

public npc_put_to_owner2(ent)
	if ( pev_valid(ent) )
		set_pev(ent, pev_origin, g_Place[pev(ent,pev_owner)])
	
public npc_put_to_owner(ent)
{
	if(!pev_valid(ent))
		return
		
	new owner = pev(ent, pev_owner)
	if ( is_user_alive(owner) )
	{
		pev(owner, pev_origin, g_Place[owner])
		set_task(1.0, "npc_put_to_owner2", ent)
	}
	else
		set_task(2.0, "npc_put_to_owner", ent)
}


public event_npc_casting_range(npc_id, owner_id, Float:distance)
{
	#if defined WAR3FT_SUPPORT
		if ( !task_exists(npc_id + 5016 ) && get_user_mhealth(owner_id) > get_user_health(owner_id) )
		{
			set_npc_events(npc_id, -1.0)
			set_rendering(npc_id,kRenderFxGlowShell,0,0,150,kRenderNormal,0)
			set_task(1.5, "end_casting", npc_id + 5016)
		}
	#endif
}

public event_npc_casting_outrange(ent)
	task_exists(ent+5016)?remove_task(ent+5016):0


public mana_regeneration(ent)
{
	ent -= 5017;
	if ( !pev_valid(ent) )
		return
	if ( g_mana[ent] < MAX_MANA ) g_mana[ent] += 1;
	if ( g_mana[ent] >= CASTING_MANA )
		set_npc_events(ent, EVENT_SUPPORT)
	set_task(1.0, "mana_regeneration", ent+5017)
}


public end_casting(ent)
{
	ent -= 5016
	if ( !pev_valid(ent) )
		return
	
	new Float:Health_, Float:Max_Health_, client
	new Float:tmp, Float:dist = 250.0; 
	new ent_team = get_user_team(pev(ent, pev_owner) )
	
	set_rendering(ent,kRenderFxGlowShell,0,150,0,kRenderNormal,0)
	
	for( client = 1; client <= 33; client++ ) 
	{
		if ( !is_user_alive(client) )	 continue; 
		if( !fm_is_ent_visible(ent, client) ) continue; 
		if ( get_user_team(client) != ent_team ) continue	
		
		tmp = fm_entity_range(ent, client); 
		
		if( tmp < dist ) 
		{ 
			pev(client, pev_health,Health_);
			Max_Health_ = float(get_user_mhealth(client));
			Health_ = Health_ + 30.0 >  Max_Health_ ? Max_Health_ : Health_ + 30.0;
			set_pev(client, pev_health, Health_)
			g_mana[ent] -= CASTING_MANA;
			if ( g_mana[ent] <= 0 )
			{
				set_rendering(ent,kRenderFxGlowShell,150,0,0,kRenderNormal,0)
				set_npc_events(ent, EVENT_AGRESSION)
				return;
			}
		} 
	} 
	set_npc_events(ent, EVENT_SUPPORT)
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
		set_npc_data(g_npc_id, DATA_DEFENCE, NPC_DEFENCE)
		set_npc_data(g_npc_id, DATA_HEDEFENCE, NPC_HEDEFENCE)
		set_npc_data(g_npc_id, DATA_HITSPEED, NPC_HITSPEED)
		set_npc_data(g_npc_id, DATA_HITDELAY, NPC_HITDELAY)
		set_npc_data(g_npc_id, DATA_REGENDLY, NPC_REGENDLY)
		set_npc_data(g_npc_id, DATA_HITREGENDLY, NPC_HITREGENDLY)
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
		set_npc_data(g_npc_id, DATA_ANI_RUN, NPC_ANI_RUN)
		set_npc_data(g_npc_id, DATA_ANI_WALK, NPC_ANI_WALK)
		set_npc_data(g_npc_id, DATA_EVENT, NPC_EVENT)
		set_npc_data(g_npc_id, DATA_ATTACK_RELOADING, NPC_ATTACK_RELOADING)
		set_npc_data(g_npc_id, DATA_MODEL_INDEX, float(g_class_modelindex))
		set_npc_data(g_npc_id, DATA_ATTACK_WAITTIME, NPC_ATTACK_RELOADING_WAITTIME)
		set_npc_data(g_npc_id, DATA_ANI_CASTING, NPC_ANI_CASTING);
		
		set_npc_model(g_npc_id, g_class_pmodel)
	}
}
