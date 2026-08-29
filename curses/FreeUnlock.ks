//----------------------------------------
// Freedom
// Desc: A curse designed to deceive the player into thinking they're ok to unlock it. Upon
// unlock it will bind the player into one of several predicaments...
//----------------------------------------


/////////////////////////
// Translation Section //
/////////////////////////
KDCurseUnlockList.Common.push("Freedom")
addTextKey("KinkyDungeonCurseInfoFreedom", "Devious inscriptions warn of severe dangers when removing this curse, prepare for TYPE")
addTextKey("KinkyDungeonCurseStruggleFreedom", "Struggling against the seal is useless, you'd better prepare...")
addTextKey("KinkyDungeonCurseUnlockFreedom", "The cursed seal laughs maniacally and sets up the predicament for you")
//addTextKey("KDContextMenu_StruggleCurse", "Appears in the restraint's context menu")

addTextKey("CEO_EndlessVibrations", "The curse summons large amounts of toys. You get one free key, choose wisely")
addTextKey("CEO_DollificationProtocol", "The curse binds you in heavy cyber restraints, along with the keys. Good luck!")
addTextKey("CEO_KittyPlaytime", "The curse summons a number of kittens to temporarily to play with you!")
addTextKey("CEO_CursedDuplication", "")


//////////////////////////////
// Curse Definition Section //
//////////////////////////////
KDCurses.Freedom = {
	level: 4,
	powerMult: 2.2,
	lock: true,
	activatecurse: true,
	weight: (_item) => {
		return 3
	},
	onApply: (item, _host) => {
		// building a list of events to choose from
		var eventsList = []
		if(KinkyDungeonStatsChoice.get("arousalMode")) {
			eventsList.push("Endless Vibrations")
		}
		eventsList.push("Dollification Protocol")
		eventsList.push("Kitty Playtime")

		// setting a random one
		KDItemDataSet(item, "Event", eventsList[Math.floor(KDRandom() * eventsList.length)])
	},
	condition: (_item) => {
		// we want to encourage the player to try and remove it immedietely, without reading the predicament-specific hint
		return true
	},
	remove: (item, _host, _specialMethod) => {
		// this is where the majority of code will be
		switch(KDItemDataQuery(item, "Event")) {

		// this predicament gives the player maximum vibrations
		case "Endless Vibrations":
			KinkyDungeonSendActionMessage(4, TextGet("CEO_EndlessVibrations"), KDBaseMint, 2)
			KinkyDungeonAddRestraintIfWeaker(KDRestraint({name: "TrapPlug5"}), null, true, null, true)
			KinkyDungeonAddRestraintIfWeaker(KDRestraint({name: "RearVibe1"}), null, true, null, true)
			KinkyDungeonAddRestraintIfWeaker(KDRestraint({name: "TrapVibeProto"}), null, true, null, true)
			KinkyDungeonAddRestraintIfWeaker(KDRestraint({name: "NippleWeights"}), null, true, null, true)
			KinkyDungeonAddRestraintIfWeaker(KDRestraint({name: "NippleClamps3"}), null, true, null, true)
			KinkyDungeonAddRestraintIfWeaker(KDRestraint({name: "BlacksteelBra"}), null, true, null, true)
			KinkyDungeonAddRestraintIfWeaker(KDRestraint({name: "BlacksteelBelt"}), null, true, null, true)
			KDAddConsumable("BlueKey", 1)
			break

		// this predicament gives the player full cyber restraints (minus jacket)
		case "Dollification Protocol":
			KinkyDungeonSendActionMessage(4, TextGet("CEO_DollificationProtocol"), KDBaseMint, 2)
			KinkyDungeonAddRestraintIfWeaker(KDRestraint({name: "ControlHarness"}), null, true, null, true)
			KinkyDungeonAddRestraintIfWeaker(KDRestraint({name: "CyberAnkleCuffs"}), null, true, null, true)
			KinkyDungeonAddRestraintIfWeaker(KDRestraint({name: "CyberLegCuffs"}), null, true, null, true)
			KinkyDungeonAddRestraintIfWeaker(KDRestraint({name: "CyberArmCuffs"}), null, true, null, true)
			KinkyDungeonAddRestraintIfWeaker(KDRestraint({name: "CyberBelt"}), null, true, null, true)
			KinkyDungeonAddRestraintIfWeaker(KDRestraint({name: "CyberBra"}), null, true, null, true)
			KinkyDungeonAddRestraintIfWeaker(KDRestraint({name: "TrackingCollar"}), null, true, null, true)
			KinkyDungeonAddRestraintIfWeaker(KDRestraint({name: "CyberMuzzle"}), null, true, null, true)
			KinkyDungeonAddRestraintIfWeaker(KDRestraint({name: "CyberBallGag"}), null, true, null, true)
			KinkyDungeonAddRestraintIfWeaker(KDRestraint({name: "ShockModule"}), null, true, null, true)
			KinkyDungeonAddRestraintIfWeaker(KDRestraint({name: "TrackingCollar"}), null, true, null, true)
			KDAddConsumable("KeyCard", 11)
			break
		
		// this predicament involves a lot of playful kittys
		case "Kitty Playtime":
			KinkyDungeonSendActionMessage(4, TextGet("CEO_KittyPlaytime"), KDBaseMint, 2)
			KinkyDungeonSummonEnemy(KinkyDungeonPlayerEntity.x, KinkyDungeonPlayerEntity.y, "LatexKittyCursed", 4, 7, false, 20, undefined, undefined, undefined, true, undefined, true, undefined, true)
			break

		// this predicament involves adding more cursed items to the player
		case "Cursed Duplication":
			KinkyDungeonSendActionMessage(4, TextGet("CEO_CursedDuplication"), KDBaseMint, 2)


			break

		// this predicament involves trapping the player in a one bar prison requiring a lot of turns struggling to escape
		case "Freeze Frame":

			break




		}

	},

	customInfo: (item, _curse) => {
		KinkyDungeonSendActionMessage(4, TextGet("KinkyDungeonCurseInfoFreedom")
			.replace("TYPE", KDItemDataQuery(item, "Event")), KDBaseWhite, 2)
	}
}

