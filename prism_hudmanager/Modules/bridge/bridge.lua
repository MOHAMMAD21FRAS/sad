
function DebugPrint(message)
    if CFG.Debug then
        print("[PRISM HUD DEBUG] " .. tostring(message))
    end
end
CFG.Stats = function(tipo)
    if CFG.Framework == "esx" then
        value = nil
        if tipo == "hunger" then 
            TriggerEvent("esx_status:getStatus", "hunger", function(status)
                value = tonumber(status.getPercent()/100)
            end)
        elseif tipo == "thirst" then 
            TriggerEvent("esx_status:getStatus", "thirst", function(status)
                value = tonumber(status.getPercent()/100)
            end)
        elseif tipo == "job" then 
            if CFG.FRAMEWORK_EXPORT.GetPlayerData().job ~= nil then  
                value = CFG.FRAMEWORK_EXPORT.GetPlayerData().job.label or "Error"
            else 
                value = "Loading..."
            end
        end
        return value
    elseif CFG.Framework == "qb" or CFG.Framework == "qbox" then 
        value = nil 
        if tipo == "hunger" then
            value = CFG.FRAMEWORK_EXPORT.Functions.GetPlayerData().metadata.hunger/100 or 0
            if value > 1 then value = 1 end
        elseif tipo == "thirst" then
            value = CFG.FRAMEWORK_EXPORT.Functions.GetPlayerData().metadata.thirst/100 or 0
            if value > 1 then value = 1 end
        elseif tipo == "job" then
            if CFG.FRAMEWORK_EXPORT.Functions.GetPlayerData().job ~= nil then 
                value = CFG.FRAMEWORK_EXPORT.Functions.GetPlayerData().job.label or "Error"
            else 
                value = "Loading..."
            end
        end
        return value
    end
end
CFG.GetCountMoneyPlayer = function(source)
    local moneyData = { money = 0, bank = 0, dirty = 0 }
    if CFG.Framework == "esx" then
        local xPlayer = CFG.FRAMEWORK_EXPORT.GetPlayerFromId(source)
        if xPlayer then
            moneyData.money = xPlayer.getAccount('money').money or 0
            moneyData.bank = xPlayer.getAccount('bank').money or 0
            moneyData.dirty = xPlayer.getAccount('black_money').money or 0
        end
    elseif CFG.Framework == "qb" or CFG.Framework == "qbox" then
        local Player = CFG.FRAMEWORK_EXPORT.Functions.GetPlayer(source)
        if Player and Player.PlayerData and Player.PlayerData.money then
            moneyData.money = Player.PlayerData.money.cash or 0
            moneyData.bank = Player.PlayerData.money.bank or 0
            moneyData.dirty = Player.PlayerData.money.dirty or 0
        end
    end
    return moneyData
end
CFG.AutoDetectFramework = function()
    if CFG.Framework and CFG.Framework ~= "auto" then
        DebugPrint("Framework manually configured: " .. CFG.Framework)
        if CFG.Framework == "esx" then 
            CFG.FRAMEWORK_EXPORT = exports["es_extended"]:getSharedObject()
        elseif CFG.Framework == "qb" then
            CFG.FRAMEWORK_EXPORT = exports["qb-core"]:GetCoreObject()
        elseif CFG.Framework == "qbox" then
            CFG.FRAMEWORK_EXPORT = exports["qb-core"]:GetCoreObject()
        end
        return CFG.Framework
    end
    local detectedFramework = "unknown"
    if GetResourceState('es_extended') == 'started' then
        detectedFramework = "esx"
        DebugPrint("Framework auto-detected: ESX")
    elseif GetResourceState('qbx_core') == 'started' then
        detectedFramework = "qbox"
        DebugPrint("Framework auto-detected: QBox")
    elseif GetResourceState('qb-core') == 'started' then
        detectedFramework = "qb"
        DebugPrint("Framework auto-detected: QB-Core")
    else
        DebugPrint("No supported framework detected!")
        DebugPrint("Supported frameworks: ESX, QB-Core, QBox")
        DebugPrint("You can manually specify the framework in shared/cfg.lua")
    end
    CFG.Framework = detectedFramework
    if CFG.Framework == "esx" then 
        CFG.FRAMEWORK_EXPORT = exports["es_extended"]:getSharedObject()
    elseif CFG.Framework == "qb" then
        CFG.FRAMEWORK_EXPORT = exports["qb-core"]:GetCoreObject()
    elseif CFG.Framework == "qbox" then
        CFG.FRAMEWORK_EXPORT = exports["qb-core"]:GetCoreObject()
    end
    return detectedFramework
end
CFG.CheckLocales = function()
    DebugPrint("Current locale: " .. CFG.Locale)
    DebugPrint("Available locales:")
    for locale, _ in pairs(Locales) do
        DebugPrint("  - " .. locale)
    end
    if Locales[CFG.Locale] then
        DebugPrint("Locale loaded successfully")
    else       
        CFG.Locale = "en"
        DebugPrint("Locale not found, falling back to 'en'")
    end
end
CFG.GetDeath = function()
    local playerId = PlayerId()
    local ped = PlayerPedId()
    if not DoesEntityExist(ped) then return false end
    if IsEntityDead(ped) then return true end
    if IsPedFatallyInjured(ped) then return true end
    if IsPlayerDead(playerId) then return true end
    local health = GetEntityHealth(ped)
    if type(health) == "number" and health <= 0 then return true end
    return false
end
CFG.CheckLocales()
CFG.AutoDetectFramework()
