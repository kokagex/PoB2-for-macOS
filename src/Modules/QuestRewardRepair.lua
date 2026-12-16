local function rewardVar(quest)
	return "quest" .. quest.Description .. quest.Area .. quest.Info
end

local function checkboxRewards()
	local rewards = { }
	for _, quest in ipairs(data.questRewards) do
		if quest.useConfig and quest.Stat then
			table.insert(rewards, quest)
		end
	end
	return rewards
end

return function(configSet, characterLevel)
	if (configSet.placeholder.configBossFaceBroken or 0) <= 0 then
		return
	end
	local rewards = checkboxRewards()
	for _, quest in ipairs(rewards) do
		if configSet.input[rewardVar(quest)] ~= false then
			return
		end
	end
	for _, quest in ipairs(rewards) do
		configSet.input[rewardVar(quest)] = quest.AreaLevel <= characterLevel
	end
end
