//----------------------------------------
// Exhibitionism
// Desc: A curse that requires the player to orgasm next to
// another unbound aware humanoid in order to unlock
//----------------------------------------

const DEBUG_MODE = false
const DISTANCE = 2.5
const DIVINE_RESTRAINTS = ["DivineBelt", "DivineBelt2", "DivineBra", "DivineBra2"]

/////////////////////////
// Translation Section //
/////////////////////////
KDCurseUnlockList.Common.push("Exhibitionism")
addTextKey("KinkyDungeonCurseInfoExhibitionism", "This item feeds off others watching your orgasms very closely...")
addTextKey("KinkyDungeonCurseStruggleExhibitionism", "Nearby humanoids need to watch you orgasm")
addTextKey("KinkyDungeonCurseUnlockExhibitionism", "Your exhibitionism pleases, the curse releases you")

addTextKey("CEO_ExhibitionismFailure1", "There were no enemies nearby to see you... The curse remains")
addTextKey("CEO_ExhibitionismFailure2", "The enemies nearby were not watching you... The curse remains")

//////////////////////////////
// Curse Definition Section //
//////////////////////////////
KDCurses.Exhibitionism = {
	powerMult: 3.5,
	lock: true,
	level: 6,
	activatecurse: true,
	weight: (_item) => {
		// filters out divine chastity which permanently disables orgasms
		if (KDAllRestraintDynamicList().filter(res => DIVINE_RESTRAINTS.includes(res.name)).length) return 0
		return KinkyDungeonStatsChoice.get("arousalMode") ? 7 : 0
	},
	onApply: (item, _host) => {
		// sets a flag on the item to be modified in outside events
		KDItemDataSet(item, "conditionCompleted", false)
	},
	condition: (item) => {
		return KDItemDataQuery(item, "conditionCompleted")
	},
	remove: (_item, _host, _specialMethod) => {},
	events: [
		{type: "RemoveExhibition", trigger: "orgasm", kind: "Exhibitionism"}
	]
}

///////////////////////////////
// Event Description Section //
///////////////////////////////
// grabs a list of: 1) enemies with an awareness stat and are aware, 2) an enemy that is not "Hopeless", 3) within DISTANCE tiles
// I'd like to use the helpless check but may have to copy the code to here, as it doesn't currently work here
KDEventMapInventory.orgasm.RemoveExhibition = (_e, item, _data) => {
	// double checks the flag
	if (KDItemDataQuery(item, "conditionCompleted")) return

	// creates the array of nearby entities
	let nearby = KDNearbyEntities(KinkyDungeonPlayerEntity.x, KinkyDungeonPlayerEntity.y, DISTANCE)

	// checks if there were enemies nearby
	// BUG - This returns weird values at weird times
	if (!nearby.length) {
		KinkyDungeonSendActionMessage(4, TextGet("CEO_ExhibitionismFailure1"), KDBaseWhite, 2)
		return
	}

	// checks each enemy if they were aware of the player and not hopeless
	nearby.forEach(enemy => {
		if (!KDIsHopeless(enemy) && enemy.aware) {
			KDItemDataSet(item, "conditionCompleted", true)
			return
		}
	})
 	
 	// if the enemies weren't aware
	KinkyDungeonSendActionMessage(4, TextGet("CEO_ExhibitionismFailure2"), KDBaseWhite, 2)

}