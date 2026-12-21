local removedSupports = {
	"SupportAncestralCallPlayerThree",
	"SupportAncestralAidPlayer",
	"SupportArmourBreakPlayer",
	"SupportArmsLengthPlayer",
	"SupportInevitableCriticalsPlayerTwo",
	"SupportProjectileAccelerationPlayerThree",
	"SupportCharmBountyPlayer",
	"SupportDazePlayer",
	"SupportFerocityPlayer",
	"SupportFlamePillarPlayer",
	"SupportRapidAttacksPlayerThree",
	"SupportFrenzyOnDismemberPlayer",
	"SupportInevitableCriticalsPlayer",
	"SupportMagneticRemnantsPlayer",
	"SupportManaFlareTwoPlayer",
	"SupportRelentlessRagePlayer",
	"SupportReveberatePlayer",
	"RuthlessSupportPlayer",
	"SupportUnerringPowerPlayer",
	"SupportUntouchablePlayer",
	"SupportKnockbackWavePlayer",
}

return function(skills)
	for _, id in ipairs(removedSupports) do
		skills[id].legacy = true
	end
	return removedSupports
end
