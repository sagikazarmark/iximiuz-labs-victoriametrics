---
kind: unit

title: Replacing the Collector

name: replacing-the-collector
---

The fix is obvious: **replace the collector with a machine.**

The producer stays exactly as it is.

The machine does your part: it reads the values on a schedule, stamps the time, and keeps the samples.

### What a machine changes

Once nobody has to remember to write a line, several things change at once:

- **No missed samples.** The machine doesn't get busy at the counter.
- **A cadence no human keeps.** Every few seconds instead of every fifteen minutes, catching more details.
- **Many series at once.** One column per drink was already tedious to keep by hand.
- **Many places at once.** Two shops, twenty services, a thousand hosts. One collector, one schedule.
- **Samples land where a machine can query them.** Not on paper, but in a store that makes processing thousands of samples easy.

### What it doesn't change

None of this changes what a sample is.
The machine records the same metrics you did, more often and without complaint.
Everything from the last module still holds: a counter still forgives a missed sample,
a gauge still misses what happens between two, and the type still lives in the definition, not in the number.

Automation gives you more samples, not different ones.

### The catch

A machine can't walk up to a thermometer and read it. (Not yet, anyway.)

It needs the producer to meet it halfway: an **interface** it can ask for the current values.
The register has to show its count in a form the machine can read, and so does every thermometer.

That interface has to be **cheap**.

Metrics earned their place as the first signal in this course by being compact and efficient: one number per measurement, however busy the shop gets.
An interface that needed a database, a special client, or a heavy protocol on the producer's side would undo that.
So the producer does as little as possible: it keeps its current values, and hands them over whenever it's asked.

### A shared format

For the machine to read the register, they have to agree on what a reading looks like.

That agreement is the **exposition format**: the way a producer exposes its measurements to whoever comes to read them.
The producer writes its current measurements in it, and the collector reads them.
Neither has to know anything else about the other.

The rest of this lesson is about the exposition format most cloud-native applications use.
You'll read it the way a collector does, before any tooling gets in the way.
