#include <amxmodx>
#include <engine>
#include <fun>
#include <fakemeta>
#include <hamsandwich>
#include <la2a>
#include <la2a_shop>
#include <cstrike>

new remove[33]
new cvar_cost
new bool:have_exo[33]
new g_itemid
static TITLE[60], itemname[100]

public plugin_init()
{
	register_plugin("[LA2A] Extra Item: ExoSkeletone", "1.1", "Good_Hash & sOynd")
	register_dictionary("la2a_shop.txt");
	formatex(TITLE, charsmax(TITLE), "%L",0, "SHOP_TITLE" );
	
	register_clcmd("drop", "cmdDrop");
	register_clcmd("ololotest", "test");
	
	cvar_cost = register_cvar("la2a_exo_cost", "75")
	
	register_event("CurWeapon","current_weapon","be","1=1")
	register_event( "DeathMsg",	 "EventDeath",      "a");
	
	RegisterHam(Ham_Touch, "weaponbox", "fwdTouch") 
	RegisterHam(Ham_Touch, "armoury_entity", "fwdTouch")
	RegisterHam(Ham_Spawn, "player", "player_spawn", 1)
	
	new itemabout[100]
	formatex(itemname, 99, "%L", 0, "SHOP_EXO");
	formatex(itemabout, 99, "");
	g_itemid = la2a_register_item(itemname, get_pcvar_num(cvar_cost), itemabout, TEAM_ALL)
}
public plugin_precache() 
{
	precache_model("models/player/exo/exo.mdl");
	precache_model("models/player/exo/exoT.mdl");
}

public client_connect(id)have_exo[id]=false

public cmdDrop(id)
{
	if(have_exo[id])
		return PLUGIN_HANDLED
		
	return PLUGIN_CONTINUE;
}
public hook_TakeDamage(enemy, weapon, id, Float:damage, damagebits)
{
	if ( !is_user_alive ( enemy ) || !is_user_alive ( id ) || id < 1 || enemy < 1 )
		return HAM_HANDLED;
	
	new Float:New_damage = damage;
	
	if ( have_exo[id] )
		New_damage *= 3
	
	if ( have_exo[enemy] )
		New_damage *= 0.7
		
	SetHamParamFloat(4, New_damage);
	return HAM_HANDLED;
}
public EventDeath( ) 
{
	new victim = read_data(2);
	remove[victim]--
	if(have_exo[victim])
	{
		if(remove[victim] <= 0)
			have_exo[victim]=false
	}
	
}
public fwdTouch(id)
{
	if(is_user_alive(id) && have_exo[id] && 1 <= id <= 32)return HAM_SUPERCEDE
	return HAM_IGNORED
}

public current_weapon(id)
{
	if(have_exo[id])
	{
		set_user_maxspeed(id, 150.0)
		cs_set_user_model(id, "exo")
	}
}

public player_spawn(id)
	if(have_exo[id])
		SetExo(id)

		public test(id)
		{
			SetExo(id)
			remove[id] = 2
		}
		
public la2a_item_selected(id, itemid)
{
	if(itemid != g_itemid)
		return PLUGIN_HANDLED
	
	SetExo(id)
	remove[id] = 2
	
	return PLUGIN_CONTINUE
}

public SetExo(id)
{
	have_exo[id]=true
	cs_set_user_armor(id, 300, CS_ARMOR_VESTHELM);
	set_user_health(id, get_user_health(id)*3)
	strip_user_weapons ( id );
	give_item(id, "weapon_m249");
	give_item(id, "ammo_556natobox");
	give_item(id, "ammo_556natobox");
	give_item(id, "ammo_556natobox");
	give_item(id, "ammo_556natobox");
	give_item(id, "ammo_556natobox");
	give_item(id, "ammo_556natobox");
	current_weapon(id)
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
