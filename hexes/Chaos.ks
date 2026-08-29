//----------------------------------------
// Chaos
// Desc: A hex designed to occasianally leave a trail of
// tile effects behind
//----------------------------------------

// constants
const TILEEFFECT_WHITELIST = ["Ice", "Acid", "Water", "Cracked", "Rubble", "RubbleNoMend", "Slime", "Glue", "Latex", "LiquidMetal", "LatexThin", "LatexBlue", "LatexThinBlue", "Ropes", "Gunpowder", "Fabric", "DistractionMote", "FabricGreen", "Vines", "Belts", "Chains", "SlimeBurning", "Smoke", "Bubble", "Soap", "Inferno", "Ember", "Sparks", "Chill", "MotionLamp", "Radiance", "TeleportPlateMana", "ManaEmpty", "Ignition", "Steam", "StarryTrail"]//, "SpikeTrap", "SpikeTrap", "SpikeTrapSeen"] // currently disabled due to duration getting reset on trigger
const MAXIMUM_DURATION = 75
const MINIMUM_DURATION = 10

/////////////////////////
// Translation Section //
/////////////////////////
KDHexVariantList.Common.push("Chaos")
addTextKey("curseInfoChaos", "Curse of Chaos: Creates random tile effects behind you")

addTextKey("CEO_ChaosProc", "Your curse left behind a random effect at your previous location...")

////////////////////////////
// Hex Definition Section //
////////////////////////////
KDEventHexModular.Chaos = {
	level: 3,
	weight: (_item, allHex, _data) => {
		return (!allHex?.includes("Chaos") ? 8 : 0)
	},
	events: (_data) => [
		{trigger: "CurseTransform", type: "transform", chance: 0.05, inheritLinked: true, kind: "transform", original: "Chaos"},
		{trigger: "playerMove", type: "Chaos", chance: 0.15},
		{trigger: "drawSGTooltip", type: "curseInfo", msg: "Chaos", color: KDBaseRed, inheritLinked: true, original: "Chaos"},
		{trigger: "drawBuffIcons", type: "curseInfo", msg: "Chaos", color: KDBaseRed, inheritLinked: true, original: "Chaos"},
		{trigger: "postApply", inheritLinked: true, type: "cursePrefix"}
	]
}

//////////////////////////////
// Event Definition Section //
//////////////////////////////
KDEventMapInventory.playerMove.Chaos = (e, data) => {
	console.log("reached")
	// testing if the restraint is not cursed anymore
	if(!KDGetCurse(data)) return

	// ensures it doesn't trigger on every move
	if (KDRandom()>e.chance) return

	// picks a random effect from the list (some options are on there several times to weight them)
	let effect = KDEffectTiles[TILEEFFECT_WHITELIST[Math.floor(KDRandom() * TILEEFFECT_WHITELIST.length)]]

	// set a minimum and maximum duration to make things more fun, chaotic yet balanced
	effect.duration = Math.min(MAXIMUM_DURATION, Math.max(MINIMUM_DURATION, effect.duration))

	// creates the tile effect in the previous position
	KDCreateEffectTile(KinkyDungeonPlayerEntity.lastx, KinkyDungeonPlayerEntity.lasty, effect)

	// inform the player
	KinkyDungeonSendActionMessage(4, TextGet("CEO_ChaosProc"), KDBaseWhite)
}
