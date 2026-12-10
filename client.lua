local QBCore = exports['qb-core']:GetCoreObject()
local peds = {}

local function openMenu(locationIndex)
    local menu = { { header = Config.Locations[locationIndex].label, isMenuHeader = true } }
    for i, vehicle in ipairs(Config.Vehicles) do
        menu[#menu + 1] = {
            header = vehicle.label,
            txt = ('$%s + $%s deposit'):format(vehicle.price, vehicle.deposit),
            params = {
                event = 'qb-rentals:client:rent',
                args = { location = locationIndex, vehicle = i },
            },
        }
    end
    menu[#menu + 1] = { header = 'Close', params = { event = 'qb-menu:client:closeMenu' } }
    exports['qb-menu']:openMenu(menu)
end

RegisterNetEvent('qb-rentals:client:open', function(data)
    openMenu(data.location)
end)

RegisterNetEvent('qb-rentals:client:rent', function(data)
    local location = Config.Locations[data.location]
    local vehicle = Config.Vehicles[data.vehicle]

    if not QBCore.Functions.SpawnClear(location.spawn.xyz, 3.0) then
        QBCore.Functions.Notify('Something is blocking the spawn', 'error')
        return
    end

    QBCore.Functions.TriggerCallback('qb-rentals:server:rent', function(plate)
        if not plate then return end
        QBCore.Functions.TriggerCallback('QBCore:Server:SpawnVehicle', function(netId)
            local veh = NetToVeh(netId)
            SetVehicleNumberPlateText(veh, plate)
            SetEntityHeading(veh, location.spawn.w)
            SetVehicleEngineOn(veh, true, true, false)
            exports[Config.Fuel]:SetFuel(veh, 100.0)
            TriggerEvent('vehiclekeys:client:SetOwner', plate)
            TriggerServerEvent('qb-rentals:server:setNet', netId)
        end, vehicle.model, location.spawn, true)
    end, data.vehicle)
end)

RegisterNetEvent('qb-rentals:client:return', function(data)
    QBCore.Functions.TriggerCallback('qb-rentals:server:getRental', function(rental)
        if not rental or not rental.netId then
            QBCore.Functions.Notify('You have no rented vehicle', 'error')
            return
        end

        local veh = NetToVeh(rental.netId)
        local spawn = Config.Locations[data.location].spawn.xyz
        if veh == 0 or #(GetEntityCoords(veh) - spawn) > Config.ReturnDistance then
            QBCore.Functions.Notify('Bring the vehicle back to the lot first', 'error')
            return
        end

        TriggerServerEvent('qb-rentals:server:return', GetVehicleBodyHealth(veh))
    end)
end)

local function createPed(index, location)
    QBCore.Functions.LoadModel(location.model)
    local ped = CreatePed(0, location.model, location.ped.x, location.ped.y, location.ped.z, location.ped.w, false, false)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    TaskStartScenarioInPlace(ped, 'WORLD_HUMAN_CLIPBOARD', 0, true)
    SetModelAsNoLongerNeeded(location.model)

    exports['qb-target']:AddTargetEntity(ped, {
        options = {
            { type = 'client', event = 'qb-rentals:client:open', icon = 'fas fa-car', label = 'Rent a vehicle', location = index },
            { type = 'client', event = 'qb-rentals:client:return', icon = 'fas fa-key', label = 'Return vehicle', location = index },
        },
        distance = 2.5,
    })

    if location.blip then
        local blip = AddBlipForCoord(location.ped.x, location.ped.y, location.ped.z)
        SetBlipSprite(blip, 56)
        SetBlipColour(blip, 3)
        SetBlipScale(blip, 0.7)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName(location.label)
        EndTextCommandSetBlipName(blip)
    end

    peds[#peds + 1] = ped
end

CreateThread(function()
    for i, location in ipairs(Config.Locations) do
        createPed(i, location)
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for _, ped in ipairs(peds) do
        DeleteEntity(ped)
    end
end)
