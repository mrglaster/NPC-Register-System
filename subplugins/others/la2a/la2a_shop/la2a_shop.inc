#define TEAM_ALL 1
#define TEAM_VIP 2
#define TEAM_ADMIN 3

// Natives
native la2a_register_item(const item_name[], const item_cost, const item_desc[], const item_team)
native la2a_open_shop(id)

// Forwards
forward la2a_item_selected(id, item)