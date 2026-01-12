-- ============================================
-- Sound Module - Deobfuscated Version
-- ============================================

-- Start playing a sound
function start_sound(data)
    ApriNui({
        action = "aggiorna",
        data = {
            module = "HUD_PRIMS_COMPONENTI",
            props = {
                sound = {
                    attivo = true,
                    volume = data.volume or 1,
                    sound_name = data.name,
                    isLoop = data.loop or false
                }
            }
        }
    })
end

-- Stop playing sound
function stop_sound()
    ApriNui({
        action = "aggiorna",
        data = {
            module = "HUD_PRIMS_COMPONENTI",
            props = {
                sound = {
                    attivo = false,
                    sound_name = "no"
                }
            }
        }
    })
end