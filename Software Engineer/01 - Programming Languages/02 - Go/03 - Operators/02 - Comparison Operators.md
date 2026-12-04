# Comparison Operators

*Go › Operators*

Source: https://algorithmxlr8.io/languages/go/module-3-operators/go-comparison-operators

Comparison operators ask a question about two values and always answer with a bool. Is this equal to that? Is this smaller? The answer drives every if statement and loop condition you will ever write.

![booked 18 and limit 20 go into booked less than limit which gives the bool true stored in seatsLeft](../images/go-comparison-operators/overview.png)

*A comparison turns two values into one bool*

This lesson covers the six comparison operators and the types they work on. You will learn how strings are ordered and which types Go refuses to compare. You will also see why comparing floats with == is a trap.

---

## 1. Why Comparisons Matter

A booking system lives or dies on one comparison. Let one extra person in and the whole schedule breaks.

### 1.1 A story from Chandrapur

> 💡 **Step by Step**
> 
> - Prakash runs jungle safari bookings for a gate near Chandrapur that allows 20 visitors per drive.
> - His first booking script checked `booked <= limit` before adding a visitor.
> - With 20 already booked the check passed and the 21st visitor got a seat that did not exist.
> - His developer Vaishali changed it to `booked < limit` and the overbooking stopped.

### 1.2 A weighing scale

> 💡 **Think of It Like This**
> 
> Think of the old balance scale at a grocery counter. You put a weight on one side and the rice on the other. The scale does not tell you how much rice there is. It only tells you which side is heavier or if they balance.
> 
> **A comparison operator is that balance scale. It takes two values and gives one answer. It answers with a plain yes or no each time.**

---

## 2. The Six Operators

Every comparison returns a value of type bool.

| Operator | Meaning | 18 vs 20 |
|---|---|---|
| == | Equal | false |
| != | Not equal | true |
| < | Less than | true |
| <= | Less than or equal | true |
| > | Greater than | false |
| >= | Greater than or equal | false |

### 2.1 Types must match

Both sides need the same type. Comparing an int with a float64 fails to build.

```plaintext
./main.go:8:23: invalid operation: booked < limit (mismatched types int and float64)
```

### 2.2 Results are real bools

You can store a comparison in a variable such as `seatsLeft := booked < limit` and use it later. This often makes long conditions easier to read.

---

## 3. Which Types Can Be Compared

Ordering with `<` and `>` works on numbers and strings only. Equality has a wider set of rules.

![Numbers strings bools pointers channels and arrays or structs of comparable parts can use equals while slices maps and functions can only be compared with nil](../images/go-comparison-operators/comparable.png)

*Types that support equality and types that do not*

- Two arrays are equal when every element is equal.
- Two structs are equal when every field is equal.
- Slices and maps and functions can only be compared with nil.
- Comparing two slices directly gives a build error.

```plaintext
./main.go:8:14: invalid operation: x == y (slice can only be compared to nil)
```

---

## 4. How Strings Are Ordered

Strings compare byte by byte from the left. The first byte that differs decides the answer.

![Comparing Zebra with apple looks at the first bytes Z is 90 and a is 97 so Zebra is less and the answer is true](../images/go-comparison-operators/strings.png)

*Why Zebra sorts before apple*

All capital letters come before all small letters in byte order. Convert both sides with strings.ToLower when you need a case free comparison.

---

## 5. Floats Need Care

Floats store most decimals only approximately. Two calculations that should match often differ in the last bit.

- When 0.1 and 0.2 are float64 variables their sum is not equal to 0.3.
- Compare floats by checking that the difference is tiny such as `math.Abs(a-b) < 1e-9`.
- The special value NaN is not equal to anything and not even to itself.

---

## 6. A Safari Booking Program

Vaishali's test program tries each kind of comparison. Any recent Go release can run it.

```go
package main

import (
	"fmt"
	"math"
)

type gate struct {
	name  string
	limit int
}

func main() {
	booked := 18
	limit := 20

	fmt.Println("booked == limit:", booked == limit)
	fmt.Println("booked != limit:", booked != limit)
	fmt.Println("booked < limit:", booked < limit)
	fmt.Println("booked >= limit:", booked >= limit)

	seatsLeft := booked < limit
	fmt.Println("Seats left:", seatsLeft)

	fmt.Println("Moharli < Kolara:", "Moharli" < "Kolara")
	fmt.Println("Zebra < apple:", "Zebra" < "apple")

	a := gate{"Moharli", 20}
	b := gate{"Moharli", 20}
	fmt.Println("Structs equal:", a == b)

	morning := [3]int{6, 6, 8}
	evening := [3]int{6, 6, 8}
	fmt.Println("Arrays equal:", morning == evening)

	var waitlist []string
	fmt.Println("Slice is nil:", waitlist == nil)

	entry, tax := 0.1, 0.2
	fee := entry + tax
	fmt.Println("0.1+0.2 == 0.3:", fee == 0.3)
	fmt.Println("Close enough:", math.Abs(fee-0.3) < 1e-9)

	nan := math.NaN()
	fmt.Println("NaN == NaN:", nan == nan)
}
```

Save it as safari.go and run `go run safari.go` to see this output.

```plaintext
booked == limit: false
booked != limit: true
booked < limit: true
booked >= limit: false
Seats left: true
Moharli < Kolara: false
Zebra < apple: true
Structs equal: true
Arrays equal: true
Slice is nil: true
0.1+0.2 == 0.3: false
Close enough: true
NaN == NaN: false
```

1. 18 and 20 give the four answers you would expect from the table.
2. The bool `seatsLeft` holds the result of a comparison.
3. Moharli is not less than Kolara because M comes after K.
4. Zebra is less than apple because capital Z has a smaller byte value.
5. Two structs and two arrays with the same contents are equal.
6. The float sum fails the == test but passes the closeness test and NaN is never equal to itself.

Try these changes yourself.

- Set booked to 20 and check every line again.
- Compare `"moharli" == "Moharli"` and then compare them after strings.ToLower.
- Add a slice field to the gate struct and read the build error for `a == b`.

---

## 7. Common Mistakes

Off by one errors and float checks cause the most bugs.

- Using `<=` where `<` is needed at a limit.
- Comparing floats with == after arithmetic.
- Expecting string order to ignore capital letters.
- Trying to compare two slices or two maps with ==.

> **Golden Rule**
> 
> Before writing a limit check say it out loud with a real number. Twenty booked and a limit of twenty must mean no seats left.

---

## 8. Interview Questions

These are common in Go screening rounds.

| Question | Short answer |
|---|---|
| What type does a comparison return? | bool |
| Can you compare two slices with ==? | No. Slices can only be compared with nil |
| When are two structs equal? | When all their fields are comparable and equal |
| Is "Zebra" < "apple" true? | Yes. Capital letters have smaller byte values |
| Is NaN equal to NaN? | No. NaN is never equal to anything |

---

## 9. Quick Revision

Keep these points in mind before moving on.

- Six operators compare values and each gives a bool.
- Both sides must have the same type.
- Arrays and structs compare field by field and slices and maps only with nil.
- Strings compare byte by byte so capitals sort first.
- Compare floats with a small tolerance and remember NaN.

The next lesson **Logical Operators** joins several comparisons using `&&` and `||` and `!`.

