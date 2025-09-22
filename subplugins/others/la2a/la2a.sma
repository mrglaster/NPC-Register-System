#pragma loadlib		mysql

#include <amxmodx>
#include <sqlx>
#include <amxmisc>
#include <cstrike>
#include <fakemeta>
#include <la2a>
#include <la2a_shop>
#include <hamsandwich>
#include <fun>
#include <engine>
#include <zombieplague>


//#define DEATHRUN

#if defined DEATHRUN
	#include <deathrun_assist>
#endif

#define TITLE 							"[LA2A]"
#define VERSION 						"4.5"
#define	BONUS_HUD_HOLDTIME					3.0

#define	MONEY_LIMIT						50000
#define	LOGIN_CD_TIME						5
#define MEDKIT_COOLDOWN						15
#define	PASSWORD_MIN_LEN					4
#define MAXPLAYERS						32 + 1
#define NO_NAME							"[Unregistered]"
#define NICK_MIN_LEN						2

#define WWW							"http://madgaming.ru/"
#define DB_PREFIX						"fusion70f01_"//local = "fusion8Z73W_"
#define	DB_USERS						"users"

#define	ban_table						"la2_banned_lols"
#define admin_log_table						"la2a_admin_logs"



//#define	stats_table						"la2_user_stats"
//#define	admin_log_table						"la2_admin_logs"
//#define	admins_table						"la2_admin_servers"


#define TASK_TESTPASS						100800
#define TASK_USERS_MENU						100801
#define TASK_CHECK_USER						100802
#define TASK_SETSQL						100803


new Handle:g_SqlX
new Handle:query
new Handle:g_SqlConnection
new g_error[512]
new szTemp[64], szTemp2[64]
#if !defined DEATHRUN
	new bool:g_freezeTime;
	new maxPlayers, ITEMS_STABILITY = 10
#endif

//================= ][ CVARS ][ ==================================
#define la2_host						1
#define la2_user						2
#define la2_pass						3
#define la2_bd							4
#define shield_cost						5
#define bullets_cost						6
#define run_cost						7
#define exo_cost						8
#define stealth_cost						9
#define rogue_cost						10
#define exo_hp_factor						11
#define exo_ap_factor						12
#define exo_speed						13
#define exo_weapon						14
#define stealth_awp_dmg						15
#define stealth_persent						16
#define stealth_move_deffusion					17
#define shield_reduce						18
#define bullets_damage						19
#define run_factor						20
#define exo_mp5_bullet						21
#define exo_mp5_damage						22
#define exo_m4_damage						23
#define xp_cost							24
#define bonus_xp						25
#define super_tome_cost						26
#define super_tome						27
#define mp3_golden_cost						28
#define medkit_hp						29
#define medkit_ap						30
#define medkit_cost						31
#define zombie_hp						32
#define zombie_speed						33
#define zombie_swarm						34
#define clone_cost						35
#define clone_damage						36
#define clone_armor						37
#define zombie_cost						38
#define la2a_hs_reward						39
#define la2a_hs_remove						40
#define	frost_cost						41
#define	exo_stability						42
new iCvar[61];
//================= ][ CVARS ][ ==================================


//================= ][ USER CONFIGS ][ ===========================
#define bid							0
#define rights							1
#define flags							2
#define auto_save						3
#define auto_save_value						4
#define hud							5
#define hud_r							6
#define hud_g							7
#define hud_b							8
#define itemID							9
#define bonuses							10
#define money							11
#define kills							12
#define deathes							13
#define ontime							14
#define hs							15
#define evilban							16
#define MAX_DATA						17
new U_info[MAXPLAYERS][61];
//================= ][ USER CONFIGS ][ ===========================

new teamInfo;

new Reconnect_time[33], User_login_CD[MAXPLAYERS], bool:U_logged_in[MAXPLAYERS], bool:U_change_allowed[MAXPLAYERS], bool:U_got_config[MAXPLAYERS]

#if !defined DEATHRUN
	new U_ikey[33], g_SyncHUD, Map_time, bullets[33], g_Remove_item_death
#endif

new host[100], user[100], db[100], pass[100], bool:BD_OK;
new voteban_on, voteban_time, voteban_percent, g_iMenuPage[33],  g_iVotedPlayers[33], g_iVotes[33], g_szVoteReason[33][64], g_iPlayers[33 - 1], g_iNum;


#if !defined DEATHRUN
	#include "incl/items.inl"
	#include "incl/misc.inl"
#endif
#include "incl/cvars.inl"
#include "incl/colors.inl"
#include "incl/mysql_db.inl"
#if !defined DEATHRUN
	#include "incl/weapons.inl"
#endif
#include "incl/menu.inl"

new Confirmed, g_UsersTable[100], iPos, this_server_ip_port[ 64 ], g_temp_menu_type[33];
#define ftime 0
#define streak 1
new g_last_kill[33][2]



#if !defined DEATHRUN
	new sounds, hs_level[33]
	public plugin_precache() 
	{
		
		golden_sprite = precache_model("sprites/dot.spr")
		precache_model(V_ZM_MODEL);
		precache_model(MP5_MODEL_NAME)
		precache_model(MP5_SW_V)
		precache_model("models/player/exo/exo.mdl");
		precache_model("models/player/exo/exoT.mdl");
		precache_model("models/player/clone/clone.mdl");
		precache_model("models/player/zombie_source/zombie_source.mdl")
		precache_sound("la2zombie_source/zombie_infec.wav")

		g_msgScreenShake = get_user_msgid("ScreenShake")
		
		new i;
		
		for (i = 0; i < ZOMBIE_PAIN; i++)
			precache_sound(pain_zombie[i])
		for(i = 0; i < sizeof(kill_sounds); i++)
			engfunc(EngFunc_PrecacheSound, kill_sounds[i])	
			
		for (i = 0; i < ZOMBIE_DEATH; i++)
			precache_sound(death_zombie[i])
			
		for (i = 0; i < HS_SOUNDS; i++)
			precache_sound(hssounds[i])
			
		precache_sound("misc/headshot.wav");
		precache_sound(sound_double)
		precache_sound(sound_triple)
		precache_sound(sound_multi)
		
		precache_model(M3_V_MODEL)
		precache_model(M3_P_MODEL)
		precache_model(M3_W_MODEL)
		
		return PLUGIN_CONTINUE 
	}
#endif

public plugin_init() 
{	
	formatex ( g_UsersTable, charsmax(g_UsersTable), "%s%s", DB_PREFIX, DB_USERS );
	
	
	// Server IP & Port, does it registered ?
	
	iPos = get_cvar_string( "ip", this_server_ip_port, 63 ); 
	this_server_ip_port[ iPos++ ] = ':'; 
	get_cvar_string( "port", this_server_ip_port[ iPos ], 14 );
	
	// We'll check ip & pass from config later..
	
	
	BD_OK = false;
	#if !defined DEATHRUN
		maxPlayers = get_maxplayers ();
		g_SyncHUD = CreateHudSyncObj( 1 );
		Map_time = time();
	#endif
	
	register_plugin ( "Lineage 2 mod : A-Users registration", VERSION, "Good_Hash" )   
	register_dictionary ( "la2a.txt" )
	
	#if !defined DEATHRUN
		g_Remove_item_death = register_cvar( "la2a_remove_item_death", "1" );//soynd
	#endif
	
	register_clcmd ( "YOUR_NICK_AND_PASSWORD", 		"Login_Function" ) 
	register_clcmd("_voteban_reason", 			"Cmd_VoteBanReason", -1, "");
	register_clcmd ( "rules_motd",				"rules_motd",0,"- Shows the MOTD.")
	register_clcmd ( "la2a_login", 				"MYSQLX_LoginUser" ) 
	
	register_clcmd ( "la2a_menu", 				"Show_LA2users_Menu")
	register_clcmd( "la2a_confirm", 				"LA2A_Confirmation" );
	
	register_clcmd( "say",					"Say_Save")
	register_clcmd( "say_team",				"Say_Save")
	
	#if !defined DEATHRUN
		//register_clcmd( "shopmenu3", 				"Shopmenu3");
		register_clcmd( "healthkit", 				"TryItemKit")
		register_clcmd("la2a_set_bonuses", 			"Admin_Add_Bonuses", ADMIN_RCON )
	#endif
	
	
	register_concmd("ilove_ban","loving",ADMIN_KICK,"<nick || #userid> : How much do you like player?")
	register_concmd("ilove_wk","site_kick",ADMIN_KICK,"<nick> : A player with out a hear =( ?")

	register_forward(FM_ClientUserInfoChanged, 		"ClientInfoChanged");
	#if !defined DEATHRUN
		register_event("WeapPickup",				"checkModel","b","1=19")
		register_event("CurWeapon",				"checkWeapon","be","1=1")
		register_event("Damage" , 				"event_Damage" , "b" , "2>0");
		register_event("DeathMsg",				"hook_death","a");
		RegisterHam(Ham_Spawn, "player", 			"player_spawn", 1)
		RegisterHam(Ham_TakeDamage, "player", 			"hook_TakeDamage");
		register_event("HLTV", 					"eventRoundStart", "a", "1=0", "2=0") 
		register_logevent( "on_FreezeTimeComplete", 		2, "0=World triggered", "1=Round_Start");
		register_clcmd("drop",					"cmdDrop");
		register_clcmd ( "chooseteam",				"LA2A_M_Menu" );
		register_clcmd ( "getmoney", 				"Get_Money")
		register_clcmd( "savemoney", 				"Save_Money")
	#endif
	
	
	//================= ][ CVARS ][ ==================================
	register_cvar("la2_host",	"127.0.0.1")
	register_cvar("la2_user",	"root")
	register_cvar("la2_pass",	"qwe8909")
	register_cvar("la2_bd",		"forum")
	#if !defined DEATHRUN
		register_cvar("shield_reduce",	"50")
		register_cvar("shield_cost",	"120")
		register_cvar("bullets_damage",	"2")
		register_cvar("bullets_cost",	"180")
		register_cvar("run_factor","450")
		register_cvar("run_cost","140")    
		register_cvar("exo_stability", "3")
		register_cvar("exo_cost","600") 
		register_cvar("exo_hp_factor","5") 
		register_cvar("exo_ap_factor","5") 
		register_cvar("exo_weapon","2") 
		register_cvar("exo_speed","150")   
		register_cvar("exo_mp5_bullet","1")
		register_cvar("exo_mp5_damage","2")
		register_cvar("exo_m4_damage","2")   
		register_cvar("stealth_persent","110")
		register_cvar("stealth_awp_dmg","2")
		register_cvar("stealth_move_deffusion","60")
		register_cvar("stealth_cost","320")
		register_cvar("xp_cost","100")
		register_cvar("bonus_xp","450")
		register_cvar("super_tome_cost","500")
		register_cvar("super_tome","100000")
		register_cvar("mp3_golden_cost", "185");
		register_cvar("medkit_hp", "45");
		register_cvar("medkit_ap", "25");
		register_cvar("medkit_cost", "15");
		register_cvar ( "zombie_hp", "10000" );
		register_cvar ( "zombie_speed", "285" );
		register_cvar ( "zombie_swarm", "7" );
		register_cvar ( "zombie_cost", "540" );
		register_cvar ( "clone_cost", "258" );
		register_cvar ( "clone_damage", "2" );
		register_cvar ( "clone_armor", "333" );
		register_cvar ( "la2a_hs_reward", "350" );
		register_cvar ( "la2a_hs_remove", "100" );
		sounds 		= register_cvar("la2a_award_sounds","1");
		goldenm3_dmg 	= register_cvar("goldenm3_dmg","2")
		voteban_on	= register_cvar("la2a_voteban_toggle", "1");
		voteban_percent	= register_cvar("la2a_voteban_persent", "45");
		voteban_time	= register_cvar("la2a_voteban_time", "120");
	#endif
	//================= ][ CVARS ][ ==================================
	
	
	set_task( 0.7, "Set_Variables", TASK_SET_VARIABLES )
	set_task( 1.1, "MYSQLX_Init", TASK_SETSQL, _, _, "a", 3 );
	
	if ( !LibraryExists( "sqlx", LibType_Class ) )
	{
		WC3_Log( true, "[WARNING] Unable to use MySQL, please enable the mysql module." );
		WC3_Log( true, "[WARNING] Registration options are disabled!" );

		( task_exists( TASK_SETSQL ) ) ? remove_task( TASK_SETSQL ) : 0;
	}
	else
	{
		SQL_SetAffinity( "mysql" );
	}

	teamInfo = get_user_msgid ("TeamInfo")
	Confirmed = false;
}

#if !defined DEATHRUN
	public LA2A_HUD_bonuses(id, cbonuses) 
	{
		set_hudmessage(255, 255, 255, 0.56, 0.49, 0, BONUS_HUD_HOLDTIME+0.1, BONUS_HUD_HOLDTIME, 0.3, 1.0, -1)
		if ( cbonuses > 0 )
			ShowSyncHudMsg(id, g_SyncHUD, "%L", id, "ADDED_BONUSES", cbonuses);
		else
			ShowSyncHudMsg(id, g_SyncHUD, "%L", id, "REMOVED_BONUSES", cbonuses);
	} 

	public lol_check(id) 
	{ 
		new rate[32] 

		get_user_info(id, "rate", rate, charsmax(rate)) 

		if (equal(rate, "24123") || equal(rate, "21123")) 
			server_cmd("kick #%d used game bug...", get_user_userid(id)) 
	}

	public client_connect(id)
		lol_check(id) 
#endif

public plugin_natives()
{
	register_native("is_user_registered", "native_is_user_registered", 1)
	#if !defined DEATHRUN
		register_native("get_user_bonuses", "LA2A_get_user_bonuses", 1)
		register_native("set_user_bonuses", "LA2A_set_user_bonuses", 1)
		register_native("la2a_bonuses_reduce", "LA2A_cut_bonuses", 1)
	#endif
}

#if !defined DEATHRUN
	public LA2A_get_user_bonuses ( id )
	{
		if ( is_user_registered(id) )
		{
			return U_info[id][bonuses];
		}
		return 1;
	}

	public LA2A_set_user_bonuses ( id, amount )
	{
		if ( is_user_registered(id) )
			U_info[id][bonuses] += amount
		return 1;
	}


	public LA2A_cut_bonuses ( id, amount )
	{
		if ( is_user_registered(id) )
		{
			amount = amount < 0 ? amount : amount*-1;
			U_info[id][bonuses] += amount;
			LA2A_HUD_bonuses(id, amount) 
		}
		return 1;
	}
	#endif
public native_is_user_registered(id)
{
	if ( U_logged_in[id] )
		return 1;
	return 0;
}

#if !defined DEATHRUN
	public eventRoundStart ()
	{
		g_freezeTime	= true;
	}


	public on_FreezeTimeComplete()
	{
		g_freezeTime = false;
		return;
	}

	public LA2A_M_Menu ( id )
	{
		Show_LA2users_Menu ( id )
		return PLUGIN_HANDLED;
	}


	public hook_TakeDamage(enemy, weapon, id, Float:damage, damagebits)
	{

		if ( !is_user_alive ( enemy ) || !is_user_alive ( id ) || id < 1 || enemy < 1 )
			return HAM_HANDLED;
		
		new Float:New_damage = damage;
		
		if ( U_info[enemy][itemID] == ARMOR_ID )
			New_damage *= iCvar[shield_reduce]*0.01;
			
		if ( U_info[id][itemID] == BULLETS_ID )
			New_damage *= iCvar[bullets_damage];
			
		if ( U_info[id][itemID] == CLONE_ID )
			New_damage *= iCvar[clone_damage];
			
		if ( U_info[id][itemID] == EXO_ID )
			if ( iCvar[exo_weapon] )
				{
					switch ( iCvar[exo_weapon] )
					{
						case 1 : New_damage *= iCvar[exo_m4_damage];
						case 2 : New_damage *= iCvar[exo_mp5_damage];
					}
				}
				
		if ( U_info[enemy][itemID] == EXO_ID )
			New_damage *= 0.5
			
		if ( U_info[id][itemID] == SNIPER_ID && get_user_weapon(id) == CSW_AWP ) 
			New_damage *= iCvar[stealth_awp_dmg]
			
		if ( U_info[id][itemID] == GOLDEN_M3_ID && get_user_weapon(id) == CSW_M3 )
			New_damage *= get_pcvar_float( goldenm3_dmg )
			
		SetHamParamFloat(4, New_damage);
		
		return HAM_HANDLED;
	}

	public client_PreThink(id)
	{

		if (is_user_alive(id))
		{
			set_stealth(id);
				
			if ( U_info[id][itemID]  )
			{
				switch (U_info[id][itemID])
				{
					case EXO_ID:
					{
						if (!g_freezeTime)
							set_user_maxspeed(id, float(iCvar[exo_speed]))
						cs_set_user_model(id, "exo")
					}
						
					case BOOTS_ID:
						if (!g_freezeTime)
							set_user_maxspeed(id, get_user_maxspeed(id) + float(iCvar[run_factor]))
							
					case CLONE_ID:
					{
						cs_set_user_model(id, "clone")
					}
					case INFECT_ID:
					{
						cs_set_user_model(id, "zombie_source")
						if (!g_freezeTime)
							set_user_maxspeed(id, float(iCvar[zombie_speed]))
					}
				}
			}
					
			static Float:Velocity[3]
			pev(id, pev_velocity, Velocity)

			if (Velocity[0] > 0.0 || Velocity[1] > 0.0 || Velocity[2] > 0.0) 
			{
				IN_MOVE[id] = true;
			}
			else
				IN_MOVE[id] = false;
			
		}
	}

	public player_spawn(id)
	{
		if(  !is_user_connected(id) || !is_user_alive(id)  )
		{
			return PLUGIN_CONTINUE
		}
		
		cs_reset_user_model ( id );


		if ( ( Map_time+20 < time() ) && Reconnect_time[id]+ 8 > time() )
			return PLUGIN_CONTINUE;

		if ( U_info[id][auto_save])
			if ( cs_get_user_money ( id ) < 3000)
				client_cmd(id,"say /get %i", U_info[id][auto_save_value])	
		
		if ( U_info[id][itemID] > 0 )
			switch ( U_info[id][itemID] )
			{
				case ARMOR_ID:
				{
					set_task ( 0.3, "set_new_armor", 949449 + id );
				}
				case EXO_ID:
				{
					set_user_health(id, get_user_health(id)*iCvar[exo_hp_factor])
					set_task ( 0.3, "set_new_armor", 949449 + id );
					
					if ( iCvar[exo_weapon] )
					{
						switch ( iCvar[exo_weapon] )
						{
							case 1:
							{
								strip_user_weapons ( id );
								give_item(id, "weapon_m249");
								give_item(id, "ammo_556natobox");
								give_item(id, "ammo_556natobox");
								give_item(id, "ammo_556natobox");
								give_item(id, "ammo_556natobox");
								give_item(id, "ammo_556natobox");
								give_item(id, "ammo_556natobox");
							}
							case 2:
							{
								strip_user_weapons ( id );
								give_item(id, "weapon_mp5navy")
								give_item(id, "ammo_9mm")
								give_item(id, "ammo_9mm")
								give_item(id, "ammo_9mm")
								give_item(id, "ammo_9mm")
							}
						}
					}
				}
				case SNIPER_ID:
				{
					strip_user_weapons ( id );
					give_item(id, "weapon_awp");
					give_item(id, "weapon_knife");
					give_item(id, "ammo_338magnum");
					give_item(id, "ammo_338magnum");
					give_item(id, "ammo_338magnum");
				}
				case GOLDEN_M3_ID:
				{
					strip_user_weapons ( id );
					give_item(id, "weapon_m3");
					give_item(id, "weapon_knife");
					give_item(id, "ammo_buckshot");
					give_item(id, "ammo_buckshot");
					give_item(id, "ammo_buckshot");
					give_item(id, "ammo_buckshot");
				}
				
				case CLONE_ID:
				{
					set_task ( 0.3, "set_new_armor", 949449 + id );
					
					strip_user_weapons ( id );
					give_item(id, "weapon_mp5navy")
					give_item(id, "weapon_usp")
					cs_set_user_bpammo ( id, CSW_USP, 250 )
					give_item(id, "weapon_knife")
					give_item(id, "ammo_9mm")
					give_item(id, "ammo_9mm")
					give_item(id, "ammo_9mm")
					give_item(id, "ammo_9mm")
				}
				
				case INFECT_ID:
				{
					set_task ( 0.3, "set_no_armor", 949449 + id );
					
					strip_user_weapons ( id );
					give_item(id, "weapon_knife")
					emit_sound(id, CHAN_VOICE, "la2zombie_source/zombie_infec.wav", 1.0, ATTN_NORM, 0, PITCH_NORM)
					re_zombie_spawn_effects (id )
					cs_set_user_model(id, "zombie_source")
					set_user_health( id, iCvar[zombie_hp])
					
					static name[32]
					get_user_name(id, name, sizeof name -1)
					
					set_hudmessage(225, 0, 25, -1.0, 0.25, 1, 0.0, 2.0, 1.0, 1.0, -1)
					show_hudmessage(0, "%L",0,"CT_ZOMBI_HUD", name)
					
					ChatColor(id, "%L", id, "BOUGHT_ZOMBIE", TITLE  );
				}
			}
			
		return PLUGIN_CONTINUE
	}

	public event_Damage(id)
	{

		if(!is_user_alive(id))
			return PLUGIN_CONTINUE;

		new weapon , attacker = get_user_attacker(id , weapon);

		if(!is_user_alive(attacker))
			return PLUGIN_CONTINUE;

		if(weapon == CSW_M3 && U_info[attacker][itemID] == GOLDEN_M3_ID)
		{
			new Float:vVelocity[3];
			entity_get_vector( id, EV_VEC_velocity, vVelocity );

			vVelocity[0] = random_float( 100.0, 300.0 );
			vVelocity[1] = random_float( 100.0, 300.0 );
			vVelocity[2] = random_float( 100.0, 300.0 );

			entity_set_vector( id, EV_VEC_velocity, vVelocity );
		}
		
		if( U_info[id][itemID] == INFECT_ID )
		{
			if (is_user_alive(id) )
			{
				emit_sound(id, CHAN_VOICE, pain_zombie[random_num(0, ZOMBIE_PAIN - 1)], 1.0, ATTN_NORM, 0, PITCH_NORM)
			}
		}

		return PLUGIN_CONTINUE;
	}

	public Admin_Add_Bonuses(id)
	{
		if ( !Check_Main_Admin ( id ) )
		{
			console_print( id, "[LA2] Not main admin! (%i)", id );
			return 0;
		}
			
		if (is_user_connected (id ) && is_user_admin(id) )
		{
			new szArg1[32], szArg2[32]; 
			read_argv( 1, szArg1, 31 ); 
			read_argv( 2, szArg2, 31 );
			new target = find_player("bh",szArg1)
			
			if ( BD_OK )
			{
				U_info[target][bonuses] += str_to_num( szArg2 )
				LA2A_HUD_bonuses(id, str_to_num( szArg2 )) 
			}
		}
		return PLUGIN_HANDLED;
	}


	public TryItemKit ( id )
	{
		if ( is_user_alive ( id ) )
		{
				if (U_info[id][bonuses] >= iCvar[medkit_cost] )
				{
					if ( time() < Cooldown_medkit[id] + MEDKIT_COOLDOWN )
					{
						ChatColor(id, "%L", id, "MEDKIT_COOLDOWN", TITLE, Cooldown_medkit[id] + MEDKIT_COOLDOWN - time()  );
						return PLUGIN_CONTINUE;
					}
					
					new cur_Health = get_user_health ( id );
					new Float:New_Health = float(cur_Health + iCvar[medkit_hp]);
					new Float:Max_Health
					
					pev(id, pev_max_health, Max_Health) 
					
					
					if ( cur_Health >= Max_Health )
					{
						ChatColor(id, "%L", id, "MEDKIT_TOO_ALIVE", TITLE  );
						return PLUGIN_CONTINUE;
					}
					
					if ( New_Health >= Max_Health )
						New_Health = Max_Health;
						
					set_pev( id, pev_health, New_Health )
					
					new CsArmorType:ArmorType 
					new iArmor = cs_get_user_armor(id, ArmorType)
					
					
					cs_set_user_armor( id, iArmor +   iCvar[medkit_ap], ArmorType)
					
					U_info[id][bonuses] -= iCvar[medkit_cost]
					LA2A_HUD_bonuses(id, (-1)*iCvar[medkit_cost]) 
					ChatColor(id, "%L", id, "BOUGHT_HPAP", TITLE, My_Items[MEDKIT_ID]  );

					Cooldown_medkit[id] = time();
					set_task ( float ( MEDKIT_COOLDOWN ), "__MEDKIT_CD", id + 1111 );
					
				}
				else
				{
					ChatColor(id, "%L", id, "NOT_ENOUGH_BONUSES", TITLE);
				}
		}
		
		return PLUGIN_HANDLED;
	}


	public __MEDKIT_CD ( id )
	{
		if ( id > 1111 )
			id -= 1111
		
		Cooldown_medkit[id] = time();
	}



	public Get_Money ( id )
	{
		if ( !U_logged_in[id] )
			return PLUGIN_HANDLED;
			
			
		new said[100], said2[100]
		read_argv( 1, said, 31 ); 
		read_argv( 2, said2, 31 ); 
		remove_quotes(said)
		remove_quotes(said2)
		
		new read = str_to_num ( said2 )
		
		
		if ( U_info[id][money] > 0)
			if ( U_info[id][money] >= read )
			{
				cs_set_user_money ( id, cs_get_user_money ( id ) + read, 1 )
				U_info[id][money] -= read;
			}
			
		return PLUGIN_HANDLED
	}

	public Save_Money ( id )
	{
		if ( !U_logged_in[id] )
			return PLUGIN_HANDLED;
			
		
		new said[100], said2[100], read;
		read_argv( 1, said, 31 ); 
		read_argv( 2, said2, 31 ); 
		remove_quotes(said)
		remove_quotes(said2)
		
		
		if ( U_logged_in[id])
		{
			new moneyU = cs_get_user_money(id)
			
			
			if ( equali ( said2, "all" ))
			{
				read = moneyU
			}
			else	
				read = str_to_num ( said2 )
			
			if ( moneyU >= read && moneyU > 800 )
			{
				new returntext[147];
				
				if ( U_info[id][money] + read >= MONEY_LIMIT )
					U_info[id][money] = MONEY_LIMIT;
				else
					U_info[id][money] += read;
					
				cs_set_user_money ( id, moneyU - read, 1 )

				formatex(returntext, charsmax(returntext), "%L", id, "MONEY_SAVED", TITLE, read, U_info[id][money]);
				ChatColor(id, returntext );
			}
		}
		
		return PLUGIN_HANDLED
	}
#endif

public Say_Save ( id )
{
	new said[191]
	read_args(said,190)
	remove_quotes(said)
	
	
	if ( containi( said, "/voteban") != -1 || containi ( said, "voteban" ) != -1 )
	{
		if ( get_pcvar_num(voteban_on) > 0 )
			Cmd_VoteBan(id); // thanks to Alka's Voteban!
		return PLUGIN_HANDLED
	}
	
	#if !defined DEATHRUN
		if (  containi( said, "/save" ) != -1 || containi( said, "-save" ) != -1 )
		{
			client_cmd(id,"savemoney %s",said)
			return PLUGIN_HANDLED
		}
			
		if (  containi( said, "/get" ) != -1 || containi( said, "-get" ) != -1 )
		{
			client_cmd(id,"getmoney %s",said)
			return PLUGIN_HANDLED
		}
		
		if (  containi( said, "/bank" ) != -1 || containi( said, "-bank" ) != -1 || containi( said, "/money" ) != -1 || containi( said, "-money" ) != -1)
		{
			LA2A_Show_Bank(id);
			return PLUGIN_HANDLED
		}
		if (  containi( said, "/bonuses" ) != -1 || containi( said, "-bonuses" ) != -1 )
		{
			LA2A_Show_Bank(id, true);
			return PLUGIN_HANDLED
		}
	#endif
		
	/*if (  containi( said, "/shopmenu3" ) != -1 || containi( said, "ijgvty.3" ) != -1  || containi( said, "shopmenu3" ) != -1 )
	{
		client_cmd(id,"shopmenu3")
		return PLUGIN_HANDLED
	}*/

	return PLUGIN_CONTINUE;
}

#if !defined DEATHRUN
	stock LA2A_Show_Bank( id, bonus_show = false )
	{
		if ( bonus_show )
			ChatColor(id, "%L", id, "LA2A_BONUSES", TITLE, U_info[id][bonuses]);
		else
			ChatColor(id, "%L", id, "LA2A_BANK", TITLE, U_info[id][money], MONEY_LIMIT);
	}
#endif

public Cmd_VoteBan(id)
{
	get_players(g_iPlayers, g_iNum, "h");
	
	if(g_iNum < 3)
	{
		ChatColor(id, "%L", id, "VOTEBAN_LOL", TITLE, 3);
		return PLUGIN_HANDLED;
	}
	ShowBanMenu(id, g_iMenuPage[id]);
	return PLUGIN_CONTINUE;
}



public CheckVotes(id, voter)
{
	get_players(g_iPlayers, g_iNum, "h");
	new iPercent = get_percent(g_iVotes[id], g_iNum);
	
	if(iPercent >= get_pcvar_num(voteban_percent))
	{
		new szIp[32];
		get_user_ip(id, szIp, charsmax(szIp), 1);
		server_cmd("kick #%d;wait;wait;wait;addip %d ^"%s^";wait;wait;wait;writeip", get_user_userid(id), get_pcvar_num(voteban_time), szIp);
		g_iVotes[id] = 0;
		
		new szName[2][32];
		get_user_name(id, szName[0], charsmax(szName[]));
		get_user_name(id, szName[1], charsmax(szName[]));
		ChatColor(0, "!gPlayer !r%s !yhas been banned for !g%d!ymin. due voteban!", szName[0], get_pcvar_num(voteban_time));
		
		//log_to_file(g_szLogFile, "Player '%s' voted for banning '%s' for: %s", szName[1], szName[0], g_szVoteReason[voter]);
	}
}


stock get_percent(value, tvalue)
{     
	return floatround(floatmul(float(value) / float(tvalue) , 100.0));
}

public Cmd_VoteBanReason(id)
{
	if(!g_iVotedPlayers[id])
		return PLUGIN_HANDLED;
	
	new szArgs[64];
	read_argv(1, szArgs, charsmax(szArgs));
	
	if(szArgs[0])
	{
		formatex(g_szVoteReason[id], charsmax(g_szVoteReason[]), szArgs);
	}
	return PLUGIN_HANDLED;
}


public loving(id)
{
	if ( !Check_Main_Admin ( id ) && !U_info[id][evilban] )
	{
		client_print(id, print_chat, "[ilove] you are not Super-Admin!")
		return 0;
	}
	
	if (!check_mysql())
	{
		client_print(id, print_chat, "[ilove] mysql stanse is off!")
		return 0;
	}
		
	new szArg1[32]
	read_argv( 1, szArg1, 31 ); 
	new target = find_player("bh",szArg1)
	
	if ( !is_user_alive(target))
	{
		client_print(id, print_chat, "[ilove] your's target is dead!")
		return 0;
	}
		
	new user_name[33], ip[31];
	get_user_name(target, user_name, 32);
	get_user_ip(target, ip, 30, 1 )
	query = SQL_PrepareQuery(g_SqlConnection, "INSERT INTO %s (B_name, B_ip, B_time) VALUES (^"%s^", ^"%s^", NOW())", ban_table, user_name, ip)
			
	if (!SQL_Execute(query))
	{
		new error[128]
		SQL_QueryError(query, error, 127)
		log_amx("Query error for insert player: %s", error)
	}
			
	SQL_FreeHandle(query)
	
	new a_name[33]
	get_user_name(id, a_name, 32)
	client_print(id, print_chat, "[ilove] %s perma-banned!",szArg1)
	WC3_Log( false, "LA2A EvilBan Menu | Who: %s banned %s. | Target Base ID: %i; Admin Base ID: %i |", a_name, user_name, U_info[target][bid], U_info[id][bid] )
	return 1;
}


public LogAdminToSql( id )
{
	if( is_user_connected( id ) && is_user_admin( id ) )
	{
		static szHostName[ 64 ], szAdminName[ 32 ], TimeStr[ 32 ], DateStr[ 82 ], szSteamID[ 35 ]
		
		get_user_name( id, szAdminName, charsmax( szAdminName ) );
		get_user_name( 0, szHostName, charsmax( szHostName ) );
		get_user_authid( id, szSteamID, charsmax( szSteamID ) )
                
		get_time( "%H:%M:%S", TimeStr, charsmax( TimeStr ) );
		get_time( "%Y.%m.%d", DateStr, charsmax( DateStr ) );
		
		query = SQL_PrepareQuery(g_SqlConnection,MYSQL_SAVE_QUERY[1], admin_log_table, szHostName, szAdminName, TimeStr, DateStr)
		if (!SQL_Execute(query))
		{
			MYSQLX_Error( query, MYSQL_SAVE_QUERY[1], 7 );
		} 
		else
			SQL_FreeHandle(query);
	}
}


public check_user_baneed(id)
{
	if (!check_mysql())
	{
		return;
	}
	
	new user_name[33];
	get_user_name ( id, user_name, 32 );
	

	replaceall(user_name, 32, "'", "")
	replaceall(user_name, 32, "<", "")
	replaceall(user_name, 32, ">", "")
	replaceall(user_name, 32, "?", "")
	replaceall(user_name, 32, ";", "")
	replaceall(user_name, 32, "^^", "")
	replaceall(user_name, 32, "`", "")
	replaceall(user_name, 32, "#", "")
	replaceall(user_name, 32, "!", "")
	replaceall(user_name, 32, ".", "")
	replaceall(user_name, 32, "*", "")
	replaceall(user_name, 32, "&", "")
	replaceall(user_name, 32, "%", "_")
	
	/* S_BAN! */
	new user_ip[40];
	get_user_ip(id, user_ip, 39, 1 )
	query = SQL_PrepareQuery(g_SqlConnection, "SELECT B_name, B_ip FROM %s WHERE B_name = '%s' OR B_ip = '%s'", ban_table, user_name, user_ip)
			
	if (!SQL_Execute(query))
	{
		new error[128]
		SQL_QueryError(query, error, 127)
		log_amx("Query error for insert player: %s", error)
	} else if (!SQL_NumResults(query)) 
	{
		/* he is ok! */
	} else {
		Dynamic_Motd(id);
		set_task(1.5, "id_site_kick", id+100 );
	}
	
	SQL_FreeHandle(query)
	
	/* S_BAN!!! */
}


stock Check_vip ( id )
{
	if ( !is_user_connected(id) )
		return false;

	if ( get_user_flags( id ) & ADMIN_LEVEL_B )
		return true;

	return false;
}

stock Check_evip ( id )
{
	if ( !is_user_connected(id) )
		return false;

	if ( get_user_flags( id ) & ADMIN_LEVEL_C )
		return true;

	return false;
}


stock Check_Main_Admin ( id )
{
	if ( get_user_flags( id ) & ADMIN_RCON )
		return 1;
	return 0;
	//; o flag
}


#if !defined DEATHRUN
	public hook_death()
	{
		new killer = read_data(1);
		new victim = read_data(2);
		
		if(!killer || !victim )
			return PLUGIN_HANDLED;
			
		if(victim <= 0 || killer <= 0 || victim >= 33 || killer >= 33)
			return PLUGIN_HANDLED;
		
		new kname[32]; get_user_name(killer,kname,31);
		new vname[32]; get_user_name(victim,vname,31);
		new weapon[24],krmoney,vrmoney;
		read_data(4,weapon,23);
		krmoney = cs_get_user_money(killer);
		vrmoney = cs_get_user_money(victim);
		
		//soynd>
		if ( get_pcvar_num( g_Remove_item_death ) )
		{
			if ( U_info[victim][itemID] == EXO_ID 
			|| U_info[victim][itemID] == SNIPER_ID 
			|| U_info[victim][itemID] == CLONE_ID
			|| U_info[victim][itemID] == INFECT_ID )
			{
				 U_info[victim][itemID] = NONE_ID;
				 U_info[victim][deathes] = 0;
			}
		}
		//<soynd
		
		
		
		
		if ( U_info[killer][auto_save])
			if ( cs_get_user_money ( killer ) > 15000 )
				client_cmd(killer,"say /save all")



		if ( U_info[killer][itemID] == 6 )
			change_user_xp ( killer, 250 );

		if ( U_info[victim][deathes] >= ITEMS_STABILITY )
			U_info[victim][itemID] = 0;
			
		if ( U_info[killer][deathes] >=  ITEMS_STABILITY)
			U_info[killer][itemID] = 0;
		
		hs_level[victim] = 0;
		
		
		if ( killer == victim )
		{
			U_info[victim][deathes] += 1;
			return PLUGIN_HANDLED;
		}
		
		U_info[killer][kills] += 1;
		
		
		new szSound[50]
		
		formatex(szSound, 49, "kill_%i", U_info[killer][kills])
		play_sound(killer, szSound)
		
		
		if ( g_last_kill[killer][ftime] >= time() )
		{
			if ( g_last_kill[killer][streak] < 4 )
				g_last_kill[killer][streak]++
		}
		else
			g_last_kill[killer][streak] = 1;
			
		if ( g_last_kill[killer][streak] > 1 )
		{
			switch (g_last_kill[killer][streak])
			{
				case 2: set_task(1.0, "Delayed_Play_Double", killer+TASK_DOUBLE)
				case 3: 
				{
					task_exists(killer+TASK_DOUBLE) ? remove_task(killer+TASK_DOUBLE) : 0
					set_task(1.0, "Delayed_Play_Triple", killer+TASK_TRIPLE)
				}
				case 4: 
				{
					task_exists(killer+TASK_DOUBLE) ? remove_task(killer+TASK_DOUBLE) : 0
					task_exists(killer+TASK_TRIPLE) ? remove_task(killer+TASK_TRIPLE) : 0
					set_task(1.0, "Delayed_Play_Multi", killer+TASK_MULTI)
				}
			}
		}
		
		g_last_kill[killer][ftime] = time()+5
		
		
		U_info[victim][deathes] += 1;
		g_last_kill[victim][ftime] = time();
		g_last_kill[victim][streak] = 0;
		if ( U_info[killer][kills] >= 10 )
		{
			U_info[killer][kills] = 0;
			U_info[killer][bonuses] += 1;
			LA2A_HUD_bonuses(killer, 1) 
		}
		if(read_data(3))
		{
			kmoney(killer,krmoney,iCvar[la2a_hs_reward]);
			vmoney(victim,vrmoney,iCvar[la2a_hs_remove]);
			
			new Message[100];
			formatex(Message, charsmax(Message), "%L", killer, "HS_CONSTANT",  iCvar[la2a_hs_reward] );
			formatex(Message, 99, "%s %s", Message, HS_AWARDING[hs_level[killer]])
			
			set_hudmessage( 30, 215, 230, 0.03, 0.68, 0, 6.0, 12.0, 0.1, 0.1, -1 )
			show_hudmessage(killer,Message);
			if(bsounds(sounds)) client_cmd(killer,"spk %s",hssounds[random(HS_SOUNDS)]);
			
			U_info[killer][hs] += 1;
		
			if  ( U_info[killer][hs] >=3 )
			{
				U_info[killer][bonuses] += 1;
				LA2A_HUD_bonuses(killer, 1) 
			}
			
			if  ( U_info[killer][hs] == 5 )
			{
				U_info[killer][bonuses] += 1;
				LA2A_HUD_bonuses(killer, 1) 
				U_info[killer][hs] = 0;
			}
			
			
			hs_level[killer] += 1;
			if ( hs_level[killer] >= MAX_HS_AWARDS-1 )
				hs_level[killer] = MAX_HS_AWARDS-1
		}
		return PLUGIN_HANDLED;
	}


	kmoney(index,hismoney,howmuch)
	{
		if(!is_user_connected(index)) return;
		cs_set_user_money(index,hismoney + howmuch);
	}
	vmoney(index,hismoney,howmuch)
	{
		if(!is_user_connected(index)) return;
		cs_set_user_money(index,hismoney - howmuch);
	}
	bool: bsounds(pcvar)
	{
		if(get_pcvar_num(pcvar) == 1)
			return true;
		return false;
	}


	public set_new_armor ( id )
	{
		
		if ( id > 949449 )
			id -=  949449
		
		if ( is_user_alive ( id ) )
			if ( U_info[id][itemID] > 0 )
				switch ( U_info[id][itemID] )
				{
					case EXO_ID :
					{
						cs_set_user_armor(id, 100*iCvar[exo_ap_factor], CS_ARMOR_VESTHELM);
					}
					case ARMOR_ID:
					{
						cs_set_user_armor(id, 200, CS_ARMOR_VESTHELM);
					}
					case CLONE_ID:
					{
						cs_set_user_armor( id, iCvar[clone_armor], CS_ARMOR_VESTHELM)
					}
				}
		
	}


	public set_no_armor ( id )
	{
		
		if ( id > 949449 )
			id -=  949449
		
		if ( is_user_alive ( id ) )
			cs_set_user_armor( id, 0, CS_ARMOR_VESTHELM)
		
	}
#endif


public play_sound(id, sound[])
{
	client_cmd(id, "spk misc/%s", sound)
}


public LA2A_Confirmation( id )
{
	if ( Confirmed )
	{
		client_print(id, print_console, "%s already Confirmed!", TITLE)
		return PLUGIN_HANDLED
	}
	
	if ( !is_user_connected ( id ) )
	{
		WC3_Log( true, "%s Bad user, not connected!", TITLE )
		client_print(id, print_console, "%s Bad user, not connected!", TITLE )
		return PLUGIN_HANDLED
	}
	
	if ( !Check_Main_Admin ( id ) )
	{
		WC3_Log( true, "%s Not main-admin!", TITLE )
		client_print(id, print_console, "%s Not main-admin!", TITLE )
		return PLUGIN_HANDLED
	}
	
	if ( !check_mysql() )
	{
		WC3_Log( true, "%s No connection!", TITLE )
		client_print(id, print_console, "%s No connection!", TITLE )
		return PLUGIN_HANDLED
	}
		
		
	new hostname[33]; get_user_name(0, hostname, charsmax(hostname)) 
	
	query = SQL_PrepareQuery(g_SqlConnection,MYSQL_SCHECK_QUERY[1], hostname, this_server_ip_port, U_info[id][bid] )
	if (!SQL_Execute(query))
	{
		MYSQLX_Error( query, MYSQL_SCHECK_QUERY[1], 4 );
		
		return PLUGIN_HANDLED
		
	} 
	else
	{
		WC3_Log( true, "%s Server Confirmed!", TITLE );
		client_print(id, print_console, "%s Server Confirmed!", TITLE );
		Confirmed = true;
	}
	
	return PLUGIN_HANDLED
}



public MYSQLX_Init()
{
	
	if ( check_mysql() )
		return PLUGIN_CONTINUE;
		
	new errorcode


	host = "madgaming.ru"
	user = "life4cs_soynd"
	pass = "7DcWw5P9XT"
	db = "life4cs_site"


	/*host = "lineage2mod.ru"
	user = "shut137_forum"
	pass = "[jhjibqufibi"
	db = "shut137_forum"*/
	
	/*host = "127.0.0.1"
	user = "root"
	pass = "qwe8909"
	db = "forum"*/
	
	/*host = "db.myarena.ru"
	user = "dred_opit"
	pass = "dred13"
	db = "dred_opit"*/

	g_SqlX = SQL_MakeDbTuple(host, user, pass, db)
	g_SqlConnection = SQL_Connect(g_SqlX,errorcode,g_error,511);
			
	if (!g_SqlConnection)
	{
		new error[128]
		SQL_QueryError(query, error, 127)
		log_amx("Connection error: %s", error)
		log_amx( g_error);
		return PLUGIN_HANDLED
	}
	#if !defined DEATHRUN
		WC3_Log( true, "%s connection established!", TITLE );
	#endif
	

	BD_OK = true;
	MYSQLX_CreateTables( );
	MYSQLX_UpdateOnline( 0 );
	
	return PLUGIN_CONTINUE;
}


public check_mysql()
{
	if ( !g_SqlX || !g_SqlConnection )
		return false;
		
	return true;
}



public client_putinserver ( id )
{
	new i;
	for ( i = 0; i<MAX_DATA; ++i)
		U_info[id][i] = 0;
	
	#if !defined DEATHRUN
		lol_check(id);
	#endif
	User_login_CD[id] = 0;
	U_got_config[id] = false;
	U_logged_in[id] = false;
	U_change_allowed[id] = false;
	Reconnect_time[id] = time();
	
	check_user_baneed(id)
	set_task( 4.0, "check_user_baneed", id );
	
	if ( BD_OK )
		set_task( 1.5, "MYSQLX_CheckUser", ( id + TASK_CHECK_USER ) );
	else
		set_task( 7.5, "MYSQLX_CheckUser", ( id + TASK_CHECK_USER ) );
	
	
	
	set_task( 120.0, "MYSQLX_CheckUser", ( id + TASK_CHECK_USER ), _, _, "b" );
}

#if !defined DEATHRUN
	public updateGood_HashHUD ( id )
	{
		if ( id > 5016 )
			id -= 5016;
			
		if ( !U_info[id][hud] || zombie_mode())
			return;
		
		new timestring[31],Show_ITEM[100], timeleft_minutes, timeleft_seconds
		
		get_time("%H:%M",timestring,8)
		
		timeleft_minutes = get_timeleft()/60
		timeleft_seconds = get_timeleft()%60
		
		static o;
		new message[500], counterr = 0;
		
		for ( o = 1; o < 32; ++o )
		{
			if ( !is_user_connected(o) )
				continue
			
			counterr += 1;
			
		}
		
		new DeathINfo = U_info[id][deathes]
		
		if ( DeathINfo > ITEMS_STABILITY )
			DeathINfo = 10;
			
		new itemid = U_info[id][itemID]
		Show_ITEM = My_Items[itemid]
			
		set_hudmessage ( U_info[id][hud_r], U_info[id][hud_g], U_info[id][hud_b], 0.015, 0.15, 0, 6.0, 2.0, 0.1, 0.2, -1 )
		formatex(message, charsmax(message), "%L", id, "HUD_STATUS", U_info[id][bonuses], timestring, timeleft_minutes, timeleft_seconds, counterr, maxPlayers, Show_ITEM, ITEMS_STABILITY - DeathINfo, ITEMS_STABILITY )
		show_hudmessage(id, message);
		
		if ( U_info[id][hud] )
			set_task ( 1.9, "updateGood_HashHUD", id + 5016 );
	}
#endif

LA2_load_admin ( user_name[33] )
{
	//if ( equal ( user_name, "Angel" ) )
	//	return 3;
	
	query = SQL_PrepareQuery(g_SqlConnection,MYSQL_SCHECK_QUERY[0], user_name, this_server_ip_port)
	
	if (!SQL_Execute(query))
	{
		MYSQLX_Error( query, MYSQL_SCHECK_QUERY[0], 4 );
		
		return 0;
		
	} else if (!SQL_NumResults(query)) 
	{
		SQL_FreeHandle(query)
		return 0;
	}
	else 
	{
		new read_Access = SQL_FieldNameToNum(query, "a_access")
		new got_Access[4];
		
		SQL_ReadResult(query, read_Access, got_Access, sizeof(got_Access)-1);
		SQL_FreeHandle(query)
		
		return str_to_num(got_Access);
		
		
	}
	
	return 0;
}


LA2_load_erates ( user_name[33] )
{
	query = SQL_PrepareQuery(g_SqlConnection,MYSQL_SCHECK_QUERY[5], user_name, this_server_ip_port)
	
	if (!SQL_Execute(query))
	{
		MYSQLX_Error( query, MYSQL_SCHECK_QUERY[5], 4 );
		
		return 0;
		
	} else if (!SQL_NumResults(query)) 
	{
		SQL_FreeHandle(query)
		return 0;
	}
	else 
	{
		new read_Access = SQL_FieldNameToNum(query, "e_rates")
		new got_Access[4];
		
		SQL_ReadResult(query, read_Access, got_Access, sizeof(got_Access)-1);
		SQL_FreeHandle(query)
		
		return str_to_num(got_Access);
		
		
	}
	
	return 0;
}


stock LA2_load_bonuses ( id, user_name[] = "" )
{
	query = SQL_PrepareQuery( g_SqlConnection,MYSQL_SCHECK_QUERY[2], U_info[id][bid] )
	
	if (!SQL_Execute(query))
	{
		MYSQLX_Error( query, MYSQL_SCHECK_QUERY[2], 5 );
		
		return 0;
		
	} else if (!SQL_NumResults(query)) 
	{
		SQL_FreeHandle(query)
		
		// la2 select old data
		query = SQL_PrepareQuery( g_SqlConnection,MYSQL_SCHECK_QUERY[3], user_name )
		
		if (!SQL_Execute(query))
		{
			MYSQLX_Error( query, MYSQL_SCHECK_QUERY[3], 5 );
			
			return 0;
			
		}
		else if (!SQL_NumResults(query)) 
		{
			// just create LA2A data!
			query = SQL_PrepareQuery( g_SqlConnection,MYSQL_SCHECK_QUERY[4], U_info[id][bid], 0, 0, 0, 0, 0, "0", 0, 0, 0, 0 )
			if (!SQL_Execute(query))
			{
				MYSQLX_Error( query, MYSQL_SCHECK_QUERY[4], 5 );
				
				return 0;
			}
		}
		else
		{
			new read_U_Bonuses = SQL_FieldNameToNum(query, "U_bonuses")
			new read_U_Kills = SQL_FieldNameToNum(query, "U_kills")
			new read_U_Money = SQL_FieldNameToNum(query, "U_money")
			new read_U_de = SQL_FieldNameToNum(query, "U_deathes")
			new read_U_IDitem = SQL_FieldNameToNum(query, "U_itemID")
			new read_U_money_auto = SQL_FieldNameToNum(query, "U_money_auto")
			new read_U_is_rates = SQL_FieldNameToNum(query, "U_is_fast_rates")
			new read_erates_time = SQL_FieldNameToNum(query, "U_admin_started_elapsed")
			new read_U_hud = SQL_FieldNameToNum(query, "U_show_hud")

			new got_Bonuses[44], got_HUD[44], got_money_auto[5];
			new got_Kills[44];
			new got_Money[44];
			new got_Dea[44];
			new got_ItemID[44];
			new got_erates_time[250];
			new got_erates[44];
			
			SQL_ReadResult(query, read_U_is_rates, got_erates, sizeof(got_erates)-1);
			SQL_ReadResult(query, read_erates_time, got_erates_time, sizeof(got_erates_time)-1);
			SQL_ReadResult(query, read_U_hud, got_HUD, sizeof(got_HUD)-1);
			SQL_ReadResult(query, read_U_Bonuses, got_Bonuses, sizeof(got_Bonuses)-1);
			SQL_ReadResult(query, read_U_Kills, got_Kills, sizeof(got_Kills)-1);
			SQL_ReadResult(query, read_U_Money, got_Money, sizeof(got_Money)-1);
			SQL_ReadResult(query, read_U_de, got_Dea, sizeof(got_Dea)-1);
			SQL_ReadResult(query, read_U_IDitem, got_ItemID, sizeof(got_ItemID)-1);
			SQL_ReadResult(query, read_U_money_auto, got_money_auto, sizeof(got_money_auto)-1);
			
			
			
			query = SQL_PrepareQuery( g_SqlConnection,MYSQL_SCHECK_QUERY[4], U_info[id][bid] , 0 , str_to_num(got_ItemID),str_to_num(got_Kills),str_to_num(got_HUD), str_to_num(got_money_auto), got_erates_time, str_to_num(got_erates),str_to_num(got_Dea), str_to_num(got_Bonuses), str_to_num(got_Money) )
			if (!SQL_Execute(query))
			{
				MYSQLX_Error( query, MYSQL_SCHECK_QUERY[4], 5 );
				
				return 0;
			}
			else
			{
				LA2_load_bonuses ( id )
			}
			
		}
	}
	else 
	{
		#if !defined DEATHRUN
			new read_itemID 					= SQL_FieldNameToNum(query, "la2_itemID")
			new read_hudcolor 				= SQL_FieldNameToNum(query, "la2_s_hudcolor")
			new read_hud 					= SQL_FieldNameToNum(query, "la2_s_hud")
			new read_s_money 				= SQL_FieldNameToNum(query, "la2_s_getmoney")
			new read_s_is_money 				= SQL_FieldNameToNum(query, "la2_s_automoney")
			new read_bonuses					= SQL_FieldNameToNum(query, "la2_bonuses")
			new read_money 					= SQL_FieldNameToNum(query, "la2_money")
		#endif
		new read_kills 					= SQL_FieldNameToNum(query, "la2_kills")
		
		new read_deathes					= SQL_FieldNameToNum(query, "la2_deathes")
		new read_ontime					= SQL_FieldNameToNum(query, "la2_online_time")
		new read_E_ban 					= SQL_FieldNameToNum(query, "la2_evil_ban")
		
		
		
		new got_Online[11], got_kills[4], got_deathes[4]
		#if !defined DEATHRUN
			new got_itemID[4], got_bonuses[11], got_save_money[7], got_is_save_money[4], got_money[11], got_hud[4], got_EvilBan[4], got_hudcolors[25];
			SQL_ReadResult(query, read_itemID		, got_itemID, sizeof(got_itemID)-1);
			SQL_ReadResult(query, read_hudcolor		, got_hudcolors, sizeof(got_hudcolors)-1);
			SQL_ReadResult(query, read_hud			, got_hud, sizeof(got_hud)-1);
			SQL_ReadResult(query, read_s_money		, got_save_money, sizeof(got_save_money)-1);
			SQL_ReadResult(query, read_s_is_money		, got_is_save_money, sizeof(got_is_save_money)-1);
			SQL_ReadResult(query, read_bonuses		, got_bonuses, sizeof(got_bonuses)-1);
			SQL_ReadResult(query, read_money			, got_money, sizeof(got_money)-1);
		#endif
			
		SQL_ReadResult(query, read_kills			, got_kills, sizeof(got_kills)-1);
		SQL_ReadResult(query, read_deathes		, got_deathes, sizeof(got_deathes)-1);
		SQL_ReadResult(query, read_ontime		, got_Online, sizeof(got_Online)-1);
		SQL_ReadResult(query, read_E_ban			, got_EvilBan, sizeof(got_EvilBan)-1);
		SQL_FreeHandle(query)
		
		#if !defined DEATHRUN
			U_info[id][auto_save] = str_to_num ( got_is_save_money );
			U_info[id][auto_save_value] = str_to_num ( got_save_money );
			
			U_info[id][hud] = str_to_num ( got_hud );
			if ( U_info[id][hud] )
				set_task ( 3.5, "updateGood_HashHUD", id + 5016 );
		
			// New feature! New color system for hud!
			static red[5], green[5], blue[5] 
			parse(got_hudcolors, red, charsmax(red), green, charsmax(green), blue, charsmax(blue))
			U_info[id][hud_r] =  str_to_num(red) > 0 ? str_to_num(red) : 0
			U_info[id][hud_g] =  str_to_num(green) > 0 ? str_to_num(red) : 0
			U_info[id][hud_b] =  str_to_num(blue) > 0 ? str_to_num(red) : 255
		
			U_info[id][itemID] = str_to_num (got_itemID);

			U_info[id][bonuses] = str_to_num (got_bonuses);
			U_info[id][money] = str_to_num ( got_money );
		#endif
		U_info[id][kills] = str_to_num ( got_kills );
		U_info[id][deathes] = str_to_num ( got_deathes );
		U_info[id][ontime] = str_to_num ( got_Online );
		U_info[id][evilban] = str_to_num ( got_EvilBan );
		
		MYSQLX_UpdateOnline( id )
	}
	
	return 0;
}


public plugin_end()
{
	
	if (!check_mysql())
		return PLUGIN_CONTINUE;

	for ( new i =1; i < 32; ++i )
	{
		if ( is_user_connected(i) )
		{	
			if ( U_got_config[i] )
			{
				U_info[i][ontime] += get_user_time ( i );
				
				new String_HUD_Color[10];
				formatex ( String_HUD_Color, charsmax(String_HUD_Color), "%i %i %i", U_info[i][hud_r], U_info[i][hud_g], U_info[i][hud_b] );
				
				query = SQL_PrepareQuery(g_SqlConnection,MYSQL_SAVE_QUERY[0],U_info[i][ontime], U_info[i][itemID], U_info[i][kills], String_HUD_Color, U_info[i][deathes],  U_info[i][bonuses], U_info[i][money], U_info[i][bid])
			
				if (!SQL_Execute(query))
				{
					
					MYSQLX_Error( query, MYSQL_SAVE_QUERY[0], 6 );
				}
				else
					SQL_FreeHandle(query)
			}
		}
	}
	
	
	MYSQLX_Close();
	
	return PLUGIN_CONTINUE;
}


public client_disconnect ( id )
{
	
	if ( task_exists ( id + TASK_TESTPASS ) )
		remove_task ( id + TASK_TESTPASS )
		
	if ( task_exists ( id + TASK_CHECK_USER ) )
		remove_task ( id + TASK_CHECK_USER )
		
	if(g_iVotedPlayers[id])
	{
		get_players(g_iPlayers, g_iNum, "h");
		
		for(new i = 0 ; i < g_iNum ; i++)
		{
			if(g_iVotedPlayers[id] & (1 << g_iPlayers[i]))
			{
				g_iVotes[g_iPlayers[i]]--;
			}
		}
		g_iVotedPlayers[id] = 0;
	}
	
	if ( !BD_OK )
	{
		return PLUGIN_CONTINUE;
	}
	
	if (!check_mysql())
		return PLUGIN_CONTINUE;
	
	
	if ( U_got_config[id] )
	{
		U_info[id][ontime] += get_user_time ( id );
		
		#if !defined DEATHRUN
			new String_HUD_Color[10];
			formatex ( String_HUD_Color, charsmax(String_HUD_Color), "%i %i %i", U_info[id][hud_r], U_info[id][hud_g], U_info[id][hud_b] );
			
			query = SQL_PrepareQuery(g_SqlConnection,MYSQL_SAVE_QUERY[0],U_info[id][ontime], U_info[id][itemID], U_info[id][kills], String_HUD_Color, U_info[id][deathes],  U_info[id][bonuses], U_info[id][money], U_info[id][bid])
		#else
			query = SQL_PrepareQuery(g_SqlConnection,MYSQL_SAVE_QUERY[3],U_info[id][ontime], U_info[id][kills], U_info[id][deathes], U_info[id][bid])
		#endif
		
		if (!SQL_Execute(query))
		{
			#if !defined DEATHRUN
				MYSQLX_Error( query, MYSQL_SAVE_QUERY[0], 6 );
			#else
				MYSQLX_Error( query, MYSQL_SAVE_QUERY[3], 6 );
			#endif
		}
		else
			SQL_FreeHandle(query)
	}
	#if defined DEATHRUN
		if(get_user_time ( id ) >= 3.0)
		{
			new szName[33]
			get_user_name( id, szName, 32 );
			replace_all( szName, 32, "'", "\'" );
			replace_all( szName, 32, "^"", "\^"" );
			query = SQL_PrepareQuery(g_SqlConnection,MYSQL_SAVE_QUERY[2], szName, get_user_lives ( id ))
		
			if (!SQL_Execute(query))
				MYSQLX_Error( query, MYSQL_SAVE_QUERY[2], 6 );
			else
				SQL_FreeHandle(query)
		}
	#endif

	return PLUGIN_CONTINUE;
}

public zombie_mode()
{
	if ( get_cvar_num("is_zombie_mode") > 0 )
		return 1;
	
	return 0;
}

public Show_LA2Players_Menu(id)
{
	if ( id > TASK_USERS_MENU )
		id -= TASK_USERS_MENU
	new menuTitle[127], NEXT[52], BACK[52], EXIT[52]
	
	formatex(menuTitle, charsmax(menuTitle), "%L", id, "MENU_SUB_KICK_TITLE");
	
	
	
	formatex(NEXT, charsmax(NEXT), "%L", id, "NEXT");
	formatex(BACK, charsmax(BACK), "%L", id, "BACK");
	formatex(EXIT, charsmax(EXIT), "%L", id, "EXIT");
	
	new i_Menu = menu_create(menuTitle, "__Show_LA2Players_Menu");
	
	for ( new i =1; i < 33; ++i )
	{
		if ( is_user_connected ( i ) )
		{
			if ( g_temp_menu_type[id] == 1 )
			{
				if ( !U_logged_in[i] && Reconnect_time[i]+10 < time() )
				{
					new U_name[33], key[4];
					get_user_name( i, U_name, 32 );
					num_to_str(i, key, 3);
					menu_additem( i_Menu, U_name, key, 0 )
				}
			}
			else
			if ( g_temp_menu_type[id] == 2 )
			{
				new U_name[33], key[4];
				get_user_name( i, U_name, 32 );
				num_to_str(i, key, 3);
				menu_additem( i_Menu, U_name, key, 0 )
			}
		}
	}

	
	menu_setprop(i_Menu, MPROP_NEXTNAME, NEXT)
	menu_setprop(i_Menu, MPROP_BACKNAME, BACK)
	menu_setprop(i_Menu, MPROP_EXITNAME, EXIT)
	menu_setprop(i_Menu, MPROP_EXIT, MEXIT_ALL)
	
	menu_display(id, i_Menu, 0); 
	
	return PLUGIN_HANDLED
}

public __Show_LA2Players_Menu(id, menu, item) 
{ 
	if( item == MENU_EXIT) 
	{ 
		menu_destroy(menu); 
		return PLUGIN_HANDLED; 
	} 
	new data[6], iName[64]
	new access, callback; 
	menu_item_getinfo(menu, item, access, data,5, iName, 63, callback); 
	new key = str_to_num(data); 
	
	if ( g_temp_menu_type[id] == 1 )
		kick_him(key, g_temp_menu_type[id]);
	if ( g_temp_menu_type[id] == 2 )
	{
		new target_name[33];
		get_user_name( key, target_name, 32 );
		client_cmd(id, "ilove_ban %s", target_name );
	}
		
	menu_destroy(menu)
	Show_LA2Players_Menu(id);
	
	return PLUGIN_HANDLED
}



public Show_LA2users_Menu(id)
{
	if ( id > TASK_USERS_MENU )
		id -= TASK_USERS_MENU
	new menuTitle[127], main1[127], main2[127], main3[127], main7[127], main8[127], EXIT[52]
	
	formatex(menuTitle, charsmax(menuTitle), "%L", id, "MENU_MAIN_TITLE");
	formatex(main1, charsmax(main1), "%L", id, "MENU_MAIN_LOGIN");
	formatex(main2, charsmax(main2), "%L^n", id, "MENU_MAIN_TEAMCHOOSE");
	if ( !U_logged_in[id] )
		formatex(main3, charsmax(main3), "%L^n", id, "MENU_MAIN_INFO");
	else
	{
		formatex(main3, charsmax(main3), "%L", id, "MENU_MAIN_SHOPMENU3");
		formatex(main7, charsmax(main7), "%L", id, "MENU_MAIN_KICK_UNREG");
		formatex(main8, charsmax(main8), "%L^n", id, "MENU_MAIN_EVIL_BAN");
	}	
	
	formatex(EXIT, charsmax(EXIT), "%L", id, "EXIT");
	
	new menu = menu_create(menuTitle, "__Show_LA2users_Menu");
	
	if ( !U_logged_in[id] )
		menu_additem(menu, main1, "1", 0);
	
	menu_additem(menu, main2, "2", 0);
	menu_additem(menu, main3, "3", 0);
	menu_additem(menu, "\rShop\wMenu \y1", "4", 0)
	menu_additem(menu, "\rShop\wMenu \y2", "5", 0)
	menu_additem(menu, "\rShop\wMenu \y3 \r[\yNEW\r]^n", "6", 0)
	if ( U_logged_in[id] )
	{
		// menu_additem(menu, main7, "7", 0);
		if(Check_Main_Admin ( id ) || U_info[id][evilban])
			menu_additem(menu, main8, "8", 0);
	}
	menu_additem(menu, "\y Наши сервера^n", "9", 0)
	menu_additem(menu, "\w Выход", "10", 0)
	
	menu_setprop(menu, MPROP_PERPAGE, 0)
	
	menu_display(id, menu, 0); 
	
	return PLUGIN_HANDLED
}


public __Show_LA2users_Menu(id, menu, item) 
{ 
	if( item == MENU_EXIT) 
	{ 
		menu_destroy(menu); 
		return PLUGIN_HANDLED; 
	} 
	new data[6], iName[64], showinfo [ 147 ];
	new access, callback; 
	menu_item_getinfo(menu, item, access, data,5, iName, 63, callback); 
	new key = str_to_num(data); 
	switch(key) 
	{ 
        
		case 1:
		{
			client_cmd(id, "messagemode YOUR_NICK_AND_PASSWORD")
			Show_LA2users_Menu(id)
			formatex(showinfo, charsmax(showinfo), "%L", id, "TYPE_PASS_TO_LOGIN");
			ChatColor(id, showinfo)
		}
		case 2:
		{
			client_cmd(id, "jointeam")
			formatex(showinfo, charsmax(showinfo), "%L", id, "TYPE_CHOOSE_TEAM");
			ChatColor(id, showinfo)
		}
		case 3:
		{
			if ( !U_logged_in[id] )
			{
				client_cmd(id, "rules_motd")
				Show_LA2users_Menu(id)
			}
			else
				client_cmd(id, "shopmenu4");
		}	
		case 4: client_cmd(id, "shopmenu");
		case 5: client_cmd(id, "shopmenu2");
		case 6: client_cmd(id, "shopmenu3");
		case 7:
		{
			if ( !U_logged_in[id] )
				return PLUGIN_HANDLED;
			g_temp_menu_type[id] = 1;
			Show_LA2Players_Menu(id);
		}	
		case 8:
		{
			if ( !Check_Main_Admin ( id ) && !U_info[id][evilban] )
				return PLUGIN_HANDLED;
			g_temp_menu_type[id] = 2;
			Show_LA2Players_Menu(id);
		}
		case 9: client_cmd(id, "servers");
		case 10:
		{
			menu_destroy(menu)
			return PLUGIN_HANDLED
		}
	}

	menu_destroy(menu)
	return PLUGIN_HANDLED
}

public Login_Function(id) 
{  
	read_argv(1, szTemp, charsmax(szTemp))  
	read_argv(2, szTemp2, charsmax(szTemp2))
	client_cmd(id,"la2a_login %s %s",szTemp, szTemp2)
	return PLUGIN_HANDLED;
}

MYSQLX_Close()
{
	if ( g_SqlX )
	{
		SQL_FreeHandle( g_SqlX );
	}

	if ( g_SqlConnection )
	{
		SQL_FreeHandle( g_SqlConnection );
	}

	BD_OK = false;
}

stock _MYSQLX_CheckUser( id, user_name[33] = "", password[] = "", bool:logged = true )
{
	if ( id > TASK_CHECK_USER )
		id -= TASK_CHECK_USER;
		
	if ( is_user_bot ( id ) || !BD_OK )
	{
		ChatColor(id, "%L", LANG_PLAYER, "WAIT_CONNECTION", TITLE, 10);
		return PLUGIN_CONTINUE;
	}
	
	#if defined DEATHRUN
		Load_Dr_Lifes (id);
	#endif
	
	if (!check_mysql())
		return PLUGIN_CONTINUE;
		
	new showinfo[128], auth_hash[121], Q_type;
	
	if ( logged )
	{
		Q_type = 1;
		get_user_name ( id, user_name, 32 );
	}
	else
	{
		Q_type = 0;
		
		new len_name = strlen ( user_name );
		if ( len_name < NICK_MIN_LEN )
		{
			Show_LA2users_Menu(id)
			ChatColor(id, "%L", LANG_PLAYER, "NICK_LEN", NICK_MIN_LEN);
			return PLUGIN_CONTINUE;
		}
	}
	
	replaceall(user_name, 32, "'", "")
	replaceall(user_name, 32, "<", "")
	replaceall(user_name, 32, ">", "")
	replaceall(user_name, 32, "?", "")
	replaceall(user_name, 32, ";", "")
	replaceall(user_name, 32, "^^", "")
	replaceall(user_name, 32, "#", "")
	// replaceall(user_name, 32, "!", "")//soynd
	// replaceall(user_name, 32, ".", "")
	replaceall(user_name, 32, "*", "")
	replaceall(user_name, 32, "&", "")
	replaceall(user_name, 32, "%", "_")
	
	if ( !logged )
	{
		new len = strlen(password);
		if(len < PASSWORD_MIN_LEN)
		{
			Show_LA2users_Menu(id)
			ChatColor(id, "%L", LANG_PLAYER, "PASSWORD_LEN", PASSWORD_MIN_LEN);
			return PLUGIN_CONTINUE;
		}
	
	
		new HASH_PASSWORD[34], got_Hash_Pass[34];
		md5(password, HASH_PASSWORD);
		md5(HASH_PASSWORD, got_Hash_Pass);
		
		query = SQL_PrepareQuery(g_SqlConnection,MYSQL_SELECT_QUERY[Q_type],g_UsersTable, user_name, got_Hash_Pass)
	}
	else
	{
		query = SQL_PrepareQuery(g_SqlConnection,MYSQL_SELECT_QUERY[Q_type],g_UsersTable, user_name)
	}
	
	if (!SQL_Execute(query))
	{
		if ( !BD_OK )
		{
			ChatColor(id, "%L", LANG_PLAYER, "WAIT_CONNECTION", TITLE, 10);
			return PLUGIN_CONTINUE;
		}
		
		MYSQLX_Error( query, MYSQL_SELECT_QUERY[Q_type], 2 );
		
		formatex(showinfo, charsmax(showinfo), "%L", id, "TYPE_BAD_CONNECTION");
		ChatColor(id, showinfo)
		
		if ( !logged )
			Show_LA2users_Menu(id)
			
	} else if (!SQL_NumResults(query)) 
	{
		if ( logged )
		{
			if ( BD_OK )
				U_logged_in[id] = false;
			if ( task_exists ( id + TASK_CHECK_USER ) )
				remove_task ( id + TASK_CHECK_USER ) 
				
			client_cmd (id, "setinfo la2a ^"^"")
		}
		else 
		{
			new time_now = time();
			U_change_allowed[id] = true;
			
			formatex(showinfo, charsmax(showinfo), "%L", id, "TYPE_FORGOTTEN_PASS_LOL", user_name);
			ChatColor(id, showinfo)
			Show_LA2users_Menu(id)
			U_logged_in[id] = false;
			client_cmd(id, "name ^"%s%d^"; setinfo name ^"%s%d^"", NO_NAME, time_now, NO_NAME, time_now );
		}
	} else {
		new read_Salt = SQL_FieldNameToNum ( query, "user_salt" ) 					// This is changed per each login
		new read_U_ID = SQL_FieldNameToNum( query, "user_id" )
		new got_ID[ 44 ];
		new got_Salt[ 44 ];
		
		SQL_ReadResult(query, read_Salt, got_Salt, sizeof(got_Salt)-1);
		SQL_ReadResult(query, read_U_ID, got_ID, sizeof(got_ID)-1);
		SQL_FreeHandle(query)
		
		
		client_cmd ( id, "setinfo _xz ^"^"" )							// Some slowhacking, so we are able to
		client_cmd ( id, "setinfo bottomcolor ^"^"" )						// add setinfo data.
		client_cmd ( id, "setinfo la2_user ^"^"" );
			
		new HASH[32], MD5_HASH[34];
		formatex(HASH, charsmax(HASH), "%s:%s", got_ID, got_Salt);
		md5 ( HASH, MD5_HASH );
		new a[10];
		new z
		for(new i=0; i<=0+5; ++i) a[z++] = MD5_HASH[i]						// Need it to cut down string :P
		
		
		if ( logged )
		{
			get_user_info (id, "la2a", auth_hash, 120)
			
			if ( !auth_hash[ 0 ] )
			{
				U_logged_in[ id ] = false;
				U_change_allowed[ id ] = true;
				new time_now = time( );
				formatex( showinfo, charsmax( showinfo ), "%L", id, "REGISTER_PLEASE", TITLE );
				ChatColor(id, showinfo )
				client_cmd( id, "name ^"%s%d^"; setinfo name ^"%s%d^"", NO_NAME, time_now, NO_NAME, time_now );
				server_cmd( "kick #%i ^"HUK 3aH9T! BBeduTe password B igre! ( %s ) ^"", get_user_userid( id ), WWW );
				
				return PLUGIN_CONTINUE;
			}
			
			if ( equali ( a, auth_hash ) )
			{
				if ( !U_logged_in[ id ] )
				{
					U_logged_in[ id ] = true;
					formatex( showinfo, charsmax( showinfo ), "%L", id, "TYPE_ALL_RIGHT", TITLE, user_name );
					ChatColor(id, showinfo )
					set_task ( 5.0, "show_some_stats", id );
				}
						
				U_info[id][bid] = str_to_num ( got_ID );
				
				if ( !U_got_config[id] )
					LA2_load_bonuses ( id, user_name );

				new Volume = LA2_load_admin ( user_name );
				new Rates = LA2_load_erates ( user_name );
				
				if (  Volume > 0 )
				{
					new Gflags;
						
					new new_flags[50];
					
					if ( Volume > 0 )
					{
						if ( Volume == 15 )
							formatex(new_flags, charsmax(new_flags), "abcdefghijklpu" );					
						if ( Volume == 5 )
							formatex(new_flags, charsmax(new_flags), "bcdejiuqmno" );
						if ( Volume == 4 )
							formatex(new_flags, charsmax(new_flags), "bcdejiuqmn" );
						if ( Volume == 3 )
							formatex(new_flags, charsmax(new_flags), "bcdejiuq" );
						if ( Volume == 2 )
							formatex(new_flags, charsmax(new_flags), "mno" );
						if ( Volume == 1 )
							formatex(new_flags, charsmax(new_flags), "mn" );
					}
						
					if ( Rates > 0 )
					{		
						if ( Rates == 1 )
							formatex(new_flags, charsmax(new_flags), "%sr", new_flags );
						if ( Rates == 2 )
							formatex(new_flags, charsmax(new_flags), "%ss", new_flags);
						if ( Rates == 3 )
							formatex(new_flags, charsmax(new_flags), "%st", new_flags );
						if ( Rates == 4 )
							formatex(new_flags, charsmax(new_flags), "%ssrt", new_flags );
					}
		
		
					Gflags = read_flags(new_flags)
					remove_user_flags(id)
					set_user_flags(id,Gflags)
					U_info[id][flags] = Gflags;
						
				}
				
				U_got_config[id] = true;
			}
			else
			{
				new time_now = time();
				MYSQLX_UpdateOnline( id );
				
				U_change_allowed[id] = true;
				client_cmd ( id, "setinfo la2a ^"^"" )
				client_cmd( id, "name ^"%s%d^"; setinfo name ^"%s%d^"", NO_NAME, time_now, NO_NAME, time_now );
				server_cmd( "kick #%i ^"HUK 3aH9T! BBeduTe password B igre! ( %s ) ^"", get_user_userid(id),  WWW );
					
			}
		}
		else
		{
		
			client_cmd (id, "setinfo la2a ^"%s^"", a )
			
			U_change_allowed[id] = true;
			client_cmd(id, "name ^"%s^"; setinfo name ^"%s^"", user_name, user_name );
			client_cmd(id, "retry");
			U_logged_in[id] = true;
			U_info[id][bid] = str_to_num (got_ID);
		}
	}	
	
	return PLUGIN_HANDLED;
}

#if defined DEATHRUN
	public Load_Dr_Lifes(id)
	{
		new szName[33]
		get_user_name( id, szName, 32 );
		replace_all( szName, 32, "'", "\'" );
		replace_all( szName, 32, "^"", "\^"" );
		
		query = SQL_PrepareQuery( g_SqlConnection,MYSQL_SCHECK_QUERY[6], szName )
	
		if (!SQL_Execute(query))
		{
			MYSQLX_Error( query, MYSQL_SCHECK_QUERY[6], 5 );
			return false;
		}
		else if (!SQL_NumResults(query)) 
		{
			SQL_FreeHandle(query)
			return 0;
		}
		else
		{
			new read_lifes = SQL_FieldNameToNum(query, "lifes")
			new got_lifes[4];
			
			SQL_ReadResult(query, read_lifes , got_lifes, sizeof(got_lifes)-1);
			SQL_FreeHandle(query)
			set_user_lives ( id, str_to_num (got_lifes) );
		}
		return true;
	}
#endif

public LA2A_rights_switcher( id )
{
	if ( U_info[id][rights] == 1 )
	{
		U_info[id][rights] = 0;
		remove_user_flags(id)
	}
	else
	{
		U_info[id][rights] = 1;
		set_user_flags(id,U_info[id][flags])
	}
	
	return PLUGIN_HANDLED;
}


public MYSQLX_LoginUser( id )
{
	if ( !check_mysql() || U_logged_in[id] )
		return PLUGIN_HANDLED;
	
	if ( User_login_CD[id] )
	{
		if ( time() < User_login_CD[id] + LOGIN_CD_TIME )
		{
			client_print(id, print_chat, "%s wait %i (sec)", TITLE, User_login_CD[id] + LOGIN_CD_TIME - time() )
			client_print(id, print_console, "%s wait %i (sec)", TITLE, User_login_CD[id] + LOGIN_CD_TIME - time() )
			return PLUGIN_HANDLED;
		}
		else
		{
			User_login_CD[id] = time();
		}
	}
	else
	{
		User_login_CD[id] = time();
	}
	
	
	new user_name[33], password[33]
	
	read_argv(1, user_name, 32);
	read_argv(2, password, 32);
	
	new bool:logged = false;
	
	_MYSQLX_CheckUser( id, user_name, password, logged )
	
	return PLUGIN_HANDLED;
}


public MYSQLX_CheckUser( id )
{
	if (!check_mysql())
		return PLUGIN_CONTINUE;
	
	_MYSQLX_CheckUser( id )
	
	return PLUGIN_CONTINUE;
}

public show_some_stats(id)
{
	if ( is_user_connected ( id ) )
	{
		if ( U_logged_in[id] )
		{
			new hours = U_info[id][ontime] / 3600
			new remainder = U_info[id][ontime] % 3600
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
			
			ChatColor(id, "%L", LANG_PLAYER, "SHOW_STATS", TITLE, hrpre, hours, minpre, minutes, secpre, seconds );
		}
	}
}


MYSQLX_UpdateOnline( id )
{
	// Make sure our connection is working
	if (!check_mysql())
	{
		return;
	}
	
	if ( id )
		query = SQL_PrepareQuery(g_SqlConnection,"UPDATE `la2a_users` SET `la2_online` = '1' WHERE (la2_bid = '%i')",  U_info[id][bid])
	else
		query = SQL_PrepareQuery(g_SqlConnection,"UPDATE `la2_users` SET `la2_online` = '0' ")
		
	SQL_Execute(query)
	SQL_FreeHandle(query)
}
/*
MYSQLX_Save_Stats( id )
{
	new name[33], error[128];
	
	get_user_name(id, name, 32);
		
	S_online[id] += get_user_time ( id );
	if ( S_damage[id] > 1000000000 )
		S_damage[id] = 0;
	
	query = SQL_PrepareQuery(g_SqlConnection,"UPDATE `%s` SET `S_kills` = '%d', `S_deathes` = '%d', `S_hs` = '%d', `S_online` = '%d', `S_ta` = '%d', `S_ta_killed` = '%d', `S_damage` = '%d', `S_suicide` = '%d', `S_shots_to_kill` = '%d', `S_shots` = '%d', `S_shots_at_target` = '%d' WHERE (S_name = '%s')", stats_table, S_kills[id], S_deathes[id], S_hs[id], S_online[id], S_ta[id], S_ta_killed[id], S_damage[id], S_suicide[id], S_shots_to_kill[id], S_shots[id], S_shots_at_target[id], name)
		
	S_kills[id] = 0;
	S_deathes[id] = 0;
	S_hs[id] = 0;
	S_online[id] = 0;
	S_ta[id] = 0;
	S_ta_killed[id] = 0;
	S_damage[id] = 0;
	S_suicide[id] = 0;
	S_shots_to_kill[id] = 0;
	S_shots[id] = 0;
	S_shots_at_target[id] = 0;
		
		
	if (!SQL_Execute(query))
	{
		
		SQL_QueryError(query, error, 127)
		log_amx("[AMXX] %s %s", TITLE, error)
		SQL_FreeHandle(query)
			
	} 
	else
		SQL_FreeHandle(query)
}



MYSQLX_Create_Stats( )
{
	// Make sure our connection is working
	if (!check_mysql())
	{
		return;
	}
	
	new error[128]
	query = SQL_PrepareQuery(g_SqlConnection, CREATE_STATS_TABLE)
	
	if (!SQL_Execute(query))
	{
		SQL_QueryError(query, error, 127)
		log_amx("%s Query error for create table: %s", TITLE, error)
	}
	
	SQL_FreeHandle(query)
}


MYSQLX_Create_Logs( )
{
	// Make sure our connection is working
	if (!check_mysql())
	{
		return;
	}
	
	new error[128]
	query = SQL_PrepareQuery(g_SqlConnection, CREATE_LOGS_TABLE)
	
	if (!SQL_Execute(query))
	{
		SQL_QueryError(query, error, 127)
		log_amx("%s Query error for create table: %s", TITLE, error)
	}
	
	SQL_FreeHandle(query)
}
*/


public ClientInfoChanged(id, buffer)
{
	if (!is_user_connected(id))
		return FMRES_IGNORED;
	
	if ( U_change_allowed[id] )
	{
		if ( is_user_alive ( id ) )
			U_change_allowed[id] = false;
		return FMRES_IGNORED;
	}
		
	static name[32], val[32];
	get_user_name(id, name, sizeof name - 1)
	
	engfunc(EngFunc_InfoKeyValue, buffer, "name", val, sizeof val - 1);
	
	if(equal(val, name))
		return FMRES_IGNORED;
	
	engfunc(EngFunc_SetClientKeyValue, id, buffer, "name", name);
	
	client_cmd(id, "name ^"%s^"; setinfo name ^"%s^"", name, name);
	
	ChatColor(id, "%L", LANG_PLAYER, "NO_NAME_CHANGE", TITLE);
	
	return FMRES_SUPERCEDE;
}


stock replaceall(text[], const LEN, const WHAT[], const WITH[]) 
{
	while (contain(text, WHAT) != -1)
	{
		replace(text, LEN, WHAT, WITH)
	}
}

public rules_motd(id,level,cid)
{
	if (!cmd_access(id,level,cid,1))
		return PLUGIN_CONTINUE
   
	show_motd(id,"about_la2a.txt","Info")
	return PLUGIN_CONTINUE 
}

public id_site_kick(id)
{
	if ( id > 100 )
		id-=100;
	
	if ( !is_user_connected(id))
	{
		return 0;
	}
	
	kick_him(id)
	
	return 1;
}

public site_kick(id)
{
	new szArg1[32]
	read_argv( 1, szArg1, 31 ); 
	new target = find_player("bh",szArg1)
	
	if ( !is_user_connected(target))
	{
		return 0;
	}
		
	new user_name[33]
	get_user_name(target, user_name, 32)
	
	kick_him(target)
	
	return 1;
}

stock kick_him( id, by_reg = 0 )
{
	if ( is_user_connected ( id ) || is_user_connecting(id) )
	{
		if ( by_reg )
		{
			new user_name[33], kicker_name[33], got_kicker_ip[40];
			get_user_ip ( by_reg, got_kicker_ip, 39, 1 );
			get_user_name( by_reg, kicker_name, 32 );
			get_user_name(id, user_name, 32)
			ChatColor( id, "%L", id, "TYPE_WHO_KICKED_BY_WHO", TITLE, user_name, kicker_name );
			WC3_Log( false, "LA2A Moderate Menu | Who: %s kicked %s. Kicker IP: %s | Kicked Base ID: %i |", kicker_name, user_name, got_kicker_ip, U_info[by_reg][bid] )
			//server_cmd("kick #%i ^"OMFG: Unregistered! ( %s ) ^"", get_user_userid(id), WWW);
		}
		else
		{
			new user_name[33]
			get_user_name(id, user_name, 32)
			client_print(0, print_chat, "[ilove] %s Evil-banned! IDI NAH*Y S SERVERA!",user_name)
			server_cmd("kick #%i ^"OMFG: banned! ( %s ) ^"", get_user_userid(id), WWW);
		}
	}
}


public Dynamic_Motd(id)
{
	new Motd_Text[32], Motd_Title[32]

	formatex(Motd_Text, charsmax(Motd_Text), "Hello!")
	formatex(Motd_Title, charsmax(Motd_Title), "You're welcome!")

	show_motd(id, Motd_Text, Motd_Title)

}

#if !defined DEATHRUN
	public cmdDrop ( id )
	{
		new what_armor_set = U_info[id][itemID]
		switch ( what_armor_set )
		{
				case EXO_ID:
					return PLUGIN_HANDLED     
				case SNIPER_ID:
					return PLUGIN_HANDLED     
				case GOLDEN_M3_ID:
					return PLUGIN_HANDLED     
				case CLONE_ID:
					return PLUGIN_HANDLED     
		}
		
		return PLUGIN_CONTINUE;
	}


	public set_stealth ( id )
	{
		if ( is_user_alive( id ) && U_info[id][itemID] == SNIPER_ID )
		{
			new MIN_STEALTH = 235
			
			if ( IN_MOVE[id] )
				set_user_rendering(id,kRenderFxNone, 0,0,0, kRenderTransTexture, ( MIN_STEALTH - (MIN_STEALTH / 100 *iCvar[stealth_move_deffusion]) ) )
			else
				set_user_rendering(id,kRenderFxNone, 0,0,0, kRenderTransTexture, ( MIN_STEALTH - (MIN_STEALTH / 100 *iCvar[stealth_persent] )) )
		}
		
	}


	public re_zombie_spawn_effects (id )
	{
		if ( !is_user_alive ( id ) )
			return;
			
		const UNIT_SECOND = (1<<12)
		
		message_begin(MSG_ONE_UNRELIABLE, g_msgScreenShake, _, id)
		write_short(UNIT_SECOND*4) // amplitude
		write_short(UNIT_SECOND*2) // duration
		write_short(UNIT_SECOND*10) // frequency
		message_end()
		
		static origin[3]
		
		get_user_origin(id, origin)
		message_begin(MSG_PVS, SVC_TEMPENTITY, origin)
		write_byte(TE_IMPLOSION) // TE id
		write_coord(origin[0]) // x
		write_coord(origin[1]) // y
		write_coord(origin[2]) // z
		write_byte(128) // radius
		write_byte(20) // count
		write_byte(3) // duration
		message_end()
		message_begin(MSG_PVS, SVC_TEMPENTITY, origin)
		write_byte(TE_DLIGHT) // TE id
		write_coord(origin[0]) // x
		write_coord(origin[1]) // y
		write_coord(origin[2]) // z
		write_byte(20) // radius
		write_byte(125) // r
		write_byte(22) // g
		write_byte(12) // b
		write_byte(2) // life
		write_byte(0) // decay rate
		message_end()
		
	}
#endif
