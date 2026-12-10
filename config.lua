Config = {}

Config.Fuel = 'LegacyFuel'
Config.ReturnDistance = 30.0
Config.MinHealthForRefund = 700.0
Config.PlatePrefix = 'RENT'

Config.Vehicles = {
    { model = 'faggio', label = 'Faggio', price = 150, deposit = 250 },
    { model = 'blista', label = 'Blista', price = 400, deposit = 750 },
    { model = 'asea', label = 'Asea', price = 550, deposit = 1000 },
    { model = 'bison', label = 'Bison', price = 900, deposit = 1500 },
}

Config.Locations = {
    {
        label = 'Legion Rentals',
        ped = vector4(109.9, -1088.6, 28.3, 345.0),
        spawn = vector4(111.4, -1081.2, 29.2, 340.0),
        model = 'a_m_y_business_03',
        blip = true,
    },
    {
        label = 'Airport Rentals',
        ped = vector4(-1036.2, -2733.4, 19.2, 150.0),
        spawn = vector4(-1030.4, -2730.1, 20.1, 240.0),
        model = 'a_m_y_business_02',
        blip = true,
    },
}
