Locales = Locales or {}
Locales.en = {
    no_permission = 'You do not have permission to do that.',
    not_on_duty = 'You must be on duty.',
    not_qualified = 'You are not qualified: %s',
    missing_item = 'You need: %s',
    too_far = 'You are too far away.',
    slow_down = 'Slow down.',
    on_duty = 'You are now on duty at %s.',
    off_duty = 'You are now off duty.',
    incident_new = '%s - %s (%s)',
    incident_attached = 'Attached to %s.',
    incident_closed = 'Incident %s closed.',
    hose_no_pressure = 'No pressure - the pump is not engaged.',
    hose_tank_empty = 'Appliance tank empty.',
    hose_too_far = 'Hose fully extended.',
    hose_taken = '%s deployed from %s.',
    ba_low = 'LOW AIR - %d bar. Withdraw now.',
    ba_empty = 'Cylinder empty!',
    ba_distress = 'DISTRESS SIGNAL: %s',
    ba_required = 'You need BA and an entry tally to enter this area.',
    evacuate = 'EVACUATE - all BA crews withdraw immediately.',
    collapse = 'Structural collapse at %s - withdraw crews!',
    explosion = 'Explosion reported at %s (%s).',
    reignition = 'Reignition at %s.',
    escalate = '%s escalated to severity %d - more resources required.',
    extinguished = 'All fires at %s extinguished. Damp down and overhaul.',
    electrocuted = 'Electric shock - isolate the supply before using water!',
    stage_done = '%s complete.',
    stage_locked = 'Not yet: %s',
    need_helpers = 'You need %d firefighters at the casualty.',
    handover_done = 'Casualty handed over to the ambulance service.',
    report_sent = 'Fire reported. Help is on the way.',
}

function L(key, ...)
    local s = (Locales[Config.Locale] or Locales.en)[key] or key
    if select('#', ...) > 0 then return s:format(...) end
    return s
end
