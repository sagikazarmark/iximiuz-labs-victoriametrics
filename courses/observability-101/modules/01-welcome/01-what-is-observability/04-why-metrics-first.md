---
kind: unit

title: Why Metrics First

name: why-metrics-first
---

This course spends almost all its time on one of the four common signal types introduced here.
Why start with metrics instead of logs, traces, or profiles?

Because well-designed metrics are often a compact and efficient way to answer aggregate questions.

::details-box
---

:summary: Why not logs?
---

Logs probably came first in your applications. Most application frameworks include logging,
so applications often emit basic logs before anyone adds metrics. Those logs are useful evidence,
but useful logging still takes deliberate work: choosing structure and context, setting levels,
collecting records, deciding retention, and making the data queryable.

Rather than perfecting those logs first, pair them with a small set of well-designed metrics.
Metrics summarize behavior across many events and can drive dashboards and alerting rules.
Logs preserve the detail of individual events. A metric can narrow the relevant time window
and part of the system, while the logs help explain what happened there. The questions neither
can answer then guide how you improve both.

This combination gives you useful coverage sooner, and often at lower cost than trying to derive
every repeated aggregate from logs. Logs retain records for individual events, so collecting,
storing, and repeatedly querying them at high volume can be expensive. Well-designed metrics
aggregate those events into compact time series.
::

In our incident, request metrics could have shown one useful summary:
**5% of checkouts are failing, up from 0.1%.**
A configured alerting rule could have triggered an alert that paged you,
the number would have sized the impact, and the same measurement could have helped verify recovery.
Finding the exact cause would still require follow-up evidence.

### What metrics are unreasonably good at

Metrics represent numerical measurements over time. Many aggregate, or combine, repeated events into
counts, ratios, or distributions; others record a current state, such as queue depth.
Their compact numerical shape is both the strength and the limit.

The strength:

- **Often compact.** A collection interval controls how often the monitoring system collects metric values.
  Longer intervals generally produce fewer stored data; they do not make application instrumentation
  record fewer events. With categories limited to a known set of values, metrics can summarize large volumes
  of behavior in relatively little space.
- **Optimized for repeated numerical questions.** Metric systems are designed to calculate rates,
  ratios, trends, and aggregations repeatedly for dashboards and alerting rules.
- **Directly useful.** Metrics commonly power dashboards, alerts, and capacity planning, which estimates
  how much traffic or resource demand a system must handle. For a success metric, a reliability target states
  the success ratio the service should maintain, giving the observed ratio a goal to compare against.
- **They force clarity.** To create a metric you have to name what matters. "What number would tell me checkout is healthy?" is a more useful question than most teams ask before an outage.

That combination makes metrics a common starting point and the right place to start this course.
It is not a universal cost law: a poorly designed metric with too many categories can be expensive.

### Where metrics stop

The same compact representation that makes well-designed metrics useful also throws away detail.
Request rate and error rate can reveal a broad problem soon after data is collected,
but a typical aggregate metric does not retain the exact request payload, stack trace, or user ID.
That detail may still exist in a correlated log or trace.

| Question                                   | Metric alone               | Better signal |
| ------------------------------------------ | -------------------------- | ------------- |
| How many checkouts are failing?            | Yes, from aggregate counts |               |
| Is it getting worse?                       | Yes, from the trend        |               |
| What was the exact error for one request?  | Usually not                | Logs          |
| Where did one slow request spend its time? | Usually not                | Traces        |
| Which function is burning the CPU?         | Usually not                | Profiles      |

So "metrics first" is a claim about _this course's sequence_, not sufficiency.
Metrics are well suited to showing _that_ something is wrong and _how bad_.
They direct the investigation; logs, traces, and profiles can supply finer context.

That's the frame for the rest of the course. You're learning a signal with broad operational reach
and relatively compact data when it is designed well, while staying clear-eyed about the questions
it will hand off to the others.
