# Operating Systems

*skill roadmap* · about 60 hours · Computer Science

> Processes, threads, scheduling, memory and file systems explained step by step

Source: https://roadmap.algorithmxlr8.io/operating-systems

An operating system manages the CPU, memory, storage and devices so programs can share one machine safely. Knowing how it works explains why code is slow, why threads deadlock and why a server runs out of memory.
This roadmap follows the AlgorithmXlr8 Operating Systems course from the basics to Linux internals. Every topic opens its lesson.

## 1. Operating System Basics

### Overview *(rec)*

What an operating system does and how it sits between your programs and the hardware.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/what-is-an-operating-system

- *article*: [Operating system](https://en.wikipedia.org/wiki/Operating_system)

### What is an Operating System?

The software layer that manages hardware and runs your programs.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/what-is-an-operating-system

### User Space vs Kernel Space

Why apps run with limited rights while the kernel has full control.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/user-space-vs-kernel-space

### System Calls

How a program asks the kernel to open files, start processes or send data.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/system-calls

### OS Architecture Overview

Monolithic, micro and hybrid kernels and how they differ.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/os-architecture-overview

### Boot Process Basics

What happens from power on until the login screen.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/boot-process-basics

### Functions of an Operating System

Process, memory, file and device management in one place.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/functions-of-an-operating-system

### Types of Operating Systems

Batch, time sharing, real time and distributed systems.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/types-of-operating-systems

### Kernel Basics

The core of the OS that schedules, allocates memory and handles devices.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/kernel-basics

## 2. Processes and Threads

### Overview *(rec)*

How the OS represents a running program and the threads inside it.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/what-is-a-process

- *article*: [Process (computing)](https://en.wikipedia.org/wiki/Process_(computing))

### What is a Process?

A program in execution with its own memory and resources.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/what-is-a-process

### Process Lifecycle

New, ready, running, waiting and terminated states.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/process-lifecycle

### Process control block

The record the kernel keeps for every process.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/process-control-block-pcb

### What is a Thread?

A unit of execution that shares memory with its process.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/what-is-a-thread

### Process vs Thread

When to use separate processes and when threads are enough.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/process-vs-thread

### User Threads vs Kernel Threads

Where threads are managed and what that means for blocking.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/user-threads-vs-kernel-threads

### Multithreading Basics

Running several threads inside one process.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/multithreading-basics

### Context Switching

Saving one task's state and loading another, and why it costs time.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/context-switching

## 3. CPU Scheduling

### Overview *(rec)*

How the OS decides which process gets the CPU next, and what each policy trades off.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/why-scheduling-is-needed

- *article*: [Scheduling (computing)](https://en.wikipedia.org/wiki/Scheduling_(computing))

### Why Scheduling is Needed

Many processes, few CPUs, so someone must decide who runs.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/why-scheduling-is-needed

### FCFS

First come, first served and the convoy effect.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/fcfs

### SJF & SRTF

Run the shortest job first for the best average waiting time.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/sjf-and-srtf

### Priority Scheduling

Run important work first and avoid starving the rest.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/priority-scheduling

### Round Robin

Give each process a fixed time slice in turn.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/round-robin

### Scheduling Tradeoffs

Throughput, latency and fairness pull in different directions.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/scheduling-tradeoffs

### Real world schedulers

How Linux and other real systems schedule work.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/real-world-scheduler-overview

### Preemptive vs non preemptive

Whether the OS can take the CPU away from a running task.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/preemptive-vs-non-preemptive

### Scheduling Metrics

Turnaround, waiting and response time explained.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/scheduling-metrics

## 4. Synchronization

### Overview *(rec)*

Coordinating threads that share data so results stay correct.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/race-conditions

- *article*: [Synchronization (computer science)](https://en.wikipedia.org/wiki/Synchronization_(computer_science))

### Race Conditions

Bugs that appear when threads touch shared data in the wrong order.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/race-conditions

### Critical Section Problem

The code that must never run in two threads at once.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/critical-section-problem

### Mutex

A lock that lets only one thread in at a time.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/mutex

### Semaphore

A counter that limits how many threads can enter.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/semaphore

### Monitor

A language level construct that bundles a lock with its data.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/monitor

### Producer Consumer Problem

Coordinating threads that fill and drain a shared buffer.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/producer-consumer-problem

### Readers Writers Problem

Many readers or one writer, without starving either.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/readers-writers-problem

### Deadlock Basics

How careless locking leaves threads waiting forever.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/deadlock-basics

### Mutual Exclusion

The guarantee that only one thread uses a resource at a time.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/mutual-exclusion

### Condition Variables

Let threads sleep until a condition becomes true.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/condition-variables

### Spinlock

A lock that busy waits instead of sleeping.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/spinlock

### Dining Philosophers Problem

The classic puzzle about sharing resources without deadlock.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/dining-philosophers-problem

## 5. Deadlocks

### Overview *(rec)*

When processes wait on each other forever, and how to prevent, avoid or recover from it.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/what-is-deadlock

- *article*: [Deadlock (computer science)](https://en.wikipedia.org/wiki/Deadlock_(computer_science))

### What is Deadlock?

A set of processes each waiting on another in the set.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/what-is-deadlock

### Four Necessary Conditions

Mutual exclusion, hold and wait, no preemption and circular wait.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/four-necessary-conditions

### Deadlock Prevention

Break one of the four conditions so deadlock cannot happen.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/deadlock-prevention

### Deadlock Avoidance

Grant requests only when the system stays in a safe state.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/deadlock-avoidance

### Banker's Algorithm

The classic algorithm for staying in a safe state.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/bankers-algorithm

### Detection & Recovery

Let deadlocks happen, find them and break them.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/detection-and-recovery

### Deadlock interview questions

Deadlock questions interviewers ask most often.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/deadlock-interview-questions

### Resource Allocation Graph

Draw processes and resources to spot cycles.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/resource-allocation-graph

## 6. Concurrency and Parallelism

### Overview *(rec)*

Running work at the same time, correctly and efficiently.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/concurrency-vs-parallelism

### Concurrency vs Parallelism

Dealing with many things versus doing many things at once.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/concurrency-vs-parallelism

### Multithreading vs Multiprocessing

Shared memory threads or isolated processes.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/multithreading-vs-multiprocessing

### Thread Safety

Code that stays correct when many threads call it.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/thread-safety

### Thread Pools

Reuse a fixed set of threads for many tasks.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/thread-pools

## 7. Inter Process Communication

### Overview *(rec)*

The ways separate processes exchange data and coordinate.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/shared-memory-ipc

- *article*: [Inter-process communication](https://en.wikipedia.org/wiki/Inter-process_communication)

### Shared Memory

Fastest IPC, where processes map the same memory.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/shared-memory-ipc

### Message Passing

Processes exchange data by sending messages.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/message-passing

### Pipes

A one way byte stream between related processes.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/pipes-ipc

### Message Queues

Queues the kernel keeps so processes can send typed messages.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/message-queues

### Sockets

Endpoints for communication on one machine or across a network.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/sockets

### Signals

Short notifications the kernel delivers to a process.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/signals-ipc

## 8. Memory Management

### Overview *(rec)*

How the OS hands out physical memory and builds virtual memory on top of it.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/logical-vs-physical-address

- *article*: [Virtual memory](https://en.wikipedia.org/wiki/Virtual_memory)

### Logical vs Physical Address

The address a program sees versus the real memory location.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/logical-vs-physical-address

### Memory Allocation

Contiguous allocation, first fit, best fit and worst fit.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/memory-allocation

### Fragmentation

Wasted memory inside and between allocated blocks.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/fragmentation

### Paging

Split memory into fixed size pages and frames.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/paging

### Segmentation

Divide memory into logical segments such as code and stack.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/segmentation

### Virtual Memory

Give each process the illusion of a large private memory.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/virtual-memory

### TLB

A cache that makes address translation fast.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/tlb

### Demand Paging

Load pages only when they are first used.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/demand-paging

### Page Faults

What happens when a needed page is not in memory.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/page-faults

### Address Binding

When program addresses are tied to real memory.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/address-binding

### Swapping

Move whole processes between memory and disk.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/swapping

### Page Tables

The structure that maps virtual pages to physical frames.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/page-tables

### Thrashing

When the system spends more time paging than working.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/thrashing

## 9. Page Replacement

### Overview *(rec)*

Choosing which page to evict when memory is full.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/fifo-page-replacement

- *article*: [Page replacement algorithm](https://en.wikipedia.org/wiki/Page_replacement_algorithm)

### FIFO replacement

Evict the page that arrived first.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/fifo-page-replacement

### LRU replacement

Evict the page that was used least recently.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/lru-page-replacement

### Optimal Page Replacement

The theoretical best policy used as a benchmark.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/optimal-page-replacement

### Second Chance Algorithm

A cheap approximation of LRU using a reference bit.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/second-chance-algorithm

## 10. File Systems and Storage

### Overview *(rec)*

How data is laid out, named and kept safe on disks.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/file-system-basics

- *article*: [File system](https://en.wikipedia.org/wiki/File_system)

### File System Basics

How files and folders are stored and named on disk.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/file-system-basics

### File Operations

Create, open, read, write and delete files.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/file-operations

### Directory Structure

Single level, tree and graph directory layouts.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/directory-structure

### Inodes

The metadata records that describe every file.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/inodes

### File Allocation Methods

Contiguous, linked and indexed allocation.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/file-allocation-methods

### Journaling

Log changes first so the file system survives crashes.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/journaling

### Disk Scheduling

Order disk requests to reduce seek time.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/disk-scheduling

### SSD vs HDD

How flash and spinning disks differ in speed and wear.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/ssd-vs-hdd

### RAID

Combine disks for speed, redundancy or both.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/raid

## 11. Input and Output

### Overview *(rec)*

How the OS talks to devices and moves data efficiently.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/interrupts

### Interrupts

How devices tell the CPU that something needs attention.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/interrupts

### DMA

Let devices move data to memory without the CPU.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/dma

### Buffering

Smooth out speed differences between devices and programs.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/buffering

### Caching

Keep frequently used data in faster storage.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/caching

### Spooling

Queue work for slow devices such as printers.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/spooling

## 12. Linux Internals and Interviews

### Overview *(rec)*

Practical Linux process internals and the questions interviewers ask most.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/fork-vs-exec

### Fork vs Exec

Create a new process, then replace its program.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/fork-vs-exec

### Zombie Processes

Finished processes whose parent has not collected them.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/zombie-processes

### Orphan Processes

Processes whose parent exited first.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/orphan-processes

### Signals in Linux

SIGINT, SIGTERM, SIGKILL and how processes handle them.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/signals

### Pipes in Linux

Connect commands with pipes on the Linux command line.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/pipes

### Shared memory in Linux

Use shared memory segments on Linux.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/shared-memory

### Threads in Linux

How Linux implements threads as tasks.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/threads-in-linux

### Common Linux Commands

The commands you use daily to inspect processes and files.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/common-linux-commands

### Most asked OS questions

The operating system questions asked most often.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/most-asked-os-interview-questions

### OS Cheat Sheet

A one page revision of the key ideas.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/os-cheat-sheet

### Daemon Process

Background services that run without a terminal.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/daemon-process

## FAQ

**Do I need to know operating systems as a developer?**

Yes for interviews and for debugging. Processes, threads, memory and scheduling questions appear in most backend and systems interviews.

**Which operating system should I practice on?**

Linux. Most servers run it, and the tools you learn there work in containers and the cloud too.

**How long does this roadmap take?**

About 60 hours at a steady pace, including time to revise the interview sections.

**What should I learn next?**

Computer Networking and Linux pair well with this roadmap, followed by System Design.

## Related roadmaps

- [computer-networking](computer-networking.md)
- [linux](linux.md)
- [computer-science](computer-science.md)

**isNew:** true

