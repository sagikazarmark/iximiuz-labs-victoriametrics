---
kind: unit

title: Overview

name: overview
---

Names and labels identify a time series, but they don't explain how its values should be interpreted:
do they add up over time, or do they describe a state at the moment of observation?
Without that, you can't read the data correctly.

In this lesson, you'll learn how **metric types** give a series its meaning, and how that meaning decides which calculations are valid.

**Objectives:**

- Choose counters for accumulated events and gauges for current state
- Interpret counter changes across a reset
- Decide which calculations preserve a gauge's meaning
- Select a metric type from the question the stored data must answer
- Recognize a measurement that fits neither type
