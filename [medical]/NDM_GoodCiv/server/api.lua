-- Exports for other resources (the GoodCiv phone app, NDM_GoodCivApp).
-- Server events this resource raises with TriggerEvent (server side only, clients can't fake them):
--   ndm_goodciv:server:alerted        (src, incidentView)      a carrier was sent an alert
--   ndm_goodciv:server:accepted       (src, incidentView)      a carrier accepted
--   ndm_goodciv:server:updated        (src, incidentView)      the incident changed (sent per responder)
--   ndm_goodciv:server:responderLeft  (src, incidentId)        a responder stood down / dropped
--   ndm_goodciv:server:treatment      (src, incidentId, action, success)
--   ndm_goodciv:server:carrierChanged (src, onDuty)
--   ndm_goodciv:server:closed         ({ id, patient, reason, handedOverAt, wokenBy, responders = { { src, treated, attacker } }, alerted = { src } })

---Everything the phone needs for one player.
exports('GetPhoneState', function(src)
    local reason = Carriers.Ineligible(src)
    local active = Incidents.GetResponding(src)
    return {
        onDuty = Carriers.IsCarrier(src),
        certified = Carriers.IsCertified(src),
        ineligible = reason,
        canCommand = Config.Carriers.Command ~= nil,
        alerts = Incidents.AlertsFor(src),
        active = active and Incidents.View(active, src) or nil,
        medicsOnDuty = Bridge.CountOnDutyMedics(),
        maxResponders = Config.Alerts.MaxResponders,
    }
end)

exports('AcceptIncident', function(src, id)
    return Incidents.Accept(src, tonumber(id))
end)

---Hide an alert on the player's screen (GoodCiv has no server-side decline).
exports('DeclineAlert', function(src, id)
    TriggerClientEvent('goodciv:client:dismissAlert', src, tonumber(id))
    return true
end)

exports('AbandonIncident', function(src)
    local inc = Incidents.GetResponding(src)
    if not inc then return false end
    Incidents.RemoveResponder(inc, src)
    return true
end)

---Same as /goodciv (checks certification, job, item, ace; shows the usual toasts).
exports('ToggleCarrier', function(src)
    Carriers.Toggle(src)
    return Carriers.IsCarrier(src)
end)
