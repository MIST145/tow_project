Config = {}

-- If the script works as expected, leave this setting as it is. 
-- If you experience flatbed vehicles that have two beds, one that moves and one that stays fixed to the flatbed. Try setting this parameter to false. In this case the bed will only spawn after entering the vehicle.
Config.AutomaticBedSpawning = false

-- The used vehicle models on which the flatbed will spawn.
Config.FlatBedModels = {
    -- [`flatbed`] = {
    --     [0] = { pos = {0.0, -3.6, 0.22}, rot = {0.0, 0.0, 0.0} }, -- This is the position of the bed with respect to the flatbed vehicle, after spawning in (so the bed is raised).
    --     [1] = { pos = {0.0, -7.6, 0.22}, rot = {0.0, 0.0, 0.0} }, -- This is the position of the bed after translating backwards, when retracting the bed.
    --     [2] = { pos = {0.0, -7.8, -0.7}, rot = {14.0, 0.0, 0.0} }, -- This is the position of the bed after rotating downwards, which allows vehicles to drive onto the bed.
    -- },
    -- [`flatbed3`] = {
    --     [0] = { pos = {0.0, -3.6, 0.22}, rot = {0.0, 0.0, 0.0} }, -- This is the position of the bed with respect to the flatbed vehicle, after spawning in (so the bed is raised).
    --     [1] = { pos = {0.0, -7.6, 0.22}, rot = {0.0, 0.0, 0.0} }, -- This is the position of the bed after translating backwards, when retracting the bed.
    --     [2] = { pos = {0.0, -7.8, -0.7}, rot = {14.0, 0.0, 0.0} }, -- This is the position of the bed after rotating downwards, which allows vehicles to drive onto the bed.
    -- },
    [`flatbed3`] = {
        [0] = { pos = {0.0000, -4.0070, 0.4800}, rot = {-0.8000, 0.0000, 0.0000} },
        [1] = { pos = {0.0000, -7.6000, 0.4100}, rot = {0.0000, 0.0000, 0.0000} },
        [2] = { pos = {0.0000, -8.2831, -0.5800}, rot = {14.0000, 0.0000, 0.0000} },
    },
    [`flatbed2`] = {
        [0] = { pos = {0.0, -3.6, 0.40}, rot = {0.0, 0.0, 0.0} }, -- This is the position of the bed with respect to the flatbed vehicle, after spawning in (so the bed is raised).
        [1] = { pos = {0.0, -9.32, 0.45}, rot = {0.0, 0.0, 0.0} }, -- This is the position of the bed after translating backwards, when retracting the bed.
        [2] = { pos = {0.0, -10.16, -0.80}, rot = {14.50, 0.0, 0.0} }, -- This is the position of the bed after rotating downwards, which allows vehicles to drive onto the bed.
    },
    -- [`flatbedm2`] = {
    --     [0] = { pos = {0.0000, -3.6000, 0.3200}, rot = {0.0000, 0.0000, 0.0000} },
    --     [1] = { pos = {0.0000, -8.5600, 0.3200}, rot = {0.0000, 0.0000, 0.0000} },
    --     [2] = { pos = {0.0000, -8.7700, -0.5000}, rot = {10.0000, 0.0000, 0.0000} },
    -- },
    -- [`flatbed4`] = {
    --     [0] = { pos = {0.0, -5.70, 0.43}, rot = {0.0, 0.0, 0.0} }, -- This is the position of the bed with respect to the flatbed vehicle, after spawning in (so the bed is raised).
    --     [1] = { pos = {0.0, -11.010, 0.43}, rot = {0.0, 0.0, 0.0} }, -- This is the position of the bed after translating backwards, when retracting the bed.
    --     [2] = { pos = {0.0, -11.010, -0.670}, rot = {15.0, 0.0, 0.0} }, -- This is the position of the bed after rotating downwards, which allows vehicles to drive onto the bed.
    -- },
    [`scaniatow`] = {
        nativeBone   = true,
        attachBone   = 'misc_a',
        attachHeight = 0.0,
        offsetX      = 0.0,
        offsetY      = 0.0,
        rotX         = 0.0,
        rotY         = 0.0,
        rotZ         = 0.0,
        lowerStep    = 0.3,
    },
    -- [`scaniatow`] = {
    --     [0] = { pos = {0.0000, -3.5000, 0.0900}, rot = {-0.5000, 0.0000, 0.0000} },
    --     [1] = { pos = {0.0000, -8.6000, 0.0800}, rot = {0.1000, 0.0000, 0.0000} },
    --     [2] = { pos = {-0.0020, -9.5000, -0.8400}, rot = {8.7000, 0.0000, 0.0000} },
    -- },
    -- [`scaniatow`] = {
    --     [0] = { pos = {0.0, -3.5, 0.42}, rot = {-1.50, 0.0, 0.0} }, -- This is the position of the bed with respect to the flatbed vehicle, after spawning in (so the bed is raised).
    --     [1] = { pos = {0.0, -8.6, 0.42}, rot = {-1.50, 0.0, 0.0} }, -- This is the position of the bed after translating backwards, when retracting the bed.
    --     [2] = { pos = {0.0, -9.6, -0.4}, rot = {11.50, 0.0, 0.0} }, -- This is the position of the bed after rotating downwards, which allows vehicles to drive onto the bed.
    -- },
    -- [`ct660tow`] = {
    --     [0] = { pos = {0.0000, -3.9760, 0.4400}, rot = {0.0000, 0.0000, 0.0000} },
    --     [1] = { pos = {0.0000, -8.3480, 0.3700}, rot = {0.0000, 0.0000, 0.0000} },
    --     [2] = { pos = {0.0000, -8.5310, -0.5900}, rot = {12.5000, 0.0000, 0.0000} },
    -- },
    [`337flatbed`] = {
        [0] = { pos = {0.0000, -3.0800, 0.0200}, rot = {0.5000, 0.0000, 0.0000} },
        [1] = { pos = {0.0000, -9.0000, 0.0200}, rot = {0.0000, 0.0000, 0.0000} },
        [2] = { pos = {0.0000, -9.4000, -0.9600}, rot = {12.5000, 0.0000, 0.0000} },
    },
    [`gtow`] = {
        nativeBone   = true,
        attachBone   = 'misc_a',
        attachHeight = 0.0,
        offsetX      = 0.0,
        offsetY      = 0.0,
        rotX         = 0.0,
        rotY         = 0.0,
        rotZ         = 0.0,
        lowerStep    = 0.3,
    },
    [`flatbed4`] = {
        [0] = { pos = {0.0000, -5.8250, 0.3900}, rot = {0.4200, 0.0000, 0.0000} },
        [1] = { pos = {0.0000, -9.9309, 0.3600}, rot = {0.4300, 0.0000, 0.0000} },
        [2] = { pos = {0.0000, -9.8379, -0.7000}, rot = {14.0000, 0.0000, 0.0000} },
    },
    [`aflatbed`] = {
        nativeBone   = true,
        attachBone   = 'misc_a',
        attachHeight = 0.0,
        offsetX      = 0.0,
        offsetY      = 0.0,
        rotX         = 0.0,
        rotY         = 0.0,
        rotZ         = 0.0,
        lowerStep    = 0.3,
    },
    [`bc205500w`] = {
        nativeBone   = true,
        attachBone   = 'misc_a',
        attachHeight = 0.4600,
        offsetX      = 0.0000,
        offsetY      = 0.8500,
        rotX         = 0.0000,
        rotY         = 0.0000,
        rotZ         = 0.0000,
        lowerStep    = 0.28,
    },
    [`f550rbc`] = {
        nativeBone   = true,
        attachBone   = 'misc_z',
        attachHeight = 0.4800,
        offsetX      = 0.0000,
        offsetY      = 0.4000,
        rotX         = 2.0000,
        rotY         = -0.5000,
        rotZ         = 0.0000,
        lowerStep    = 0.34,
    },
    [`16ramrb`] = {
        nativeBone   = true,
        attachBone   = 'misc_z',
        attachHeight = 0.4500,
        offsetX      = 0.0000,
        offsetY      = 0.4000,
        rotX         = 1.0000,
        rotY         = 0.5000,
        rotZ         = 0.0000,
        lowerStep    = 0.35,
    },
    [`dl550mec`] = {
        nativeBone   = true,
        attachBone   = 'misc_z',
        attachHeight = 0.5,
        offsetX      = 0.0,
        offsetY      = 0.65,
        rotX         = 0.0,
        rotY         = 0.0,
        rotZ         = 0.0,
        lowerStep    = 0.34,
    },
    [`flatbedm2`] = {
        nativeBone   = true,
        attachBone   = 'misc_a',
        attachHeight = 0.4950,
        offsetX      = 0.0000,
        offsetY      = 1.3000,
        rotX         = 0.0000,
        rotY         = 0.0000,
        rotZ         = 0.0000,
        lowerStep    = 0.28,
    },
    [`ramflatbed`] = {
        [0] = { pos = {0.0000, -5.6800, -0.0200}, rot = {2.9000, 0.0000, 0.0000} },
        [1] = { pos = {0.0000, -8.0670, -0.2200}, rot = {4.4000, 0.0000, 0.0000} },
        [2] = { pos = {0.0000, -8.9440, -0.4800}, rot = {6.5699, 0.0000, 0.0000} },
    },
    [`flatbed`] = {
        [0] = { pos = {0.0600, -2.2900, -0.0800}, rot = {0.0000, 0.0000, -88.0000} },
        [1] = { pos = {0.0000, -4.7699, -0.0800}, rot = {0.0000, 0.0000, -90.0000} },
        [2] = { pos = {0.0000, -7.0300, -0.7000}, rot = {1.2000, 11.0000, -90.0000} },
    },
}

-- The bed model (used only for models without nativeBone)
-- Config.BedModel = 'trail_ramp'
Config.BedModel = 'inm_flatbed_base'

Config.FlatbedEditorCommand = 'gseditor'

Config.NativeBoneEditorCommand = 'gsnativeeditor'

Config.TowPointEditorCommand = 'gsropeeditor'

-- Animation configuration.
Config.Animation = {
    dict = 'anim@arena@amb@seat_drone_tablet@male@',
    anim = 'idle_a',
    prop_model = 'm24_2_prop_m42_rc_controller_01a',
    prop_bone = 18905,
    prop_placement = { 0.139000, -0.048000, 0.128000, -95.819885, -74.979919 },
    duration = 2000, -- Animation duration in milliseconds
}

-- -- Animation configuration.
-- Config.Animation = {
--     dict = 'amb@world_human_tourist_map@male@base',
--     anim = 'base',
--     prop_model = 'xm_prop_x17_tem_control_01',
--     prop_bone = 28422,
--     prop_placement = { -0.01, 0, 0, -20.0, 364.0, 0.0 },
--     duration = 1500, -- Animation duration in milliseconds
-- }

-- Job configuration, set `Config.Jobs = { ['mechanic'] = 0, ['police'] = 0 }` to make the bed only available for the mechanic and police jobs.
Config.Jobs = nil -- unused, job restrictions removed

-- Localization configuration.
Config.Locales = {
    ['lower_bed'] = 'Lower Bed',
    ['raise_bed'] = 'Raise Bed', 
    ['attach_vehicle'] = 'Attach Vehicle',
    ['detach_vehicle'] = 'Detach Vehicle',
    ['no_vehicle_found'] = 'No vehicle found.',
    ['rope_in_use'] = '~r~Detach the towrope first.',
    ['edit_pos'] = 'Edit Attach Pos',
}