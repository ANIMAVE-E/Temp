# Goroutines and Scheduler

*Master Concurrent Interview › More pages*

Source: https://algorithmxlr8.io/concurrency/go-goroutines-and-scheduler

*Picture a Go service comfortably running fifty thousand goroutines while GOMAXPROCS reports only eight logical processors available on the machine it is running on. Somehow eight real threads worth of parallel capacity manage to keep fifty thousand lightweight units of work making progress smoothly with no engineer ever touching a thread pool configuration file. This is the Go scheduler doing exactly what it was designed to do and this topic opens up precisely how it pulls this off through a model built around goroutines logical processors and operating system threads working together.*

---

## 1. The G M P Model

The Go scheduler organizes everything around three kinds of entities. G represents a goroutine. M represents a real operating system thread called a machine. P represents a logical processor that acts as the context a goroutine needs in order to actually run.

![Several goroutines queued on logical processors which each attach to a real operating system thread that actually executes the goroutines currently assigned to that processor](../images/go-goroutines-and-scheduler/1788711688825-86571204.png)

> 💡 **Definition**
> 
> The G M P model schedules goroutines onto a limited number of logical processors which are each serviced by a real operating system thread. This decouples the number of goroutines entirely from the number of threads needed to run them.

---

## 2. Why Three Layers Instead Of Two

Mapping goroutines directly onto operating system threads the way a simpler design might would tie Go's scheduling entirely to the operating system's own thread scheduler. The extra logical processor layer lets Go's own runtime make smarter scheduling decisions instead.

---

## 3. GOMAXPROCS Controls The Number Of Logical Processors

GOMAXPROCS covered briefly in the previous topic actually sets exactly how many logical processors P exist which directly caps how many goroutines can be executing genuinely in parallel at any single instant regardless of how many goroutines exist in total.

---

## 4. Each Processor Has Its Own Run Queue

Every logical processor maintains its own local queue of goroutines ready to run which lets the scheduler pick the next goroutine to run on that processor without needing to touch any shared global state most of the time.

---

## 5. Work Stealing

When one processor's local queue runs empty it steals goroutines from another processor's queue rather than sitting idle. This keeps work distributed reasonably evenly across every available processor without requiring any centralized coordination.

![A processor with an empty local run queue stealing goroutines from a different processor's full run queue to keep every available processor doing useful work](../images/go-goroutines-and-scheduler/1788711689694-47957483.png)

---

## 6. The Global Run Queue

A separate global run queue holds goroutines that have not yet been assigned to any specific processor's local queue and processors occasionally check it to avoid one particular local queue hogging all of the newly created work.

![A global run queue feeding goroutines into individual processor local queues so newly created work gets distributed fairly across every available processor](../images/go-goroutines-and-scheduler/1788711691544-512777433.png)

---

## 7. What Happens During A Blocking System Call

A goroutine making a blocking system call such as reading a file would normally freeze its entire logical processor along with every other goroutine queued on it. Go avoids this by detaching that processor's operating system thread and attaching a different one in its place.

![A goroutine making a blocking system call causing its operating system thread to detach from its logical processor while a different thread attaches to that same processor so every other queued goroutine keeps running uninterrupted](../images/go-goroutines-and-scheduler/1788711690295-624959293.png)

> **Practical Note**
> 
> This exact mechanism is precisely why a blocking file read inside one goroutine does not freeze every other goroutine sharing its logical processor the way a similarly blocking call could freeze an entire single threaded event loop in some other languages covered in this course.

---

## 8. The Integrated Network Poller

Network input output specifically does not even need a dedicated operating system thread at all since Go integrates its own network poller directly into the runtime. This lets a goroutine waiting on a socket park cheaply without occupying any thread whatsoever.

![A goroutine waiting on network input output parking through the integrated network poller without occupying any operating system thread at all until that input output actually becomes ready](../images/go-goroutines-and-scheduler/1788711692144-532784317.png)

This is exactly why a Go server handling tens of thousands of simultaneous network connections scales so gracefully despite running on a machine with only a handful of real CPU cores.

---

## 9. Cooperative Scheduling And Preemption Points

Historically Go's scheduler could only switch which goroutine runs on a processor at specific safe points such as a function call. This meant a tight loop containing no function calls at all could theoretically hog a processor indefinitely.

---

## 10. Asynchronous Preemption

Modern Go versions added asynchronous preemption which can interrupt even a goroutine stuck in a tight loop with no function calls. It uses a signal based mechanism to insert a safe preemption point where none previously existed.

![A long running goroutine containing no function calls being preempted anyway at a safe point thanks to an asynchronous preemption signal rather than only relying on cooperative yield points](../images/go-goroutines-and-scheduler/1788711690928-762040295.png)

---

## 11. Why This Preemption History Matters

Older Go codebases occasionally worked around the historical cooperative limitation by manually calling runtime dot Gosched inside a tight computational loop. That pattern is largely unnecessary on modern Go versions thanks to asynchronous preemption.

**go**

```go
for i := 0; i < hugeNumber; i++ {
    compute(i)
    if i % 1000 == 0 {
        runtime.Gosched() // rarely necessary on modern Go thanks to async preemption
    }
}
```

*A manual cooperative yield that was once a common workaround and is largely unnecessary today*

---

## 12. Spinning Threads To Reduce Latency

The runtime keeps a small number of spinning operating system threads ready even when there is momentarily no work available. This trades a bit of wasted CPU time for lower latency when new work actually does arrive a moment later.

---

## 13. Handoff When A Goroutine Blocks On A Channel

A goroutine blocking on an empty channel receive does not require the same thread detachment mechanism used for system calls. Instead it simply parks and the processor immediately picks up another ready goroutine from its local queue.

**go**

```go
ch := make(chan int)
val := <-ch // this goroutine parks cheaply without any special thread handoff needed
```

*A channel receive parking the current goroutine cheaply since the scheduler already knows how to suspend and resume goroutines directly*

---

## 14. Sysmon The Background Monitor

A dedicated background monitor thread called sysmon runs independently of the G M P model itself and periodically checks for goroutines that have been running too long without yielding. This is precisely what triggers asynchronous preemption when needed.

---

## 15. Stack Growth And Shrinkage

A goroutine's small starting stack automatically grows through a copying mechanism whenever a deeply nested call needs more space and can shrink back down later. This is exactly what keeps the per goroutine memory footprint covered in the previous topic so small on average.

---

## 16. The Cost Of Too Many Goroutines

Despite being cheap goroutines are not entirely free. Each one still carries some memory overhead and scheduling cost and a program spawning millions of genuinely long lived goroutines can still exhaust memory or overwhelm the scheduler's own bookkeeping.

> **Practical Note**
> 
> The right question for a large goroutine count is not whether the number is technically supported but whether each goroutine is actually doing meaningful work rather than sitting mostly idle.

---

## 17. GOMAXPROCS And Container Environments

Older Go versions sometimes read the host machine's full core count even when running inside a container limited to fewer cores which leads to a GOMAXPROCS value that overestimates real available parallelism. Modern Go versions and container aware libraries address this directly.

---

## 18. Profiling Scheduler Behavior With The Trace Tool

Beyond the simple schedtrace debug flag covered earlier Go's built in execution tracer captures a detailed timeline of every goroutine's scheduling events which can be visualized through go tool trace for deep performance investigation.

**bash**

```bash
go test -trace trace.out
go tool trace trace.out
```

*Capturing a detailed execution trace during a test run and opening it in the interactive trace viewer*

---

## 19. Comparing The Go Scheduler To Java Virtual Threads

| Aspect | Go Goroutines | Java Virtual Threads |
|---|---|---|
| Scheduling Model | The G M P model with work stealing | Mounting and unmounting onto carrier threads |
| Blocking IO Handling | Integrated network poller and thread detachment | Unmounting from the carrier during a blocking call |
| Preemption | Cooperative with asynchronous safety net | Fully preemptive like ordinary platform threads |

Both models share the same underlying goal covered throughout this course of letting a small number of real operating system threads support a vastly larger number of lightweight concurrent units of work.

---

## 20. Observing The Scheduler In Practice

Setting the GODEBUG environment variable to schedtrace with a millisecond interval prints periodic scheduler statistics directly to standard error. This is a genuinely useful way to see the G M P model's behavior on a real running program rather than only in theory.

**bash**

```bash
GODEBUG=schedtrace=1000 go run main.go
```

*Printing scheduler statistics once per second while a Go program runs, showing exactly how goroutines are distributed across processors*

---

## 21. Real World Example A High Concurrency Web Server

A Go web server handling tens of thousands of simultaneous connections relies entirely on the integrated network poller and the G M P model covered in this topic to scale gracefully without engineers ever manually tuning a thread pool.

---

## 22. Real World Example CPU Bound Parallel Computation

A CPU heavy computation split across GOMAXPROCS goroutines achieves genuine parallel speedup on a multi core machine since the scheduler distributes those goroutines across real operating system threads running truly simultaneously.

---

## 23. Real World Example Diagnosing A Latency Spike

A service experiencing unexplained periodic latency spikes is a natural candidate for go tool trace since it can reveal whether goroutines are being starved waiting for a processor rather than the application code itself being slow.

---

## 24. Common Mistakes Engineers Make

- Assuming increasing GOMAXPROCS beyond the actual core count improves performance for CPU bound work
- Manually calling runtime dot Gosched defensively out of habit on modern Go versions that rarely need it
- Assuming a blocking system call inside one goroutine freezes every other goroutine on the same machine
- Forgetting that a tight loop with no function calls could historically hog a processor before asynchronous preemption existed
- Spawning millions of genuinely long lived goroutines without considering their cumulative memory and scheduling cost
- Running an old Go version inside a constrained container without checking whether GOMAXPROCS reflects the real limit

---

## 25. A Short Checklist For Diagnosing Scheduler Issues

1. Check GOMAXPROCS reflects the actual available parallelism especially inside a container
2. Use GODEBUG schedtrace or go tool trace to observe real scheduling behavior rather than guessing
3. Confirm the Go version in use includes asynchronous preemption if any code contains long tight loops
4. Measure actual goroutine counts in production rather than assuming an arbitrarily large number is always safe

---

## 26. Why Interviewers Test This

This topic checks whether a candidate understands what actually happens underneath the go keyword rather than treating goroutines as an unexplained form of free lightweight magic.

A strong candidate can explain the G M P model by name and describe precisely what happens when a goroutine makes a blocking system call.

---

## 27. How To Explain This Cleanly In An Interview

1. Name the G M P model as goroutines logical processors and operating system threads working together
2. Explain that GOMAXPROCS controls the number of logical processors and therefore the true parallelism ceiling
3. Describe work stealing as how the scheduler keeps every available processor busy
4. Explain that a blocking system call detaches its thread from its processor so other goroutines keep running

---

## 28. Common Misconceptions

- GOMAXPROCS does not limit how many goroutines can exist and only limits true parallel execution capacity
- A blocking system call inside one goroutine does not freeze other goroutines thanks to thread detachment
- Network input output does not require a dedicated thread per goroutine thanks to the integrated network poller
- Modern Go scheduling is not purely cooperative anymore thanks to asynchronous preemption added in later versions

---

## 29. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. What do the letters G M and P actually represent in the Go scheduler's model
2. What happens to a logical processor's operating system thread when a goroutine on it makes a blocking system call
3. Why does network input output not require a dedicated operating system thread per waiting goroutine
4. Why did a tight loop with no function calls used to risk hogging a processor before asynchronous preemption existed

> 💡 **Self Check**
> 
> If you can explain what happens step by step when a goroutine makes a blocking system call without looking it up you have genuinely internalized this topic.

---

## 30. Key Terminology Recap

- G represents a goroutine M represents a real operating system thread and P represents a logical processor
- GOMAXPROCS sets the number of logical processors which caps true parallel execution capacity
- Work stealing lets an idle processor take goroutines from a busier processor's queue
- The integrated network poller lets a goroutine wait on input output without occupying an operating system thread

---

## 31. Key Takeaway

1. The G M P model is what lets a small number of real threads support a vastly larger number of goroutines
2. A blocking system call detaches its thread from its processor so other queued goroutines keep running smoothly
3. The integrated network poller is a major reason Go scales so well for high concurrency network services
4. Asynchronous preemption closed the historical gap where a tight loop could hog a processor indefinitely
