# Starting Goroutines

*Go › Goroutines*

Source: https://algorithmxlr8.io/languages/go/module-16-goroutines/go-starting-goroutines

Starting a goroutine takes one keyword. Put `go` in front of any function or method call and that call runs in a new goroutine while the current one moves straight to the next line. The rules about what gets evaluated when are where most beginner bugs hide.

![A named function or a method call or a closure can follow the go keyword to start a new goroutine while main carries on with its next line without waiting](../images/go-starting-goroutines/overview.png)

*The go keyword in front of any call starts a goroutine*

This lesson covers the three common ways to start a goroutine and when the arguments are evaluated. You will learn why goroutines cannot hand back return values directly and how loop variables behave since Go 1.22. The demo prepares fight cards for a boxing club.

---

## 1. The Problem

Writing go in front of a call is easy. Knowing what that call will see is harder.

### 1.1 A story from Bhiwani

> 💡 **Step by Step**
> 
> - Deepak runs a boxing academy in Bhiwani and prints fight cards on tournament day.
> - His developer Manisha started one goroutine per boxer to build each card.
> - On an old Go version every card showed the last boxer because all closures shared one loop variable.
> - Manisha upgraded the module to Go 1.22 where each iteration gets its own variable and every card came out right.

> 💡 **Think of It Like This**
> 
> Think of a coach handing sealed envelopes to helpers at the ring side. Each envelope holds the instructions written at that moment. The coach does not wait for a helper to finish before handing out the next envelope.
> 
> **Each helper is a goroutine. The envelope contents are the arguments evaluated at the go statement. The coach moving on at once is the caller continuing without waiting.**

---

## 2. Three Ways to Start

Anything that is a function call can follow `go`.

| Form | Example |
|---|---|
| Named function | `go announce(&wg, &notes[0], ring)` |
| Method call | `go b.card()` |
| Closure with no parameters | `go func() { ... }()` |
| Closure with parameters | `go func(r int) { ... }(ring)` |

The parentheses at the end of a closure matter. Without them you have a function value and not a call so the compiler rejects it.

### 2.1 Return values are dropped

A go statement cannot capture results. If the function returns a value it is thrown away. To get data back a goroutine writes to memory that only it owns such as its own slice index or sends it on a channel which a later module covers.

---

## 3. When Arguments Are Evaluated

The function value and its arguments are evaluated in the current goroutine at the moment the go line executes.

![ring starts at 1 and go announce copies 1 then ring becomes 2 and the closure call copies 2 then ring becomes 3 and later the goroutines print ring 1 and ring 2](../images/go-starting-goroutines/args.png)

*Arguments are copied when the go statement runs*

1. `go announce(..., ring)` copies the value 1 right away.
2. Changing `ring` afterwards cannot affect that copy.
3. The second goroutine gets 2 through its parameter `r`.
4. A closure that reads `ring` directly instead would see whatever value is there when it runs and that is a data race.

### 3.1 Loop variables since Go 1.22

Before Go 1.22 a for loop had one variable shared by every iteration. Closures started in the loop often all saw the last value. From that release on each iteration has its own copy so `i` and `b` inside the closure are safe. The go line in go.mod must say 1.22 or newer to get this behaviour.

---

## 4. Full Demo Program

This program needs Go 1.22 or newer for per iteration loop variables.

```go
package main

import (
	"fmt"
	"sync"
)

type boxer struct {
	name string
	kg   int
}

func (b boxer) card() string {
	switch {
	case b.kg <= 57:
		return b.name + " featherweight"
	case b.kg <= 63:
		return b.name + " lightweight"
	default:
		return b.name + " welterweight"
	}
}

func announce(wg *sync.WaitGroup, slot *string, ring int) {
	defer wg.Done()
	*slot = fmt.Sprint("bout in ring ", ring)
}

func main() {
	boxers := []boxer{{"Ravinder", 56}, {"Sonu", 61}, {"Pardeep", 66}}
	cards := make([]string, len(boxers))
	notes := make([]string, 2)

	var wg sync.WaitGroup
	wg.Add(len(boxers) + 2)

	for i, b := range boxers {
		go func() {
			defer wg.Done()
			cards[i] = b.card()
		}()
	}

	ring := 1
	go announce(&wg, &notes[0], ring)
	ring = 2
	go func(r int) {
		defer wg.Done()
		notes[1] = fmt.Sprint("next bout in ring ", r)
	}(ring)
	ring = 3

	wg.Wait()
	for _, c := range cards {
		fmt.Println(c)
	}
	for _, n := range notes {
		fmt.Println(n)
	}
	fmt.Println("ring variable is now", ring)
}
```

Save it as weighin.go and run `go run -race weighin.go` to see the output with no race reported.

```plaintext
Ravinder featherweight
Sonu lightweight
Pardeep welterweight
bout in ring 1
next bout in ring 2
ring variable is now 3
```

1. `wg.Add` is called once with five because five goroutines will start.
2. The loop starts a closure per boxer and each closure uses its own `i` and `b`.
3. `go announce` starts a named function and receives the ring value 1 at that moment.
4. The closure with a parameter receives 2 even though ring becomes 3 just after.
5. Every goroutine writes to its own slot and main prints the slots after `wg.Wait`.

Try these changes yourself.

- Make the second closure read `ring` directly and run with `-race` to see the report.
- Set the go line in a go.mod to 1.21 and check what the boxer cards print.
- Change `card` to print directly inside the goroutine and see the order change between runs.

---

## 5. Common Mistakes

These cause wrong output or races.

- Forgetting the call parentheses after a closure.
- Expecting to read the return value of a function started with go.
- Reading a variable inside a closure that the caller keeps changing.
- Calling `wg.Add` inside the new goroutine instead of before starting it.

> **Golden Rule**
> 
> Pass what a goroutine needs as arguments and give it its own place to write its result.

---

## 6. Interview Questions

Starting goroutines correctly is a common screening topic.

| Question | Short answer |
|---|---|
| How do you start a goroutine? | Put go before a function or method call |
| When are its arguments evaluated? | Immediately in the calling goroutine |
| What happens to its return values? | They are discarded |
| What changed for loop variables in Go 1.22? | Each iteration gets a new variable so closures see their own value |
| Why add the WaitGroup count before go? | So Wait cannot run before the counter is raised |

---

## 7. Quick Revision

The rules in short.

- go works with named functions and methods and closures.
- Arguments are evaluated before the new goroutine starts.
- Return values of a goroutine are lost.
- Go 1.22 made loop variables fresh for each iteration.
- Give each goroutine its own output slot or use a channel.

The next lesson **Waiting with sync.WaitGroup** explains the counter that lets main wait for every goroutine.

