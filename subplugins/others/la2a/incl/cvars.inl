/*
==========================
*	Cvars
==========================
*/

#define	TASK_SET_VARIABLES	5016


public Set_Variables()
{
	iCvar[la2_host] =		get_cvar_num("la2_host")
	iCvar[la2_user] =		get_cvar_num("la2_user")
	iCvar[la2_pass] =		get_cvar_num("la2_pass")
	iCvar[la2_bd] =			get_cvar_num("la2_bd")
	
	
	iCvar[shield_reduce] =		get_cvar_num("shield_reduce");
	iCvar[shield_cost] =		get_cvar_num("shield_cost");
	iCvar[bullets_damage] =		get_cvar_num("bullets_damage");
	iCvar[bullets_cost] =		get_cvar_num("bullets_cost");
	iCvar[run_factor] =		get_cvar_num("run_factor");
	iCvar[run_cost] =		get_cvar_num("run_cost");
	iCvar[exo_stability] =		get_cvar_num("exo_stability"); 
	iCvar[exo_cost] =		get_cvar_num("exo_cost"); 
	iCvar[exo_hp_factor] =		get_cvar_num("exo_hp_factor"); 
	iCvar[exo_ap_factor] =		get_cvar_num("exo_ap_factor"); 
	iCvar[exo_weapon] =		get_cvar_num("exo_weapon"); 
	iCvar[exo_speed] =		get_cvar_num("exo_speed"); 
	iCvar[exo_mp5_bullet] =		get_cvar_num("exo_mp5_bullet"); 
	iCvar[exo_mp5_damage] =		get_cvar_num("exo_mp5_damage"); 
	iCvar[exo_m4_damage] =		get_cvar_num("exo_m4_damage");   
	iCvar[stealth_persent] =		get_cvar_num("stealth_persent");  
	iCvar[stealth_awp_dmg] =		get_cvar_num("stealth_awp_dmg");  
	iCvar[stealth_move_deffusion] =	get_cvar_num("stealth_move_deffusion");  
	iCvar[stealth_cost] =		get_cvar_num("stealth_cost");  
	iCvar[xp_cost] =			get_cvar_num("xp_cost");  
	iCvar[bonus_xp] =		get_cvar_num("bonus_xp");  
	iCvar[super_tome_cost] =		get_cvar_num("super_tome_cost");
	iCvar[super_tome] =		get_cvar_num("super_tome");
	iCvar[mp3_golden_cost] =		get_cvar_num("mp3_golden_cost");
	iCvar[medkit_hp] =		get_cvar_num("medkit_hp");
	iCvar[medkit_ap] =		get_cvar_num("medkit_ap");
	iCvar[medkit_cost] =		get_cvar_num("medkit_cost");
	iCvar[zombie_hp] =		get_cvar_num("zombie_hp");
	iCvar[zombie_speed] =		get_cvar_num("zombie_speed");
	iCvar[zombie_swarm] =		get_cvar_num("zombie_swarm");
	iCvar[clone_cost] =		get_cvar_num("clone_cost");
	iCvar[clone_damage] =		get_cvar_num("clone_damage");
	iCvar[clone_armor] =		get_cvar_num("clone_armor");
	iCvar[zombie_cost] =		get_cvar_num("zombie_cost");
	iCvar[la2a_hs_reward] =		get_cvar_num("la2a_hs_reward");
	iCvar[la2a_hs_remove] =		get_cvar_num("la2a_hs_remove");
	iCvar[frost_cost] =		get_cvar_num("fn_bprice");
	
	#if !defined DEATHRUN
		for ( new i = 0; i < MAX_ITEMS; i++ )
		{
			LANG_GetItemName( i, 0, My_Items[i], 99 );
		}
	
		for ( new i = 0; i < MAX_HS_AWARDS; i++ )
		{
			LANG_GetHSName( i, 0, HS_AWARDING[i], 99 );
		}
	#endif
	server_cmd("sv_maxspeed 1000")
}
