//----------------------------------------
// Clutter
// Desc: A hex designed to bind the player randomly upon walking
// over loose restraint tiles. Doubly so if sprinting
//----------------------------------------

// constants
const BINDABLE_TILES = ["Slime", "Glue", "Ropes", "Fabric", "Vines", "Belts", "Chains", ]

/////////////////////////
// Translation Section //
/////////////////////////
KDHexVariantList.Common.push("Clutter")
addTextKey("curseInfoClutter", "Curse of Clutter: Periodically falls into loose bondage on the floor")

////////////////////////////
// Hex Definition Section //
////////////////////////////
KDEventHexModular.Clutter = {
	level: 3,
	weight: (_item, allHex, _data) => {
		return (!allHex?.includes("Clutter") ? 8 : 0)
	},
	events: (_data) => [
		{trigger: "CurseTransform", type: "transform", chance: 0.05, inheritLinked: true, kind: "transform", original: "Clutter"},
		{trigger: "playerMove", type: "Clutter", chance: 0.2},
		{trigger: "drawSGTooltip", type: "curseInfo", msg: "Clutter", color: KDBaseRed, inheritLinked: true, original: "Clutter"},
		{trigger: "drawBuffIcons", type: "curseInfo", msg: "Clutter", color: KDBaseRed, inheritLinked: true, original: "Clutter"},
		{trigger: "postApply", inheritLinked: true, type: "cursePrefix"}
	]
}

//////////////////////////////
// Event Definition Section //
//////////////////////////////
KDEventMapInventory.playerMove.Clutter = (e, data) => {
	// testing if the restraint is not cursed anymore
	if(!KDGetCurse(data)) return

	// ensure the event only happens periodically
	if (KDRandom()>e.chance) return

	//Checks the tile the player is now standing on for effect tiles
	let px = KinkyDungeonPlayerEntity.x
	let py = KinkyDungeonPlayerEntity.y
	if(KDHasEffectTile(px, py)) {
		let tiles = KDGetEffectTiles(px, py)
		if (!tiles) return

		// narrows the js tile effects object into an array of each tile effect object
		tiles = Object.values(tiles)

		// filters the array with all the bindable effects we care about
		tiles = tiles.filter(tile => BINDABLE_TILES.includes(tile.name))
		if(!tiles) return

		// loops through that array, getting an array of tags
		let tagList = []
		tiles.forEach(tile => {

			// depending on the tile effect name, we add "enemyTags" to pick from later
			// enemyTags are essentially groups of restraints we can choose from, with some nice helper functions
			switch(tile.name) {
			case "Slime":
				//tagList.push("slimeRestraintsRandomLight")// slime bondage random on hands, feet, legs, ankles
				//tagList.push("slimeRestraintsRandom")		// slime bondage on hands, feet, legs, ankles, arms, head
				tagList.push("slimeRestraints")				// slime bondage progressive
				break
			case "Glue":
				tagList.push("glueRestraints")				// glue bondage progressive
				break
			case "Ropes":
				tagList.push("ropeRestraints")				// rope bondage progressive
				//tagList.push("ropeRestraintsNonbind")		// rope bondage crotch, harness, chest
				//tagList.push("ropeRestraintsWrist")		// rope bondage wrist
				//tagList.push("ropeRestraintsHogtie")		// unknown, likely just hogtie
				//tagList.push("ropeRestraints2")			// rope bondage crotch, harness
				break
			case "Fabric":
				tagList.push("stuffedGag")					// stuffing
				tagList.push("clothRestraints")				// cloth bondage gags and blindfold
				tagList.push("scarfRestraints")				// scarf bondage all over
				break
			case "Vines":
				tagList.push("vineRestraints")				// vine bondage wrist, harness, legs, ankles
				break
			case "Belts":
				tagList.push("beltRestraints")				// belt bondage arm, legs, ankles
				break
			case "Chains":
				tagList.push("chainRestraints")				// chain bondage arm, legs, ankles, crotch
				break
			}
		})

		// converts the array into the object format we need
		let tagObject = {"tags": tagList}

		// ensures there is a restraint eligible, otherwise crashes
		if(!KDGetRestraintsEligible(tagObject, 10).length) return

		// picks a random restraint from the list
		if(KinkyDungeonAddRestraint(GetByWeight(KDGetRestraintsEligible(tagObject, 10)).restraint)) console.log("success")
	}
}