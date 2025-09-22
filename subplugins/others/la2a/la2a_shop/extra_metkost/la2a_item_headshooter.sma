#include <amxmodx>
#include <engine>
#include <fakemeta>
#include <hamsandwich>
#include <la2a>
#include <la2a_shop>
#include <cstrike>

#define TASK_HUD 5345634
#define TASK_REMOVE 2423423

new bool:has_item[33]
new bool:using_item[33]
new Float:saved_timer[33]

new sync_hud1
new cvar_deadlyshot_cost
new cvar_deadlyshot_time

new g_deadlyshot
static TITLE[60], itemname[100]

public plugin_init()
{
	register_plugin("[Bio] Extra Item: Deadly Shot (Human)", "1.0", "Dias")
	register_dictionary("la2a_shop.txt");
	formatex(TITLE, charsmax(TITLE), "%L",0, "SHOP_TITLE" );
	
	
	register_event("HLTV", "event_newround", "a", "1=0", "2=0")
	RegisterHam(Ham_TraceAttack, "player", "fw_traceattack")
	
	cvar_deadlyshot_cost = register_cvar("bh_ds_cost", "350")
	cvar_deadlyshot_time = register_cvar("bh_ds_time", "25.0")
	
	sync_hud1 = CreateHudSyncObj(random_num(1, 10))
	
	new itemabout[100]
	formatex(itemname, 99, "%L", 0, "SHOP_HEADSHOOTER");
	formatex(itemabout, 99, "%L", 0, "SHOP_HEADSHOOTER_TIP");
	g_deadlyshot = la2a_register_item(itemname, get_pcvar_num(cvar_deadlyshot_cost), itemabout, TEAM_ALL)
}

public event_newround(id)
{
	remove_ds(id)
}

public la2a_item_selected(id, itemid)
{
	if(itemid != g_deadlyshot)
		return PLUGIN_HANDLED
		
	if(!has_item[id] || using_item[id])
	{
		has_item[id] = true
		using_item[id] = false
		
		set_task(0.1, "show_hud", id+TASK_HUD, _, _, "b")
	} else {
		ChatColor(id, "%L", id, "SHOP_CANT", TITLE, itemname)
		set_user_bonuses(id, get_user_bonuses(id) + get_pcvar_num(cvar_deadlyshot_cost));
	}
	
	return PLUGIN_CONTINUE
}

public event_infect(id)
{
	remove_ds(id)
}

public show_hud(id)
{
	id -= TASK_HUD

	set_hudmessage(0, 255, 0, -1.0, 0.88, 0, 1.0, 0.2, _, _, -1)	
	
	if(has_item[id])
	{
		ShowSyncHudMsg(id, sync_hud1, "%L", id, "SHOP_HEADSHOOTER_TIP_USE")
	} 
	else if(using_item[id]) 
	{
		ShowSyncHudMsg(id, sync_hud1, "%L", id, "SHOP_HEADSHOOTER_TIP_USING", floatround(saved_timer[id] - get_gametime()))		
	} 
	else 
	{
		set_hudmessage(0, 255, 0, -1.0, 0.88, 0, 2.0, 5.0)
		ShowSyncHudMsg(id, sync_hud1, "%L", id, "SHOP_HEADSHOOTER_TIP_DISABLED")
		if(task_exists(id+TASK_HUD)) remove_task(id+TASK_HUD)
	}
}

public client_PostThink(id)
{
	static Button
	Button = get_user_button(id)
	
	if(Button & IN_USE)
	{
		if(has_item[id] && !using_item[id])
		{
			has_item[id] = false
			using_item[id] = true
			
			set_task(get_pcvar_float(cvar_deadlyshot_time), "remove_headshot_mode", id+TASK_REMOVE)
			saved_timer[id] = get_gametime() + get_pcvar_float(cvar_deadlyshot_time);
		}
	}
}

public fw_traceattack(victim, attacker, Float:damage, direction[3], traceresult, dmgbits)
{
	if(using_item[attacker])
	{
		set_tr2(traceresult, TR_iHitgroup, HIT_HEAD)
	}
}

public remove_ds(id)
{
	if(has_item[id] || using_item[id])
	{
		has_item[id] = false
		using_item[id] = false		
		
		if(task_exists(id+TASK_HUD)) remove_task(id+TASK_HUD)
		if(task_exists(id+TASK_REMOVE)) remove_task(id+TASK_REMOVE)
	}	
}

public client_disconnect(id)
{
	if(task_exists(id+TASK_HUD)) remove_task(id+TASK_HUD)
	if(task_exists(id+TASK_REMOVE)) remove_task(id+TASK_REMOVE)
}

public remove_headshot_mode(id)
{
	id -= TASK_REMOVE
	
	has_item[id] = false
	using_item[id] = false
	
	if(task_exists(id+TASK_HUD)) remove_task(id+TASK_HUD)
	
	set_hudmessage(0, 255, 0, -1.0, 0.88, 0, 2.0, 5.0)
	ShowSyncHudMsg(id, sync_hud1, "%L", id, "SHOP_HEADSHOOTER_TIP_DISABLED")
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
