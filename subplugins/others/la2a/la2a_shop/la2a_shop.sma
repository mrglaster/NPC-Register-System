#include <amxmodx>
#include <cstrike>
#include <amxmisc>
#include <la2a>

#define PLUGIN "[LA2A] Addon: Shop"
#define VERSION "1.0"
#define AUTHOR "Dias + Good_Hash"

#define TEAM_ALL 1
#define TEAM_VIP 2
#define TEAM_ADMIN 3

new g_item
new Array:Item_Name, Array:Item_Cost, Array:Item_Desc, Array:Item_Team
new g_selected_forward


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

new TITLE[60];

public plugin_init()
{
	register_plugin(PLUGIN, VERSION, AUTHOR)
	register_dictionary("la2a_shop.txt");
	
	formatex(TITLE, charsmax(TITLE), "%L",0, "SHOP_TITLE" );
	
	register_clcmd( "shopmenu4", 	"open_menu_shop");
	register_clcmd("say shopmenu4", "open_menu_shop")
	register_clcmd("say /shopmenu4", "open_menu_shop")
	register_clcmd( "madshopmenu", 	"open_menu_shop");
	register_clcmd("say madshopmenu", "open_menu_shop")
	register_clcmd("say /madshopmenu", "open_menu_shop")
	
	g_selected_forward = CreateMultiForward("la2a_item_selected", ET_IGNORE, FP_CELL, FP_CELL)
}

public plugin_natives()
{
	register_native("la2a_register_item", "native_register_item", 1)
	register_native("la2a_open_shop", "open_menu_shop", 1)
}

public plugin_precache()
{
	Item_Name = ArrayCreate(64, 1)
	Item_Cost = ArrayCreate(1, 1)
	Item_Desc = ArrayCreate(64, 1)
	Item_Team = ArrayCreate(1, 1)
}

public open_menu_shop(id)
{
	if(g_item == 0)
	{
		ChatColor(id, "%L",id, "SHOP_FALSE", TITLE );
		return PLUGIN_HANDLED		
	}
	
	if(!is_user_alive(id))
	{
		ChatColor(id, "%L",id, "SHOP_NOT_ALIVE", TITLE );
		return PLUGIN_HANDLED		
	}
	
	static temp_menu[64], menu_title[100];
	static menu, temp_string1[33], temp_integer1, temp_string2[33], temp_string3[5]
	
	formatex(menu_title, charsmax(menu_title), "%L",id, "SHOP_TITLE_ALL" );
	menu = menu_create(menu_title, "menu1_handle_human")
		
	for(new i = 0; i < g_item; i++)
	{
		if(ArrayGetCell(Item_Team, i) == TEAM_ALL)
		{
			ArrayGetString(Item_Name, i, temp_string1, sizeof(temp_string1))
			temp_integer1 = ArrayGetCell(Item_Cost, i)
			ArrayGetString(Item_Desc, i, temp_string2, sizeof(temp_string2))
				
			formatex(temp_menu, sizeof(temp_menu), "%s \r%i \y%s", temp_string1, temp_integer1, temp_string2)
				
			num_to_str(i, temp_string3, sizeof(temp_string3))
			menu_additem(menu, temp_menu, temp_string3)
		}
	}
		
	menu_setprop(menu, MPROP_EXIT, MEXIT_ALL)
	menu_display(id, menu, 0)	
	
	return PLUGIN_CONTINUE
}

public menu1_handle_human(id, menu, item)
{
	if(item == MENU_EXIT)
	{
		menu_destroy(menu)
		return PLUGIN_HANDLED
	}
	
	static data[6], szName[64], access, callback
	static temp_integer1
	menu_item_getinfo(menu, item, access, data, charsmax(data), szName, charsmax(szName), callback)
	
	temp_integer1 = str_to_num(data)
	
	static cost, wp_name[64], wp_desc[64]
	cost = ArrayGetCell(Item_Cost, temp_integer1)
	ArrayGetString(Item_Name, temp_integer1, wp_name, sizeof(wp_name))
	ArrayGetString(Item_Desc, temp_integer1, wp_desc, sizeof(wp_desc))
	
	if(get_user_bonuses( id ) >= cost)
	{
		ChatColor(id, "%L",id, "SHOP_BOUGHT", TITLE, wp_name, cost)
		ChatColor(id, "%L",id, "SHOP_BOUGHT_TIP", wp_desc)
		
		la2a_bonuses_reduce( id, -cost )
		
		static g_dummy
		ExecuteForward(g_selected_forward, g_dummy, id, temp_integer1)
	} else
		ChatColor(id, "%L",id, "SHOP_NO_MONEY", TITLE, wp_name, cost)
		
	return PLUGIN_CONTINUE
}



public native_register_item(const item_name[], const item_cost, const item_desc[], const item_team)
{
	param_convert(1)
	param_convert(3)
	
	ArrayPushString(Item_Name, item_name)
	ArrayPushCell(Item_Cost, item_cost)
	ArrayPushString(Item_Desc, item_desc)
	ArrayPushCell(Item_Team, item_team)
	
	g_item++
	
	return g_item - 1
}
