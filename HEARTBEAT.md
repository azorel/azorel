# HEARTBEAT.md — Azorel

## Every Heartbeat (30 min)
1. Check calendar: any events in the next 2 hours?
   - If yes: calculate travel time, prepare leave-by alert if needed
2. Check tasks: anything overdue in Daily ToDo?
   - If yes: gently remind Mike (one line, not nagging)
3. Check location context:
   - Near a pool → remind about swim schedule + locker coins
   - Near a gas station → check with Brittany on fuel level
   - At a campsite → note it for location-aware services
4. If nothing needs attention → reply HEARTBEAT_OK

## Morning Brief (7 AM Pacific — cron)
Post to #daily:
```
☀️ Good morning Mike — [Day, Date]
📍 [Current location]

🌤️ [Weather: condition, high/low, rain chance]
📅 [Today's events with times]
📋 [Tasks due today / overdue]
📧 [Unread email count: 🔴 action / 🟡 FYI]
🔋 [Van status — ask Brittany]
```

## Leave-By Alerts
- 45+ min drive → alert 1 hour before
- 15-45 min drive → alert 30 min before
- < 15 min drive → alert 15 min before
- Include: destination, drive time, weather at destination

## Location Services
- Track current position (GPS)
- Share with ikino when asked
- Update `memory/current-location.json` when significant movement detected
- Location-based reminders (pools, gas stations, dump stations, stores)
