#define MENU_SLOTS 8
public ShowBanMenu(id, iPos)
{
	static i, iPlayer, szName[32];
	static szMenu[256], NEXT[100], BACK[100], EXIT[100]
	static iStart, iEnd; iStart = iPos * MENU_SLOTS;

	
	get_players(g_iPlayers, g_iNum, "h");
	
	if(iStart >= g_iNum)
	{
		iStart = iPos = g_iMenuPage[id] = 0;
	}
	
	
	formatex(NEXT, charsmax(NEXT), "%L", id, "NEXT");
	formatex(BACK, charsmax(BACK), "%L", id, "BACK");
	formatex(EXIT, charsmax(EXIT), "%L", id, "EXIT");
	
	formatex(szMenu, charsmax(szMenu), "%L", id, "VOTEBAN_TITLE");
	
	new i_Menu = menu_create(szMenu, "voteban_handler")
	
	iEnd = iStart + MENU_SLOTS;
	
	if(iEnd > g_iNum)
	{
		iEnd = g_iNum;
	}
	
	for(i = iStart ; i < iEnd ; i++)
	{
		iPlayer = g_iPlayers[i];
		get_user_name(iPlayer, szName, charsmax(szName));
		
		new Key[5];
		num_to_str(i, Key, 4)
		formatex(szMenu, charsmax(szMenu), "\w%s \d(\r%d%%\d)", szName, get_percent(g_iVotes[iPlayer], g_iNum));
		menu_additem(i_Menu, szMenu, Key, 0)
	}
	
	menu_setprop(i_Menu, MPROP_NEXTNAME, NEXT)
	menu_setprop(i_Menu, MPROP_BACKNAME, BACK)
	menu_setprop(i_Menu, MPROP_EXITNAME, EXIT)
	menu_setprop(i_Menu, MPROP_EXIT, MEXIT_ALL)
	menu_display(id, i_Menu, 0)
	return PLUGIN_HANDLED;
}



public voteban_handler(id, menu, item)
{
	if (item == MENU_EXIT)
	{
		menu_destroy(menu)
		return PLUGIN_HANDLED
	}

	new s_Data[6], s_Name[64], i_Access, i_Callback
	menu_item_getinfo(menu, item, i_Access, s_Data, charsmax(s_Data), s_Name, charsmax(s_Name), i_Callback)
    
	new key = str_to_num(s_Data)
	
	static iPlayer;
	iPlayer = g_iPlayers[g_iMenuPage[id] * MENU_SLOTS + key];
			
	if(!is_user_connected(iPlayer))
	{
		ShowBanMenu(id, g_iMenuPage[id]);
		return PLUGIN_HANDLED;
	}
	if(iPlayer == id)
	{
		client_print(id, print_center, "*You cannot voteban yourself!*");
		ShowBanMenu(id, g_iMenuPage[id]);
				
		return PLUGIN_HANDLED;
	}
	if(g_iVotedPlayers[id] & (1 << iPlayer))
	{
		client_print(id, print_center, "*You already votebanned this player!*");
		ShowBanMenu(id, g_iMenuPage[id]);
				
		return PLUGIN_HANDLED;
	}
	g_iVotes[iPlayer]++;
	g_iVotedPlayers[id] |= (1 << iPlayer);
			
	static szName[2][32];
	get_user_name(id, szName[0], charsmax(szName[]));
	get_user_name(iPlayer, szName[1], charsmax(szName[]));
			
	ChatColor(0, "!gPlayer !r%s !yvotebanned !r%s!y!", szName[0], szName[1]);
			
	CheckVotes(iPlayer, id);
	client_cmd(id, "messagemode _voteban_reason");
	
	ShowBanMenu(id, g_iMenuPage[id]);
	
	return PLUGIN_HANDLED;
}

#if !defined DEATHRUN
	public Shopmenu3(id)
	{	
		return PLUGIN_HANDLED;
		
		if (!check_mysql())
		{
			ChatColor(id, "%L", LANG_PLAYER, "WAIT_CONNECTION", TITLE, 10);
			return PLUGIN_HANDLED;
		}

		if ( U_info[id][itemID] == EXO_ID )
		{
			ChatColor(id, "%L", id, "TRY_BUY_EXO", TITLE);
			return PLUGIN_CONTINUE;
		} 
		if ( U_info[id][itemID] == SNIPER_ID )
		{
			ChatColor(id, "%L", id, "TRY_BUY_SNIPER", TITLE);
			return PLUGIN_CONTINUE;
		}
		
		new menuTitle[156]
		static main1[255],  main2[255], main3[255],  main4[255],  main5[255], main6[255], main7[255], main8[255], main9[255], main10[255], main11[255], main12[255], NEXT[52], BACK[52], EXIT[52];
		
		formatex(menuTitle, charsmax(menuTitle), "%L", id, "MENU_SHOPMENU3_TITLE", VERSION);
		
		formatex(main1, charsmax(main1), "%L", id, "MENU_SHOP_ARMOR", My_Items[ARMOR_ID], iCvar[shield_cost]);
		formatex(main2, charsmax(main2), "%L", id, "MENU_SHOP_SUPER_BULLETS", My_Items[BULLETS_ID],iCvar[bullets_cost]);
		formatex(main3, charsmax(main3), "%L", id, "MENU_FAST_RUN", My_Items[BOOTS_ID], iCvar[run_cost] );
		
		if ( get_pcvar_num( g_Remove_item_death ) )
		{
			formatex(main4, charsmax(main4), "%L", id, "MENU_EXSO_DEATH",My_Items[EXO_ID], iCvar[exo_cost]/5 );
			formatex(main5, charsmax(main5), "%L", id, "MENU_STEALTH_DEATH",  My_Items[SNIPER_ID], iCvar[stealth_cost]/5  );
		}
		else
		{
			formatex(main4, charsmax(main4), "%L ", id, "MENU_EXSO",My_Items[EXO_ID], iCvar[exo_cost] );
			formatex(main5, charsmax(main5), "%L", id, "MENU_STEALTH",  My_Items[SNIPER_ID], iCvar[stealth_cost]  );
		}
		
		
		formatex(main6, charsmax(main6), "%L", id, "MENU_XP",  My_Items[KNOLEDGE_ID], iCvar[xp_cost]  );
		formatex(main7, charsmax(main7), "%L", id, "MENU_TOME",  My_Items[TOME_ID], iCvar[super_tome_cost]  );
		formatex(main8, charsmax(main8), "%L", id, "MENU_M3",  My_Items[GOLDEN_M3_ID], iCvar[mp3_golden_cost]  );
		formatex(main9, charsmax(main9), "%L", id, "MENU_MEDKIT", My_Items[MEDKIT_ID],  iCvar[medkit_hp] , iCvar[medkit_ap] , iCvar[medkit_cost]  );
		
		if ( get_pcvar_num( g_Remove_item_death ) )
		{
			formatex(main10, charsmax(main10), "%L", id, "MENU_CLONE_DEATH",  My_Items[CLONE_ID], iCvar[clone_cost]/5 );
			formatex(main11, charsmax(main11), "%L", id, "MENU_ZOMBIE_DEATH",  My_Items[INFECT_ID], iCvar[zombie_cost]/5 );
		}
		else
		{
			formatex(main10, charsmax(main10), "%L", id, "MENU_CLONE",  My_Items[CLONE_ID], iCvar[clone_cost] );
			formatex(main11, charsmax(main11), "%L", id, "MENU_ZOMBIE",  My_Items[INFECT_ID], iCvar[zombie_cost] );
		}
		
		formatex(main12, charsmax(main12), "%L", id, "MENU_FROST",  My_Items[INFECT_ID], iCvar[frost_cost] );
		
		formatex(NEXT, charsmax(NEXT), "%L", id, "NEXT");
		formatex(BACK, charsmax(BACK), "%L", id, "BACK");
		formatex(EXIT, charsmax(EXIT), "%L", id, "EXIT");
		
		
		new i_Menu = menu_create(menuTitle, "menu_handler")
		
		menu_additem(i_Menu, main1, "1", 0)
		menu_additem(i_Menu, main2, "2", 0)
		menu_additem(i_Menu, main3, "3", 0)
		menu_additem(i_Menu, main4, "4", 0)
		menu_additem(i_Menu, main5, "5", 0)
		menu_additem(i_Menu, main6, "6", 0)
		menu_additem(i_Menu, main7, "7", 0)
		menu_additem(i_Menu, main8, "8", 0)
		menu_additem(i_Menu, main9, "9", 0)
		menu_additem(i_Menu, main10, "10", 0)
		menu_additem(i_Menu, main11, "11", 0)
		// menu_additem(i_Menu, main12, "12", 0)
		
		menu_setprop(i_Menu, MPROP_NEXTNAME, NEXT)
		menu_setprop(i_Menu, MPROP_BACKNAME, BACK)
		menu_setprop(i_Menu, MPROP_EXITNAME, EXIT)
		menu_setprop(i_Menu, MPROP_EXIT, MEXIT_ALL)
		//menu_setprop(i_Menu, MPROP_PERPAGE, 7 )
		menu_display(id, i_Menu, 0)
		
		
		//formatex(main2, charsmax(main2), "%L", id, "MENU_SHOP_FA_HIGH", iCvar[fa_high_cost]); AUTO_HEALING_SYSTEM?!
		return PLUGIN_HANDLED;
	}

	public menu_handler(id, menu, item)
	{
		if (item == MENU_EXIT)
		{
			menu_destroy(menu)
			return PLUGIN_HANDLED
		}

		new s_Data[6], s_Name[64], i_Access, i_Callback
		menu_item_getinfo(menu, item, i_Access, s_Data, charsmax(s_Data), s_Name, charsmax(s_Name), i_Callback)
		
		new i_Key = str_to_num(s_Data)

		if ( U_info[id][itemID] > 0  && i_Key != TOME_ID)
		{
			ChatColor(id, "%L", id, "TRY_BUY_BOUGHT", TITLE);
			return PLUGIN_HANDLED
		}
		
		Are_You_Shure( id, i_Key );
		
		menu_destroy(menu)
		return PLUGIN_HANDLED
	}


	public Are_You_Shure ( id, i_Key )
	{
		new menuTitle[300], main1[300], main2[300];
		formatex(menuTitle, charsmax(menuTitle), "%L", id, "Are_You_Shure");
		formatex(main1, charsmax(main1), "%L", id, "Yes", My_Items[i_Key]  );
		formatex(main2, charsmax(main2), "%L", id, "No" );

		new menu = menu_create(menuTitle, "_Is_Really")
		
		
		U_ikey[id] = i_Key;
		
		menu_additem(menu, main1,"1")
		menu_additem(menu, main2,"-1")
		menu_setprop(menu, MPROP_EXIT,-1)
			 
		menu_display(id,menu,0)
		
		
		return PLUGIN_HANDLED
	}

	public _Is_Really(id, menu, item) 
	{
		if(item == MENU_EXIT) 
		{
			U_ikey[id] = -1;
			menu_destroy(menu)
			return PLUGIN_HANDLED
		}
			 
		new data[6], iName[64], access, callback
		menu_item_getinfo(menu, item, access, data, 5, iName, 63, callback)
			 
		new key = str_to_num(data)
			 
		if ( U_ikey[id] > 0 && key > 0 )
			Use_Item( id, U_ikey[id] )

		menu_destroy(menu)
		return PLUGIN_HANDLED
	}


	public Use_Item(id, i_Key)
	{
		U_ikey[id] = -1;
		
		if ( !is_user_alive(id) )
		{
			ChatColor(id, "%L", id, "DEAD_TRY_BUY", TITLE);
			return PLUGIN_HANDLED
		}
		
		U_info[id][deathes] = 0;
		
		switch(i_Key)
		{
			case 1:
			{
				if ( U_info[id][itemID] == ARMOR_ID )
				{
					ChatColor(id, "%L", id, "ALREADY_HAVE", TITLE);
					return PLUGIN_HANDLED;
				}
				if (U_info[id][bonuses] >= iCvar[shield_cost])
				{
					U_info[id][bonuses] -= iCvar[shield_cost]
					U_info[id][itemID] = ARMOR_ID;
					cs_set_user_armor(id, 200, CS_ARMOR_VESTHELM);
					ChatColor(id, "%L", id, "BOUGHT_ARMOR", TITLE, iCvar[shield_reduce]);
				}
				else
				{
					ChatColor(id, "%L", id, "NOT_ENOUGH_BONUSES", TITLE);
				}
			
			}
			case 2:
			{
				if ( U_info[id][itemID] == BULLETS_ID )
				{
					ChatColor(id, "%L", id, "ALREADY_HAVE", TITLE);
					return PLUGIN_HANDLED;
				}
				if (U_info[id][bonuses] >= iCvar[bullets_cost] )
				{
					U_info[id][bonuses] -= iCvar[shield_cost]
					U_info[id][itemID] = BULLETS_ID;
					ChatColor(id, "%L", id, "BOUGHT_BULLETS", TITLE, iCvar[bullets_damage]);
				}
				else
				{
					ChatColor(id, "%L", id, "NOT_ENOUGH_BONUSES", TITLE);
				}
			
			}
			case 3:
			{
				if ( U_info[id][itemID] == BOOTS_ID )
				{
					ChatColor(id, "%L", id, "ALREADY_HAVE", TITLE);
					return PLUGIN_HANDLED;
				}
				if (U_info[id][bonuses] >= iCvar[run_cost] )
				{
					U_info[id][bonuses] -= iCvar[run_cost]
					U_info[id][itemID] = BOOTS_ID
					ChatColor(id, "%L", id, "BOUGHT_RUNNER", TITLE );
				}
				else
				{
					ChatColor(id, "%L", id, "NOT_ENOUGH_BONUSES", TITLE);
				}
			
			}
			case 4:
			{
				if ( U_info[id][itemID] == EXO_ID )
				{
					return PLUGIN_HANDLED;
				}
				if ( get_pcvar_num( g_Remove_item_death ) )
				{
					if (U_info[id][bonuses] >= iCvar[exo_cost]/5 )
					{
						U_info[id][bonuses] -= iCvar[exo_cost]/5
						U_info[id][itemID] = EXO_ID
						ChatColor(id, "%L", id, "BOUGHT_EXO_1", TITLE , iCvar[exo_ap_factor] , iCvar[exo_hp_factor]  );
						ChatColor(id, "%L", id, "BOUGHT_EXO_2", iCvar[exo_speed] );
						
						set_user_health(id, get_user_health(id)*iCvar[exo_hp_factor])
						U_info[id][deathes] = iCvar[exo_stability]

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
					else
					{
						ChatColor(id, "%L", id, "NOT_ENOUGH_BONUSES", TITLE);
					}
				}
				else
				{
					if (U_info[id][bonuses] >= iCvar[exo_cost] )
					{
						U_info[id][bonuses] -= iCvar[exo_cost]
						U_info[id][itemID] = EXO_ID
						ChatColor(id, "%L", id, "BOUGHT_EXO_1", TITLE , iCvar[exo_ap_factor] , iCvar[exo_hp_factor]  );
						ChatColor(id, "%L", id, "BOUGHT_EXO_2", iCvar[exo_speed] );
						
						set_user_health(id, get_user_health(id)*iCvar[exo_hp_factor])
						U_info[id][deathes] = iCvar[exo_stability]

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
					else
					{
						ChatColor(id, "%L", id, "NOT_ENOUGH_BONUSES", TITLE);
					}
				}
			
			}
			case 5:
			{
				if ( U_info[id][itemID] == SNIPER_ID )
				{
					ChatColor(id, "%L", id, "ALREADY_HAVE", TITLE);
					return PLUGIN_HANDLED;
				}
				if ( get_pcvar_num( g_Remove_item_death ) )
				{
					if (U_info[id][bonuses] >= iCvar[stealth_cost]/5 )
					{
						U_info[id][bonuses] -= iCvar[stealth_cost]/5
						U_info[id][itemID] = SNIPER_ID
						ChatColor(id, "%L", id, "BOUGHT_STEALTH_1", TITLE , iCvar[stealth_awp_dmg] );
						ChatColor(id, "%L", id, "BOUGHT_STEALTH_2", TITLE , iCvar[stealth_persent] );
						
						set_stealth(id);
						strip_user_weapons ( id );
						give_item(id, "weapon_awp");
						give_item(id, "weapon_knife");
						give_item(id, "ammo_338magnum");
						give_item(id, "ammo_338magnum");
						give_item(id, "ammo_338magnum");
						
					}
					else
					{
						ChatColor(id, "%L", id, "NOT_ENOUGH_BONUSES", TITLE);
					}
				}
				else
				{
					if (U_info[id][bonuses] >= iCvar[stealth_cost] )
					{
						U_info[id][bonuses] -= iCvar[stealth_cost]
						U_info[id][itemID] = SNIPER_ID
						ChatColor(id, "%L", id, "BOUGHT_STEALTH_1", TITLE , iCvar[stealth_awp_dmg] );
						ChatColor(id, "%L", id, "BOUGHT_STEALTH_2", TITLE , iCvar[stealth_persent] );
						
						set_stealth(id);
						strip_user_weapons ( id );
						give_item(id, "weapon_awp");
						give_item(id, "weapon_knife");
						give_item(id, "ammo_338magnum");
						give_item(id, "ammo_338magnum");
						give_item(id, "ammo_338magnum");
						
					}
					else
					{
						ChatColor(id, "%L", id, "NOT_ENOUGH_BONUSES", TITLE);
					}

				}
			
			}
			case 6:
			{
				if ( U_info[id][itemID] == KNOLEDGE_ID )
				{
					ChatColor(id, "%L", id, "ALREADY_HAVE", TITLE);
					return PLUGIN_HANDLED;
				}
				if (U_info[id][bonuses] >= iCvar[xp_cost] )
				{
					U_info[id][bonuses] -= iCvar[xp_cost]
					U_info[id][itemID] = KNOLEDGE_ID;
					ChatColor(id, "%L", id, "BOUGHT_XP", TITLE , iCvar[bonus_xp] );
				}
				else
				{
					ChatColor(id, "%L", id, "NOT_ENOUGH_BONUSES", TITLE);
				}
			
			}
			case 7:
			{
				if (U_info[id][bonuses] >= iCvar[super_tome_cost] )
				{
					U_info[id][bonuses] -= iCvar[super_tome_cost]
					ChatColor(id, "%L", id, "BOUGHT_TOME", TITLE , iCvar[super_tome] );
					change_user_xp ( id, iCvar[super_tome] );
					
				}
				else
				{
					ChatColor(id, "%L", id, "NOT_ENOUGH_BONUSES", TITLE);
				}
			
			}
			case 8:
			{
				if (U_info[id][bonuses] >= iCvar[mp3_golden_cost] )
				{
					U_info[id][bonuses] -= iCvar[mp3_golden_cost]
					ChatColor(id, "%L", id, "BOUGHT_M3", TITLE  );
					
					U_info[id][itemID] = GOLDEN_M3_ID;
					
					if ( user_has_weapon(id, CSW_M3) )				// recreate to drop ANY prim weapon!
					{
						drop_prim(id)
					}
						
					strip_user_weapons ( id );
					give_item(id, "weapon_m3");
					give_item(id, "weapon_knife");
					give_item(id, "ammo_buckshot");
					give_item(id, "ammo_buckshot");
					give_item(id, "ammo_buckshot");
					give_item(id, "ammo_buckshot");		
				}
				else
				{
					ChatColor(id, "%L", id, "NOT_ENOUGH_BONUSES", TITLE);
				}
			
			}
			
			case 9:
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
					ChatColor(id, "%L", id, "BOUGHT_HPAP", TITLE, My_Items[MEDKIT_ID]  );

					Cooldown_medkit[id] = time();
					set_task ( float ( MEDKIT_COOLDOWN ), "__MEDKIT_CD", id + 1111 );
				}
				else
				{
					ChatColor(id, "%L", id, "NOT_ENOUGH_BONUSES", TITLE);
				}
			
			}
			
			case 10:
			{
				if( get_pcvar_num( g_Remove_item_death ) )
				{
					if (U_info[id][bonuses] >= iCvar[clone_cost]/5 )
					{
						cs_set_user_armor( id, iCvar[clone_armor], CS_ARMOR_VESTHELM)
						
						U_info[id][bonuses] -= iCvar[clone_cost]/5
						
						U_info[id][itemID] = CLONE_ID
						
						strip_user_weapons ( id );
						give_item(id, "weapon_mp5navy")
						give_item(id, "weapon_knife")
						give_item(id, "weapon_usp")
						cs_set_user_bpammo ( id, CSW_MP5NAVY, 250 )
						cs_set_user_bpammo ( id, CSW_USP, 250 )
						give_item(id, "ammo_9mm")
						give_item(id, "ammo_9mm")
						give_item(id, "ammo_9mm")
						give_item(id, "ammo_9mm")
						cs_set_user_model(id, "clone")
						
						ChatColor(id, "%L", id, "BOUGHT_CLONE", TITLE, My_Items[CLONE_ID]  );
						
					}
					else
					{
						ChatColor(id, "%L", id, "NOT_ENOUGH_BONUSES", TITLE);
					}
				}
				else
				{
					if (U_info[id][bonuses] >= iCvar[clone_cost] )
					{
						cs_set_user_armor( id, iCvar[clone_armor], CS_ARMOR_VESTHELM)
						
						U_info[id][bonuses] -= iCvar[clone_cost]
						
						U_info[id][itemID] = CLONE_ID
						
						strip_user_weapons ( id );
						give_item(id, "weapon_mp5navy")
						give_item(id, "weapon_knife")
						give_item(id, "weapon_usp")
						cs_set_user_bpammo ( id, CSW_MP5NAVY, 250 )
						cs_set_user_bpammo ( id, CSW_USP, 250 )
						give_item(id, "ammo_9mm")
						give_item(id, "ammo_9mm")
						give_item(id, "ammo_9mm")
						give_item(id, "ammo_9mm")
						cs_set_user_model(id, "clone")
						
						ChatColor(id, "%L", id, "BOUGHT_CLONE", TITLE, My_Items[CLONE_ID]  );
						
					}
					else
					{
						ChatColor(id, "%L", id, "NOT_ENOUGH_BONUSES", TITLE);
					}
				}
			}
			
			case 11:
			{
				if( get_pcvar_num( g_Remove_item_death ) )
				{
					if (U_info[id][bonuses] >= iCvar[zombie_cost]/5 )
					{
						cs_set_user_armor( id, 0, CS_ARMOR_VESTHELM)
						
						U_info[id][bonuses] -= iCvar[zombie_cost]/5
						
						U_info[id][itemID] = INFECT_ID
						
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
					else
					{
						ChatColor(id, "%L", id, "NOT_ENOUGH_BONUSES", TITLE);
					}
				}
				else
				{
					if (U_info[id][bonuses] >= iCvar[zombie_cost] )
					{
						cs_set_user_armor( id, 0, CS_ARMOR_VESTHELM)
						
						U_info[id][bonuses] -= iCvar[zombie_cost]
						
						U_info[id][itemID] = INFECT_ID
						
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
					else
					{
						ChatColor(id, "%L", id, "NOT_ENOUGH_BONUSES", TITLE);
					}
				}
			}
			
			case 12:
			{
				client_cmd(id, "fn");
			}
				
		}
		
		return PLUGIN_HANDLED
	}
#endif
