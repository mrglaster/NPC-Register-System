/*
==========================
*	MYSQLX
==========================
*/

// quering locations:
// 1 = Create Tables
// 2 = Select user name
// 3 = Connection..
// 4 = Select admin-list.
// 5 = Update-DB actions.
// 6 = Update-DB in disconnect.
// 7 = Insert-DB admin logs.

#define CREATE_BANS_TABLE "CREATE TABLE IF NOT EXISTS `la2_banned_lols` (`B_id`  int(11) NULL AUTO_INCREMENT ,`B_name`  varchar(40) NULL ,`B_ip`  varchar(40) NULL ,`B_time`  timestamp NULL ON UPDATE CURRENT_TIMESTAMP ,PRIMARY KEY (`B_id`))"
#define CREATE_FAKE_LA2_OLD_TABLE "CREATE TABLE IF NOT EXISTS `la2_users` (`U_id`  int(11) NULL AUTO_INCREMENT ,`U_bonuses`  int(11) NULL, `U_kills`  int(11) NULL, `U_money`  int(11) NULL, `U_deathes`  int(11) NULL ,`U_itemID`  int(11) NULL , U_money_auto int(11) NULL, U_is_fast_rates tinyint(1) NULL, U_admin_started_elapsed varchar(250), U_name varchar(250), U_show_hud tinyint(1) ,PRIMARY KEY (`U_id`))"


#define CREATE_STATS_TABLE "CREATE TABLE IF NOT EXISTS `la2_user_stats` (`S_id` int(11) NOT NULL AUTO_INCREMENT,`S_name` varchar(80),`S_kills` int(11),`S_deathes` int(11),`S_hs` int(11),`S_online` int(11), `S_ta` int(11),`S_ta_killed` int(11),`S_damage` int(11),`S_suicide` int(11),`S_shots_to_kill` int(11),`S_shots` int(11),`S_shots_at_target` int(11),PRIMARY KEY (`S_id`,`S_name`) )"
#define CREATE_LOGS_TABLE  "CREATE TABLE IF NOT EXISTS `la2a_admin_logs` (`id` INT(11) NOT NULL AUTO_INCREMENT PRIMARY KEY, `hostname` VARCHAR( 100 ) NOT NULL ,`adminname` VARCHAR( 100 ) NOT NULL , `steamid` VARCHAR( 100 ) NOT NULL, `connecttime` TIME NOT NULL default '00:00:00' ,`connectdate` DATE NOT NULL default '0000-00-00')" 
#define CREATE_ADMIN_TABLE  "CREATE TABLE IF NOT EXISTS `la2_admin_servers` (`S_ip_id` INT(11) NOT NULL AUTO_INCREMENT PRIMARY KEY, `S_ip_port` VARCHAR( 100 ) NOT NULL ,`S_nick` VARCHAR( 100 ) NOT NULL , `S_access` VARCHAR( 100 ) NOT NULL, `S_time_lapsed` VARCHAR( 100 ) NOT NULL)" 

/// CREATE_ADMIN_MAIN_TABLE "CREATE TABLE IF NOT EXISTS `la2a_mad_servers` (ma_id int(11) NOT NULL AUTO_INCREMENT,ma_server_hostname varchar(100),ma_server_ip_port varchar(100),ma_admin_id int(11),ma_activated tinyint(1) DEFAULT '0',ma_last_update timestamp NULL ON UPDATE CURRENT_TIMESTAMP,PRIMARY KEY(ma_id)) ENGINE=MyISAM DEFAULT CHARSET=utf8;"
////CREATE_ADMIN_SERVERS "CREATE TABLE IF NOT EXISTS `la2a_admin_servers` ( `a_id` int(11) NOT NULL AUTO_INCREMENT, `a_server_ip_port` varchar(100) DEFAULT NULL, `a_name` varchar(120) DEFAULT NULL, `a_access` varchar(100) 
/////DEFAULT NULL, `a_time_lapsed` varchar(100) DEFAULT NULL,`a_last_update` timestamp NULL ON UPDATE CURRENT_TIMESTAMP , PRIMARY KEY (`a_id`) ) ENGINE=MyISAM AUTO_INCREMENT=1 DEFAULT CHARSET=utf8;"


/////CREATE_LA2A_USERS	"CREATE TABLE IF NOT EXISTS `la2a_users` ( `la2_id` int(11) NOT NULL AUTO_INCREMENT, `la2_bid`
/// int(11) DEFAULT NULL, `la2_online_time` int(11) DEFAULT '0', `la2_itemID` int(11) DEFAULT NULL, `la2_kills` int(11) DE
////FAULT NULL, `la2_s_hudcolor` varchar(255) DEFAULT 0, `la2_s_hud` tinyint(1) DEFAULT 0, `la2_s_getmoney` int(7) DEFAULT 4500, `la2_s_automoney`
//// tinyint(1) DEFAULT 0, `la2_fast_rates_lapsed` varchar(255) DEFAULT NULL, `la2_is_fast_rates` tinyint(1) DEFAULT 0,`la2_online` tinyint(1) DEFAULT 0,`la2_deathes` int(11) DEFAULT NULL,`la2_bonuses` int(11) DEFAULT NULL,`la2_money` int(11) DEFAULT NULL,  DEFAULT '0', `la2a_last_update` timestamp NULL ON UPDATE CURRENT_TIMESTAMP , PRIMARY KEY (`la2_id`) ) ENGINE=MyISAM AUTO_INCREMENT=1 DEFAULT CHARSET=utf8;"

#define TOTAL_TABLES		1
new const szTables[TOTAL_TABLES][] = 
{
	"CREATE TABLE IF NOT EXISTS `la2a_users_serverconf` ( `config_id` varchar(50) NOT NULL, `config_server_ip_port` varchar(255) NOT NULL, `config_rcon` varchar(255) NOT NULL, `config_hostname` varchar(255) NOT NULL, PRIMARY KEY  (`config_id`) ) TYPE=MyISAM;"
};

#define TOTAL_CHECK_QUERIES	2
new const MYSQL_SELECT_QUERY[TOTAL_CHECK_QUERIES][] = 
{
	"SELECT user_id, user_name, user_salt, user_password FROM `%s` WHERE ((user_name = '%s') AND (user_password = '%s')) LIMIT 1",
	"SELECT user_id, user_name, user_salt, user_password FROM `%s` WHERE (user_name = '%s') LIMIT 1"
};



#define TOTAL_SAVE_QUERIES	4
new const MYSQL_SAVE_QUERY[TOTAL_SAVE_QUERIES][] = 
{
	"UPDATE `la2a_users` SET `la2_online_time` = '%i', `la2_itemID` = '%d', `la2_kills` = '%d', `la2_s_hudcolor` = '%s', `la2_deathes` = '%d',`la2_bonuses` = '%d',`la2_money` = '%d', `la2_online` = '0', la2a_last_update = NOW() WHERE (la2_bid = '%d')",
	"INSERT INTO %s (hostname, adminname, connecttime, connectdate)VALUES ('%s','%s','%s','%s')",
	"REPLACE INTO `la2a_dr_lifes` ( `name` , `lifes`, `la2a_last_update` ) VALUES ( '%s' , '%d', NOW() );",
	"UPDATE `la2a_users` SET `la2_online_time` = '%i', `la2_kills` = '%d', `la2_deathes` = '%d', `la2_online` = '0', la2a_last_update = NOW() WHERE (la2_bid = '%d')"	
};



#define TOTAL_SCHECK_QUERIES	8
new const MYSQL_SCHECK_QUERY[TOTAL_SCHECK_QUERIES][] = 
{
	"SELECT a_id, a_server_ip_port, a_name, a_access  FROM `la2a_admin_servers` WHERE (a_name = '%s' AND a_server_ip_port = '%s') LIMIT 1;",
	"REPLACE INTO `la2a_mad_servers` ( `ma_server_hostname` , `ma_server_ip_port` , `ma_admin_id`,  `ma_activated` , `ma_last_update` ) VALUES ( '%s', '%s', '%i', '1', NOW() );",
	"SELECT *  FROM `la2a_users` WHERE la2_bid = '%i' LIMIT 1;",
	"SELECT *  FROM `la2_users` WHERE U_name = '%s' LIMIT 1;",
	"INSERT INTO `la2a_users` ( `la2_bid` , `la2_online_time` , `la2_itemID`, `la2_kills`, `la2_s_hud`, `la2_s_automoney`, `la2_fast_rates_lapsed`, `la2_is_fast_rates`, `la2_deathes`, `la2_bonuses`, `la2_money` ) VALUES ( '%i' , '%i', '%i', '%i' , '%i', '%i', '%s', '%i', '%i', '%i', '%i' );",
	"SELECT e_id, e_server_ip_port, e_name, e_rates  FROM `la2a_erates_servers` WHERE (e_name = '%s' AND e_server_ip_port = '%s') LIMIT 1;",
	"SELECT *  FROM `la2a_dr_lifes` WHERE name = '%s' LIMIT 1;",
	"INSERT INTO `la2a_dr_lifes` ( `name` , `lifes` ) VALUES ( '%s' , '%d' );"
	//"INSERT INTO la2a_users SET a_id, a_server_ip_port, a_name, a_access  FROM `la2a_admin_servers` WHERE (a_name = '%s' AND a_server_ip_port = '%s') LIMIT 1;"
};



// Create all of our tables!
MYSQLX_CreateTables()
{
	// Create the default tables if we need to
	for ( new i = 0; i < TOTAL_TABLES; i++ )
	{
		query = SQL_PrepareQuery( g_SqlConnection, szTables[i] );
	
		if ( !SQL_Execute( query ) )
		{
			MYSQLX_Error( query, szTables[i], 1 );
	
			return;
		}

		SQL_FreeHandle( query );
	}
	
	query = SQL_PrepareQuery( g_SqlConnection, CREATE_BANS_TABLE );
	
	if ( !SQL_Execute( query ) )
	{
		MYSQLX_Error( query, CREATE_BANS_TABLE, 1 );
	
		return;
	}

	SQL_FreeHandle( query );
	
	
	query = SQL_PrepareQuery( g_SqlConnection, CREATE_FAKE_LA2_OLD_TABLE );
	
	if ( !SQL_Execute( query ) )
	{
		MYSQLX_Error( query, CREATE_FAKE_LA2_OLD_TABLE, 1 );
	
		return;
	}

	SQL_FreeHandle( query );
	
	
	query = SQL_PrepareQuery( g_SqlConnection, CREATE_LOGS_TABLE );
	
	if ( !SQL_Execute( query ) )
	{
		MYSQLX_Error( query, CREATE_LOGS_TABLE, 1 );
	
		return;
	}

	SQL_FreeHandle( query );
}



MYSQLX_Error( Handle:query, szQuery[], id )
{
	new szError[256];
	new iErrNum = SQL_QueryError( query, szError, 255 );

	WC3_Log( true, "%s Error in querying database, location: %d", TITLE, id );
	WC3_Log( true, "%s Message: %s (%d)", TITLE, szError, iErrNum );
	WC3_Log( true, "%s Query statement: %s ", TITLE, szQuery );

	SQL_FreeHandle( query );

	// MySQL server has gone away ( errnum 2006)
	if ( iErrNum == 2006 )
	{
		WC3_Log( true, "%s Attempting to re-establish connection to MySQL server", TITLE );
		
		// Close the connection
		MYSQLX_Close();

		// Re-open the connection
		MYSQLX_Init();
	}
}

// Function will simply log to a file as well as amxx logl credits to Geesu
WC3_Log( bool:bAmxx, const fmt[], ... )
{
	static szFormattedText[512];
	vformat( szFormattedText, 511, fmt, 3 );

	// Write to amxx log file
	if ( bAmxx )
	{
		log_amx( szFormattedText );
	}

	new szLogFile[128];
	get_configsdir( szLogFile, 127 );
	formatex( szLogFile, 127, "%s/la2a_error.log", szLogFile );

	// Write to the war3ft log file as well
	log_to_file( szLogFile, szFormattedText );
}

/*ALTER TABLE `la2a_users`
ADD COLUMN `la2_evil_ban`  tinyint(1) NULL DEFAULT 0 AFTER `la2_online`;
*/
