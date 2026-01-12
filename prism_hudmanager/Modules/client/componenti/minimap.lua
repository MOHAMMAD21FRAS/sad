-- ============================================
-- Minimap Module - Deobfuscated Version
-- ============================================

-- Get screen resolution
local function GetResolution()
    local defaultWidth = 1280
    local defaultHeight = 720
    
    -- Try GetActiveScreenResolution first
    if GetActiveScreenResolution ~= nil then
        local width, height = GetActiveScreenResolution()
        if width and height and width > 0 and height > 0 then
            return width, height
        end
    end
    
    -- Try GetActualScreenResolution
    if GetActualScreenResolution ~= nil then
        local width, height = GetActualScreenResolution()
        if width and height and width > 0 and height > 0 then
            return width, height
        end
    end
    
    -- Try GetScreenResolution
    if GetScreenResolution ~= nil then
        local width, height = GetScreenResolution()
        if width and height and width > 0 and height > 0 then
            return width, height
        end
    end
    
    -- Return default resolution if all else fails
    return defaultWidth, defaultHeight
end

-- Queue fix map flag
local mapFixed = false

function QueueFixMap()
    mapFixed = false
end

-- Change minimap position callback
RegisterNUICallback("CHANGE_MINIMAP_POS", function(data, cb)
    HUD.config.Sezione_3.posizione_sinistra_2.x = data.x
    HUD.config.Sezione_3.posizione_sinistra_2.y = data.y
    
    if cb then
        cb("ok")
    end
end)

-- Change minimap mode callback
RegisterNUICallback("CHANGE_MINIMAP_MODE", function(data, cb)
    HUD.config.minimappa = data.mode
    mapFixed = false
    
    if cb then
        cb("ok")
    end
end)

-- Change minimap form callback
RegisterNUICallback("CHANGE_MINIMAP_FORM", function(data, cb)
    HUD.config.mapForm = data.mode
    mapFixed = false
    
    if cb then
        cb("ok")
    end
end)

-- Load texture dictionary
local function LoadTextureDictionary(textureDict)
    if not HasStreamedTextureDictLoaded(textureDict) then
        RequestStreamedTextureDict(textureDict, false)
        local startTime = GetGameTimer()
        
        while not HasStreamedTextureDictLoaded(textureDict) do
            Wait(50)
            
            -- Timeout after 5 seconds
            if GetGameTimer() - startTime > 5000 then
                break
            end
        end
    end
end

-- Main minimap thread
CreateThread(function()
    while true do
        local timer = 1000
        
        if stop_loop == true then
            timer = 5
        end
        
        local minimapMode = HUD.config.minimappa
        
        -- Show minimap always
        if minimapMode == "Show" then
            DisplayRadar(true)
            
            if not mapFixed then
                FixMap()
                mapFixed = true
            end
            
            local screenWidth, screenHeight = GetResolution()
            
            -- Calculate offsets
            local offsetX = (screenWidth * 5) / 1920
            local offsetY = (screenHeight * 50) / 1080
            
            local minimapPos = HUD.config.Sezione_3.posizione_sinistra_2
            local isCircle = HUD.config.mapForm == "Circle"
            
            -- Default dimensions (square)
            local minimapWidth = 0.234375
            local minimapHeight = 0.2777777777777778
            local widthCSS = (minimapWidth * 110) .. "vh"
            local heightCSS = "auto"
            
            -- Circle dimensions
            if isCircle then
                minimapWidth = 0.18229166666666666
                minimapHeight = 0.23148148148148148
                offsetX = (screenWidth * -20) / 1920
                offsetY = (screenHeight * -25) / 1080
                widthCSS = (minimapWidth * 135) .. "vh"
                heightCSS = (minimapHeight * 100) .. "vh"
            end
            
            -- Calculate position
            local posX = tonumber(minimapPos.x + offsetX) / screenWidth
            local posY = tonumber(minimapPos.y + offsetY) / screenHeight
            
            -- Clamp dimensions
            minimapWidth = math.max(0.001, math.min(1.0, minimapWidth))
            minimapHeight = math.max(0.001, math.min(1.0, minimapHeight))
            
            -- Clamp position
            posX = math.max(-1.0, math.min(1.0, posX))
            posY = math.max(-1.0, math.min(1.0, posY))
            
            -- Apply texture based on form
            if isCircle then
                LoadTextureDictionary("circlemap")
                AddReplaceTexture("platform:/textures/graphics", "radarmasksm", "circlemap", "radarmasksm")
                SetMinimapClipType(1)
            else
                LoadTextureDictionary("squaremap")
                AddReplaceTexture("platform:/textures/graphics", "radarmasksm", "squaremap", "radarmasksm")
                SetMinimapClipType(0)
            end
            
            SetMinimapClipType(isCircle and 1 or 0)
            
            -- Update NUI with minimap size
            if stop_loop == false then
                ApriNui({
                    action = "aggiorna",
                    data = {
                        module = "HUD_PRIMS_COMPONENTI",
                        props = {
                            minimap = {
                                width = widthCSS,
                                height = heightCSS
                            }
                        }
                    }
                })
            end
            
            -- Set minimap component positions safely
            pcall(function()
                local adjX = (screenWidth / 1920) * 0
                local adjY = (screenHeight / 1080) * -0.036
                local adjW = (screenWidth / 1920) * -0.068
                local adjH = (screenHeight / 1080) * -0.068
                
                if isCircle then
                    adjX = 0
                    adjY = 0
                    adjW = 0
                    adjH = 0
                end
                
                SetMinimapComponentPosition("minimap", "L", "B", 
                    posX + adjX, posY + adjY, 
                    minimapWidth + adjW, minimapHeight + adjH)
                    
                SetMinimapComponentPosition("minimap_mask", "L", "B", 
                    posX, posY, minimapWidth, minimapHeight)
                    
                SetMinimapComponentPosition("minimap_blur", "L", "B", 
                    posX, posY, minimapWidth, minimapHeight)
                
                -- Hide north blip
                SetBlipAlpha(GetNorthRadarBlip(), 0)
                SetRadarBigmapEnabled(false, false)
            end)
            
        -- Show minimap only in car
        elseif minimapMode == "Only Car" then
            local playerPed = PlayerPedId()
            local vehicle = GetVehiclePedIsIn(playerPed, false)
            
            DisplayRadar(vehicle ~= 0)
            
            if vehicle == 0 then
                goto continue
            end
            
            if not mapFixed then
                FixMap()
                mapFixed = true
            end
            
            local screenWidth, screenHeight = GetResolution()
            
            -- Calculate offsets
            local offsetX = (screenWidth * 5) / 1920
            local offsetY = (screenHeight * 50) / 1080
            
            local minimapPos = HUD.config.Sezione_3.posizione_sinistra_2
            local isCircle = HUD.config.mapForm == "Circle"
            
            -- Default dimensions (square)
            local minimapWidth = 0.234375
            local minimapHeight = 0.2777777777777778
            local widthCSS = (minimapWidth * 110) .. "vh"
            local heightCSS = "auto"
            
            -- Circle dimensions
            if isCircle then
                minimapWidth = 0.18229166666666666
                minimapHeight = 0.23148148148148148
                offsetX = (screenWidth * -20) / 1920
                offsetY = (screenHeight * -25) / 1080
                widthCSS = (minimapWidth * 135) .. "vh"
                heightCSS = (minimapHeight * 100) .. "vh"
            end
            
            -- Calculate position
            local posX = tonumber(minimapPos.x + offsetX) / screenWidth
            local posY = tonumber(minimapPos.y + offsetY) / screenHeight
            
            -- Clamp dimensions
            minimapWidth = math.max(0.001, math.min(1.0, minimapWidth))
            minimapHeight = math.max(0.001, math.min(1.0, minimapHeight))
            
            -- Clamp position
            posX = math.max(-1.0, math.min(1.0, posX))
            posY = math.max(-1.0, math.min(1.0, posY))
            
            -- Apply texture based on form
            if isCircle then
                LoadTextureDictionary("circlemap")
                AddReplaceTexture("platform:/textures/graphics", "radarmasksm", "circlemap", "radarmasksm")
                SetMinimapClipType(1)
            else
                LoadTextureDictionary("squaremap")
                AddReplaceTexture("platform:/textures/graphics", "radarmasksm", "squaremap", "radarmasksm")
                SetMinimapClipType(0)
            end
            
            SetMinimapClipType(isCircle and 1 or 0)
            
            -- Update NUI with minimap size
            if stop_loop == false then
                ApriNui({
                    action = "aggiorna",
                    data = {
                        module = "HUD_PRIMS_COMPONENTI",
                        props = {
                            minimap = {
                                width = widthCSS,
                                height = heightCSS
                            }
                        }
                    }
                })
            end
            
            -- Set minimap component positions safely
            pcall(function()
                local adjX = (screenWidth / 1920) * 0
                local adjY = (screenHeight / 1080) * -0.036
                local adjW = (screenWidth / 1920) * -0.068
                local adjH = (screenHeight / 1080) * -0.068
                
                if isCircle then
                    adjX = 0
                    adjY = 0
                    adjW = 0
                    adjH = 0
                end
                
                SetMinimapComponentPosition("minimap", "L", "B", 
                    posX + adjX, posY + adjY, 
                    minimapWidth + adjW, minimapHeight + adjH)
                    
                SetMinimapComponentPosition("minimap_mask", "L", "B", 
                    posX, posY, minimapWidth, minimapHeight)
                    
                SetMinimapComponentPosition("minimap_blur", "L", "B", 
                    posX, posY, minimapWidth, minimapHeight)
                
                -- Hide north blip
                SetBlipAlpha(GetNorthRadarBlip(), 0)
            end)
            
        -- Hide minimap
        elseif minimapMode == "Hide" then
            DisplayRadar(false)
        else
            DisplayRadar(false)
        end
        
        ::continue::
        Wait(timer)
    end
end)

-- Fix map function
function FixMap()
    local scaleform = RequestScaleformMovie("minimap")
    
    SetRadarBigmapEnabled(true, false)
    Wait(150)
    SetRadarBigmapEnabled(false, false)
    Wait(50)
    
    -- Setup health and armor display
    if scaleform ~= 0 then
        BeginScaleformMovieMethod(scaleform, "SETUP_HEALTH_ARMOUR")
        ScaleformMovieMethodAddParamInt(3)
        EndScaleformMovieMethod()
    end
    
    -- Set minimap clip type based on form
    local isCircle = false
    if HUD and HUD.config and HUD.config.mapForm then
        isCircle = HUD.config.mapForm == "Circle"
    end
    
    SetMinimapClipType(isCircle and 1 or 0)
    
    -- Hide north radar blip
    if DoesBlipExist and GetNorthRadarBlip then
        local northBlip = GetNorthRadarBlip()
        if northBlip then
            SetBlipAlpha(northBlip, 0)
        end
    end
    
    -- Final radar setup
    SetRadarBigmapEnabled(true, false)
    Wait(50)
    SetRadarBigmapEnabled(false, false)
end