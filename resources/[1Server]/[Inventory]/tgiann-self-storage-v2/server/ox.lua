RegisterNetEvent('tgiann-self-storage:oxStash', function(name, data)
	exports.ox_inventory:RegisterStash(name, 'Stash', data.slots, data.maxweight)
end)