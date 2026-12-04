# The Garbage Collector

*Go › Memory and Runtime*

Source: https://algorithmxlr8.io/languages/go/module-24-memory-and-runtime/go-the-garbage-collector

Go frees heap memory for you with a garbage collector. You never call free. The runtime finds objects that no part of your program can reach any more and returns their memory. Go's collector runs alongside your code and keeps its pauses well under a millisecond in most programs.

![Starting from stacks and globals the collector marks every reachable object and the unreached objects are garbage that the sweep phase frees](../images/go-the-garbage-collector/overview.png)

*Mark what is reachable and sweep the rest*

This lesson explains the concurrent mark and sweep design and the tri colour idea behind it. You will learn what GOGC and GOMEMLIMIT control and how to watch the collector from code. A full program allocates a large table and drops it and sees the memory come back.

---

## 1. Garbage and Pauses

Every heap allocation is a future job for the collector. Too much garbage means more CPU spent cleaning.

### 1.1 A story from Suryapet

> 💡 **Step by Step**
> 
> - Naresh runs a paddy procurement centre in Suryapet that publishes mill prices every hour.
> - His developer Sindhu noticed that the price service used far more memory than its data needed.
> - Each hourly job built a huge table of prices and kept a pointer to the old one in a debug map.
> - Because the old tables were still reachable the collector could never free them.
> - Sindhu removed the stray pointer and memory dropped back to a steady level after each run.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of a municipal sweeper in a market at night. He starts from the shops that are open and follows every rope and wire connected to them. Any cart that nothing is tied to gets taken away.
> 
> **The open shops are the roots like stacks and globals. The ropes are pointers. Carts still tied to a shop are live objects. Untied carts are garbage. Taking them away is the sweep.**

---

## 2. Mark and Sweep

Go uses a tracing collector. It does not count references. It traces from the roots.

1. Roots are goroutine stacks and global variables and a few runtime structures.
2. Mark follows every pointer from the roots and marks each object it reaches.
3. Sweep walks the heap and frees memory of objects that were not marked.

Two objects that point only at each other are still garbage if no root reaches them. Cycles are not a problem for a tracing collector.

---

## 3. The Tri Colour Idea

To mark while your program keeps running the collector colours each object.

![White objects are not seen yet and become grey when found from a root or black object and grey objects become black once their pointers are scanned](../images/go-the-garbage-collector/tricolor.png)

*White and grey and black objects during marking*

Marking ends when no grey objects remain. Every white object left is garbage. While marking runs your goroutines may change pointers. A write barrier records those changes so a live object is never left white by mistake.

---

## 4. One Collection Cycle

A cycle has two very short pauses and long concurrent phases.

![When the heap reaches the GOGC target a short pause turns on the write barrier then marking runs concurrently then a short pause finishes marking and sweep runs in the background](../images/go-the-garbage-collector/cycle.png)

*The phases of one GC cycle*

| Setting | What it controls |
|---|---|
| `GOGC=100` | Start the next cycle when the heap grows 100 percent over the live heap |
| `GOGC=off` | Turn off automatic collection |
| `GOMEMLIMIT=1GiB` | Collect harder as total memory nears this soft limit |
| `debug.SetGCPercent` | Change GOGC from code and get the old value |

A higher GOGC means fewer cycles and more memory. A lower one means less memory and more CPU. GOMEMLIMIT is the safer knob in containers with a fixed memory limit.

---

## 5. Full Example

The program allocates a 64 MB price table and drops it and checks the heap before and after. It uses `runtime.AddCleanup` which needs Go 1.24 or newer and prints only yes or no answers so the output is stable.

```go
package main

import (
	"fmt"
	"runtime"
	"runtime/debug"
	"time"
)

type PriceTable struct {
	rows []int64
}

func heapMB() uint64 {
	var m runtime.MemStats
	runtime.ReadMemStats(&m)
	return m.HeapAlloc >> 20
}

func numGC() uint32 {
	var m runtime.MemStats
	runtime.ReadMemStats(&m)
	return m.NumGC
}

func main() {
	old := debug.SetGCPercent(100)
	fmt.Println("default GOGC:", old)

	runtime.GC()
	before := heapMB()

	table := &PriceTable{rows: make([]int64, 8<<20)}
	for i := range table.rows {
		table.rows[i] = int64(i)
	}
	cleaned := make(chan string, 1)
	runtime.AddCleanup(table, func(name string) { cleaned <- name }, "paddy price table")

	during := heapMB()
	fmt.Println("heap grew by at least 60 MB:", during-before >= 60)

	table = nil
	start := numGC()
	runtime.GC()
	runtime.GC()
	fmt.Println("forced collections:", numGC()-start)

	after := heapMB()
	fmt.Println("heap back near the start:", after < before+8)

	select {
	case name := <-cleaned:
		fmt.Println("cleanup ran for:", name)
	case <-time.After(2 * time.Second):
		fmt.Println("cleanup did not run")
	}
}
```

Save it as gc.go and run `go run gc.go` for this output.

```plaintext
default GOGC: 100
heap grew by at least 60 MB: true
forced collections: 2
heap back near the start: true
cleanup ran for: paddy price table
```

1. `SetGCPercent` returns the old value which is the default 100.
2. Eight million int64 values take 64 MB so the heap grows by at least 60 MB.
3. Setting `table` to nil removes the only root that reached it.
4. Two calls to `runtime.GC` run two full cycles and the heap shrinks.
5. The cleanup function runs after the table is collected and sends its name.

Try these changes yourself.

- Keep a second pointer to the table in a global and see the heap stay high.
- Run with `GODEBUG=gctrace=1` to see one line per cycle.
- Call `debug.SetMemoryLimit` and watch how often cycles run.

---

## 6. Common Mistakes

Most memory problems in Go are not the collector's fault.

- Keeping pointers in long lived maps or caches so objects stay reachable.
- Calling `runtime.GC` in production code to fix memory use.
- Setting GOGC very high in a container and getting killed for using too much memory.
- Relying on cleanups or finalizers to close files. Close them yourself.

> **Golden Rule**
> 
> Reduce allocations and drop references you no longer need. Tune GOMEMLIMIT before touching GOGC.

---

## 7. Interview Questions

GC questions are common for senior Go roles.

| Question | Short answer |
|---|---|
| What kind of collector does Go use? | Concurrent tri colour mark and sweep that does not move objects |
| What does GOGC control? | How much the heap may grow before the next cycle |
| Why is a write barrier needed? | To track pointer changes while marking runs concurrently |
| Are reference cycles a problem? | No. Unreachable cycles are collected |
| What does GOMEMLIMIT do? | Sets a soft memory limit that makes the GC work harder near it |

---

## 8. Quick Revision

Keep these in mind.

- Go traces from roots and frees what it cannot reach.
- Marking runs concurrently with short stop the world pauses.
- Tri colour marking and a write barrier keep it correct.
- GOGC trades memory for CPU and GOMEMLIMIT caps memory.
- Fewer allocations and dropped references help more than tuning.

The next lesson **Profiling with pprof** shows how to find where your program spends CPU and memory.

