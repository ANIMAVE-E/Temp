# Appending to Slices

*Go › Arrays and Slices*

Source: https://algorithmxlr8.io/languages/go/module-7-arrays-and-slices/go-appending-to-slices

Slices become truly useful when they grow. The built in `append` function adds elements to the end of a slice and handles memory for you. It is simple to call but it has one rule that every Go developer must remember.

![append checks whether the length is below capacity and either writes in place or makes a bigger array and copies first](../images/go-appending-to-slices/overview.png)

*What append does on every call*

This lesson covers how to call append with one value or many values or another slice. You will see how capacity grows when the array fills up. You will also learn the sharing trap that catches people who append to the same base slice twice.

---

## 1. Why append Exists

Arrays cannot grow and a slice index cannot go past the length.

### 1.1 A story from Madurai

> 💡 **Step by Step**
> 
> - Karthik runs a tiffin centre near the Madurai temple and records every order on a tablet.
> - His first version used `make([]string, 50)` and wrote by index with a counter.
> - On Pongal day the 51st order crashed the app with an index out of range panic.
> - Lakshmi replaced the counter with `append` and the list grew as far as the day needed.

### 1.2 A plate that gets swapped

> 💡 **Think of It Like This**
> 
> A waiter keeps serving vadas on a small plate. When the plate is full he brings a bigger plate and moves all the vadas onto it before adding the next one.
> 
> **The plate is the backing array. The vadas are the elements. Moving to a bigger plate is the copy that append does when capacity runs out. The waiter handing you the new plate is append returning a new slice.**

---

## 2. Calling append

Append takes a slice and one or more values and returns the updated slice.

```go
orders = append(orders, "idli")
orders = append(orders, "kesari", "coffee")
orders = append(orders, evening...)
```

| Form | Effect |
|---|---|
| One value | Adds a single element at the end |
| Many values | Adds each value in order |
| Another slice with three dots | Adds every element of that slice |
| Nil slice as the first argument | Works fine and allocates the first array |

You must assign the result back. Append may return a header that points at a brand new array. If you ignore the result the original variable still has the old length and you lose the new element. The compiler reports an error when the result is not used at all.

---

## 3. How Growth Works

When length equals capacity there is no free slot left.

The runtime then allocates a larger array and copies every old element into it. For small slices the new capacity is about double the old one. For large slices it grows by a smaller factor so memory is not wasted. The exact numbers are a runtime detail and can change between Go versions.

Each growth step costs a copy. If you know you will add about 100 items create the slice with `make([]int, 0, 100)`. Then all 100 appends write into the same array with no copying.

---

## 4. The Sharing Trap

Append writes in place whenever there is spare capacity.

![Two appends to a base slice with spare capacity both write into slot 3 of one shared array so a and b show the same values](../images/go-appending-to-slices/alias.png)

*Two appends to one base can overwrite each other*

Here `base` has length 3 and capacity 4. The first append writes 1 into slot 3 and returns slice `a`. The second append writes 2 into that same slot and returns `b`. Both slices share the array so both now end in 2.

When the base is already full the story changes. Append allocates a new array so the result no longer shares memory with the original. The demo shows both cases side by side.

---

## 5. Full Demo Program

This program builds the order list of a tiffin centre. It runs on any recent Go version. The capacity numbers come from Go 1.27 and may differ slightly on other versions.

```go
package main

import "fmt"

func main() {
	var orders []string
	lastCap := cap(orders)
	for _, item := range []string{"idli", "vada", "dosa", "pongal", "upma"} {
		orders = append(orders, item)
		if cap(orders) != lastCap {
			fmt.Printf("grew: len=%d cap=%d\n", len(orders), cap(orders))
			lastCap = cap(orders)
		}
	}
	fmt.Println("orders:", orders)

	evening := []string{"bajji", "sundal"}
	orders = append(orders, evening...)
	orders = append(orders, "kesari", "coffee")
	fmt.Println("all:", len(orders), orders[5:])

	base := make([]int, 3, 4)
	a := append(base, 1)
	b := append(base, 2)
	fmt.Println("shared:", a, b)

	full := []int{7, 8, 9}
	c := append(full, 10)
	c[0] = 0
	fmt.Println("separate:", full, c)

	bills := make([]int, 0, 100)
	for i := 1; i <= 100; i++ {
		bills = append(bills, i*10)
	}
	fmt.Println("bills:", len(bills), cap(bills), bills[99])
}
```

Save it as idli.go and run `go run idli.go` to see this output.

```plaintext
grew: len=1 cap=1
grew: len=2 cap=2
grew: len=3 cap=4
grew: len=5 cap=8
orders: [idli vada dosa pongal upma]
all: 9 [bajji sundal kesari coffee]
shared: [0 0 0 2] [0 0 0 2]
separate: [7 8 9] [0 8 9 10]
bills: 100 100 1000
```

1. Starting from a nil slice the capacity jumps 1 then 2 then 4 then 8 as items arrive.
2. `evening...` spreads a whole slice into append and two more values follow.
3. `a` and `b` both print 2 at the end because they share spare capacity.
4. `full` had no spare room so `c` got a new array and changing it left `full` alone.
5. Preallocating 100 slots means the bills slice never grows during the loop.

Try these changes yourself.

- Change `base` to `make([]int, 3)` and watch `a` and `b` become different.
- Remove the capacity from the bills slice and print every time it grows.
- Call `append(orders, "tea")` without assigning it and read the compiler message.

---

## 6. Common Mistakes

Append bugs are quiet and hard to spot in review.

- Calling append and not storing the result back in the variable.
- Appending to one base slice from two places and expecting independent results.
- Appending inside a function and expecting the caller's slice length to change.
- Growing a big slice one item at a time when the final size was known up front.

> **Golden Rule**
> 
> Always write `s = append(s, x)`. If two slices must stay separate give each its own array.

---

## 7. Interview Questions

Append questions test whether you understand the backing array.

| Question | Short answer |
|---|---|
| Why must you assign the result of append? | It may return a header for a new array |
| What happens when len equals cap? | A bigger array is allocated and old items are copied |
| How do you append one slice to another? | Pass the second slice followed by three dots |
| Can append on a nil slice panic? | No. It allocates the first array |
| Why preallocate capacity? | To avoid repeated growth and copying |

---

## 8. Quick Revision

Five things to remember about append.

- append adds values at the end and returns the updated slice.
- Always assign the result back to the slice variable.
- When capacity runs out Go allocates a bigger array and copies.
- Appends to a base with spare room can overwrite each other.
- Preallocate with make and a capacity when you know the size.

The next lesson **Slicing a Slice** explains low and high and max bounds and how to cut a slice safely.

