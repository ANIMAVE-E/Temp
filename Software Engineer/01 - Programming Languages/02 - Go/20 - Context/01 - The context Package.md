# The context Package

*Go › Context*

Source: https://algorithmxlr8.io/languages/go/module-20-context/go-the-context-package

The `context` package carries a cancel signal and a deadline and a few request scoped values from one function to the next. Almost every Go server passes a `context.Context` as the first argument of functions that do slow work like database queries or HTTP calls. When the caller stops caring every function down the chain hears about it.

![A request creates a ctx that flows to the handler and on to a database query and a payment API call and the client hanging up cancels it](../images/go-the-context-package/overview.png)

*One context flows through every call made for a request*

This lesson introduces the Context interface and its four methods and the two root contexts. You will see how contexts form a tree where cancelling a parent stops all its children. The next three lessons go deeper into cancelling and timeouts and values.

---

## 1. Why Go Needed Context

A server starts goroutines for every request. Without a shared signal those goroutines keep working after nobody wants the result.

### 1.1 A story from Machilipatnam

> 💡 **Step by Step**
> 
> - Ravi Teja runs a fish auction app in Machilipatnam where buyers check live prices from the harbour.
> - His developer Sravani wrote a handler that queried three boats and the price database for each request.
> - Buyers on weak mobile networks often closed the app before the page loaded.
> - The server kept running every query to the end and the database stayed busy with answers nobody read.
> - Sravani passed the request context into each call and the work now stops as soon as the buyer leaves.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of a wedding caterer who sends cooks and helpers and a decorator for one event. If the family calls off the event the caterer makes one phone call and every team packs up.
> 
> **The event booking is the context. The cooks and helpers are goroutines started for it. The phone call is cancel. Each team checking its phone is a goroutine watching `ctx.Done`.**

---

## 2. The Context Interface

A Context is an interface with four methods. You almost never implement it yourself.

![The Context interface has Done and Err and Deadline and Value and a goroutine selects on it then stops and returns ctx.Err](../images/go-the-context-package/iface.png)

*The four methods of context.Context*

| Method | Returns | Meaning |
|---|---|---|
| `Done()` | `<-chan struct{}` | Closed when the work should stop |
| `Err()` | `error` | nil while alive and then Canceled or DeadlineExceeded |
| `Deadline()` | time and a bool | When the context will end on its own if it has a limit |
| `Value(key)` | `any` | A request scoped value stored under key |

The Done channel is the heart of it. A closed channel can be read by any number of goroutines at once so one close reaches every listener.

---

## 3. Root Contexts

Every context tree starts from a root. There are two and both are never cancelled.

- `context.Background()` is the root for main and for tests and for the top of a server.
- `context.TODO()` behaves the same and marks a place where you have not decided which context to pass yet.
- An HTTP server gives each request its own context through `r.Context()` so you rarely need a root inside handlers.

---

## 4. Contexts Form a Tree

You never change a context. You wrap it to make a child with extra behaviour.

![Background is the root and trip is made with WithCancel and two boats are children of trip and calling cancelTrip closes Done for both boats](../images/go-the-context-package/tree.png)

*Cancelling a parent cancels every child*

1. `context.WithCancel(parent)` returns a child and a cancel function.
2. Cancelling a parent closes the Done channel of every child and grandchild.
3. Cancelling a child never affects its parent or its siblings.
4. Each `With` function returns a cancel function that you must call to free resources.

---

## 5. Full Example

A fishing trip context has two boat contexts as children. Each boat goroutine waits for its Done channel. The code needs Go 1.22 or newer.

```go
package main

import (
	"context"
	"fmt"
	"slices"
	"sync"
)

func packNets(ctx context.Context, boat string, done chan<- string) {
	<-ctx.Done()
	done <- boat + " stopped: " + ctx.Err().Error()
}

func main() {
	root := context.Background()
	fmt.Println("root error:", root.Err())

	trip, cancelTrip := context.WithCancel(root)
	boatA, cancelA := context.WithCancel(trip)
	defer cancelA()
	boatB, cancelB := context.WithCancel(trip)
	defer cancelB()

	done := make(chan string, 2)
	var wg sync.WaitGroup
	for _, b := range []struct {
		name string
		ctx  context.Context
	}{{"boat A", boatA}, {"boat B", boatB}} {
		wg.Add(1)
		go func() {
			defer wg.Done()
			packNets(b.ctx, b.name, done)
		}()
	}

	fmt.Println("before cancel, trip error:", trip.Err())
	cancelTrip()
	wg.Wait()
	close(done)

	var msgs []string
	for msg := range done {
		msgs = append(msgs, msg)
	}
	slices.Sort(msgs)
	for _, m := range msgs {
		fmt.Println(m)
	}
	fmt.Println("after cancel, trip error:", trip.Err())
	fmt.Println("root still alive:", root.Err() == nil)
}
```

Save it as tree.go and run `go run tree.go` to see this output.

```plaintext
root error: <nil>
before cancel, trip error: <nil>
boat A stopped: context canceled
boat B stopped: context canceled
after cancel, trip error: context canceled
root still alive: true
```

1. The root context has a nil error and stays alive for the whole program.
2. Before cancel the trip context also has a nil error.
3. One call to `cancelTrip` closes the Done channels of both boats.
4. Each boat reads `ctx.Err` and reports `context canceled`.
5. The messages are sorted before printing so goroutine timing never changes the output.

Try these changes yourself.

- Call `cancelA` instead of `cancelTrip` and see that only boat A stops. You will need to stop boat B too before `wg.Wait`.
- Print `trip.Err() == context.Canceled` after the cancel.
- Replace `context.Background` with `context.TODO` and confirm nothing changes.

---

## 6. Rules for Using Context

The Go team gives a short list of rules that every codebase follows.

- Pass ctx as the first parameter and name it `ctx`.
- Do not store a context inside a struct. Pass it to each call.
- Never pass a nil context. Use `context.TODO` if unsure.
- A context is safe to share between many goroutines.

---

## 7. Common Mistakes

These show up often in code reviews.

- Creating a fresh `context.Background` deep inside a handler and losing the request cancel signal.
- Forgetting to call the cancel function which leaks the child until the parent ends.
- Starting a goroutine that never checks `ctx.Done` so it cannot be stopped.
- Putting optional function arguments into context values.

> **Golden Rule**
> 
> Take the context from your caller and hand it to everything you call. Only main and tests should create a root.

---

## 8. Interview Questions

Context questions are standard in Go backend interviews.

| Question | Short answer |
|---|---|
| What does a context carry? | A cancel signal and a deadline and request scoped values |
| Background or TODO? | Background for real roots and TODO as a marker for code not yet wired |
| Does cancelling a child cancel its parent? | No. Cancel flows only down the tree |
| Why is Done a channel? | Closing it wakes every goroutine that waits on it |
| Should a struct hold a context? | No. Pass it as the first argument of each call |

---

## 9. Quick Revision

Five lines to remember.

- Context carries cancel signals and deadlines and values across calls.
- Its methods are Done and Err and Deadline and Value.
- Background and TODO are roots that are never cancelled.
- Children are made by wrapping and cancel flows down only.
- Pass ctx first and never store it in a struct.

The next lesson **Cancellation with Context** shows how to stop goroutines cleanly with `WithCancel` and the Done channel.

