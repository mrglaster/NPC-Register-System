#include <amxmodx>
#include <engine>
#include <fakemeta>
#include <hamsandwich>
#include <la2a>
#include <la2a_shop>
#include <cstrike>


new cvar_cost
new cvar_to_give

new g_itemid
static TITLE[60], itemname[100]

public plugin_init()
{
	register_plugin("[LA2A] Extra Item: SUPER TOME", "1.0", "Good_Hash")
	register_dictionary("la2a_shop.txt");
	formatex(TITLE, charsmax(TITLE), "%L",0, "SHOP_TITLE" );
	
	cvar_cost = register_cvar("la2a_supertome_cost", "500")
	cvar_to_give = register_cvar("la2a_supertome_gives", "100000")
	
	new itemabout[100]
	formatex(itemname, 99, "%L", 0, "SHOP_SUPERTOME");
	formatex(itemabout, 99, "%L", 0, "SHOP_SUPERTOME_TIP");
	g_itemid = la2a_register_item(itemname, get_pcvar_num(cvar_cost), itemabout, TEAM_ALL)
}


public la2a_item_selected(id, itemid)
{
	if(itemid != g_itemid)
		return PLUGIN_HANDLED
	
	change_user_xp(id, get_pcvar_num(cvar_to_give))
	ChatColor(id, "%L", id, "SHOP_SUPERTOME_TIP_USED", TITLE, itemname, get_pcvar_num(cvar_to_give))
	
	return PLUGIN_CONTINUE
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