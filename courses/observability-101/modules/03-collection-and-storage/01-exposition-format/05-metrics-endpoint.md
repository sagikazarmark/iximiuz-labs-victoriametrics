---
kind: unit

title: Metrics Endpoint

name: metrics-endpoint
---

A format is only useful if the collector can get at it.
The producer makes it available at a stable address: an HTTP path that returns the current measurements as text.
That path is the **metrics endpoint**, and by convention it is called `/metrics`.

::image-box
---
:src: __static__/metrics-endpoint-a.svg?v={{ now | unixEpoch }}
:alt: 'The cafe with a register, two thermometers, and a /metrics endpoint, its instrumentation below holding the current values, and a collector sending GET /metrics and receiving the values as text'
---

The cafe keeps its current values in its instrumentation and serves them at /metrics
::

The cafe has one, and reading it takes a single HTTP request:

```bash
curl http://localhost:8080/metrics
```

```text
# HELP cafe_coffees_sold_total Coffees sold since the café opened.
# TYPE cafe_coffees_sold_total counter
# HELP cafe_inside_temperature_celsius Most recent reading from the thermometer in the café.
# TYPE cafe_inside_temperature_celsius gauge
cafe_inside_temperature_celsius 23
# HELP cafe_outside_temperature_celsius Most recent reading from the thermometer outside.
# TYPE cafe_outside_temperature_celsius gauge
cafe_outside_temperature_celsius 18
```

Two gauges, each on one sample line. The lines starting with `#` are the next unit's subject; skip them for now.
The counter has its `#` lines but no sample line yet, because nothing has been sold.

Now ring up some sales. In the :tab{text='Cafe' id='http-port-cafe'} tab, sell two lattes and one espresso:

::simple-task
---
:tasks: tasks
:name: verify_exposition_sales
---
#active
Sell two lattes and one espresso in the Cafe tab.

#completed
The cafe's endpoint now counts your lattes and your espresso.
::

Then run the same request again:

```bash
curl http://localhost:8080/metrics
```

```text
# HELP cafe_coffees_sold_total Coffees sold since the café opened.
# TYPE cafe_coffees_sold_total counter
cafe_coffees_sold_total{drink="espresso"} 1
cafe_coffees_sold_total{drink="latte"} 2
# HELP cafe_inside_temperature_celsius Most recent reading from the thermometer in the café.
# TYPE cafe_inside_temperature_celsius gauge
cafe_inside_temperature_celsius 23
# HELP cafe_outside_temperature_celsius Most recent reading from the thermometer outside.
# TYPE cafe_outside_temperature_celsius gauge
cafe_outside_temperature_celsius 18
```

Three sales, two new lines. Not three.

The endpoint doesn't list what happened. It reports **what the counters say right now**:
one line per series, carrying the current value.
Sell ten more lattes and fetch again, and the latte line will read `12`, not turn into ten more lines.

That makes a `/metrics` response a **snapshot**: the state of every series at the moment you asked.
It has no memory of the previous fetch and no idea who is asking.
Fetch it twice in the same second and you get the same numbers twice.

When the `#` lines get in the way of reading the numbers, filter them out:

```bash
curl -s http://localhost:8080/metrics | grep -v '^#'
```

```text
cafe_coffees_sold_total{drink="espresso"} 1
cafe_coffees_sold_total{drink="latte"} 2
cafe_inside_temperature_celsius 23
cafe_outside_temperature_celsius 18
```

Four series, four lines. On a real application with hundreds of metrics, this is how you'll usually read an endpoint.

::remark-box
The endpoint answers anyone who asks. That's convenient in a playground and a liability in production,
where an application's internals shouldn't be readable from the internet.
The cafe serves its metrics on the same port as its pages;
many applications put `/metrics` on a separate port instead,
so it can be firewalled off from everyone but the collector.
::

### Counting stays with the producer

Notice where the counting happened. You sold three coffees, and the cafe added them up.
The endpoint doesn't hand the collector three sales to count; it hands over the total so far.

That's the same split the notebook had. The register kept the running count all day,
and you only ever wrote down what it said.
Any aggregation, such as adding up sales, happens inside the producer, continuously.
The collector takes periodic readings of the result, exactly as you did.

That split is what keeps both sides cheap.
The producer adds one to a number per sale. The collector reads one line per series, however busy the shop was.
It's also why a counter shrugs off a missed reading: the next one still carries every sale.
