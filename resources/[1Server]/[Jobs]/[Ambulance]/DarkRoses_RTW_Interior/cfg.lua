cfg = {
    framework = 'esx', -- qb/esx
    locale = 'de',
    locales = {
        ['en'] = {
            ['alreadyfull'] = 'There\'s already a patient in this ambulance.',
            ['getoutinjured'] = 'Get the injured out of the ambulance',
            ['getout'] = 'Get out of the ambulance',
            ['holdorrelease'] = 'Hold or release the stretcher',
            ['deletestretcher'] = 'Delete the held stretcher',
            ['putonstretcher'] = 'Put the nearest person on the stretcher being held',
            ['toofast'] = 'The ambulance is too fast to get off.',
            ['noonenearby'] = 'There\'s no one nearby.',
            ['accessError'] = 'You don\'t have the required job to use it.',
        },
        ['de'] = {
            ['alreadyfull'] = 'In diesem Krankenwagen befindet sich bereits ein Patient.',
            ['getoutinjured'] = 'Bringe den Verletzten aus dem Krankenwagen heraus.',
            ['getout'] = 'Steige aus dem Krankenwagen aus.',
            ['holdorrelease'] = 'Trage oder lege die Trage ab.',
            ['deletestretcher'] = 'Lösche die gehaltene Trage.',
            ['putonstretcher'] = 'Lege die nächste Person auf die gehaltene Trage.',
            ['toofast'] = 'Der Krankenwagen fährt zu schnell, um auszusteigen.',
            ['noonenearby'] = 'Es befindet sich niemand in der Nähe.',
            ['accessError'] = 'Du hast nicht den erforderlichen Beruf, um das zu benutzen.',
        },
    },
    ambulanceModels = {
        [`ambulance`] = true,
    },
    dummyAmbulanceModelForSiren = `ambulance`,
    deadAnims = {
        [1] = { dict = 'dead', anim = 'dead_a' },
        [2] = { dict = 'dead', anim = 'dead_b' },
        [3] = { dict = 'dead', anim = 'dead_c' },
        [4] = { dict = 'dead', anim = 'dead_d' },
        [5] = { dict = 'dead', anim = 'dead_e' },
        [6] = { dict = 'dead', anim = 'dead_f' },
        [7] = { dict = 'dead', anim = 'dead_g' },
        [8] = { dict = 'dead', anim = 'dead_h' },
        [9] = { dict = 'mini@cpr@char_b@cpr_def', anim = 'cpr_pumpchest_idle' },
        [10] = { dict = 'anim@gangops@morgue@table@', anim = 'body_search' },
        [11] = { dict = 'combat@damage@writhe', anim = 'writhe_loop' },
    },
    backupExternalCoords = vector4(317.42, -624.08, 29.29, 276.17),
    mapEntranceCoords = vector4(180.63, -1443.3, -91.23, 157.92),
    mapStretcherCoords = vector4(179.63, -1446.48, -91.13, 157.92),
    disablePopulationInAmbulanceBuckets = true,
    putToStretcherKey = 'J',         -- players can change this in their settings | Default : J
    putToStretcherKeyDescription = 'Wird verwendet, um die nächstgelegene Person auf die gehaltene Trage zu legen',
    enterAmbulanceKey = 'F',         -- players can change this in their settings | Default : F
    enterAmbulanceKeyDescription = 'Wird verwendet, um in den Krankenwagen einzusteigen',
    stretcherHoldOrReleaseKey = 'G', -- players can change this in their settings | Default : G
    stretcherHoldOrReleaseKeyDescription = 'Wird verwendet, um die Trage zu halten oder loszulassen',
    stretcherRaycastDist = 2.5,
    getInjuredOutOfAmbulanceKey = 'K', -- players can change this in their settings | Default : K
    getInjuredOutOfAmbulanceKeyDescription = 'Wird verwendet, um den Verletzten aus dem Krankenwagen zu holen',
    deleteStretcherKey = 'DELETE',     -- players can change this in their settings | Default : DELETE
    deleteStretcherKeyDescription = 'Wird verwendet, um die gehaltene Trage zu löschen',
    stretcherItem = 'stretcher',
    removeStretcherItemOnUse = true,
    addStretcherItemOnDelete = true,
    requiredJobsToUseItem = { 'ambulance', 'police' }, -- set false for everyone to use
    hideMinimapWhenGetOutAmbulance = true,
    debug = false,
}
