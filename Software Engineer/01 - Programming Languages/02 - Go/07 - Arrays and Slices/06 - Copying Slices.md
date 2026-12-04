# Copying Slices

*Go › Arrays and Slices*

Source: https://algorithmxlr8.io/languages/go/module-7-arrays-and-slices/go-copying-slices

Assigning one slice to another never copies the elements. Both variables end up looking at the same backing array. When you need a real independent copy Go gives you the built in `copy` function and the `slices.Clone` helper.

![copy moves each fish name from array A of the source into array B of the destination and returns 4](../images/go-copying-slices/overview.png)

*copy fills a second array so the two slices stop sharing*

This lesson shows how copy works and why the destination must already have a length. You will see how many elements get copied when lengths differ. You will also learn a few patterns such as shifting items left and copying a string into bytes.

---

## 1. Why a Real Copy Matters

Shared arrays are fast but sometimes you need data that nobody else can touch.

### 1.1 A story from Mangalore

> 💡 **Step by Step**
> 
> - Rohan runs a fish auction stall at the Mangalore harbour and keeps a slice of fish names from the morning boats.
> - He wrote `backup := catch` before marking items as sold.
> - Every SOLD mark showed up in the backup too and the evening report was wrong.
> - Shreya changed it to `make` plus `copy` and the backup finally kept the morning list.

### 1.2 Photocopy versus sharing a notebook

> 💡 **Think of It Like This**
> 
> Giving a friend your notebook means any line they scratch out is gone for you too. Giving them a photocopy means they can scribble all they want and your notebook stays clean.
> 
> **Handing over the notebook is plain assignment. The photocopy is what copy makes. The blank paper in the machine is the destination slice and it must have enough pages before you start.**

---

## 2. How copy Works

The signature is `copy(dst, src)` and it returns how many elements it moved.

```go
backup := make([]string, len(catch))
n := copy(backup, catch)
```

The destination comes first like an assignment. Copy writes into the existing slots of `dst` and never grows it. So you must create the destination with the right length first. A nil or empty destination receives nothing.

![copy looks at the length of destination and source and moves the smaller count so a nil destination gets zero items](../images/go-copying-slices/min.png)

*copy always moves the smaller of the two lengths*

| Situation | Result |
|---|---|
| Destination length equals source length | Every element is copied |
| Destination is shorter | Only the first part of the source fits |
| Destination is nil or empty | Nothing is copied and n is 0 |
| Source and destination overlap | Still correct because copy handles overlap |
| Source is a string and destination is bytes | The bytes of the string are copied |

---

## 3. Other Ways to Copy

Modern Go gives you shorter options for the most common need.

### 3.1 slices.Clone

Since Go 1.21 the `slices` package has `Clone`. It returns a new slice with the same elements in a fresh array. It is the clearest choice when you want a full copy.

### 3.2 append onto nothing

Older code often writes `append([]string(nil), catch...)`. It builds a new array and fills it. It works but Clone says what you mean more clearly.

### 3.3 Shifting inside one slice

Copy can move elements within the same slice. Writing `copy(q, q[1:])` shifts everything one place left. Then trim the last slot to remove the first element. This is how a small queue can drop its head without allocating.

---

## 4. Full Demo Program

This program manages the fish list of an auction stall. Every line of output proves one rule from this lesson. It needs Go 1.21 or newer for the slices package.

```go
package main

import (
	"fmt"
	"slices"
)

func main() {
	catch := []string{"pomfret", "kingfish", "mackerel", "sardine"}

	var empty []string
	n := copy(empty, catch)
	fmt.Println("into nil:", n, empty)

	backup := make([]string, len(catch))
	n = copy(backup, catch)
	backup[0] = "SOLD"
	fmt.Println("copied:", n, "catch[0]:", catch[0], "backup[0]:", backup[0])

	small := make([]string, 2)
	n = copy(small, catch)
	fmt.Println("small:", n, small)

	clone := slices.Clone(catch)
	clone[1] = "prawns"
	fmt.Println("clone:", clone[1], "catch:", catch[1])

	queue := []int{1, 2, 3, 4, 5}
	copy(queue, queue[1:])
	queue = queue[:len(queue)-1]
	fmt.Println("shifted:", queue)

	buf := make([]byte, 4)
	n = copy(buf, "BOAT-7")
	fmt.Println("bytes:", n, string(buf))
}
```

Save it as fish.go and run `go run fish.go` to see this output.

```plaintext
into nil: 0 []
copied: 4 catch[0]: pomfret backup[0]: SOLD
small: 2 [pomfret kingfish]
clone: prawns catch: kingfish
shifted: [2 3 4 5]
bytes: 4 BOAT
```

1. Copying into a nil slice moves zero elements because there is no room.
2. A destination made with the full length gets all four names and marking it SOLD leaves the source alone.
3. A destination with only two slots receives the first two names.
4. `slices.Clone` gives an independent slice in one call.
5. Copying the queue onto itself shifts items left and the last line copies four bytes of a string.

Try these changes yourself.

- Replace `make` with `make([]string, 0, len(catch))` and see why n becomes 0.
- Use `append([]string(nil), catch...)` instead of Clone and compare.
- Shift the queue right with `copy(queue[1:], queue)` and print it.

---

## 5. Common Mistakes

Copy has a short signature but people still trip on it.

- Creating the destination with capacity but zero length so nothing is copied.
- Swapping the arguments and copying the empty slice over the source.
- Thinking `b := a` makes a copy of the elements.
- Copying a slice of pointers and expecting the pointed data to be copied too.

> **Golden Rule**
> 
> Copy fills length and never grows anything. Make the destination with the right length first.

---

## 6. Interview Questions

Copy questions are short but test real understanding.

| Question | Short answer |
|---|---|
| What does copy return? | The number of elements it copied |
| How many elements does copy move? | The smaller of the two lengths |
| Does copy grow the destination? | No. It only writes into existing slots |
| Is copy safe when slices overlap? | Yes. It handles overlapping memory correctly |
| What is the simplest full copy since Go 1.21? | slices.Clone |

---

## 7. Quick Revision

Keep these copy rules close.

- Assignment shares the array and copy gives a separate one.
- copy(dst, src) moves the smaller of the two lengths.
- The destination needs a length and not just capacity.
- slices.Clone is the clearest way to duplicate a slice.
- Copy works on overlapping slices and from a string into bytes.

The next lesson **Multidimensional Slices** builds grids from slices of slices.

