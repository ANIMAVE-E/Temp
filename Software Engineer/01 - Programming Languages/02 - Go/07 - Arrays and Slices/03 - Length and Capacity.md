# Length and Capacity

*Go › Arrays and Slices*

Source: https://algorithmxlr8.io/languages/go/module-7-arrays-and-slices/go-length-and-capacity

Every slice carries two numbers. The length says how many elements you can read right now. The capacity says how many elements the backing array has room for from where the slice starts.

![make with length 3 and capacity 8 allocates eight slots where three are visible and five are reserved](../images/go-length-and-capacity/overview.png)

*Length is what you see and capacity is the room behind it*

This lesson shows how to read both numbers and how to set them with make. You will learn how slicing changes them and what happens when you reach past capacity. The demo models seats on a bus that has been booked only in part.

---

## 1. Why Two Numbers

Length alone cannot tell Go how much memory is already reserved.

### 1.1 A story from Ludhiana

> 💡 **Step by Step**
> 
> - Gurpreet runs a small bus service from Ludhiana to Amritsar with 8 seats per van.
> - His booking code kept a slice of booked seat numbers and printed only `len`.
> - On busy days he could not tell how many seats were still free in the van.
> - Simran showed him that `cap` gave the van size and the free seats were capacity minus length.

### 1.2 Booked seats and empty seats

> 💡 **Think of It Like This**
> 
> A shared auto has room for eight passengers. Right now three people are sitting inside. The driver can take five more without calling a bigger auto.
> 
> **The people sitting inside are the length. The total seats in the auto are the capacity. Calling a bigger auto when it is full is what append does when capacity runs out.**

---

## 2. Reading len and cap

Two built in functions give you the numbers.

```go
s := []int{1, 2, 3, 4}
fmt.Println(len(s), cap(s))
```

For a slice literal both numbers are equal. Here each prints 4. You may index only from 0 up to length minus one. Capacity does not let you read past the length with an index.

| Expression | Meaning |
|---|---|
| `len(s)` | How many elements the slice shows |
| `cap(s)` | Room from the slice start to the array end |
| Valid index | Any number below the length |
| Free room | Capacity minus length |
| Nil slice | Both numbers are zero |

---

## 3. Setting Capacity with make

The make function takes an optional third argument.

```go
seats := make([]int, 3, 8)
```

This builds an array of eight ints and returns a slice of length 3 over it. Three slots are visible and five wait behind them. Making the capacity larger than the length is useful when you know roughly how many items will arrive. If the length is larger than the capacity the code does not compile.

---

## 4. How Slicing Changes the Numbers

A new slice made with `s[low:high]` gets length high minus low. Its capacity is the old capacity minus low.

![Reslicing seats to 5 keeps capacity 8 and starting at 2 leaves capacity 6 while going to 9 panics](../images/go-length-and-capacity/reslice.png)

*Slicing can grow up to capacity but never past it*

- The high bound may go past the length as long as it stays within capacity. So `seats[:5]` is allowed.
- Moving the low bound forward reduces the capacity because the start moves along the array.
- `s[:0]` keeps the array and capacity but shows nothing. It is a common way to reuse memory.
- Any high bound above capacity panics at run time.

---

## 5. Full Demo Program

This program books seats in a van with room for eight. It runs on any recent Go version and uses only the standard library.

```go
package main

import "fmt"

func show(name string, s []int) {
	fmt.Printf("%-8s len=%d cap=%d %v\n", name, len(s), cap(s), s)
}

func main() {
	seats := make([]int, 3, 8)
	seats[0], seats[1], seats[2] = 101, 102, 103
	show("seats", seats)

	more := seats[:5]
	show("more", more)

	tail := seats[2:]
	show("tail", tail)

	empty := seats[:0]
	show("empty", empty)

	full := seats[:cap(seats)]
	full[7] = 108
	show("full", full)

	lit := []int{1, 2, 3, 4}
	show("lit", lit)
	show("lit[1:3]", lit[1:3])

	defer func() {
		fmt.Println("recovered:", recover())
	}()
	_ = seats[:9]
}
```

Save it as seats.go and run `go run seats.go` to get this output.

```plaintext
seats    len=3 cap=8 [101 102 103]
more     len=5 cap=8 [101 102 103 0 0]
tail     len=1 cap=6 [103]
empty    len=0 cap=8 []
full     len=8 cap=8 [101 102 103 0 0 0 0 108]
lit      len=4 cap=4 [1 2 3 4]
lit[1:3] len=2 cap=3 [2 3]
recovered: runtime error: slice bounds out of range [:9] with capacity 8
```

1. `make([]int, 3, 8)` shows three seats and keeps five more in reserve.
2. `seats[:5]` grows the view to five and the two new slots read as zero.
3. `seats[2:]` starts at slot 2 so its capacity drops to 6.
4. `seats[:cap(seats)]` shows all eight slots and writing slot 7 works.
5. `seats[:9]` goes past capacity and the deferred function recovers the panic message.

Try these changes yourself.

- Make the van with `make([]int, 3)` and run again to see which lines panic.
- Print `tail[1:]` and work out its length and capacity first.
- Write `empty[0] = 5` and read the index error at run time.

---

## 6. Common Mistakes

Length and capacity are easy to confuse under pressure.

- Indexing up to capacity when an index must stay below the length.
- Writing `make([]int, n)` and then appending n items which leaves n zeros at the front.
- Forgetting that slicing from a later start reduces capacity.
- Thinking a slice made with `s[:0]` has released its memory.

> **Golden Rule**
> 
> Index with length. Plan memory with capacity. Never mix the two.

---

## 7. Interview Questions

Expect at least one of these in a Go round.

| Question | Short answer |
|---|---|
| What does cap return for a slice? | The room from the slice start to the end of the backing array |
| Can you index a slice up to its capacity? | No. Indexes must be below the length |
| What is the capacity of s[2:] when cap(s) is 8? | Six because the start moved two places |
| Why use make with a capacity? | To reserve room so later appends do not reallocate |
| What happens when you slice past capacity? | The program panics with a bounds error |

---

## 8. Quick Revision

Five points to keep.

- Length is how many elements a slice shows.
- Capacity is how much room the backing array has from the slice start.
- make takes a length and an optional capacity.
- Reslicing may extend up to capacity and the low bound lowers capacity.
- Going past capacity panics while staying inside it shares the same array.

The next lesson **Appending to Slices** shows what append does when the length meets the capacity.

