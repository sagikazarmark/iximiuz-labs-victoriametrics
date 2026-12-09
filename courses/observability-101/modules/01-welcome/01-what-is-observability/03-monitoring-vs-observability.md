---
kind: unit

title: Monitoring vs Observability

name: monitoring-vs-observability
---

Suppose the checkout service had recorded its error rate. A graph could have shown the spike,
and an alert could have notified you because someone had decided in advance to watch that condition.
That's monitoring: the practice of collecting and analyzing system data to track health,
spot trends, investigate behavior, and act on conditions you care about.

The graph tells you 5% of checkouts are failing, and you ask a question nobody wired into the alert:
_is it all users, or just some?_ If the data preserved useful categories, you could break down the failures
and discover that they affect only certain users paying in EUR. This is where observability matters:
the system exposed enough evidence to investigate beyond the original condition.

**Monitoring is an operational practice. Observability is a property of the system and its telemetry.**
They aren't rivals, and they are not separated by "predefined query" versus "new query."
Monitoring uses the available evidence; a more observable system makes monitoring and investigation more effective.

### Practice vs property

|                      | Monitoring                                                                  | Observability                                                      |
| -------------------- | --------------------------------------------------------------------------- | ------------------------------------------------------------------ |
| What it is           | An operational practice                                                     | A property of a system and its telemetry                           |
| The question it asks | What data are we collecting and analyzing?                                  | What can the available evidence reveal?                            |
| Examples             | Creating dashboards, alerting, analyzing trends, and running investigations | Evidence that can explain known conditions and unexpected behavior |
| Limited by           | Collection coverage and analysis                                            | The detail and context the system exposed                          |

The reason the distinction matters isn't philosophical.
It's that **different data shapes preserve different detail,
and you can't recover detail that a dataset discarded.**
