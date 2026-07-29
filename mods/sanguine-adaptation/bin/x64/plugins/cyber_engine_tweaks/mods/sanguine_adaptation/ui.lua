local UI = {
  resetArmed = false,
}

local function drawCounter(label, value)
  ImGui.Text(string.format("%s: %d", label, tonumber(value) or 0))
end

local function drawPresetButton(label, config, callbacks)
  if ImGui.Button(label) then
    callbacks.applyPreset(label)
  end
end

function UI.draw(config, state, callbacks)
  ImGui.SetNextWindowSize(460, 480, ImGuiCond.FirstUseEver)
  local open = ImGui.Begin("Sanguine Adaptation")
  if not open then
    ImGui.End()
    return
  end

  if state.available then
    drawCounter("Total eligible kills", state.totalKills)
    drawCounter("Firearm kills", state.firearmKills)
    drawCounter("Melee kills", state.meleeKills)
    drawCounter("Quickhack kills", state.quickhackKills)
    drawCounter("Current health bonus", state.healthBonus)
    drawCounter("Kills to next milestone", state.killsUntilNext)
    ImGui.Text("Schema: " .. (state.schemaCompatible and "compatible" or "unsupported"))
    ImGui.Text("Last decision: " .. tostring(state.lastDecision))
  else
    ImGui.TextWrapped("Load a save to connect the Redscript system.")
  end

  ImGui.Separator()
  local changed
  config.enabled, changed = ImGui.Checkbox("Enabled", config.enabled)
  if changed then callbacks.changed() end
  config.notifications, changed = ImGui.Checkbox("Milestone notifications", config.notifications)
  if changed then callbacks.changed() end
  config.debug, changed = ImGui.Checkbox("Debug logging", config.debug)
  if changed then callbacks.changed() end

  ImGui.Separator()
  ImGui.Text("Presets")
  drawPresetButton("Hardcore", config, callbacks)
  ImGui.SameLine()
  drawPresetButton("Balanced", config, callbacks)
  ImGui.SameLine()
  drawPresetButton("Accelerated", config, callbacks)

  ImGui.Text("Active profile: " .. tostring(config.preset))
  config.killsPerMilestone, changed = ImGui.SliderInt(
    "Kills per milestone",
    config.killsPerMilestone,
    5,
    200
  )
  if changed then config.preset = "Custom"; callbacks.changed() end

  config.healthPerMilestone, changed = ImGui.SliderInt(
    "Health per milestone",
    config.healthPerMilestone,
    1,
    10
  )
  if changed then config.preset = "Custom"; callbacks.changed() end

  config.maximumBonus, changed = ImGui.SliderInt(
    "Maximum bonus",
    config.maximumBonus,
    0,
    100
  )
  if changed then config.preset = "Custom"; callbacks.changed() end

  ImGui.Separator()
  if not UI.resetArmed then
    if ImGui.Button("Reset progress...") then
      UI.resetArmed = true
    end
  else
    ImGui.TextWrapped("This sets all Sanguine Adaptation counters to zero.")
    if ImGui.Button("Confirm reset") then
      callbacks.reset()
      UI.resetArmed = false
    end
    ImGui.SameLine()
    if ImGui.Button("Cancel") then
      UI.resetArmed = false
    end
  end

  ImGui.End()
end

return UI
