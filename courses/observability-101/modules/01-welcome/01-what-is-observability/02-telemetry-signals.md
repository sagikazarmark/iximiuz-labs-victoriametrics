---
kind: unit

title: Telemetry Signals

name: telemetry-signals
---

In the opening incident, a customer report gave you only the symptom: some users were receiving 500 errors.
Diagnosing the failure requires asking a range of questions.

The answers come from evidence collected about the service.

For example:

| **Question**                              | **Answer**                                                            |
| ----------------------------------------- | --------------------------------------------------------------------- |
| **How bad is it?**                        | 5% of requests are failing, request latency doubled                   |
| **What exactly happened?**                | `payment-service` returned `connection refused` at 16:03              |
| **Where did the request spend its time?** | 1.8 of 2.1 seconds waiting on the payments call                       |
| **Which code path is the slowest?**       | A profiler found JSON serialization active in 40% of its observations |

No single form of data is best at answering all four questions.
A number that says "5% failing" does not contain the exact error for one request.
An error record may include a duration, but it may not show how work was divided across several services.
That's why telemetry comes in different shapes.

Telemetry is data collected about a system's behavior, whether the source is the application itself,
the platform around it, or an external observer.
The signals differ not by which vendor sells them, but by the **shape** of evidence they store.

### Four common signal types

| Signal       | Data shape                                                                                          | Typical strength                                             | Main trade-off                                                                        |
| ------------ | --------------------------------------------------------------------------------------------------- | ------------------------------------------------------------ | ------------------------------------------------------------------------------------- |
| **Metrics**  | Numerical measurements tracked over time, often combining many events into counts and distributions | Measuring aggregate health, size, and trends                 | Compression discards per-event detail; too many categories can make metrics expensive |
| **Logs**     | Timestamped records of events with context                                                          | Explaining what happened during an individual event          | Event volume and retained context can make storage and queries expensive              |
| **Traces**   | Correlated records of steps, called spans, that represent one operation                             | Showing how work and time were divided across components     | Only instrumented operations and recorded spans are visible                           |
| **Profiles** | Samples or instrumented runtime events that associate resource use with active code paths           | Finding functions and chains of calls that consume resources | Both methods capture selected observations rather than a complete execution history   |

Choose a signal by the question, not by its position in the table:

- To size a problem across many requests, start with metrics.
- To inspect one event and its recorded context, reach for logs.
- To follow one operation across components, inspect a trace.
- To find which code paths consume a resource (eg. leaking memory), inspect a profile.

These are strengths, not hard boundaries. A structured log can include a duration,
a trace can record an error, and a metric can be linked to richer evidence.
The signals are often most useful when you can correlate them.

### The trap to avoid

Each signal preserves some detail and discards other detail.
Collecting more data does not automatically preserve the context your question needs,
and retaining everything is neither practical nor useful.

The rest of this course is about metrics specifically:
a signal well suited to repeated questions such as "how many?", "how bad?", and "is it changing?"
Before explaining why metrics come first, the next unit distinguishes monitoring from observability.

::details-box
---

:summary: "Signals" vs the "three pillars"
---

You'll often see observability described as **three pillars**: metrics, logs, and traces.
It's a popular framing, but treat it as a beginner map, not a law.

This course mentions profiles because they answer a distinct class of resource-use questions.
That makes metrics, logs, traces, and profiles four _common_ signal types,
not a universal list or four mandatory components. Events and exceptions can be represented
within logs or traces, while continuous profiling is a way to collect profiles.

We'll often say **signals** instead of **pillars** in this course.
It doesn't imply you've failed until you have all of them:
a setup using only one signal type can still be useful.
::
