-- ============================================
-- Notification Module - Deobfuscated Version
-- ============================================

-- Initialize notifications table
HUD.Notifiche = {}

-- Show notification function
function prism_Notification_show(data)
    -- Generate new notification ID
    local notificationId = #HUD.Notifiche + 1
    
    -- Add notification to table
    table.insert(HUD.Notifiche, {
        id = notificationId,
        msg = data.msg,
        type = data.type or "info",
        time = data.time or 5000
    })
    
    -- Update NUI with new notification
    ApriNui({
        action = "aggiorna",
        data = {
            module = "HUD_PRIMS_COMPONENTI",
            props = {
                notification = {
                    attivo = true,
                    lista = HUD.Notifiche
                }
            }
        }
    })
    
    return notificationId
end

-- Delete specific notification by ID
function prism_Notification_delete(notificationId)
    for index, notification in pairs(HUD.Notifiche) do
        if tonumber(notification.id) == tonumber(notificationId) then
            -- Remove notification from table
            table.remove(HUD.Notifiche, index)
            
            -- Update NUI
            ApriNui({
                action = "aggiorna",
                data = {
                    module = "HUD_PRIMS_COMPONENTI",
                    props = {
                        notification = {
                            attivo = true,
                            lista = HUD.Notifiche
                        }
                    }
                }
            })
            
            break
        end
    end
end

-- Delete all notifications
function prism_Notification_delete_all()
    -- Clear notifications table
    HUD.Notifiche = {}
    
    -- Update NUI
    ApriNui({
        action = "aggiorna",
        data = {
            module = "HUD_PRIMS_COMPONENTI",
            props = {
                notification = {
                    attivo = true,
                    lista = HUD.Notifiche
                }
            }
        }
    })
end

-- NUI Callback: Remove notification from UI
RegisterNUICallback("removeNotification", function(data, cb)
    prism_Notification_delete(data.id)
    cb(true)
end)

-- Export functions for other resources
exports("prism_Notification_show", prism_Notification_show)
exports("prism_Notification_delete", prism_Notification_delete)
exports("prism_Notification_delete_all", prism_Notification_delete_all)

-- Test command
RegisterCommand("testnotify", function()
    prism_Notification_show({
        msg = "test",
        type = "success"
    })
end)