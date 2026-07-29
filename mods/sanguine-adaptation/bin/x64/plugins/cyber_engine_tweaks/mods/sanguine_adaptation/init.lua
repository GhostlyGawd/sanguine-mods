local Config = require("config")
local Logging = require("logging")
local UI = require("ui")

local config
local configError
local system
local overlayOpen = false
local refreshElapsed = 0
local state = {
  available = false,
  schemaCompatible = false,
  schemaVersion = 0,
  totalKills = 0,
  firearmKills = 0,
  meleeKills = 0,
  quickhackKills = 0,
  healthBonus = 0,
  killsUntilNext = 0,
  lastDecision = "unavailable",
}

local function getSystem()
  local container = Game.GetScriptableSystemsContainer()
  if not container then
    return nil
  end
  return container:Get("SanguineAdaptation.SanguineAdaptationSystem")
end

local function syncConfiguration()
  if not system then
    return
  end

  system:Configure(
    config.enabled,
    config.notifications,
    config.killsPerMilestone,
    config.healthPerMilestone,
    config.maximumBonus
  )
  Logging.info(config, "configuration synchronized")
end

local function refreshState()
  system = getSystem()
  state.available = system ~= nil
  if not system then
    return
  end

  state.schemaCompatible = system:IsSchemaCompatible()
  state.schemaVersion = system:GetSchemaVersion()
  state.totalKills = system:GetTotalKills()
  state.firearmKills = system:GetFirearmKills()
  state.meleeKills = system:GetMeleeKills()
  state.quickhackKills = system:GetQuickhackKills()
  state.healthBonus = system:GetHealthBonus()
  state.killsUntilNext = system:GetKillsUntilNextMilestone()
  state.lastDecision = tostring(system:GetLastDecision())
end

local function persistAndSync()
  local saved, saveError = Config.save(config)
  if not saved then
    Logging.error("could not save settings: " .. tostring(saveError))
  end
  syncConfiguration()
  refreshState()
end

local callbacks = {
  changed = persistAndSync,
  applyPreset = function(name)
    if Config.applyPreset(config, name) then
      persistAndSync()
    end
  end,
  reset = function()
    if system then
      system:ResetProgress()
      refreshState()
      Logging.info(config, "progress reset")
    end
  end,
}

registerForEvent("onInit", function()
  config, configError = Config.load()
  if configError then
    Logging.error(configError)
  end
  refreshState()
  syncConfiguration()
end)

registerForEvent("onUpdate", function(delta)
  refreshElapsed = refreshElapsed + delta
  if refreshElapsed < 1.0 then
    return
  end
  refreshElapsed = 0
  refreshState()
end)

registerForEvent("onOverlayOpen", function()
  overlayOpen = true
end)

registerForEvent("onOverlayClose", function()
  overlayOpen = false
end)

registerForEvent("onDraw", function()
  if overlayOpen and config then
    UI.draw(config, state, callbacks)
  end
end)

