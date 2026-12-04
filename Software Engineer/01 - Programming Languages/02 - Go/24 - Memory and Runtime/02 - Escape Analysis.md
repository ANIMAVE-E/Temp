# Escape Analysis

*Go › Memory and Runtime*

Source: https://algorithmxlr8.io/languages/go/module-24-memory-and-runtime/go-escape-analysis

Escape analysis is the step in the Go compiler that decides whether a value can live on the stack or must move to the heap. If the compiler can prove a value is never used after its function returns it keeps it on the stack. Otherwise the value escapes to the heap and the garbage collector must clean it up later.

![A value made inside a function stays on the stack if it cannot be used after return and is moved to the heap if it can or the compiler is not sure](../images/go-escape-analysis/overview.png)

*The one question escape analysis asks*

This lesson shows the common patterns that make a value escape and how to read the compiler's own report with `-gcflags=-m`. You will see why returning a pointer escapes while passing one down often does not. You will also learn when this knowledge is worth acting on.

---

## 1. Allocations You Did Not Ask For

Go has no keyword for heap or stack. That keeps code simple but hides where memory comes from.

### 1.1 A story from Srinagar

> 💡 **Step by Step**
> 
> - Bilal runs a shikara booking service on Dal Lake in Srinagar that prices thousands of rides each summer evening.
> - His developer Saba profiled the pricing code and found a heap allocation for every single ride.
> - Nobody had written `new` or used a slice in that function.
> - The compiler report showed a helper returned `&r` so every ride struct was moved to the heap.
> - Saba changed the helper to return the struct by value and the allocation disappeared from the profile.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of a houseboat guest who borrows a towel. If the towel is used and returned before checkout it stays in the boat. If the guest takes it home it must be written in the register so someone can follow up later.
> 
> **The boat is the stack frame. Checkout is the moment the function returns. A towel taken home is a value that escapes. The register is the heap that the garbage collector checks later.**

---

## 2. Common Reasons to Escape

A few patterns cause most escapes.

![A pointer passed down to extend and a value copied into priceOf do not escape while returning the address of r and saving a pointer in a global and passing a value as any all escape](../images/go-escape-analysis/cases.png)

*What escapes and what does not*

| Pattern | Escapes? | Why |
|---|---|---|
| Return `&r` from a function | Yes | The caller uses it after return |
| Store a pointer in a global or long lived struct | Yes | It outlives the function |
| Pass a value to a parameter of type `any` | Often | The interface may keep it |
| Pass a pointer down to a helper that only reads or edits it | No | The helper is done before return |
| Capture a variable in a closure that outlives the call | Yes | The closure keeps a reference |

The key idea is direction. Pointers passed down the call stack are usually safe. Pointers passed up or out to longer lived places escape.

---

## 3. Reading the Compiler Report

Build with `-gcflags=-m` and the compiler prints its decisions. Adding `-l` turns off inlining so each function is reported on its own.

![go build with gcflags m makes the compiler build a graph of pointers and report does not escape or moved to heap or leaking param](../images/go-escape-analysis/flow.png)

*How to see escape decisions*

| Message | Meaning |
|---|---|
| `does not escape` | The value or parameter stays on the stack |
| `moved to heap: r` | The local variable r is allocated on the heap |
| `leaking param: r` | The pointer passed in is kept after return |
| `escapes to heap` | A value is boxed or copied to the heap |

---

## 4. Full Example

The demo folder has a go.mod and one file with four small functions. It runs on any recent Go version.

```go
package main

import "fmt"

type Ride struct {
	Boat    string
	Minutes int
}

var lastRide *Ride

func priceOf(r Ride) int {
	return r.Minutes * 15
}

func newRide(boat string, minutes int) *Ride {
	r := Ride{Boat: boat, Minutes: minutes}
	return &r
}

func extend(r *Ride) {
	r.Minutes += 30
}

func remember(r *Ride) {
	lastRide = r
}

func main() {
	local := Ride{Boat: "Gulnar", Minutes: 60}
	extend(&local)
	p := newRide("Shabnam", 45)
	remember(p)
	total := priceOf(local) + priceOf(*p)
	fmt.Println("minutes:", local.Minutes, p.Minutes)
	fmt.Println("fare in rupees:", total)
}
```

Run `go run .` for the program output.

```plaintext
minutes: 90 45
fare in rupees: 2025
```

Now ask the compiler what it decided.

```bash
go build -gcflags='-m -l' .
```

```plaintext
# srinagar/shikara
./main.go:12:14: r does not escape
./main.go:16:14: leaking param: boat
./main.go:17:2: moved to heap: r
./main.go:21:13: r does not escape
./main.go:25:15: leaking param: r
./main.go:35:13: ... argument does not escape
./main.go:35:14: "minutes:" escapes to heap
./main.go:35:31: local.Minutes escapes to heap
./main.go:35:42: p.Minutes escapes to heap
./main.go:36:13: ... argument does not escape
./main.go:36:14: "fare in rupees:" escapes to heap
./main.go:36:33: total escapes to heap
```

1. `priceOf` takes a copy so its parameter does not escape.
2. `newRide` returns `&r` so r is moved to heap.
3. `extend` only edits through the pointer so `local` stays on the stack in main.
4. `remember` saves the pointer in a global so its parameter is leaking.
5. Values passed to `fmt.Println` are converted to interfaces and reported as escaping.

Try these changes yourself.

- Change `newRide` to return `Ride` and run the report again.
- Delete the call to `remember` and see if the report changes.
- Remove `-l` and see how inlining changes the decisions in main.

---

## 5. When to Care

Most code should be written for clarity first. Escape analysis matters in hot paths that run millions of times.

- Profile first and look for allocations in the hottest functions.
- Return small structs by value in those paths.
- Pass buffers in from the caller instead of returning new ones.
- Avoid interface parameters in tight loops when a concrete type works.

---

## 6. Common Mistakes

Escape analysis is easy to misread.

- Thinking every pointer means a heap allocation.
- Rewriting clear code to avoid escapes that do not show up in any profile.
- Reading the report with inlining on and getting confused by duplicate lines.
- Expecting the same decisions across Go versions. The analysis improves over time.

> **Golden Rule**
> 
> Pass pointers down and return values up in hot code. Use the compiler report and a profile to confirm before you change anything.

---

## 7. Interview Questions

These are common in performance focused Go interviews.

| Question | Short answer |
|---|---|
| What is escape analysis? | The compiler step that decides stack or heap for each value |
| How do you see its decisions? | Build with gcflags and the m flag |
| Does returning a pointer escape? | Yes. The value must outlive the function |
| What does leaking param mean? | A pointer argument is kept after the function returns |
| Why can passing to fmt.Println allocate? | Values are converted to interfaces that may escape |

---

## 8. Quick Revision

Five lines to remember.

- Values that may outlive their function escape to the heap.
- Returning pointers and storing them in globals cause escapes.
- Passing pointers down usually does not.
- The m flag shows the compiler's decisions and l turns off inlining.
- Optimise escapes only where a profile shows they matter.

The next lesson **The Garbage Collector** explains how Go cleans up the values that do end up on the heap.

