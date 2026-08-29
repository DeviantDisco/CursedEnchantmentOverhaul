//----------------------------------------
// EvolvingLocks
// Desc: A hex designed to slowly upgrade the player's lockable
// restraints over time, 2% tick rate
//----------------------------------------

const UPGRADEABLE_LOCKS = [
	"",
	"Rubber",
	"White",
	"Purple",
	"Red",
	"Red_Med",
	"Red_Hi",
	"HiSec",
	"Cyber",
	"Cyber2"
]
const LOCK_ORDER = [
	"Rubber",
	"White",
	"Purple",
	"Red",
	"HiSec",
	"Blue"
]
const CYBER_LOCK_ORDER = [
	"Cyber",
	"Cyber2",
	"Cyber3"
]

/////////////////////////
// Translation Section //
/////////////////////////
KDHexVariantList.Common.push("EvolvingLocks")
addTextKey("curseInfoEvolvingLocks", "Curse of Evolution: Periodically upgrades locks")

addTextKey("EvolvingLocksFailure1", "There are no more locks left to upgrade...")
addTextKey("EvolvingLocksSuccess1", "Your curse upgraded an unlocked restraint into a OLDLOCK!")
addTextKey("EvolvingLocksSuccess2", "Your curse upgraded a OLDLOCK lock into a NEWLOCK!")

////////////////////////////
// Hex Definition Section //
////////////////////////////
KDEventHexModular.EvolvingLocks = {
	level: 6,
	weight: (_item, allHex, _data) => {
		return (!allHex?.includes("EvolvingLocks") ? 5 : 0)
	},
	events: (_data) => [
		{trigger: "CurseTransform", type: "transform", chance: 0.05, inheritLinked: true, kind: "transform", original: "EvolvingLocks"},
		{trigger: "tick", type: "EvolvingLocks", chance: 0.02},
		{trigger: "drawSGTooltip", type: "curseInfo", msg: "EvolvingLocks", color: KDBaseRed, inheritLinked: true, original: "EvolvingLocks"},
		{trigger: "drawBuffIcons", type: "curseInfo", msg: "EvolvingLocks", color: KDBaseRed, inheritLinked: true, original: "EvolvingLocks"},
		{trigger: "postApply", inheritLinked: true, type: "cursePrefix"}
	]
}

//////////////////////////////
// Event Definition Section //
//////////////////////////////
KDEventMapInventory.tick.EvolvingLocks = (e, data) => {
	// testing if the restraint is not cursed anymore
	if(!KDGetCurse(data)) return

	// ensure the event only happens periodically
	if (KDRandom()>e.chance) return

	// gets a list of all lockable restraints on player
	let res = KDAllRestraintDynamicList().filter(item => KinkyDungeonIsLockable(KDRestraint(item)))

	// filters for non-cursed items we can upgrade the lock on
	res = res.filter(item => (UPGRADEABLE_LOCKS.includes(item.lock) && !KDGetCurse(item)))

	// if theres no restraints left to upgrade
	if(!res.length) {
		KinkyDungeonSendActionMessage(4, TextGet("EvolvingLocksFailure1"), KDBaseWhite)
		return
	}

	// picks a random restraint index from the list
	let resIndex = Math.floor(KDRandom() * res.length)

	// sets some default values to check against later
	let lockIndex = -1
	let orderToUse = LOCK_ORDER

	// deals with some specific cases and naming conventions
	// as well as establishing different ordering we can use based on cyber locks
	switch(res[resIndex].lock) {
	case "Red":				// theres 3 different basic lock sec levels
	case "Red_Med":
	case "Red_Hi":
		lockIndex = LOCK_ORDER.indexOf("Red")
		break
	case "Cyber":			// switches the lock progression to the cyber one
	case "Cyber2":
		orderToUse = CYBER_LOCK_ORDER
		break
	}

	// if the lockIndex still isnt set, just find it's own index in the progression list
	if (lockIndex == -1) {
		lockIndex = orderToUse.indexOf(res[resIndex].lock)
	}

	// one final check to ensure we arent out of bounds
	if(orderToUse[lockIndex+1]){
		let oldLock = TextGet("Kinky"+res[resIndex].lock+"Lock")
		let newLock = TextGet("Kinky"+orderToUse[lockIndex+1]+"Lock")
		if(res[resIndex].lock=="") KinkyDungeonSendActionMessage(4, "Your curse upgraded an unlocked restraint into a "+newLock+"!", KDBaseWhite)
		else KinkyDungeonSendActionMessage(4, "Your curse upgraded a "+oldLock+" lock into a "+newLock+"!", KDBaseWhite)
		res[resIndex].lock = orderToUse[lockIndex+1]
	}

}