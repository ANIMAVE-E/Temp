# Fan Out and Fan In

*Go › Concurrency Patterns*

Source: https://algorithmxlr8.io/languages/go/module-18-concurrency-patterns/go-fan-out-and-fan-in

Fan out means several goroutines read from the same channel so the work is shared between them. Fan in means several channels are merged into one so a single reader can collect everything. Together they let you spread slow work across goroutines and still read the results in one simple loop.

![A ship channel of container ids fans out to cranes A B and C which each take the next id and their three output channels fan in through merge into one channel that main reads](../images/go-fan-out-and-fan-in/overview.png)

*Fan out spreads work and fan in collects it*

This lesson shows both halves of the pattern and builds a reusable generic merge function. You will learn how the merge knows when to close its output and why results arrive in no fixed order. The demo unloads containers at a river port with three cranes.

---

## 1. The Problem

A single goroutine doing slow work becomes the bottleneck of the whole program.

### 1.1 A story from Haldia

> 💡 **Step by Step**
> 
> - Sourav runs a container yard at the Haldia dock complex where ships wait to be unloaded.
> - His tracking service handled every container in one goroutine so a single slow crane record held up the rest.
> - His developer Moumita let three crane goroutines read from the same ship channel.
> - She then merged their three output channels into one so the yard report still reads from just one place.

> 💡 **Think of It Like This**
> 
> Think of one ship with three cranes working its deck. Each crane lifts whichever container is next within reach. All three cranes drop their containers onto the same conveyor that runs to the yard office.
> 
> **The ship is the input channel. The three cranes reading from it are the fan out. The shared conveyor is the merged channel. The office reading the conveyor is the single consumer after fan in.**

---

## 2. Fan Out

Fan out needs no special code. Start several goroutines that range over the same channel.

```go
a := crane("crane A", ship)
b := crane("crane B", ship)
c := crane("crane C", ship)
```

Each value sent on `ship` is received by exactly one crane. Whichever crane is free takes the next id so faster cranes handle more containers.

Fan out pays off when each item takes real time such as a network call or a disk read or heavy parsing. For tiny amounts of work the cost of passing values between goroutines can be larger than the work itself so measure before you add more readers.

---

## 3. Fan In with merge

Merging needs a little care because the output must close exactly once after every input is finished.

![One forwarder goroutine per input copies values to out and calls Done when its input closes and when the WaitGroup reaches zero a closer goroutine closes out so main's range ends](../images/go-fan-out-and-fan-in/merge.png)

*merge closes its output only after every input closes*

1. merge starts one forwarder goroutine per input channel.
2. Each forwarder copies values from its input to the shared output.
3. When an input closes its forwarder returns and the WaitGroup counts down.
4. A separate closer goroutine waits for zero and then closes the output.
5. The function returns the output at once so the caller can start reading.

| Term | Meaning |
|---|---|
| Fan out | Many goroutines read from one channel |
| Fan in | Many channels are merged into one |
| merge | Function that does the fan in and closes the result |
| Order | Not preserved across inputs |

---

## 4. Full Demo Program

This program uses a generic merge and `WaitGroup.Go` so it needs Go 1.25 or newer.

```go
package main

import (
	"fmt"
	"slices"
	"sync"
)

func containers(ids ...int) <-chan int {
	out := make(chan int)
	go func() {
		defer close(out)
		for _, id := range ids {
			out <- id
		}
	}()
	return out
}

func crane(name string, in <-chan int) <-chan string {
	out := make(chan string)
	go func() {
		defer close(out)
		for id := range in {
			out <- fmt.Sprintf("C%03d by %s", id, name)
		}
	}()
	return out
}

func merge[T any](inputs ...<-chan T) <-chan T {
	out := make(chan T)
	var wg sync.WaitGroup
	for _, in := range inputs {
		wg.Go(func() {
			for v := range in {
				out <- v
			}
		})
	}
	go func() {
		wg.Wait()
		close(out)
	}()
	return out
}

func main() {
	ship := containers(101, 102, 103, 104, 105, 106, 107)

	a := crane("crane A", ship)
	b := crane("crane B", ship)
	c := crane("crane C", ship)

	var unloaded []string
	for msg := range merge(a, b, c) {
		unloaded = append(unloaded, msg)
	}

	slices.Sort(unloaded)
	fmt.Println("containers unloaded:", len(unloaded))
	ids := make([]string, len(unloaded))
	for i, u := range unloaded {
		ids[i] = u[:4]
	}
	fmt.Println("ids:", ids)
}
```

Save it as port.go and run `go run -race port.go` to see the output below.

```plaintext
containers unloaded: 7
ids: [C101 C102 C103 C104 C105 C106 C107]
```

1. `containers` sends seven ids and closes the ship channel.
2. Three cranes fan out over the same ship channel.
3. Each crane closes its own output when the ship channel is drained.
4. `merge` fans the three outputs into one channel and closes it after all three close.
5. The crane that handled each container changes between runs so main sorts and prints only the ids.

Try these changes yourself.

- Print each message as it arrives and run several times to see the order shuffle.
- Add a fourth crane and confirm the count stays at seven.
- Remove the closer goroutine and see main wait forever after the last container.

---

## 5. Common Mistakes

Most fan in bugs are about closing.

- Closing the merged output inside a forwarder while others still send.
- Calling `wg.Wait()` inside merge before returning so the caller never gets the channel.
- Expecting merged results in the order they were sent.
- Forgetting that each fan out goroutine must close its own output when it finishes.

> **Golden Rule**
> 
> Fan out by letting several goroutines range over one channel. Fan in with a merge that closes its output once after a WaitGroup.

---

## 6. Interview Questions

Fan out and fan in often come up as a design question.

| Question | Short answer |
|---|---|
| What is fan out? | Several goroutines reading work from the same channel |
| What is fan in? | Merging several channels into one |
| How does merge know when to close? | A WaitGroup counts forwarders and a closer goroutine closes after zero |
| Is order kept after fan in? | No. Values interleave in arrival order |
| How is it different from a worker pool? | A pool is one fan out with a shared results channel while fan in merges separate output channels |

---

## 7. Quick Revision

The key points.

- Fan out shares one input channel among several goroutines.
- Fan in merges several channels into one output.
- merge uses one forwarder per input and one closer.
- The output closes only after every input has closed.
- Merged values arrive in no guaranteed order.

The next lesson **Pipelines** chains stages together so each stage reads from the one before it.

