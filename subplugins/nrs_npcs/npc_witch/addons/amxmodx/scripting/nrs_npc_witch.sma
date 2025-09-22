#include <amxmodx>
#include <hamsandwich>
#include <fakemeta_util>
#tryinclude <cstrike>
#include <engine>
#include <nrs_main>
#include <nrs_const>


//#define WAR3FT_SUPPORT	1
#define MAX_WITCH	3

#if defined WAR3FT_SUPPORT
#include <la2a>
#endif


#define	CLASS_NAME				"npc_witch"
#define	CLASS_TIP				"Witch ( Mini Boss )"
#define NPC_HEALTH 				1500.0
#define NPC_SPEED 				370.0
#define NPC_GRAVITY 				2.5
#define NPC_ATTACK 				145.0
#define NPC_DEFENCE 				1.0
#define NPC_HEDEFENCE 				0.0
#define NPC_HITSPEED 				0.0
#define NPC_HITDELAY				0.0
#define NPC_REGENDLY				0.0
#define NPC_HITREGENDLY				0.0
#define NPC_KNOCKBACK				0.0
#define NPC_ANI_DEATH_HEADSHOT			130.0
#define NPC_ANI_DEATH_NORMAL_SIMPLE 		127.0
#define NPC_ANI_DEATH_NORMAL_BACK		133.0
#define NPC_ANI_DEATH_NORMAL_FORWARD 		135.0
#define NPC_ANI_DEATH_NORMAL_SPECIAL 		129.0
#define NPC_ANI_ATTACKED			126.0
#define NPC_ANI_IDLE				0.0
#define NPC_ANI_MADNESS				79.0
#define NPC_ANI_ATTACK				84.0
#define NPC_ANI_RUN				3.0
#define NPC_ANI_WALK				2.0
#define NPC_ANI_JUMP				5.0
#define NPC_EVENT				0.0
#define NPC_ATTACK_RELOADING			0.37
#define NPC_ATTACK_RELOADING_WAITTIME		2.4

new g_class_modelindex
new g_class_pmodel[164] = "models/player/madgaming_zwitch/madgaming_zwitch.mdl"
new const witch_cry[][] = {
	"npc_witch/female_cry_1.wav",
	"npc_witch/female_cry_2.wav",
	"npc_witch/female_cry_3.wav"
}

new const witch_death[][] = {
	"npc_witch/female_death_1.wav",	
	"npc_witch/headshot_death_1.wav",
	"npc_witch/headshot_death_2.wav",
	"npc_witch/headshot_death_3.wav"
}

new const witch_startattack[][] = {
	"npc_witch/female_distantscream1.wav",
	"npc_witch/female_distantscream2.wav"
}

new const witch_madness[][] = {
	"npc_witch/female_ls_d_madscream01.wav",
	"npc_witch/female_ls_d_madscream02.wav",
	"npc_witch/female_ls_d_madscream03.wav"
}


new const witch_pain[][] = {
	"npc_witch/witch_pain_1.wav",
	"npc_witch/witch_pain_2.wav",
	"npc_witch/witch_pain_3.wav"
}

new const killed_by_witch[] = "npc_witch/killed_by_witch.wav"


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


const MAX_SUMMONS = 2
new g_npc_id
new g_counter, g_assist[33], g_summons[33], g_my_witch[516], g_npc_my[516];

public plugin_init() 
{         
	register_plugin("L4D : NPC Witch","1.4","Good_Hash"		);
	register_clcmd("say /witch", 		"create_vip_witch"	);
	register_clcmd("say /witch_wakeup",	 "wakeup_vip_witch"	);
}


public create_vip_witch(id)
{
	if ( Check_Vip_level ( id ) < 3 )
	{
		ChatColor(id, "!g*Недостаточно прав!");
		return PLUGIN_HANDLED
	}
	if ( g_counter >= MAX_WITCH )
	{
		ChatColor(id, "!g*Максимум Ведьм уже создано!");
		return PLUGIN_HANDLED
	}
	
	if ( g_summons[id] >= 2 )
	{
		ChatColor(id, "!g*Вы уже вызвали Ведьму !r%i!g/!r%i раз!", g_summons[id], MAX_SUMMONS)
		return PLUGIN_HANDLED
	}
	
	g_summons[id]++
	new Float:fOrigin[3]
	pev(id, pev_origin, fOrigin)
	g_my_witch[create_npc(fOrigin[0], fOrigin[1], fOrigin[2], g_npc_id)] = id

	ChatColor(id, "!g*Вы вызвали Ведьму !r%i!g/!r%i раз!", g_summons[id], MAX_SUMMONS)

	return PLUGIN_HANDLED
}
	
public wakeup_vip_witch(id)
{
	if ( Check_Vip_level ( id ) < 3 )
	{
		ChatColor(id, "!g*Недостаточно прав!");
		return PLUGIN_HANDLED
	}
	
	new i;
	for ( i=0; i<516; i++)
	{
		if ( g_npc_my[i] && g_my_witch[i]==id)
			if ( pev_valid(i) )
			{
				if ( get_npc_events(i) == EVENT_SLEEP )
					emit_sound(i, CHAN_AUTO, witch_startattack[random_num(0, charsmax(witch_startattack))], 1.0, ATTN_NORM, 0, PITCH_NORM)
				set_npc_events(i, EVENT_WAKEUP)
			}
	}
	
	return PLUGIN_HANDLED					
}



stock Check_Vip_level ( id )
{
	if ( get_user_flags( id ) & ADMIN_RCON )//high admin
		return 6;
	else if ( get_user_flags( id ) & ADMIN_LEVEL_E && !(get_user_flags( id ) & ADMIN_LEVEL_C) )//only admin
		return 2;
	else if ( get_user_flags( id ) & ADMIN_LEVEL_C && !(get_user_flags( id ) & ADMIN_LEVEL_E) )//only vip+
		return 3;
	else if ( get_user_flags( id ) & ADMIN_LEVEL_C && get_user_flags( id ) & ADMIN_LEVEL_E )//adm+vip+
		return 4;
	else if ( get_user_flags( id ) & ADMIN_LEVEL_A )//light VIP
		return 1;
	
	return 0;
}

public event_npc_init(ent)
{
	if ( !pev_valid(ent) )
		return;
	if ( get_npc_id(ent) == g_npc_id )
	{
		//client_print(0, print_chat, "***DEBUG : witch created!")
		
		if ( g_counter >= MAX_WITCH )
		{
			//client_print(0, print_chat, "***DEBUG : witch auto-killed!")
			npc_do_damage(ent, ent, 9999.99)
			return;
		}
		set_npc_events(ent, EVENT_SLEEP)
		set_npc_boss(ent, true)
		set_task(7.0, "witch_cry_task", ent + 5016 )
		g_npc_my[ent] = true
		g_counter++
		npc_set_attack_delay(ent, 0.1)
	}
}


public event_npc_reset()
{
	new i;
	g_counter = 0
	
	for ( i = 1; i < 516; ++i )
	{
		task_exists(i+5016) ? remove_task(i+5016) : 0;
		task_exists(i+5017) ? remove_task(i+5017) : 0;
	}
}


public event_gamestarted()
{
	g_counter = 0
}


public witch_cry_task(ent)
{
	ent -= 5016;
	if ( !pev_valid(ent) )
		return;
	emit_sound(ent, CHAN_AUTO, witch_cry[random_num(0, charsmax(witch_cry))], 1.0, ATTN_NORM, 0, PITCH_NORM)
	set_task(7.0, "witch_cry_task", ent + 5016 )
}


public event_npc_damage_delayed(ent)
{
	if ( get_npc_id(ent) == g_npc_id )
	{
		emit_sound(ent, CHAN_AUTO, killed_by_witch, 1.0, ATTN_NORM, 0, PITCH_NORM)
		set_task(random_float(0.1, 0.3), "witch_killed_happy", ent + 5017 )
	}
}

public witch_killed_happy(ent)
{
	ent -= 5017
	if ( !pev_valid(ent) )
		return
		
	emit_sound(ent, CHAN_AUTO, witch_madness[random_num(0, charsmax(witch_madness))], 1.0, ATTN_NORM, 0, PITCH_NORM)
}


public event_npc_damage(ent, attacker, Float:damage)
{
	if ( !pev_valid(ent) )
		return;
	if ( get_npc_id(ent) != g_npc_id )
		return
		
	if ( get_npc_events(ent) < EVENT_AGRESSION) 
	{
		task_exists(ent+5016) ? remove_task(ent+5016) : 0;
		
		if ( get_npc_events(ent) == EVENT_SLEEP )
			emit_sound(ent, CHAN_AUTO, witch_startattack[random_num(0, charsmax(witch_startattack))], 1.0, ATTN_NORM, 0, PITCH_NORM)
		set_npc_events(ent, EVENT_WAKEUP)
	}
	else
	{
		g_assist[attacker] += floatround(damage);
		emit_sound(ent, CHAN_AUTO, witch_pain[random_num(0, charsmax(witch_pain))], 1.0, ATTN_NORM, 0, PITCH_NORM)
	}
}

public event_npc_death(dead_ent, killer)
{
	if ( !pev_valid(dead_ent) || ( get_npc_id(dead_ent) != g_npc_id ))
		return;
		
	new name[33];
	emit_sound(dead_ent, CHAN_AUTO, witch_death[random_num(0, charsmax(witch_death))], 1.0, ATTN_NORM, 0, PITCH_NORM)
	task_exists(dead_ent+5016) ? remove_task(dead_ent+5016) : 0;
	task_exists(dead_ent+5017) ? remove_task(dead_ent+5017) : 0;
	
	cs_set_user_money(killer, cs_get_user_money(killer) + 16000 )
	
	get_user_name(killer, name, 32)
	ChatColor(0, "!g%s убил !rведьму!", name)
	#if defined WAR3FT_SUPPORT
		change_user_xp(killer, 1550 )
		ChatColor(killer, "!gЗа убйиство ведьмы !r+%i!g опыта!", 1550)
	#endif
	
	g_counter--
				
	new i
	for (i=1; i<33; ++i)
		if ( is_user_alive(i) && i != killer)
			if ( g_assist[i] > 300 )
			{
				cs_set_user_money(i, cs_get_user_money(i) + 3500 )
				#if defined WAR3FT_SUPPORT
					change_user_xp(i, 550 )
					ChatColor(i, "!gЗа убйиство ведьмы !r+%i!g опыта!", 550)
				#endif
			}
}


public plugin_precache()
{
		
	g_class_modelindex = precache_model(g_class_pmodel);
	new i
	
	engfunc(EngFunc_PrecacheSound, killed_by_witch)
	for(i = 0; i < sizeof(witch_cry); i++)
		engfunc(EngFunc_PrecacheSound, witch_cry[i])	
	for(i = 0; i < sizeof(witch_madness); i++)
		engfunc(EngFunc_PrecacheSound, witch_madness[i])
	for(i = 0; i < sizeof(witch_startattack); i++)
		engfunc(EngFunc_PrecacheSound, witch_startattack[i])
	for(i = 0; i < sizeof(witch_death); i++)
		engfunc(EngFunc_PrecacheSound, witch_death[i])
	for(i = 0; i < sizeof(witch_pain); i++)
		engfunc(EngFunc_PrecacheSound, witch_pain[i])
	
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
		set_npc_data(g_npc_id, DATA_ANI_RUN, NPC_ANI_RUN)
		set_npc_data(g_npc_id, DATA_ANI_WALK, NPC_ANI_WALK)
		set_npc_data(g_npc_id, DATA_EVENT, EVENT_SLEEP)
		set_npc_data(g_npc_id, DATA_ATTACK_RELOADING, NPC_ATTACK_RELOADING)
		set_npc_data(g_npc_id, DATA_MODEL_INDEX, float(g_class_modelindex))
		set_npc_data(g_npc_id, DATA_ATTACK_WAITTIME, NPC_ATTACK_RELOADING_WAITTIME)
		set_npc_data(g_npc_id, DATA_ATTACK_DISTANCE, 50.0)
		
		set_npc_model(g_npc_id, g_class_pmodel)
	}
}
