-- ============================================
-- NUI Functions Module - Deobfuscated Version
-- ============================================

-- Open/Send data to NUI
function ApriNui(data)
    SendNUIMessage(data)
end

-- Close UI and remove focus
function closeUI()
    SetNuiFocus(false, false)
    SendNUIMessage({
        action = "chiudi"
    })
end

-- Register close UI command
RegisterCommand("closeUI", closeUI)

-- NUI Callback: Close UI
RegisterNUICallback("closeUI", function()
    SetNuiFocus(false, false)
end)