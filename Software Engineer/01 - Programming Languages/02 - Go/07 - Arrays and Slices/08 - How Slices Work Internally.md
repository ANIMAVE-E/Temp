# How Slices Work Internally

*Go › Arrays and Slices*

Source: https://algorithmxlr8.io/languages/go/module-7-arrays-and-slices/go-how-slices-work-internally

Every rule in this module comes from one small structure. A slice is a header of three machine words that points at an array. Once you can picture that header you can predict every sharing bug and every growth cost without running the code.

![A 24 byte slice header with a data pointer and length and capacity points to a backing array that growslice replaces when it fills](../images/go-how-slices-work-internally/overview.png)

*The slice header and the array behind it*

This lesson opens the header and shows how it moves through function calls. You will see how the runtime grows the array and why the size steps change after a point. The demo uses the unsafe package only to observe memory and never to change it.

---

## 1. Why the Inside Matters

Interviewers love slice puzzles because the answers depend on the header.

### 1.1 A story from Meerut

> 💡 **Step by Step**
> 
> - Vikas keeps the daily ledger for a sports goods workshop in Meerut.
> - His helper function appended each sale to a slice but the caller never saw the new entries.
> - Strangely the hidden values were still sitting in the backing array.
> - Pooja drew the header on paper and showed him that the length change lived only in the function copy.

### 1.2 The token slip

> 💡 **Think of It Like This**
> 
> At a cloak room you get a small token slip. The slip says which rack and how many bags you left and how many hooks that rack has. Your bags stay on the rack.
> 
> **The slip is the slice header. The rack number is the data pointer. The bag count is the length and the hooks on the rack are the capacity. A photocopy of the slip still leads to the same rack but writing a new bag count on the copy does not change your original slip.**

---

## 2. The Slice Header

The runtime defines a slice as a struct with three fields.

```go
type slice struct {
	array unsafe.Pointer
	len   int
	cap   int
}
```

| Field | Role | Size on 64 bit |
|---|---|---|
| array | Address of the first visible element | 8 bytes |
| len | How many elements are visible | 8 bytes |
| cap | Room from that address to the array end | 8 bytes |

So `unsafe.Sizeof` of any slice is 24 bytes on a 64 bit machine. The elements are never inside the header. A nil slice is simply a header with a nil pointer and two zeros.

---

## 3. Headers Across Function Calls

Go passes the header by value like any other struct.

![main passes a header with len 2 to addEntry which writes 500 into the shared array but main still sees len 2](../images/go-how-slices-work-internally/call.png)

*The function changes the array but not the caller's length*

Inside `addEntry` the append has room so it writes 500 into slot 2 of the shared array. It then updates the length in its own header copy. The caller's header still says length 2. The value is in memory but the caller cannot see it through its length. The fix is to return the new slice and assign it in the caller.

---

## 4. How Growth Is Decided

When append needs more room it calls `runtime.growslice`.

1. If the needed length is more than double the old capacity it uses the needed length.
2. Below 256 elements the new capacity is double the old one.
3. Above 256 it grows by a factor that slides from about 2 toward 1.25.
4. The result is rounded up to a memory size class so the numbers look uneven.
5. A new array is allocated and old elements are copied in.

This is why the demo shows clean doubling up to 512 and then steps like 848 and 1280. Recent compilers may also start a small append loop with a 32 byte buffer which is why the first capacity is 4. The exact values depend on the Go version and the element size. Never write code that depends on them.

---

## 5. Full Demo Program

This program inspects a workshop ledger. It needs Go 1.20 or newer for `unsafe.SliceData`. The growth numbers below come from Go 1.27.

```go
package main

import (
	"fmt"
	"unsafe"
)

func addEntry(entries []int, amount int) {
	entries = append(entries, amount)
	fmt.Println("inside:", len(entries), cap(entries))
}

func addEntryFixed(entries []int, amount int) []int {
	return append(entries, amount)
}

func main() {
	var ledger []int
	fmt.Println("header size:", unsafe.Sizeof(ledger), "bytes")

	caps := []int{}
	last := -1
	for i := 0; i < 2000; i++ {
		ledger = append(ledger, i)
		if cap(ledger) != last {
			last = cap(ledger)
			caps = append(caps, last)
		}
	}
	fmt.Println("growth:", caps)

	room := make([]int, 2, 10)
	addEntry(room, 500)
	fmt.Println("caller:", len(room), "hidden value:", room[:3][2])

	room = addEntryFixed(room, 700)
	fmt.Println("fixed:", room)

	a := make([]int, 3, 3)
	b := a[1:]
	c := append(a, 4)
	fmt.Println("b shares a:", unsafe.SliceData(b) == &a[1])
	fmt.Println("c shares a:", unsafe.SliceData(c) == unsafe.SliceData(a))
}
```

Save it as ledger.go and run `go run ledger.go` to see this output.

```plaintext
header size: 24 bytes
growth: [4 8 16 32 64 128 256 512 848 1280 1792 2560]
inside: 3 10
caller: 2 hidden value: 500
fixed: [0 0 700]
b shares a: true
c shares a: false
```

1. The header is 24 bytes no matter how many elements the array holds.
2. Capacity doubles while small and then grows by smaller steps rounded to size classes.
3. `addEntry` sees length 3 but the caller still sees 2 even though 500 sits in slot 2.
4. `addEntryFixed` returns the slice so the caller gets the new length.
5. `SliceData` proves that `b` shares the array while the append on a full slice moved to a new one.

Try these changes yourself.

- Change the ledger element type to a large struct and watch the growth steps change.
- Make `room` with capacity 2 and check whether the hidden value still appears.
- Print `unsafe.Sizeof` of an empty string and compare it with the slice header.

---

## 6. Common Mistakes

Most of these come from forgetting that the header is a copy.

- Appending inside a helper and not returning the slice to the caller.
- Depending on exact capacity numbers that change between Go versions.
- Keeping a small sub slice that pins a huge backing array in memory.
- Using unsafe to write through slice pointers in normal application code.

> **Golden Rule**
> 
> A slice is a header passed by value. Return the slice whenever a function might change its length.

---

## 7. Interview Questions

These questions test the mental model of the header.

| Question | Short answer |
|---|---|
| What are the fields of a slice header? | A data pointer and a length and a capacity |
| How big is a slice header on 64 bit? | 24 bytes |
| Why does append in a helper not show up in main? | The helper changed only its copy of the length |
| How does capacity grow for small slices? | It roughly doubles |
| Which runtime function grows a slice? | runtime.growslice |

---

## 8. Quick Revision

The whole module rests on these facts.

- A slice header holds a pointer and a length and a capacity.
- The header is copied on assignment and on every function call.
- Writes through a copied header reach the same array.
- Length changes in a copy never reach the original header.
- growslice doubles small slices and grows large ones more gently.

This completes Module 7. The next lesson **Creating Maps** starts Module 8 with Go's built in hash map.

