#if defined _la2a_included
	#endinput
#endif
#define _la2a_included

/* Проверить на регистрацию */
native is_user_registered( id )

/* Получить максимальное значение здоровья */
native get_user_mhealth(id)

/* Снять кол-во бонусов + положительные числа умножаются на -1 */
native la2a_bonuses_reduce( id, amount )

/* Сколько бонусов у игрока? */
native get_user_bonuses( id )

/* Изменить опыт игрока */
native change_user_xp( id, how )

/* Изменить кол-во бонусов игрока */
native set_user_bonuses( id, amount )