# Basic Types in Go

*Go › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/go/module-2-variables-and-data-types/go-basic-types-in-go

Every value in Go has a type that decides how much memory it uses and which operations are allowed. Go keeps its set of basic types small. There are integers and floating point numbers and booleans and strings and a few named helpers for bytes and characters.

![Basic types split into whole number types and float types and bool and string with byte and rune](../images/go-basic-types-in-go/overview.png)

*The four families of basic types*

This lesson walks through each family and its sizes and limits. You will see how a small integer silently wraps around and why 0.1 plus 0.2 is not exactly 0.3. You will also learn which type to pick when in doubt.

---

## 1. Why Types Matter

A computer stores numbers in a fixed number of bits. If you pick a type that is too small the value breaks in ways that are hard to spot.

### 1.1 A story from Bharuch

> 💡 **Step by Step**
> 
> - Dhaval runs a small dye unit in the Bharuch industrial area with sensors on each tank.
> - His developer Hetal stored the tank level count in a uint8 to save memory.
> - When a counter passed 255 it quietly dropped to a tiny number and an alarm never fired.
> - Hetal switched the field to int and the readings stayed correct during the next busy week.

### 1.2 Containers of fixed size

> 💡 **Think of It Like This**
> 
> Think of the milk cans at a dairy collection centre. A five litre can holds five litres. Pour in seven and the extra spills on the floor and the can still shows five.
> 
> **Each numeric type is a can of fixed size. int8 is a small can and int64 is a large drum. Go does not warn you when a can overflows. You must pick a can big enough for the job.**

---

## 2. Integer Types

Integers hold whole numbers. Signed types allow negatives and unsigned types start at zero.

| Type | Size | Range |
|---|---|---|
| int8 | 1 byte | -128 to 127 |
| int16 | 2 bytes | -32768 to 32767 |
| int32 | 4 bytes | about plus or minus 2.1 billion |
| int64 | 8 bytes | about plus or minus 9.2 quintillion |
| uint8 | 1 byte | 0 to 255 |
| int and uint | 8 bytes on 64 bit systems | Same as int64 or uint64 there |

### 2.1 int is the default

When you write `n := 12` the type is `int`. On today's 64 bit machines int is 8 bytes wide. Use int for counts and indexes unless a file format or protocol demands an exact size.

### 2.2 Overflow wraps around

Arithmetic on integers never raises an error when it goes past the limit. The result wraps around and keeps only the bits that fit.

![A uint8 holding 250 plus 10 gives 260 which does not fit in 8 bits so only the low bits remain and level becomes 4](../images/go-basic-types-in-go/wrap.png)

*How a uint8 wraps around without warning*

---

## 3. Floating Point Types

Floats hold numbers with a fractional part.

- `float64` has about 15 digits of precision and is the default for any literal with a decimal point.
- `float32` has about 7 digits and saves memory in large arrays such as graphics data.
- Floats store binary fractions so many decimal values are only close. 0.1 plus 0.2 prints 0.30000000000000004.
- Never store money in floats. Store paise in an int instead.

Go also has complex64 and complex128 for complex numbers. They are rarely used outside scientific code.

---

## 4. bool and string

These two types cover yes or no answers and text.

- A `bool` holds only `true` or `false`. Go never treats 0 or 1 as a bool.
- A `string` holds a read only sequence of bytes that is usually UTF-8 text.
- `byte` is another name for uint8 and is used for raw data.
- `rune` is another name for int32 and holds one Unicode character. The next lesson covers strings and runes in depth.

---

## 5. A Tank Sensor Program

Hetal's test program prints sizes and limits and shows each surprise from this lesson. Any recent Go release can run it.

```go
package main

import (
	"fmt"
	"math"
	"unsafe"
)

func main() {
	var tanks int = 12
	var temperature float64 = 78.6
	var valveOpen bool = true
	var plant string = "Bharuch dye unit"
	var level uint8 = 250
	var reading int16 = -32000

	fmt.Println(plant, tanks, temperature, valveOpen)
	fmt.Println("Sizes in bytes:", unsafe.Sizeof(tanks), unsafe.Sizeof(temperature), unsafe.Sizeof(level), unsafe.Sizeof(reading))
	fmt.Println("Largest int8:", math.MaxInt8, "Largest uint8:", math.MaxUint8)
	fmt.Println("Largest int64:", math.MaxInt64)

	level = level + 10
	fmt.Println("uint8 250 + 10 wraps to:", level)

	reading = reading - 1000
	fmt.Println("int16 -32000 - 1000 wraps to:", reading)

	a, b := 0.1, 0.2
	fmt.Println("0.1 + 0.2 =", a+b)

	var c float32 = 16777216
	fmt.Println("float32 16777216 + 1 =", c+1)

	var d byte = 'A'
	var e rune = 'ભ'
	fmt.Println("byte and rune:", d, e)
}
```

Save it as plant.go and run `go run plant.go` on a 64 bit machine to see this output.

```plaintext
Bharuch dye unit 12 78.6 true
Sizes in bytes: 8 8 1 2
Largest int8: 127 Largest uint8: 255
Largest int64: 9223372036854775807
uint8 250 + 10 wraps to: 4
int16 -32000 - 1000 wraps to: 32536
0.1 + 0.2 = 0.30000000000000004
float32 16777216 + 1 = 1.6777216e+07
byte and rune: 65 2733
```

1. `unsafe.Sizeof` reports 8 bytes for int and float64 and 1 for uint8 and 2 for int16.
2. The math package has constants such as `math.MaxInt8` for every limit.
3. 250 plus 10 in a uint8 keeps only the low bits and gives 4.
4. Going below the int16 minimum wraps to a large positive 32536.
5. float32 cannot store 16777217 exactly so adding 1 changes nothing.
6. The letter A is byte 65 and the Gujarati letter is rune 2733.

Try these changes yourself.

- Change level to an int and add 10 again.
- Print `math.MaxInt32` and `math.MinInt64`.
- Replace the float32 with a float64 and add 1 again.

---

## 6. Picking the Right Type

Most of the time the choice is simple.

![Whole numbers use int unless a size is required and fractions use float64 but money uses int paise and never a float](../images/go-basic-types-in-go/choose.png)

*A quick guide to choosing a numeric type*

---

## 7. Common Mistakes

These cause real bugs in production systems.

- Choosing a small integer type to save memory and then overflowing it.
- Comparing floats with == after arithmetic.
- Storing prices in float64 and getting rounding errors in totals.
- Assuming int is always 4 bytes as in older C code.

> **Golden Rule**
> 
> Use int for whole numbers and float64 for measurements. Pick a sized type only when an outside format needs it.

---

## 8. Interview Questions

Type questions test how carefully you think about data.

| Question | Short answer |
|---|---|
| How big is int in Go? | It depends on the platform and is 8 bytes on 64 bit systems |
| What happens when a uint8 goes past 255? | It wraps around with no error |
| What is byte? | Another name for uint8 |
| What is rune? | Another name for int32 that holds one Unicode code point |
| Why not use float for money? | Binary floats cannot store most decimal values exactly |

---

## 9. Quick Revision

Keep these points in mind before moving on.

- Integer types come in signed and unsigned sizes from 8 to 64 bits.
- int is the default and is 64 bits on modern machines.
- Integer overflow wraps around silently.
- float64 is the default float and many decimals are only approximate.
- bool is only true or false and string holds bytes of text.

The next lesson **Strings and Runes** looks inside Go strings and shows how bytes and runes and UTF-8 fit together.

