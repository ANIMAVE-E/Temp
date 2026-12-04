# Timeouts with select

*Go › Channels*

Source: https://algorithmxlr8.io/languages/go/module-17-channels/go-timeouts-with-select

A goroutine waiting on a channel will wait forever if the other side never answers. Real services cannot do that. They must give up after a limit and move on. Go builds timeouts from what you already know: a timer is just a channel that receives a value when time runs out and select can race it against the real work.

![Inside one select the supplier quote channel races against a 300 ms time.After channel and whichever is ready first decides whether the quote prints or the call times out](../images/go-timeouts-with-select/overview.png)

*A timeout is a race between work and a timer channel*

This lesson covers `time.After` and `time.NewTimer` and `time.NewTicker` inside select. You will learn the difference between a timeout per message and an overall deadline and how a small buffer stops goroutine leaks. The demo asks lock makers for quotes with a strict time limit.

---

## 1. The Problem

One slow dependency should not freeze every caller.

### 1.1 A story from Dindigul

> 💡 **Step by Step**
> 
> - Selvam sells padlocks from Dindigul and his ordering app asks several small workshops for a price.
> - One workshop's server often hung so the app hung with it and customers saw a spinning screen.
> - His developer Revathi wrapped each request in a select with a 300 millisecond timer.
> - Slow workshops are now skipped and the app shows the quotes that did arrive in time.

> 💡 **Think of It Like This**
> 
> Think of calling a supplier while watching the wall clock. You decide to wait three minutes for a callback. If the phone rings first you take the price. If the clock hand reaches three minutes first you call the next supplier.
> 
> **The phone is the result channel. The clock is the timer channel. Watching both at once is select. Hanging up when the clock wins is the timeout branch.**

---

## 2. Timer Tools

The time package offers three channel based tools.

| Tool | What it gives you |
|---|---|
| `time.After(d)` | A channel that receives once after d |
| `time.NewTimer(d)` | A Timer with a channel C that you can Stop or Reset |
| `time.NewTicker(d)` | A Ticker whose channel C receives every d until Stop |

Since Go 1.23 timers and tickers that are no longer referenced are garbage collected even if you never call Stop. Stopping them is still good practice because it shows intent and frees them at once.

---

## 3. Two Kinds of Limits

Where you create the timer decides what it limits.

### 3.1 Timeout per message

Calling `time.After` inside each select gives every wait its own fresh limit. The demo uses this for each supplier.

### 3.2 Overall deadline

Creating one timer before a loop and using it in every select gives the whole loop a single deadline. In the demo the stock checks must all finish within 500 milliseconds. For deadlines that must flow through many functions the context package is the usual choice.

---

## 4. Avoiding Leaks

When the timer wins the select is gone but the worker goroutine may still try to send.

![With an unbuffered result channel a late send blocks forever after the select left so the goroutine leaks while with a buffer of one the late send fits and the goroutine exits and is collected](../images/go-timeouts-with-select/leak.png)

*A buffer of one lets a late worker finish*

1. With an unbuffered channel the late send has no receiver and blocks forever.
2. That goroutine and everything it holds stay in memory for the life of the program.
3. With a buffer of one the late value goes into the buffer and the goroutine returns.
4. The channel and value are then garbage collected because nothing refers to them.

---

## 5. Full Demo Program

This program runs on Go 1.23 or newer which matches the timer behaviour described above.

```go
package main

import (
	"fmt"
	"time"
)

func supplier(name string, delay time.Duration) <-chan string {
	out := make(chan string, 1)
	go func() {
		time.Sleep(delay)
		out <- name + " quoted Rs 180 per lock"
	}()
	return out
}

func ask(name string, delay, limit time.Duration) {
	select {
	case quote := <-supplier(name, delay):
		fmt.Println(quote)
	case <-time.After(limit):
		fmt.Println(name, "timed out, moving on")
	}
}

func main() {
	ask("Nagal Nagar works", 10*time.Millisecond, 300*time.Millisecond)
	ask("Begambur works", 2*time.Second, 300*time.Millisecond)

	ticker := time.NewTicker(30 * time.Millisecond)
	defer ticker.Stop()
	deadline := time.NewTimer(500 * time.Millisecond)
	defer deadline.Stop()

	checks := 0
	for checks < 3 {
		select {
		case <-ticker.C:
			checks++
			fmt.Println("stock check", checks)
		case <-deadline.C:
			fmt.Println("shift over before three checks")
			return
		}
	}
	fmt.Println("three checks done before the deadline")
}
```

Save it as locks.go and run `go run -race locks.go` to see the output below.

```plaintext
Nagal Nagar works quoted Rs 180 per lock
Begambur works timed out, moving on
stock check 1
stock check 2
stock check 3
three checks done before the deadline
```

1. The first supplier answers in 10 milliseconds which beats the 300 millisecond timer.
2. The second supplier needs two seconds so the timer case runs and the app moves on.
3. Its goroutine later sends into a buffer of one and exits without leaking.
4. A ticker fires every 30 milliseconds and the loop counts three stock checks.
5. One deadline timer covers the whole loop and the checks finish long before it.

Try these changes yourself.

- Make the ticker 300 milliseconds and watch the deadline end the shift early.
- Change the supplier channel to unbuffered and think about where the late goroutine waits.
- Move `time.After` outside a loop and see how the meaning changes to one deadline.

---

## 6. Common Mistakes

Timeouts are simple to write and easy to get subtly wrong.

- Leaving the result channel unbuffered so late workers leak.
- Creating `time.After` inside a loop when one overall deadline was meant.
- Using `time.Sleep` and then checking a channel which waits the full time even when the answer came early.
- Forgetting that a timeout stops the waiting and not the work itself.

> **Golden Rule**
> 
> Race the work against a timer in select and give the result channel a buffer of one so a late worker can always finish.

---

## 7. Interview Questions

Timeout patterns are a standard Go system design follow up.

| Question | Short answer |
|---|---|
| How do you add a timeout to a channel receive? | select on the channel and on time.After |
| What does a Ticker do? | Sends on its channel at a fixed interval until stopped |
| How do you avoid leaking the worker on timeout? | Give its result channel a buffer of one |
| Does the timeout cancel the work? | No. It only stops the waiting |
| What changed for timers in Go 1.23? | Unreferenced timers are collected even without Stop |

---

## 8. Quick Revision

This completes the channels module.

- A timer is a channel that receives when time is up.
- select races the work against the timer.
- time.After inside a select is a per message limit.
- One timer outside a loop is an overall deadline.
- A buffer of one prevents leaks after a timeout.

This completes Module 17. The next lesson **Worker Pools** starts Module 18 with a fixed team of goroutines sharing a queue of jobs.

