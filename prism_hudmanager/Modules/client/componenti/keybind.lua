-- ============================================
-- Keybind Module - Deobfuscated Version
-- ============================================

-- Main keybind function
function prism_keybind(data)
    -- Check if HUD is visible
    if HUD.visible == false then
        return
    end
    
    if data.attivo == true then
        -- Show keybind
        ApriNui({
            action = "aggiorna",
            data = {
                module = "HUD_PRIMS_COMPONENTI",
                props = {
                    keybind = {
                        attivo = data.attivo,
                        tasto = data.tasto,
                        titolo = data.titolo,
                        descrizione = data.descrizione
                    }
                }
            }
        })
    else
        -- Hide keybind
        ApriNui({
            action = "aggiorna",
            data = {
                module = "HUD_PRIMS_COMPONENTI",
                props = {
                    keybind = {
                        attivo = false,
                        tasto = "",
                        titolo = "",
                        descrizione = ""
                    }
                }
            }
        })
    end
end

-- Export: Show keybind
exports("prims_keybind_show", function(data)
    prism_keybind({
        attivo = true,
        tasto = data.key or "E",
        titolo = data.title or "Error",
        descrizione = data.description or "Error"
    })
end)

-- Export: Hide keybind
exports("prims_keybind_hide", function()
    prism_keybind({
        attivo = false,
        tasto = "",
        titolo = "",
        descrizione = ""
    })
end)

-- Test command
RegisterCommand("testkey", function()
    ciao = not ciao
    prism_keybind({
        attivo = ciao,
        tasto = "E",
        titolo = "Inventario",
        descrizione = "Apri per pisellare"
    })
end)