#include <amxmodx>
#include <hamsandwich>
#include <fakemeta_util>
#include <engine>
#include <nrs_main>
#include <nrs_const>


#define	CLASS_NAME				"npc_cso_juggernaut"
#define	CLASS_TIP				"CSO Juggernaut( Mini-Boss )"
#define NPC_HEALTH 				8000.0
#define NPC_SPEED 				220.0
#define NPC_GRAVITY 				0.5
#define NPC_KNOCKBACK				0.0


#define NPC_ANI_IDLE				1.0
#define NPC_ANI_MADNESS				75.0
#define NPC_ANI_DEATH_HEADSHOT			104.0
#define NPC_ANI_DEATH_NORMAL_SIMPLE 		102.0
#define NPC_ANI_DEATH_NORMAL_BACK		107.0
#define NPC_ANI_DEATH_NORMAL_FORWARD 		109.0
#define NPC_ANI_DEATH_NORMAL_SPECIAL 		105.0
#define NPC_ANI_ATTACKED			6.0
#define NPC_ANI_RUN				4.0
#define NPC_ANI_WALK				3.0
#define NPC_ANI_JUMP				6.0
#define NPC_EVENT				1.0


#define NPC_ATTACK 				64.0
#define NPC_ANI_ATTACK				76.0
#define NPC_ATTACK_RELOADING			1.033333333
#define NPC_ATTACK_RELOADING_WAITTIME		2.456



new g_class_modelindex
new g_class_pmodel[164] = "models/player/nrs_cso_juggernaut/nrs_cso_juggernaut.mdl"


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


new g_npc_id, g_berserker[550]
new BossSpriteHp[] = "sprites/npc/juggernaut_bar_fix2.spr"

public plugin_init() 
{         
	register_plugin("CSO : NPC Jugernaut Mini-Boss","1.0","Good_Hash")
}



public event_npc_death(dead_ent, killer)
{
	if ( !pev_valid(dead_ent) || ( get_npc_id(dead_ent) != g_npc_id ))
		return;
	
	emit_sound(dead_ent, CHAN_AUTO, zombie_death[random_num(0, charsmax(zombie_death))], 0.8, ATTN_NORM, 0, PITCH_NORM)
}
	
public event_npc_init(ent)
{
	if ( !pev_valid(ent) )
		return;
	if ( get_npc_id(ent) == g_npc_id )
	{
		set_npc_boss(ent, BossSpriteHp, 39)
		//set_npc_boss(ent, HEALTHBAR_NONE, 100)
		set_npc_events(ent, EVENT_AGRESSION)
	}
}

public event_npc_damage(ent, victim, Float:damage)
	if ( pev_valid(ent) )
		if ( get_npc_id(ent) == g_npc_id )
		{
			if ( pev(ent, pev_health) <= get_npc_data(g_npc_id, DATA_HEALTH)*0.5 )
			if ( !g_berserker[ent] )
			{
				npc_set_berserker(ent, 1)
				g_berserker[ent] = true
			}
			emit_sound(victim, CHAN_AUTO, zombie_pain[random_num(0, charsmax(zombie_pain))], damage > 50.0 ? 1.0 : 0.8, ATTN_NORM, 0, PITCH_NORM)
		}

public plugin_precache()
{
	g_class_modelindex = precache_model(g_class_pmodel);
	precache_model(BossSpriteHp)
	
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
		set_npc_data(g_npc_id, DATA_MADANI_ATTACK_TIME, 1.367)
		set_npc_data(g_npc_id, DATA_MADANI_ATTACK_WAIT, 1.7)
		set_npc_data(g_npc_id, DATA_MADANI_IDLE, NPC_ANI_IDLE)
		set_npc_data(g_npc_id, DATA_MADANI_WALK, NPC_ANI_RUN)
		set_npc_data(g_npc_id, DATA_MADANI_RUN, NPC_ANI_RUN)
		
		
		// New! Set Size!
		set_npc_data(g_npc_id, DATA_MIN_MAX_XY_MIN, -30.0)
		set_npc_data(g_npc_id, DATA_MIN_MAX_XY_MAX, 40.0)
		set_npc_data(g_npc_id, DATA_MIN_MAX_Z_MIN, -30.0)
		set_npc_data(g_npc_id, DATA_MIN_MAX_Z_MAX, 100.0)
		
		set_npc_model(g_npc_id, g_class_pmodel)
	}
	
	zombie_sound_precache()
}
