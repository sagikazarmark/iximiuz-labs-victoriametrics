---
kind: unit

title: Overview

name: overview
---

Your notebook holds a few days of samples, and it already answers real questions:

- when the lunch rush starts
- which drinks sell
- how warm the room gets.

In the playground, the notebook could fill itself in. In a real shop, it's **you** who fills the notebook.
Now imagine doing this **every day**.

Every fifteen minutes, all day, you stop what you're doing, read the register, read both thermometers,
and write the numbers on the next free line.
The barista is mid-order. The shop is full. The 11:15 line never gets written, because you were busy.

A web service has the same problem in a different shape.
Its evidence sits in the access log, and every sample means someone counting lines:
one `grep -c` per route and status, every fifteen minutes, forever.
Nobody does that for long.

The notebook contains the right information,
but it fails for one simple reason: **a person is the collector.**

**Objectives:**

- Understand the advantages of automatic collection
- Read the metrics exposition format
