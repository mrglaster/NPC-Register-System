#define MAX_ITEMS				13

#define	NONE_ID					0
#define	EXO_ID					1
#define ARMOR_ID				2
#define	BULLETS_ID				3
#define BOOTS_ID				4
#define	SNIPER_ID				5
#define	KNOLEDGE_ID				6
#define	TOME_ID					7
#define	GOLDEN_M3_ID				8
#define MEDKIT_ID				9
#define CLONE_ID				10
#define INFECT_ID				11
#define FROST_ID				12

//Description: Function will return the shopmenu item name based on the item id and the language of the user
LANG_GetItemName ( item_id, id, item_name[], len )
{
	
	if ( item_id < 0 )
	{
		return;
	}

	new szItemHelper[64];

	
	formatex( szItemHelper, 63, "LAITEM_%d", item_id );

	// Lookup the item name
	formatex( item_name, len, "%L", id, szItemHelper );
}


new My_Items[MAX_ITEMS][100] =
{
	"Нет предмета",
	"Экзоскелет",
 	"Титановый бронежелет",
 	"Бронебойные пули",
 	"Супер ботинки скорости",
 	"Истинный снайпер",
 	"Жажда Знаний",
 	"Дверний том знаний",
 	"Золотой дробовик",
 	"Медпакет",
 	"Сила Ситхов",
	"Инфекция",
	"FROST"
}


new MP5_MODEL_NAME[64] = "models/dualmp5.mdl"
new M3_V_MODEL[64] = "models/la2/v_golden_m3.mdl"
new M3_P_MODEL[64] = "models/p_m3.mdl"
new M3_W_MODEL[64] = "models/la2/w_golden_m3.mdl"
new V_ZM_MODEL[] = "models/death_assist/v_knife_zombie.mdl"
new MP5_SW_V[64] = "models/v_sw_mp5.mdl";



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

new IN_MOVE[MAXPLAYERS], Cooldown_medkit[33], golden_sprite, goldenm3_dmg, g_msgScreenShake;
