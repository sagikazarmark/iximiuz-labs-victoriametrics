---
kind: unit

title: Counters

name: counters
---

A **counter** represents a cumulative value. It can count events, such as sales, or accumulate an amount,
such as the revenue from today's sales or the grams of coffee beans ground.

It only increases or stays unchanged: between two samples, the value either grew or stayed where it was.

**Why write down the total?**

Every observation, you copy the running total into the notebook, not the number of sales since you last looked.
Here is the latte count over one hour:

| Time | `coffees_sold_total` with `drink="latte"` | What happened since the preceding sample |
|---|---:|---|
| 10:45 | 20 | First sample |
| 11:00 | 24 | 4 sales |
| 11:15 | 29 | 5 sales |
| 11:30 | 36 | 7 sales |
| 11:45 | 41 | 5 sales |

The total itself is rarely the question: 41 lattes since opening says nothing about the lunch rush.
The answers are in the differences.
How many lattes in the last hour? `41 - 20`, so 21.
Between 11:00 and 11:30? `36 - 24`, so 12.

Now suppose you were busy at the counter at 11:15 and never wrote that line.
`36 - 24` still says 12. Nothing was lost.
Had you been writing down "5 since I last looked" instead of the total, the skipped observation would have taken five sales with it.

**A running total forgives a missed sample.** That's why counters accumulate.

| Calculation | Result | Verdict |
|---|---:|---|
| Latest sample | `41` | Lattes sold since opening |
| Difference between two samples: `41 - 20` | `21` | Lattes sold in the hour |
| Average of the samples: `150 / 5` | `30` | Meaningless |
| Sum of the samples | `150` | Meaningless |

**Starting over**

Tuesday, 08:30. You want to know how many lattes you sold since this time yesterday, so you flip back a page:

| Time | `coffees_sold_total` with `drink="latte"` | What happened since the preceding sample |
|---|---:|---|
| Mon 17:15 | 52 | First sample |
| Mon 17:30 | 55 | 3 sales |
| Mon 17:45 | 58 | 3 sales |
| Tue 08:15 | 2 | The shop opened with a fresh count, then 2 sales |
| Tue 08:30 | 6 | 4 sales |

`6 - 52` is `-46`. The shop did not unsell 46 lattes.

You know exactly what happened: the count is lattes sold since the shop opened, so every morning starts at zero.
The drop from `58` to `2` is a **counter reset**. After it, the value counts sales since Tuesday's opening.

A value that only goes up can't drop on its own, so a drop can only mean the count started over.
That gives you a rule: **after a drop, the sample itself is the increase since the reset**, because the new count started from zero.
Everywhere else, the increase is the difference between two samples, as usual.

| Calculation | Result | Verdict |
|---|---:|---|
| Last minus first: `6 - 52` | `-46` | The shop did not unsell 46 lattes |
| Sum of the per-sample changes: `3 + 3 + 2 + 4` | `12` | Reset-aware: at least 12 lattes were sold |

::image-box
---
:src: __static__/counter-reset.svg?v={{ now | unixEpoch }}
:alt: 'Recorded latte counts of 52, 55, and 58 on Monday, an unobserved interval before closing, a reset to zero at Tuesday opening, then samples of 2 and 6. The recoverable increases are 3, 3, 2, and 4; any additional sales before the reset are unknown. The reset is an event, not a recorded sample.'
---

Tuesday's count cannot recover unobserved sales before Monday's closing
::

More frequent observations shrink that hole. Nothing closes it.

You knew why the number dropped because you know the shop.
A monitoring system doesn't know what a shop is.
The samples carry a time, not the rule that opening zeroes the count, so the drop is the only signal it gets.
And it's a fragile one: had Tuesday's first observation come late enough for the count to pass `58`, there would be no drop,
and the reset would go unnoticed.

::remark-box
You could carry Monday's total into Tuesday if you wanted to.
A program can't carry anything across a restart: the count lived in its memory, and that memory is gone.

So an application "opens" every time it starts, and that happens on every:

- deploy (a new version of the application replaces the running one)
- crash (the program dies and gets restarted)
- reboot of the machine it runs on

Every counter you will query has reset more than once, and never at 08:00.
::

Counters answer how much has happened. The next questions concern what is true now.
