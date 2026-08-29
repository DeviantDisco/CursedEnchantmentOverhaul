//----------------------------------------
// Confiscation
// Desc: A hex designed to remove all the players keys, and
// ability to unlock locks
//----------------------------------------

// constants
const KEY_NAMES = ["CuffKeys", "RedKey", "BlueKey", "MistressKey", "KeyCard"]

/////////////////////////
// Translation Section //
/////////////////////////
KDHexVariantList.Common.push("Confiscation")
addTextKey("curseInfoConfiscation", "Curse of Confiscation: Your keys have been confiscated by this curse")

addTextKey("CEO_ConfiscationInit", "All your keys have been confiscated by the curse")
addTextKey("CEO_Confiscation", "The key you picked up has been confiscated by the curse!")

////////////////////////////
// Hex Definition Section //
////////////////////////////
KDEventHexModular.Confiscation = {
	level: 5,
	weight: (item, allHex, _data) => {
		console.log(item)
		return (!allHex?.includes("Confiscation") ? 4 : 0)
	},
	events: (_data) => [
		{trigger: "CurseTransform", type: "transform", chance: 0.05, inheritLinked: true, kind: "transform", original: "Confiscation"},
		{trigger: "tick", type: "Confiscation"},
		{trigger: "remove", type: "Confiscation"},
		{trigger: "drawSGTooltip", type: "curseInfo", msg: "Confiscation", color: KDBaseRed, inheritLinked: true, original: "Confiscation"},
		{trigger: "drawBuffIcons", type: "curseInfo", msg: "Confiscation", color: KDBaseRed, inheritLinked: true, original: "Confiscation"},
		{trigger: "postApply", inheritLinked: true, type: "cursePrefix"}
	]
}

//////////////////////////////
// Event Definition Section //
//////////////////////////////
KDEventMapInventory.tick.Confiscation = (_e, data) => {
	// testing if the restraint is not cursed anymore
	if (!KDGetCurse(data)) return

	// ENSURES THIS FUNCTION DOES NOT RUN WHEN RESTRAINT IS A MIMIC, otherwise transforming wipes item data
	if (data.name.includes("Mimic") || data.name.includes("MimicHoly")) return

	// ensure the data is setup correctly on the restraint
	if (!KDItemDataQuery(data, "Init")) {
		KDItemDataSet(data, "Init", true)

		// setting the initial values of the keys
		KDItemDataSet(data, "CuffKeys",		KDAllInventorySafe().find(item => item.name == "CuffKeys")?.quantity || 0)
		KDItemDataSet(data, "RedKey",		KDAllInventorySafe().find(item => item.name == "RedKey")?.quantity || 0)
		KDItemDataSet(data, "BlueKey",		KDAllInventorySafe().find(item => item.name == "BlueKey")?.quantity || 0)
		KDItemDataSet(data, "MistressKey",	KDAllInventorySafe().find(item => item.name == "MistressKey")?.quantity || 0)
		KDItemDataSet(data, "KeyCard",		KDAllInventorySafe().find(item => item.name == "KeyCard")?.quantity || 0)

		KinkyDungeonSendActionMessage(4,TextGet("CEO_ConfiscationInit"), KDBaseWhite, 2)
	} else {
		// checking if there are no keys to confiscate. dont ask me how this works its witchcraft. Simply returns true if theres no keys in inventory
		// (every() returns false immediately on finding the first falsey value, so we trick it by inverting what we look for)
		if(KDAllInventorySafe().every(item => !KEY_NAMES.includes(item.name))) return

		// if the data is setup, we only have to update the values
		KDItemDataSet(data, "CuffKeys",		KDItemDataQuery(data, "CuffKeys")	+KDAllInventorySafe().find(item => item.name == "CuffKeys")?.quantity || 0)
		KDItemDataSet(data, "RedKey",		KDItemDataQuery(data, "RedKey")		+KDAllInventorySafe().find(item => item.name == "RedKey")?.quantity || 0)
		KDItemDataSet(data, "BlueKey",		KDItemDataQuery(data, "BlueKey")	+KDAllInventorySafe().find(item => item.name == "BlueKey")?.quantity || 0)
		KDItemDataSet(data, "MistressKey",	KDItemDataQuery(data, "MistressKey")+KDAllInventorySafe().find(item => item.name == "MistressKey")?.quantity || 0)
		KDItemDataSet(data, "KeyCard",		KDItemDataQuery(data, "KeyCard")	+KDAllInventorySafe().find(item => item.name == "KeyCard")?.quantity || 0)

		KinkyDungeonSendActionMessage(4,TextGet("CEO_Confiscation"), KDBaseWhite, 2)
	}

	// wiping the keys from the player's inventory
	KinkyDungeonInventoryRemove(KDAllInventorySafe().find(item => item.name == "CuffKeys"))
	KinkyDungeonInventoryRemove(KDAllInventorySafe().find(item => item.name == "RedKey"))
	KinkyDungeonInventoryRemove(KDAllInventorySafe().find(item => item.name == "BlueKey"))
	KinkyDungeonInventoryRemove(KDAllInventorySafe().find(item => item.name == "MistressKey"))
	KinkyDungeonInventoryRemove(KDAllInventorySafe().find(item => item.name == "KeyCard"))
}

KDEventMapInventory.remove.Confiscation = (_e, data) => {
	// test if the restraint is cursed still, as this event unfortunately triggers for ANY restraint removal
	if(KDGetCurse(data)) return

	// at this point, something was removed, and the current restraint is not cursed *anymore*, so we'll refund the player based off the item's data
	KDGiveItem("CuffKeys",		KDItemDataQuery(data, "CuffKeys") || 0)
	KDGiveItem("RedKey",		KDItemDataQuery(data, "RedKey") || 0)
	KDGiveItem("BlueKey",		KDItemDataQuery(data, "BlueKey") || 0)
	KDGiveItem("MistressKey",	KDItemDataQuery(data, "MistressKey") || 0)
	KDGiveItem("KeyCard",		KDItemDataQuery(data, "KeyCard") || 0)

	// sets values to 0
	KDItemDataSet(data, "CuffKeys", 0)
	KDItemDataSet(data, "RedKey", 0)
	KDItemDataSet(data, "BlueKey", 0)
	KDItemDataSet(data, "MistressKey", 0)

	return
}