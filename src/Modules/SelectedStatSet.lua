local M = { }

function M.of(env, activeSkill)
	local effect = activeSkill.activeEffect
	local selection = env.mode == "CALCS" and effect.statSetCalcs or effect.statSet
	return selection and selection.statSet
end

function M.constant(statSet, name)
	for _, stat in ipairs(statSet.constantStats or { }) do
		if stat[1] == name then
			return stat[2]
		end
	end
end

return M
