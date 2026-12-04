# Buffered Channels

*Go › Channels*

Source: https://algorithmxlr8.io/languages/go/module-17-channels/go-buffered-channels

A buffered channel has a small queue inside it. Senders can drop values into the queue without waiting for a receiver until the queue is full. Receivers take values out in the same order they went in. This lets fast and slow goroutines work at slightly different speeds without blocking each other on every value.

![A sender puts values into a buffer with capacity three holding Totapuri Neelam and Banganapalli and the receiver takes the oldest value first](../images/go-buffered-channels/overview.png)

*A buffered channel holds values in first in first out order*

This lesson shows how to create a buffered channel and when its sends and receives block. You will learn what len and cap report and how a buffered channel can limit how many goroutines do something at once. The demo moves mango crates through a pulp factory.

---

## 1. The Problem

With an unbuffered channel the faster side always waits for the slower one.

### 1.1 A story from Chittoor

> 💡 **Step by Step**
> 
> - Naveen runs a mango pulp unit near Chittoor that takes crates from trucks and feeds them to pulping machines.
> - His developer Divya first passed crates over an unbuffered channel so the unloading goroutine waited on every single crate.
> - Short pauses at the pulper stalled unloading even though there was floor space for a few crates.
> - Divya gave the channel a buffer of three and also used a second buffered channel so only two pulpers ran at once.

> 💡 **Think of It Like This**
> 
> Think of the conveyor belt between the truck bay and the pulper. It can hold three crates. Workers keep loading while there is room and stop only when the belt is full. The pulper takes the crate that has been on the belt longest.
> 
> **The belt is the buffer. Three crates of room is the capacity. Loading is a send and the pulper taking a crate is a receive. Stopping when the belt is full is a blocked send.**

---

## 2. Creating and Using One

Pass a capacity as the second argument to make.

| Code | Meaning |
|---|---|
| `make(chan string, 3)` | A channel that holds up to three strings |
| `len(ch)` | How many values are waiting in the buffer right now |
| `cap(ch)` | The fixed size of the buffer |
| `make(chan T, 0)` | Same as an unbuffered channel |

---

## 3. When It Blocks

The buffer changes when a goroutine has to wait.

![Sends move the buffer from empty to partly full to full and receives move it back while a receive on an empty buffer waits and a send on a full buffer waits](../images/go-buffered-channels/states.png)

*A buffered channel blocks only when it is empty or full*

1. A send succeeds at once while there is free space.
2. A send blocks when the buffer is full until a receive makes room.
3. A receive succeeds at once while values are waiting.
4. A receive blocks when the buffer is empty until a send arrives.
5. Filling the buffer in main with nobody receiving still deadlocks once it is full.

A buffered channel is still a synchronization tool but a weaker one. A send no longer tells you that a receiver has the value. It only tells you the value is in the queue.

---

## 4. Buffered Channels as a Limit

A channel of empty structs with capacity n works as a counting semaphore. Each goroutine sends before the work and receives after it. Only n sends can be in the buffer at once so only n goroutines do the work at the same time. The type `struct{}` takes no memory which makes it the usual choice for pure signals.

---

## 5. Full Demo Program

This program uses `WaitGroup.Go` so it needs Go 1.25 or newer.

```go
package main

import (
	"fmt"
	"sync"
	"sync/atomic"
)

func main() {
	crates := make(chan string, 3)
	crates <- "Totapuri"
	crates <- "Neelam"
	crates <- "Banganapalli"
	fmt.Println("len:", len(crates), "cap:", cap(crates))

	fmt.Println("first out:", <-crates)
	crates <- "Alphonso"
	for range 3 {
		fmt.Println("next out:", <-crates)
	}
	fmt.Println("len after draining:", len(crates))

	slots := make(chan struct{}, 2)
	var running, peak atomic.Int32
	var wg sync.WaitGroup
	pulp := make([]int, 6)
	for i := range 6 {
		wg.Go(func() {
			slots <- struct{}{}
			n := running.Add(1)
			for {
				p := peak.Load()
				if n <= p || peak.CompareAndSwap(p, n) {
					break
				}
			}
			pulp[i] = (i + 1) * 40
			running.Add(-1)
			<-slots
		})
	}
	wg.Wait()
	fmt.Println("pulp litres:", pulp)
	fmt.Println("never more than 2 pulpers at once:", peak.Load() <= 2)
}
```

Save it as mango.go and run `go run -race mango.go` to see the output below.

```plaintext
len: 3 cap: 3
first out: Totapuri
next out: Neelam
next out: Banganapalli
next out: Alphonso
len after draining: 0
pulp litres: [40 80 120 160 200 240]
never more than 2 pulpers at once: true
```

1. main sends three crates with no receiver and none of the sends block because the buffer has room.
2. len reports three values waiting and cap reports the size of three.
3. The first receive returns Totapuri because the oldest value comes out first.
4. That frees a place so the Alphonso send also succeeds without blocking.
5. Six pulping goroutines share a buffered channel of size two so at most two hold a slot at the same time.
6. An atomic counter records the highest number running at once and it never goes above two.

Try these changes yourself.

- Send a fourth crate before the first receive and read the deadlock error.
- Change the slot capacity to one and confirm the peak drops to one.
- Print `len(crates)` after every receive to watch the queue shrink.

---

## 6. Common Mistakes

A buffer can hide bugs as easily as it fixes them.

- Adding a buffer to make a deadlock go away without understanding why it happened.
- Assuming a successful send means the receiver has processed the value.
- Choosing a huge buffer that hides a slow consumer until memory runs out.
- Using len on a channel to make decisions when other goroutines change it at the same time.

> **Golden Rule**
> 
> Pick a buffer size for a reason such as a known burst or a concurrency limit. Start unbuffered when in doubt.

---

## 7. Interview Questions

Buffered channel questions test whether you understand blocking.

| Question | Short answer |
|---|---|
| When does a send on a buffered channel block? | When the buffer is full |
| When does a receive block? | When the buffer is empty |
| What do len and cap return? | Values waiting now and the buffer size |
| In what order do values come out? | First in first out |
| How do you limit concurrency with a channel? | Use a buffered channel of size n as a semaphore |

---

## 8. Quick Revision

Key points.

- make with a size creates a buffered channel.
- Sends block only when full and receives only when empty.
- Values leave in the order they arrived.
- A buffered send does not prove the value was received.
- A channel of struct with capacity n limits work to n goroutines.

The next lesson **Closing and Ranging over Channels** shows how a sender says there are no more values.

