local function read(path)
	local f = assert(io.open(path, "r"))
	local s = f:read("*a")
	f:close()
	return s
end

local function distinctMatches(path, pattern)
	local seen, list = {}, {}
	for m in read(path):gmatch(pattern) do
		if not seen[m] then
			seen[m] = true
			list[#list + 1] = m
		end
	end
	return list
end

describe("ja ui labels", function()
	local ja = assert(loadfile("src/Locales/ja.lua"))()

	-- Guarantees: CalcSections row labels without a ja calcs entry do not grow past the pre-0.25.0 count (27).
	it("calcs labels without ja translation <= 27", function()
		local missing = {}
		for _, label in ipairs(distinctMatches("src/Modules/CalcSections.lua", 'label = "([^"]*)"')) do
			if not ja.calcs[label] then missing[#missing + 1] = label end
		end
		assert.is_true(#missing <= 27, #missing .. " missing: " .. table.concat(missing, " | "))
	end)

	-- Guarantees: ConfigOptions vars without ja config.<var> do not grow past the pre-0.25.0 count (61).
	it("config vars without ja translation <= 61", function()
		local missing = {}
		for _, var in ipairs(distinctMatches("src/Modules/ConfigOptions.lua", 'var = "([^"]*)"')) do
			if type(ja.config[var]) ~= "string" then missing[#missing + 1] = var end
		end
		assert.is_true(#missing <= 61, #missing .. " missing: " .. table.concat(missing, " | "))
	end)
end)
