# Concurrency Models

*Master Concurrent Interview › Concurrency Fundamentals*

Source: https://algorithmxlr8.io/concurrency/concurrency-models

*Imagine two teams building the exact same chat application without ever talking to each other. One team has every worker sit around a single shared whiteboard and each person walks up to erase and rewrite whatever line they need to change. The other team gives every worker their own private notebook and the only way information moves between people is by physically handing a written note to another person. Both teams eventually ship a working chat application and both teams are absolutely doing concurrency correctly. They simply chose two completely different concurrency models and that choice shaped every single design decision that followed it including how bugs show up and how the system behaves under heavy load. This topic is about naming those models precisely enough that you can recognize which one any given system or language is actually built around.*

---

## 1. What Is A Concurrency Model

A concurrency model is the underlying set of rules a system uses to let multiple independent pieces of work make progress at once and to let those pieces communicate and coordinate with each other.

Every threading library and every language runtime you will ever touch is built on top of one of a small handful of these models. Learning to recognize which model underlies a system you are working with tells you immediately which bugs are even possible and which tools actually solve them.

> 💡 **Definition**
> 
> A concurrency model is the set of rules that governs how independent units of work run at the same time and how those units share information with each other.

---

## 2. Why A Concurrency Model Matters

Two programs that both correctly handle ten thousand concurrent users can look nothing alike internally simply because they were built on different concurrency models. One might spin up a thread for every connection while another runs everything through a single loop that never blocks.

Picking the wrong model for a given workload is one of the most expensive mistakes a system can make early on since it tends to get baked into every layer above it and becomes extremely painful to unwind later.

---

## 3. The Shared Memory Model

In the shared memory model every thread reads and writes the same region of memory directly. Coordination happens through explicit synchronization tools such as locks and atomic operations that were covered in earlier topics.

![Three threads all reading and writing one shared memory region while a lock coordinates which thread is allowed to touch it at any given moment](../images/concurrency-models/1788692074119-835726636.png)

This is the model most programmers meet first because it maps directly onto how threads work at the operating system level in languages like Java and C plus plus. It is also the model responsible for the vast majority of the race condition and deadlock bugs covered earlier in this course.

---

## 4. Why Shared Memory Is Both Powerful And Dangerous

Shared memory is extremely fast because there is no copying involved. A thread simply reads whatever value already sits in memory and the change is visible to every other thread the moment the write completes and becomes visible.

That same directness is exactly what makes it dangerous. Nothing stops two threads from touching the same variable at the exact same instant unless the programmer remembers to add protection every single time and in every single place that variable is touched.

> **Practical Note**
> 
> Almost every concurrency bug covered so far in this course including lost updates and deadlocks is a shared memory problem specifically. Switching models entirely is one legitimate way to avoid that whole category of bug.

---

## 5. The Message Passing Model

In the message passing model independent units of work do not share memory at all. Instead each one owns its own private state and the only way to affect another unit is by sending it an explicit message through a channel or a queue.

![Two processes each owning their own private memory and communicating only by sending messages through a shared channel or queue rather than touching each other's memory directly](../images/concurrency-models/1788692075080-365406527.png)

Because nothing is shared there is nothing to race over. A unit of work can only be corrupted by mishandling a message it explicitly received which is a far smaller and far easier surface to reason about than an entire shared memory space.

---

## 6. Synchronous Versus Asynchronous Message Passing

Message passing systems differ in whether sending a message blocks the sender until the message is actually received. A synchronous send waits for a receiver to be ready before it returns while an asynchronous send simply drops the message into a queue and moves on immediately.

- Synchronous message passing guarantees the sender knows the message was received before continuing
- Asynchronous message passing lets the sender keep working immediately at the cost of not knowing exactly when delivery happens
- Most production message queues default to asynchronous delivery for throughput and add acknowledgment on top when a guarantee is needed

---

## 7. The Actor Model

The actor model is a specific and very popular flavor of message passing. Every actor is an independent unit that owns its own private state and processes messages from its own mailbox strictly one at a time.

![Three independent actors each with their own private state passing messages into each other's mailboxes rather than sharing any memory directly](../images/concurrency-models/1788692075810-380606283.png)

Because an actor only ever processes one message at a time from its own mailbox there is never a race condition inside a single actor's own state no matter how many other actors are sending it messages simultaneously.

> 💡 **Definition**
> 
> An actor is an independent unit of computation that owns its private state and communicates exclusively by sending and receiving messages through mailboxes.

---

## 8. Actors In Practice

Erlang built its entire runtime around the actor model decades ago specifically to support telecom systems that needed to keep running even when individual components crashed. Akka later brought the same idea to the Java virtual machine.

**scala**

```scala
val worker = system.actorOf(Props[OrderWorker])
worker ! PlaceOrder(orderId, items)
```

*An actor receiving a message asynchronously and processing it from its own private mailbox without any shared memory involved*

A crashed actor in this model can simply be restarted with fresh state by a supervising actor above it since no other actor ever depended on reaching directly into its memory in the first place.

---

## 9. Communicating Sequential Processes

Communicating sequential processes known as CSP is a closely related model where independent processes communicate only through explicit channels rather than mailboxes. Go builds its entire concurrency story directly on top of this idea.

![A sender goroutine and a receiver goroutine meeting at a channel which acts as the rendezvous point where the actual handoff of data happens](../images/concurrency-models/1788692076544-863750682.png)

**go**

```go
ch := make(chan int)
go func() {
    ch <- computeResult()
}()
result := <-ch
```

*A goroutine sending a value through a channel while another goroutine blocks until that value actually arrives*

The philosophy behind CSP is often summarized as sharing memory by communicating rather than communicating by sharing memory which is precisely the opposite instinct of the shared memory model covered earlier.

---

## 10. Comparing Shared Memory And Message Passing

Neither model is universally better since each one trades away a different set of problems in exchange for a different set of constraints.

| Aspect | Shared Memory | Message Passing |
|---|---|---|
| Communication | Threads read and write one common memory region directly | Independent units exchange explicit messages through channels or queues |
| Coordination Tool | Locks and other synchronization primitives protect shared state | The channel or queue operation itself provides the coordination |
| Typical Failure | Race conditions and deadlocks from unsynchronized shared state | Blocked sends or lost messages when a receiver never shows up |

---

## 11. The Event Driven Model

The event driven model runs everything on a single thread that continuously pulls the next event off a queue and runs its associated callback to completion before pulling the next one.

![A single event loop repeatedly pulling callbacks off an event queue and running each one to completion before returning to pull the next one](../images/concurrency-models/1788692077361-651460422.png)

Because only one callback ever runs at a time there is no race condition on program state at all. The tradeoff is that a single slow or blocking callback freezes the entire program since nothing else can run until it finishes.

---

## 12. Event Loops Versus Threads

An event driven system achieves concurrency without ever running two pieces of application code at the exact same instant. It interleaves many logically independent tasks on one thread rather than truly running them in parallel.

**javascript**

```javascript
setTimeout(() => console.log("first") , 0)
console.log("second")
```

*The second line always logs before the timeout callback because the event loop only checks the queue once the current script finishes running*

Node dot js and browser JavaScript are the most widely used examples of this model today and it is exactly why a single slow synchronous function in either environment can freeze the entire application including everything the user is looking at on screen.

---

## 13. The Data Parallel Model

The data parallel model runs the exact same operation across many independent pieces of data at once rather than running many different operations. A single instruction applied to an entire array is the classic example.

Graphics processors are built almost entirely around this model since rendering a frame means applying the same small set of calculations to millions of pixels that have no dependency on each other whatsoever.

---

## 14. The Dataflow Model

The dataflow model expresses a program as a graph of operations where each operation runs automatically the moment all of its required inputs become available rather than following an explicit sequence written by a programmer.

Spreadsheet formulas are a dataflow system nearly everyone has already used. Changing one cell automatically triggers every formula that depends on it in whatever order actually satisfies their dependencies.

---

## 15. Hybrid Systems In The Real World

Almost no serious production system commits to exactly one concurrency model for everything. A typical backend service often layers several of these ideas on top of each other at different levels of its architecture.

![An incoming request handled by a shared memory thread pool that hands work off through a queue to an independent worker that behaves like its own actor with private state](../images/concurrency-models/1788692078093-996406140.png)

A web server might use a shared memory thread pool internally while talking to background workers through an asynchronous message queue that behaves almost exactly like the actor model described earlier.

---

## 16. Choosing A Concurrency Model

The right model depends heavily on what the workload actually looks like rather than on which model happens to be trendy at the time.

- Reach for shared memory when threads genuinely need fast direct access to the exact same in memory data structure
- Reach for message passing or actors when independent components should be able to fail and restart without corrupting each other
- Reach for an event loop when most of the work is waiting on input or output rather than heavy computation
- Reach for data parallelism when the exact same operation truly needs to run across a large uniform collection of data

---

## 17. Real World Example Web Server Handling Requests

A classic thread per request web server assigns a fresh operating system thread to every incoming connection and relies entirely on the shared memory model for anything those threads need to coordinate on.

This design is simple to reason about but starts to struggle once connection counts climb into the tens of thousands since every thread carries real memory and scheduling overhead even while it sits idle waiting on a slow client.

---

## 18. Real World Example Distributed Message Queues

A payments system spanning several independent services almost never lets those services reach into each other's memory directly. Instead one service publishes an event and any interested service picks it up later from a durable queue.

This is message passing applied at the scale of an entire distributed system rather than inside a single process and it buys the same benefit seen earlier at the actor level. A crashed service can restart and simply resume reading from where it left off.

---

## 19. How Different Languages Default To Different Models

Java and C plus plus default to the shared memory model since their standard thread classes hand you raw threads that read and write the same memory unless you explicitly bring in a different concurrency tool.

Go defaults to communicating sequential processes through goroutines and channels while Erlang and Elixir default straight to the actor model as their primary and often only way of structuring concurrent work.

JavaScript defaults to a single threaded event loop everywhere it runs while newer additions like worker threads exist specifically for the rarer cases that genuinely need true parallel shared memory computation.

> **Coming Later**
> 
> Each of these language specific defaults gets its own dedicated deep dive later in this course including exactly how threads channels and the event loop are implemented under the hood.

---

## 20. Common Mistakes Engineers Make

- Assuming a language's default concurrency model is the only option it actually supports
- Mixing shared memory and message passing so loosely that neither model's guarantees actually hold anymore
- Blocking an event loop thread with heavy computation and wondering why the entire application froze
- Choosing the actor model for a problem that never needed independent failure isolation in the first place

---

## 21. Why Interviewers Test This

Interviewers bring this topic up to see whether a candidate can reason about tradeoffs at the architecture level rather than only knowing how to call a threading library correctly.

A strong answer names the model a given system already uses and explains what that choice buys and what it costs rather than jumping straight into unrelated implementation details.

---

## 22. How To Explain This Cleanly In An Interview

1. State that a concurrency model defines how independent work runs and how it communicates
2. Name shared memory message passing actors and event loops as the main models in common use
3. Explain that shared memory is fast but exposes every classic race condition and deadlock bug
4. Explain that message passing and actors trade some raw speed for much stronger isolation between components

---

## 23. Common Misconceptions

- Message passing does not eliminate concurrency bugs entirely since a badly designed protocol between components can still deadlock
- An event loop is not automatically faster than threads and instead simply trades parallelism for a total absence of shared state races
- The actor model is not unique to Erlang and is available today as a library or framework in most mainstream languages
- Choosing a concurrency model is an architectural decision and not something a single function call can retrofit later for free

---

## 24. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. What is the core difference between the shared memory model and the message passing model
2. Why can an actor never experience a race condition on its own private state
3. Why does a single blocking function call freeze an entire event driven application
4. Name one real system you have used and identify which concurrency model most likely powers it

> 💡 **Self Check**
> 
> If you can name the model behind a system just from how it behaves under load you have genuinely internalized this topic rather than only memorized its definitions.

---

## 25. Key Terminology Recap

- Shared memory lets threads read and write one common memory region directly through locks or atomic operations
- Message passing lets independent units communicate only through explicit channels or queues with no shared memory
- An actor is an independent unit that owns private state and processes messages one at a time from its own mailbox
- An event loop achieves concurrency on a single thread by running callbacks from a queue to completion one after another

---

## 26. Key Takeaway

1. Every concurrent system is built on top of one or more of a small handful of well known concurrency models
2. Shared memory is fast and direct but exposes every classic race condition and deadlock covered earlier in this course
3. Message passing and the actor model trade some raw speed for strong isolation between independent components
4. Real production systems frequently combine more than one of these models at different layers of their architecture
