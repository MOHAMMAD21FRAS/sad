-- ============================================
-- Voice System Module - Deobfuscated Version
-- ============================================

-- Initialize voice active event
AddEventHandler("prims_hud:voiceActive")

-- Voice active/inactive event
RegisterNetEvent("prims_hud:voiceActive")
AddEventHandler("prims_hud:voiceActive", function(isActive)
    if isActive then
        -- Voice is active (player is talking)
        ApriNui({
            action = "aggiorna",
            data = {
                module = "HUD_PRIMS_COMPONENTI",
                props = {
                    stats = {
                        voce = true
                    }
                }
            }
        })
    else
        -- Voice is inactive
        ApriNui({
            action = "aggiorna",
            data = {
                module = "HUD_PRIMS_COMPONENTI",
                props = {
                    stats = {
                        voce = false
                    }
                }
            }
        })
    end
end)

-- PMA Voice: Talking mode changed
RegisterNetEvent("pma-voice:setTalkingMode")
AddEventHandler("pma-voice:setTalkingMode", function(voiceMode)
    DebugPrint("Voice mode changed to " .. tostring(voiceMode) .. ".")
end)

-- PMA Voice: Radio active
RegisterNetEvent("pma-voice:radioActive")
AddEventHandler("pma-voice:radioActive", function(isRadioActive)
    DebugPrint("Radio changed to " .. tostring(voiceMode) .. ".")
end)