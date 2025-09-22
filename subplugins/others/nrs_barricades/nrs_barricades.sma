#include <amxmodx>
#include <cstrike>
#include <fakemeta_util>
#include <engine>
#include <nrs_main>
#include <nrs_const>

#define WAR3FT_SUPPORT	1

#if defined WAR3FT_SUPPORT
#include <la2a>
#endif

#define	CLASS_NAME				"npc_barricade"
#define	CLASS_TIP				"Barricade ( 1 )"
#define NPC_HEALTH 				5000.0
#define NPC_SPEED 				0.0
#define NPC_GRAVITY 				250.5
#define NPC_ATTACK 				0.0
#define NPC_EVENT				0.0


new g_class_modelindex
new g_class_pmodel[164] = "models/nrs_builder/snow_sandbags.mdl"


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


new g_npc_id
new Float:b_min[3] = {-36.0, -36.0, -36.0} 
new Float:b_max[3] = {36.0, 36.0, 36.0} 

public plugin_init() 
{         
	register_plugin("NRS:Builder :: Barricades","1.0","Good_Hash")
}


	
public event_npc_init(ent)
{
	if ( !pev_valid(ent) )
		return;
	if ( get_npc_id(ent) == g_npc_id )
	{
		entity_set_size(ent, b_min, b_max)
	}
}


public event_npc_damage(npc_id, attacker_id, Float:damage)
{
	if ( !pev_valid(npc_id) || ( get_npc_id(npc_id) != g_npc_id ))
		return;
	if ( is_user_alive(attacker_id) )
	{
		cs_set_user_money(attacker_id, cs_get_user_money(attacker_id) + floatround(damage) )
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
		set_npc_data(g_npc_id, DATA_EVENT, EVENT_SLEEP)
		set_npc_data(g_npc_id, DATA_MODEL_INDEX, float(g_class_modelindex))
		set_npc_data(g_npc_id, DATA_MATERIAL, MATERIAL_VECHILE)
		
		
		// New! Set Size!
		set_npc_data(g_npc_id, DATA_MIN_MAX_XY_MIN, -36.0)
		set_npc_data(g_npc_id, DATA_MIN_MAX_XY_MAX, 36.0)
		set_npc_data(g_npc_id, DATA_MIN_MAX_Z_MIN, -36.0)
		set_npc_data(g_npc_id, DATA_MIN_MAX_Z_MAX, 36.0)
		
		
		set_npc_model(g_npc_id, g_class_pmodel)
	}
}
