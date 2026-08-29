//----------------------------------------
// HumanFurniture
// Desc: A curse designed to unlock only when the player locks themselves in furniture.
// Can either be a relatively light punishment or get caught and put in jail. Depends on furniture available
//----------------------------------------

const FURNITURE_LIST = ["FutureBox", "BarrelTrap", "CageTrap", "Sarcophagus", "SaddleMachine", "DisplayTrap", "DollStand", "LatexDollStand", "OneBar", "OneBarStand", "DollStandSFW", "BedTrap"]

/////////////////////////
// Translation Section //
/////////////////////////
KDCurseUnlockList.Common.push("HumanFurniture")
addTextKey("KinkyDungeonCurseInfoHumanFurniture", "The item desires to see the player in bondage furniture")
addTextKey("KinkyDungeonCurseStruggleHumanFurniture", "The cursed seal laughs, and can't wait to see you trapped")
addTextKey("KinkyDungeonCurseUnlockHumanFurniture", "The cursed seal is pleased with your predicament")
//addTextKey("KDContextMenu_StruggleCurse", "Appears in the restraint's context menu")

//////////////////////////////
// Curse Definition Section //
//////////////////////////////
KDCurses.HumanFurniture = {
	level: 5,
	powerMult: 3.1,
	lock: true,
	activatecurse: true,

	weight: (_item) => {
		return 6
	},
	onApply: (_item, _host) => {},
	condition: (_item) => {
		return (KDAllRestraintDynamicList().filter(res=>FURNITURE_LIST.includes(res.name)).length)
	},
	remove: (_item, _host, _specialMethod) => {},
}
