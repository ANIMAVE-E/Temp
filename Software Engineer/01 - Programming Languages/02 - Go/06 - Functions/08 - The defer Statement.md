# The defer Statement

*Go › Functions*

Source: https://algorithmxlr8.io/languages/go/module-6-functions/go-the-defer-statement

The `defer` statement schedules a function call to run just before the surrounding function returns. It is Go's tool for cleanup. You open something and on the very next line you defer closing it so you can never forget.

![runShift opens the dryer and husker and defers closing each then when the function returns the deferred calls close husker first and dryer second](../images/go-the-defer-statement/overview.png)

*Deferred cleanup runs when the function returns*

This lesson explains when deferred calls run and in which order. You will learn that arguments are evaluated at once and see how a deferred closure can change a named result. The lesson ends Module 6.

---

## 1. Why defer Exists

Functions often have several ways out. Every early return is a chance to forget cleanup.

### 1.1 A story from Karnal

> 💡 **Step by Step**
> 
> - Pardeep runs a rice mill in Karnal where a control program opens the dryer and the husker gates for each shift.
> - The program closed the gates at the end of the function but an early return for overloaded shifts skipped those lines.
> - One night the dryer gate stayed open and a batch of rice was wasted.
> - His developer Neha put a defer right after each open call and the gates now close on every path.

### 1.2 Signing out at the gate

> 💡 **Think of It Like This**
> 
> Think of a factory where every worker signs a register when they enter. The guard keeps a stack of passes and at closing time hands them back from the top of the pile. Whoever came in last gets their pass first.
> 
> **Each defer is a pass placed on the pile. When the function ends the guard hands back passes from the top. That is why deferred calls run in reverse order.**

---

## 2. How defer Works

Write defer before any function call.

```go
openGate("dryer")
defer closeGate("dryer")
```

- The call is not made now. It is saved and run as the enclosing function exits.
- It runs on every return path including early returns.
- It also runs when the function panics which a later module covers.
- Deferred calls run after the return value is set but before the caller gets it.

---

## 3. Last In First Out

Several defers in one function run in reverse order of their defer statements.

![defer 1 2 and 3 are pushed in order and when main returns they run in reverse printing 3 then 2 then 1](../images/go-the-defer-statement/stack.png)

*Deferred calls form a stack*

This matches how resources depend on each other. You open the outer resource first and close it last.

---

## 4. Arguments Are Evaluated at Once

The deferred function runs later but its arguments are worked out when the defer statement runs.

![stock starts at 100 and defer Println copies 100 at once then stock becomes 250 and prints 250 and when the function ends the deferred call prints 100](../images/go-the-defer-statement/args.png)

*Why a deferred call sees the old value*

To see the latest value wrap the work in a closure. A deferred closure reads variables when it runs.

### 4.1 Changing a named result

A deferred closure can read and change named results after the return statement has set them.

```go
func yield(bags int) (kilos int) {
	defer func() {
		kilos -= kilos / 20
	}()
	kilos = bags * 50
	return kilos
}
```

Ten bags give 500 kilos and the deferred closure takes off five percent so the caller gets 475.

---

## 5. A Rice Mill Program

Neha's program shows cleanup and order and argument timing and named results. Any recent Go release can run it.

```go
package main

import (
	"errors"
	"fmt"
)

func openGate(name string) {
	fmt.Println("open", name)
}

func closeGate(name string) {
	fmt.Println("close", name)
}

func runShift(bags int) error {
	openGate("dryer")
	defer closeGate("dryer")

	openGate("husker")
	defer closeGate("husker")

	if bags > 500 {
		return errors.New("too many bags for one shift")
	}
	fmt.Println("milling", bags, "bags")
	return nil
}

func snapshot() {
	stock := 100
	defer fmt.Println("deferred sees stock:", stock)
	stock = 250
	fmt.Println("current stock:", stock)
}

func yield(bags int) (kilos int) {
	defer func() {
		kilos -= kilos / 20
	}()
	kilos = bags * 50
	return kilos
}

func main() {
	fmt.Println("error:", runShift(300))
	fmt.Println("error:", runShift(900))

	snapshot()

	for i := 1; i <= 3; i++ {
		defer fmt.Println("deferred in main", i)
	}

	fmt.Println("kilos after 5 percent loss:", yield(10))
}
```

Save it as mill.go and run `go run mill.go` to see this output.

```plaintext
open dryer
open husker
milling 300 bags
close husker
close dryer
error: <nil>
open dryer
open husker
close husker
close dryer
error: too many bags for one shift
current stock: 250
deferred sees stock: 100
kilos after 5 percent loss: 475
deferred in main 3
deferred in main 2
deferred in main 1
```

1. Both shifts close the husker and then the dryer even though the second returns early.
2. `snapshot` prints 250 now and the deferred line prints the 100 captured earlier.
3. `yield` returns 475 because the deferred closure changes kilos.
4. The three defers in main run only when main returns so they print last and in reverse.

Try these changes yourself.

- Change the snapshot defer to a closure and see it print 250.
- Add a third gate in runShift and predict the closing order.
- Remove the name kilos from yield and see why the closure can no longer change the result.

---

## 6. Common Mistakes

These defer bugs appear in production code.

- Deferring inside a long loop so thousands of files stay open until the function ends.
- Expecting a deferred call to see a later value of a plain argument.
- Deferring a close before checking the error from the open call.
- Ignoring the error returned by a deferred close when writing files.

> **Golden Rule**
> 
> Defer the cleanup on the line right after the resource is acquired and the error is checked. Move loop bodies into their own function so each defer runs per round.

---

## 7. Interview Questions

defer is one of the most asked Go topics.

| Question | Short answer |
|---|---|
| When does a deferred call run? | Just before the enclosing function hands control back |
| In what order do several defers run? | Last in first out |
| When are a deferred call's arguments evaluated? | When the defer statement runs |
| Can defer change a return value? | Yes. A closure run by defer may edit named results |
| Does defer run if the function panics? | Yes. Deferred calls still run |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- defer delays a call until the enclosing function exits.
- It runs on every return path and during a panic.
- Several defers behave like a stack with the newest on top.
- Arguments are evaluated at the defer line while closures read later values.
- A closure scheduled with defer may adjust named results.

This completes Module 6. The next lesson **Arrays** starts the next module and shows how Go stores a fixed number of values side by side.

