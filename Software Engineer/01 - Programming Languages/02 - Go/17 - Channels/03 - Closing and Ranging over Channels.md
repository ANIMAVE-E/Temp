# Closing and Ranging over Channels

*Go › Channels*

Source: https://algorithmxlr8.io/languages/go/module-17-channels/go-closing-and-ranging-over-channels

A receiver often needs to know when a sender has nothing more to send. Go lets the sender close the channel. After that receivers drain whatever is left and then learn the channel is finished. A `for range` loop over a channel uses this to stop cleanly without any counting.

![The pack goroutine sends four boxes on the grams channel and then closes it so the range loop in main ends and main prints the total of 2500](../images/go-closing-and-ranging-over-channels/overview.png)

*Closing a channel ends a range loop over it*

This lesson covers `close` and the two value receive and ranging over a channel. You will learn who should close a channel and the two actions that panic. You will also see how closing one channel wakes many goroutines at once. The demo packs sweet boxes at a temple town shop.

---

## 1. The Problem

A receiver that does not know how many values will come cannot stop safely.

### 1.1 A story from Deoghar

> 💡 **Step by Step**
> 
> - Sanjay runs a peda shop near the temple in Deoghar and his billing app packs orders in a goroutine.
> - His developer Archana first told the receiver to expect exactly ten boxes.
> - One evening an order had only seven boxes and the receiver waited forever for the other three.
> - Archana made the packing goroutine close the channel when done and the receiver now uses range and stops on its own.

> 💡 **Think of It Like This**
> 
> Think of the shop counter at the end of the day. The packer keeps passing boxes until the last one and then pulls the shutter halfway down. The billing clerk knows there will be no more boxes and totals the day.
> 
> **Passing boxes is sending. Pulling the shutter is close. The clerk noticing the shutter is the range loop ending. A late customer pushing a box through a shut counter is a send on a closed channel and that is an error.**

---

## 2. Closing a Channel

The built in `close(ch)` marks a channel as finished.

| Action on a closed channel | Result |
|---|---|
| Receive while values remain | Gets the next buffered value as normal |
| Receive after it is drained | Returns the zero value at once |
| Two value receive | ok is false once it is closed and drained |
| Send | Panics with send on closed channel |
| Close again | Panics with close of closed channel |

```go
v, ok := <-grams
if !ok {
	fmt.Println("no more boxes")
}
```

---

## 3. Ranging over a Channel

A for range loop receives values until the channel is closed and drained.

```go
for g := range grams {
	total += g
}
```

1. Each iteration receives one value and blocks while the channel is open and empty.
2. When the channel is closed and no values remain the loop ends.
3. If nobody ever closes the channel the loop waits forever.

### 3.1 Who closes

Only the sender should close and only when it is sure no more sends will happen. Receivers never close a channel they read from. With several senders a coordinator closes after all of them finish, often after a WaitGroup.

---

## 4. Closing as a Broadcast

A send wakes one receiver but a close wakes every receiver at the same moment.

![main closes shopOpen and every goroutine waiting to receive from it returns at once and each writes its own slot which main prints after Wait](../images/go-closing-and-ranging-over-channels/broadcast.png)

*close wakes all waiting receivers*

This makes a channel of `struct{}` a simple start or stop signal for any number of goroutines. The context package uses the same idea for its Done channel.

---

## 5. Full Demo Program

This program uses `WaitGroup.Go` so it needs Go 1.25 or newer.

```go
package main

import (
	"fmt"
	"sync"
)

func pack(boxes int, out chan int) {
	for b := 1; b <= boxes; b++ {
		out <- b * 250
	}
	close(out)
}

func main() {
	grams := make(chan int)
	go pack(4, grams)

	total := 0
	for g := range grams {
		fmt.Println("box of", g, "grams")
		total += g
	}
	fmt.Println("total grams:", total)

	v, ok := <-grams
	fmt.Println("after close:", v, ok)

	shopOpen := make(chan struct{})
	counters := make([]string, 3)
	var wg sync.WaitGroup
	for i := range 3 {
		wg.Go(func() {
			<-shopOpen
			counters[i] = fmt.Sprint("counter ", i+1, " serving")
		})
	}
	close(shopOpen)
	wg.Wait()
	for _, c := range counters {
		fmt.Println(c)
	}

	defer func() {
		fmt.Println("recovered:", recover())
	}()
	grams2 := make(chan int, 1)
	close(grams2)
	grams2 <- 500
}
```

Save it as peda.go and run `go run -race peda.go` to see the output below.

```plaintext
box of 250 grams
box of 500 grams
box of 750 grams
box of 1000 grams
total grams: 2500
after close: 0 false
counter 1 serving
counter 2 serving
counter 3 serving
recovered: send on closed channel
```

1. `pack` sends four box weights and then closes the channel.
2. The range loop in main prints each box and stops after the fourth on its own.
3. A receive after the close returns the zero value 0 with `ok` set to `false`.
4. Three goroutines wait on `shopOpen` and one close releases all of them.
5. Sending on a closed channel panics and the deferred recover prints the message.

Try these changes yourself.

- Remove `close(out)` from pack and read the deadlock error at the end of the range.
- Call `close(grams)` a second time in main and read the panic.
- Make pack send its boxes into a buffered channel and confirm range still gets every box.

---

## 6. Common Mistakes

Closing at the wrong time or from the wrong side causes panics.

- Closing from the receiving side while a sender may still send.
- Closing a channel shared by several senders before all of them are done.
- Forgetting to close so range loops never end.
- Thinking every channel must be closed. Unreferenced channels are garbage collected anyway.

> **Golden Rule**
> 
> The sender closes and only once. Close a channel to tell receivers that no more values will come and never to free memory.

---

## 7. Interview Questions

Closing rules are a favourite source of trick questions.

| Question | Short answer |
|---|---|
| What does receiving from a closed and empty channel return? | The zero value at once with ok false |
| What happens on a send to a closed channel? | A panic |
| When does a range over a channel stop? | After the channel is closed and drained |
| Who should close a channel? | The sender once it knows no more sends will happen |
| How do you signal many goroutines at once? | Close a channel they are all receiving from |

---

## 8. Quick Revision

Remember these rules.

- close marks a channel as having no more values.
- Receivers drain remaining values and then get zero values with `ok` as `false`.
- range over a channel ends when it is closed and drained.
- Sending on or closing a closed channel panics.
- Closing a channel is a broadcast to every receiver.

The next lesson **Directional Channels** shows how function signatures can allow only sending or only receiving.

