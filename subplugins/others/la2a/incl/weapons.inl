const Wep_M3 = ((1<<CSW_M3))
#define ENG_NULLENT		-1
#define EV_INT_WEAPONKEY	EV_INT_impulse
#define GAK_WEAPONKEY	666
#define CANT_RELOAD_BITSUM	((1<<CSW_HEGRENADE)|(1<<CSW_SMOKEGRENADE)|(1<<CSW_FLASHBANG)|(1<<CSW_KNIFE)|(1<<CSW_C4))			
			
			
public checkModel(id)
{
	
	new szWeapID = read_data(2)
	//new CsTeams:team = cs_get_user_team(id)
	
	if ( szWeapID == CSW_M3 && U_info[id][itemID] == GOLDEN_M3_ID )
	{
		set_pev(id, pev_viewmodel2, M3_V_MODEL)
		set_pev(id, pev_weaponmodel2, M3_P_MODEL)
	}
	
	if ( szWeapID == CSW_MP5NAVY && U_info[id][itemID] == CLONE_ID )
	{
		set_pev(id, pev_viewmodel2, MP5_SW_V)
	}
	
	if(U_info[id][itemID] == INFECT_ID  )
	{
		entity_set_string(id,EV_SZ_viewmodel,V_ZM_MODEL)
		set_pev( id, pev_weaponmodel2, "" );
	}
	return PLUGIN_HANDLED
}


public checkWeapon(id)
{
	if ( id < 1)
		return PLUGIN_CONTINUE;
	if ( !is_user_alive ( id ) )
		return PLUGIN_CONTINUE;	
		
		
		
	new plrClip, plrAmmo;
	new plrWeapId
	
	plrWeapId = get_user_weapon(id, plrClip , plrAmmo)
	
	
	if( U_info[id][itemID] == INFECT_ID )
	{	
		engclient_cmd(id,"weapon_knife")
		checkModel(id)
	}
	
	
	if (plrWeapId == CSW_M3 && U_info[id][itemID] == GOLDEN_M3_ID)
	{
		checkModel(id)
	}
	
	if (plrWeapId == CSW_MP5NAVY && U_info[id][itemID] == CLONE_ID)
	{
		checkModel(id)
	}
	
	if (  U_info[id][itemID] == SNIPER_ID)
	{
		//if( CANT_RELOAD_BITSUM & (1<<read_data(2)) || read_data(3) > 1 )
		//	return PLUGIN_CONTINUE
			
		if( !(plrWeapId == CSW_KNIFE || plrWeapId == CSW_HEGRENADE || plrWeapId == CSW_AWP || plrWeapId == CSW_FLASHBANG || plrWeapId == CSW_SMOKEGRENADE || plrWeapId == CSW_C4) ) 
		{
			if ( !user_has_weapon(id, CSW_AWP ) )
			{
				strip_user_weapons ( id );
				give_item(id, "weapon_knife");
				give_item(id, "weapon_awp");
				give_item(id, "ammo_338magnum");
				give_item(id, "ammo_338magnum");
				give_item(id, "ammo_338magnum");
			}
			else
				client_cmd( id, "slot3");
		}
	}
	
	if ( U_info[id][itemID] == CLONE_ID )
	{
		if(get_user_button(id) & IN_ATTACK)
			trace_gold_bullet(id);
				
	}
	
	if ( U_info[id][itemID] == EXO_ID)
	{
		
		//if( CANT_RELOAD_BITSUM & (1<<read_data(2)) || read_data(3) > 1 )
		//	return PLUGIN_CONTINUE
			
		if( !(plrWeapId == CSW_KNIFE || plrWeapId == CSW_HEGRENADE || plrWeapId == CSW_M249 || plrWeapId == CSW_FLASHBANG || plrWeapId == CSW_SMOKEGRENADE || plrWeapId == CSW_C4) ) 
			if ( iCvar[exo_weapon] )
				{
					switch ( iCvar[exo_weapon] )
					{
						case 1:
						{
							if ( !user_has_weapon(id, CSW_M249 ) )
							{
								strip_user_weapons ( id );
								give_item(id, "ammo_556natobox");
								give_item(id, "weapon_knife");
								give_item(id, "weapon_m249");
								give_item(id, "ammo_556natobox");
								give_item(id, "ammo_556natobox");
								give_item(id, "ammo_556natobox");
								give_item(id, "ammo_556natobox");
								give_item(id, "ammo_556natobox");
							}
							else
								client_cmd( id, "slot3");
						}
						case 2:
						{
							if ( !user_has_weapon(id, CSW_MP5NAVY ) )
							{
								strip_user_weapons ( id );
								give_item(id, "weapon_knife");
								give_item(id, "ammo_9mm")
								give_item(id, "weapon_mp5navy")
								give_item(id, "ammo_9mm")
								give_item(id, "ammo_9mm")
								give_item(id, "ammo_9mm")
							}
							else
								client_cmd( id, "slot3");
						}
					}
				}
	}
	
	
	return PLUGIN_HANDLED
}

stock drop_prim(id) 
{
	new weapons[32], num
	get_user_weapons(id, weapons, num)
	for (new i = 0; i < num; i++) {
		if (Wep_M3 & (1<<weapons[i])) 
		{
			static wname[32]
			get_weaponname(weapons[i], wname, sizeof wname - 1)
			engclient_cmd(id, "drop", wname)
		}
	}
}


public fw_SetModel(entity, model[])
{
	if(!is_valid_ent(entity))
		return FMRES_IGNORED;
		
	if(!equal(model, "models/w_m3.mdl")) 
		return FMRES_IGNORED;
		
	static szClassName[33]
	entity_get_string(entity, EV_SZ_classname, szClassName, charsmax(szClassName))
		
	if(!equal(szClassName, "weaponbox"))
		return FMRES_IGNORED
	
	static iOwner, iStoredGalilID
	
	iOwner = entity_get_edict(entity, EV_ENT_owner)
	
	iStoredGalilID = find_ent_by_owner(ENG_NULLENT, "weapon_m3", entity)
	
	if(U_info[iOwner][itemID] == GOLDEN_M3_ID && is_valid_ent(iStoredGalilID))
	{
		entity_set_int(iStoredGalilID, EV_INT_WEAPONKEY, GAK_WEAPONKEY)
		
		entity_set_model(entity, M3_W_MODEL)
		
		return FMRES_SUPERCEDE
	}

	return FMRES_IGNORED
}

public trace_gold_bullet(id)
{
	new clip,ammo
	get_user_weapon(id,clip,ammo)
      
      
	if (bullets[id] > clip)
	{
		new vec1[3], vec2[3], blue, red
		get_user_origin(id, vec1, 1) // I'm
		get_user_origin(id, vec2, 4) // My pointer
         
         
		// Let's draw it!
		message_begin( MSG_BROADCAST,SVC_TEMPENTITY)
		write_byte (0)    
		write_coord(vec1[0]+14)
		write_coord(vec1[1]+14)
		write_coord(vec1[2])
		write_coord(vec2[0])
		write_coord(vec2[1])
		write_coord(vec2[2])
		write_short( golden_sprite )
		write_byte(1) // framestart
		write_byte(5) // framerate
		write_byte(2) // life
		write_byte(10) // width
		write_byte(0) // noise
		
		if ( get_user_team(id) == 1 )
		{
			blue = 0;
			red = 255;
		}
		else //if ( get_user_team ( id ) == 2 )
		{
			blue = 255;
			red = 255;
		}
		/*else
		{
			blue = 255;
			red = 255;
		}*/
		
		write_byte( red )     // r, g, b 255
		write_byte( 2 )       // r, g, b 215
		write_byte( blue )       // r, g, b 0 
		write_byte(200) // brightness
		write_byte(150) // speed
		message_end()
	}
      
	bullets[id] = clip
   
}


///
