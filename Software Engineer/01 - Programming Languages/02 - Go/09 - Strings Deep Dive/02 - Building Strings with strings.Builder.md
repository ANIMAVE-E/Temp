# Building Strings with strings.Builder

*Go › Strings Deep Dive*

Source: https://algorithmxlr8.io/languages/go/module-9-strings-deep-dive/go-building-strings-with-strings-builder

Strings in Go cannot change. So every time you join two strings Go makes a third one and copies both into it. Doing that in a loop copies the growing text again and again. The `strings.Builder` type fixes this by collecting bytes in one buffer and turning them into a string once at the end.

![Using plus equals in a loop copies the whole text each step and causes hundreds of allocations while a Builder writes into one buffer with only a few](../images/go-building-strings-with-strings-builder/overview.png)

*Why a Builder beats plus equals in loops*

This lesson shows how to use a Builder and its write methods. You will learn when to call Grow and how to print into a Builder with fmt. The demo prints a receipt for a tea stall and compares memory use.

---

## 1. The Cost of Plus Equals

Small joins are fine but loops are where the cost appears.

### 1.1 A story from Palakkad

> 💡 **Step by Step**
> 
> - Anil runs a tea stall near the Palakkad fort and prints a daily sales report.
> - His report code added each line to a string with `+=`.
> - On a festival day the report had thousands of lines and took several seconds.
> - Divya switched to a `strings.Builder` and the same report finished almost at once.

### 1.2 Writing in a notebook

> 💡 **Think of It Like This**
> 
> Imagine copying a whole page onto a fresh sheet every time you want to add one more line. After fifty lines your hand aches. A sensible clerk simply keeps writing on the same notebook and tears out the page only at the end.
> 
> **Copying the page each time is the `+=` loop. The notebook is the Builder buffer. Writing the next line is a write method. Tearing out the finished page is the final call to `String` that hands you the text.**

---

## 2. Using a Builder

The zero value of a Builder is ready to use.

```go
var b strings.Builder
b.WriteString("Anil Tea Stall\n")
b.WriteByte('-')
b.WriteRune('✓')
fmt.Fprintf(&b, "Total %d", 65)
out := b.String()
```

| Method | Purpose |
|---|---|
| `WriteString(s)` | Append a string |
| `WriteByte(c)` | Append one byte |
| `WriteRune(r)` | Append one Unicode character |
| `Grow(n)` | Reserve room for n more bytes |
| `Len()` | Bytes written so far |
| `String()` | Return the built text |
| `Reset()` | Empty the Builder for reuse |

A Builder satisfies `io.Writer`. That is why `fmt.Fprintf(&b, ...)` can format values straight into it. Pass a pointer because the methods need to change the Builder.

---

## 3. How It Works Inside

A Builder wraps a byte slice that grows like any other slice.

![A zero Builder grows its buffer with Grow and receives writes and then String returns the final text with no extra copy](../images/go-building-strings-with-strings-builder/flow.png)

*The life of a Builder from zero value to final string*

- Each write appends to the internal byte slice so growth doubles like append.
- Grow reserves space up front when you can guess the final size.
- String returns the bytes as a string without copying them again.
- A Builder remembers its own address and panics if it is copied after the first write.

The last rule keeps the no copy trick safe. Always pass a Builder by pointer and never assign one Builder to another once you have written to it.

---

## 4. Full Demo Program

This program prints a receipt and compares memory use. It runs on any recent Go version.

```go
package main

import (
	"fmt"
	"strings"
	"testing"
)

type item struct {
	name  string
	price int
}

func receipt(items []item) string {
	var b strings.Builder
	b.Grow(128)
	b.WriteString("Anil Tea Stall\n")
	total := 0
	for i, it := range items {
		fmt.Fprintf(&b, "%d. %-12s Rs %3d\n", i+1, it.name, it.price)
		total += it.price
	}
	b.WriteString(strings.Repeat("-", 22))
	b.WriteByte('\n')
	fmt.Fprintf(&b, "Total %16s %d", "Rs", total)
	b.WriteRune('✓')
	return b.String()
}

func main() {
	items := []item{{"Chukku kaapi", 20}, {"Pazhampori", 15}, {"Unniyappam", 30}}
	fmt.Println(receipt(items))

	slow := testing.AllocsPerRun(10, func() {
		s := ""
		for i := 0; i < 500; i++ {
			s += "ab"
		}
	})
	fast := testing.AllocsPerRun(10, func() {
		var b strings.Builder
		for i := 0; i < 500; i++ {
			b.WriteString("ab")
		}
		_ = b.String()
	})
	fmt.Println("builder allocates less:", fast < slow)

	var b strings.Builder
	b.WriteString("Palakkad")
	fmt.Println("len:", b.Len())
	b.Reset()
	fmt.Println("after reset:", b.Len())

	defer func() {
		fmt.Println("recovered:", recover())
	}()
	b.WriteString("x")
	c := b
	c.WriteString("y")
}
```

Save it as receipt.go and run `go run receipt.go` to see this output.

```plaintext
Anil Tea Stall
1. Chukku kaapi Rs  20
2. Pazhampori   Rs  15
3. Unniyappam   Rs  30
----------------------
Total               Rs 65✓
builder allocates less: true
len: 8
after reset: 0
recovered: strings: illegal use of non-zero Builder copied by value
```

1. `receipt` reserves 128 bytes and builds every line in one buffer.
2. Fprintf pads names to twelve characters so the prices line up.
3. WriteByte adds a newline and WriteRune adds the tick mark.
4. AllocsPerRun shows the Builder needs fewer allocations than plus equals.
5. Copying a Builder after writing and then writing to the copy panics with a clear message.

Try these changes yourself.

- Print the two allocation counts to see how big the gap is.
- Remove Grow and check that the output stays the same.
- Pass the Builder by value to a helper and watch the panic.

---

## 5. When to Use What

Not every join needs a Builder. Pick the simplest tool that fits the job.

| Situation | Best tool |
|---|---|
| Two or three pieces once | Plain `+` |
| A slice of strings with a separator | `strings.Join` |
| Many pieces in a loop | `strings.Builder` |
| Formatted values mixed with text | `fmt.Fprintf` into a Builder |

---

## 6. Common Mistakes

Builder bugs are rare but they do happen.

- Copying a Builder by value after writing to it.
- Calling String inside the loop instead of once at the end.
- Using `+=` in a loop that runs thousands of times.
- Forgetting the ampersand when passing the Builder to Fprintf.

> **Golden Rule**
> 
> Build text in a loop with a Builder and call String once. Never copy a Builder after the first write.

---

## 7. Interview Questions

These come up when discussing performance.

| Question | Short answer |
|---|---|
| Why is += slow in a loop? | Each step copies the whole text into a new string |
| Is the zero value of a Builder usable? | Yes. No constructor is needed |
| What does Grow do? | Reserves capacity to avoid later reallocations |
| Why can you Fprintf into a Builder? | It implements io.Writer |
| What happens if you copy a used Builder? | Writing to the copy panics |

---

## 8. Quick Revision

Five points about building text.

- Strings are immutable so += in a loop keeps copying.
- A Builder appends bytes to one buffer.
- Grow reserves room when the size is known.
- String returns the result without an extra copy.
- Pass Builders by pointer and never copy a used one.

The next lesson **Bytes versus Runes** looks at the two ways Go sees the characters inside a string.

