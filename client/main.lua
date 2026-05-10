local searched = {0000000}
local canSearch = true
local dumpsters = Config.dumpsters
local searchTime = 14000
local idle = 0
local dumpPos
local nearDumpster = false
local maxDistance = 2.5
local listening = false
local dumpster
local currentCoords = nil
local realDumpster


local QBCore = exports['qb-core']:GetCoreObject()

exports['qb-target']:AddTargetModel(dumpsters, { -- This defines the models, can be a string or a table
options = {
    {
        icon = "far fa-clipboard",
        label = "Search",
        action = function(entity)
            if searched[entity] == nil then
                searchDumpster(entity)
            else
                QBCore.Functions.Notify('This dumpster is empty', 'error')
            end
        end
    },
    },
    distance = 1.5
})


Citizen.CreateThread(function()
    local dist = 0
    while true do
        Wait(0)
        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)
        local playerCoords, awayFromGarbage = GetEntityCoords(PlayerPedId()), true
        if not nearDumpster then
            for i = 1, #dumpsters do
                local distance
                dumpster = GetClosestObjectOfType(pos.x, pos.y, pos.z, 1.0, dumpsters[i], false, false, false)
                if dumpster ~= 0 then
                    realDumpster = dumpster 
                end
                dumpPos = GetEntityCoords(dumpster)
                local distance = #(pos - dumpPos)
                if distance < maxDistance then
                    currentCoords = dumpPos
                end
                if distance < maxDistance then
                    awayFromGarbage = false
                    nearDumpster = true
                end
            end
        end
        if currentCoords ~= nil and #(currentCoords - playerCoords) > maxDistance then
            nearDumpster = false
            listening = false
        end
        if awayFromGarbage then
            Citizen.Wait(1000)
        end
    end
end)


function searchDumpster(entity)
    listening = true
    currentlySearching = false
    notifiedOfFailure = false
    Citizen.CreateThread(function()
        while listening do
            local dumpsterFound = false
            Citizen.Wait(10)
            for i = 1, #searched do
                if searched[i] == realDumpster then
                    dumpsterFound = true
                end
                if i == #searched and dumpsterFound and not notifiedOfFailure then
                    QBCore.Functions.Notify('There is nothing in here', 'error')
                    notifiedOfFailure = true
                    Citizen.Wait(1000)
                elseif i == #searched and not dumpsterFound and not currentlySearching then
                    currentlySearching = true
                    QBCore.Functions.Progressbar("dumpsters", "Searching Trash", 1000, false, false, {
                        disableMovement = false,
                        disableCarMovement = false,
                        disableMouse = false,
                        disableCombat = false,
                    }, {
                        animDict = "amb@prop_human_bum_bin@base",
                        anim = "base",
                        flags = 49,
                    }, {}, {}, function()
                        local model = GetEntityModel(entity)
                        TriggerServerEvent("cain-dumpster:server:giveDumpsterReward", model)
                        notifiedOfFailure = true
                        TriggerServerEvent('cain-dumpster:server:startDumpsterTimer')
                        table.insert(searched, realDumpster)
                    end, function()
                        QBCore.Functions.Notify('You cancelled the search', 'error')
                    end)
                end
            end
        end
    end)
end
