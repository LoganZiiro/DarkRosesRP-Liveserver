function DarkRosesOpenRadio() -- exports['DarkRoses_ExportItemUse']:DarkRosesOpenRadio()
    --print("Export geöffnet")
    exports["yaca-ui"]:openRadio(true)
    --print("Export geschlossen")
end
exports('DarkRosesOpenRadio', DarkRosesOpenRadio)



function DarkRosesOpenFahrzeugSchlussel() -- exports['DarkRoses_ExportItemUse']:DarkRosesOpenFahrzeugSchlussel()
    --print("Export geöffnet")
    exports["DarkRoses_Schlusselsystem"]:OpenInventory()
    --print("Export geschlossen")
end
exports('DarkRosesOpenFahrzeugSchlussel', DarkRosesOpenFahrzeugSchlussel)



function DarkRosesRandomRezept() -- exports['DarkRoses_ExportItemUse']:DarkRosesRandomRezept()
    --print("Export geöffnet")
    exports['DarkRoses_Crafting']:LearnRandomRecipe()
    --print("Export geschlossen")
end
exports('DarkRosesRandomRezept', DarkRosesRandomRezept)



function DarkRosesRezept_WaffenOel() -- exports['DarkRoses_ExportItemUse']:DarkRosesRezept_WaffenOel()
    --print("Export geöffnet")
    exports['DarkRoses_Crafting']:LearnRecipeWithAnimation("rezept_waffenoel")
    --print("Export geschlossen")
end
exports('DarkRosesRezept_WaffenOel', DarkRosesRezept_WaffenOel)