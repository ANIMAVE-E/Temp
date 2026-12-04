# Directional Channels

*Go › Channels*

Source: https://algorithmxlr8.io/languages/go/module-17-channels/go-directional-channels

A channel type can say which way data may flow. `chan<- T` can only send and `<-chan T` can only receive. When a function takes a directional channel the compiler stops it from using the channel the wrong way. This turns many concurrency mistakes into build errors.

![wagons returns a receive only channel of tonnes that feeds weigh which takes a receive only input and a send only output and main ranges over the reports](../images/go-directional-channels/overview.png)

*Each function sees only the direction it needs*

This lesson explains the two directional channel types and how a normal channel converts to them. You will see the compiler errors they produce and the common pattern of a function that hands back a channel callers can only read. The demo weighs coal wagons at a railway siding.

---

## 1. The Problem

A plain channel lets any function send and receive and close it. In a large codebase that freedom is risky because one stray line can break a goroutine in a distant file. Directional types remove that risk for free.

### 1.1 A story from Dhanbad

> 💡 **Step by Step**
> 
> - Manoj runs a coal loading siding near Dhanbad where wagons are weighed before dispatch.
> - His weighing function took a plain channel for its input and someone added a line that closed it.
> - The wagon goroutine then panicked when it tried to send the next load.
> - His developer Rina changed the parameter type to `<-chan int` and the bad close became a compile error.

> 💡 **Think of It Like This**
> 
> Think of the doors of a weighbridge cabin. The coal side has a window for passing slips in only. The office side has a window for handing slips out only. Nobody can push a slip back through the wrong window.
> 
> **The window for passing in is a channel the cabin can only read from's point of view. The window for handing out is a send only channel. The fixed design of the windows is the type system stopping misuse at compile time.**

---

## 2. The Three Channel Types

The arrow position in the type tells you the direction.

| Type | Send | Receive | Close |
|---|---|---|---|
| chan T | Yes | Yes | Yes |
| chan<- T | Yes | No | Yes |
| <-chan T | No | Yes | No |

A memory trick is to read the arrow as data. In `chan<-` data goes into the channel. In `<-chan` data comes out of it.

---

## 3. Conversions

A normal channel converts to either direction automatically when you pass or assign it.

![A bidirectional reports channel can be assigned or passed as send only or receive only but a directional channel cannot be converted back and the read side cannot send or close](../images/go-directional-channels/convert.png)

*Directions can be narrowed but never widened*

1. You make a normal channel with make.
2. Passing it to a parameter of type `chan<- string` narrows it to send only.
3. Passing it to `<-chan string` narrows it to receive only.
4. There is no way back from a directional channel to a normal one.

These are the real compiler messages when code breaks the rules.

```plaintext
./coal.go:4:2: invalid operation: cannot send to receive-only channel <-chan int in (variable of type <-chan int)
./coal.go:5:9: invalid operation: cannot receive from send-only channel chan<- string out (variable of type chan<- string)
./coal.go:6:8: invalid operation: cannot close receive-only channel in (variable of type <-chan int)
```

---

## 4. The Generator Pattern

A function that makes a channel and starts a goroutine to fill it usually returns `<-chan T`. Callers can only read from it so only the function that owns the goroutine can send and close. `wagons` in the demo follows this pattern.

---

## 5. Full Demo Program

This program runs on any recent Go version. It builds a small two stage flow where each function receives exactly the channel direction it needs and nothing more.

```go
package main

import "fmt"

func wagons(loads ...int) <-chan int {
	out := make(chan int)
	go func() {
		defer close(out)
		for _, l := range loads {
			out <- l
		}
	}()
	return out
}

func weigh(in <-chan int, out chan<- string) {
	defer close(out)
	for tonnes := range in {
		status := "ok"
		if tonnes > 60 {
			status = "overloaded"
		}
		out <- fmt.Sprintf("%d t %s", tonnes, status)
	}
}

func main() {
	reports := make(chan string)
	go weigh(wagons(58, 64, 55, 61), reports)

	for r := range reports {
		fmt.Println(r)
	}

	var sendOnly chan<- string = reports
	var recvOnly <-chan string = reports
	fmt.Printf("%T | %T | %T\n", reports, sendOnly, recvOnly)
}
```

Save it as coal.go and run `go run -race coal.go` to see the output below.

```plaintext
58 t ok
64 t overloaded
55 t ok
61 t overloaded
chan string | chan<- string | <-chan string
```

1. `wagons` starts a goroutine that sends each load and closes the channel when done.
2. It returns the channel as receive only so callers cannot send or close it.
3. `weigh` reads tonnes from its input and writes reports to its send only output.
4. `weigh` owns the output so it closes it and the range in main stops.
5. Loads over 60 tonnes are marked overloaded.
6. The last line prints the three channel types after narrowing the same channel two ways.

Try these changes yourself.

- Add `close(in)` inside weigh and read the compile error.
- Try to assign `recvOnly` back to a `chan string` variable.
- Add a second stage that takes `<-chan string` and counts overloaded wagons.

---

## 6. Common Mistakes

Directional types help only if you use them.

- Declaring every parameter as a plain chan so the compiler cannot help.
- Trying to close an input channel of type `<-chan T` from the consumer.
- Returning a plain channel from a generator so callers may send into it.
- Mixing up the arrow position when reading a signature.

> **Golden Rule**
> 
> Give every function the narrowest channel direction it needs. Producers get send only and consumers get receive only.

---

## 7. Interview Questions

Signatures with arrows appear often in code reading questions.

| Question | Short answer |
|---|---|
| What is chan<- int? | A send only channel of ints |
| What is <-chan int? | A receive only channel of ints |
| Can you close a <-chan value? | No. It is a compile error |
| Can a plain channel be passed as send only? | Yes. It converts automatically |
| Why return <-chan from a generator? | So only the generator can send and close |

---

## 8. Quick Revision

Summary of the rules.

- chan<- T sends only and <-chan T receives only.
- A plain channel narrows to either direction automatically.
- Directional channels never widen back.
- Only send only and plain channels can be closed.
- Generators return receive only channels.

The next lesson **The select Statement** waits on several channels at once.

