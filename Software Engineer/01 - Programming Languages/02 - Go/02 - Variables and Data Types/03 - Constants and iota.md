# Constants and iota

*Go › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/go/module-2-variables-and-data-types/go-constants-and-iota

A constant is a name for a value that never changes while the program runs. Go works out every constant at build time and bakes it into the binary. The special word `iota` counts lines inside a constant block so you can number related values without typing each number.

![Constants and iota are fixed at build time and baked into the binary so at run time they can be read but never assigned](../images/go-constants-and-iota/overview.png)

*What happens to constants at build time and run time*

This lesson explains how to declare constants and why untyped constants are so flexible. You will see how iota numbers a list of grades and builds size limits with a single expression.

---

## 1. The Problem Constants Solve

Some values are fixed by a rule or by the business. Writing them as plain numbers all over the code invites mistakes.

### 1.1 A story from Bhagalpur

> 💡 **Step by Step**
> 
> - Rakesh sells silk sarees from a family shop in Bhagalpur and charges five percent GST on each sale.
> - His billing script had the number 5 typed in seven places.
> - One afternoon a helper changed one of them by mistake and three bills went out wrong.
> - His daughter Priyanka moved the rate into a constant named gstPercent and the compiler now refuses any attempt to change it.

### 1.2 A rule printed on the wall

> 💡 **Think of It Like This**
> 
> Think of the price list painted on the wall of a railway canteen. Staff read it all day but nobody can change it with a pen. A new price means repainting the wall.
> 
> **A constant is that painted wall. Code reads it as often as it likes. Changing it means editing the source and building again.**

---

## 2. Declaring Constants

Constants use the `const` keyword and look a lot like var declarations.

```go
const shop = "Bhagalpur Silk House"
const gstPercent = 5
const maxDiscount float64 = 0.15
```

- A constant must get its value when it is declared.
- The value must be known at build time. Numbers and strings and booleans work.
- A function call such as `time.Now()` cannot be a constant because its result is only known at run time.
- Constants may be declared at package level or inside a function. Unused constants are allowed.

Trying to change a constant or build one from a run time value fails.

```plaintext
u.go:6:2: cannot assign to gstPercent (neither addressable nor a map index expression)
u.go:5:13: time.Now() (value of struct type time.Time) is not constant
```

---

## 3. Typed and Untyped Constants

A constant with no type written is untyped. It behaves like a pure number until it is used and then takes whatever numeric type the context needs.

![An untyped constant 5.5 fits into float64 or float32 while a typed float64 constant stored in a float32 causes a compile error](../images/go-constants-and-iota/untyped.png)

*Why untyped constants are flexible*

| Declaration | Kind | Can go into a float32? |
|---|---|---|
| const m = 5.5 | Untyped | Yes |
| const m float64 = 5.5 | Typed float64 | No. Needs a conversion |
| const n = 7 | Untyped | Yes and also into int8 or uint |

Untyped constants also keep full precision during arithmetic at build time. That is why huge expressions such as 1 shifted left by 30 work without overflow.

---

## 4. Counting with iota

Inside a `const` block `iota` starts at 0 and goes up by one on each line.

![In a const block iota starts at 0 and each new line repeats the expression with iota one higher so Plain Printed Embroidered and Bridal get 0 1 2 and 3](../images/go-constants-and-iota/iota.png)

*How iota numbers each line of a const block*

### 4.1 The repeat rule

When a line in a const block has only a name Go repeats the expression from the line above. So `Printed` silently becomes `Printed = iota` with the next value.

### 4.2 Skipping and expressions

- Use `_ = iota` on the first line to throw away 0 when zero should mean no value yet.
- Write an expression such as `1 << (10 * iota)` and every line repeats it with a new iota.
- A new const block resets iota to 0.

---

## 5. A Silk Shop Program

Priyanka's billing program uses plain constants and two iota blocks. Any recent Go release can run it.

```go
package main

import "fmt"

const shop = "Bhagalpur Silk House"
const gstPercent = 5

const (
	Plain = iota
	Printed
	Embroidered
	Bridal
)

const (
	_  = iota
	KB = 1 << (10 * iota)
	MB
	GB
)

const metresPerSaree = 5.5

func main() {
	fmt.Println(shop)
	fmt.Println("Grades:", Plain, Printed, Embroidered, Bridal)

	price := 3200
	tax := price * gstPercent / 100
	fmt.Println("Price:", price, "Tax:", tax, "Total:", price+tax)

	sarees := 4
	fmt.Println("Cloth needed:", metresPerSaree*float64(sarees), "metres")

	var length float32 = metresPerSaree
	fmt.Println("As float32:", length)

	fmt.Println("Photo limits:", KB, MB, GB)
}
```

Save it as silk.go and run `go run silk.go` to see this output.

```plaintext
Bhagalpur Silk House
Grades: 0 1 2 3
Price: 3200 Tax: 160 Total: 3360
Cloth needed: 22 metres
As float32: 5.5
Photo limits: 1024 1048576 1073741824
```

1. The grades get 0 to 3 from iota without any typed numbers.
2. Tax is 3200 times 5 divided by 100 which is 160.
3. The untyped 5.5 multiplies with a float64 to give 22 metres.
4. The same untyped 5.5 also fits into a float32 variable with no conversion.
5. The second block skips 0 and then gives 1 shifted by 10 and 20 and 30 places which are 1024 and 1048576 and 1073741824.

Try these changes yourself.

- Add a grade named Handloom between Printed and Embroidered and see the later numbers shift.
- Change `const metresPerSaree = 5.5` to `const metresPerSaree float64 = 5.5` and read the error.
- Add TB after GB in the size block and print it.

---

## 6. Common Mistakes

These show up in reviews of real Go code.

- Saving iota numbers in a database and then adding a new name in the middle. Every later value changes.
- Trying to make a constant from a function result or a slice.
- Writing typed constants everywhere and then needing conversions that untyped constants would avoid.
- Forgetting that iota resets in every new const block.

> **Golden Rule**
> 
> Add new iota names only at the end of a block when the numbers are stored or sent anywhere outside the program.

---

## 7. Interview Questions

Constants and iota come up often in Go rounds.

| Question | Short answer |
|---|---|
| When is a Go constant evaluated? | At build time and its value is baked into the binary |
| What is an untyped constant? | A constant with no declared type that adapts to the type of its use |
| What is iota? | A counter that starts at 0 in each const block and rises by one per line |
| Can time.Now() be a constant? | No. Its value is only known at run time |
| How do you skip zero with iota? | Put _ = iota on the first line of the block |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- const declares a value that can never be assigned again.
- Constant values must be known at build time.
- Untyped constants adapt to the numeric type they meet.
- iota starts at 0 in each const block and rises by one per line.
- A line with only a name repeats the expression above it.

The next lesson **Basic Types in Go** walks through the integer and float and bool and string types that variables and constants use.

