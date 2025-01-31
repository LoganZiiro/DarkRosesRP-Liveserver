Config = {}
Config.SpawnCamera = true
Config.CameraType =
"default"                                                                                                  -- gtaonline and default work for now
Config.CameraTransitionTimes = { 1000, 1000, 1000 }                                                        -- this only works for CameraType "multicharv3"
Config.CameraHeight = 200                                                                                  -- this only works for CameraType "multicharv3"
Config.FirstRegisterCamera = { camera = { -1004.2181, -2675.6194, 48.1519, -10.54, 0.0, 510.6371, 45.0 } } -- this is the coords for the cam the player sees upon joining the first time!
Config.WaitTimeOnStart = 1000 -- 1 second wait time on start (this is the time it waits before it loads the player forcefully if it cant load the player)
