local QBCore = exports['qb-core']:GetCoreObject()
local rentals = {}

local function takeMoney(Player, amount)
    if Player.PlayerData.money.cash >= amount then
        return Player.Functions.RemoveMoney('cash', amount, 'vehicle-rental')
    end
    return Player.Functions.RemoveMoney('bank', amount, 'vehicle-rental')
end

local function makePlate()
    return Config.PlatePrefix .. math.random(1000, 9999)
end

QBCore.Functions.CreateCallback('qb-rentals:server:rent', function(source, cb, index)
    local Player = QBCore.Functions.GetPlayer(source)
    local vehicle = Config.Vehicles[index]
    if not Player or not vehicle then return cb(false) end

    local citizenid = Player.PlayerData.citizenid
    if rentals[citizenid] then
        TriggerClientEvent('QBCore:Notify', source, 'You already have a rented vehicle', 'error')
        return cb(false)
    end

    local total = vehicle.price + vehicle.deposit
    if not takeMoney(Player, total) then
        TriggerClientEvent('QBCore:Notify', source, ('You need $%s'):format(total), 'error')
        return cb(false)
    end

    local plate = makePlate()
    rentals[citizenid] = { plate = plate, deposit = vehicle.deposit, label = vehicle.label }
    TriggerClientEvent('QBCore:Notify', source, ('Rented %s for $%s ($%s deposit)'):format(vehicle.label, vehicle.price, vehicle.deposit), 'success')
    cb(plate)
end)

RegisterNetEvent('qb-rentals:server:setNet', function(netId)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    local rental = rentals[Player.PlayerData.citizenid]
    if rental then rental.netId = netId end
end)

QBCore.Functions.CreateCallback('qb-rentals:server:getRental', function(source, cb)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return cb(nil) end
    cb(rentals[Player.PlayerData.citizenid])
end)

RegisterNetEvent('qb-rentals:server:return', function(health)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    local citizenid = Player.PlayerData.citizenid
    local rental = rentals[citizenid]
    if not rental or not rental.netId then return end

    local entity = NetworkGetEntityFromNetworkId(rental.netId)
    if entity ~= 0 and DoesEntityExist(entity) then
        DeleteEntity(entity)
    end
    rentals[citizenid] = nil

    if (tonumber(health) or 0) >= Config.MinHealthForRefund then
        Player.Functions.AddMoney('bank', rental.deposit, 'rental-deposit')
        TriggerClientEvent('QBCore:Notify', src, ('Deposit of $%s returned'):format(rental.deposit), 'success')
    else
        TriggerClientEvent('QBCore:Notify', src, 'The vehicle is damaged, you lost your deposit', 'error')
    end
end)

AddEventHandler('playerDropped', function()
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    local rental = rentals[Player.PlayerData.citizenid]
    if rental and rental.netId then
        local entity = NetworkGetEntityFromNetworkId(rental.netId)
        if entity ~= 0 and DoesEntityExist(entity) then
            DeleteEntity(entity)
        end
    end
    rentals[Player.PlayerData.citizenid] = nil
end)
