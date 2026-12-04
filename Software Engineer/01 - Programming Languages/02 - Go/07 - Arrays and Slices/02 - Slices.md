# Slices

*Go › Arrays and Slices*

Source: https://algorithmxlr8.io/languages/go/module-7-arrays-and-slices/go-slices

A slice is the list type you will use most in Go. It looks like an array but it has no fixed size in its type. Under the hood a slice is a small window over an array that Go manages for you.

![A slice value holds a pointer and a length and a capacity and the pointer leads to a hidden backing array](../images/go-slices/overview.png)

*A slice is a small header that points at an array*

This lesson explains what a slice is and the three common ways to create one. You will see why a function can change the elements of a slice you pass to it. You will also meet the nil slice and learn why it is safe to use.

---

## 1. Why Slices Exist

The last lesson showed that an array has its size baked into its type.

### 1.1 A story from Latur

> 💡 **Step by Step**
> 
> - Prakash runs a breakfast stall in Latur and logs every bill amount for each shift.
> - His first program stored bills in a `[50]int` array and wasted space on slow days.
> - On a festival morning there were 73 bills and the program had nowhere to put them.
> - His friend Anjali changed the type to `[]int` and one function now summed a shift of any length.

### 1.2 A slice is a view

> 💡 **Think of It Like This**
> 
> Picture a long bench at a railway station and a wooden frame you can lay over part of it. The frame shows you some seats and hides the rest. Two frames can cover the same seats.
> 
> **The bench is the backing array. The frame is the slice. Where the frame starts is the pointer and how many seats it shows is the length. When two frames cover one seat they see the same passenger.**

---

## 2. Creating Slices

There are three everyday ways to get a slice.

### 2.1 A slice literal

Write the values in braces with empty square brackets in front. Go builds a backing array and gives you a slice over all of it.

```go
morning := []int{120, 80, 150}
```

### 2.2 The make function

Use `make` when you know how many elements you want but not their values yet. Every element starts at its zero value.

```go
slots := make([]string, 3)
```

### 2.3 Slicing an array

Writing `week[1:4]` gives a slice over elements 1 to 3 of an existing array. The slice does not copy anything. It points into the array that is already there.

| How you create it | What happens |
|---|---|
| Literal with values | Go builds a new array and returns a slice over it |
| `make` with a length | Go builds an array of zero values |
| Slicing an array with low and high | No new array and the slice points into the old one |
| `var s []int` | A nil slice with no array yet |

---

## 3. What a Slice Really Holds

A slice value is only three words of memory.

- A pointer to the first element it can see.
- A length which is how many elements it shows now.
- A capacity which is how far the backing array goes beyond that start.

The type `[]int` says nothing about size. That is why one function with a `[]int` parameter accepts a slice of 3 items or 3000 items. Length and capacity get a full lesson of their own next.

---

## 4. Passing Slices to Functions

Go still passes everything by value but for a slice the value is just the header.

![Passing a slice copies only its header and both headers point to one backing array so the function changes are visible in main](../images/go-slices/share.png)

*A copied header still points to the same array*

The function receives its own copy of the pointer and length and capacity. The pointer leads to the same backing array. So when the function writes `prices[i] -= off` the caller sees the new values. This is very different from arrays where the whole thing is copied.

---

## 5. Full Demo Program

This program handles the bills of a breakfast stall. It runs on any recent Go version.

```go
package main

import "fmt"

func applyDiscount(prices []int, off int) {
	for i := range prices {
		prices[i] -= off
	}
}

func sum(prices []int) int {
	total := 0
	for _, p := range prices {
		total += p
	}
	return total
}

func main() {
	morning := []int{120, 80, 150}
	evening := []int{60, 90, 200, 110, 75}
	fmt.Println("morning:", morning, "sum:", sum(morning))
	fmt.Println("evening:", evening, "sum:", sum(evening))

	applyDiscount(evening, 10)
	fmt.Println("after discount:", evening)

	week := [5]int{10, 20, 30, 40, 50}
	mid := week[1:4]
	mid[0] = 99
	fmt.Println("view:", mid, "array:", week)

	slots := make([]string, 3)
	slots[0] = "Poha"
	slots[2] = "Chai"
	fmt.Printf("slots: %q\n", slots)

	var none []int
	fmt.Println("nil slice:", none == nil, len(none), sum(none))
}
```

Save it as orders.go and run `go run orders.go` to see this output.

```plaintext
morning: [120 80 150] sum: 350
evening: [60 90 200 110 75] sum: 535
after discount: [50 80 190 100 65]
view: [99 30 40] array: [10 99 30 40 50]
slots: ["Poha" "" "Chai"]
nil slice: true 0 0
```

1. One `sum` function works for the morning slice of 3 bills and the evening slice of 5 bills.
2. `applyDiscount` changes the evening slice in place because both headers share an array.
3. `week[1:4]` is a view so writing `mid[0]` also changes `week[1]` to 99.
4. `make([]string, 3)` gives three empty strings and two of them are then filled.
5. A nil slice has length 0 and ranging over it simply does nothing.

Try these changes yourself.

- Change the parameter of `applyDiscount` to an array type and watch the discount vanish in main.
- Print `week[1:4]` again after setting `week[2]` to 0.
- Pass `evening[:2]` to `sum` and check the smaller total.

---

## 6. Common Mistakes

Most slice bugs come from forgetting that slices share memory.

- Thinking a function got a private copy and then being surprised that the caller's data changed.
- Writing `s[5] = x` on a slice of length 3 and getting an index out of range panic.
- Comparing two slices with `==`. Only comparison with nil is allowed.
- Checking `s == nil` to mean empty when `len(s) == 0` is the right test.

> **Golden Rule**
> 
> A slice is a view and not a box. Many slices can look at one array so know who else is looking before you write.

---

## 7. Interview Questions

These come up in nearly every Go screening round.

| Question | Short answer |
|---|---|
| What is a slice made of? | A pointer and a length and a capacity |
| How is a slice different from an array? | Its size is not in the type and it shares a backing array |
| Does passing a slice copy its elements? | No. Only the small header is copied |
| What is the zero value of a slice? | nil with length 0 and capacity 0 |
| Can two slices be compared with ==? | No. A slice can only be compared with nil |

---

## 8. Quick Revision

Hold on to these five facts.

- A slice is a pointer plus a length plus a capacity over a backing array.
- Create slices with a literal or with make or by slicing an array.
- Slicing an array copies nothing and shares its memory.
- Functions that receive a slice can change its elements for the caller.
- A nil slice is safe to read with len and range.

The next lesson **Length and Capacity** looks closely at the two numbers inside every slice and how they differ.

