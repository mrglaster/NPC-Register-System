#include <amxmodx>
#include <hamsandwich>
#include <engine>
#include <fakemeta>
#include <nrs_main>
#include <nrs_const>
#define WAR3FT_SUPPORT	1

#if defined WAR3FT_SUPPORT
#include <la2a>
#endif


new WIN_GAME = 3000, NEED_VOTES = 4;

#define SND_WIN 		"sound/npc_shared_sounds/win_game.mp3"
#define SND2 			"sound/npc_shared_sounds/bossround.mp3"


new const wave_win[][] = {
	"sound/npc_shared_sounds/win_wave_1.mp3",
	"sound/npc_shared_sounds/win_wave_2.mp3",
	"sound/npc_shared_sounds/win_wave_3.mp3",
	"sound/npc_shared_sounds/win_wave_4.mp3",
	"sound/npc_shared_sounds/win_wave_5.mp3"
}

new MAX_onLineCreated = 12, g_voted
new b_Mode = false, onLineCreated = 0, g_SyncHUD, g_SyncHUD2, Timer = 30, Wave = 0, Win_Wave = 4, To_Create = 0, To_Kill = 0;
new iMapName[53]; 


#define BONUS_WAVE			2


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

public plugin_natives()
	register_native("is_npc_mode", "native_npc_mode", 1)

public native_npc_mode()
	return b_Mode

	
public plugin_init()
 { 
	register_plugin( "NRS : Boos Game", "o_O", "Good_Hash" ); 
	register_dictionary("nrs_main.txt");
	g_SyncHUD = CreateHudSyncObj( 1 );
	g_SyncHUD2 = CreateHudSyncObj( 2 );
	RegisterHam(Ham_TakeDamage, "player", "Block_Doing_Damage")
	
	get_mapname( iMapName, 52 ); 
     
	if( containi(iMapName, "npc_") != -1 ) 
	{
		b_Mode = true;
		set_task (10.0, "Start_Boss_Game")
		set_task(1.0, "BOSS_GAME_HUD_INFO", 5017, _,_,"b")
		set_task(5.0, "BOSS_GAME_CHECKER", _, _,_,"b")
	}
}  



public plugin_precache()
{
	precache_generic(SND2)
	precache_generic(SND_WIN)
	new i 
	for(i = 0; i < sizeof(wave_win); i++)
		precache_generic(wave_win[i])
}

public client_disconnect(id)
	client_cmd(id, "mp3 stop");
    
public plugin_end()
	client_cmd(0, "mp3 stop");


	
public BOSS_GAME_CHECKER()
{
	if ( Wave > 1 && !task_exists(5016) && onLineCreated < 1 && Timer <= 0 && (Wave!= Win_Wave - 1) )
		set_task(1.5, "create_one", 5016, _, _, "b")
}


public BOSS_GAME_HUD_INFO()
{
	//if ( Wave < 1 )
	//	return
	static weather[200]
	formatex(weather, 199, "%L", 0, "NRS_WEATHER_NORMAL")
	
	set_hudmessage(255, 255, 255, -1.0, 0.1)
	if ( Wave == BONUS_WAVE )
		ShowSyncHudMsg(0, g_SyncHUD2, "%L", LANG_PLAYER, "NRS_BOSS_ROUND_HUD_EXTRA", To_Kill, To_Create, weather);
	else
		ShowSyncHudMsg(0, g_SyncHUD2, "%L", LANG_PLAYER, "NRS_BOSS_ROUND_HUD", Wave, To_Kill, To_Create, weather);
}


public aggro_healer(ent)
{
	if ( pev_valid(ent) )
		set_npc_events(ent, EVENT_AGRESSION)
}


public event_gamestarted()
{
	Check()
}


public Play_Music(const file[])
{
	new sound1[129];
	copy(sound1,128,file);
	if(contain(sound1,".mp3"))
	{
		replace(sound1,128,".mp3","");
		client_cmd(0, "mp3 play %s",sound1);
	}
}


public Check()
{
	if ( Wave < 1 )
		return
	if ( Wave < Win_Wave )
	{
		/*if ( Wave == Win_Wave - 1 )
		{
			To_Kill = 1
			To_Create = 0;
			set_task(2.5, "create_boss", 5016)
			
			//new num = random_num(0, charsmax(background_sounds))
			//Play_Music(background_sounds[num])
			//set_task(background_lenght[num], "repeat_mp3")
		}*/
		/*else if ( Wave == Win_Wave - 2 )
		{
			To_Kill = 1
			To_Create = 0;
			set_task(2.5, "create_boss2", 5016)
			
			//new num = random_num(0, charsmax(background_sounds))
			//Play_Music(background_sounds[num])
			//set_task(background_lenght[num], "repeat_mp3")
		}*/
		//else
		//{
			new Pnum = get_playersnum();
			
			To_Kill = To_Create = Pnum * Wave;
			MAX_onLineCreated = floatround((Pnum * 0.5)+3)
			if ( MAX_onLineCreated < 3 )
				MAX_onLineCreated = 3
				
			To_Create += 20
			onLineCreated = 0;
			set_task(1.5, "create_one", 5016, _, _, "b")
			create_one();
			
			//new num = random_num(0, charsmax(background_sounds))
			///Play_Music(background_sounds[num])
			///set_task(background_lenght[num], "repeat_mp3")
		//}
	}
	else
	{
		#if defined WAR3FT_SUPPORT
			ChatColor(0, "%L", 0, "NRS_BOSS_WAR3_WIN", WIN_GAME)
			for (new i=1; i<33; ++i)
				if ( is_user_connected(i) )
					change_user_xp(i, WIN_GAME)
		#else
			ChatColor(0, "%L", 0, "NRS_BOSS_WAR_WIN", WIN_GAME)
		#endif
		set_task(5.0, "new_map")
		
	}
}

public create_boss()
{
	new Float:fOrigin[3] = {0.0,0.0,0.0};
	create_npc(fOrigin, get_npc_classname_id("npc_pudge_boss"))
}

public create_boss2()
{
	new Float:fOrigin[3] = {0.0,0.0,0.0};
	create_npc(fOrigin, get_npc_classname_id("npc_evil_boss"))
}


public new_map()
{
	new nextmap[122]
	get_cvar_string("amx_nextmap", nextmap, 121)
	if ( equal(nextmap, iMapName) )
		formatex(nextmap, 121, "de_aztec")
	server_cmd("changelevel %s", nextmap)
}



public VoteHelp(id)
{
	if ( g_voted >= NEED_VOTES )
	{
		ChatColor(id, "%L", 0, "NRS_BOSS_GAME_ONETIME_HELP")
		return PLUGIN_HANDLED
	}
	
	if ( !g_voted )
	{
		new name[33]
		get_user_name(id, name, 32)
		g_voted++
		ChatColor(0, "%L", 0, "NRS_BOSS_GAME_VOTEHELP", name, g_voted, NEED_VOTES)
	}
	
	if ( g_voted >= NEED_VOTES )
	{
		new Float:fOrigin[3] = {0.0, 0.0, 0.0}
		create_npc(fOrigin, get_npc_classname_id("npc_cso_apache"))
		ChatColor(0, "%L", 0, "NRS_BOSS_GAME_VOTEHELP_DONE")
	}
	
	return PLUGIN_HANDLED
}


public create_one()
{
	new Float:fOrigin[3];
	if ( onLineCreated <MAX_onLineCreated)
	{
		pev(0, pev_origin, fOrigin)
		new class_id;
		class_id = random(get_npc_classum());
		while(get_npc_classname_id("npc_pudge_boss") == class_id
		|| get_npc_classname_id("npc_frostbolt_missike") == class_id
		|| get_npc_classname_id("npc_hook_missike") == class_id
		|| get_npc_classname_id("npc_witch_healer") == class_id
		|| get_npc_classname_id("npc_evil_boss") == class_id
		|| get_npc_classname_id("npc_spider") == class_id
		|| get_npc_classname_id("npc_cso_apache") == class_id
		|| get_npc_classname_id("npc_miku") == class_id)
		{
			class_id = random(get_npc_classum());
		}
			
		create_npc(fOrigin, class_id)
		To_Create -= 1
		onLineCreated++
		if ( To_Create <= 0 && To_Kill <= 0)
		{
			remove_task(5016)
			return
		}
	}
}


public create_bonus()
{
	if ( onLineCreated <MAX_onLineCreated)
	{
		set_task(0.3, "create_bonus_task", 999, _,_,"a",3)
		To_Create -= 3
		onLineCreated++
		if ( To_Create <= 0 && To_Kill <= 0)
		{
			remove_task(5016)
			return
		}
	}
}

public create_bonus_task()
{
	new Float:fOrigin[3];
	pev(0, pev_origin, fOrigin)
	new class_id;
	class_id = get_npc_classname_id("npc_cso_snowman")
			
	create_npc(fOrigin, class_id)
	
	if ( To_Create <= 0 && To_Kill <= 0)
		{
			remove_task(999)
			return
		}
}


public event_npc_death(ent, killer)
{
	if ( !b_Mode ) 
		return
	
	if ( is_user_alive(killer) )
		To_Kill -= 1
		
	if ( Wave == Win_Wave - 2  && get_npc_classname_id("npc_spider") == get_npc_id(ent) )
	{}
	else
		onLineCreated--
	
	if ( To_Kill == 0 )
	{
		ChatColor(0, "%L", 0, "NRS_BOSS_ROUND_WIN")
		npc_reset()
		task_exists(5016) ? remove_task(5016) : 0;
		set_task (2.0, "Waited_Start")
		Play_Music(wave_win[random_num(0, charsmax(wave_win))])
	}
}


public Start_Boss_Game()
{
	Timer-= 1;
	set_hudmessage(255, 255, 255, -1.0, -1.0, _, _, 2.5)
	ShowSyncHudMsg(0, g_SyncHUD, "%L", LANG_PLAYER, "NRS_BOSS_ROUND_INTRO", Timer);
	
	if ( Timer <= 0 )
	{
		set_task (1.0, "Waited_Start")
	}
	else
		set_task (1.0, "Start_Boss_Game")
}


public Start_New_Wave()
{
	Timer-= 1;
	set_hudmessage(0, 255, 50, -1.0, -0.75, _, _, 2.5)
	ShowSyncHudMsg(0, g_SyncHUD, "%L", LANG_PLAYER, "NRS_WAVE_REST", Timer);
	
	if ( Timer <= 0 )
	{
		Check()
	}
	else
		set_task (1.0, "Start_New_Wave")
}

public Waited_Start()
{
	task_exists(5016) ? remove_task(5016) : 0;
	
	if ( g_voted < NEED_VOTES )
		g_voted = 0
	
	NEED_VOTES = floatround(get_playersnum()*0.3)
	
	Wave += 1;
	if ( Wave < 1 )
	{
		if ( get_playersnum() < 8 )
		{
			set_hudmessage(0, 0, 255, -1.0, -1.0)
			show_hudmessage(0, "%L", 0, "NRS_NOT_ENOGH_PLAYERS");
			set_task(5.0, "new_map")
		}
		else	
		server_cmd("sv_restart 1");
	}
	else
	{
		Timer = 15
		if ( Wave == 1 )
			Check()
		else
			Start_New_Wave()
	}
}


public Block_Doing_Damage(victim, inflictor, attacker, Float:damage, damagetype)
{
	if ( !b_Mode )
		return HAM_IGNORED
	
	if(damagetype & DMG_GENERIC || victim == attacker || !is_user_alive(victim) || !is_user_connected(attacker))
		return HAM_IGNORED
	
	if ( is_user_connected(victim) && is_user_connected(attacker) )
		return HAM_SUPERCEDE
		
	return HAM_IGNORED
}
