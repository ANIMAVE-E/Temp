# Type Conversion

*Go › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/go/module-2-variables-and-data-types/go-type-conversion

Go never changes the type of a value behind your back. If you want to add an int to a float64 you must convert one of them first. The syntax is short. You write the target type and put the value in brackets such as `float64(packets)`.

![An int and a float64 cannot be multiplied directly but converting the int with float64 lets them multiply to 19.25](../images/go-type-conversion/overview.png)

*Why Go asks you to convert before mixing types*

This lesson shows conversions between number types and what each one loses on the way. You will also learn the right way to turn numbers into text and text into numbers and why `string(65)` does not give "65".

---

## 1. Why Go Refuses to Guess

Many languages convert types silently. That feels friendly until a decimal part or a sign vanishes without anyone noticing.

### 1.1 A story from Bikaner

> 💡 **Step by Step**
> 
> - Mahendra runs a snack factory in Bikaner that ships packets by weight.
> - His developer Komal tried to multiply the packet count by the weight per packet.
> - Go refused to build with a mismatched types error and she was annoyed for a minute.
> - Writing `float64(packets)` made the intent clear and a reviewer could see exactly where the change of type happened.

### 1.2 Changing currency at the counter

> 💡 **Think of It Like This**
> 
> Think of a money changer at Bikaner railway station. You cannot pay a rupee bill with dollars directly. You hand the dollars to the changer and get rupees back first and the changer may keep a little for the trouble.
> 
> **A conversion is that counter. The type name is the changer. The value goes in and a new value of the target type comes out. Sometimes a little is lost on the way such as the decimal part of a price.**

---

## 2. Converting Between Number Types

The form is always `T(value)` where T is the type you want.

| Conversion | Example | Result |
|---|---|---|
| int to float64 | float64(7) | 7 as a float |
| float64 to int | int(19.25) | 19. The fraction is cut off |
| negative float to int | int(-3.9) | -3. It cuts toward zero |
| int to uint8 | uint8(300) | 44. Only the low 8 bits stay |
| int32 to int64 | int64(x) | Same value with more room |

### 2.1 What conversions lose

Going from a wide type to a narrow one can lose data. Go does not check or warn at run time.

![Converting 19.25 to int drops the fraction to 19 and converting int 300 to uint8 drops the high bits to 44](../images/go-type-conversion/narrow.png)

*Where data is lost during a conversion*

Converting a constant that does not fit is caught at build time. Writing `int(-3.9)` with a literal fails to compile while the same value in a variable converts to -3.

---

## 3. Numbers and Text

Converting between numbers and strings needs the strconv package. A type conversion does something different.

![strconv.Itoa turns int 7 into the text 7 while string of rune 7 gives a control character and strconv.Atoi turns text into an int with an error](../images/go-type-conversion/strings.png)

*Safe and unsafe ways to make text from an int*

- `strconv.Itoa(7)` returns the text "7".
- `strconv.Atoi("48")` returns 48 and an error value that is nil when the text is a valid number.
- `strconv.ParseFloat("120.50", 64)` returns a float64 and an error.
- `string(rune(65))` returns "A" because 65 is the code point for A.

Writing `string(packets)` on an int is almost always a bug. go vet catches it.

```plaintext
main.go:7:28: conversion from int to string yields a string of one rune, not a string of digits
```

A later lesson covers strconv in full detail.

---

## 4. Strings and Byte Slices

A string converts to `[]byte` or `[]rune` and back again.

- `[]byte(s)` copies the bytes into a slice you can change.
- `string(b)` copies a byte slice back into a new read only string.
- `[]rune(s)` decodes the text into one rune per character.
- Each of these conversions copies memory so avoid them inside hot loops.

---

## 5. A Packet Weight Program

Komal's program shows each conversion from this lesson. Any recent Go release can run it.

```go
package main

import (
	"fmt"
	"strconv"
)

func main() {
	packets := 7
	weightKg := 2.75

	total := float64(packets) * weightKg
	fmt.Println("Total weight:", total)

	whole := int(total)
	fmt.Println("Whole kilos:", whole)

	loss := -3.9
	fmt.Println("int(-3.9):", int(loss))

	var big int = 300
	small := uint8(big)
	fmt.Println("uint8(300):", small)

	label := "Packets: " + strconv.Itoa(packets)
	fmt.Println(label)

	code := 65
	fmt.Println("string(rune(65)):", string(rune(code)))

	count, err := strconv.Atoi("48")
	fmt.Println("Atoi:", count+2, err)

	price, err := strconv.ParseFloat("120.50", 64)
	fmt.Println("ParseFloat:", price*2, err)

	raw := []byte("Bikaner")
	raw[0] = 'b'
	fmt.Println(string(raw), len(raw))
}
```

Save it as packets.go and run `go run packets.go` to see this output.

```plaintext
Total weight: 19.25
Whole kilos: 19
int(-3.9): -3
uint8(300): 44
Packets: 7
string(rune(65)): A
Atoi: 50 <nil>
ParseFloat: 241 <nil>
bikaner 7
```

1. `float64(packets)` lets 7 multiply with 2.75 to give 19.25.
2. `int(total)` drops the fraction and keeps 19.
3. The negative value -3.9 becomes -3 because conversion cuts toward zero.
4. 300 does not fit in a uint8 so only 300 minus 256 which is 44 remains.
5. `strconv.Itoa` builds the label and `strconv.Atoi` reads 48 back as a number.
6. The byte slice can be changed so the lower case b appears in the new string.

Try these changes yourself.

- Change weightKg to 2.99 and predict the whole kilos.
- Call `strconv.Atoi("48kg")` and print the error.
- Replace `strconv.Itoa(packets)` with `string(rune(packets))` and see what prints.

---

## 6. Common Mistakes

These conversion bugs appear in real code reviews.

- Using `string(n)` to print a number instead of strconv.Itoa or fmt.
- Expecting `int(2.99)` to round up to 3.
- Narrowing a large int64 into int32 and losing the high bits.
- Ignoring the error from Atoi and using a zero that came from bad input.

> **Golden Rule**
> 
> Convert numbers with T(value) and convert between numbers and text with strconv. Always check the error from a parse.

---

## 7. Interview Questions

Conversion questions test attention to detail.

| Question | Short answer |
|---|---|
| Does Go convert int to float64 automatically? | No. You must write float64(x) |
| What does int(3.99) return? | 3 because the fraction is cut off |
| What does string(65) return? | "A" and not "65" |
| How do you turn an int into its digits? | strconv.Itoa or fmt.Sprint |
| What happens with uint8(300)? | It keeps the low 8 bits and gives 44 |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- Go has no implicit conversions between types.
- T(value) converts and may drop fractions or high bits.
- Float to int conversion cuts toward zero.
- Use strconv to turn numbers into text and back.
- string and []byte and []rune conversions copy memory.

This completes Module 2. The next lesson **Arithmetic Operators** starts Module 3 and covers adding and dividing and the remainder operator in Go.

