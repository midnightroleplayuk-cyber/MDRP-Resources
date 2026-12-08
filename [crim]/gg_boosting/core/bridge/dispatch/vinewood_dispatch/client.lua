 gg.dispatch = gg.dispatch or {}

---@param data table

gg.dispatch.alert = function(data)
     if type(data) ~= "table" then return end

    local coords = data.coords or GetEntityCoords(PlayerPedId()) 
  
            exports['vinewood-dispatch']:StoreRobbery({
                title = ('Shop robbery - %s'):format(store.label),
                desription = data.message,
                coords = coords,
            })
        return
    end