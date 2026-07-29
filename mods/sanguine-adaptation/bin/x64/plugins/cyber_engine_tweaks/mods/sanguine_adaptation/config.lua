local Config = {}

Config.presets = {
  Hardcore = {
    killsPerMilestone = 50,
    healthPerMilestone = 1,
    maximumBonus = 10,
  },
  Balanced = {
    killsPerMilestone = 25,
    healthPerMilestone = 1,
    maximumBonus = 20,
  },
  Accelerated = {
    killsPerMilestone = 10,
    healthPerMilestone = 2,
    maximumBonus = 40,
  },
}

Config.bounds = {
  killsPerMilestone = { minimum = 5, maximum = 200 },
  healthPerMilestone = { minimum = 1, maximum = 10 },
  maximumBonus = { minimum = 0, maximum = 100 },
}

local SETTINGS_PATH = "settings.json"

local function copyTable(value)
  local result = {}
  for key, entry in pairs(value) do
    if type(entry) == "table" then
      result[key] = copyTable(entry)
    else
      result[key] = entry
    end
  end
  return result
end

local function clamp(value, minimum, maximum)
  local number = math.floor(tonumber(value) or minimum)
  return math.max(minimum, math.min(maximum, number))
end

function Config.defaults()
  local balanced = Config.presets.Balanced
  return {
    schemaVersion = 1,
    enabled = true,
    notifications = true,
    debug = false,
    preset = "Balanced",
    killsPerMilestone = balanced.killsPerMilestone,
    healthPerMilestone = balanced.healthPerMilestone,
    maximumBonus = balanced.maximumBonus,
  }
end

function Config.sanitize(candidate)
  local defaults = Config.defaults()
  if type(candidate) ~= "table" or candidate.schemaVersion ~= 1 then
    return defaults, false
  end

  local sanitized = copyTable(defaults)
  sanitized.enabled = candidate.enabled == true
  sanitized.notifications = candidate.notifications ~= false
  sanitized.debug = candidate.debug == true
  sanitized.preset = type(candidate.preset) == "string" and candidate.preset or "Custom"
  sanitized.killsPerMilestone = clamp(
    candidate.killsPerMilestone,
    Config.bounds.killsPerMilestone.minimum,
    Config.bounds.killsPerMilestone.maximum
  )
  sanitized.healthPerMilestone = clamp(
    candidate.healthPerMilestone,
    Config.bounds.healthPerMilestone.minimum,
    Config.bounds.healthPerMilestone.maximum
  )
  sanitized.maximumBonus = clamp(
    candidate.maximumBonus,
    Config.bounds.maximumBonus.minimum,
    Config.bounds.maximumBonus.maximum
  )
  return sanitized, true
end

function Config.load()
  local file = io.open(SETTINGS_PATH, "r")
  if not file then
    return Config.defaults(), nil
  end

  local raw = file:read("*a")
  file:close()
  local ok, decoded = pcall(json.decode, raw)
  if not ok then
    return Config.defaults(), "settings.json is malformed; defaults are active"
  end

  local sanitized, compatible = Config.sanitize(decoded)
  if not compatible then
    return sanitized, "settings schema is unsupported; defaults are active"
  end
  return sanitized, nil
end

function Config.save(config)
  local sanitized = Config.sanitize(config)
  local file, openError = io.open(SETTINGS_PATH, "w")
  if not file then
    return false, openError
  end

  local ok, encoded = pcall(json.encode, sanitized)
  if not ok then
    file:close()
    return false, encoded
  end

  file:write(encoded)
  file:close()
  return true, nil
end

function Config.applyPreset(config, presetName)
  local preset = Config.presets[presetName]
  if not preset then
    return false
  end

  config.preset = presetName
  config.killsPerMilestone = preset.killsPerMilestone
  config.healthPerMilestone = preset.healthPerMilestone
  config.maximumBonus = preset.maximumBonus
  return true
end

return Config

