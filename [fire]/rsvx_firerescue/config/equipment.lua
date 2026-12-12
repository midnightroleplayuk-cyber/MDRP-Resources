-- The rsvx_* models are in stream/. Set to false to use base-game stand-ins instead.
Config.CustomProps = true

Config.Props = {
    branch = { model = 'rsvx_branch', fallback = 'prop_hose_nozzle', bone = 57005, pos = vec3(0.12, 0.02, -0.03), rot = vec3(-90.0, 0.0, 0.0) },
    -- Branch while a hose is out: held at chest height in front of the body, pitched to where you aim.
    branchHeld = { pos = vec3(0.0, 0.36, 0.16), idlePitch = 0.0, minPitch = -45.0, maxPitch = 45.0 },
    -- Extinguisher offsets. carry hangs from the right hand bone (x runs down the fingers); aim is from the hips, held in front.
    extHeld = {
        carry = { bone = 57005, pos = vec3(0.58, 0.0, -0.02), rot = vec3(0.0, 270.0, 60.0) },
        aim = { pos = vec3(0.10, 0.40, -0.30), rot = vec3(0.0, 0.0, 90.0) },
    },
    cutter = { model = 'rsvx_hyd_cutter', bone = 28422, pos = vec3(0.0, 0.0, -0.02), rot = vec3(0.0, 0.0, 90.0) },
    spreader = { model = 'rsvx_hyd_spreader', bone = 28422, pos = vec3(0.0, 0.0, -0.02), rot = vec3(0.0, 0.0, 90.0) },
    ram = { model = 'rsvx_hyd_ram', bone = 28422, pos = vec3(0.0, 0.0, -0.02), rot = vec3(0.0, 0.0, 90.0) },
    chock = { model = 'rsvx_step_chock', bone = 28422, pos = vec3(0.0, -0.05, -0.15), rot = vec3(0.0, 0.0, 90.0) },
    tic = { model = 'rsvx_tic', fallback = 'prop_pap_camera_01', bone = 57005, pos = vec3(0.12, 0.0, -0.02), rot = vec3(-90.0, 0.0, -10.0) },
    gasmon = { model = 'rsvx_gas_monitor', fallback = 'prop_cs_hand_radio', bone = 57005, pos = vec3(0.13, 0.02, 0.0), rot = vec3(-90.0, 0.0, 0.0) },
    ba = { model = 'rsvx_ba_set', bone = 24818, pos = vec3(-0.25, -0.16, 0.0), rot = vec3(0.0, -90.0, 0.0) },
    eco = { model = 'rsvx_eco_board' },
    standpipe = { model = 'rsvx_standpipe' },
}

-- How the hydraulic tools are held (from the hips, pointing forward) and their moving parts, attached to the tool body.
-- open = rotation (or slide) at full travel. cycle = cuts open and closed; otherwise the jaws open steadily.
Config.ToolRig = {
    hold = { pos = vec3(0.0, 0.42, 0.05), rot = vec3(-8.0, 0.0, 0.0) },
    spreader = { parts = {
        { model = 'rsvx_hyd_spreader_arm_u', pos = vec3(0.0, 0.295, 0.024), open = vec3(26.0, 0.0, 0.0) },
        { model = 'rsvx_hyd_spreader_arm_l', pos = vec3(0.0, 0.295, -0.024), open = vec3(-26.0, 0.0, 0.0) },
    } },
    cutter = { cycle = true, parts = {
        { model = 'rsvx_hyd_cutter_blade_u', pos = vec3(0.0, 0.31, 0.0), open = vec3(32.0, 0.0, 0.0) },
        { model = 'rsvx_hyd_cutter_blade_l', pos = vec3(0.0, 0.31, 0.0), open = vec3(-32.0, 0.0, 0.0) },
    } },
    ram = { parts = {
        { model = 'rsvx_hyd_ram_rod', pos = vec3(0.0, 0.265, 0.0), slide = vec3(0.0, 0.25, 0.0) },
    } },
}

-- Skill check minigame while using rescue tools. One check per this many seconds of work; this many slips and the job is abandoned.
Config.ToolGame = { secondsPerCheck = 3, difficulty = 'medium', keys = { 'e' }, maxSlips = 3 }

-- Prop held during a progress bar for the item a stage needs.
Config.PropForItem = {
    hydraulic_cutter = 'cutter', hydraulic_spreader = 'spreader', hydraulic_ram = 'ram',
    stabilisation_blocks = 'chock', gas_monitor = 'gasmon',
}

Config.Extinguishers = {
    extinguisher_water = { agent = 'water', range = 7.0, radius = 2.0, power = 0.55, drainPerTick = 2.5, prop = 'prop_fire_exting_1a' },
    extinguisher_foam = { agent = 'foam', range = 6.5, radius = 2.2, power = 0.55, drainPerTick = 2.5, prop = 'prop_fire_exting_1a' },
    extinguisher_co2 = { agent = 'co2', range = 4.5, radius = 1.8, power = 0.6, drainPerTick = 4.0, prop = 'prop_fire_exting_2a' },
    extinguisher_powder = { agent = 'powder', range = 5.5, radius = 2.5, power = 0.6, drainPerTick = 3.0, prop = 'prop_fire_exting_1b' },
}

-- Items issued from station equipment lockers.
Config.Locker = {
    { item = 'ba_set', minGrade = 0, max = 1 },
    { item = 'thermal_camera', minGrade = 1, max = 1 },
    { item = 'extinguisher_water', minGrade = 0, max = 1 },
    { item = 'extinguisher_foam', minGrade = 0, max = 1 },
    { item = 'extinguisher_co2', minGrade = 0, max = 1 },
    { item = 'extinguisher_powder', minGrade = 0, max = 1 },
    { item = 'glass_punch', minGrade = 0, max = 1 },
    { item = 'stabilisation_blocks', minGrade = 0, max = 1 },
    { item = 'hydraulic_cutter', minGrade = 1, max = 1 },
    { item = 'hydraulic_spreader', minGrade = 1, max = 1 },
    { item = 'hydraulic_ram', minGrade = 1, max = 1 },
    { item = 'hv_gloves', minGrade = 1, max = 1 },
    { item = 'gas_monitor', minGrade = 1, max = 1 },
    { item = 'rescue_rope', minGrade = 1, max = 1 },
    { item = 'harness', minGrade = 1, max = 1 },
    { item = 'water_rescue_kit', minGrade = 1, max = 1 },
    { item = 'spill_kit', minGrade = 1, max = 1 },
    { item = 'decon_kit', minGrade = 1, max = 1 },
    { item = 'machinery_kit', minGrade = 1, max = 1 },
    { item = 'animal_kit', minGrade = 0, max = 1 },
    { item = 'evidence_bag', minGrade = 3, max = 5 },
    { item = 'evidence_camera', minGrade = 3, max = 1 },
}

Config.ItemLabels = {
    ba_set = 'BA Set', thermal_camera = 'Thermal Imaging Camera',
    extinguisher_water = 'Water Extinguisher', extinguisher_foam = 'Foam Extinguisher',
    extinguisher_co2 = 'CO2 Extinguisher', extinguisher_powder = 'Dry Powder Extinguisher',
    glass_punch = 'Glass Punch', stabilisation_blocks = 'Stabilisation Blocks',
    hydraulic_cutter = 'Hydraulic Cutter', hydraulic_spreader = 'Hydraulic Spreader', hydraulic_ram = 'Hydraulic Ram',
    hv_gloves = 'HV Insulated Gloves', gas_monitor = 'Gas Monitor', rescue_rope = 'Rescue Rope', harness = 'Rescue Harness',
    water_rescue_kit = 'Water Rescue Kit', spill_kit = 'Spill Kit', decon_kit = 'Decontamination Kit',
    machinery_kit = 'Machinery Isolation Kit', animal_kit = 'Animal Rescue Kit', evidence_bag = 'Evidence Bag',
    evidence_camera = 'Evidence Camera', fire_evidence = 'Fire Evidence',
}

Config.Uniforms = {
    station = {
        label = 'Station uniform', minGrade = 0,
        male = { { component = 11, drawable = 13, texture = 0 }, { component = 8, drawable = 15, texture = 0 }, { component = 4, drawable = 10, texture = 0 }, { component = 6, drawable = 25, texture = 0 } },
        female = { { component = 11, drawable = 27, texture = 0 }, { component = 8, drawable = 15, texture = 0 }, { component = 4, drawable = 6, texture = 0 }, { component = 6, drawable = 25, texture = 0 } },
    },
    tunic = {
        label = 'Fire tunic', minGrade = 0,
        male = { { component = 11, drawable = 314, texture = 0 }, { component = 4, drawable = 120, texture = 0 }, { component = 6, drawable = 25, texture = 0 } },
        female = { { component = 11, drawable = 325, texture = 0 }, { component = 4, drawable = 126, texture = 0 }, { component = 6, drawable = 25, texture = 0 } },
    },
    ppe = {
        label = 'Firefighting PPE', minGrade = 0, ppe = true,
        male = { { component = 11, drawable = 314, texture = 0 }, { component = 4, drawable = 120, texture = 0 }, { component = 6, drawable = 25, texture = 0 }, { prop = 0, drawable = 137, texture = 0 } },
        female = { { component = 11, drawable = 325, texture = 0 }, { component = 4, drawable = 126, texture = 0 }, { component = 6, drawable = 25, texture = 0 }, { prop = 0, drawable = 136, texture = 0 } },
    },
    hivis = {
        label = 'High-visibility jacket', minGrade = 0,
        male = { { component = 11, drawable = 251, texture = 0 } },
        female = { { component = 11, drawable = 259, texture = 0 } },
    },
    rtc = {
        label = 'RTC rescue clothing', minGrade = 1, ppe = true,
        male = { { component = 11, drawable = 314, texture = 1 }, { component = 4, drawable = 120, texture = 1 }, { prop = 0, drawable = 137, texture = 1 } },
        female = { { component = 11, drawable = 325, texture = 1 }, { component = 4, drawable = 126, texture = 1 }, { prop = 0, drawable = 136, texture = 1 } },
    },
    technical = {
        label = 'Technical rescue clothing', minGrade = 1, ppe = true, tags = { 'water', 'height' },
        male = { { component = 11, drawable = 53, texture = 0 }, { component = 4, drawable = 31, texture = 0 } },
        female = { { component = 11, drawable = 46, texture = 0 }, { component = 4, drawable = 30, texture = 0 } },
    },
    hazmat = {
        label = 'Gas-tight chemical suit', minGrade = 1, ppe = true, tags = { 'hazmat' },
        male = { { component = 11, drawable = 67, texture = 0 }, { component = 4, drawable = 40, texture = 0 }, { component = 6, drawable = 25, texture = 0 } },
        female = { { component = 11, drawable = 61, texture = 0 }, { component = 4, drawable = 40, texture = 0 }, { component = 6, drawable = 25, texture = 0 } },
    },
    command = {
        label = 'Incident commander tabard', minGrade = 2,
        male = { { component = 9, drawable = 0, texture = 0 }, { component = 11, drawable = 314, texture = 0 } },
        female = { { component = 9, drawable = 0, texture = 0 }, { component = 11, drawable = 325, texture = 0 } },
    },
}
