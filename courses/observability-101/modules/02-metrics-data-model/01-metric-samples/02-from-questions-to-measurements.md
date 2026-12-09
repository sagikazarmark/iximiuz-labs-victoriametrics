---
kind: unit

title: From Questions to Measurements

name: from-questions-to-measurements
---

There are dozens of things you could observe in a coffee shop, and many of them can be turned into numbers.
But which numbers actually help you understand what's going on?

A number is useful when it helps you answer a question or make a decision.

Suppose you want to plan your coffee bean orders: when to order, how much, and which kind.
For that, you need to know how demand changes over a day, a week, or a month.

So the first question you could ask is:

**How do coffee sales change over a day, a week, or a month?**

Once the question is clear, you can pick an **observable quantity**: something you can count or measure to answer it.
For this question, the observable quantity is **coffees sold**.

::remark-box
Let's pretend for a moment that every type of coffee needs the same amount of beans,
so the amount of beans you need is proportional to the number of coffees sold.
::

::details-box
---
:summary: Why not measure the remaining coffee beans?
---

That number tells a similar story, but it's harder to read.
The amount of beans on the shelf goes down with every coffee and jumps back up with every delivery.
To work out how many coffees you sold, you'd have to subtract every delivery first.

The number of coffees sold only ever goes up.
The difference between any two readings is exactly the number of coffees sold in between, no bookkeeping required.
::

Recording coffee sales over time reveals daily, weekly, and monthly patterns.
You can use those patterns to estimate future demand and order beans based on evidence instead of guesswork.

::image-box
---
:src: __static__/coffee-sales-over-time.svg?v={{ now | unixEpoch }}
:alt: 'Coffee sales plotted over a day, a week, and a month'
---

Coffee sales plotted over a day, a week, and a month
::

Now imagine you had started by writing down random things about the shop instead:

- the number of customers in the shop
- water consumption
- noise level
- anything else you can think of

Weeks later, you ask the bean question and none of that data helps.
You can't answer the question, and you spent a lot of time writing down numbers you don't need.

**As a rule of thumb: start with the question, not the data.**

::remark-box
In real life, this is less of a problem: monitoring systems collect many measurements by default, without any work on your part.
As you'll see later in the course, storing metrics is relatively cheap, and those extra numbers may come in handy one day.

What matters is that you collect the right information for the questions you actually have.
::
