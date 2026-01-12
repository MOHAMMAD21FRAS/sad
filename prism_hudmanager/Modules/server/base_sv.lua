-- ============================================
-- Server-Side Module - Deobfuscated Version
-- ============================================

-- Event: Get server info
RegisterNetEvent("prims:getInfoServer")
AddEventHandler("prims:getInfoServer", function()
    local src = source
    
    -- Send server info to client
    TriggerClientEvent("prims:SendInfoServer", src, {
        players = GetNumPlayerIndices(),                    -- Online players count
        currentDate = os.date("%m/%d/%Y"),                  -- Current date (MM/DD/YYYY)
        currentTime = os.date("%H:%M"),                     -- Current time (HH:MM)
        table_soldi = CFG.GetCountMoneyPlayer(src)          -- Player money data
    })
end)

-- Resource start check
AddEventHandler("onResourceStart", function(resourceName)
    if GetCurrentResourceName() ~= "prism_hud" then
        print("Change script name back to prism_hud to Operate Correctly")
    end
end)