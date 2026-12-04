# Cancellation with Context

*Go › Context*

Source: https://algorithmxlr8.io/languages/go/module-20-context/go-cancellation-with-context

Cancellation means telling goroutines to stop because their work is no longer needed. In Go you do it with `context.WithCancel` which gives you a child context and a cancel function. Calling cancel closes the Done channel and every goroutine that watches it returns cleanly.

![The main goroutine reads four crate labels and cancels with the cause truck is full and the producer goroutine sees Done and closes its channel](../images/go-cancellation-with-context/overview.png)

*Main cancels and the producer stops*

This lesson shows the cancel pattern step by step. You will write a goroutine that listens with `select` and learn why it prevents goroutine leaks. You will also attach a reason to the cancel with `WithCancelCause` and read it back with `context.Cause`.

---

## 1. Goroutines That Never Stop

A goroutine runs until its function returns. If nothing tells it to return it can live for the rest of the program.

### 1.1 A story from Mandi

> 💡 **Step by Step**
> 
> - Vikram runs an apple packing shed in Mandi that prints labels for crates loaded onto trucks.
> - His developer Sheetal wrote a goroutine that generates label numbers into a channel.
> - When a truck was full the loader stopped reading but the generator goroutine stayed blocked on its send.
> - After a week of trucks the service held thousands of stuck goroutines and its memory kept growing.
> - Sheetal passed a context to the generator and called cancel when each truck was full so every generator exited.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of a factory siren at the end of a shift. Every worker hears the same siren and puts down their tools. Nobody needs to be told one by one.
> 
> **The siren is the cancel function. The sound reaching every corner is the Done channel being closed. Workers putting down tools are goroutines returning from their loop.**

---

## 2. The Cancel Pattern

There are three parts and each one has a job.

```go
ctx, cancel := context.WithCancel(parent)
defer cancel()
go worker(ctx)
```

| Part | Job |
|---|---|
| `context.WithCancel(parent)` | Makes a child context that can be cancelled |
| `cancel()` | Closes Done for this context and all its children |
| `defer cancel()` | Frees the child even if the function returns early |
| `ctx.Err()` | Returns `context.Canceled` after cancel |

Calling cancel more than once is safe. Only the first call has an effect. That is why a deferred cancel and an early cancel can live together.

---

## 3. Listening for Cancel

A goroutine listens by putting `ctx.Done()` in a select next to its real work.

![Each loop step runs a select that either returns when ctx.Done is ready or sends n and moves on to the next number](../images/go-cancellation-with-context/select.png)

*The select loop inside a cancellable goroutine*

```go
select {
case <-ctx.Done():
	return
case out <- n:
}
```

- If the consumer is reading then the send case wins and the loop goes on.
- If cancel was called then the Done case is ready and the goroutine returns.
- If both are ready select picks one at random. The next loop step will catch the cancel.

Long loops without channels can check with a quick non blocking test. Call `ctx.Err()` at the top of each step and return if it is not nil.

---

## 4. Why This Stops Leaks

A blocked goroutine is a leak. It holds its stack and every value it points to.

![Without ctx the producer blocks on send forever after the consumer stops and with ctx the consumer cancels and the producer returns](../images/go-cancellation-with-context/leak.png)

*A blocked sender leaks while a cancelled sender exits*

The rule is simple. Whoever starts a goroutine must also give it a way to stop. A context is the standard way to hand over that stop signal.

---

## 5. Giving a Reason with WithCancelCause

Since Go 1.20 you can say why a context was cancelled.

- `context.WithCancelCause(parent)` returns a cancel function that takes an error.
- `ctx.Err()` still returns `context.Canceled` so old code keeps working.
- `context.Cause(ctx)` returns the error you passed to cancel.
- Passing nil as the cause makes Cause return `context.Canceled`.

---

## 6. Full Example

A producer sends crate labels until the truck is full. Main reads four and cancels with a reason. The program needs Go 1.20 or newer for `WithCancelCause` and `context.Cause`.

```go
package main

import (
	"context"
	"errors"
	"fmt"
)

func crateLabels(ctx context.Context) <-chan int {
	out := make(chan int)
	go func() {
		defer close(out)
		for n := 1; ; n++ {
			select {
			case <-ctx.Done():
				return
			case out <- n:
			}
		}
	}()
	return out
}

var errTruckFull = errors.New("truck is full")

func main() {
	ctx, cancel := context.WithCancelCause(context.Background())
	defer cancel(nil)

	labels := crateLabels(ctx)
	loaded := 0
	for label := range labels {
		fmt.Println("loading crate", label)
		loaded++
		if loaded == 4 {
			cancel(errTruckFull)
			break
		}
	}

	for range labels {
	}
	fmt.Println("producer closed its channel")
	fmt.Println("err:", ctx.Err())
	fmt.Println("cause:", context.Cause(ctx))
	fmt.Println("cause is truck full:", errors.Is(context.Cause(ctx), errTruckFull))
	fmt.Println("crates loaded:", loaded)
}
```

Save it as crates.go and run `go run -race crates.go` to get this output.

```plaintext
loading crate 1
loading crate 2
loading crate 3
loading crate 4
producer closed its channel
err: context canceled
cause: truck is full
cause is truck full: true
crates loaded: 4
```

1. The producer sends 1 then 2 then 3 then 4 and main prints each one.
2. After the fourth label main cancels with `errTruckFull` and leaves the loop.
3. The producer sees Done in its select and returns which runs `close(out)`.
4. The empty range loop drains the channel and ends only when it is closed so main knows the producer finished.
5. `Err` reports context canceled while `Cause` reports truck is full.

Try these changes yourself.

- Remove the Done case from the select and watch the drain loop never end.
- Change the cancel call to `cancel(nil)` and print the cause again.
- Start three producers from the same context and stop all of them with one cancel.

---

## 7. Common Mistakes

Cancellation bugs are quiet. Nothing crashes and memory just grows.

- Ignoring the cancel function. `go vet` reports a lost cancel.
- Checking `ctx.Done` only once before a long loop instead of on every step.
- Sending on a channel without a select so the send blocks forever after cancel.
- Treating `context.Canceled` as a real failure in logs and alerts.

> **Golden Rule**
> 
> Every goroutine you start must watch `ctx.Done` in the same select as its blocking work. Call cancel with defer as soon as you create the context.

---

## 8. Interview Questions

These test whether you can stop goroutines safely.

| Question | Short answer |
|---|---|
| How do you stop a goroutine from outside? | Pass a context and have it return when Done closes |
| Is calling cancel twice safe? | Yes. Only the first call has an effect |
| What is a goroutine leak? | A goroutine that stays blocked forever and holds its memory |
| What does context.Cause return? | The error given to the cancel function of WithCancelCause |
| Why defer cancel? | It frees the child context on every return path |

---

## 9. Quick Revision

Keep these in mind.

- WithCancel returns a child context and a cancel function.
- Cancel closes Done and Err becomes `context.Canceled`.
- Put `ctx.Done` in the same select as each blocking send or receive.
- Defer cancel right after creating the context.
- WithCancelCause and context.Cause record why work stopped.

The next lesson **Timeouts and Deadlines** shows contexts that cancel themselves when time runs out.

