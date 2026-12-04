# Waiting with sync.WaitGroup

*Go › Goroutines*

Source: https://algorithmxlr8.io/languages/go/module-16-goroutines/go-waiting-with-sync-waitgroup

Main ends the program the moment it returns so it needs a way to wait for the goroutines it started. `sync.WaitGroup` is the simplest tool for that. It is a counter that goes up for each goroutine you start and down when each one finishes. `Wait` blocks until the counter is back at zero.

![main adds three to the counter and each of the three worker goroutines calls Done and when the counter reaches zero Wait returns and main continues](../images/go-waiting-with-sync-waitgroup/overview.png)

*A WaitGroup counts goroutines in and out*

This lesson covers the three classic methods and the newer `Go` method added in Go 1.25. You will learn why a WaitGroup must never be copied and what happens when the counter goes below zero. The demo polishes and inlays a batch of metal craft items.

---

## 1. The Problem

Without waiting main reads results before the workers have written them.

### 1.1 A story from Bidar

> 💡 **Step by Step**
> 
> - Imran runs a Bidriware workshop in Bidar that sends silver inlaid vases and plates to buyers.
> - His developer Sana wrote a batch planner that started one goroutine per item and printed the totals at once.
> - The report showed zero minutes for most items because main printed before the goroutines finished.
> - Sana added a WaitGroup so main now waits for every item before it prints anything.

> 💡 **Think of It Like This**
> 
> Think of the workshop head counting artisans out for a job. He makes a tally mark for each artisan who leaves with a piece. Each artisan rubs out one mark when coming back. He locks the shop only when the board is clean.
> 
> **The tally board is the counter. Making a mark is Add. Rubbing one out is Done. Waiting for a clean board before locking up is Wait.**

---

## 2. The Methods

The type has a tiny API.

| Method | What it does |
|---|---|
| Add(n) | Raises the counter by n before goroutines start |
| Done() | Lowers the counter by one and is usually deferred |
| Wait() | Blocks until the counter reaches zero |
| Go(f) | Go 1.25 helper that adds one and runs f in a goroutine and calls Done when f returns |

The zero value is ready to use so `var wg sync.WaitGroup` is all the setup you need.

---

## 3. How the Counter Moves

Wait does not care which goroutine finishes first. It only watches the count.

![Three Add calls set the counter to 3 and Wait blocks main and then vase and box and plate call Done in any order until the counter is 0 and Wait wakes main](../images/go-waiting-with-sync-waitgroup/counter.png)

*Wait sleeps until the count drops to zero*

1. main calls Add before each go statement so the counter is already three.
2. Wait puts main to sleep without burning CPU.
3. Goroutines finish in any order and each Done lowers the count by one.
4. At zero Wait returns and every result written before Done is safely visible to main.

That last point matters. A call to Done happens before the Wait it releases returns so main can read the slots without a race.

---

## 4. Never Copy a WaitGroup

Passing a WaitGroup by value gives the goroutine its own copy. Its Done lowers the copy and main waits forever. go vet catches the mistake.

```plaintext
$ go vet bidri.go
bidri.go:5:16: polish passes lock by value: sync.WaitGroup contains sync.noCopy
bidri.go:12:12: call of polish copies lock value: sync.WaitGroup contains sync.noCopy
```

Always pass `*sync.WaitGroup` or let a closure capture the original variable.

---

## 5. Full Demo Program

This program uses `WaitGroup.Go` so it needs Go 1.25 or newer. The first half runs on any Go 1.22 release.

```go
package main

import (
	"fmt"
	"sync"
)

type item struct {
	name    string
	minutes int
}

func polish(it item, wg *sync.WaitGroup, done *int) {
	defer wg.Done()
	*done = it.minutes * 2
}

func main() {
	batch := []item{{"vase", 30}, {"plate", 18}, {"box", 25}}
	polished := make([]int, len(batch))

	var wg sync.WaitGroup
	for i, it := range batch {
		wg.Add(1)
		go polish(it, &wg, &polished[i])
	}
	wg.Wait()
	fmt.Println("polish minutes:", polished)

	inlaid := make([]string, len(batch))
	var inlay sync.WaitGroup
	for i, it := range batch {
		inlay.Go(func() {
			inlaid[i] = it.name + " inlaid with silver"
		})
	}
	inlay.Wait()
	for _, s := range inlaid {
		fmt.Println(s)
	}

	defer func() {
		fmt.Println("recovered:", recover())
	}()
	var bad sync.WaitGroup
	bad.Done()
}
```

Save it as bidri.go and run `go run -race bidri.go` to see the output below.

```plaintext
polish minutes: [60 36 50]
vase inlaid with silver
plate inlaid with silver
box inlaid with silver
recovered: sync: negative WaitGroup counter
```

1. The first loop calls Add once per item and passes a pointer to the WaitGroup into `polish`.
2. `polish` defers Done so it runs even if the function returns early.
3. The second loop uses `inlay.Go` which does the Add and Done for you.
4. Results are printed only after each Wait so the order always follows the batch.
5. Calling Done on a fresh WaitGroup drives the counter below zero and panics.

Try these changes yourself.

- Remove the first `wg.Wait()` and run a few times to see zeros appear.
- Change `polish` to take the WaitGroup by value and run `go vet`.
- Call `wg.Add(1)` inside the goroutine and think about why Wait might return too early.

---

## 6. Common Mistakes

Each of these either hangs the program or returns too early.

- Calling Add inside the goroutine so Wait may see zero before it runs.
- Copying the WaitGroup into a function parameter.
- Forgetting Done on an early return path. Use defer.
- Calling Done more times than Add which panics with a negative counter.
- Reusing a WaitGroup for a new batch before the previous Wait has returned.

> **Golden Rule**
> 
> Add before you start and defer Done as the first line of the goroutine. On Go 1.25 or newer prefer wg.Go which does both for you.

---

## 7. Interview Questions

WaitGroup questions appear in almost every concurrency round.

| Question | Short answer |
|---|---|
| What does a WaitGroup do? | Lets one goroutine wait until a set of goroutines finish |
| Why call Add before the go statement? | So Wait never sees zero before the goroutine is counted |
| What happens if you copy a WaitGroup? | Done lowers the copy and the original never reaches zero |
| What happens with a negative counter? | The program panics |
| What does WaitGroup.Go do? | Adds one and runs the function and calls Done when it returns |

---

## 8. Quick Revision

The rules of WaitGroup.

- Add raises the count and Done lowers it.
- Wait blocks until the count is zero.
- Pass a pointer and never copy it.
- defer Done at the top of each goroutine.
- Go 1.25 added wg.Go to start and track a goroutine in one call.

The next lesson **The Go Scheduler** looks under the hood at how goroutines are placed onto threads.

