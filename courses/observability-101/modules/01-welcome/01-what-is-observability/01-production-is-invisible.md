---
kind: unit

title: Production Is Invisible

name: production-is-invisible
---

It's Friday, 16:45. A deploy went out an hour ago.
Checkout is now returning 500 errors to a number of users, and you have no idea about what's going on.

Nothing crashed. No process died. The service is still running,
but it is quietly losing money, and you find out because a customer tweets about it.

---

A doctor faces a similar problem with a body. They can't directly see every process happening inside,
so they _measure_ it (temperature, heart rate, a blood panel) and reason backward from those results to what's going wrong.
A production service is similar: a process can be running while user requests fail.
You can observe some behavior from outside,
but understanding its internal state requires evidence collected from the application.

---

That's the uncomfortable truth underneath the Friday scenario:
**a running system's internal state is largely invisible by default**.
Useful evidence has to be collected deliberately.

Data collected about a system's behavior is called **telemetry**.
Some comes from application instrumentation (code or configuration that emits this data).
The surrounding platform also contributes telemetry: runtimes execute application code,
hosts run processes, proxies route traffic, and orchestrators manage deployed workloads.
External checks collect telemetry from outside the system.

Without useful evidence, diagnosis is guesswork.
You're the doctor with no thermometer, guessing.

This is what **observability** is for: _inferring what's happening inside a system from the signals it puts out_.

### What "invisible" costs you

When no telemetry is collected, every part of incident response becomes slower and less reliable:

| You want to...                     | Without useful telemetry                    | With useful telemetry                                           |
| ---------------------------------- | ------------------------------------------- | --------------------------------------------------------------- |
| **Detect** that something is wrong | Depend on customer reports or manual checks | A configured alert can flag a condition represented in the data |
| **Diagnose** what's happening      | SSH in and inspect components one by one    | Inspect the relevant evidence                                   |
| **Decide** whether to act          | Guess from sparse evidence                  | Compare the impact with normal behavior                         |
| **Verify** recovery                | "Seems fine now?"                           | Check that the affected signals return to normal                |

### "But we have logs...somewhere."

If that's what you're thinking right now, it doesn't get you out of this.
Logs you can't find, query, or correlate contribute little during an incident.
They're evidence locked in a room you don't have the key to.

The point isn't that data exists. It's that the system was built to surface _useful_ data,
in a shape you can reason from, before you needed it.

::details-box
---

:summary: Where the word "observability" comes from
---

The word predates today's observability products. In 1960, engineer Rudolf E. Kálmán formalized
_observability_ in control theory. For a specified dynamical system, complete observability means
that its state can be uniquely determined from known inputs and observed outputs over a finite interval.

Software observability adapts that idea rather than applying the mathematical test directly.
The practical question for a running service is similar:
_does the evidence the system exposes let you understand its internal behavior?_

And the catch that makes it hard in software: useful visibility doesn't happen by accident.
Observability is something you build through instrumentation and external collection,
not something you get merely because a process is running.
::
