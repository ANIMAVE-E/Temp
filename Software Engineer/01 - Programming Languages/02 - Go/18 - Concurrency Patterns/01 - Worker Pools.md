# Worker Pools

*Go › Concurrency Patterns*

Source: https://algorithmxlr8.io/languages/go/module-18-concurrency-patterns/go-worker-pools

Starting one goroutine per job is fine for ten jobs and dangerous for ten million. A worker pool starts a fixed number of goroutines that pull jobs from a shared channel. The number of workers caps how much work runs at once while the channel spreads jobs to whichever worker is free.

![main sends eight permit jobs on the jobs channel and a pool of three workers each take the next job and send fees to the results channel which main collects and sorts by id](../images/go-worker-pools/overview.png)

*A fixed pool of workers shares one queue of jobs*

This lesson builds a worker pool from channels and a WaitGroup. You will learn the exact shutdown order that ends every loop cleanly and why results must be sorted if you need a fixed order. The demo calculates fees for building permit files.

---

## 1. The Problem

Unbounded goroutines can overload a database or an external service in seconds. Every shared resource has a limit and the code must respect it.

### 1.1 A story from Gandhinagar

> 💡 **Step by Step**
> 
> - Jignesh runs a consultancy in Gandhinagar that prepares building permit files for builders.
> - His fee service started one goroutine per file and the night batch of fifty thousand files opened fifty thousand database connections.
> - The database refused connections and the whole batch failed.
> - His developer Hetal changed it to a pool of twenty workers so at most twenty files touch the database at once.

> 💡 **Think of It Like This**
> 
> Think of a government office with three counters and one token queue. People take a token and wait. Whenever a counter is free the next token number is called. Adding more people to the queue never adds more counters.
> 
> **The token queue is the jobs channel. The three counters are the workers. The tray where finished files are placed is the results channel. The fixed number of counters is the limit on concurrent work.**

---

## 2. The Parts

A worker pool has four pieces.

| Piece | Role |
|---|---|
| jobs channel | Queue of work items that workers range over |
| N worker goroutines | Each loops over jobs and sends results |
| results channel | Where workers put finished items |
| WaitGroup | Tells a helper when all workers are done so it can close results |

Each worker is just a range loop over the jobs channel. It takes the next job whenever it is free so fast workers naturally do more.

---

## 3. Clean Shutdown

Every range loop needs its channel closed by the right goroutine at the right time.

![main closes jobs after the last send so each worker's range ends and when the WaitGroup reaches zero a helper goroutine closes results so main's range over results ends](../images/go-worker-pools/shutdown.png)

*The shutdown order that ends every loop*

1. main is the only sender on jobs so it closes that channel once all eight jobs are queued.
2. Each worker's range loop ends once jobs is closed and drained and the worker returns.
3. Many workers send on results so none of them may close it.
4. A small helper goroutine waits on the WaitGroup and closes results once every worker has returned.
5. main's range over results then ends after the last result.

The helper must run in its own goroutine. If main called Wait before reading results the workers could block on a full results channel and nothing would move.

---

## 4. Full Demo Program

This program uses `WaitGroup.Go` so it needs Go 1.25 or newer.

```go
package main

import (
	"fmt"
	"slices"
	"sync"
)

type job struct {
	id    int
	pages int
}

type result struct {
	id     int
	fee    int
	worker int
}

func worker(w int, jobs <-chan job, results chan<- result) {
	for j := range jobs {
		results <- result{id: j.id, fee: 100 + j.pages*15, worker: w}
	}
}

func main() {
	const workers = 3
	jobs := make(chan job, 10)
	results := make(chan result, 10)

	var wg sync.WaitGroup
	for w := 1; w <= workers; w++ {
		wg.Go(func() {
			worker(w, jobs, results)
		})
	}

	for id := 1; id <= 8; id++ {
		jobs <- job{id: id, pages: id % 4}
	}
	close(jobs)

	go func() {
		wg.Wait()
		close(results)
	}()

	var all []result
	perWorker := make(map[int]int)
	for r := range results {
		all = append(all, r)
		perWorker[r.worker]++
	}

	slices.SortFunc(all, func(a, b result) int { return a.id - b.id })
	total := 0
	for _, r := range all {
		fmt.Printf("permit %d fee Rs %d\n", r.id, r.fee)
		total += r.fee
	}
	handled := 0
	for _, n := range perWorker {
		handled += n
	}
	fmt.Println("total fees:", total)
	fmt.Println("jobs handled by", workers, "workers:", handled)
}
```

Save it as permits.go and run `go run -race permits.go` to see the output below.

```plaintext
permit 1 fee Rs 115
permit 2 fee Rs 130
permit 3 fee Rs 145
permit 4 fee Rs 100
permit 5 fee Rs 115
permit 6 fee Rs 130
permit 7 fee Rs 145
permit 8 fee Rs 100
total fees: 980
jobs handled by 3 workers: 8
```

1. Three workers start and each ranges over the jobs channel.
2. main queues eight jobs and closes the channel.
3. Each fee is 100 rupees plus 15 per page.
4. Results arrive in any order so main sorts them by id before printing.
5. Which worker handled which job changes between runs but the count always adds up to eight.

Try these changes yourself.

- Print the worker number next to each permit and run several times to see it change.
- Make the channels unbuffered and confirm the program still finishes.
- Move `wg.Wait()` into main before the results loop and think about what can block.

---

## 5. Common Mistakes

Pools hang or lose data when shutdown is wrong.

- Closing the results channel from inside a worker while others still send.
- Waiting for workers in main before draining results.
- Forgetting to close jobs so workers wait forever.
- Expecting results in job order without sorting or indexing them.

> **Golden Rule**
> 
> The sender closes jobs and a helper closes results after the WaitGroup. Size the pool to the resource you are protecting.

---

## 6. Interview Questions

Worker pools are the most asked concurrency pattern in Go interviews.

| Question | Short answer |
|---|---|
| Why use a worker pool? | To cap concurrency and reuse a fixed set of goroutines |
| Who closes the jobs channel? | The goroutine that sends the jobs |
| Who closes the results channel? | A helper after all workers finish |
| How do you keep result order? | Carry an id and sort or write into an indexed slice |
| How do you choose the pool size? | Based on CPU cores or the limit of the resource being used |

---

## 7. Quick Revision

The pattern in five points.

- N workers range over one jobs channel.
- Workers send results on a shared results channel.
- Close jobs once every job is queued.
- Close results after the WaitGroup reaches zero in a separate goroutine.
- Sort results when order matters.

The next lesson **Fan Out and Fan In** splits work across goroutines and merges their outputs into one channel.

