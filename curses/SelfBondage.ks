//----------------------------------------
// SelfBondageCurse
// Desc: A curse that requires the player to restrain themselves
// with a certain amount of locked restraints to unlock. Will lock all other restraints on unlocking
//----------------------------------------
const MAX_RESTRAINTS = 15
const MIN_RESTRAINTS = 5

/////////////////////////
// Translation Section //
/////////////////////////
KDCurseUnlockList.Common.push("SelfBondage")
addTextKey("KinkyDungeonCurseInfoSelfBondage", "The curse requires AMNT more locked restraints to break free")
addTextKey("KinkyDungeonCurseStruggleSelfBondage", "This curse is urging you to add more bondage")
addTextKey("KinkyDungeonCurseUnlockSelfBondage", "The curse maliciously upgraded all your non-locked restraints!")

addTextKey("CEO_SelfBondageReminder", "The curse gently reminds you to lock your restraints")
addTextKey("CEO_SelfBondageResistance", "Your resistance with removing locks strengthens the curse...")
addTextKey("CEO_SelfBondageWeaken", "The curse weakens as you add a lock...")

//////////////////////////////
// Curse Definition Section //
//////////////////////////////
KDCurses.SelfBondage = {
	powerMult: 2.4,
	lock: true,
	level: 4,
	activatecurse: true,
	weight: (_item) => {
		return 6
	},
	onApply: (item, _host) => {
		// sets the number of required locked restraints, accounting for a min and max to prevent softlocking
		KDItemDataSet(item, "NumRestraintsToUnlock", Math.min(Math.max(KDRestraint(item).power, MIN_RESTRAINTS), MAX_RESTRAINTS))

		// sets initial value of locked restraints. We can tell when restraints are added, but not locked, so we have to update this as we go
		KDItemDataSet(item, "NumLockedRestraints", KDAllRestraintDynamicList().filter(res=>res.lock!="").length)
	},
	condition: (item) => {
		// unlocks based off the number of locked restraints on the player
		return (KDAllRestraintDynamicList().filter(res=>res.lock!="").length>=KDItemDataQuery(item, "NumRestraintsToUnlock"))
	},
	remove: (_item, _host, _specialMethod) => {
		// maliciously locks EVERY restraint that wasn't previously locked
		KDAllRestraintDynamicList().filter(res => KinkyDungeonIsLockable(KDRestraint(res))&&res.lock=="").map(res => res.lock="Red_Hi")
	},
	customInfo: (item, _curse) => {
		KinkyDungeonSendActionMessage(4, TextGet("KinkyDungeonCurseInfoSelfBondage")
			.replace("AMNT", KDItemDataQuery(item, "NumRestraintsToUnlock")-KDAllRestraintDynamicList().filter(res=>res.lock!="").length),
			KDBaseWhite, 2)
	},
	events: [
		{type: "SelfBondageCheck", trigger: "postApply", kind: "SelfBondage"},
		{type: "SelfBondageCheck", trigger: "tick", kind: "SelfBondage"}
	]
}

//////////////////////////////
// Event Definition Section //
//////////////////////////////

// checks if added bondage comes with a lock already, otherwise reminds the player to add a lock
// BUG - this event triggers on rearranging the top level restraint within a group. Slightly annoying
KDEventMapInventory.postApply.SelfBondageCheck = (_e, item, _data) => {
	// checks if the amount of locked restraints has changed, if it hasn't, then the applied bondage wasn't locked
	if (KDItemDataQuery(item, "NumLockedRestraints") != KDAllRestraintDynamicList().filter(res=>res.lock!="").length) return
	
	KinkyDungeonSendActionMessage(4, TextGet("CEO_SelfBondageReminder"), KDBaseWhite, 2)
}

// updates a value on the amount of locked bondage currently on the player
KDEventMapInventory.tick.SelfBondageCheck = (_e, item, _data) => {
	// checks if the amount of locked restraints has changed
	if (KDItemDataQuery(item, "NumLockedRestraints") == KDAllRestraintDynamicList().filter(res=>res.lock!="").length) return
	
	// compares to check whether its an increase or decrease
	if (KDItemDataQuery(item, "NumLockedRestraints") > KDAllRestraintDynamicList().filter(res=>res.lock!="").length) {
		// the curse "strengthens"
		KinkyDungeonSendActionMessage(4,TextGet("CEO_SelfBondageResistance"), KDBaseWhite, 2)
	} else {
		// the curse weakens
		KinkyDungeonSendActionMessage(4,TextGet("CEO_SelfBondageWeaken"), KDBaseWhite, 2)
	}

	// updates the data on the item
	KDItemDataSet(item, "NumLockedRestraints", KDAllRestraintDynamicList().filter(res=>res.lock!="").length)


}