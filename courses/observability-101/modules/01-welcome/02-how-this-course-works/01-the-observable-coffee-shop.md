---
kind: unit

title: The Observable Coffee Shop

name: observable-coffee-shop
---

Observability has a vocabulary problem.
Explanations often use one production term to define another.
That makes it easy to memorize the words without building a useful model of the system.

When a concept feels abstract, this course starts with a simple example before moving to the technical one.
A coffee shop gives you a familiar system for building intuition.
Then the course maps the same idea to a realistic technical scenario.

### Why a coffee shop

A coffee shop and a production service both receive work and process it while more work arrives.
At the shop, customers arrive, place orders, wait for drinks, and sometimes receive the wrong one.
The shop owner can't watch every order at once, so they need measurements that reveal how the shop is doing.

The mapping looks like this:

| In the coffee shop                   | In a production service                            |
| ------------------------------------ | -------------------------------------------------- |
| Customers arriving over time         | Traffic reaching the service                       |
| A customer places an order           | A request reaches the application                  |
| Time from order to finished drink    | Request latency                                    |
| A spilled or incorrect drink         | An error                                           |
| Order tickets waiting to be prepared | Queue depth: the amount of unfinished work waiting |
| Drinks served per hour               | Throughput: the amount of work completed over time |
| "We're slow on oat-milk lattes"      | A breakdown by a recorded category                 |

The coffee shop gives you something concrete to picture.

It also demonstrates that observability as a concept isn't a technical one,
and you often need to think about it as such before applying it to a production service.

### Where the analogy stops

An analogy can explain what queue depth means.
It can't teach you how to collect that measurement from an application or query it from a metrics system.

The coffee shop is a model, not the implementation.
Once the idea is clear at the counter, the course maps it to technical examples where you'll work with real metric names, queries, and tools.

Some topics are technical from the start.
When the coffee shop doesn't make them clearer, the course skips the analogy and works directly with the technology.

The model gives you a starting prediction.
The next unit explains how the course turns that prediction into something you can test.
