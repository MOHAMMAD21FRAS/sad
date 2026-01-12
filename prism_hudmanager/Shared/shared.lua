


CFG = {
    Framework = "auto", -- "auto", "esx", "qb", "qbox"
    Locale = "en", -- Language= en, es, fr, de, pt, ru
    Debug = false,
    PresetMoney = "$",
    DelayHudStats = 1500,
    DelayHudVehicle = 350,
    KMH = true,
    TotalSlots = 10,
    BaseConfiguration = {
        logo_info_position= { x= 0, y= 0 },  
        keybind_position= { x= 0, y= 0 }, 
        notification_position= { x= 0, y= 0 },
        streetinfo_position= { x= 0, y= 0 }, 
        statshud_postion= { x= 0, y= 0 }, 
        vehiclehud_position= { x= 0, y= 0 }, 
        minimap_position= { x=0, y=0},
        weapon_position= { x=0, y=0},
        money_position= { x=0, y=0},
        PrimaryColor= "#BEEE11",
        SecondaryColor= "#FFFFFF",
        SuccessColor= "#48FF9B",
        ErrorColor= "#F22933",
        HealthColor = "#F22933",
        ArmorColor = "#9448FF",
        HungerColor = "#48FF9B",
        ThirstColor = "#48C8FF",
        StaminaColor = "#8EFF48",
        minimap= "Show", --Show/Only Car/Hide
        hudTheme= "Main", --Main/Second
        mapForm = "Rectangular" --Rectangular/Circle
    },
    Seatbelt = {
        Enable = true,
        Key = "B",
        Sound = true
    },
    GestionElements={
        health=true,
        armor=true,
        stamina=true,
        voice=true, 
        hunger=true, 
        thirst=true, 
        job=true,
        players=true,
        position=true, 
        weapon = true,
        dirty = true,
        money = true,
        bank = true,
        id = true,
        name = true,
        logo=true, 
        date=true
    },
    BlacklistCarHud = {
        "bmx",
    },
    EnableSettings = true,
    CommandSettings = "hud",
    ToggleHud = true,
    ToggleHudCommand = "togglehud",
    RemoveMinimap_HudHide = true,
    CommandForGetConfiguration = "gethudconfig"
}
