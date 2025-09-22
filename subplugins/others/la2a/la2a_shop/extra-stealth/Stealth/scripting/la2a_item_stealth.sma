#include <amxmodx>
#include <la2a>
#include <la2a_shop>
#include <fun>

#define PLUGIN   "[LA2A] Stealth"
#define VERSION  "1.0"
#define AUTHOR   "Weltgericht"

#define STEALTH  10.0 /* Time to be invinsivible */
#define COST 15  /* Stealth cost ( In AmmoPacks ) */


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



new g_item_stealth, Float:g_cd[33], bool:in_stealth[33]

new const start_stealth[]  = { "zombie_plague/stealth/start.wav" }
new const finish_stealth[] = { "zombie_plague/stealth/finish.wav" }

static TITLE[60], itemname[100]

public plugin_init()
{
	register_plugin(PLUGIN,VERSION,AUTHOR)
	register_dictionary("la2a_shop.txt");
	formatex(TITLE, charsmax(TITLE), "%L",0, "SHOP_TITLE" );
	
	new itemabout[100]
	formatex(itemname, 99, "%L", 0, "SHOP_STEALTH");
	formatex(itemabout, 99, "%L", 0, "SHOP_STEALTH_TIP");
	g_item_stealth = la2a_register_item(itemname, COST, itemabout, TEAM_ALL)
}

public plugin_precache()
{
	precache_sound(start_stealth)
	precache_sound(finish_stealth)
}

public la2a_item_selected(Player, itemid)
{
	if  (itemid == g_item_stealth)
	{
		/* Make Invisible */
		set_user_rendering ( Player, kRenderFxNone, 0, 0, 0, kRenderTransAlpha, 0 ) 
		in_stealth[Player] = true;
		
		/* Inform Player */
		ChatColor(Player, "%L",Player, "SHOP_STEALTH_TIP_ACTIVATED", TITLE, floatround(STEALTH) );

		/* Play sound start */
		emit_sound(Player, CHAN_AUTO, start_stealth, 1.0, ATTN_NORM, 0, PITCH_NORM)

		/* TASK to remove in %d sec. */
		set_task(STEALTH , "remove_stealth", Player+100)
		set_task(STEALTH-0.5, "out_stealth", Player+101)
		
		/* ScreenFade ON */
		message_begin(MSG_ONE_UNRELIABLE, get_user_msgid("ScreenFade"), _, Player)
		write_short(1<<12)
		write_short(1<<12)
		write_short(0x0004) /* "4" - ForEver (No Panic! We will remove it) */
		write_byte(190)
		write_byte(190)
		write_byte(190)
		write_byte(50)
		message_end()
	}
}

public out_stealth(id)
	in_stealth[id-101] = false;
		
public client_PreThink(id)
{
	if ( is_user_alive(id) )
	{
		if ( in_stealth[id] && g_cd[id] < get_gametime() )
		{
			set_user_rendering ( id, kRenderFxNone, 0, 0, 0, kRenderTransAlpha, 0 )
			g_cd[id] = get_gametime()+0.5
		}
	}
}

public remove_stealth(Player)
{
	Player -= 100;
	if ( !is_user_connected(Player) )
		return;
	/* Remove Invisiblity */
	set_user_rendering(Player)

	/* Inform Player */
	ChatColor(Player, "%L",Player, "SHOP_STEALTH_TIP_DEACTIVATED", TITLE );

	/* Play Sound Finish */
	emit_sound(Player, CHAN_AUTO, finish_stealth, 1.0, ATTN_NORM, 0, PITCH_NORM)

	/* OFF ScreenFade */
	message_begin(MSG_ONE_UNRELIABLE, get_user_msgid("ScreenFade"), _, Player)
	write_short(1<<12)
	write_short(1<<12)
	write_short(0x0000)
	write_byte(190)
	write_byte(190)
	write_byte(190)
	write_byte(0)
	message_end()
}
