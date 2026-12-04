# The Go Scheduler

*Go › Goroutines*

Source: https://algorithmxlr8.io/languages/go/module-16-goroutines/go-the-go-scheduler

The Go runtime has its own scheduler that decides which goroutine runs on which operating system thread and when. You never call it directly but it shapes how fast and how fairly your concurrent code runs. Knowing its model helps you read profiles and answer a favourite senior interview question.

![Each processor P has a local queue of goroutines feeding its thread M while a global run queue refills them and an idle P steals half of another queue](../images/go-the-go-scheduler/overview.png)

*The G M P model of the Go scheduler*

This lesson explains the three letters G and M and P and how run queues and work stealing keep every CPU busy. You will see what happens when a goroutine blocks in a system call and how the runtime stops one goroutine from hogging a thread. A demo proves preemption with a single processor.

---

## 1. The Problem

Thousands of goroutines must share a handful of CPU cores fairly.

### 1.1 A story from Bilaspur

> 💡 **Step by Step**
> 
> - Ajay runs a rice mill aggregator in Bilaspur whose Go service weighs bags reported by forty mills.
> - His developer Priyanka saw that one slow report loop seemed to freeze the health check endpoint on a small one core server.
> - She learned how the scheduler preempts busy goroutines and set GOMAXPROCS sensibly for the container.
> - With a newer Go version and correct settings the health check answered on time even during heavy weighing.

> 💡 **Think of It Like This**
> 
> Think of a busy railway reservation office. Each counter has a clerk and a line of passengers. When one line empties its clerk calls half the people from a longer line. A passenger who must wait for a phone call steps aside so the clerk can serve the next person.
> 
> **Passengers are goroutines. Clerks are OS threads. Counters are Ps with their local lines. Calling people from another line is work stealing. Stepping aside for the phone call is a goroutine blocking so the thread is not wasted.**

---

## 2. G and M and P

The runtime uses three kinds of objects.

| Letter | Stands for | Role |
|---|---|---|
| G | Goroutine | Your function with its stack and state |
| M | Machine | An operating system thread that executes code |
| P | Processor | A permission to run Go code plus a local run queue |

1. An M must hold a P to run Go code.
2. The number of Ps is set by GOMAXPROCS and defaults to the number of CPUs available.
3. Since Go 1.25 the default also respects container CPU limits on Linux.
4. Each P has a local queue of up to 256 runnable goroutines and a shared global queue catches the overflow.

---

## 3. Keeping Every Core Busy

Three mechanisms keep work flowing.

### 3.1 Work stealing

When a P runs out of goroutines it first checks the global queue and then steals half the queue of another P. Busy and idle cores balance out without any central lock.

### 3.2 Blocking system calls

A goroutine that blocks in the kernel would waste its thread. The runtime detaches the P and gives it to another thread.

![When G1 on M1 calls a slow syscall the runtime detaches P1 and hands it to spare thread M2 so other goroutines keep running and G1 is queued again when the syscall returns](../images/go-the-go-scheduler/block.png)

*A blocking syscall does not stall the other goroutines*

Network operations are cheaper still. They go through the network poller so the goroutine parks and no thread is blocked at all.

### 3.3 Preemption

Since Go 1.14 the runtime can interrupt a goroutine that has run for about ten milliseconds even inside a tight loop with no function calls. Before that a busy loop could starve every other goroutine on the same P.

---

## 4. Full Demo Program

The program limits Go to one P and then shows that main still gets time while another goroutine spins. It needs Go 1.25 or newer for `WaitGroup.Go`.

```go
package main

import (
	"fmt"
	"runtime"
	"sync"
	"sync/atomic"
	"time"
)

func weighBags(mills int) []int {
	totals := make([]int, mills)
	var wg sync.WaitGroup
	for m := range mills {
		wg.Go(func() {
			for bag := range 100000 {
				totals[m] += 50 + (bag+m)%3
			}
		})
	}
	wg.Wait()
	return totals
}

func main() {
	runtime.GOMAXPROCS(1)
	fmt.Println("Ps now:", runtime.GOMAXPROCS(0))

	var stop atomic.Bool
	var wg sync.WaitGroup
	wg.Go(func() {
		spins := 0
		for !stop.Load() {
			spins++
		}
	})
	time.Sleep(20 * time.Millisecond)
	fmt.Println("main woke up while the spinner was still busy")
	stop.Store(true)
	wg.Wait()
	fmt.Println("spinner stopped")

	one := weighBags(4)
	runtime.GOMAXPROCS(4)
	four := weighBags(4)
	fmt.Println("totals with 1 P:", one)
	fmt.Println("totals with 4 Ps:", four)
}
```

Save it as rice.go and run `go run -race rice.go` to see this output.

```plaintext
Ps now: 1
main woke up while the spinner was still busy
spinner stopped
totals with 1 P: [5099999 5100000 5100001 5099999]
totals with 4 Ps: [5099999 5100000 5100001 5099999]
```

1. `runtime.GOMAXPROCS(1)` leaves exactly one P so only one goroutine runs Go code at a time.
2. The spinner loops without any function call that could yield.
3. main sleeps and still wakes up because the scheduler preempts the spinner.
4. An atomic flag stops the spinner safely and the WaitGroup confirms it ended.
5. The weighing totals match with one P and four Ps because each goroutine owns its slot. The scheduler changes speed and not correctness.

Try these changes yourself.

- Run with `GODEBUG=asyncpreemptoff=1` and watch the program hang after its first line.
- Time `weighBags` with one P and with four Ps using the time package.
- Set the environment variable `GOMAXPROCS=2` and print `runtime.GOMAXPROCS(0)`.

---

## 5. Common Mistakes

Misunderstanding the scheduler leads to wrong fixes.

- Assuming goroutines run in the order they were started.
- Calling `runtime.Gosched` to fix a race instead of using proper synchronization.
- Setting GOMAXPROCS far above the CPU count in the hope of more speed.
- Running an old Go version in a container and getting far too many Ps for the CPU quota.

> **Golden Rule**
> 
> Write code that is correct for any schedule. Use the scheduler knowledge to tune speed and never to guarantee order.

---

## 6. Interview Questions

Senior Go interviews almost always touch on the scheduler.

| Question | Short answer |
|---|---|
| What are G and M and P? | Goroutine and OS thread and processor with a run queue |
| What does GOMAXPROCS control? | The number of Ps that can run Go code at the same time |
| What is work stealing? | An idle P takes half the goroutines from a busy P |
| What happens on a blocking syscall? | The P is handed to another thread so other goroutines keep running |
| Can a tight loop starve others? | Not since Go 1.14 because of asynchronous preemption |

---

## 7. Quick Revision

This completes the goroutine basics.

- The scheduler maps many Gs onto Ms through a fixed number of Ps.
- GOMAXPROCS sets the number of Ps and respects container limits since Go 1.25.
- Local queues and work stealing balance the load.
- Blocking syscalls release the P and network waits use the poller.
- Asynchronous preemption stops busy loops from hogging a thread.

This completes Module 16. The next lesson **Unbuffered Channels** starts Module 17 on passing data between goroutines.

