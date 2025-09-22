#define MAX_HS_AWARDS				5

#define	HS_FIRST				0
#define	HS_LUCK					1
#define HS_SPREE				2
#define	HS_MASTER				3
#define HS_GODLIKE				4

//Description: Function will return the hs name based on the item id and the language of the user
LANG_GetHSName ( item_id, id, item_name[], len )
{
	
	if ( item_id < 0 )
	{
		return;
	}

	new szItemHelper[64];

	
	formatex( szItemHelper, 63, "LAHS_%d", item_id );

	// Lookup the item name
	formatex( item_name, len, "%L", id, szItemHelper );
}


new HS_AWARDING[MAX_HS_AWARDS][100] =
{
	"lol",
	"lol",
 	"lol",
 	"lol",
 	"lol"
}


#define HS_SOUNDS 3
new hssounds[HS_SOUNDS][] = 
{
	"misc/la2a_headshot1.wav",
	"misc/la2a_headshot2.wav" ,
	"misc/la2a_headshot3.wav" 
}


new kill_sounds[][] = 
{
	"misc/kill_1.wav",
	"misc/kill_2.wav" ,
	"misc/kill_3.wav" ,
	"misc/kill_4.wav" ,
	"misc/kill_5.wav" ,
	"misc/kill_6.wav" ,
	"misc/kill_7.wav" ,
	"misc/kill_8.wav" ,
	"misc/kill_9.wav" ,
	"misc/kill_10.wav" 
}

new sound_double[] = "misc/cso_doublekill.wav"
new sound_triple[] = "misc/cso_triplekill.wav"
new sound_multi[] = "misc/cso_multikill.wav"

#define TASK_DOUBLE		911
#define TASK_TRIPLE		912
#define TASK_MULTI		913

public Delayed_Play_Double(id)
{
	id -= TASK_DOUBLE;
	if ( !is_user_alive(id) )
		return
	client_cmd(id, "spk misc/cso_doublekill")
}

public Delayed_Play_Triple(id)
{
	id -= TASK_TRIPLE;
	if ( !is_user_alive(id) )
		return
	client_cmd(id, "spk misc/cso_triplekill")
}

public Delayed_Play_Multi(id)
{
	id -= TASK_MULTI;
	if ( !is_user_alive(id) )
		return
	client_cmd(id, "spk misc/cso_multikill")
}
