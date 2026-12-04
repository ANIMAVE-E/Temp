# Panic and Recover

*Go › Error Handling*

Source: https://algorithmxlr8.io/languages/go/module-13-error-handling/go-panic-and-recover

Errors handle the failures you expect like bad input or a missing file. A panic is for something that should never happen such as reading past the end of a slice. It stops normal flow and crashes the program unless a deferred call uses `recover` to catch it.

![A job reads index 5 and panics so deferred calls run and if one calls recover an error is returned otherwise the program crashes](../images/go-panic-and-recover/overview.png)

*What happens after a panic starts*

This lesson explains when Go panics and how the stack unwinds. You will learn the exact rules for `recover` and build a small guard that turns a panic into an error. You will also see why panics are the wrong tool for normal error handling.

---

## 1. The Problem

One bad record should not bring down a whole service.

### 1.1 A story from Vapi

> 💡 **Step by Step**
> 
> - Hitesh runs a small dye unit in the Vapi industrial area and logs sensor readings from each batch tank.
> - His developer Dhara wrote a service that processed readings for every tank in a loop.
> - One night a tank sent an index that did not exist and the slice access panicked.
> - The whole service died and the remaining tanks were not logged until morning.
> - Dhara wrapped each job in a guard with recover so one bad tank now produces an error line and the rest keep running.

> 💡 **Think of It Like This**
> 
> Think of the emergency chain in an Indian railway coach. Pulling it stops the whole train. It is meant for real emergencies and not for missing your station.
> 
> **The chain is panic. The guard who checks the coach and lets the train move again is recover. Missing your station is an ordinary error that you handle by getting off at the next stop.**

---

## 2. What Causes a Panic

Some panics come from the runtime and some you trigger yourself.

| Cause | Example |
|---|---|
| Index out of range | Reading item 5 from a slice of length 3 |
| Nil map write | Assigning to a map that was never made |
| Nil pointer dereference | Reading a field through a nil pointer |
| Failed type assertion | x.(int) when x holds a string |
| Explicit panic call | panic("config missing") at startup |

Calling `panic` yourself is fine for programmer mistakes and for setup that cannot go on. Functions named with a Must prefix such as `regexp.MustCompile` follow this pattern.

---

## 3. How a Panic Unwinds

A panic does not jump straight out of the program. It walks back up the call stack and runs every deferred call on the way.

![The panic in reading unwinds through the job closure to safeRun where the cleanup defer runs first and then the recover defer sets the error before returning to main](../images/go-panic-and-recover/unwind.png)

*Deferred calls run in reverse order as the stack unwinds*

1. `reading` panics and its own function stops at once.
2. The closure that called it stops too because it has no defers.
3. In `safeRun` the defers run last in first out so the cleanup print runs first.
4. The earlier defer calls `recover` which stops the panic and sets the named result `err`.
5. `safeRun` then returns normally and main never sees a crash.

---

## 4. Rules of recover

The function is simple but its rules are strict.

- It only stops a panic when called directly inside a deferred function.
- Outside a panic or outside a defer it returns nil and does nothing.
- It returns the value passed to panic which may be a string or an error or any other value.
- It only catches panics in the same goroutine. A panic in another goroutine still crashes the program.
- A named result lets the deferred function set the error that the caller receives.

---

## 5. Full Demo Program

This program runs three jobs through a guard function. Any recent Go version works.

```go
package main

import (
	"fmt"
)

var readings = []int{40, 55, 61}

func reading(i int) int {
	return readings[i]
}

func mustPositive(n int) int {
	if n < 0 {
		panic(fmt.Sprintf("negative batch size %d", n))
	}
	return n
}

func safeRun(name string, job func()) (err error) {
	defer func() {
		if r := recover(); r != nil {
			err = fmt.Errorf("%s crashed: %v", name, r)
		}
	}()
	defer fmt.Println("cleanup for", name)
	job()
	return nil
}

func main() {
	err := safeRun("sensor 2", func() {
		fmt.Println("reading:", reading(2))
	})
	fmt.Println("result:", err)

	err = safeRun("sensor 5", func() {
		fmt.Println("reading:", reading(5))
	})
	fmt.Println("result:", err)

	err = safeRun("batch", func() {
		mustPositive(-3)
		fmt.Println("never printed")
	})
	fmt.Println("result:", err)

	fmt.Println("recover outside panic:", recover())
	fmt.Println("plant still running")
}
```

Save it as batches.go and run `go run batches.go` to see this output.

```plaintext
reading: 61
cleanup for sensor 2
result: <nil>
cleanup for sensor 5
result: sensor 5 crashed: runtime error: index out of range [5] with length 3
cleanup for batch
result: batch crashed: negative batch size -3
recover outside panic: <nil>
plant still running
```

1. Sensor 2 exists so the job prints 61 and the guard returns nil.
2. Sensor 5 is out of range so the runtime panics and the guard converts it into an error.
3. The cleanup line prints before each result because deferred calls run even during a panic.
4. `mustPositive` panics on purpose with a message and the line after it never runs.
5. Calling `recover` in main with no panic in flight simply returns nil.
6. The last line proves the program kept running after both panics.

Try these changes yourself.

- Move `recover` into a normal function called from the defer and watch the panic escape.
- Start the sensor 5 job inside a new goroutine and see the whole program crash.
- Panic with an error value instead of a string and print it with `%T`.

---

## 6. Common Mistakes

Panic is powerful which is why it gets misused.

- Using panic for bad user input that should simply return an error.
- Calling recover outside a deferred function and expecting it to work.
- Hiding real bugs by recovering silently without logging the value.
- Expecting a recover in main to catch panics from other goroutines.

> **Golden Rule**
> 
> Return errors for expected failures. Use panic only for bugs and impossible states and recover only at clear boundaries such as one request or one job.

---

## 7. Interview Questions

Panic and recover questions appear in almost every Go interview.

| Question | Short answer |
|---|---|
| When should Go code panic? | For programmer bugs or setup that cannot go on |
| Where must recover be called? | Directly in a deferred call |
| Do deferred calls run during a panic? | Yes. They run in reverse order as the stack unwinds |
| Can main recover a panic from another goroutine? | No. Each goroutine needs its own recover |
| How do you turn a panic into an error? | Recover in a defer and set a named error result |

---

## 8. Quick Revision

These points close out error handling.

- A panic stops normal flow and unwinds the stack running deferred calls.
- recover works only inside a deferred function in the same goroutine.
- A named result lets the guard return the recovered value as an error.
- Must style helpers panic at startup when continuing makes no sense.
- Normal failures should return errors and never panic.

This completes Module 13. The next lesson **Organizing Packages** starts Module 14 by showing how to split a growing program into packages.

