# Zero Values

*Go › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/go/module-2-variables-and-data-types/go-zero-values

In Go a variable is never filled with random leftover memory. When you declare a variable without a value Go gives it the zero value of its type. Numbers start at 0 and booleans at false and strings as empty text and pointers and similar types as nil.

![A var with no value goes through the runtime which clears memory so numbers become 0 and bool false and string empty and pointers slices and maps nil](../images/go-zero-values/overview.png)

*Zero values for each family of types*

This lesson lists the zero value for every kind of type and shows which zero values are ready to use. You will also see the one zero value that panics when you write to it.

---

## 1. Why Zero Values Exist

In C a local variable that you forget to set holds whatever bytes were there before. That bug can hide for months and then crash a server.

### 1.1 A story from Bijapur

> 💡 **Step by Step**
> 
> - Basavaraj runs a guided tour desk at the Gol Gumbaz in Bijapur and tracks visitors in a small Go app.
> - His developer Shilpa came from C and wrote an extra line to set every new counter to zero.
> - During review Basavaraj's nephew pointed out that Go already does this for every variable.
> - Shilpa removed twenty lines and learned which zero values need care before use.

### 1.2 A fresh register

> 💡 **Think of It Like This**
> 
> Think of a new attendance register at a school. Every box is blank and every count column reads zero. No teacher finds old marks from last year in a fresh register.
> 
> **Go hands you a fresh register every time you declare a variable. Blank boxes are empty strings. Count columns are 0. Tick boxes start unticked as `false`. Missing links to other registers are nil.**

---

## 2. Zero Value Table

Every type in Go has exactly one zero value.

| Type | Zero value | Prints as |
|---|---|---|
| int and all sized ints | 0 | 0 |
| float32 and float64 | 0 | 0 |
| bool | false | false |
| string | empty string | nothing or "" with %q |
| pointer and slice and map | nil | <nil> or [] or map[] |
| channel and function and interface | nil | <nil> |
| array | every element zero | `[0 0 0]` for three ints |
| struct | every field zero | {name: tickets:0 ...} |

### 2.1 Structs and arrays

A struct or array is zero when each part inside it is zero. Go applies the rule all the way down.

![Declaring var v visitor sets name to an empty string and tickets and fee to 0 and paid to false](../images/go-zero-values/struct.png)

*Zero values fill every field of a struct*

---

## 3. Zero Values That Are Ready to Use

Go library authors design types so that the zero value already works. This is a core Go idea.

- A nil slice has length 0 and `append` on it works.
- A plain `var sb strings.Builder` can take text at once.
- A `sync.Mutex` starts free so the first Lock call succeeds.
- A `bytes.Buffer` declared with var is an empty buffer.

When you design your own types try to make the zero value meaningful too. Then callers never need a special setup function.

---

## 4. The nil Map Trap

A nil map is safe to read but not to write.

![A nil map returns 0 when read and 0 for len but writing a key causes a panic with assignment to entry in nil map](../images/go-zero-values/nilmap.png)

*What you can and cannot do with a nil map*

```plaintext
panic: assignment to entry in nil map
```

Create the map first with `make` or a literal before writing. The maps module covers this fully.

---

## 5. A Visitor Counter Program

Shilpa's test program prints the zero value of each kind of variable. Any recent Go release can run it.

```go
package main

import (
	"fmt"
	"strings"
)

type visitor struct {
	name    string
	tickets int
	paid    bool
	fee     float64
}

func main() {
	var count int
	var rate float64
	var guide string
	var open bool
	var groups []string
	var lockers map[string]int
	var owner *visitor

	fmt.Println("int:", count, "float64:", rate, "bool:", open)
	fmt.Printf("string: %q\n", guide)
	fmt.Println("slice nil:", groups == nil, "len:", len(groups))
	fmt.Println("map nil:", lockers == nil, "read:", lockers["A1"])
	fmt.Println("pointer nil:", owner == nil)

	var v visitor
	fmt.Printf("struct: %+v\n", v)

	var slots [3]int
	fmt.Println("array:", slots)

	groups = append(groups, "school trip")
	fmt.Println("after append:", groups, len(groups))

	var sb strings.Builder
	sb.WriteString("Gol Gumbaz")
	fmt.Println("builder:", sb.String())
}
```

Save it as visitors.go and run `go run visitors.go` to see this output.

```plaintext
int: 0 float64: 0 bool: false
string: ""
slice nil: true len: 0
map nil: true read: 0
pointer nil: true
struct: {name: tickets:0 paid:false fee:0}
array: [0 0 0]
after append: [school trip] 1
builder: Gol Gumbaz
```

1. The number and bool variables start at 0 and false with no assignment.
2. `%q` shows the empty string as two quotes so you can see it.
3. The nil slice has length 0 and the nil map returns 0 for a missing key.
4. `%+v` prints the struct with field names and every field is zero.
5. `append` grows the nil slice without any setup.
6. The zero `strings.Builder` accepts text straight away.

Try these changes yourself.

- Add `lockers["A1"] = 4` and read the panic message.
- Replace the map declaration with `lockers := map[string]int{}` and try the write again.
- Add a `[2]bool` array and print it.

---

## 6. Common Mistakes

Most zero value bugs come from a few habits.

- Writing to a map that was declared with var and never made.
- Following a nil pointer and getting a crash.
- Treating 0 as missing data when 0 is also a valid value such as a free ticket.
- Writing setup code that only repeats the zero values Go already gives.

> **Golden Rule**
> 
> Rely on zero values for numbers and strings and slices. Always make a map before writing to it and check pointers for nil before using them.

---

## 7. Interview Questions

Zero values are a classic Go interview topic.

| Question | Short answer |
|---|---|
| What is the zero value of a string? | The empty string |
| What is the zero value of a slice? | nil with length 0 |
| Can you append to a nil slice? | Yes. append handles it |
| Can you write to a nil map? | No. It panics |
| Why are zero values useful? | Memory is never random and many types work without setup |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- Every Go variable starts at the zero value of its type.
- Numbers are 0 and bool is false and string is empty.
- Pointers and slices and maps and channels are nil.
- Structs and arrays are zero in every part.
- A nil map can be read but writing to it panics.

The next lesson **Type Conversion** shows how to turn a value of one type into another and why Go never does it silently.

