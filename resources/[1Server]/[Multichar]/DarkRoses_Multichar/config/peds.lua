Config.Peds = {
	{ hash = "a_c_rottweiler", name = "Rottweiler", health = 300 },
	{ hash = "a_c_cat_01", name = "Cat", health = 100 },
	{ hash = "a_c_westy", name = "Westy", health = 100 },
	{ hash = "a_c_chickenhawk", name = "Chicken Hawk", health = 100 },
	{ hash = "a_c_cow", name = "Cow", health = 100 },
	{ hash = "a_c_deer", name = "Deer", health = 100 },
	{ hash = "a_c_crow", name = "Crow", health = 100 },
	{ hash = "a_c_cormorant", name = "Cormorant", health = 100 },
	{ hash = "a_c_hen", name = "Hen", health = 100 },
	{ hash = "a_c_husky", name = "Husky", health = 100 },
	{ hash = "a_c_pig", name = "Pig", health = 100 },
	{ hash = "a_c_retriever", name = "Retriever", health = 100 },
	{ hash = "a_c_shepherd", name = "Shepheard" },
	{ hash = "none", name = "Back to normal", health = 100 },
}

Config.VehicleAnimations = {
	["a_c_rottweiler"] = {
		["in"] = {
			dict = "creatures@rottweiler@in_vehicle@std_car",
			anim = "get_in",
		},
		["out"] = {
			dict = "creatures@rottweiler@in_vehicle@std_car",
			anim = "get_out",
		},
	}
}