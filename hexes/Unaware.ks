//----------------------------------------
// Unawareness
// Desc: A hex designed to remove the minimap
// 
//----------------------------------------


/////////////////////////
// Translation Section //
/////////////////////////
KDHexVariantList.Common.push("Unaware")
addTextKey("curseInfoUnaware", "Curse of the Unaware: Removes the minimap visibility")


////////////////////////////
// Hex Definition Section //
////////////////////////////
KDEventHexModular.Unaware = {
	level: 4,
	weight: (_item, allHex, _data) => {
		return (!allHex?.includes("Unaware") ? 5 : 0)
	},
	events: (_data) => [
		{trigger: "CurseTransform", type: "transform", chance: 0.05, inheritLinked: true, kind: "transform", original: "Unaware"},
		{trigger: "draw", type: "Unaware"},
		{trigger: "drawSGTooltip", type: "curseInfo", msg: "Unaware", color: KDBaseRed, inheritLinked: true, original: "Unaware"},
		{trigger: "drawBuffIcons", type: "curseInfo", msg: "Unaware", color: KDBaseRed, inheritLinked: true, original: "Unaware"},
		{trigger: "postApply", inheritLinked: true, type: "cursePrefix"}
	]
}

//////////////////////////////
// Event Definition Section //
//////////////////////////////
KDEventMapInventory.draw.Unaware = (e, data) => {
	// testing if the restraint is not cursed anymore
	if(!KDGetCurse(data)) return

	kdminimap.visible = false
}