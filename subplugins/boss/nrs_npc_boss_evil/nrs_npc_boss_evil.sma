#include <amxmodx>
#include <hamsandwich>
#include <fakemeta_util>
#include <engine>
#include <nrs_main>
#include <nrs_const>

//#define WAR3FT_SUPPORT	1

#if defined WAR3FT_SUPPORT
#include <la2a>
#endif

#define	CLASS_NAME				"npc_evil_boss"
#define	CLASS_TIP				"Demon Zhdyik"
#define NPC_HEALTH 				100000.0
#define NPC_SPEED 				260.0
#define NPC_GRAVITY 				250.5
#define NPC_ATTACK 				85.0
#define NPC_DEFENCE 				1.0
#define NPC_HEDEFENCE 				0.0
#define NPC_HITSPEED 				0.0
#define NPC_HITDELAY				0.0
#define NPC_REGENDLY				0.0
#define NPC_HITREGENDLY				0.0
#define NPC_KNOCKBACK				0.0
#define NPC_ANI_DEATH_HEADSHOT			101.0
#define NPC_ANI_DEATH_NORMAL_SIMPLE 		101.0
#define NPC_ANI_DEATH_NORMAL_BACK		101.0
#define NPC_ANI_DEATH_NORMAL_FORWARD 		101.0
#define NPC_ANI_DEATH_NORMAL_SPECIAL 		101.0
#define NPC_ANI_ATTACKED			99.0
#define NPC_ANI_IDLE				1.0
#define NPC_ANI_MADNESS				75.0
#define NPC_ANI_ATTACK				74.0
#define NPC_ANI_RUN				4.0
#define NPC_ANI_WALK				3.0
#define NPC_ANI_JUMP				8.0
#define NPC_EVENT				0.0
#define NPC_ATTACK_RELOADING			2.0
#define NPC_ATTACK_RELOADING_WAITTIME		1.8

#define SUPER_SPELL				59

new g_class_modelindex
new g_class_pmodel[164] = "models/player/nrs_boss_evil/nrs_boss_evil.mdl"


new const npc_pain[][] = {
	"npc_boss_evil/zombi_hurt_01.wav",
	"npc_boss_evil/zombi_hurt_02.wav"
}

new const npc_magic[] = {
	"npc_boss_evil/zombi_pressure.wav"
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


new g_npc_id, g_assist[33], Float:g_got_damage[516], g_angry[516], g_boss_sprite

public plugin_init() 
{         
	register_plugin("NRS : NPC Evil Zombie","1.0","Good_Hash")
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



public event_npc_damage(ent, attacker, Float:damage)
{
	if ( !pev_valid(ent) )
		return;
	if ( get_npc_id(ent) != g_npc_id )
		return
		
	g_assist[attacker] += floatround(damage);
	g_got_damage[ent] += damage;
	emit_sound(ent, CHAN_AUTO, npc_pain[random_num(0, charsmax(npc_pain))], 1.0, ATTN_NORM, 0, PITCH_NORM)
	
	
	if ( g_angry[ent] >= 2 )
	{
		set_task(0.1, "create_minion", 501,_,_,"a",5)
		
		g_angry[ent] = 0;
	}
	
	if ( g_got_damage[ent] >= 3500.0 )
	{
		emit_sound(ent, CHAN_AUTO, npc_magic, 1.0, ATTN_NORM, 0, PITCH_NORM)
		set_npc_events(ent, EVENT_CUSTOM)
		set_task(2.5, "Magic_Strike", ent+500)
		g_got_damage[ent] = 0.0;
		g_angry[ent] += 1;
	}
}

public event_npc_reset()
{
	new i
	for ( i=1; i<516; ++i)
	{
		if(task_exists(500+i))
			remove_task(500+i)
		if(task_exists(501+i))
			remove_task(501+i)
	}
}


public create_minion(ent)
{
	ent -= 500
	if ( !pev_valid(ent) )
	{
		remove_task(ent+501)
		return
	}
		
	new Float:fOrigin[3]
	pev(ent, pev_origin, fOrigin)
	create_npc(fOrigin, get_npc_classname_id("npc_spider") )
}

public Magic_Strike(ent)
{
	ent -= 500
	if ( !pev_valid(ent) )
		return
		
	set_npc_events(ent, EVENT_AGRESSION)
	
	new i, Float:fOrigin[3], Float:f_enemyOrigin[3];
	pev(ent, pev_origin, fOrigin)
	new life = 4, width = 60, speed = 4;
	create_blast_circle( fOrigin, life, width, speed, 255, 255, 10 )
	//boss_beacon(fOrigin);
		
	for ( i=1; i<33; ++i )
		if ( is_user_alive(i) )
		{
			pev(i, pev_origin, f_enemyOrigin);
			if ( get_distance_f(fOrigin, f_enemyOrigin) < 450.0 )
				npc_do_damage(ent, i, 55.0)
		}
}

public create_blast_circle( Float:fOrigin[ 3 ], life, width, speed, red, green, blue )
{
	
	new iColor[3];
	
	iColor[ 2 ] = blue
	iColor[ 1 ] = green
	iColor[ 0 ] = red
	
	engfunc( EngFunc_MessageBegin, MSG_BROADCAST, SVC_TEMPENTITY, fOrigin )
	write_byte( TE_BEAMCYLINDER )
	engfunc( EngFunc_WriteCoord, fOrigin[ 0 ] )
	engfunc( EngFunc_WriteCoord, fOrigin[ 1 ] )
	engfunc( EngFunc_WriteCoord, fOrigin[ 2 ]-20.0 )
	engfunc( EngFunc_WriteCoord, fOrigin[ 0 ] )
	engfunc( EngFunc_WriteCoord, fOrigin[ 1 ] )
	engfunc( EngFunc_WriteCoord, fOrigin[ 2 ] + 530.0 )
	write_short( g_boss_sprite )
	write_byte( 0 )// starting frame
	write_byte( 1 )
	write_byte( life )// life in 0.1's
	write_byte( width )// line width in 0.1's
	write_byte( 1 )
	write_byte( iColor[ 0 ] )
	write_byte( iColor[ 1 ] )
	write_byte( iColor[ 2 ] )
	write_byte( 128 )
	write_byte( speed )// scroll speed in 0.1's
	message_end()
}


/*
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
}  */


public plugin_precache()
{
	g_class_modelindex = precache_model(g_class_pmodel);
	
	g_npc_id = register_npc(CLASS_NAME, CLASS_TIP)
	
	
	new i;
	for(i = 0; i < sizeof(npc_pain); i++)
		engfunc(EngFunc_PrecacheSound, npc_pain[i])
	engfunc(EngFunc_PrecacheSound, npc_magic)
	g_boss_sprite = precache_model("sprites/shockwave.spr")
	
	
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
		
		set_npc_model(g_npc_id, g_class_pmodel)
	}
}
