# Master Concurrent Interview

Source: https://algorithmxlr8.io/concurrency/introduction-to-concurrency

## 01. Concurrency Fundamentals

Start with the core concepts before going into language-specific implementation.

- [Introduction to Concurrency](01%20-%20Concurrency%20Fundamentals/01%20-%20Introduction%20to%20Concurrency.md)
- [Concurrency vs. Parallelism](01%20-%20Concurrency%20Fundamentals/02%20-%20Concurrency%20vs.%20Parallelism.md)
- [Processes vs. Threads](01%20-%20Concurrency%20Fundamentals/03%20-%20Processes%20vs.%20Threads.md)
- [Thread Lifecycle and States](01%20-%20Concurrency%20Fundamentals/04%20-%20Thread%20Lifecycle%20and%20States.md)
- [Race Conditions and Critical Sections](01%20-%20Concurrency%20Fundamentals/05%20-%20Race%20Conditions%20and%20Critical%20Sections.md)
- [Concurrency Models](01%20-%20Concurrency%20Fundamentals/06%20-%20Concurrency%20Models.md)

## 02. Language-Specific Concurrency


## 03. Synchronization Primitives

Learn the tools used to coordinate concurrent execution.

- [Mutex / Mutual Exclusion](03%20-%20Synchronization%20Primitives/01%20-%20Mutex%20-%20Mutual%20Exclusion.md)
- [Semaphores](03%20-%20Synchronization%20Primitives/02%20-%20Semaphores.md)
- [Condition Variables](03%20-%20Synchronization%20Primitives/03%20-%20Condition%20Variables.md)
- [Read-Write Locks](03%20-%20Synchronization%20Primitives/04%20-%20Read-Write%20Locks.md)
- [Barriers and Latches](03%20-%20Synchronization%20Primitives/05%20-%20Barriers%20and%20Latches.md)
- [Synchronization Exercises](03%20-%20Synchronization%20Primitives/06%20-%20Synchronization%20Exercises.md)

## 04. Concurrency Challenges

Understand the problems that occur when multiple threads execute simultaneously.

- [Deadlock](04%20-%20Concurrency%20Challenges/01%20-%20Deadlock.md)
- [Livelock](04%20-%20Concurrency%20Challenges/02%20-%20Livelock.md)
- [Starvation](04%20-%20Concurrency%20Challenges/03%20-%20Starvation.md)
- [Lost Signal / Wakeup](04%20-%20Concurrency%20Challenges/04%20-%20Lost%20Signal%20-%20Wakeup.md)
- [Spurious Wakeup](04%20-%20Concurrency%20Challenges/05%20-%20Spurious%20Wakeup.md)
- [Thread Leakage](04%20-%20Concurrency%20Challenges/06%20-%20Thread%20Leakage.md)
- [Priority Inversion](04%20-%20Concurrency%20Challenges/07%20-%20Priority%20Inversion.md)
- [Concurrency Challenge Exercises](04%20-%20Concurrency%20Challenges/08%20-%20Concurrency%20Challenge%20Exercises.md)

## 05. Locking Strategies

Learn how to design locks effectively and avoid unnecessary contention.

- [Coarse-Grained vs. Fine-Grained Locking](05%20-%20Locking%20Strategies/01%20-%20Coarse-Grained%20vs.%20Fine-Grained%20Locking.md)
- [Reentrant Locks](05%20-%20Locking%20Strategies/02%20-%20Reentrant%20Locks.md)
- [Try-Lock and Timed Locking](05%20-%20Locking%20Strategies/03%20-%20Try-Lock%20and%20Timed%20Locking.md)
- [Optimistic vs. Pessimistic Locking](05%20-%20Locking%20Strategies/04%20-%20Optimistic%20vs.%20Pessimistic%20Locking.md)
- [Two-Phase Locking](05%20-%20Locking%20Strategies/05%20-%20Two-Phase%20Locking.md)
- [Locking Strategy Exercises](05%20-%20Locking%20Strategies/06%20-%20Locking%20Strategy%20Exercises.md)

## 06. Lock-Free Programming

Move beyond traditional locks and understand atomic, lock-free techniques.

- [Compare-And-Swap (CAS)](06%20-%20Lock-Free%20Programming/01%20-%20Compare-And-Swap%20(CAS).md)
- [Atomic Operations](06%20-%20Lock-Free%20Programming/02%20-%20Atomic%20Operations.md)
- [Lock-Free Programming Exercises](06%20-%20Lock-Free%20Programming/03%20-%20Lock-Free%20Programming%20Exercises.md)

## 07. Concurrency Patterns

Learn reusable patterns for solving real-world concurrency problems.

- [Signaling Pattern](07%20-%20Concurrency%20Patterns/01%20-%20Signaling%20Pattern.md)
- [Thread Pool Pattern](07%20-%20Concurrency%20Patterns/02%20-%20Thread%20Pool%20Pattern.md)
- [Producer-Consumer Pattern](07%20-%20Concurrency%20Patterns/03%20-%20Producer-Consumer%20Pattern.md)
- [Reader-Writer Pattern](07%20-%20Concurrency%20Patterns/04%20-%20Reader-Writer%20Pattern.md)
- [Future/Promise Pattern](07%20-%20Concurrency%20Patterns/05%20-%20Future-Promise%20Pattern.md)
- [Fork-Join Pattern](07%20-%20Concurrency%20Patterns/06%20-%20Fork-Join%20Pattern.md)
- [Double-Checked Locking Pattern](07%20-%20Concurrency%20Patterns/07%20-%20Double-Checked%20Locking%20Pattern.md)
- [Concurrency Pattern Exercises](07%20-%20Concurrency%20Patterns/08%20-%20Concurrency%20Pattern%20Exercises.md)

## 08. Interview Problems

Practice classic problems that test your understanding of synchronization.


## 09. Concurrency Design Problems

Apply concurrency concepts to real-world system design scenarios.

- [Design a Thread-Safe Cache with TTL](09%20-%20Concurrency%20Design%20Problems/01%20-%20Design%20a%20Thread-Safe%20Cache%20with%20TTL.md)
- [Design a Thread-Safe Rate Limiter](09%20-%20Concurrency%20Design%20Problems/02%20-%20Design%20a%20Thread-Safe%20Rate%20Limiter.md)
- [Design a Deferred Callback Executor](09%20-%20Concurrency%20Design%20Problems/03%20-%20Design%20a%20Deferred%20Callback%20Executor.md)
- [Design a Ticket Booking System](09%20-%20Concurrency%20Design%20Problems/04%20-%20Design%20a%20Ticket%20Booking%20System.md)
- [Design a Multithreaded Web Crawler](09%20-%20Concurrency%20Design%20Problems/05%20-%20Design%20a%20Multithreaded%20Web%20Crawler.md)
- [Design a Multithreaded Pub-Sub System](09%20-%20Concurrency%20Design%20Problems/06%20-%20Design%20a%20Multithreaded%20Pub-Sub%20System.md)
- [Design a Task Scheduler with Dependencies](09%20-%20Concurrency%20Design%20Problems/07%20-%20Design%20a%20Task%20Scheduler%20with%20Dependencies.md)
- [Concurrency Design Exercises](09%20-%20Concurrency%20Design%20Problems/08%20-%20Concurrency%20Design%20Exercises.md)

## 10. Concurrent Data Structures

Understand how commonly used data structures can be made safe for concurrent access.

- [Design Concurrent HashMap](10%20-%20Concurrent%20Data%20Structures/01%20-%20Design%20Concurrent%20HashMap.md)
- [Design Thread-Safe Blocking Queue](10%20-%20Concurrent%20Data%20Structures/02%20-%20Design%20Thread-Safe%20Blocking%20Queue.md)
- [Design Concurrent Bloom Filter](10%20-%20Concurrent%20Data%20Structures/03%20-%20Design%20Concurrent%20Bloom%20Filter.md)
- [Design Lock-Free Queue](10%20-%20Concurrent%20Data%20Structures/04%20-%20Design%20Lock-Free%20Queue.md)
- [Design Concurrent Priority Queue](10%20-%20Concurrent%20Data%20Structures/05%20-%20Design%20Concurrent%20Priority%20Queue.md)
- [Design Thread-Safe Trie](10%20-%20Concurrent%20Data%20Structures/06%20-%20Design%20Thread-Safe%20Trie.md)
- [Concurrent Data Structure Exercises](10%20-%20Concurrent%20Data%20Structures/07%20-%20Concurrent%20Data%20Structure%20Exercises.md)

## 11. Multi-Threaded Algorithms

Finally, apply concurrency concepts to algorithmic problems.

- [Multi-Threaded Merge Sort](11%20-%20Multi-Threaded%20Algorithms/01%20-%20Multi-Threaded%20Merge%20Sort.md)
- [Multi-Threaded Word Frequency Counter](11%20-%20Multi-Threaded%20Algorithms/02%20-%20Multi-Threaded%20Word%20Frequency%20Counter.md)
- [Concurrent BFS / DFS Graph Traversal](11%20-%20Multi-Threaded%20Algorithms/03%20-%20Concurrent%20BFS%20-%20DFS%20Graph%20Traversal.md)
- [Multi-Threaded Algorithm Exercises](11%20-%20Multi-Threaded%20Algorithms/04%20-%20Multi-Threaded%20Algorithm%20Exercises.md)

## More pages (not listed in the site menu)

- [C++ Memory Model](More%20pages/001%20-%20C++%20Memory%20Model.md)
- [Creating Threads](More%20pages/002%20-%20Creating%20Threads.md)
- [RAII for Concurrency](More%20pages/003%20-%20RAII%20for%20Concurrency.md)
- [std::async, std::future, and std::promise](More%20pages/004%20-%20std--async,%20std--future,%20and%20std--promise.md)
- [std::atomic and Memory Orders](More%20pages/005%20-%20std--atomic%20and%20Memory%20Orders.md)
- [Async/Await Internals](More%20pages/006%20-%20Async-Await%20Internals.md)
- [Channels and Dataflow](More%20pages/007%20-%20Channels%20and%20Dataflow.md)
- [Creating Threads](More%20pages/008%20-%20Creating%20Threads.md)
- [C# Memory Model](More%20pages/009%20-%20C#%20Memory%20Model.md)
- [lock, Monitor, and Synchronization](More%20pages/010%20-%20lock,%20Monitor,%20and%20Synchronization.md)
- [Task Parallel Library (TPL)](More%20pages/011%20-%20Task%20Parallel%20Library%20(TPL).md)
- [Channels Fundamentals](More%20pages/012%20-%20Channels%20Fundamentals.md)
- [Creating Goroutines](More%20pages/013%20-%20Creating%20Goroutines.md)
- [Go Memory Model](More%20pages/014%20-%20Go%20Memory%20Model.md)
- [Goroutines and Scheduler](More%20pages/015%20-%20Goroutines%20and%20Scheduler.md)
- [sync Package](More%20pages/016%20-%20sync%20Package.md)
- [CompletableFuture and Async Programming](More%20pages/017%20-%20CompletableFuture%20and%20Async%20Programming.md)
- [Creating Threads](More%20pages/018%20-%20Creating%20Threads.md)
- [Java Memory Model](More%20pages/019%20-%20Java%20Memory%20Model.md)
- [java.util.concurrent Package](More%20pages/020%20-%20java.util.concurrent%20Package.md)
- [synchronized vs. ReentrantLock](More%20pages/021%20-%20synchronized%20vs.%20ReentrantLock.md)
- [Virtual Threads](More%20pages/022%20-%20Virtual%20Threads.md)
- [asyncio Fundamentals](More%20pages/023%20-%20asyncio%20Fundamentals.md)
- [concurrent.futures Module](More%20pages/024%20-%20concurrent.futures%20Module.md)
- [Creating Threads](More%20pages/025%20-%20Creating%20Threads.md)
- [Global Interpreter Lock (GIL)](More%20pages/026%20-%20Global%20Interpreter%20Lock%20(GIL).md)
- [Threading vs. Multiprocessing](More%20pages/027%20-%20Threading%20vs.%20Multiprocessing.md)
- [Bounded Buffer](More%20pages/028%20-%20Bounded%20Buffer.md)
- [Building H₂O Molecule](More%20pages/029%20-%20Building%20H%E2%82%82O%20Molecule.md)
- [Cigarette Smokers Problem](More%20pages/030%20-%20Cigarette%20Smokers%20Problem.md)
- [Dining Philosophers](More%20pages/031%20-%20Dining%20Philosophers.md)
- [Multithreaded Fizz Buzz](More%20pages/032%20-%20Multithreaded%20Fizz%20Buzz.md)
- [Print Foo Bar Alternately](More%20pages/033%20-%20Print%20Foo%20Bar%20Alternately.md)
- [Print Zero Even Odd](More%20pages/034%20-%20Print%20Zero%20Even%20Odd.md)
- [Readers-Writers Problem](More%20pages/035%20-%20Readers-Writers%20Problem.md)
- [Santa Claus Problem](More%20pages/036%20-%20Santa%20Claus%20Problem.md)
- [Sleeping Barber](More%20pages/037%20-%20Sleeping%20Barber.md)
- [Synchronization Problem Exercises](More%20pages/038%20-%20Synchronization%20Problem%20Exercises.md)
- [Unisex Bathroom](More%20pages/039%20-%20Unisex%20Bathroom.md)

