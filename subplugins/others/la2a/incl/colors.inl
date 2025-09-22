// credits to DS ( http://forums.alliedmods.net/showthread.php?p=79604#post79604 )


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


public colored_message( id, text[147], color )
{
	new returnT[147];
	static color_type[10];
	new teamName[10]
	
	copy (color_type, 9, "SPECTATOR")
	switch (color)
	{
		case 1:   // Yellow
			format (returnT, 191, "%s", text)
			  
		case 2:   // Green
			format (returnT, 191, "^x04%s", text)
			  
		case 3:   // White
		{
			copy (color_type, 9, "SPECTATOR")
			format (returnT, 191, "^x03%s", text)
		}
	
		case 4:   // Blue
		{
			copy (color_type, 9, "CT")
			format (returnT, 191, "^x03%s", text)
		}
			  
		case 5:   // Red
		{
			copy (color_type, 9, "TERRORIST")
			format (returnT, 191, "^x03%s", text)
		}
	}
	if (id > 0 )
	{
		get_user_team ( id, teamName, 9)
		changeTeamInfo (id, color_type)
		message_begin(MSG_ONE, get_user_msgid("SayText"), {0,0,0}, id)
		write_byte(id)
		write_string(returnT)
		message_end()
		changeTeamInfo (id, teamName)
	} else 
	{
		All_Message ( returnT, color_type);
	}
	return PLUGIN_HANDLED
}

public All_Message (returnT[147], color[])
{
	new teamName[10]
   
	for (new player = 1; player < MAXPLAYERS; player++)
	{
		if (!is_user_connected(player))
		continue
	
		get_user_team (player, teamName, 9)   // Stores user's team name to change back after sending the message
		       
		changeTeamInfo (player, color)      // Changes user's team according to color choosen
		       
		message_begin(MSG_ONE, get_user_msgid("SayText"), {0,0,0}, player)
		write_byte(player)
		write_string(returnT)
		message_end()
		       
		changeTeamInfo (player, teamName)   // Changes user's team back to original
	}
}

public changeTeamInfo (player, team[])
{
	message_begin (MSG_ONE, teamInfo, _, player)   // Tells to to modify teamInfo (Which is responsable for which time player is)
	write_byte (player)            // Write byte needed
	write_string (team)            // Changes player's team
	message_end()               // Also Needed
}
