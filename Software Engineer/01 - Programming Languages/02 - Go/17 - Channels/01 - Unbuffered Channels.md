# Unbuffered Channels

*Go › Channels*

Source: https://algorithmxlr8.io/languages/go/module-17-channels/go-unbuffered-channels

Goroutines need a safe way to pass data to each other. Go's answer is the channel. An unbuffered channel has no storage at all. A send waits until another goroutine is ready to receive and a receive waits until someone sends. The value is handed over directly and both sides move on together.

![main sends a lot of corn through the lots channel to the grader goroutine which sends a slip back through the slips channel and each channel is a handoff with no storage](../images/go-unbuffered-channels/overview.png)

*An unbuffered channel is a direct handoff between two goroutines*

This lesson shows how to make a channel and send and receive on it. You will learn why an unbuffered channel also synchronizes the two goroutines and what the famous deadlock error means. The demo grades corn lots at a market weighbridge.

---

## 1. The Problem

Shared variables plus goroutines lead to races unless something coordinates them.

### 1.1 A story from Chhindwara

> 💡 **Step by Step**
> 
> - Rohit runs a maize trading yard in Chhindwara where farmers bring corn lots to be graded.
> - His developer Kiran first let the grading goroutine write slips into a shared slice that main read in a loop.
> - Sometimes main read a slip before it was written and printed an empty line on the receipt.
> - Kiran switched to channels so each lot is handed to the grader and each slip is handed back only when it is ready.

> 💡 **Think of It Like This**
> 
> Think of a farmer handing a sack to the weighing clerk at the yard. There is no table in between. The farmer stands holding the sack until the clerk takes it and the clerk stands with empty hands until a farmer arrives.
> 
> **The handover with no table is an unbuffered channel. The farmer is the sender. The clerk is the receiver. Both waiting for each other is the blocking that keeps them in step.**

---

## 2. Syntax

Channels have a type and are created with make.

| Code | Meaning |
|---|---|
| `ch := make(chan string)` | An unbuffered channel of strings |
| `ch <- v` | Send v and wait for a receiver |
| `v := <-ch` | Receive a value and wait for a sender |
| `<-ch` | Receive and throw the value away which is handy for signals |
| `var ch chan int` | A nil channel that blocks forever on send and receive |

The arrow always points in the direction the data flows. A channel is a reference value so passing it to a function shares the same channel.

---

## 3. Handoff and Synchronization

An unbuffered channel moves data and also lines up the two goroutines in time.

![main blocks sending a lot until grader receives it at meet 1 and later main blocks receiving a slip until grader sends it at meet 2](../images/go-unbuffered-channels/handoff.png)

*Each send meets exactly one receive*

1. main tries to send a lot and blocks because nobody is receiving yet.
2. The grader reaches its receive and the two meet so both move on.
3. main prints and then blocks waiting for the slip.
4. The grader finishes grading and sends the slip which wakes main.
5. Everything the grader did before the send is visible to main after its receive so there is no data race.

---

## 4. Deadlock

If a goroutine waits on a channel and no other goroutine can ever complete the other side the runtime detects it when every goroutine is stuck.

```go
slips := make(chan string)
slips <- "Bhagwat: 24 quintal"
fmt.Println(<-slips)
```

```plaintext
fatal error: all goroutines are asleep - deadlock!

goroutine 1 [chan send]:
main.main()
	/home/kiran/corn/main.go:7 +0x38
exit status 2
```

main is the only goroutine and it blocks on the send forever because nobody can receive. The fix is to send or receive in another goroutine.

---

## 5. Full Demo Program

This program runs on Go 1.22 or newer because it uses range over an integer.

```go
package main

import "fmt"

type lot struct {
	farmer  string
	quintal int
}

func grader(lots chan lot, slips chan string) {
	for range 3 {
		l := <-lots
		grade := "B"
		if l.quintal >= 20 {
			grade = "A"
		}
		slips <- fmt.Sprintf("%s: %d quintal grade %s", l.farmer, l.quintal, grade)
	}
}

func main() {
	lots := make(chan lot)
	slips := make(chan string)

	go grader(lots, slips)

	for _, l := range []lot{{"Bhagwat", 24}, {"Sukhiya", 12}, {"Ramprasad", 31}} {
		lots <- l
		fmt.Println("handed over lot of", l.farmer)
		fmt.Println("slip:", <-slips)
	}

	done := make(chan bool)
	go func() {
		fmt.Println("weighbridge closed for the day")
		done <- true
	}()
	<-done
	fmt.Println("main exits after the signal")
}
```

Save it as corn.go and run `go run -race corn.go` to see the output below.

```plaintext
handed over lot of Bhagwat
slip: Bhagwat: 24 quintal grade A
handed over lot of Sukhiya
slip: Sukhiya: 12 quintal grade B
handed over lot of Ramprasad
slip: Ramprasad: 31 quintal grade A
weighbridge closed for the day
main exits after the signal
```

1. Two channels are made with make. One carries lots and one carries slips.
2. Each loop step sends a lot and then waits for its slip so the lines alternate in a fixed order.
3. The grader marks 20 quintal or more as grade A.
4. A third channel named `done` carries only a signal so main waits until the closing message is printed.

Try these changes yourself.

- Remove the `go` before `grader` and read the deadlock error.
- Send a fourth lot and see the program deadlock because the grader stops after three.
- Replace the `done` channel with a WaitGroup and compare the code.

---

## 6. Common Mistakes

Most channel bugs are waits that can never finish.

- Sending and receiving on an unbuffered channel in the same goroutine.
- Forgetting to make the channel so it stays nil and blocks forever.
- Starting a sender that sends more values than any receiver will read.
- Using channels for a simple shared counter where a mutex is clearer.

> **Golden Rule**
> 
> Every send on an unbuffered channel needs a receiver in a different goroutine. Plan who sends and who receives before writing the code.

---

## 7. Interview Questions

Channel basics are asked in nearly every Go interview.

| Question | Short answer |
|---|---|
| What is an unbuffered channel? | A channel with no storage where send and receive must meet |
| Does a send block? | Yes until another goroutine receives |
| What does deadlock mean in Go? | Every goroutine is blocked so the runtime stops the program |
| What is a nil channel? | A channel that was never made and blocks forever |
| Why does an unbuffered channel avoid races? | The send happens before the matching receive completes |

---

## 8. Quick Revision

The core ideas.

- make creates a channel and the arrow shows the direction of data.
- Unbuffered sends and receives block until both sides are ready.
- Each handoff also synchronizes the two goroutines.
- All goroutines blocked means a fatal deadlock error.
- A channel of bool or struct with no fields works as a simple signal.

The next lesson **Buffered Channels** adds a small queue inside the channel so senders do not always wait.

