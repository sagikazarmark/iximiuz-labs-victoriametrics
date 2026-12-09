---
kind: unit

title: HELP and TYPE

name: help-and-type
---

Back to the lines you skipped:

```text
# HELP cafe_coffees_sold_total Coffees sold since the café opened.
# TYPE cafe_coffees_sold_total counter
```

A line starting with `#` is a comment, and a collector ignores comments.
Two kinds of comment are special. They carry **metadata**: information about a metric rather than a sample of it.

| Line | What it says |
|---|---|
| `# HELP <name> <text>` | What the metric measures, in the producer's words |
| `# TYPE <name> <type>` | How its values behave: `counter`, `gauge`, and a few more |

Both refer to the metric name that follows them, and both come before that metric's sample lines.
A metric gets at most one of each.

Both are optional. A producer can leave them out,
and collection and storage work exactly the same without them:
they are notes for the person reading the endpoint, not instructions for the machine collecting it.

::image-box
---
:src: __static__/help-and-type.svg?v={{ now | unixEpoch }}
:alt: 'The HELP line carries the metric name and a description, the TYPE line the metric name and counter, followed by the sample line they describe'
---

Metadata lines come before the sample lines they describe
::

### HELP is the documentation

`Coffees sold since the café opened.` is the shortest useful description of the metric,
and it's the first place to look when a name doesn't tell you enough.
"Since the café opened" is doing real work there: it tells you the count starts over when the cafe does,
which is the counter reset from the metric types lesson.

When you meet an unfamiliar metric on a real system, read its `HELP` line before you guess.

### TYPE is the declaration you were promised

In the metric types lesson, you learned that a metric's type lives in its definition and in the interpretation,
and not in the number itself. A sample is a value and a time.

`# TYPE` is where the definition becomes visible.
The producer states, next to the data, how it updates the metric:

```text
# TYPE cafe_coffees_sold_total counter
# TYPE cafe_inside_temperature_celsius gauge
```

This is a **declaration**, not an enforcement.
Nothing in the format stops a producer from labeling a gauge as a counter,
and nothing downstream checks the samples against the declared type.
The declaration is the producer's word about its own behavior.
It's usually right, and it's still worth reading the `HELP` line next to it.

::remark-box
`counter` and `gauge` are not the only values `TYPE` can take.

The type for durations, the one the metric types lesson set aside,
has its own declaration and its own set of sample lines.
It arrives later in the course, together with the queries that make it useful.
::

You now know every line the cafe serves.
