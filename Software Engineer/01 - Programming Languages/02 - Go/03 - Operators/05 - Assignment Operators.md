# Assignment Operators

*Go › Operators*

Source: https://algorithmxlr8.io/languages/go/module-3-operators/go-assignment-operators

Assignment operators store a value in a variable that already exists. Plain `=` replaces the value. Compound forms such as `+=` read the old value and do some maths and write the result back in one short statement.

![bales 120 is read and has 30 added then the result 150 is written back and bales plus equals 30 is the short form of that](../images/go-assignment-operators/overview.png)

*What a compound assignment does*

This lesson lists every assignment operator in Go and shows how tuple assignment works. You will also learn why Go treats assignment as a statement and what that forbids.

---

## 1. Why Short Forms Exist

Updating a running total is one of the most common lines in any program. Writing the variable name twice is noisy and easy to mistype.

### 1.1 A story from Davangere

> 💡 **Step by Step**
> 
> - Mallikarjun runs a cotton mill in Davangere and keeps a running count of bales through the day.
> - His tally program had lines like `totalBalesToday = totalBalesToday + incoming`.
> - One day a tired edit read `totalBalesToday = totalBaleToday + incoming` with a near twin variable and the count reset.
> - His developer Roopa replaced such lines with `+=` and the name now appears only once in each line.

### 1.2 Adding to a pile

> 💡 **Think of It Like This**
> 
> Think of a warehouse worker who adds bales to a stack. Nobody pulls the stack down and builds it again with the new bales. The worker simply adds to the pile that is already there.
> 
> **Plain = is pulling down the stack and putting a new one in its place. += is adding to the existing pile. The pile is the variable and the bales are the value on the right.**

---

## 2. Every Assignment Operator

Every arithmetic and bitwise operator has a compound assignment form.

| Operator | Same as | Example with x = 12 |
|---|---|---|
| = | replace | `x = 5` gives 5 |
| += | `x = x + y` | `x += 3` gives 15 |
| -= | `x = x - y` | `x -= 3` gives 9 |
| *= | `x = x * y` | `x *= 2` gives 24 |
| /= | `x = x / y` | `x /= 5` gives 2 |
| %= | `x = x % y` | `x %= 5` gives 2 |
| &= and \|= and ^= and &^= | bitwise forms | `x \|= 1` gives 13 |
| <<= and >>= | shift forms | `x <<= 1` gives 24 |

### 2.1 Types still have to match

The right side must suit the type of the variable. `bales += 2.5` fails when bales is an `int`. String variables support `+=` for joining text.

---

## 3. Tuple Assignment

Go can assign several variables in one statement. It works in two phases.

![In day comma night equals night comma day plus night Go first reads 60 and 140 then assigns day 60 and night 140](../images/go-assignment-operators/tuple.png)

*The two phases of tuple assignment*

1. Go evaluates every expression on the right using the old values.
2. Then it stores the results into the variables on the left in order.

This is why `a, b = b, a` swaps two values safely. It is also how a Fibonacci step fits in one line.

---

## 4. Assignment Is a Statement

In C an assignment also returns a value so you can chain it. Go refuses to compile such code.

![a equals b equals 5 is a chained assignment that C allows but Go rejects with a syntax error](../images/go-assignment-operators/statement.png)

*Why chained assignment fails in Go*

```plaintext
./main.go:5:8: syntax error: unexpected = at end of statement
```

- You cannot write `a = b = 5`.
- You cannot assign inside a condition such as `if x = 5`.
- `x++` and `x--` are statements too.
- An if statement may run an assignment before its condition with a semicolon. The next module covers that form.

---

## 5. A Cotton Mill Tally

Roopa's program applies each operator in turn. Any recent Go release can run it.

```go
package main

import "fmt"

func main() {
	bales := 120
	fmt.Println("Start:", bales)

	bales += 30
	fmt.Println("After += 30:", bales)

	bales -= 25
	fmt.Println("After -= 25:", bales)

	bales *= 2
	fmt.Println("After *= 2:", bales)

	bales /= 3
	fmt.Println("After /= 3:", bales)

	bales %= 7
	fmt.Println("After %= 7:", bales)

	flags := 0b0001
	flags |= 0b0100
	flags <<= 1
	fmt.Printf("Flags: %04b\n", flags)

	report := "Davangere"
	report += " cotton mill"
	fmt.Println(report)

	day, night := 80, 60
	day, night = night, day+night
	fmt.Println("day:", day, "night:", night)

	count := 9
	count++
	count--
	count--
	fmt.Println("count:", count)
}
```

Save it as mill.go and run `go run mill.go` to see this output.

```plaintext
Start: 120
After += 30: 150
After -= 25: 125
After *= 2: 250
After /= 3: 83
After %= 7: 6
Flags: 1010
Davangere cotton mill
day: 60 night: 140
count: 8
```

1. 120 grows to 150 and drops to 125 and doubles to 250.
2. `/= 3` gives 83 because integer division cuts the fraction.
3. `%= 7` keeps the remainder 6.
4. `|=` turns on bit 2 and `<<=` moves both bits left to 1010.
5. `+=` on a string joins the words.
6. The tuple line reads 60 and 140 first so night becomes the old sum.
7. One increment and two decrements take count from 9 to 8.

Try these changes yourself.

- Write the tuple line as two separate lines and see night come out wrong.
- Use `bales /= 0` with a variable that holds 0 and read the panic.
- Add `report += 2024` and read the type error.

---

## 6. Common Mistakes

These slip into code that updates counters.

- Splitting a swap into two lines and losing one value.
- Using `:=` inside a block when you meant to update an outer variable with =.
- Expecting `/=` on an int to keep decimals.
- Trying to chain assignments as in C or Java.

> **Golden Rule**
> 
> Use compound operators for every in place update and use one tuple assignment whenever new values depend on old ones.

---

## 7. Interview Questions

These quick checks are common in Go rounds.

| Question | Short answer |
|---|---|
| Is a = b = 5 valid Go? | No. Assignment is a statement and cannot be chained |
| How does `a, b = b, a` work? | All right side values are read before any are stored |
| What does x &^= y do? | Clears in x the bits that are set in y |
| Can you use += on strings? | Yes. It joins the right side to the end |
| What is the difference between = and :=? | = updates an existing variable and := declares a new one |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- = replaces a value and compound forms update it in place.
- Every arithmetic and bitwise operator has a compound form.
- Tuple assignment reads all right side values first.
- Assignment is a statement so it cannot be chained or nested.
- += also joins strings.

The next lesson **Operator Precedence** shows the order in which Go applies every operator you have learned.

