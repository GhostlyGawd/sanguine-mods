local Logging = {}

function Logging.info(config, message)
  if config and config.debug then
    print("[Sanguine Adaptation] " .. tostring(message))
  end
end

function Logging.error(message)
  print("[Sanguine Adaptation] ERROR: " .. tostring(message))
end

return Logging

