#include <amxmodx>
#include <amxmisc>
#include <engine>
#include <fakemeta> 
#include <hamsandwich>
#include <dhudmessage>

#include <nrs_const>
#include <nrs_main>

#define NRS_PLUGIN			"2GATES : Survival"
#define NRS_VERSION			"0.1b"

#define UPDATE_TIME			1.0
#define ENTITY_CLASS			"nrs_2gates_director"
#define CS_TEAM_SPEC			3
#define CS_TEAM_UNASSIGNED		0


// ANNOUNCER
#define SND_WELCOME_1			"sound/nrs_2gates/dp_announcer/announcer_welcome_01.mp3"
#define SND_WELCOME_2			"sound/nrs_2gates/dp_announcer/announcer_welcome_02.mp3"
#define SND_LOBBY_10			"sound/nrs_2gates/dp_announcer/announcer_count_lobby_10.mp3"
#define SND_LOBBY_5			"sound/nrs_2gates/dp_announcer/announcer_count_lobby_5.mp3"
#define SND_BATTLE_30			"sound/nrs_2gates/dp_announcer/announcer_count_battle_30.mp3"
#define SND_BATTLE_10			"sound/nrs_2gates/dp_announcer/announcer_count_battle_10.mp3"
#define SND_BATTLE_BEGINS		"sound/nrs_2gates/dp_announcer/announcer_battle_begin_01.mp3"
#define SND_BATTLE_PREPARE		"sound/nrs_2gates/dp_announcer/announcer_battle_prepare_01.mp3"


// DIRECTOR
#define MAX_PLAYERS			10
enum 
{
	DIRECTOR_GAME_INIT = 0,
	DIRECTOR_GATES_START,
	DIRECTOR_GATE_STAGE_1
}
new DIRECTOR_ACTION = DIRECTOR_GAME_INIT;
new ZOMBIES_ALIVE = 0

// SPAWNS
new const SPAWNS_URL[] = "%s/nrs_2gate/npc_%s.cfg"
const MAX_SPAWNS = 128
new g_spawnsA[MAX_SPAWNS][4], g_total_spawnsA
new g_spawnsB[MAX_SPAWNS][4], g_total_spawnsB


// Players
new g_custom_difficulty = -1
new TimeCounter, g_GameVote[20], bool:g_Voted[33], g_GameMenu
new VOTE_TIME = 30
new g_death_time[MAX_PLAYERS]


// Dictionary
new timeleft_rus_SECOND[4][33]
new thetime_rus_SECOND[4][33]
new Word_OSTALOS[4][33]
new Word_TOCHKA[3][33]
new Word_TOWER_LOCATION[3][33]
new Word_AND[5]
new DIRECTOR[33]
new Difficulty[5][33]

  
// Stage One : Initiation
new Float:start_timer, wait_timer = 30;
new bool:welcome_sound = false;
new g_gates_StartTimer = 30
new GATE_STAGE_1_DOTS = 0
new OPENED_DOT = 0

public plugin_init()
{
	register_plugin(NRS_PLUGIN, NRS_VERSION, "Good_Hash")
	register_dictionary("nrs_2gates.txt")
	
	new iMapName[53]
	get_mapname( iMapName, 52 ); 
	if(! equali(iMapName, "zs_2gate")) 
	{
		pause("a")
	}
	
	register_clcmd("joinclass", "ClCmd_CoudBeChoosingAppearance") 
	register_clcmd("menuselect", "ClCmd_CoudBeChoosingAppearance") 
	register_clcmd("2gates_fast_start", "fast_start_admin")
	
	formatex( DIRECTOR, charsmax(DIRECTOR), "%L", LANG_SERVER, "DIRECTOR_NAME" )
	formatex( timeleft_rus_SECOND[0], 32, "%L", LANG_SERVER, "LEFT_COUNTER_RUS_SEC_1" )
	formatex( timeleft_rus_SECOND[1], 32, "%L", LANG_SERVER, "LEFT_COUNTER_RUS_SEC_2" )
	formatex( timeleft_rus_SECOND[2], 32, "%L", LANG_SERVER, "LEFT_COUNTER_RUS_SEC_3" )
	formatex( thetime_rus_SECOND[0], 32, "%L", LANG_SERVER, "COUNTER_RUS_SEC_1" )
	formatex( thetime_rus_SECOND[1], 32, "%L", LANG_SERVER, "COUNTER_RUS_SEC_2" )
	formatex( thetime_rus_SECOND[2], 32, "%L", LANG_SERVER, "COUNTER_RUS_SEC_3" )
	
	formatex( Word_TOCHKA[0], 32, "%L", LANG_SERVER, "TOCHKA_SINGLE" )
	formatex( Word_TOCHKA[1], 32, "%L", LANG_SERVER, "TOCHKA_MULTI" )
	
	formatex( Word_TOWER_LOCATION[0], 32, "%L", LANG_SERVER, "TOP_TOWER" )
	formatex( Word_TOWER_LOCATION[1], 32, "%L", LANG_SERVER, "BOT_TOWER" )
	
	formatex( Word_AND, 32, "%L", LANG_SERVER, "WORD_AND" )
	
	new i, temp[33];
	for ( i=0; i<sizeof(Difficulty); i++ )
	{
		formatex(temp, charsmax(temp), "DIFFICULTY_%i", i+1)
		formatex( Difficulty[i], 32, "%L", LANG_SERVER, temp )
	}
	for ( i=0; i<sizeof(Word_OSTALOS); i++ )
	{
		formatex(temp, charsmax(temp), "OSTALOS_%i", i+1)
		formatex( Word_OSTALOS[i], 32, "%L", LANG_SERVER, temp )
	}
	
	set_task( 2.5, "Director" );
	
	if ( VOTE_TIME < 30 ) VOTE_TIME = 30
}

public fast_start_admin(id)
{
	if ( is_user_admin(id) )
	{
		wait_timer = 0
		start_timer = 0.0
		g_gates_StartTimer = 5
		DIRECTOR_ACTION = DIRECTOR_GATES_START
		
		for(new id = 1; id <= MAX_PLAYERS; id++)
		{
			if( is_user_connected(id) && get_user_team(id) > 0 )
			{
				set_pdata_int(id, 365, 0, 5); 
				g_death_time[id] = 5555
			}
		}
	}
}

public plugin_cfg()
{
	server_cmd("sv_noroundend 1")
	
	spawn_load_gateA()
	spawn_load_gateB()
}

public plugin_precache()
{
	precache_generic(SND_WELCOME_1)
	precache_generic(SND_WELCOME_2)
	precache_generic(SND_LOBBY_10)
	precache_generic(SND_LOBBY_5)
	precache_generic(SND_BATTLE_30)
	precache_generic(SND_BATTLE_10)
	precache_generic(SND_BATTLE_BEGINS)
	precache_generic(SND_BATTLE_PREPARE)
}

public ClCmd_CoudBeChoosingAppearance( id ) 
{ 
	if( get_pdata_int(id, 205, 5)  == 3 && DIRECTOR_ACTION < DIRECTOR_GATE_STAGE_1 ) 
	{ 
		set_pdata_int(id, 365, 1, 5) 
	} 
}  

public Director( ) 
{
	register_think( ENTITY_CLASS, "DIRECTOR_Updater" );
	
	// initialize thinking entity...
	new iEntityTimer = create_entity( "info_target" );
	entity_set_string( iEntityTimer, EV_SZ_classname, ENTITY_CLASS );
	entity_set_float( iEntityTimer, EV_FL_nextthink, get_gametime() + UPDATE_TIME );
}

public DIRECTOR_Updater( iEntity ) 
{
	static iHours, iMinutes, iSeconds;
		
	iSeconds	= get_timeleft( );
	iMinutes	= iSeconds / 60;
	iHours		= iMinutes / 60;
	iSeconds	= iSeconds - iMinutes * 60;
	iMinutes	= iMinutes - iHours * 60;
		
		
	new i;
	
	for ( i=1; i<33; i++ )
	{
		if ( !is_user_alive(i) && is_user_connected(i) )
		{
			Check_Respawn(i)
		}
	}
	
	switch (DIRECTOR_ACTION)
	{
		case DIRECTOR_GAME_INIT:
		{
			if ( !start_timer )
			{
				set_dhudmessage( 255, 255 , 255, 0.1,-0.7, 0, 0.01, 0.9, 0.3, 0.3 );
				show_dhudmessage( 0,  "%L",0, "DIRECTOR_INIT", DIRECTOR, getPhrase(wait_timer, Word_OSTALOS), wait_timer, getPhrase(wait_timer, timeleft_rus_SECOND), getDifficulty() );
				
				wait_timer--;
				
				if ( !(wait_timer+1) )
				{
					start_timer = get_gametime() + float(VOTE_TIME)
					StartVote()
				}
				else
				{
					entity_set_float( iEntity, EV_FL_nextthink, get_gametime() + UPDATE_TIME );
					return
				}
			}
			
			if ( start_timer >= get_gametime() )
			{
				if ( wait_timer ) wait_timer = 0
				
				new seconds = floatround(start_timer-get_gametime());
				
				set_dhudmessage( 255, 255 , 255, 0.1,-0.7, 0, 0.01, 0.9, 0.3, 0.3 );
				show_dhudmessage( 0,  "%L",0, "DIRECTOR_LOBBY", DIRECTOR, getPhrase(seconds, Word_OSTALOS), seconds, getPhrase(seconds, timeleft_rus_SECOND) );
				
				new SND_2_PLAY[400]
				
				if ( !welcome_sound )
				{
					welcome_sound = true
					switch(random_num(1,2))
					{
						case 1: formatex(SND_2_PLAY, charsmax(SND_2_PLAY), "%s", SND_WELCOME_1)
						case 2: formatex(SND_2_PLAY, charsmax(SND_2_PLAY), "%s", SND_WELCOME_2)
					}
					
					ANNOUNCER_PLAY(0, SND_2_PLAY)
				}
					
				if ( seconds == 10 )
				{
					formatex(SND_2_PLAY, 399, "%s", SND_LOBBY_10)
					
					ANNOUNCER_PLAY(0, SND_2_PLAY)
				}
				else if (seconds == 5)
				{
					formatex(SND_2_PLAY, 399, "%s", SND_LOBBY_5)
					
					ANNOUNCER_PLAY(0, SND_2_PLAY)
				}
							
				entity_set_float( iEntity, EV_FL_nextthink, get_gametime() + UPDATE_TIME );
				return
			}
			
			EndVote()
			
			DIRECTOR_ACTION = DIRECTOR_GATES_START
			
			new i;
			for (i=1; i<MAX_PLAYERS; i++)
				if ( is_user_connected(i) )
					set_pdata_int(i, 365, 0, 5); 
		}
		
		case DIRECTOR_GATES_START:
		{
			new SND_2_PLAY[400]
			
			set_dhudmessage( 255, 255 , 255, 0.1,-0.7, 0, 0.01, 0.9, 0.3, 0.3 );
			show_dhudmessage( 0,  "%L",0, "DIRECTOR_START", DIRECTOR, g_gates_StartTimer, getPhrase(g_gates_StartTimer, thetime_rus_SECOND), getDifficulty() );
			
			if ( g_gates_StartTimer == 30 )
			{
				formatex(SND_2_PLAY, 399, "%s", SND_BATTLE_30)
					
				ANNOUNCER_PLAY(0, SND_2_PLAY)
			}
			else if (g_gates_StartTimer == 10)
			{
				formatex(SND_2_PLAY, 399, "%s", SND_BATTLE_10)
					
				ANNOUNCER_PLAY(0, SND_2_PLAY)
			}
			else if ( g_gates_StartTimer == 5 )
			{
				formatex(SND_2_PLAY, 399, "%s", SND_BATTLE_PREPARE)
					
				ANNOUNCER_PLAY(0, SND_2_PLAY)
			}
			else if ( g_gates_StartTimer == 2 )
			{
				formatex(SND_2_PLAY, 399, "%s", SND_BATTLE_BEGINS)
					
				ANNOUNCER_PLAY(0, SND_2_PLAY)
			}
			
			g_gates_StartTimer--
			
			if ( !g_gates_StartTimer )
			{
				DIRECTOR_ACTION = DIRECTOR_GATE_STAGE_1
				
				if (getDifficultyID()<=2)
				{
					GATE_STAGE_1_DOTS = 1
				}
				else
				{
					GATE_STAGE_1_DOTS = 2
				}
				
				OPENED_DOT = random_num(1,2)
			}
		}
		
		case DIRECTOR_GATE_STAGE_1:
		{
			static message[300]
			
			if ( GATE_STAGE_1_DOTS < 2 )
			{
				if ( OPENED_DOT == 1 )
					formatex(message, 299, "%s %s", Word_TOWER_LOCATION[0], Word_TOCHKA[0]) // top single
				else
					formatex(message, 299, "%s %s", Word_TOWER_LOCATION[1], Word_TOCHKA[0]) // bot single
			}
			else
			{
				formatex(message, 299, "%s %s %s %s", Word_TOWER_LOCATION[0], Word_AND, Word_TOWER_LOCATION[1], Word_TOCHKA[1])
			}
			
			set_dhudmessage( 255, 255 , 255, 0.1,-0.7, 0, 0.01, 0.9, 0.3, 0.3 );
			show_dhudmessage( 0,  "%L",LANG_SERVER, "DIRECTOR_GATE_STAGE_1", DIRECTOR, message );
			
			DO_MOVIE()
		}
	}
	// count time to survive current wave. if they did it faster difficulty++!!!! + chat message!
	
	/*if ( HUNTER_zombie_power >= WAVE_BEFORE_BOSS || HUNTER_FINAL )
	{
		set_dhudmessage(255, 255 , 255, 0.2,-0.9, 0, 0.01, 0.9, 0.3, 0.3 );
			
		new hours = (time()-HUNTER_SAVED_TIME) / 3600
		new remainder = (time()-HUNTER_SAVED_TIME) % 3600
		new minutes = remainder / 60
		new seconds = remainder % 60
			
		new hrpre[5];
		new minpre[5]
		new secpre[5];
			
		if (hours < 10){
			formatex(hrpre, 4, "%s", "0");
		}else{
			formatex(hrpre, 4, "%s", "");
		}
			
		if (minutes < 10){
			formatex(minpre, 4, "%s", "0");
		}else{
			formatex(minpre, 4, "%s", "");
		}
			
		if (seconds < 10){
			formatex(secpre, 4, "%s", "0");
		}else{
			formatex(secpre, 4, "%s", "");
		}
			
		if ( !HUNTER_BOSS_CREATED )
			show_dhudmessage(0,  "%L",0, "STRIKE_WAVE_SURVIVE", hrpre, hours, minpre, minutes, secpre, seconds );
		else
			show_dhudmessage(0,  "%L",0, "STRIKE_BOSS_ANNOUNCER", g_end_counter );
				
		SPAWN_ZOMBIES_FINAL()
		if ( !HUNTER_FINAL ) 
		{
			HUNTER_FINAL = true
			npc_reset()
			set_task(1.0, "SPAWN_EXTRA")
		}
		if ( HUNTER_zombie_power == WAVE_BEFORE_BOSS-1 )
		{
			g_counter = HUNTER_zombie_power = 0
			update_lights()
		}
			
		if ( minutes == 3 && seconds == 0 )
		{
			//iMinutes = 5
			HUNTER_BOSS_CREATED = true
			g_ent_boss_alive = false
			npc_reset()
			set_dhudmessage(255, 255 , 255, 0.2,-0.7, 1, 0.01, 5.9, 0.3, 0.3 );
			show_dhudmessage(0,  "%L",0, "STRIKE_BOSS_WELCOME");
			task_exists(TASK_CREATE) ? 0 : set_task(5.0, "CREATE_BOSS", TASK_CREATE)
		}
	}
	else
	{
		set_dhudmessage(255, 255 , 255, 0.2,-0.9, 0, 0.01, 0.9, 0.3, 0.3 );
		show_dhudmessage(0,  "%L",0, "STRIKE_WAVE_COUNTER", HUNTER_zombie_power, iSeconds);
			
		if ( iMinutes != g_last_minute)
		{
			HUNTER_zombie_power++
			update_lights()
			//if ( HUNTER_zombie_power == 1 ) SPAWN_WITCH()
			
			ZOMBIE_2_SPAWN = -1
			
			new SND_2_PLAY[400]
			if ( GET_EVOLUTION() >= MAX_ZOMBIE_ID )
			{
				formatex(SND_2_PLAY, 399, "%s", SND_EVOLUTION_2)
			}
			else
			{
				formatex(SND_2_PLAY, 399, "%s", SND_EVOLUTION_1)
			}
			
			for ( i = 1; i < 33; i++ )
				if ( is_user_connected(i) )
					if ( get_user_team(i) > 0 )
						client_cmd(i, "mp3 play %s", SND_2_PLAY)
						
		}
		if ( ZOMBIE_2_SPAWN == -1 )
				ZOMBIE_2_SPAWN_CONFIG()
		else
		{
			SPAWN_ZOMBIES()
		}
				
		HUNTER_SAVED_TIME = time();
	}
		
	if ( g_last_minute == 5 )
	{
		npc_reset()
		
		new i, killer_nick[33], damage_nick[33], temp_killer, temp_damager, temp_kills, temp_dmg
		for ( i=1; i < 33; i++ )
		{
			if ( is_user_connected(i) )
			{
				if ( g_end_info[KILLS][i] > temp_kills )
				{
					temp_kills = g_end_info[KILLS][i]
					temp_killer = i;
				}
				if ( g_end_info[DAMAGE][i] > temp_dmg )
				{
					temp_dmg = g_end_info[DAMAGE][i]
					temp_damager = i;
				}
			}
		}
		
		get_user_name(temp_damager, damage_nick, 32)
		get_user_name(temp_killer, killer_nick, 32)
		
		set_hudmessage(255, 255 , 255, 0.2,-0.9, 0, 12.01, 12.9, 0.3, 0.3 );
		show_hudmessage(0,  "%L",0, "STRIKE_WAVE_WIN", g_Totally_Killed, killer_nick, temp_kills, damage_nick, temp_dmg);
		if ( !HUNTER_award_given )
		{
			HUNTER_award_given = true
			static STRING[55]
			formatex(STRING, charsmax(STRING), "%L", 0, "XP_HUD")
			new i;
			for ( i = 1; i < 33; i++ )
				if ( is_user_connected(i) )
					if ( get_user_team(i) > 0 )
					{
						#if defined WAR3FT_SUPPORT
						give_user_xp(i, HUNTER_STRIKE_XP, false, true, STRING)
						#endif
						client_cmd(i, "mp3 play %s", SND_WIN)
					}
			set_task(15.0, "new_map")
		}
			
		return
	}
		
	if ( iMinutes == 18 && iSeconds == 30 && !HUNTER_extra_wave )
	{
		//SPAWN_ZOMBIES_N_WITCH()
		HUNTER_extra_wave = true
	}
	if ( !HUNTER_award_given )
		g_last_minute = iMinutes*/

	entity_set_float( iEntity, EV_FL_nextthink, get_gametime() + UPDATE_TIME );
	
	return;
}

public Check_Respawn(id)
{
	if ( !is_user_connected(id) || is_user_alive(id) )
		return;
		
	if ( get_user_team( id ) == CS_TEAM_SPEC || get_user_team( id ) == CS_TEAM_UNASSIGNED )
		return;
	
	new resp_time = 30
	new lobby_time = false
	
	if ( start_timer >= get_gametime() ) 
	{
		lobby_time = true
		resp_time += floatround(start_timer-get_gametime())
	}
	
	if ( wait_timer ) resp_time += wait_timer
	
	if ( ( lobby_time || wait_timer ) || g_death_time[id] <= resp_time )
	{
		set_hudmessage ( 190, 190, 190, 0.015, 0.15, 0, 0.01, 1.0, 0.2, 0.2, -1 );
		show_hudmessage(id,  "%L",LANG_SERVER, "RESPAWN_HUD", (resp_time-g_death_time[id]), getPhrase((resp_time-g_death_time[id]), thetime_rus_SECOND));
		
		if ( !wait_timer ) g_death_time[id]++
		
		return
	}
		
	ExecuteHamB(Ham_CS_RoundRespawn, id); 
	g_death_time[id] = 0
}

public DO_MOVIE()
{
	if ( GATE_STAGE_1_DOTS < 2 )
	{
		new TempOrigin[4], Float:fOrigin[3]
		
		
		if ( OPENED_DOT == 1 ) // gateA
		{
			TempOrigin = g_spawnsA[random(g_total_spawnsA)]
		}
		else
		{
			TempOrigin = g_spawnsB[random(g_total_spawnsB)]
		}
		
		fOrigin[0] = float(TempOrigin[0])
		fOrigin[1] = float(TempOrigin[1])
		fOrigin[2] = float(TempOrigin[2])
		
		if (ZOMBIES_ALIVE<MaxOnlineZombies())
			if (create_npc(fOrigin[0], fOrigin[1], fOrigin[2], get_npc_classname_id("npc_cso_zm4"))) ZOMBIES_ALIVE++
	}
}

stock getPhrase(number, titles[4][33])
{
	new cases[6] = {2,0,1,1,1,2};
	return titles[ (number%100>4 && number%100<20)? 2 : cases[min(number%10, 5)] ];
}

stock getDifficulty()
{
	if ( g_custom_difficulty != -1 )
		return Difficulty[g_custom_difficulty]
	
	return Difficulty[getDifficultyID()]
}

stock getDifficultyID()
{
	return (get_playersnum() % 3)
}

stock MaxOnlineZombies()
{
	return 50 - (get_playersnum()*2)
}

stock ANNOUNCER_PLAY(id, sound[400])
{
	if ( !id )
	{
		new i;
		for ( i = 1; i < MAX_PLAYERS; i++ )
			if ( is_user_connected(i) )
				if ( get_user_team(i) > 0 )
					client_cmd(i, "mp3 play %s", sound)
	}
	else
	{
		if ( is_user_connected(id) )
			client_cmd(id, "mp3 play %s", sound)
	}
}

public StartVote()
{
	TimeCounter = VOTE_TIME
	
	for(new i = 0; i < sizeof(Difficulty); i ++)
	{
		g_GameVote[i] = 0
	}
	
	MakeMenu()
	
	set_task(1.0, "TakeTime", 1020, _, _, "a", (VOTE_TIME-1))
	
	for(new id = 1; id <= MAX_PLAYERS; id++)
	{
		if( is_user_connected(id) && get_user_team(id) > 0 && !g_Voted[id] )
		{
			menu_display(id, g_GameMenu, 0)
		}
	}
}

public MakeMenu()
{
	g_GameMenu = menu_create("VOTE...", "gamemenu_handler")
	
	for(new iC = 0; iC < sizeof(Difficulty)-1; iC++)
	{
		new ItemMessage[128]
		
		formatex(ItemMessage, 127, "%s", Difficulty[iC])
		
		menu_additem(g_GameMenu, ItemMessage)
	}
	menu_setprop(g_GameMenu, MEXIT_ALL, 0)
}

public gamemenu_handler(id, menu, item)
{
	if(!g_Voted[id])
	{
		new user_name[33]
		get_user_name(id, user_name, 32)
		
		g_GameVote[item]++
		ChatColor(id, "%L",LANG_SERVER, "VOTED_ECHO", NRS_PLUGIN, user_name, Difficulty[item])
		
		show_menu(id, 0, "^n", 1)
		g_Voted[id] = true
	}
}

public TakeTime(taskid)
{
	TimeCounter--
	
	new i, szResults[250]
	
	formatex( szResults, charsmax(szResults), "[%i] %s", g_GameVote[0], Difficulty[0] )
	
	for ( i = 1; i < sizeof(Difficulty)-1; i++ )
	{
		formatex( szResults, charsmax(szResults), "%s^n[%i] %s", szResults, g_GameVote[i], Difficulty[i] )
	}
	
	set_hudmessage(255, 255, 255, -1.0, 0.62, 0, 1.0, 1.1, 1.1, 1.1, -1)
	show_hudmessage(0, "%L",LANG_SERVER, "VOTE_HUD_ECHO", szResults)
}

stock is_within_difference(number1,number2,difference)
{
	if(abs(number2 - number1) <= difference)
		return 1;

	return 0;
}

public EndVote()
{
	new Biggiest = 0, BiggiestID, BiggiestI[20], BiggiestCounter
	new IWin
	
	new i;
	
	for ( i=0; i< sizeof(Difficulty); i++ )
	{
		if( g_GameVote[i] >= Biggiest && g_GameVote[i] > 0 )
		{
			Biggiest = g_GameVote[i]
			BiggiestID = i
		}
	}
	
	BiggiestI[BiggiestCounter] = BiggiestID
	BiggiestCounter++
			
	for(new i = 0; i < sizeof(Difficulty); i++)
	{
		if( g_GameVote[i] > 0 && is_within_difference(g_GameVote[i],g_GameVote[BiggiestID],2) )
		{
			BiggiestI[BiggiestCounter] = i
			BiggiestCounter++
		}
	}

	for(new id = 1; id <= MAX_PLAYERS; id++)
	{
		if(is_user_alive(id))
		{
			show_menu(id, 0, "^n", 1)
		}
	}

	if ( !Biggiest ) IWin = getDifficultyID()
	
	if(BiggiestCounter>2)
	{
		new RandNum
		
		if ( BiggiestCounter-1 > 2 )
		{
			RandNum = random_num((BiggiestCounter-2), (BiggiestCounter-1))
		}
		else
		{
			RandNum = BiggiestI[BiggiestCounter-1]
		}
		
		IWin = BiggiestI[RandNum]
		
		set_hudmessage(255, 255, 255, -1.0, 0.61, 0, 6.0, 8.0, 0.0, 0.0, 2)
		show_hudmessage(0, "%L",LANG_SERVER, "VOTE_FINAL_MULTI", Difficulty[IWin])
	}
	else
	{
		
		IWin = BiggiestI[0]
		
		set_hudmessage(255, 255, 255, -1.0, 0.61, 0, 6.0, 8.0, 0.0, 0.0, 2)
		show_hudmessage(0, "%L",LANG_SERVER, "VOTE_FINAL_ONE", Difficulty[IWin])
	}
	
	g_custom_difficulty = IWin
}

stock ChatColor(const id, const input[], any:...)
{
    new count = 1, players[32]
    static msg[191]
    vformat(msg, 190, input, 3)
    
    replace_all(msg, 190, "!g", "^4")
    replace_all(msg, 190, "!y", "^1")
    replace_all(msg, 190, "!team", "^3")
    
    if (id) players[0] = id; else get_players(players, count, "ch")
    {
        for (new i = 0; i < count; i++)
        {
            if (is_user_connected(players[i]))
            {
                message_begin(MSG_ONE_UNRELIABLE, get_user_msgid("SayText"), _, players[i]);
                write_byte(players[i]);
                write_string(msg);
                message_end();
            }
        }
    }
}

// ===================== spawn load =====================
spawn_load_gateA()
{
	// Check for spawns points of the current map
	new cfgdir[32], mapname[42], filepath[100], linedata[64], point[3]
	get_configsdir(cfgdir, charsmax(cfgdir))
	get_mapname(mapname, charsmax(mapname))
	formatex(mapname, charsmax(mapname), "gate%s_%s", "A", mapname)
	formatex(filepath, charsmax(filepath), SPAWNS_URL, cfgdir, mapname)
	
	// check file exit
	if (!file_exists(filepath))
	{
		return;
	}
	
	// Load spawns points
	new file = fopen(filepath,"rt"), row[4][6]
	while (file && !feof(file))
	{
		fgets(file, linedata, charsmax(linedata))
		
		// invalid spawn
		if(!linedata[0] || str_count(linedata,' ') < 2) continue;
		
		// get spawn point data
		parse(linedata,row[0],5,row[1],5,row[2],5,row[3],5)
		
		// set spawnst
		point[0] = str_to_num(row[1])
		point[1] = str_to_num(row[2])
		point[2] = str_to_num(row[3])
		if (is_point(point))
		{
			g_spawnsA[g_total_spawnsA][0] = point[0]
			g_spawnsA[g_total_spawnsA][1] = point[1]
			g_spawnsA[g_total_spawnsA][2] = point[2]
			g_spawnsA[g_total_spawnsA][3] = str_to_num(row[0])
	
			// increase spawn count
			g_total_spawnsA ++
			if (g_total_spawnsA>=MAX_SPAWNS) break;
		}
	}
	if (file) fclose(file)
	
	// notice
	if (g_total_spawnsA)
	{
		//
	}
}

spawn_load_gateB()
{
	// Check for spawns points of the current map
	new cfgdir[32], mapname[42], filepath[100], linedata[64], point[3]
	get_configsdir(cfgdir, charsmax(cfgdir))
	get_mapname(mapname, charsmax(mapname))
	formatex(mapname, charsmax(mapname), "gate%s_%s", "B", mapname)
	formatex(filepath, charsmax(filepath), SPAWNS_URL, cfgdir, mapname)
	
	// check file exit
	if (!file_exists(filepath))
	{
		return;
	}
	
	// Load spawns points
	new file = fopen(filepath,"rt"), row[4][6]
	while (file && !feof(file))
	{
		fgets(file, linedata, charsmax(linedata))
		
		// invalid spawn
		if(!linedata[0] || str_count(linedata,' ') < 2) continue;
		
		// get spawn point data
		parse(linedata,row[0],5,row[1],5,row[2],5,row[3],5)
		
		// set spawnst
		point[0] = str_to_num(row[1])
		point[1] = str_to_num(row[2])
		point[2] = str_to_num(row[3])
		if (is_point(point))
		{
			g_spawnsB[g_total_spawnsB][0] = point[0]
			g_spawnsB[g_total_spawnsB][1] = point[1]
			g_spawnsB[g_total_spawnsB][2] = point[2]
			g_spawnsB[g_total_spawnsB][3] = str_to_num(row[0])
	
			// increase spawn count
			g_total_spawnsB++
			if (g_total_spawnsB>=MAX_SPAWNS) break;
		}
	}
	if (file) fclose(file)
	
	// notice
	if (g_total_spawnsB)
	{
		//
	}
}

is_point(point[3])
{
	if (!point[0] && !point[1] && !point[2]) return 0
	return 1
}

str_count(const str[], searchchar)
{
	new count, i, len = strlen(str)
	
	for (i = 0; i <= len; i++)
	{
		if(str[i] == searchchar)
			count++
	}
	
	return count;
}
