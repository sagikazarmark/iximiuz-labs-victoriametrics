---
kind: unit

title: Time Series

name: time-series
---

If you had to analyze sales by drink in your notebook, you'd probably draw something like this:

::image-box
---
:src: __static__/notebook-table.svg?v={{ now | unixEpoch }}
:alt: 'Analyze sales by drink'
---
::

**Why is this the shape you'd draw without thinking?**

Because it lines the numbers up with the questions you'll ask:

- **How was the shop doing at noon?** Read across the 12:00 row.
- **How did lattes do over the day?** Read down the latte column.
- **How many cappuccinos were sold by noon?** Read the cell at the intersection of the 12:00 row and the cappuccino column.
- **How many coffees altogether?** Add the columns up row by row.

Each question traces a shape on the table:

::image-box
---
:src: __static__/notebook-table-highlights.svg?v={{ now | unixEpoch }}
:alt: 'How to read the table?'
---
::

As it turns out, this is more than an easy-to-read format for humans.
Monitoring systems store metrics in almost exactly this shape, and for the same reason:
it is optimized for the questions you'll ask.

Let's draw the same table a bit differently:

::image-box
---
:src: __static__/time-series.svg?v={{ now | unixEpoch }}
:alt: 'Time series data model'
---
::

Each column of the table became its own **series of values**,
identified by the **metric name** and **label set**.
Each value also has a timestamp of when the sample was recorded.
Same table, same data, just sliced into one column per drink.

A timestamped series of values like this is called a **time series**.

::remark-box
**Two samples belong to the same time series when they have the same metric name and the same label set.**
::

In our cafe, `coffees_sold_total` has a single label name: `drink`, with four possible values.
As a result, the metric is stored as four time series, one per drink.

This representation might be less readable than the table above,
but it makes querying (reading and processing) metrics cheap.

Let's take a look at another example to understand why.

Remember the `roast` label from the previous unit? Let's track it alongside the drink.
Customers can choose either roast for any drink.

If you wanted to draw the same table as earlier, you'd draw something like this:

::image-box
---
:src: __static__/notebook-table-two-labels.svg?v={{ now | unixEpoch }}
:alt: 'Analyze sales by drink and roast'
---
::

It's still manageable, but it's admittedly less readable than the drink-only table.
It also takes a bit more work if you are interested in only one or the other label at a time.

With the right structure, however, that's no problem for a machine:

::image-box
---
:src: __static__/time-series-two-labels.svg?v={{ now | unixEpoch }}
:alt: 'Time series with two labels'
---
::

This time each subcolumn became its own series, and its headers carried over as two labels.
Four drinks times two roasts: eight series in total.

Look at the two latte series.
They share the same `drink`, but one has `roast="light"` and the other `roast="dark"`.
That single difference is enough to make them separate series.

A series is identified by its _complete_ set of labels, not just one of them.
So a light-roast latte sale always lands in the light-roast latte series, never in the dark-roast one.

::remark-box
Notice what the new label did: latte used to be one series, now it's two.

Labels don't just describe samples, they decide how many series exist.
::

**Why is this an ideal storage model?**

Consider the kinds of questions you want to answer based on the data:

- **How many lattes were made of light roast?** Find the one series with `drink="latte"` and `roast="light"`, and read its latest value.
- **How many drinks were made of dark roast?** Find each series where `roast="dark"`, and add up their latest values.
- **How many lattes were made by noon?** Take both latte series, get their values at 12:00, and add them up.

Think about how you'd answer them in the notebook as you'd naturally keep it: every observation on the next free line, all drinks and roasts mixed together.

::image-box
---
:src: __static__/notebook-flat-list.svg?v={{ now | unixEpoch }}
:alt: 'The notebook as a flat list: sixteen lines of samples, two observations of eight series each. The dark roast lines are highlighted and alternate with the light roast lines all the way down.'
---
::

To answer _"how many dark roast drinks?"_ you read every line and pick out the ones that matter.
The thicker the notebook, the longer it takes, and most of what you read you throw away.

A monitoring system keeps the same data differently: as time series, one per label set, plus an "index" that lists, for every label value, the series that carry it.

::image-box
---
:src: __static__/series-index-full.svg?v={{ now | unixEpoch }}
:alt: 'Time series "index"'
---
::

Now each question takes the same two steps:

1. **Find the series.** Look up what you asked for (`roast="dark"`, say) in the index. Only labels are looked at here, no sample values.
2. **Read their samples.** Each series keeps its samples together, in time order, so reading one is a single sweep from first to last. Series that didn't match are never touched.

One lookup and a few series reads, however thick the notebook gets.

::remark-box
"Index" is a generic term here: a lookup that tells you where to find things, like the one at the back of a book.
::

::details-box
---
:summary: In database terms
---

The flat list is a table with one row per sample: time, metric name, labels, value.
In a **relational database** without an index, `WHERE roast = 'dark'` is a full scan of that table.
Add an index on the labels and finding the rows gets quick, but the rows of one series are still scattered across the table, so reading a series means jumping around instead of one sweep.

A **columnar database** stores each attribute as its own column, so the `roast` column can be scanned cheaply to find the matching rows.
Reading a series still isn't a sweep, though: inside the `value` column, one series' samples are interleaved with every other series' from the same moment.

Both fix it the same way a monitoring system does: give each series an identifier, sort the samples by series and time, and keep a separate lookup from label values to identifiers.
ClickHouse's `TimeSeries` engine, built for Prometheus data, is exactly that: a `samples` table ordered by `(id, timestamp)` and a `tags` table mapping metric name and labels to `id`.
A time series database is what you get when those two decisions are built in instead of designed by hand.
::

Selecting a few series and reading only their samples is what makes querying metrics cheap.

However, there is a catch: every distinct combination of metric name and label set is its own series.
How many series do your labels create?
