//----------------------------------------
// TestCurse
// Desc: A curse that is designed for experimentation and determining what
// all the silly fields do in the game. If you'd like to enable it change the file extension to .ks
//----------------------------------------
/*
/////////////////////////
// Translation Section //
/////////////////////////
KDCurseUnlockList.Common.push("TestCurse")
addTextKey("KinkyDungeonCurseInfoTestCurse", "The curse requires AMNT more locked restraints to break free")
addTextKey("KinkyDungeonCurseStruggleTestCurse", "Appears when pressing the struggle key")
addTextKey("KinkyDungeonCurseUnlockTestCurse", "Appears on successful unlock of the curse")
//addTextKey("KDContextMenu_StruggleCurse", "Appears in the restraint's context menu")

//////////////////////////////
// Curse Definition Section //
//////////////////////////////
KDCurses.TestCurse = {
	// REQUIRED - determines the severity of the curse, and can determine what floor it starts on
	level: 1,

	// not a fucking clue what this does. seems like an arbitrary number
	powerMult: 1,

	// optional - a boolean that determines if the restraint should be locked with it's default lock under the curse
	// ngl havent quite figured out if it really affects gameplay, cause the condition function just unlocks anyways
	lock: true,

	// optional - default is IDK, determines if a goddess shrine can remove
	noShrine: true,

	// optional, but is what adds a hex to the cursed item
	// some curses don't have this field but work anyways so idk
	activatecurse: true,

	// REQUIRED - weird behavior otherwise
	weight: (_item) => {
		return 9999999
	},

	// optional
	onApply: (item, _host) => {
		const MAX_RESTRAINTS = 15
		const MIN_RESTRAINTS = 5

		// sets the number of required locked restraints, accounting for a min and max to prevent softlocking
		KDItemDataSet(item, "NumRestraintsToUnlock", Math.min(Math.max(KDRestraint(item).power, MIN_RESTRAINTS), MAX_RESTRAINTS))

		// sets initial value of locked restraints. We can tell when restraints are added, but not locked, so we have to update this as we go
		KDItemDataSet(item, "NumLockedRestraints", KDAllRestraintDynamicList().filter(res=>res.lock!="").length)
	},

	// REQUIRED - will crash on application if missing
	condition: (item) => {
		// I'd highly recommend to return a boolean value, regardless if you utilize this or hack together a removal method later
		// if true, an "unlock" icon appears and the player can unlock the restraint, 
		return (KDAllRestraintDynamicList().filter(res=>res.lock!="").length>=KDItemDataQuery(item, "NumRestraintsToUnlock"))
	},

	// REQUIRED - will crash on removal if missing
	remove: (_item, _host, _specialMethod) => {
		// the specialMethod parameter is almost never used, and will pass false if the unlock button is used.
		
	},

	// optional - this will override the "KinkyDungeonCurseInfoTestCurse" translation key and cause it to not appear, runs this code instead
	customInfo: (item, _curse) => {
		// utilized to add specific, programatical info the the unlock button's translatable message
		KinkyDungeonSendActionMessage(4, TextGet("KinkyDungeonCurseInfoTestCurse")
			.replace("AMNT", KDItemDataQuery(item, "NumRestraintsToUnlock")-KDAllRestraintDynamicList().filter(res=>res.lock!="").length),
			KDBaseWhite, 2)

	},

	// optional - adds a LOT more functionality, basically copies the events to the restraint itself
	events: [
		{type: "SelfBondageCheck", trigger: "postApply", kind: "SelfBondage"},
		{type: "SelfBondageCheck", trigger: "tick", kind: "SelfBondage"}
	]
}


//////////////////////////////
// Event Definition Section //
//////////////////////////////

KDEventMapInventory.postApply.SelfBondageCheck = (_e, item, _data) => {
	// checks if the amount of locked restraints has changed, if it hasn't, then the applied bondage wasn't locked
	if (KDItemDataQuery(item, "NumLockedRestraints") != KDAllRestraintDynamicList().filter(res=>res.lock!="").length) return
	
	KinkyDungeonSendActionMessage(4,"The curse gently reminds you to lock your restraints", KDBaseWhite, 2)
}


KDEventMapInventory.tick.SelfBondageCheck = (_e, item, _data) => {
	// checks if the amount of locked restraints has changed
	if (KDItemDataQuery(item, "NumLockedRestraints") == KDAllRestraintDynamicList().filter(res=>res.lock!="").length) return
	
	// compares to check whether its an increase or decrease
	if (KDItemDataQuery(item, "NumLockedRestraints") > KDAllRestraintDynamicList().filter(res=>res.lock!="").length) {
		// the curse "strengthens"
		KinkyDungeonSendActionMessage(4,"Your resistance with removing locks strengthens the curse...", KDBaseWhite, 2)
	} else {
		// the curse weakens
		KinkyDungeonSendActionMessage(4,"The curse weakens as you add a lock...", KDBaseWhite, 2)
	}

	// updates the data on the item
	KDItemDataSet(item, "NumLockedRestraints", KDAllRestraintDynamicList().filter(res=>res.lock!="").length)


}

*/