-- ============================================
-- HUD Script - Deobfuscated Version
-- ============================================

stop_loop = false

-- Main HUD Table
HUD = {
    visible = false,
    onlinePlayers = 0,
    config = {},
    tablet_attivo = false,
    table_soldi = {
        money = 0,
        bank = 0,
        dirty = 0
    },
    cintura = false
}

-- Local cache for stats
local statsCache = {}

-- Initialize the HUD
CreateThread(function()
    Wait(100)
    
    -- Set speed unit based on config
    if CFG.KMH then
        Locales[CFG.Locale].mph = "KMH"
    else
        Locales[CFG.Locale].mph = "MPH"
    end
    
    -- ESX Events
    RegisterNetEvent("esx:playerLoaded")
    AddEventHandler("esx:playerLoaded", function(playerData)
        HUD.visible = true
        LoadHUD()
    end)
    
    RegisterNetEvent("esx:onPlayerLogout")
    AddEventHandler("esx:onPlayerLogout", function()
        HUD.visible = false
        DisplayRadar(false)
    end)
    
    -- QBCore Events
    RegisterNetEvent("QBCore:Client:OnPlayerLoaded")
    AddEventHandler("QBCore:Client:OnPlayerLoaded", function()
        HUD.visible = true
        LoadHUD()
    end)
    
    RegisterNetEvent("QBCore:Client:OnPlayerUnload")
    AddEventHandler("QBCore:Client:OnPlayerUnload", function()
        HUD.visible = false
        DisplayRadar(false)
    end)
    
    RegisterNetEvent("QBCore:Client:OnMoneyChange")
    AddEventHandler("QBCore:Client:OnMoneyChange", function(type, amount)
        statsCache.money = 0
        statsCache.bank = 0
        statsCache.dirty = 0
    end)
end)

-- Load HUD Function
function LoadHUD()
    DebugPrint("LOAD HUD")
    HUD.visible = true
    
    -- Set minimap visibility
    if not HUD.config or not HUD.config.minimappa then
        HUD.config.minimappa = "Show"
    end
    
    DisplayRadar(true)
    
    -- Fix map positioning
    if QueueFixMap then
        QueueFixMap()
    end
    FixMap()
    
    -- Send HUD data to NUI
    ApriNui({
        action = "apri",
        data = {
            module = "HUD_PRIMS_COMPONENTI",
            props = {
                Debug = CFG.Debug,
                LOCALES = Locales[CFG.Locale],
                defaultHudConfig = reformatConfig(CFG.BaseConfiguration),
                NascondiConfig = CFG.GestionElements,
                vehicle = { attivo = false }
            }
        }
    })
    
    HUD.config.minimappa = HUD.config.minimappa or "Show"
    Wait(250)
    LoopHud()
end

-- Main HUD Loop
function LoopHud()
    -- Fix map
    if QueueFixMap then
        QueueFixMap()
    else
        FixMap()
    end
    
    while true do
        Wait(CFG.DelayHudStats)
        
        local isPauseActive = IsPauseMenuActive()
        local noFramework = CFG.Framework == nil
        
        if not HUD.visible or isPauseActive or noFramework then
            -- Hide HUD if conditions not met
            if statsCache.statsAttivo ~= false then
                ApriNui({
                    action = "aggiorna",
                    data = {
                        module = "HUD_PRIMS_COMPONENTI",
                        props = {
                            stats = { attivo = false },
                            vehicle = { attivo = false },
                            hideAll = true
                        }
                    }
                })
                statsCache.statsAttivo = false
            end
        else
            -- Request server info
            TriggerServerEvent("prims:getInfoServer")
            
            -- Get player info
            local playerPed = PlayerPedId()
            local playerId = PlayerId()
            
            -- Get weapon info
            local currentWeapon = GetSelectedPedWeapon(playerPed)
            local ammoInClip = GetAmmoInClip(playerPed, currentWeapon)
            local totalAmmo = GetPedAmmoByType(playerPed, GetPedAmmoTypeFromWeapon(playerPed, currentWeapon))
            
            -- Calculate stats
            local health = (GetEntityHealth(playerPed) - 100) / 100
            local armor = GetPedArmour(playerPed) / 100
            local stamina = (100 - GetPlayerSprintStaminaRemaining(playerId)) / 100
            local hunger = CFG.Stats("hunger")
            local thirst = CFG.Stats("thirst")
            local isTalking = NetworkIsPlayerTalking(playerId)
            local job = CFG.Stats("job")
            
            -- Server info
            local playersOnline = HUD.onlinePlayers .. "/" .. CFG.TotalSlots
            local currentTime = HUD.currentTime or ""
            local currentDate = HUD.currentDate or ""
            
            -- Location info
            local street, district = GetLocationInfo()
            local serverId = tostring(GetPlayerServerId(playerId))
            
            -- Money info
            local money = HUD.table_soldi.money
            local bank = HUD.table_soldi.bank
            local dirty = HUD.table_soldi.dirty
            
            -- Disable stamina drain if needed
            if CFG.GestionElements.stamina == false then
                RestorePlayerStamina(PlayerId(), 100.0)
            end
            
            -- Check if stats changed
            local statsChanged = (
                statsCache.vita ~= health or
                statsCache.armor ~= armor or
                statsCache.stamina ~= stamina or
                statsCache.fame ~= hunger or
                statsCache.sete ~= thirst or
                statsCache.voce ~= isTalking or
                statsCache.job ~= job or
                statsCache.players ~= playersOnline or
                statsCache.orario ~= currentTime or
                statsCache.data ~= currentDate or
                statsCache.strada ~= street or
                statsCache.quartiere ~= district or
                statsCache.money ~= money or
                statsCache.bank ~= bank or
                statsCache.dirty ~= dirty or
                statsCache.id ~= serverId or
                statsCache.statsAttivo ~= true
            )
            
            if statsChanged then
                -- Format money strings
                local moneyStr = CFG.PresetMoney .. " " .. (money or 0)
                local bankStr = CFG.PresetMoney .. " " .. (bank or 0)
                local dirtyStr = CFG.PresetMoney .. " " .. (dirty or 0)
                
                -- Update NUI
                ApriNui({
                    action = "aggiorna",
                    data = {
                        module = "HUD_PRIMS_COMPONENTI",
                        props = {
                            hideAll = false,
                            stats = {
                                attivo = true,
                                vita = health,
                                armor = armor,
                                stamina = stamina,
                                fame = hunger,
                                sete = thirst,
                                voce = isTalking,
                                job = job,
                                players = playersOnline,
                                orario = currentTime,
                                data = currentDate,
                                quartiere = district,
                                strada = street,
                                arma = convertHashToNameWeapon(currentWeapon),
                                colpi_dentro = ammoInClip or 0,
                                colpi_fuori = totalAmmo or 0,
                                money = moneyStr,
                                bank = bankStr,
                                dirty = dirtyStr,
                                id = serverId
                            }
                        }
                    }
                })
                
                -- Update cache
                statsCache = {
                    vita = health,
                    armor = armor,
                    stamina = stamina,
                    fame = hunger,
                    sete = thirst,
                    voce = isTalking,
                    job = job,
                    players = playersOnline,
                    orario = currentTime,
                    data = currentDate,
                    strada = street,
                    quartiere = district,
                    id = serverId,
                    money = money,
                    bank = bank,
                    dirty = dirty,
                    statsAttivo = true
                }
            end
        end
    end
end

-- Receive server info
RegisterNetEvent("prims:SendInfoServer")
AddEventHandler("prims:SendInfoServer", function(data)
    HUD.onlinePlayers = data.players or 0
    HUD.currentDate = data.currentDate or ""
    HUD.currentTime = data.currentTime or ""
    HUD.table_soldi = data.table_soldi or { money = 0, dirty = 0, bank = 0 }
end)

-- Tablet visibility callback
local minimapBackup = ""

RegisterNUICallback("SET_CLIENT_VISIBLE_TABLET", function(visible, cb)
    if visible == false then
        minimapBackup = HUD.config.minimappa
        HUD.config.minimappa = "Show"
        Wait(10)
        stop_loop = true
        
        ApriNui({
            action = "aggiorna",
            data = {
                module = "HUD_PRIMS_COMPONENTI",
                props = {
                    tablet_attivo = false,
                    vehicle = {
                        attivo = true,
                        velocita = 100,
                        benza = 100,
                        giri = 12,
                        porte = true,
                        fari = true,
                        motore = true
                    },
                    keybind = {
                        attivo = true,
                        tasto = "E",
                        titolo = "Test",
                        descrizione = "Test"
                    },
                    notification = {
                        attivo = true,
                        lista = {
                            { id = 0, msg = "Editor Mode", type = "info", time = 300000 }
                        }
                    }
                }
            }
        })
        
        FixMap()
        HUD.tablet_attivo = false
    else
        ApriNui({
            action = "aggiorna",
            data = {
                module = "HUD_PRIMS_COMPONENTI",
                props = {
                    tablet_attivo = true,
                    vehicle = { attivo = false }
                }
            }
        })
        
        HUD.config.minimappa = minimapBackup
        FixMap()
        prism_keybind({ attivo = false })
        prism_Notification_delete_all()
        stop_loop = false
        HUD.tablet_attivo = true
        
        local vehicle = GetVehiclePedIsIn(GetPlayerPed(-1), false)
        if vehicle ~= 0 then
            LoopVehicle()
        end
    end
end)

-- Tablet focus callback
RegisterNUICallback("SET_CLIENT_VISIBLE_TABLET_FOCUS", function(focused, cb)
    stop_loop = false
    prism_keybind({ attivo = false })
    HUD.tablet_attivo = focused or false
    SetNuiFocus(focused, focused)
    
    ApriNui({
        action = "aggiorna",
        data = {
            module = "HUD_PRIMS_COMPONENTI",
            props = {
                tablet_attivo = focused or false,
                vehicle = { attivo = false }
            }
        }
    })
end)

-- Set tablet visibility
function SET_VISIBLE_TABLET(visible)
    if not HUD or HUD.visible == false then
        return
    end
    
    SetNuiFocus(visible, visible)
    HUD.tablet_attivo = visible
    
    ApriNui({
        action = "aggiorna",
        data = {
            module = "HUD_PRIMS_COMPONENTI",
            props = {
                tablet_attivo = visible
            }
        }
    })
end

-- Configuration callback
RegisterNUICallback("CONFIGURAZIONE", function(config, cb)
    DebugPrint("Configurazione: " .. json.encode(config))
    HUD.config = config
    
    local minimapSetting = HUD.config.minimappa
    HUD.config.minimappa = "Show"
    DisplayRadar(true)
    
    if QueueFixMap then
        QueueFixMap()
    end
    FixMap()
    
    HUD.config.minimappa = minimapSetting
    
    if QueueFixMap then
        QueueFixMap()
    else
        FixMap()
    end
end)

-- Get location info
function GetLocationInfo()
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    local streetHash, crossingHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    local streetName = GetStreetNameFromHashKey(streetHash)
    local zoneName = GetNameOfZone(coords.x, coords.y, coords.z)
    local zoneLabel = GetLabelText(zoneName)
    
    return streetName, zoneLabel
end

-- Commands setup
local hudToggleBackup = ""

CreateThread(function()
    Wait(500)
    
    -- Toggle HUD command
    if CFG.ToggleHud then
        RegisterCommand(CFG.ToggleHudCommand, function()
            if HUD.visible == true then
                HUD.visible = false
                if CFG.RemoveMinimap_HudHide then
                    hudToggleBackup = HUD.config.minimappa
                    HUD.config.minimappa = "Hide"
                end
            else
                HUD.config.minimappa = hudToggleBackup
                LoadHUD()
                HUD.visible = true
            end
        end)
    end
    
    Wait(100)
    
    -- Settings command
    if CFG.EnableSettings then
        RegisterCommand(CFG.CommandSettings, function()
            HUD.tablet_attivo = not HUD.tablet_attivo
            SET_VISIBLE_TABLET(HUD.tablet_attivo)
        end)
    end
    
    -- Get configuration command
    if CFG.CommandForGetConfiguration then
        RegisterCommand(CFG.CommandForGetConfiguration, function()
            if HUD and HUD.config and HUD.visible then
                print("[PRISM_HUD] GET CONFIG")
                print("logo_info_position= { x= " .. HUD.config.Sezione_1.posizione_destra.x .. ", y= " .. HUD.config.Sezione_1.posizione_destra.y .. " }")
                print("keybind_position= { x= " .. HUD.config.Sezione_2.posizione_sinistra.x .. ", y= " .. HUD.config.Sezione_2.posizione_sinistra.y .. " }")
                print("notification_position= { x= " .. HUD.config.Sezione_2.posizione_destra.x .. ", y= " .. HUD.config.Sezione_2.posizione_destra.y .. " }")
                print("streetinfo_position= { x= " .. HUD.config.Sezione_3.posizione_destra_1.x .. ", y= " .. HUD.config.Sezione_3.posizione_destra_1.y .. " }")
                print("statshud_postion= { x= " .. HUD.config.Sezione_3.posizione_destra_2.x .. ", y= " .. HUD.config.Sezione_3.posizione_destra_2.y .. " }")
                print("vehiclehud_position= { x= " .. HUD.config.Sezione_3.posizione_sinistra.x .. ", y= " .. HUD.config.Sezione_3.posizione_sinistra.y .. " }")
                print("minimap_position= { x= " .. HUD.config.Sezione_3.posizione_sinistra_2.x .. ", y= " .. HUD.config.Sezione_3.posizione_sinistra_2.y .. " }")
                print("weapon_position= { x= " .. HUD.config.Sezione_3.posizione_destra_3.x .. ", y= " .. HUD.config.Sezione_3.posizione_destra_3.y .. " }")
                print("money_position= { x= " .. HUD.config.Sezione_1.posizione_destra_2.x .. ", y= " .. HUD.config.Sezione_1.posizione_destra_2.y .. " }")
                print("PrimaryColor= \"" .. HUD.config.PrimaryColor .. "\"")
                print("SecondaryColor= \"" .. HUD.config.SecondaryColor .. "\"")
                print("SuccessColor= \"" .. HUD.config.SuccessColor .. "\"")
                print("ErrorColor= \"" .. HUD.config.ErrorColor .. "\"")
                print("HealthColor = \"" .. HUD.config.HealthColor .. "\"")
                print("ArmorColor = \"" .. HUD.config.ArmorColor .. "\"")
                print("HungerColor = \"" .. HUD.config.HungerColor .. "\"")
                print("ThirstColor = \"" .. HUD.config.ThirstColor .. "\"")
                print("StaminaColor = \"" .. HUD.config.StaminaColor .. "\"")
                print("minimap= \"" .. HUD.config.minimappa .. "\"")
                print("hudTheme= \"" .. HUD.config.hudTheme .. "\"")
                print("mapForm = \"" .. HUD.config.mapForm .. "\"")
            end
        end)
    end
end)