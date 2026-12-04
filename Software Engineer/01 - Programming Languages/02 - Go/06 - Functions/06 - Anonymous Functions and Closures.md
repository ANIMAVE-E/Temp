# Anonymous Functions and Closures

*Go › Functions*

Source: https://algorithmxlr8.io/languages/go/module-6-functions/go-anonymous-functions-and-closures

An anonymous function is a function written without a name right where you need it. When such a function uses variables from the code around it the pair is called a closure. The closure keeps those variables alive even after the outer function has returned.

![ticketCounter runs once and creates next which lives on while the returned inner function remembers next and updates it on each call giving A-001 then A-002](../images/go-anonymous-functions-and-closures/overview.png)

*A closure keeps its captured variable alive*

This lesson covers function literals and calling one immediately and building closures. You will see how each closure gets its own state and how closures share variables with the code around them.

---

## 1. Why Functions Without Names

Small pieces of logic used once do not deserve a name at package level. Some logic also needs to carry private state between calls.

### 1.1 A story from Jhansi

> 💡 **Step by Step**
> 
> - Ashok manages ticket counters at the Jhansi Fort with two gates that print numbered tickets.
> - His first version kept the ticket number in a package level variable so both gates shared one counter.
> - Gate B sometimes printed A numbers and visitors at the exit got confused.
> - His developer Rekha made a function that returns a counter closure for each gate and every gate now numbers its own tickets.

### 1.2 A token machine

> 💡 **Think of It Like This**
> 
> Think of a token machine at a bank branch. Each machine has its own little counter inside it. Press the button and it prints the next number and remembers it for the next customer.
> 
> **A closure is that machine. The captured variable is the counter inside. Two machines built from the same design still keep separate counters.**

---

## 2. Function Literals

Write `func` with parameters and a body but no name.

```go
square := func(n int) int { return n * n }
fmt.Println(square(12))

func(msg string) {
	fmt.Println("Notice:", msg)
}("Fort opens at 7")
```

- A literal can be stored in a variable and called later.
- Adding brackets with arguments right after the closing brace calls it at once.
- Literals are often passed straight into functions such as sort.Slice.

---

## 3. Closures Capture Variables

A function literal can read and change variables declared outside it. It captures the variable itself and not a copy of its value.

```go
func ticketCounter(prefix string) func() string {
	next := 0
	return func() string {
		next++
		return fmt.Sprintf("%s-%03d", prefix, next)
	}
}
```

When `ticketCounter` returns its local variable `next` does not disappear. The returned closure still refers to it so Go keeps it alive.

### 3.1 Each call makes a new closure

Every call to the factory creates a fresh next variable and a fresh closure around it.

![Calling ticketCounter twice makes gateA and gateB closures each with its own next so A counts 1 2 3 while B counts 1](../images/go-anonymous-functions-and-closures/separate.png)

*Two closures with separate state*

### 3.2 Closures share outer variables

A closure made inside a function can also change that function's own variables. Both sides see every change at once.

![The add closure writes the same visitors variable that main uses so 40 plus 25 gives 65](../images/go-anonymous-functions-and-closures/shared.png)

*A closure and its caller share one variable*

---

## 4. Where Closures Are Used

Closures appear all over real Go code.

- Factories that return a configured function such as a GST calculator for a given rate.
- Callbacks passed to sort and HTTP handlers and test helpers.
- Deferred cleanup and goroutines which you will meet soon.
- Generators that return the next value on each call.

Since Go 1.22 each loop round gets its own loop variable so closures made inside a loop capture different values.

---

## 5. A Fort Ticket Program

Rekha's program uses literals and closures with private state and shared state. Any recent Go release can run it.

```go
package main

import "fmt"

func ticketCounter(prefix string) func() string {
	next := 0
	return func() string {
		next++
		return fmt.Sprintf("%s-%03d", prefix, next)
	}
}

func withGST(rate float64) func(float64) float64 {
	return func(price float64) float64 {
		return price + price*rate/100
	}
}

func main() {
	square := func(n int) int { return n * n }
	fmt.Println("square of 12:", square(12))

	func(msg string) {
		fmt.Println("Notice:", msg)
	}("Fort opens at 7")

	gateA := ticketCounter("A")
	gateB := ticketCounter("B")
	fmt.Println(gateA(), gateA(), gateB(), gateA())

	gst5 := withGST(5)
	gst18 := withGST(18)
	fmt.Println(gst5(200), gst18(200))

	visitors := 0
	add := func(n int) { visitors += n }
	add(40)
	add(25)
	fmt.Println("visitors:", visitors)
}
```

Save it as tickets.go and run `go run tickets.go` to see this output.

```plaintext
square of 12: 144
Notice: Fort opens at 7
A-001 A-002 B-001 A-003
210 236
visitors: 65
```

1. `square` is a literal stored in a variable.
2. The notice literal is called at once with its argument.
3. gateA prints A-001 and A-002 and later A-003 while gateB has its own count.
4. `withGST` returns closures that remember 5 or 18 percent so 200 becomes 210 or 236.
5. `add` changes visitors in main because it captured that variable.

Try these changes yourself.

- Make a third gate C and print two tickets from it.
- Add a reset closure that sets next back to 0 and return both from ticketCounter.
- Build a 12 percent GST closure and apply it to 450.

---

## 6. Common Mistakes

Closures are powerful and easy to misuse.

- Expecting a closure to copy a value when it actually shares the variable.
- Using one package level counter where each user needs its own closure.
- Capturing a large object in a long lived closure and keeping it in memory.
- Using closures with goroutines and changing shared variables without locking.

> **Golden Rule**
> 
> Remember that a closure shares the variables it uses. If you need a snapshot copy the value into a new variable first.

---

## 7. Interview Questions

Closure questions are common in Go and JavaScript rounds alike.

| Question | Short answer |
|---|---|
| What is a closure? | A function value that uses variables from its surrounding scope |
| Does a closure copy captured variables? | No. It shares the variable itself |
| Why does next survive after ticketCounter returns? | The returned closure still refers to it |
| Do two closures from one factory share state? | No. Each call creates new variables |
| How do you call a function literal at once? | Add brackets with arguments after its closing brace |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- Function literals have no name and can be stored or called at once.
- Closures capture variables from the scope around them.
- Captured variables live as long as the closure does.
- Each factory call creates fresh captured variables.
- Closures share variables so changes are visible outside.

The next lesson **Recursion** shows functions that call themselves to solve problems step by step.

