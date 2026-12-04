# Timeouts and Deadlines

*Go › Context*

Source: https://algorithmxlr8.io/languages/go/module-20-context/go-timeouts-and-deadlines

A timeout says how long a piece of work may take. A deadline says the exact moment by which it must finish. Go gives you both through `context.WithTimeout` and `context.WithDeadline`. When time runs out the context cancels itself and every function using it can stop.

![WithTimeout starts a runtime timer and either the work ends first and returns nil or the timer fires and Done closes with DeadlineExceeded](../images/go-timeouts-and-deadlines/overview.png)

*A timeout is a race between the work and a timer*

This lesson shows how to create timed contexts and how to tell a timeout apart from a normal cancel. You will see why a child can never outlive its parent's deadline and how to split one request budget across several calls. A full program checks two weaving jobs against a time limit.

---

## 1. Why Every Network Call Needs a Limit

A call without a limit trusts the other side to answer. Sooner or later it will not.

### 1.1 A story from Mau

> 💡 **Step by Step**
> 
> - Imran runs a handloom saree cooperative in Mau that sells through a small Go API.
> - His developer Kavita called a shipping partner to get courier rates for every order.
> - One afternoon the partner's server hung without closing connections.
> - Each checkout request waited forever and the API ran out of free connections within minutes.
> - Kavita wrapped the call in a two second timeout so checkout now shows a fallback rate and moves on.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of a pressure cooker whistle. You do not stand and watch the dal. You set a count of whistles and when it is reached you turn off the stove whatever the state of the dal.
> 
> **The whistle count is the timeout. The moment the last whistle blows is the deadline. Turning off the stove is the context closing its Done channel. The dal is the work that must stop.**

---

## 2. Timeout or Deadline

Both functions return a child context and a cancel function. They differ only in how you give the time.

| Function | You pass | Good for |
|---|---|---|
| `WithTimeout(parent, d)` | A duration like 2 seconds | Most calls where you think in how long |
| `WithDeadline(parent, t)` | A clock time | Passing a fixed end time between services |
| `WithTimeoutCause` | A duration and an error | Recording why the limit was set |

`WithTimeout(parent, d)` is just `WithDeadline(parent, time.Now().Add(d))`. Always defer the cancel function. It stops the timer early when the work finishes in time.

---

## 3. Telling a Timeout Apart

When a timed context ends on its own `ctx.Err()` returns `context.DeadlineExceeded`. A manual cancel returns `context.Canceled` instead.

```go
if errors.Is(err, context.DeadlineExceeded) {
	return fallbackRate, nil
}
```

- Use `errors.Is` because libraries often wrap the error.
- A timeout usually maps to HTTP 504 or a fallback value.
- A cancel usually means the caller left so you just stop quietly.

You can read the end time with `ctx.Deadline()`. It returns the time and a bool that is false when the context has no deadline at all.

---

## 4. Deadlines Flow Down the Tree

A child can shorten its parent's time but never extend it.

![A parent ends in one second and a child asks for one hour but the earlier deadline wins so the child also ends in one second](../images/go-timeouts-and-deadlines/inherit.png)

*A child never outlives its parent*

This is what makes timeouts safe across layers. A handler sets a limit for the whole request. Each inner call can set a tighter limit for itself. No inner call can accidentally run past the outer limit.

![A request handler with a two second budget runs a cache lookup then a database query with its own limit then a payment call and responds or returns 504](../images/go-timeouts-and-deadlines/budget.png)

*Splitting one request budget across calls*

---

## 5. Full Example

Two weaving jobs run against different limits. The program also checks deadline inheritance and a deadline that has already passed. It needs Go 1.21 or newer and uses only the standard library.

```go
package main

import (
	"context"
	"errors"
	"fmt"
	"time"
)

func weave(ctx context.Context, work time.Duration) error {
	select {
	case <-time.After(work):
		return nil
	case <-ctx.Done():
		return ctx.Err()
	}
}

func check(name string, work, limit time.Duration) {
	ctx, cancel := context.WithTimeout(context.Background(), limit)
	defer cancel()
	err := weave(ctx, work)
	switch {
	case err == nil:
		fmt.Println(name, "finished in time")
	case errors.Is(err, context.DeadlineExceeded):
		fmt.Println(name, "stopped:", err)
	}
}

func main() {
	check("cotton saree", 10*time.Millisecond, 500*time.Millisecond)
	check("silk saree", 2*time.Second, 50*time.Millisecond)

	_, hasDeadline := context.Background().Deadline()
	fmt.Println("background has a deadline:", hasDeadline)

	parent, cancelParent := context.WithTimeout(context.Background(), time.Second)
	defer cancelParent()
	child, cancelChild := context.WithTimeout(parent, time.Hour)
	defer cancelChild()
	pd, _ := parent.Deadline()
	cd, _ := child.Deadline()
	fmt.Println("child keeps the earlier parent deadline:", cd.Equal(pd))

	at := time.Now().Add(-time.Minute)
	late, cancelLate := context.WithDeadline(context.Background(), at)
	defer cancelLate()
	fmt.Println("deadline in the past:", late.Err())
}
```

Save it as looms.go and run `go run looms.go` to see this output.

```plaintext
cotton saree finished in time
silk saree stopped: context deadline exceeded
background has a deadline: false
child keeps the earlier parent deadline: true
deadline in the past: context deadline exceeded
```

1. `weave` waits for either its work timer or the Done channel.
2. The cotton job needs 10 ms and has 500 ms so it finishes in time.
3. The silk job needs 2 seconds and has 50 ms so the context ends first.
4. `context.Background` has no deadline so the bool is `false`.
5. The child asked for an hour but got the parent's one second deadline.
6. A deadline in the past gives a context that is already done.

Try these changes yourself.

- Use `WithTimeoutCause` on the silk job and print `context.Cause`.
- Give the child a shorter timeout than the parent and compare the deadlines again.
- Remove `defer cancel()` in `check` and run `go vet`.

---

## 6. Common Mistakes

Most timeout bugs come from a limit that never reaches the slow call.

- Creating the timed context but calling the slow function with a different context.
- Using a client or driver call that ignores context. Pick the version that takes ctx.
- Setting the inner timeout longer than the outer one and expecting it to apply.
- Comparing errors with `==` when the library wraps them.

> **Golden Rule**
> 
> Put a timeout on every call that leaves your process. Pass that context into the call itself or the limit does nothing.

---

## 7. Interview Questions

These come up when interviewers ask how you make services resilient.

| Question | Short answer |
|---|---|
| Timeout versus deadline? | A timeout is a duration and a deadline is a clock time |
| Which error means time ran out? | context.DeadlineExceeded |
| Can a child extend its parent deadline? | No. The earlier deadline always wins |
| Why defer cancel on a timed context? | It stops the timer and frees resources when work ends early |
| What does Deadline return for Background? | A zero time and false |

---

## 8. Quick Revision

The five things to remember.

- WithTimeout takes a duration and WithDeadline takes a clock time.
- When time runs out Err returns `context.DeadlineExceeded`.
- Check it with `errors.Is` and map it to a fallback or 504.
- A child gets the earlier of its own and its parent deadline.
- Defer cancel so the timer stops when work ends early.

The next lesson **Passing Values with Context** shows how to carry request IDs and similar data through the same context.

