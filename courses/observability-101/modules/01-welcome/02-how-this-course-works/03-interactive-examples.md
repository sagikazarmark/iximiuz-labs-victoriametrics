# Interactive Examples

Reading about a measurement can build intuition.
Working with one in a running system shows whether that intuition holds.

This course includes interactive playgrounds where you can apply the concepts to running systems.
Each playground gives you a controlled environment configured for the lesson, so you can focus on the measurement, query, or behavior you're studying.

You'll work with real metric names, queries, and tools.
When the topic allows it, you'll also change the system and observe how its signals respond.

### Treat the playground as an experiment

Before running a command, identify the question it helps answer.
After running it, read the output and find the evidence that answers that question.

When a lesson changes the system, make a prediction first:
_Which measurement should move, and in which direction?_
Then change one thing, inspect the result, and compare it with your prediction.
That loop turns a command into evidence you can reason from.

### Getting the most out of the course

- **Don't speedrun.** Each concept builds on the last, and later exercises assume you've worked through the earlier examples.
- **Read the numbers.** Copying a command without inspecting its output skips the part that teaches you how the system behaves.
- **Stay and experiment.** After completing a lesson, try another query or change one condition in the playground and predict the result.

::remark-box
---

kind: info
---

The playground is a safe place to break things on purpose.
Use that freedom to test your mental model before you need it during a real incident.
::

### More room to experiment

The playgrounds attached to course lessons keep each example focused on one concept.
If a lesson's environment feels too limited, or you want more freedom to experiment, try one of these broader playgrounds:

- [VictoriaMetrics](https://labs.iximiuz.com/playgrounds/{% nameOf "playground" "victoriametrics" %})
- [VictoriaMetrics Cluster](https://labs.iximiuz.com/playgrounds/{% nameOf "playground" "victoriametrics-cluster" %})
- [VictoriaMetrics on Kubernetes](https://labs.iximiuz.com/playgrounds/{% nameOf "playground" "victoriametrics-kubernetes" %})

In the next module, you'll start with the simplest form of metric data:
a name, a numerical value, and the time that value was recorded.
