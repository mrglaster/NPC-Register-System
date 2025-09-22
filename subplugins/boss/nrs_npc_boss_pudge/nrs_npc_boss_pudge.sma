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

#define	CLASS_NAME				"npc_pudge_boss"
#define	CLASS_TIP				"Pudge Zombie ( BOSS )"
#define NPC_HEALTH 				125000.0
#define NPC_SPEED 				240.0
#define NPC_GRAVITY 				1.5
#define NPC_ATTACK 				150.0
#define NPC_DEFENCE 				1.0
#define NPC_HEDEFENCE 				0.0
#define NPC_HITSPEED 				0.0
#define NPC_HITDELAY				0.0
#define NPC_REGENDLY				0.0
#define NPC_HITREGENDLY				0.0
#define NPC_KNOCKBACK				0.0
#define NPC_ANI_DEATH_HEADSHOT			117.0
#define NPC_ANI_DEATH_NORMAL_SIMPLE 		114.0
#define NPC_ANI_DEATH_NORMAL_BACK		120.0
#define NPC_ANI_DEATH_NORMAL_FORWARD 		122.0
#define NPC_ANI_DEATH_NORMAL_SPECIAL 		116.0
#define NPC_ANI_ATTACKED			107.0
#define NPC_ANI_IDLE				1.0
#define NPC_ANI_MADNESS				1.0
#define NPC_ANI_ATTACK				84.0
#define NPC_ANI_CASTING				76.0
#define NPC_ANI_RUN				4.0
#define NPC_ANI_WALK				3.0
#define NPC_ANI_JUMP				6.0
#define NPC_EVENT				0.0
#define NPC_ATTACK_RELOADING			3.0
#define NPC_ATTACK_RELOADING_WAITTIME		2.5


new g_class_modelindex
new g_class_pmodel[164] = "models/player/nrs_boss_necro/nrs_boss_necro.mdl"
new g_boss_sprite

new const npc_pain[][] = {
	"npc_boss_pudge/Tank_Pain_01.wav",
	"npc_boss_pudge/Tank_Pain_02.wav",
	"npc_boss_pudge/Tank_Pain_03.wav",
	"npc_boss_pudge/Tank_Pain_04.wav",
	"npc_boss_pudge/Tank_Pain_05.wav",
	"npc_boss_pudge/Tank_Pain_06.wav",
	"npc_boss_pudge/Tank_Pain_07.wav"
}

new const spell_stump[] = "npc_boss_pudge/stumper.wav"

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


new g_npc_id, g_assist[33], Float:g_got_damage[516], g_angry[516]

public plugin_init() 
{         
	register_plugin("L4D : NPC Tank Zombie","1.0","Good_Hash")
}



public event_npc_death(dead_ent, killer)
{
	if ( !pev_valid(dead_ent) || ( get_npc_id(dead_ent) != g_npc_id ))
		return;
	#if defined WAR3FT_SUPPORT
		new to_give = 5000
		for (new i=1; i<33; ++i)
			if ( is_user_alive(i) && g_assist[i] >= 1000)
			{
				change_user_xp(i, to_give)
				ChatColor(i, "!gЗа убйиство Босса !r+%i!g опыта!", to_give)
			}
	#endif
}
	
public event_npc_init(ent)
{
	if ( !pev_valid(ent) )
		return;
	if ( get_npc_id(ent) == g_npc_id )
	{
		set_npc_boss(ent, true)
		set_npc_events(ent, EVENT_AGRESSION)
	}
}

public event_missile_catch(ent, owner, target)
{
	if ( !pev_valid(ent) )
		return;
		
	if ( get_npc_id(owner) != g_npc_id )
		return
	
	if ( is_user_alive(target) )
	{
		npc_do_drag(owner, target)
		npc_do_damage(ent, ent, 9999.99)
	}
}

public event_hook_catch(ent, target, Float:distance)
{
	if ( get_npc_id(ent) != g_npc_id )
		return
	
	if ( is_user_alive(target) && distance <= 70.0 )
	{
		npc_do_dragend(ent)
	}
}


public event_npc_damage(ent, attacker, Float:damage)
{
	if ( !pev_valid(ent) )
		return;
	if ( get_npc_id(ent) != g_npc_id )
		return
		
	g_assist[attacker] += floatround(damage);
	g_got_damage[ent] += damage;
	emit_sound(ent, CHAN_AUTO, npc_pain[random_num(0, charsmax(npc_pain))], 1.0, ATTN_NORM, 0, PITCH_NORM)
	
	new Float:fOrigin[3]
	if ( g_angry[ent] >= 2 )
	{
		pev(ent, pev_origin, fOrigin)
		npc_timecall( ent, fOrigin, get_npc_classname_id("npc_hook_missike"), 1, 10 )//npc_do_drag(ent, attacker)
		g_angry[ent] = 0;
	}
	
	if ( g_got_damage[ent] >= 5000.0 )
	{
		emit_sound(ent, CHAN_AUTO, spell_stump, 1.0, ATTN_NORM, 0, PITCH_NORM)
		new i, Float:f_enemyOrigin[3];
		pev(ent, pev_origin, fOrigin)
		boss_beacon(fOrigin);
		
		for ( i=1; i<33; ++i )
			if ( is_user_alive(i) )
			{
				pev(i, pev_origin, f_enemyOrigin);
				if ( get_distance_f(fOrigin, f_enemyOrigin) < 550.0 )
					npc_do_damage(ent, i, 115.0)
			}
		g_got_damage[ent] = 0.0;
		g_angry[ent] += 1;
	}
}

public boss_beacon(Float:fOrigin[3])
{
	static origin[3]
	FVecIVec(fOrigin, origin);
	message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
	write_byte(TE_BEAMCYLINDER)
	write_coord(origin[0])
	write_coord(origin[1])
	write_coord(origin[2]-20)
	write_coord(origin[0])    
	write_coord(origin[1])    
	write_coord(origin[2]+530)
	write_short(g_boss_sprite)
	write_byte(0) // startframe
	write_byte(0) // framerate
	write_byte(4) // life
	write_byte(90) // width
	write_byte(3) // noise
	write_byte(0) // red
	write_byte(100) // green
	write_byte(200) // blue
	write_byte(200) // brightness
	write_byte(0) // speed
	message_end()
}  


public plugin_precache()
{
	g_class_modelindex = precache_model(g_class_pmodel);
	
	new i;
	for(i = 0; i < sizeof(npc_pain); i++)
		engfunc(EngFunc_PrecacheSound, npc_pain[i])
	engfunc(EngFunc_PrecacheSound, spell_stump)
	g_boss_sprite = precache_model("sprites/shockwave.spr")
	
	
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
