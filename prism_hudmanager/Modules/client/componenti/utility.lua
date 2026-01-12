-- ============================================
-- Utilities Module - Deobfuscated Version
-- ============================================

-- Reformat configuration for HUD
function reformatConfig(config)
    -- Helper function to get position data
    local function getPosition(key)
        if config and config[key] then
            if type(config[key]) == "table" then
                return {
                    x = config[key].x or 0,
                    y = config[key].y or 0
                }
            end
        end
        return { x = 0, y = 0 }
    end
    
    -- Build reformatted configuration
    local reformattedConfig = {
        -- Section 1: Top right elements
        Sezione_1 = {
            posizione_sinistra = { x = 0, y = 0 },
            posizione_destra = getPosition("logo_info_position"),
            posizione_destra_2 = getPosition("money_position")
        },
        
        -- Section 2: Side elements
        Sezione_2 = {
            posizione_destra = getPosition("notification_position"),
            posizione_sinistra = getPosition("keybind_position")
        },
        
        -- Section 3: Main HUD elements
        Sezione_3 = {
            posizione_destra_1 = getPosition("streetinfo_position"),
            posizione_destra_2 = getPosition("statshud_postion"),
            posizione_destra_3 = getPosition("weapon_position"),
            posizione_sinistra = getPosition("vehiclehud_position"),
            posizione_sinistra_2 = getPosition("minimap_position")
        },
        
        -- Color settings
        PrimaryColor = config.PrimaryColor or "#BEEE11",
        SecondaryColor = config.SecondaryColor or "#48C8FF",
        SuccessColor = config.SuccessColor or "#48FF9B",
        ErrorColor = config.ErrorColor or "#F22933",
        HealthColor = config.HealthColor or "#FFFFFF",
        ArmorColor = config.ArmorColor or "#FFFFFF",
        HungerColor = config.HungerColor or "#FFFFFF",
        ThirstColor = config.ThirstColor or "#FFFFFF",
        StaminaColor = config.StaminaColor or "#FFFFFF",
        
        -- Display settings
        minimappa = config.minimap or "Show",
        hudTheme = config.hudTheme or "Main",
        hide = json.encode({}),
        mapForm = config.mapForm or "Rettangular"
    }
    
    return reformattedConfig
end

-- Convert weapon hash to weapon name
function convertHashToNameWeapon(weaponHash)
    local weaponNames = {
        -- Unarmed
        [-1569615261] = "WEAPON_UNARMED",
        
        -- Pistols
        [453432689] = "WEAPON_PISTOL",
        [1593441988] = "WEAPON_COMBATPISTOL",
        [-1716589765] = "WEAPON_PISTOL50",
        [-1074790547] = "WEAPON_APPISTOL",
        [-1076751824] = "WEAPON_PISTOL_MK2",
        [-853065399] = "WEAPON_HEAVYPISTOL",
        [1198879012] = "WEAPON_SNSPISTOL",
        [-2009644972] = "WEAPON_VINTAGEPISTOL",
        [-598887686] = "WEAPON_FLAREGUN",
        [137902532] = "WEAPON_MARKSMANPISTOL",
        [-771403250] = "WEAPON_REVOLVER",
        [-619010992] = "WEAPON_REVOLVER_MK2",
        [911657153] = "WEAPON_DOUBLEACTION",
        [-1349958938] = "WEAPON_SNSPISTOL_MK2",
        [1470379660] = "WEAPON_CERAMICPISTOL",
        [1723145330] = "WEAPON_NAVYREVOLVER",
        [352356428] = "WEAPON_GADGETPISTOL",
        [583344380] = "WEAPON_PERICOGUN",
        [1676834344] = "WEAPON_TECPISTOL",
        
        -- SMGs
        [324215364] = "WEAPON_MICROSMG",
        [736523883] = "WEAPON_SMG",
        [-608341376] = "WEAPON_SMG_MK2",
        [-270015777] = "WEAPON_ASSAULTSMG",
        [171789620] = "WEAPON_COMBATPDW",
        [2024373456] = "WEAPON_MACHINEPISTOL",
        [-1045183535] = "WEAPON_MINISMG",
        [-1121678507] = "WEAPON_GUSENBERG",
        [1233104065] = "WEAPON_RAYCARBINE",
        
        -- Assault Rifles
        [-1074698524] = "WEAPON_ASSAULTRIFLE",
        [-2084633992] = "WEAPON_CARBINERIFLE",
        [-1357824103] = "WEAPON_ADVANCEDRIFLE",
        [-1063057011] = "WEAPON_SPECIALCARBINE",
        [2132975508] = "WEAPON_BULLPUPRIFLE",
        [1649403952] = "WEAPON_COMPACTRIFLE",
        [961495388] = "WEAPON_ASSAULTRIFLE_MK2",
        [-321328878] = "WEAPON_CARBINERIFLE_MK2",
        [-1768145561] = "WEAPON_SPECIALCARBINE_MK2",
        [106473852] = "WEAPON_BULLPUPRIFLE_MK2",
        [-86904375] = "WEAPON_MILITARYRIFLE",
        [487013001] = "WEAPON_TACTICALRIFLE",
        [-1853920249] = "WEAPON_HEAVYRIFLE",
        
        -- Shotguns
        [487013001] = "WEAPON_PUMPSHOTGUN",
        [2017895192] = "WEAPON_PUMPSHOTGUN_MK2",
        [-1654528753] = "WEAPON_SAWNOFFSHOTGUN",
        [-494615257] = "WEAPON_ASSAULTSHOTGUN",
        [-1466123874] = "WEAPON_BULLPUPSHOTGUN",
        [984333226] = "WEAPON_MUSKET",
        [-538741184] = "WEAPON_HEAVYSHOTGUN",
        [317205821] = "WEAPON_DBSHOTGUN",
        [-1205611329] = "WEAPON_COMBATSHOTGUN",
        
        -- Machine Guns
        [1119849093] = "WEAPON_MG",
        [2144741730] = "WEAPON_COMBATMG",
        [1627465347] = "WEAPON_GUSENBERG",
        [1834241177] = "WEAPON_COMBATMG_MK2",
        
        -- Sniper Rifles
        [100416529] = "WEAPON_SNIPERRIFLE",
        [-952879014] = "WEAPON_HEAVYSNIPER",
        [205991906] = "WEAPON_MARKSMANRIFLE",
        [177293209] = "WEAPON_MARKSMANRIFLE_MK2",
        [-120412752] = "WEAPON_PRECISIONRIFLE",
        
        -- Heavy Weapons
        [-1312131151] = "WEAPON_GRENADELAUNCHER",
        [-1568386805] = "WEAPON_GRENADELAUNCHER_SMOKE",
        [101631238] = "WEAPON_RPG",
        [-1653893492] = "WEAPON_MINIGUN",
        [1198256469] = "WEAPON_FIREWORK",
        [2138347493] = "WEAPON_RAILGUN",
        [1842158495] = "WEAPON_HOMINGLAUNCHER",
        [1672152130] = "WEAPON_COMPACTLAUNCHER",
        [125959754] = "WEAPON_RAYMINIGUN",
        [-37975472] = "WEAPON_EMPLAUNCHER",
        
        -- Throwables
        [-1813897027] = "WEAPON_GRENADE",
        [741814745] = "WEAPON_STICKYBOMB",
        [-1009167128] = "WEAPON_PROXMINE",
        [615608432] = "WEAPON_BZGAS",
        [1017321937] = "WEAPON_MOLOTOV",
        [600439132] = "WEAPON_FIREEXTINGUISHER",
        [883325847] = "WEAPON_PETROLCAN",
        [-1159398588] = "WEAPON_BALL",
        [1233104065] = "WEAPON_SNOWBALL",
        [-2000187721] = "WEAPON_FLARE",
        [727643628] = "WEAPON_PIPEBOMB",
        
        -- Melee Weapons
        [-1716189206] = "WEAPON_KNIFE",
        [371392328] = "WEAPON_NIGHTSTICK",
        [-102323637] = "WEAPON_HAMMER",
        [-1786099057] = "WEAPON_BAT",
        [246012019] = "WEAPON_CROWBAR",
        [-820634585] = "WEAPON_GOLFCLUB",
        [1141786504] = "WEAPON_BOTTLE",
        [1317494643] = "WEAPON_DAGGER",
        [-581044606] = "WEAPON_HATCHET",
        [-1951375401] = "WEAPON_MACHETE",
        [843261629] = "WEAPON_FLASHLIGHT",
        [-656458692] = "WEAPON_SWITCHBLADE",
        [-1834847097] = "WEAPON_POOLCUE",
        [-2067956739] = "WEAPON_WRENCH",
        [-1024456112] = "WEAPON_BATTLEAXE",
        [2132975508] = "WEAPON_STONE_HATCHET",
        
        -- Knuckles
        [-2042894211] = "WEAPON_KNUCKLE"
    }
    
    return weaponNames[weaponHash] or "WEAPON_UNARMED"
end