-- ============================================
-- Vehicle System Module - Deobfuscated Version
-- ============================================

-- Event: Player entered vehicle
AddEventHandler("gameEventTriggered", function(eventName, eventData)
    if eventName == "CEventNetworkPlayerEnteredVehicle" then
        if HUD.visible == false then
            return
        end
        
        -- Show vehicle HUD
        ApriNui({
            action = "aggiorna",
            data = {
                module = "HUD_PRIMS_COMPONENTI",
                props = {
                    vehicle = {
                        attivo = true
                    }
                }
            }
        })
        
        Wait(100)
        
        -- Fix minimap if in "Only Car" mode
        if HUD.config.minimappa == "Only Car" then
            FixMap()
        end
        
        LoopVehicle()
    end
end)

-- Check if vehicle is blacklisted
function getBlackVehicle()
    for _, vehicleModel in pairs(CFG.BlacklistCarHud) do
        local currentVehicle = GetVehiclePedIsIn(PlayerPedId(), false)
        if IsVehicleModel(currentVehicle, GetHashKey(vehicleModel)) then
            return true
        end
    end
    return false
end

-- Main vehicle loop
function LoopVehicle()
    -- Play seatbelt sound if not buckled
    if HUD.cintura == false then
        if CFG.Seatbelt.Enable then
            if CFG.Seatbelt.Sound then
                start_sound({
                    volume = 1,
                    name = "chime",
                    loop = true
                })
            end
        end
    end
    
    local defaultDelay = CFG.DelayHudVehicle
    local lastSpeed = nil
    local lastFuel = nil
    local lastRPM = nil
    local lastSeatbelt = nil
    local lastLights = nil
    local lastEngine = nil
    
    while true do
        local delay = CFG.DelayHudVehicle
        
        -- Set delay to 0 if seatbelt is on for instant updates
        if HUD.cintura == true then
            delay = 0
        end
        
        Wait(delay)
        
        -- Stop loop if requested
        if stop_loop then
            return
        end
        
        local playerPed = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(playerPed, false)
        
        -- Check if should hide vehicle HUD
        if vehicle == 0 or getBlackVehicle() or CFG.GetDeath() then
            stop_sound()
            ApriNui({
                action = "aggiorna",
                data = {
                    module = "HUD_PRIMS_COMPONENTI",
                    props = {
                        vehicle = { attivo = false },
                        sound = { attivo = false }
                    }
                }
            })
            break
        end
        
        -- Seatbelt logic
        if HUD.cintura then
            if CFG.Seatbelt.Enable then
                CFG.DelayHudVehicle = 0
                -- Disable exit vehicle controls when seatbelt is on
                DisableControlAction(0, 75, true)  -- Exit vehicle
                DisableControlAction(27, 75, true) -- Exit vehicle (bike)
            end
        else
            CFG.DelayHudVehicle = defaultDelay
        end
        
        -- Calculate speed (MPH by default)
        local speed = math.ceil(GetEntitySpeed(vehicle) * 2.236936)
        
        -- Convert to KMH if configured
        if CFG.KMH then
            speed = math.floor(GetEntitySpeed(vehicle) * 3.6)
        end
        
        -- Get fuel level
        local fuel = GetFuelLevelPercent(vehicle)
        
        -- Get RPM (engine level)
        local rpm = (speed == 0) and 0 or GetEngineLevelScaled(vehicle)
        
        -- Get vehicle status
        local seatbelt = HUD.cintura
        local lights = CheckVehicleStatus(vehicle, "lights")
        local engine = CheckVehicleStatus(vehicle, "engine")
        
        -- Update UI only if values changed
        if lastSpeed ~= speed or 
           lastFuel ~= fuel or 
           lastRPM ~= rpm or 
           lastSeatbelt ~= seatbelt or 
           lastLights ~= lights or 
           lastEngine ~= engine then
            
            ApriNui({
                action = "aggiorna",
                data = {
                    module = "HUD_PRIMS_COMPONENTI",
                    props = {
                        vehicle = {
                            attivo = true,
                            velocita = speed,
                            benza = fuel,
                            giri = rpm,
                            porte = seatbelt,
                            fari = lights,
                            motore = engine
                        }
                    }
                }
            })
            
            -- Update cache
            lastSpeed = speed
            lastFuel = fuel
            lastRPM = rpm
            lastSeatbelt = seatbelt
            lastLights = lights
            lastEngine = engine
        end
    end
end

-- Get scaled engine level (RPM indicator 0-11)
function GetEngineLevelScaled(vehicle)
    if not DoesEntityExist(vehicle) or not IsEntityAVehicle(vehicle) then
        return 0
    end
    
    if not GetIsVehicleEngineRunning(vehicle) then
        return 0
    end
    
    -- Get current speed
    local currentSpeed = math.ceil(GetEntitySpeed(vehicle) * 2.2369)
    
    -- Get max speed
    local maxSpeed = GetVehicleEstimatedMaxSpeed(vehicle)
    
    if not maxSpeed or maxSpeed <= 0.0 then
        local model = GetEntityModel(vehicle)
        maxSpeed = GetVehicleModelEstimatedMaxSpeed(model)
    end
    
    local maxSpeedMPH = 99.4
    
    if maxSpeed and maxSpeed > 0.0 then
        maxSpeedMPH = maxSpeed * 2.2369
        if maxSpeedMPH < 1 then
            maxSpeedMPH = 1
        end
    end
    
    -- Calculate ratio
    local ratio = currentSpeed / maxSpeedMPH
    
    -- Clamp ratio
    if ratio < 0 then ratio = 0 end
    if ratio > 1 then ratio = 1 end
    
    -- Convert to 0-11 scale
    local level = math.floor(ratio * 11 + 0.000001)
    
    -- Clamp level
    if level < 0 then level = 0 end
    if level > 11 then level = 11 end
    
    return level
end

-- Get fuel level as percentage
function GetFuelLevelPercent(vehicle)
    if not DoesEntityExist(vehicle) or not IsEntityAVehicle(vehicle) then
        return 0
    end
    
    local fuelLevel = GetVehicleFuelLevel(vehicle)
    
    -- Clamp between 0-100
    if fuelLevel < 0 then fuelLevel = 0 end
    if fuelLevel > 100 then fuelLevel = 100 end
    
    return math.floor(fuelLevel)
end

-- Check vehicle status
function CheckVehicleStatus(vehicle, statusType)
    if not DoesEntityExist(vehicle) or not IsEntityAVehicle(vehicle) then
        return false
    end
    
    if statusType == "engine" then
        return GetIsVehicleEngineRunning(vehicle)
        
    elseif statusType == "door" then
        local doorCount = GetNumberOfVehicleDoors(vehicle)
        for i = 0, doorCount - 1, 1 do
            if GetVehicleDoorAngleRatio(vehicle, i) > 0.0 then
                return true
            end
        end
        return false
        
    elseif statusType == "lights" then
        local _, lightsOn, highBeams = GetVehicleLightsState(vehicle)
        return highBeams ~= 0
    end
    
    return false
end

-- Seatbelt system
if CFG.Seatbelt.Enable then
    -- Toggle seatbelt command
    RegisterCommand("toggleseatbelt", function()
        if IsPedInAnyVehicle(PlayerPedId(), false) then
            local vehicleClass = GetVehicleClass(GetVehiclePedIsIn(ped))
            
            -- Don't allow seatbelt in motorcycles, bikes, and boats
            if vehicleClass ~= 8 and vehicleClass ~= 13 and vehicleClass ~= 14 then
                HUD.cintura = not HUD.cintura
                
                if HUD.cintura then
                    -- Seatbelt on
                    if CFG.Seatbelt.Enable and CFG.Seatbelt.Sound then
                        start_sound({
                            volume = 1,
                            name = "buckle",
                            loop = false
                        })
                        Wait(3000)
                        stop_sound()
                    end
                else
                    -- Seatbelt off
                    if CFG.Seatbelt.Enable and CFG.Seatbelt.Sound then
                        start_sound({
                            volume = 1,
                            name = "chime",
                            loop = true
                        })
                    end
                end
            end
        end
    end)
    
    -- Export: Get seatbelt status
    exports("getSeatbelt", function()
        return HUD.cintura
    end)
    
    -- Register key mapping
    RegisterKeyMapping(
        "toggleseatbelt",
        "Toggle Seatbelt",
        "keyboard",
        CFG.Seatbelt.Key or "B"
    )
end