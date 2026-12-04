# Stack and Heap in Go

*Go › Memory and Runtime*

Source: https://algorithmxlr8.io/languages/go/module-24-memory-and-runtime/go-stack-and-heap-in-go

Go keeps values in two places. The stack holds the local variables of each running function and is cleaned up the moment the function returns. The heap holds values that must live longer and is cleaned up by the garbage collector. Knowing which is which explains a lot about Go performance.

![A goroutine stack holds the main and fixedSum frames while the shared heap holds a Bale kept by a global pointer and a slice sized at run time that the garbage collector frees later](../images/go-stack-and-heap-in-go/overview.png)

*Stack frames and the shared heap*

This lesson explains how stack frames work and why stack memory is almost free. You will see how goroutine stacks start tiny and grow when needed. A full program counts heap allocations for four small functions so you can see the difference in numbers.

---

## 1. Why Memory Location Matters

Allocating on the heap costs more than it looks. Each heap value must later be found and freed by the garbage collector.

### 1.1 A story from Silchar

> 💡 **Step by Step**
> 
> - Debojit runs a tea auction platform in Silchar that prices bales from gardens across the Barak valley.
> - His developer Rupali noticed the price service spent a large share of CPU time in garbage collection.
> - Each request built small helper structs and returned pointers to them even though nobody kept them.
> - She changed the helpers to return plain values so the structs stayed on the stack.
> - Heap allocations per request fell by more than half and garbage collection time dropped with them.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of a plate of snacks served at your own desk and a common pantry in the office. Your plate is cleared the moment you leave the desk. The pantry keeps things for everyone and a cleaner comes round now and then to throw out what nobody needs.
> 
> **Your desk plate is the stack frame of a function. Leaving the desk is returning. The pantry is the heap. The cleaner is the garbage collector. Food that someone else might still want has to go in the pantry.**

---

## 2. The Stack

Every goroutine has its own stack. Each function call pushes a frame and each return pops it.

![Calling fixedSum pushes a frame by moving the stack pointer and locals live in it and returning pops the frame so the memory is free at no GC cost](../images/go-stack-and-heap-in-go/frames.png)

*A function frame on the stack*

- Allocating a frame is just moving the stack pointer.
- Freeing it on return costs nothing and the garbage collector never sees it.
- Stack memory is private to one goroutine so no locks are needed.
- Values stay close together which suits the CPU cache.

---

## 3. Goroutine Stacks Grow

Threads in most languages get a fixed stack of a megabyte or more. A Go goroutine starts with only 8 KB.

![A new goroutine gets an 8 KB stack and when a frame does not fit the runtime allocates a stack twice as big and copies frames so calls go on](../images/go-stack-and-heap-in-go/grow.png)

*How a goroutine stack grows*

When a call needs more room the runtime allocates a larger stack and copies the old frames into it. It also fixes every pointer into the old stack. This is why a Go program can run a hundred thousand goroutines and still recurse deeply in one of them. The default limit is 1 GB per goroutine on 64 bit systems.

---

## 4. The Heap

The heap is shared by all goroutines. A value goes there when the compiler cannot prove it dies with the function.

| Situation | Usually lives on |
|---|---|
| Local int or small struct used only inside the function | Stack |
| Value returned by copy | Stack of the caller |
| Pointer stored in a global or a long lived struct | Heap |
| Slice whose size is known only at run time | Heap |
| Value too large for a stack frame | Heap |

You do not choose the place in Go code. The compiler decides with escape analysis which the next lesson covers in depth. The keyword `new` or the `&` operator does not force a heap allocation on its own.

---

## 5. Full Example

The program uses `testing.AllocsPerRun` to count heap allocations per call. It needs Go 1.22 or newer for range over an integer.

```go
package main

import (
	"fmt"
	"testing"
)

type Bale struct {
	Garden string
	Kg     int
}

var kept *Bale

func valueBale() Bale {
	return Bale{Garden: "Cachar", Kg: 180}
}

func keepBale() {
	kept = &Bale{Garden: "Cachar", Kg: 180}
}

func fixedSum() int {
	weights := make([]int, 8)
	for i := range weights {
		weights[i] = i * 10
	}
	total := 0
	for _, w := range weights {
		total += w
	}
	return total
}

var size = 8

func dynamicSum() int {
	weights := make([]int, size)
	total := 0
	for i := range weights {
		weights[i] = i * 10
		total += weights[i]
	}
	return total
}

func depth(n int) int {
	var pad [64]byte
	if n == 0 {
		return int(pad[0])
	}
	return depth(n-1) + 1
}

func main() {
	var b Bale
	fmt.Println("value return allocs:", testing.AllocsPerRun(1000, func() { b = valueBale() }))
	fmt.Println("pointer kept in global allocs:", testing.AllocsPerRun(1000, keepBale))
	fmt.Println("fixed size slice allocs:", testing.AllocsPerRun(1000, func() { fixedSum() }))
	fmt.Println("runtime size slice allocs:", testing.AllocsPerRun(1000, func() { dynamicSum() }))
	fmt.Println("bale:", b.Garden, b.Kg, "kept:", kept.Kg)
	fmt.Println("recursion depth reached:", depth(100000))
}
```

Save it as allocs.go and run `go run allocs.go` to see this output.

```plaintext
value return allocs: 0
pointer kept in global allocs: 1
fixed size slice allocs: 0
runtime size slice allocs: 1
bale: Cachar 180 kept: 180
recursion depth reached: 100000
```

1. Returning a Bale by value makes zero heap allocations.
2. Storing a pointer in the global `kept` forces one heap allocation.
3. A slice of fixed size 8 that never leaves the function fits on the stack.
4. A slice sized by a variable goes to the heap because its size is unknown at compile time.
5. A recursion of one hundred thousand calls works because the goroutine stack grows.

Try these changes yourself.

- Make `valueBale` return a pointer and keep it in a local variable only.
- Raise the fixed slice size to 100000 and count allocations again.
- Run `go build -gcflags=-m allocs.go` to see the compiler's own notes.

---

## 6. Common Mistakes

Most memory myths come from other languages.

- Believing `&T{}` always means heap. The compiler may keep it on the stack.
- Returning pointers to small structs by habit and creating garbage for no reason.
- Assuming goroutine stacks are as large as thread stacks.
- Guessing about allocations instead of measuring with benchmarks or AllocsPerRun.

> **Golden Rule**
> 
> Prefer values for small short lived data and measure allocations before and after any memory change.

---

## 7. Interview Questions

Memory questions often come after concurrency questions.

| Question | Short answer |
|---|---|
| Why is stack memory cheap? | Push and pop move a pointer and the GC never scans it |
| How big is a new goroutine stack? | 8 KB and it grows by copying |
| Who decides stack or heap in Go? | The compiler through escape analysis |
| Does new always allocate on the heap? | No. Only if the value escapes |
| How can you count allocations? | testing.AllocsPerRun or benchmarks with benchmem |

---

## 8. Quick Revision

Five points before the next lesson.

- Each goroutine has its own stack and all share one heap.
- Stack frames are freed on return with no GC work.
- Goroutine stacks start at 8 KB and grow by copying.
- Values that outlive their function go to the heap.
- The compiler chooses and you can measure the result.

The next lesson **Escape Analysis** shows exactly how the compiler decides which values move to the heap.

