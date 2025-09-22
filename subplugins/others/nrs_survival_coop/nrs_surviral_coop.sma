#include <amxmodx>
#include <amxmisc>
//#include <fakemeta>
//#include <hamsandwich>
//#include <engine>


// Spawn-system
new const SPAWNS_FILE[] = "%s/nrs_configs/zc_%s.cfg"
const MAX_SPAWNS = 128
new Float:g_spawns[MAX_SPAWNS][3], g_total_spawns
new Float:g_spawns_gates_1[MAX_SPAWNS][3], g_total_spawns_gates1
new Float:g_spawns_gates_2[MAX_SPAWNS][3], g_total_spawns_gates2


public plugin_init() 
{
	register_plugin("NRS :: Surviral Cooperative Mode","1.1b","Good_Hash")
	
	new iMapName[53]
	
	get_mapname( iMapName, 52 ); 
     
	if( containi(iMapName, "npc_es_") != -1 ) 
	{
		pause("acd","nrs_bossgame.amxx");
	}
	else
		pause("ad")
		
}

public plugin_precache()
{
	load_spawn_points();
}


load_spawn_points()
{
	// Check for spawns points of the current map
	new cfgdir[32], mapname[32], filepath[100], linedata[64]
	get_configsdir(cfgdir, charsmax(cfgdir))
	get_mapname(mapname, charsmax(mapname))
	formatex(filepath, charsmax(filepath), SPAWNS_FILE, cfgdir, mapname)
	
	// Load spawns points
	if (file_exists(filepath))
	{
		new file = fopen(filepath,"rt"), row[4][6], gate
		
		while (file && !feof(file))
		{
			fgets(file, linedata, charsmax(linedata))
			
			// invalid spawn
			if(!linedata[0] || str_count(linedata,' ') < 2) continue;
			
			// get spawn point data
			parse(linedata,row[0],5,row[1],5,row[2],5,row[3],5)
			
			// origin
			gate = str_to_num(row[0])
			if (gate == 1 && g_total_spawns_gates1<MAX_SPAWNS)
			{
				g_spawns_gates_1[g_total_spawns_gates1][0] = floatstr(row[1])
				g_spawns_gates_1[g_total_spawns_gates1][1] = floatstr(row[2])
				g_spawns_gates_1[g_total_spawns_gates1][2] = floatstr(row[3])
				g_total_spawns_gates1++
			}
			else if (gate == 2 && g_total_spawns_gates2<MAX_SPAWNS)
			{
				g_spawns_gates_2[g_total_spawns_gates2][0] = floatstr(row[1])
				g_spawns_gates_2[g_total_spawns_gates2][1] = floatstr(row[2])
				g_spawns_gates_2[g_total_spawns_gates2][2] = floatstr(row[3])
				g_total_spawns_gates2++
			}
			else if (g_total_spawns<MAX_SPAWNS)
			{
				g_spawns[g_total_spawns][0] = floatstr(row[1])
				g_spawns[g_total_spawns][1] = floatstr(row[2])
				g_spawns[g_total_spawns][2] = floatstr(row[3])
				g_total_spawns++
			}
		}
		if (file) fclose(file)
	}
}
stock str_count(const str[], searchchar)
{
	new count, i, len = strlen(str)
	
	for (i = 0; i <= len; i++)
	{
		if(str[i] == searchchar)
			count++
	}
	
	return count;
}



public plugin_natives()
	register_native("is_npc_mode", "fake", 1)
	

public fake()
	return 1
