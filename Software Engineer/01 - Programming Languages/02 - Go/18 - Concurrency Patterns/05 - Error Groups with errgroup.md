# Error Groups with errgroup

*Go › Concurrency Patterns*

Source: https://algorithmxlr8.io/languages/go/module-18-concurrency-patterns/go-error-groups-with-errgroup

Starting goroutines with a WaitGroup tells you when they finish but not whether they failed. The `errgroup` package from `golang.org/x/sync` adds error handling to that pattern. You start tasks with `Go` and `Wait` returns the first error any of them reported. With a context it also cancels the other tasks as soon as one fails.

![errgroup.WithContext creates a group and a context and three rate tasks for Katni Bhedaghat and Sihora are started with g.Go and g.Wait returns the first error](../images/go-error-groups-with-errgroup/overview.png)

*An error group waits for tasks and keeps the first error*

This lesson shows how to create a group and run tasks and read the result. You will learn how `WithContext` stops the remaining work and how `SetLimit` caps how many tasks run at once. The demo asks three marble quarries for their rates.

---

## 1. The Problem

A WaitGroup collects completion but errors need extra channels and locks.

### 1.1 A story from Jabalpur

> 💡 **Step by Step**
> 
> - Ankit trades marble slabs in Jabalpur and his app asks three quarries for daily rates at the same time.
> - His developer Shruti first used a WaitGroup plus a mutex protected error variable.
> - When one quarry was down the other two calls still waited their full two seconds for nothing.
> - Shruti switched to errgroup with a context so the first failure cancels the rest and the page answers at once.

> 💡 **Think of It Like This**
> 
> Think of a team sent to three quarries to bring back slab samples. The leader tells them that if any one of them finds the road closed they should phone everyone and all should come back.
> 
> **The leader is the group. Each person is a task started with Go. The phone call is the context being cancelled. The leader reporting the first problem back to the office is what Wait returns.**

---

## 2. The API

The package is small.

| Call | What it does |
|---|---|
| `var g errgroup.Group` | A zero value group ready to use with no context |
| `errgroup.WithContext(ctx)` | A group plus a context that is cancelled on the first error |
| `g.Go(func() error)` | Runs the function in a new goroutine |
| `g.Wait()` | Waits for all tasks and returns the first non nil error |
| `g.SetLimit(n)` | At most n tasks run at once and Go blocks when the limit is reached |
| `g.TryGo(func() error)` | Starts the task only if under the limit and reports whether it did |

Install the module with `go get golang.org/x/sync`. Only the first error is kept. Later errors are dropped so tasks that must report every failure should store them in their own slots.

---

## 3. Cancel on First Error

WithContext ties every task to one context.

![When the Bhedaghat task returns an error the group cancels the context and Katni and Sihora see ctx.Done and stop with context canceled and g.Wait returns the Bhedaghat error](../images/go-error-groups-with-errgroup/cancel.png)

*The first failure cancels the remaining tasks*

1. Each task receives the shared `ctx` and passes it to its slow call.
2. The Bhedaghat task fails at once and returns its error.
3. The group records that error and cancels the context.
4. The other two tasks are waiting in a select and see `ctx.Done` close so they stop.
5. Wait returns only the first error and the context errors are ignored.

Cancellation only helps if tasks actually watch the context. A task that ignores it runs to the end anyway.

---

## 4. Full Demo Program

The module requires golang.org/x/sync which needs Go 1.26 or newer as recorded in go.mod.

```plaintext
module example.com/marble

go 1.26.0

require golang.org/x/sync v0.25.0
```

```go
package main

import (
	"context"
	"errors"
	"fmt"
	"time"

	"golang.org/x/sync/errgroup"
)

var ErrQuarryDown = errors.New("quarry server down")

func fetchRate(ctx context.Context, quarry string) (int, error) {
	if quarry == "Bhedaghat" {
		return 0, fmt.Errorf("fetch %s: %w", quarry, ErrQuarryDown)
	}
	select {
	case <-time.After(2 * time.Second):
		return 90, nil
	case <-ctx.Done():
		return 0, ctx.Err()
	}
}

func main() {
	quarries := []string{"Katni", "Bhedaghat", "Sihora"}
	results := make([]string, len(quarries))

	g, ctx := errgroup.WithContext(context.Background())
	for i, q := range quarries {
		g.Go(func() error {
			rate, err := fetchRate(ctx, q)
			if err != nil {
				results[i] = q + ": " + err.Error()
				return err
			}
			results[i] = fmt.Sprint(q, ": Rs ", rate)
			return nil
		})
	}
	err := g.Wait()
	for _, r := range results {
		fmt.Println(r)
	}
	fmt.Println("group error:", err)
	fmt.Println("is quarry down:", errors.Is(err, ErrQuarryDown))

	var limited errgroup.Group
	limited.SetLimit(2)
	slabs := make([]int, 5)
	for i := range slabs {
		limited.Go(func() error {
			slabs[i] = (i + 1) * 12
			return nil
		})
	}
	fmt.Println("limited group error:", limited.Wait())
	fmt.Println("slab sizes:", slabs)
}
```

Run `go mod tidy` once and then `go run -race .` to see the output below.

```plaintext
Katni: context canceled
Bhedaghat: fetch Bhedaghat: quarry server down
Sihora: context canceled
group error: fetch Bhedaghat: quarry server down
is quarry down: true
limited group error: <nil>
slab sizes: [12 24 36 48 60]
```

1. Three tasks start and each writes its line into its own slot of `results`.
2. Bhedaghat fails and the group cancels the shared context.
3. Katni and Sihora stop at once with context canceled instead of waiting two seconds.
4. Wait returns the wrapped Bhedaghat error and `errors.Is` still finds the sentinel.
5. The second group uses SetLimit of two and fills five slab sizes with no error.

Try these changes yourself.

- Remove the Bhedaghat failure and see all three rates arrive after two seconds.
- Make `fetchRate` ignore the context and measure how long Wait takes.
- Use `TryGo` with a limit of one and count how many tasks were refused.

---

## 5. Common Mistakes

errgroup is simple but these slips are common.

- Using the parent context inside tasks instead of the one returned by WithContext.
- Expecting Wait to return every error when it keeps only the first.
- Reusing a WithContext group after Wait since its context is already cancelled.
- Writing to shared variables from tasks without giving each its own slot or a lock.

> **Golden Rule**
> 
> Pass the group context into every task and return errors instead of logging them. Let Wait decide what failed first.

---

## 6. Interview Questions

errgroup comes up whenever concurrent calls with failure handling are discussed.

| Question | Short answer |
|---|---|
| What does errgroup add over WaitGroup? | It collects the first error and can cancel other tasks |
| What does Wait return? | The first non nil error from any task or nil |
| What does WithContext do? | Returns a context that is cancelled when a task fails or Wait returns |
| How do you limit concurrency? | Call SetLimit before starting tasks |
| Where does errgroup live? | In golang.org/x/sync outside the standard library |

---

## 7. Quick Revision

The last lesson of this module in five lines.

- errgroup.Group runs tasks with Go and waits with Wait.
- Wait reports only the earliest failure and drops the rest.
- WithContext cancels the shared context on the first error.
- Tasks must watch the context for cancellation to help.
- SetLimit and TryGo cap the number of running tasks.

This completes Module 18. The next lesson **sync.Mutex** starts the next module with locks for protecting shared data.

