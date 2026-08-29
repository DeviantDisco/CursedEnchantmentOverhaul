//----------------------------------------
// RemoteControl
// Desc: An enchantment that has a 10% chance to choose a random
// nearby entity with a vibrator, and turn it on for 10 turns
//----------------------------------------

// constants
let DURATION = 10

/////////////////////////
// Translation Section //
/////////////////////////
KDEnchantVariantList.Common.push("RemoteControl")
addTextKey("KDVariableModifier_RemoteControl", "Activates Enemy Vibrators")
addTextKey("KinkyDungeonEnchMsg_RemoteControl", "A nearby enemy's vibrator was activated!")

////////////////////////////////////
// Enchantment Definition Section //
////////////////////////////////////
KDEventEnchantmentModular.RemoteControl = {
	tags: ["passive", "offense"],
	types: {
		2: /*consumable*/ null,
		1: /* weapon   */ null,
		0: /*restraint */ {
			level: 5, 
			filter: (_item, _allEnchant) => {return true},
			weight: (_item, allEnchant) => {
				// we dont want this enchant multiple times or on beneficial equipment
				// TODO - prevent enchant on beneficial restraints
				if (allEnchant.includes("RemoteControl")) 		return 0
				//if (KDRestraint(item)?.armor || KDRestraint(item)?.good) 	return 0
				return 6
			},
			events: (item, _Loot, _curse, _primaryEnchantment, _enchantments, _data) => {
				let power = Math.max(KDGetItemPower(item), 4)
				let amt = 1 // this is required for some reason
				return [
					{original: "RemoteControl", trigger: "tick", type: "RemoteControl", chance: 0.10},
					{original: "RemoteControl", trigger: "inventoryTooltip", type: "varModifier", msg: "RemoteControl", power: amt, color: "#ff0000", bgcolor: "#ff5555"},
					{original: "RemoteControl", trigger: "icon", type: "tintIcon", power: 9, color: "#ffaa44"}
				]
			}
		}
	}
}

//////////////////////////////
// Event Definition Section //
//////////////////////////////
KDEventMapInventory.tick.RemoteControl = (e, _item, _data, chance) => {
	// only activates on a percentage of ticks
	if (KDRandom()>e.chance) return

	let px = KinkyDungeonPlayerEntity.x
	let py = KinkyDungeonPlayerEntity.y

	// finds a list of nearby entities
	let nearby = KDNearbyEntities(px, py, 6)

	// filters that list for entities with toys
	nearby = nearby.filter((entities) => {return KDEnemyCanBeVibed(entities)})
	if (!nearby.length) return // ensures theres some valid enemy nearby, otherwise it will crash

	// chooses one target from list at random
	let enemy = nearby[Math.floor(KDRandom() * nearby.length)]

	// calculates distance and current vibrations of enemy
	let distance = KDistChebyshev(px-enemy.x, py-enemy.y)
	let vibeLevel = (KDEntityHasBuff(enemy, "Vibrate") ? KDEntityGetBuff(enemy, "Vibrate").power : 0)

	// sets vibration level and duration according to distance, overriding lower vibration levels
	if (distance == 1) {
		KinkyDungeonApplyBuffToEntity(enemy, KDVibrate1, {duration: DURATION, power: 3})
	} else if (distance <= 3 && vibeLevel<=3) {
		KinkyDungeonApplyBuffToEntity(enemy, KDVibrate1, {duration: DURATION, power: 2})
	} else if (vibeLevel <=1) {
		KinkyDungeonApplyBuffToEntity(enemy, KDVibrate1, {duration: DURATION, power: 1})
	}

	KinkyDungeonSendActionMessage(4, TextGet("KinkyDungeonEnchMsg_RemoteControl"), KDBaseWhite, 2)
}