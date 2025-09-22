#include <amxmodx>
#include <engine>
#include <fun>
#include <fakemeta>
#include <hamsandwich>
#include <la2a>
#include <la2a_shop>
#include <cstrike>


#define ZOMBIE_PAIN 2
new pain_zombie[ZOMBIE_PAIN][] = 
{
	"la2zombie_source/zombie_pain1.wav",
	"la2zombie_source/zombie_pain2.wav" 
}


#define ZOMBIE_DEATH 2
new death_zombie[ZOMBIE_DEATH][] = 
{
	"la2zombie_source/zombie_die1.wav",
	"la2zombie_source/zombie_die2.wav"
}

new V_ZM_MODEL[] = "models/death_assist/v_knife_zombie.mdl"



new remove[33]
new cvar_cost
new bool:have_exo[33]
new g_itemid
static TITLE[60], itemname[100]

public plugin_init()
{
	register_plugin("[LA2A] Extra Item: Zombie", "1.1", "Good_Hash & sOynd")
	register_dictionary("la2a_shop.txt");
	formatex(TITLE, charsmax(TITLE), "%L",0, "SHOP_TITLE" );
	
	register_clcmd("drop", "cmdDrop");
	register_clcmd("ololotest", "test");
	
	cvar_cost = register_cvar("la2a_zombie_cost", "75")
	
	register_event("CurWeapon","current_weapon","be","1=1")
	register_event("WeapPickup",				"current_weapon","b","1=19")
	register_event( "DeathMsg",	 "EventDeath",      "a");
	
	RegisterHam(Ham_Touch, "weaponbox", "fwdTouch") 
	RegisterHam(Ham_Touch, "armoury_entity", "fwdTouch")
	RegisterHam(Ham_Spawn, "player", "player_spawn", 1)
	
	new itemabout[100]
	formatex(itemname, 99, "%L", 0, "SHOP_ZOMBIE");
	formatex(itemabout, 99, "");
	g_itemid = la2a_register_item(itemname, get_pcvar_num(cvar_cost), itemabout, TEAM_ALL)
}
public plugin_precache() 
{
	precache_model("models/player/zombie_source/zombie_source.mdl")
	precache_sound("la2zombie_source/zombie_infec.wav")
	
	new i;
	
	for (i = 0; i < ZOMBIE_PAIN; i++)
		precache_sound(pain_zombie[i])
		
	for (i = 0; i < ZOMBIE_DEATH; i++)
		precache_sound(death_zombie[i])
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
	{
		New_damage *= 0.5
		emit_sound(enemy, CHAN_VOICE, pain_zombie[random_num(0, ZOMBIE_PAIN - 1)], 1.0, ATTN_NORM, 0, PITCH_NORM)
	}
		
	SetHamParamFloat(4, New_damage);
	return HAM_HANDLED;
}
public EventDeath( ) 
{
	new victim = read_data(2);
	remove[victim]--
	if(have_exo[victim])
	{
		emit_sound(victim, CHAN_VOICE, death_zombie[random_num(0, ZOMBIE_DEATH - 1)], 1.0, ATTN_NORM, 0, PITCH_NORM)
		if(remove[victim] <= 0)
			have_exo[victim]=false
	}
	
}
public fwdTouch(id)
{
	if ( !is_user_alive(id) )
		return HAM_IGNORED
		
	if(have_exo[id])
		return HAM_SUPERCEDE
		
	return HAM_IGNORED
}

public current_weapon(id)
{
	if(have_exo[id])
	{
		set_user_maxspeed(id, 250.0)
		cs_set_user_model(id, "zombie_source")
		engclient_cmd(id,"weapon_knife")
		entity_set_string(id,EV_SZ_viewmodel,V_ZM_MODEL)
		set_pev( id, pev_weaponmodel2, "" );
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
	set_user_health(id, 10000)
	strip_user_weapons ( id );
	give_item(id, "weapon_knife");
	current_weapon(id)
	
	emit_sound(id, CHAN_VOICE, "la2zombie_source/zombie_infec.wav", 1.0, ATTN_NORM, 0, PITCH_NORM)
	re_zombie_spawn_effects (id )
	static name[32]
	get_user_name(id, name, sizeof name -1)
				
	set_hudmessage(225, 0, 25, -1.0, 0.25, 1, 0.0, 2.0, 1.0, 1.0, -1)
	show_hudmessage(0, "%L",0,"SHOP_ZOMBIE_HUD", name)
	ChatColor(id, "%L", id, "SHOP_BOUGHT_ZOMBIE", TITLE  );
}


public re_zombie_spawn_effects (id )
{
	if ( !is_user_alive ( id ) )
		return;
		
	const UNIT_SECOND = (1<<12)
	
	message_begin(MSG_ONE_UNRELIABLE, get_user_msgid("ScreenShake"), _, id)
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
