local QBCore = exports['qb-core']:GetCoreObject()

local timer = Config.WaitTime * 60 * math.random(1000, 10000)

RegisterServerEvent('cain-dumpster:server:startDumpsterTimer')
AddEventHandler('cain-dumpster:server:startDumpsterTimer', function(dumpster)
    startTimer(source, dumpster)
end)

RegisterServerEvent('cain-dumpster:server:giveDumpsterReward')
AddEventHandler('cain-dumpster:server:giveDumpsterReward', function(model)
    local Player = QBCore.Functions.GetPlayer(source) 
    local chance = math.random(1,100)
    local item
    local amount
    local dumpster
    
    for k,v in pairs(Config.OpenDumpsters) do
        if table_contains(Config.OpenDumpsters[k].models, model) then
           
            dumpster = Config.OpenDumpsters[k]
        end
    end
    if dumpster == nil then
        for k,v in pairs(Config.ClosedDumpsters) do
          
            if table_contains(Config.ClosedDumpsters[k].models, model) then
                dumpster = Config.ClosedDumpsters[k]
                break
            end
        end
    end
    if dumpster == nil then
        print("nil dumpster: This shouldn't happen")
        return
    end
    local tempnum
    if chance < (100 - Config.rareChance) then
        
        tempnum = math.random(1,#dumpster.items)
        item = dumpster.items[tempnum].name
    
        amount = math.random(dumpster.items[tempnum].amountMin, dumpster.items[tempnum].amountMax)
    else
        
        tempnum = math.random(1,#dumpster.rareitems)
        item = dumpster.items[tempnum].name
        
        amount = math.random(dumpster.rareitems[tempnum].amountMin, dumpster.rareitems[tempnum].amountMax)
        
    end
    if Player.Functions.AddItem(item, amount) then
        TriggerClientEvent("inventory:client:ItemBox", source, QBCore.Shared.Items[item], "add")
        if amount > 1 then
            local msg = ("You found " .. tostring(amount) .. "x " .. item .."!")
            TriggerClientEvent("QBCore:Notify", source, msg, "success")
        end
    else
        TriggerClientEvent("QBCore:Notify", source, "You dont have enough space", "error")
    end
end)


function startTimer(id, object)
    Citizen.CreateThread(function()
        Citizen.Wait(timer)
        TriggerClientEvent('cain-dumpster:server:startDumpsterTimer', id, object)
    end)
end

function table_contains(tbl, x)
    
    found = false
    for _, v in pairs(tbl) do
        
        if v == x then 
            found = true 
        end
    end
    return found
end