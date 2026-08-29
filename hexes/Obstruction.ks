//----------------------------------------
// Obstruction
// Desc: A hex designed to periodically lock the door
// behind the player
//----------------------------------------

// constants
const DURATION = 16



/////////////////////////
// Translation Section //
/////////////////////////
KDHexVariantList.Common.push("Obstruction")
addTextKey("curseInfoObstruction", "Curse of Obstruction: Doors seem to magically lock behind you more often")

addTextKey("CEO_Obstruction", "Your curse locks the door behind you!")

////////////////////////////
// Hex Definition Section //
////////////////////////////
KDEventHexModular.Obstruction = {
	level: 3,
	weight: (item, allHex, _data) => {
		return (!allHex?.includes("Obstruction") ? 4 : 0)
	},
	events: (_data) => [
		{trigger: "CurseTransform", type: "transform", chance: 0.05, inheritLinked: true, kind: "transform", original: "Obstruction"},
		{trigger: "playerMove", type: "Obstruction", chance: 0.2},
		{trigger: "drawSGTooltip", type: "curseInfo", msg: "Obstruction", color: KDBaseRed, inheritLinked: true, original: "Obstruction"},
		{trigger: "drawBuffIcons", type: "curseInfo", msg: "Obstruction", color: KDBaseRed, inheritLinked: true, original: "Obstruction"},
		{trigger: "postApply", inheritLinked: true, type: "cursePrefix"}
	]
}


//////////////////////////////
// Event Definition Section //
//////////////////////////////
KDEventMapInventory.playerMove.Obstruction = (e, data) => {
	// testing if the restraint is not cursed anymore
	if(!KDGetCurse(data)) return

	// Checks if the tile the player was previously standing on was a door
	let plx = KinkyDungeonPlayerEntity.lastx
	let ply = KinkyDungeonPlayerEntity.lasty
	if(KinkyDungeonTilesGet(plx + ","+ply)?.Type != "Door") return

	// ensure the event only happens periodically
	if (KDRandom()>e.chance) return

	// spawn the door lock enemy
	KinkyDungeonSummonEnemy(plx, ply, "DoorLock", 1, 0, false, DURATION)

	// close the door again (seems to be the intended behavior)
	KinkyDungeonMapSet(plx, ply, 'D')

	// inform player
	KinkyDungeonSendActionMessage(4,TextGet("CEO_Obstruction"), KDBaseWhite, 2)
}








