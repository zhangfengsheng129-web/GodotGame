
extends RefCounted

const GREEN_DAMAGE = 2
const YELLOW_DAMAGE = 1
const GRAY_DAMAGE = 0


func calculate_damage(result: Array[String]) -> int:
	var damage = 0

	for color in result:
		match color:
			"green":
				damage += GREEN_DAMAGE
			"yellow":
				damage += YELLOW_DAMAGE
			"gray":
				damage += GRAY_DAMAGE

	return damage
