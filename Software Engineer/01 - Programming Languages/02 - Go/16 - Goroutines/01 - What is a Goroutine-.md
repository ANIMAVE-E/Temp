# What is a Goroutine?

*Go › Goroutines*

Source: https://algorithmxlr8.io/languages/go/module-16-goroutines/go-what-is-a-goroutine

A goroutine is a function running independently alongside the rest of your program. It is Go's unit of concurrency. Goroutines are managed by the Go runtime and not by the operating system. They are so cheap that a normal server runs thousands of them and a busy one runs hundreds of thousands.

![Thousands of goroutines including main and the loom goroutines are multiplexed by the Go runtime scheduler onto a few OS threads](../images/go-what-is-a-goroutine/overview.png)

*Many goroutines share a few operating system threads*

This lesson explains what a goroutine is and how it differs from an operating system thread. You will learn why goroutines start small and how the main goroutine controls the life of the program. A demo runs ten thousand goroutines to check every loom in a textile town.

---

## 1. The Problem

Servers spend most of their time waiting for disks and networks and other services.

### 1.1 A story from Bhilwara

> 💡 **Step by Step**
> 
> - Mukesh owns a suiting mill in Bhilwara with ten thousand looms that report their daily output.
> - His developer Sunita first checked the looms one after another in a single loop.
> - Each check waited on a slow network sensor so the report took almost an hour.
> - Sunita started one goroutine per loom and the waiting now overlaps so the report finishes in seconds.

> 💡 **Think of It Like This**
> 
> Think of the weaving shed itself. The mill has a handful of skilled supervisors and thousands of looms. A supervisor walks to whichever loom needs attention and moves on when it is running smoothly again.
> 
> **Each loom job is a goroutine. The supervisors are operating system threads. The shed manager who sends supervisors to the looms that need them is the Go scheduler.**

---

## 2. Goroutines and Threads

A goroutine is not a thread. The runtime maps many goroutines onto a few threads.

![An OS thread has a fixed stack of about 1 to 8 MB created by the kernel while a goroutine starts with a 2 KB stack that grows and is created by the Go runtime so you can run hundreds of thousands at once](../images/go-what-is-a-goroutine/stack.png)

*Why goroutines are so much lighter than threads*

| Property | OS thread | Goroutine |
|---|---|---|
| Created by | The operating system kernel | The Go runtime |
| Starting stack | Fixed and often one megabyte or more | About 2 KB and grows when needed |
| Cost to start | Tens of microseconds | Well under a microsecond |
| Switching | Kernel context switch | Runtime switch in user space |
| Identity | Has a thread id | No id exposed to your code |

---

## 3. Key Facts

A few rules shape every concurrent Go program.

### 3.1 main is a goroutine too

When the program starts the runtime creates one goroutine that runs `main`. That is why `runtime.NumGoroutine` reports one at the very start.

### 3.2 The program ends when main returns

Other goroutines do not keep the program alive. If main returns while they are still working they are stopped without warning. Every concurrent program therefore needs a way for main to wait.

### 3.3 Goroutines share memory

All goroutines see the same variables. Two goroutines writing the same variable at the same time is a data race. Safe patterns give each goroutine its own data or use synchronization.

---

## 4. Full Demo Program

This program checks ten thousand looms with one goroutine each. It needs Go 1.22 or newer because it ranges over an integer and gives each loop its own `i`.

```go
package main

import (
	"fmt"
	"runtime"
	"sync"
)

func metres(loom int) int {
	return 40 + loom%7
}

func main() {
	fmt.Println("goroutines at start:", runtime.NumGoroutine())

	const looms = 10000
	output := make([]int, looms)

	var wg sync.WaitGroup
	for i := range looms {
		wg.Add(1)
		go func() {
			defer wg.Done()
			output[i] = metres(i)
		}()
	}
	wg.Wait()

	total := 0
	for _, m := range output {
		total += m
	}
	fmt.Println("looms checked:", len(output))
	fmt.Println("cloth woven today:", total, "metres")
	fmt.Println("loom 0:", output[0], "loom 9999:", output[9999])
}
```

Save it as looms.go and run `go run -race looms.go` to see this output with the race detector on.

```plaintext
goroutines at start: 1
looms checked: 10000
cloth woven today: 429994 metres
loom 0: 40 loom 9999: 43
```

1. Only the main goroutine exists when the program starts.
2. The `go` keyword starts a goroutine for each loom. The next lesson covers this syntax in detail.
3. Each goroutine writes only to its own index of `output` so there is no data race.
4. A `sync.WaitGroup` keeps main waiting until all ten thousand are done. A later lesson in this module explains it.
5. The totals are added after the wait so the output is identical on every run.

Try these changes yourself.

- Raise the number of looms to one hundred thousand and notice the program still runs quickly.
- Remove `wg.Wait()` and see the total come out as zero or a partial sum.
- Make every goroutine add to one shared total and run with `-race` to see the warning.

---

## 5. Common Mistakes

New Go developers hit these in their first concurrent program.

- Assuming goroutines keep running after main returns.
- Treating goroutines as free and starting millions that each hold large buffers.
- Writing to shared variables from many goroutines without any synchronization.
- Expecting goroutines to finish in the order they were started.

> **Golden Rule**
> 
> Every goroutine you start needs a clear way to finish and someone who waits for it.

---

## 6. Interview Questions

These are among the most common Go interview questions.

| Question | Short answer |
|---|---|
| What is a goroutine? | A function running concurrently that is managed by the Go runtime |
| How is it different from a thread? | It starts with a tiny growable stack and is scheduled by the runtime |
| How big is a new goroutine stack? | About 2 KB and it grows as needed |
| What happens to goroutines when main returns? | The program exits and they stop immediately |
| Do goroutines have ids? | Not that your code can use |

---

## 7. Quick Revision

Keep these in mind for the rest of the module.

- A goroutine is a function running concurrently under the Go runtime.
- Goroutines start small and are multiplexed onto a few OS threads.
- main itself runs in a goroutine.
- The program ends when main returns whatever else is running.
- Shared variables need care to avoid data races.

The next lesson **Starting Goroutines** shows the go keyword with named functions and closures and the loop variable rules.

