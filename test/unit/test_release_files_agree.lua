local function read(path)
  local f = assert(io.open(path, "r"))
  local s = f:read("*a")
  f:close()
  return s
end

describe("release files", function()
  local manifestVersion = read("manifest.xml"):match('<Version number="([^"]+)"')
  local plistVersions = {}
  for v in read("package/Info.plist"):gmatch("<key>CFBundle%a*Version%a*</key>%s*<string>([^<]+)</string>") do
    plistVersions[#plistVersions + 1] = v
  end
  local changelogTop = read("changelog.txt"):match("^VERSION%[([^%]]+)%]")

  it("Info.plist short and bundle versions equal the manifest version", function()
    assert.is_truthy(manifestVersion)
    assert.are.equal(2, #plistVersions)
    for _, v in ipairs(plistVersions) do
      assert.are.equal(manifestVersion, v)
    end
  end)

  it("changelog.txt top entry equals the manifest version", function()
    assert.are.equal(manifestVersion, changelogTop)
  end)
end)
