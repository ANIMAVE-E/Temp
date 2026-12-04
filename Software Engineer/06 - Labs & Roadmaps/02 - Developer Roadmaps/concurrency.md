# Concurrency and Multithreading

*skill roadmap* · about 50 hours · Computer Science

> Threads, locks, atomics, patterns and classic concurrency interview problems

Source: https://roadmap.algorithmxlr8.io/concurrency

Concurrency is about doing many things at once safely. Threads, locks, atomics and async code power every fast server, and race conditions and deadlocks are some of the hardest bugs to find.
This roadmap follows the AlgorithmXlr8 Concurrency course from fundamentals and primitives to patterns, interview problems and lock free code, with tracks for Java, C++, Python, Go and C#. Every topic opens its lesson.

## 1. Concurrency Fundamentals

### Overview *(rec)*

Start with the core concepts before going into language-specific implementation.

Lesson: https://algorithmxlr8.io/concurrency/introduction-to-concurrency

- *article*: [Concurrency (computer science)](https://en.wikipedia.org/wiki/Concurrency_(computer_science))

### Concurrency vs. Parallelism

Concurrency is about dealing with multiple tasks at once, while parallelism is about executing multiple tasks at the exact same instant on.

Lesson: https://algorithmxlr8.io/concurrency/concurrency-vs-parallelism

### Processes vs. Threads

A process is an independent execution unit with its own memory space, while a thread is a lightweight execution unit that shares memory.

Lesson: https://algorithmxlr8.io/concurrency/processes-vs-threads

### Thread Lifecycle and States

A thread moves through states such as new, runnable, blocked, waiting, timed waiting, and terminated during its execution.

Lesson: https://algorithmxlr8.io/concurrency/thread-lifecycle-and-states

### Race Conditions and Critical Sections

A race condition occurs when multiple threads access shared data concurrently and the outcome depends on the order of execution, and a.

Lesson: https://algorithmxlr8.io/concurrency/race-conditions-and-critical-sections

### Concurrency Models

Concurrency models such as shared memory, message passing, and actor-based systems describe different ways threads or processes coordinate.

Lesson: https://algorithmxlr8.io/concurrency/concurrency-models

## 2. Java Concurrency

### Overview *(rec)*

Threads, memory model and async tools in Java.

Lesson: https://algorithmxlr8.io/concurrency/java-creating-threads

### Java Memory Model

The Java Memory Model defines how threads interact through memory and specifies the rules for visibility and ordering of variable updates.

Lesson: https://algorithmxlr8.io/concurrency/java-java-memory-model

### synchronized vs. ReentrantLock

The synchronized keyword provides implicit locking with automatic release, while ReentrantLock offers explicit locking with additional.

Lesson: https://algorithmxlr8.io/concurrency/java-synchronized-vs-reentrantlock

### java.util.concurrent Package

The java.util.concurrent package provides high-level concurrency utilities such as thread pools, concurrent collections, and synchronizers.

Lesson: https://algorithmxlr8.io/concurrency/java-javautilconcurrent-package

### Virtual Threads

Virtual threads are lightweight threads managed by the JVM that allow a program to run large numbers of concurrent tasks without the.

Lesson: https://algorithmxlr8.io/concurrency/java-virtual-threads

### CompletableFuture and async

CompletableFuture lets developers write non-blocking asynchronous code by chaining computations that complete at a later time.

Lesson: https://algorithmxlr8.io/concurrency/java-completablefuture-and-async-programming

## 3. Python Concurrency

### Overview *(rec)*

Threads, memory model and async tools in Python.

Lesson: https://algorithmxlr8.io/concurrency/python-creating-threads

### Global Interpreter Lock (GIL)

The GIL is a mutex in CPython that allows only one thread to execute Python bytecode at a time, limiting true parallelism for CPU-bound.

Lesson: https://algorithmxlr8.io/concurrency/python-global-interpreter-lock-gil

### Threading vs. Multiprocessing

Threading is suited for I/O-bound tasks sharing memory, while multiprocessing runs separate processes with their own memory to achieve true.

Lesson: https://algorithmxlr8.io/concurrency/python-threading-vs-multiprocessing

### asyncio Fundamentals

asyncio provides a single-threaded cooperative concurrency model built around an event loop, coroutines, and async/await syntax.

Lesson: https://algorithmxlr8.io/concurrency/python-asyncio-fundamentals

### concurrent.futures Module

The concurrent.futures module offers a high-level interface for running callables asynchronously using thread or process pools.

Lesson: https://algorithmxlr8.io/concurrency/python-concurrentfutures-module

## 4. C++ Concurrency

### Overview *(rec)*

Threads, memory model and async tools in C++.

Lesson: https://algorithmxlr8.io/concurrency/cpp-creating-threads

### C++ Memory Model

The C++ memory model defines the rules for how threads observe reads and writes to shared memory, including happens-before relationships.

Lesson: https://algorithmxlr8.io/concurrency/cpp-cpp-memory-model

### std atomic and Memory Orders

std atomic provides lock-free operations on shared variables, and memory orders control the visibility and ordering guarantees of those.

Lesson: https://algorithmxlr8.io/concurrency/cpp-std-atomic-and-memory-orders

### RAII for Concurrency

RAII wraps locks in objects like std lock_guard and std unique_lock so that mutexes are automatically released when the scope ends.

Lesson: https://algorithmxlr8.io/concurrency/cpp-raii-for-concurrency

### std async, future and promise

std async launches a task that may run asynchronously and returns a std future, while std promise lets a producer thread set a value for.

Lesson: https://algorithmxlr8.io/concurrency/cpp-std-async-std-future-and-std-promise

## 5. C# Concurrency

### Overview *(rec)*

Threads, memory model and async tools in C#.

Lesson: https://algorithmxlr8.io/concurrency/csharp-creating-threads

### C# Memory Model

The C# memory model, backed by the .NET runtime, defines rules for how memory writes made by one thread become visible to other threads.

Lesson: https://algorithmxlr8.io/concurrency/csharp-csharp-memory-model

### lock, Monitor, and Synchronization

The lock statement is syntactic sugar over the Monitor class, which provides mutual exclusion so only one thread executes a protected block.

Lesson: https://algorithmxlr8.io/concurrency/csharp-lock-monitor-and-synchronization

### Task Parallel Library (TPL)

The Task Parallel Library provides abstractions like Task and Parallel for writing scalable concurrent and parallel code in .NET.

Lesson: https://algorithmxlr8.io/concurrency/csharp-task-parallel-library-tpl

### Async/Await Internals

The async and await keywords compile down to a state machine that suspends and resumes execution around asynchronous operations without.

Lesson: https://algorithmxlr8.io/concurrency/csharp-asyncawait-internals

### Channels and Dataflow

System.Threading.Channels and TPL Dataflow provide producer-consumer pipelines for passing data between concurrent components safely.

Lesson: https://algorithmxlr8.io/concurrency/csharp-channels-and-dataflow

## 6. Go Concurrency

### Overview *(rec)*

Threads, memory model and async tools in Go.

Lesson: https://algorithmxlr8.io/concurrency/go-creating-goroutines

### Go Memory Model

The Go memory model specifies the conditions under which reads of a variable in one goroutine can be guaranteed to observe writes from.

Lesson: https://algorithmxlr8.io/concurrency/go-go-memory-model

### Goroutines and Scheduler

The Go scheduler multiplexes many goroutines onto a smaller number of OS threads using an M:N scheduling model.

Lesson: https://algorithmxlr8.io/concurrency/go-goroutines-and-scheduler

### Channels Fundamentals

Channels are typed conduits that let goroutines send and receive values, providing synchronization along with communication.

Lesson: https://algorithmxlr8.io/concurrency/go-channels-fundamentals

### sync Package

The sync package provides primitives like Mutex, RWMutex, WaitGroup, and Once for coordinating goroutines outside of channels.

Lesson: https://algorithmxlr8.io/concurrency/go-sync-package

## 7. Synchronization Primitives

### Overview *(rec)*

Learn the tools used to coordinate concurrent execution.

Lesson: https://algorithmxlr8.io/concurrency/mutex-mutual-exclusion

- *article*: [Lock (computer science)](https://en.wikipedia.org/wiki/Lock_(computer_science))

### Semaphores

A semaphore maintains a count that controls how many threads may access a limited resource concurrently.

Lesson: https://algorithmxlr8.io/concurrency/semaphores

### Condition Variables

A condition variable lets a thread wait until another thread signals that a particular condition has become true, releasing the associated.

Lesson: https://algorithmxlr8.io/concurrency/condition-variables

### Read-Write Locks

A read-write lock allows multiple readers to access a resource concurrently but requires exclusive access for a single writer.

Lesson: https://algorithmxlr8.io/concurrency/read-write-locks

### Barriers and Latches

A barrier makes a group of threads wait until all of them reach a common point, while a latch lets threads wait until a set of operations.

Lesson: https://algorithmxlr8.io/concurrency/barriers-and-latches

### Synchronization Exercises

Practice problems that apply mutexes, semaphores, condition variables, and other synchronization primitives together.

Lesson: https://algorithmxlr8.io/concurrency/synchronization-exercises

## 8. Concurrency Challenges

### Overview *(rec)*

Understand the problems that occur when multiple threads execute simultaneously.

Lesson: https://algorithmxlr8.io/concurrency/deadlock

- *article*: [Race condition](https://en.wikipedia.org/wiki/Race_condition)

### Livelock

A livelock occurs when threads keep changing state in response to each other without making any actual progress.

Lesson: https://algorithmxlr8.io/concurrency/livelock

### Starvation

Starvation occurs when a thread is perpetually denied access to a resource it needs because other threads keep getting priority.

Lesson: https://algorithmxlr8.io/concurrency/starvation

### Lost Signal / Wakeup

A lost wakeup happens when a thread sends a signal before another thread starts waiting for it, causing the waiting thread to miss the.

Lesson: https://algorithmxlr8.io/concurrency/lost-signal-wakeup

### Spurious Wakeup

A spurious wakeup occurs when a waiting thread wakes up without an actual signal having occurred, which is why waits should always be.

Lesson: https://algorithmxlr8.io/concurrency/spurious-wakeup

### Thread Leakage

Thread leakage happens when threads are created but never properly terminated or returned to a pool, gradually exhausting system resources.

Lesson: https://algorithmxlr8.io/concurrency/thread-leakage

### Priority Inversion

Priority inversion occurs when a lower-priority thread holds a lock needed by a higher-priority thread, letting medium-priority threads run.

Lesson: https://algorithmxlr8.io/concurrency/priority-inversion

### Concurrency Challenge Exercises

Practice problems that require identifying and fixing deadlocks, livelocks, starvation, and related concurrency issues.

Lesson: https://algorithmxlr8.io/concurrency/concurrency-challenge-exercises

## 9. Locking Strategies

### Overview *(rec)*

Learn how to design locks effectively and avoid unnecessary contention.

Lesson: https://algorithmxlr8.io/concurrency/coarse-grained-vs-fine-grained-locking

### Reentrant Locks

A reentrant lock allows the thread that already holds it to acquire it again without deadlocking itself.

Lesson: https://algorithmxlr8.io/concurrency/reentrant-locks

### Try-Lock and Timed Locking

Try-lock and timed locking let a thread attempt to acquire a lock without blocking indefinitely, failing or timing out if it cannot be.

Lesson: https://algorithmxlr8.io/concurrency/try-lock-and-timed-locking

### Optimistic vs. Pessimistic Locking

Optimistic locking assumes conflicts are rare and validates changes at commit time, while pessimistic locking acquires a lock upfront to.

Lesson: https://algorithmxlr8.io/concurrency/optimistic-vs-pessimistic-locking

### Two-Phase Locking

Two-phase locking splits a transaction into a growing phase where locks are acquired and a shrinking phase where locks are released.

Lesson: https://algorithmxlr8.io/concurrency/two-phase-locking

### Locking Strategy Exercises

Practice problems that require choosing and applying the right locking strategy for a given concurrency scenario.

Lesson: https://algorithmxlr8.io/concurrency/locking-strategy-exercises

## 10. Lock Free Programming

### Overview *(rec)*

Move beyond traditional locks and understand atomic, lock-free techniques.

Lesson: https://algorithmxlr8.io/concurrency/compare-and-swap-cas

- *article*: [Non-blocking algorithm](https://en.wikipedia.org/wiki/Non-blocking_algorithm)

### Compare-And-Swap (CAS)

Compare-and-swap is an atomic instruction that updates a memory location only if it still holds an expected value, forming the basis of.

Lesson: https://algorithmxlr8.io/concurrency/compare-and-swap-cas

### Atomic Operations

Atomic operations complete as a single indivisible step, letting threads update shared variables safely without using locks.

Lesson: https://algorithmxlr8.io/concurrency/atomic-operations

### Lock-Free Programming Exercises

Practice problems that require building lock-free data structures or algorithms using atomic operations.

Lesson: https://algorithmxlr8.io/concurrency/lock-free-programming-exercises

## 11. Concurrency Patterns

### Overview *(rec)*

Learn reusable patterns for solving real-world concurrency problems.

Lesson: https://algorithmxlr8.io/concurrency/signaling-pattern

### Thread Pool Pattern

The thread pool pattern reuses a fixed set of worker threads to execute submitted tasks instead of creating a new thread per task.

Lesson: https://algorithmxlr8.io/concurrency/thread-pool-pattern

### Producer-Consumer Pattern

The producer-consumer pattern uses a shared buffer so producer threads can generate data while consumer threads process it independently.

Lesson: https://algorithmxlr8.io/concurrency/producer-consumer-pattern

### Reader-Writer Pattern

The reader-writer pattern allows multiple readers to access shared data concurrently while ensuring writers get exclusive access.

Lesson: https://algorithmxlr8.io/concurrency/reader-writer-pattern

### Future/Promise Pattern

The future/promise pattern lets a thread request a result that will be computed asynchronously and retrieved later.

Lesson: https://algorithmxlr8.io/concurrency/futurepromise-pattern

### Fork-Join Pattern

The fork-join pattern splits a task into smaller subtasks that run in parallel and then combines their results.

Lesson: https://algorithmxlr8.io/concurrency/fork-join-pattern

### Double-Checked Locking Pattern

Double-checked locking checks a condition twice, once without a lock and once with it, to avoid unnecessary synchronization overhead on.

Lesson: https://algorithmxlr8.io/concurrency/double-checked-locking-pattern

### Concurrency Pattern Exercises

Practice problems that require applying thread pool, producer-consumer, and other concurrency patterns.

Lesson: https://algorithmxlr8.io/concurrency/concurrency-pattern-exercises

## 12. Synchronization Problems

### Overview *(rec)*

Threads, memory model and async tools in Synchronization Problems.

Lesson: https://algorithmxlr8.io/concurrency/synchronization-problems-print-foo-bar-alternately

### Print Zero Even Odd

Three threads must coordinate to print zero, even, and odd numbers in the correct sequence.

Lesson: https://algorithmxlr8.io/concurrency/synchronization-problems-print-zero-even-odd

### Multithreaded Fizz Buzz

Four threads must cooperate to print numbers, fizz, buzz, and fizzbuzz in the correct order.

Lesson: https://algorithmxlr8.io/concurrency/synchronization-problems-multithreaded-fizz-buzz

### Building H₂O Molecule

Threads representing hydrogen and oxygen atoms must synchronize so that water molecules are formed in the correct two-to-one ratio.

Lesson: https://algorithmxlr8.io/concurrency/synchronization-problems-building-h2o-molecule

### Readers-Writers Problem

Multiple reader and writer threads must access shared data such that readers can share access but writers require exclusivity.

Lesson: https://algorithmxlr8.io/concurrency/synchronization-problems-readers-writers-problem

### Unisex Bathroom

Threads representing men and women must share a bathroom resource such that only one gender uses it at a time.

Lesson: https://algorithmxlr8.io/concurrency/synchronization-problems-unisex-bathroom

### Bounded Buffer

Producer and consumer threads must share a fixed-size buffer without producers overfilling it or consumers reading from an empty buffer.

Lesson: https://algorithmxlr8.io/concurrency/synchronization-problems-bounded-buffer

### Sleeping Barber

A barber thread sleeps when there are no customers and wakes up when one arrives, while customer threads wait if the barber is busy and the.

Lesson: https://algorithmxlr8.io/concurrency/synchronization-problems-sleeping-barber

### Dining Philosophers

Philosopher threads sitting at a table must acquire two shared forks to eat without causing a deadlock among all participants.

Lesson: https://algorithmxlr8.io/concurrency/synchronization-problems-dining-philosophers

### Cigarette Smokers Problem

An agent thread supplies ingredients and smoker threads with different fixed ingredients must synchronize to make and smoke a cigarette.

Lesson: https://algorithmxlr8.io/concurrency/synchronization-problems-cigarette-smokers-problem

### Santa Claus Problem

A Santa thread must coordinate with reindeer and elf threads so that he either delivers toys with all reindeer or helps a small group of.

Lesson: https://algorithmxlr8.io/concurrency/synchronization-problems-santa-claus-problem

### Synchronization Problem Exercises

Practice additional classic synchronization problems commonly asked in concurrency interviews.

Lesson: https://algorithmxlr8.io/concurrency/synchronization-problems-synchronization-problem-exercises

## 13. Concurrency Design Problems

### Overview *(rec)*

Apply concurrency concepts to real-world system design scenarios.

Lesson: https://algorithmxlr8.io/concurrency/design-a-thread-safe-cache-with-ttl

### Design a Thread-Safe Rate Limiter

Design a rate limiter that can be safely used by multiple threads to restrict the number of requests processed within a time window.

Lesson: https://algorithmxlr8.io/concurrency/design-a-thread-safe-rate-limiter

### Design a Deferred Callback Executor

Design a component that schedules callbacks to run after a delay while safely handling cancellation and concurrent scheduling.

Lesson: https://algorithmxlr8.io/concurrency/design-a-deferred-callback-executor

### Design a Ticket Booking System

Design a system that lets multiple threads book limited tickets concurrently without allowing overbooking.

Lesson: https://algorithmxlr8.io/concurrency/design-a-ticket-booking-system

### Design a Multithreaded Web Crawler

Design a crawler that uses multiple threads to fetch and process pages concurrently while avoiding duplicate visits.

Lesson: https://algorithmxlr8.io/concurrency/design-a-multithreaded-web-crawler

### Design a Multithreaded Pub-Sub System

Design a publish-subscribe system where multiple publisher and subscriber threads exchange messages safely through shared topics.

Lesson: https://algorithmxlr8.io/concurrency/design-a-multithreaded-pub-sub-system

### Task scheduler with dependencies

Design a scheduler that executes tasks concurrently while respecting dependency ordering between them.

Lesson: https://algorithmxlr8.io/concurrency/design-a-task-scheduler-with-dependencies

### Concurrency Design Exercises

Practice additional system design problems that require applying concurrency concepts end to end.

Lesson: https://algorithmxlr8.io/concurrency/concurrency-design-exercises

## 14. Concurrent Data Structures

### Overview *(rec)*

Understand how commonly used data structures can be made safe for concurrent access.

Lesson: https://algorithmxlr8.io/concurrency/design-concurrent-hashmap

### Design Thread-Safe Blocking Queue

Design a queue where threads block when trying to remove from an empty queue or insert into a full one.

Lesson: https://algorithmxlr8.io/concurrency/design-thread-safe-blocking-queue

### Design Concurrent Bloom Filter

Design a probabilistic set membership structure that supports safe concurrent inserts and lookups.

Lesson: https://algorithmxlr8.io/concurrency/design-concurrent-bloom-filter

### Design Lock-Free Queue

Design a queue that supports concurrent enqueue and dequeue operations using atomic operations instead of locks.

Lesson: https://algorithmxlr8.io/concurrency/design-lock-free-queue

### Design Concurrent Priority Queue

Design a priority queue that allows multiple threads to safely insert and remove the highest-priority element concurrently.

Lesson: https://algorithmxlr8.io/concurrency/design-concurrent-priority-queue

### Design Thread-Safe Trie

Design a trie data structure that supports safe concurrent insertion and lookup of strings.

Lesson: https://algorithmxlr8.io/concurrency/design-thread-safe-trie

### Concurrent Data Structure Exercises

Practice building and reasoning about additional thread-safe data structures.

Lesson: https://algorithmxlr8.io/concurrency/concurrent-data-structure-exercises

## 15. Multi-Threaded Algorithms

### Overview *(rec)*

Finally, apply concurrency concepts to algorithmic problems.

Lesson: https://algorithmxlr8.io/concurrency/multi-threaded-merge-sort

### Multi-Threaded Word Frequency Counter

A word frequency counter can be parallelized by having multiple threads count words in separate chunks of text and merging the counts.

Lesson: https://algorithmxlr8.io/concurrency/multi-threaded-word-frequency-counter

### Concurrent BFS / DFS Graph Traversal

Graph traversal algorithms like BFS and DFS can be parallelized by exploring independent branches of the graph on separate threads.

Lesson: https://algorithmxlr8.io/concurrency/concurrent-bfs-dfs-graph-traversal

### Multi-Threaded Algorithm Exercises

Practice additional algorithmic problems that require a multi-threaded implementation.

Lesson: https://algorithmxlr8.io/concurrency/multi-threaded-algorithm-exercises

## FAQ

**Is concurrency asked in interviews?**

Yes. Backend and systems interviews often include thread safety questions and classic problems like producer consumer, dining philosophers and bounded buffers.

**Which language should I learn concurrency in?**

Learn the ideas once, then the tools of your main language. The language tracks show how Java, C++, Python, Go and C# expose the same concepts.

**Do I need lock free programming?**

Only for performance critical code. Learn locks and higher level patterns first and treat lock free techniques as advanced.

**What should I study alongside this?**

Operating Systems for processes and scheduling, and Low Level Design for building thread safe classes.

## Related roadmaps

- [operating-systems](operating-systems.md)
- [low-level-design](low-level-design.md)
- [java](java.md)

**isNew:** true

