# The select Statement

*Go › Channels*

Source: https://algorithmxlr8.io/languages/go/module-17-channels/go-the-select-statement

A receive waits on one channel. Real programs often wait on several at once such as new work and a stop signal or two data sources. The `select` statement waits on many channel operations and runs whichever one becomes ready first. It looks like a switch but every case is a send or a receive.

![Two channels carrying leaf weights from the upper and lower gardens feed one select which runs the first ready case and adds to that garden total](../images/go-the-select-statement/overview.png)

*select waits on several channels at once*

This lesson explains how select chooses a case and what default does. You will learn the for select loop and the trick of setting a finished channel to nil. The demo totals tea leaf from two gardens and tries a dryer without waiting.

---

## 1. The Problem

Reading two channels one after the other makes the faster one wait for the slower one. The order of arrival is not under your control so a fixed reading order is the wrong tool.

### 1.1 A story from Dibrugarh

> 💡 **Step by Step**
> 
> - Bikash manages a tea estate near Dibrugarh where two gardens send plucked leaf weights to the factory.
> - His developer Pallavi first read the upper garden channel and then the lower one in turn.
> - When the upper garden paused for lunch the lower garden weights piled up unread.
> - Pallavi used select so the factory takes whichever garden has a weight ready.

> 💡 **Think of It Like This**
> 
> Think of a factory clerk with two windows in front of the desk. One opens to the upper garden and one to the lower garden. The clerk serves whichever window has someone standing at it. If both have people the clerk picks either one.
> 
> **The clerk is select. Each window is one branch of the select. Serving whoever is ready is how select runs whichever branch is ready first. A clerk who walks away when nobody is there is the default branch of the statement.**

---

## 2. Syntax

Each case holds one channel operation.

```go
select {
case k := <-upper:
	upperKg += k
case k := <-lower:
	lowerKg += k
case dryer <- batch:
	fmt.Println("sent")
default:
	fmt.Println("nothing ready")
}
```

| Case form | Meaning |
|---|---|
| `case v := <-ch` | Receive a value |
| `case v, ok := <-ch` | Receive and learn whether the channel is closed |
| `case ch <- v` | Send a value |
| `default` | Runs at once when no other case is ready |

---

## 3. How select Chooses

The rules are short and worth knowing exactly.

![When select starts it runs the single ready case or picks one ready case at random or runs default when nothing is ready or blocks until a case is ready if there is no default](../images/go-the-select-statement/choose.png)

*How select decides which case runs*

1. All channel expressions in the cases are evaluated once when select starts.
2. If exactly one case can proceed it runs.
3. If several can proceed one is picked at random so no channel is always favoured.
4. If none can proceed and there is a default it runs at once.
5. With no default select blocks until a case is ready. An empty `select {}` blocks forever.

### 3.1 Nil channels switch off a case

A send or receive on a nil channel never proceeds. Setting a channel variable to nil after it closes removes its case from the select. That is how the demo keeps reading one garden after the other has finished.

---

## 4. Full Demo Program

This program runs on any recent Go version.

```go
package main

import "fmt"

func garden(kgs []int) <-chan int {
	out := make(chan int)
	go func() {
		defer close(out)
		for _, k := range kgs {
			out <- k
		}
	}()
	return out
}

func main() {
	upper := garden([]int{42, 38, 45})
	lower := garden([]int{30, 33})

	upperKg, lowerKg := 0, 0
	for upper != nil || lower != nil {
		select {
		case k, ok := <-upper:
			if !ok {
				upper = nil
				continue
			}
			upperKg += k
		case k, ok := <-lower:
			if !ok {
				lower = nil
				continue
			}
			lowerKg += k
		}
	}
	fmt.Println("upper garden:", upperKg, "kg")
	fmt.Println("lower garden:", lowerKg, "kg")

	dryer := make(chan int, 1)
	for _, batch := range []int{1, 2} {
		select {
		case dryer <- batch:
			fmt.Println("batch", batch, "went into the dryer")
		default:
			fmt.Println("dryer busy, batch", batch, "waits on the floor")
		}
	}

	select {
	case msg := <-make(chan string):
		fmt.Println(msg)
	default:
		fmt.Println("no message from the factory office")
	}
}
```

Save it as tea.go and run `go run -race tea.go` to see the output below.

```plaintext
upper garden: 125 kg
lower garden: 63 kg
batch 1 went into the dryer
dryer busy, batch 2 waits on the floor
no message from the factory office
```

1. Each garden goroutine sends its weights and closes its channel.
2. The for select loop adds each weight to the total of whichever garden sent it.
3. When a channel closes ok is false so that variable is set to nil and its case goes quiet.
4. The loop ends once both channels are nil and the totals are printed after it so the order is fixed.
5. The dryer has room for one batch so the second send falls through to the `default` branch.
6. Receiving from a fresh channel with nobody sending also falls through to the `default` branch.

Try these changes yourself.

- Print each weight inside the cases and run several times to see the order change.
- Remove the lines that set a channel to nil and watch the loop spin on closed channels.
- Give the dryer a buffer of two and see both batches go in.

---

## 5. Common Mistakes

These make select loops spin or stall.

- Leaving a closed channel in a for select loop so its case fires again and again with zero values.
- Adding default to a loop that should wait which burns a CPU core.
- Expecting cases to be checked from top to bottom.
- Using break inside a case expecting it to leave the surrounding for loop. It only leaves the select.

> **Golden Rule**
> 
> Use select to wait on several channels and keep default for deliberate non blocking attempts. Nil out channels that have closed.

---

## 6. Interview Questions

select questions come up in every channels discussion.

| Question | Short answer |
|---|---|
| What does select do? | Waits on several channel operations and runs one that is ready |
| What if several cases are ready? | One is chosen at random |
| What does default do? | Runs immediately when no case is ready |
| How do you disable a case? | Set its channel to nil |
| What does an empty select do? | Blocks forever |

---

## 7. Quick Revision

The rules in brief.

- select runs one ready channel operation among its cases.
- Ties are broken at random.
- default makes the operation non blocking.
- A nil channel case is never chosen.
- break inside select leaves only the select.

The next lesson **Timeouts with select** combines select with timers so a wait cannot last forever.

