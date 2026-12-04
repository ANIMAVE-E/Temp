# Arithmetic Operators

*Go › Operators*

Source: https://algorithmxlr8.io/languages/go/module-3-operators/go-arithmetic-operators

Arithmetic operators do the maths in a program. Go has the five you expect: addition and subtraction and multiplication and division and remainder. The rules are simple but integer division and the remainder of negative numbers surprise many people in interviews.

![47 tonnes split into trucks of 10 gives 4 full trucks with slash and 7 tonnes left with percent and 4.7 with float division](../images/go-arithmetic-operators/overview.png)

*One load of steel through three operators*

This lesson covers each operator and how the types of the values change the answer. You will see what happens when you divide by zero and how to round a division up without any floats.

---

## 1. A Real Problem with Division

Splitting work into fixed size batches is one of the most common jobs in backend code.

### 1.1 A story from Bokaro

> 💡 **Step by Step**
> 
> - Sunil manages dispatch at a steel yard in Bokaro where each truck carries 10 tonnes.
> - The yard had 47 tonnes ready and the planning tool said 4 trucks.
> - The fourth truck left and 7 tonnes sat in the yard overnight.
> - His developer Anjali fixed the formula to round up and the tool now asks for 5 trucks.

### 1.2 Sharing sweets

> 💡 **Think of It Like This**
> 
> Think of 47 laddoos packed in boxes of 10. You fill 4 boxes and 7 laddoos stay on the tray. Asking how many boxes are full and how many laddoos remain are two separate questions.
> 
> **Integer division answers how many boxes are full. The remainder operator answers how many are left on the tray. To ship every laddoo you need one more box whenever the remainder is not zero.**

---

## 2. The Five Operators

All five work on integers and floats. Only `%` is limited to integers.

| Operator | Meaning | Example | Result |
|---|---|---|---|
| + | Add | 47 + 10 | 57 |
| `-` | Subtract | `47 - 10` | 37 |
| * | Multiply | 47 * 10 | 470 |
| / | Divide | 47 / 10 | 4 |
| % | Remainder | 47 % 10 | 7 |

The `+` operator also joins strings. Both sides must be strings because Go never converts a number to text on its own.

### 2.1 Both sides must match

Go applies an operator only when both values have the same type. An int and a float64 must be converted first as the last lesson showed.

---

## 3. Division Depends on Type

The same `/` symbol behaves differently for whole numbers and for floats.

![Division of two ints cuts the fraction and two floats give an exact decimal while an int divide by zero panics and a float divide by zero gives infinity](../images/go-arithmetic-operators/divide.png)

*How the types decide what division does*

- Integer division throws away the fraction and moves toward zero. So -47 / 10 is -4 and not -5.
- The remainder takes the sign of the left value. So -47 % 10 is -7 and 47 % -10 is 7.
- Dividing an int variable by zero panics at run time.
- Dividing a constant by a literal zero fails at build time with division by zero.
- Dividing a float by zero gives +Inf or -Inf and the program carries on.

---

## 4. Rounding Division Up

To find how many batches are needed add one less than the batch size before dividing.

![Adding 9 before dividing 47 by 10 gives 5 trucks while plain division gives 4 trucks and strands 7 tonnes](../images/go-arithmetic-operators/ceil.png)

*Round up division versus plain division*

```go
trucksNeeded := (tonnes + truckLoad - 1) / truckLoad
```

This trick works for positive numbers and avoids converting to float and back.

---

## 5. Increment and Decrement

Go has `++` and `--` but they are statements and not expressions.

- `shift++` adds one to shift.
- There is no `++shift` form.
- You cannot use them inside another expression. `x := shift++` fails to compile.

```plaintext
u.go:5:12: syntax error: unexpected ++ at end of statement
```

---

## 6. A Steel Yard Program

Anjali's dispatch program uses every operator from this lesson. Any recent Go release can run it.

```go
package main

import "fmt"

func main() {
	tonnes := 47
	truckLoad := 10

	fmt.Println("Add:", tonnes+truckLoad)
	fmt.Println("Subtract:", tonnes-truckLoad)
	fmt.Println("Multiply:", tonnes*truckLoad)
	fmt.Println("Full trucks:", tonnes/truckLoad)
	fmt.Println("Left over:", tonnes%truckLoad)

	fmt.Println("-47 / 10 =", -tonnes/truckLoad, "and -47 % 10 =", -tonnes%truckLoad)
	fmt.Println("47 % -10 =", tonnes%-truckLoad)

	exact := float64(tonnes) / float64(truckLoad)
	fmt.Println("Exact trucks:", exact)

	trucksNeeded := (tonnes + truckLoad - 1) / truckLoad
	fmt.Println("Trucks needed:", trucksNeeded)

	shift := 3
	shift++
	fmt.Println("Shift after ++:", shift)

	var zero float64
	fmt.Println("Float divide by zero:", 1/zero, -1/zero)

	unit := "Bokaro " + "Steel Yard"
	fmt.Println(unit)
}
```

Save it as steel.go and run `go run steel.go` to see this output.

```plaintext
Add: 57
Subtract: 37
Multiply: 470
Full trucks: 4
Left over: 7
-47 / 10 = -4 and -47 % 10 = -7
47 % -10 = 7
Exact trucks: 4.7
Trucks needed: 5
Shift after ++: 4
Float divide by zero: +Inf -Inf
Bokaro Steel Yard
```

1. 47 divided by 10 gives 4 full trucks and 47 % 10 leaves 7 tonnes.
2. With a negative left value the quotient moves toward zero and the remainder keeps the minus sign.
3. Converting both values to float64 gives the exact 4.7.
4. The round up formula gives 5 trucks.
5. `shift++` turns 3 into 4.
6. Dividing a float by a zero float gives +Inf and -Inf with no panic.

Try these changes yourself.

- Set tonnes to 50 and check that the round up formula still gives 5.
- Divide tonnes by an int variable that holds 0 and read the panic.
- Print `7 % 3` and `-7 % 3` and explain both answers.

---

## 7. Common Mistakes

These errors show up in billing and batching code.

- Expecting `47 / 10` to give 4.7 when both values are ints.
- Checking for odd numbers with `n % 2 == 1`. It fails for negative odd numbers. Use `n % 2 != 0`.
- Forgetting to guard against a zero divisor that comes from user input.
- Trying `%` on floats. Use math.Mod for that.

> **Golden Rule**
> 
> Whenever you divide integers ask two questions. Do I need the fraction and can the divisor be zero?

---

## 8. Interview Questions

Arithmetic puzzles are popular in written rounds.

| Question | Short answer |
|---|---|
| What is 7 / 2 in Go with ints? | 3 |
| What is -7 % 3 in Go? | -1 because the sign follows the left value |
| What happens on integer divide by zero? | A run time panic or a build error for constants |
| Is i++ an expression in Go? | No. It is a statement only |
| How do you round up a / b for positive ints? | Use `(a + b - 1) / b` |

---

## 9. Quick Revision

Keep these points in mind before moving on.

- Go has five arithmetic operators and `+` also joins strings.
- Integer division cuts toward zero and % keeps the sign of the left value.
- Integer divide by zero panics while float divide by zero gives infinity.
- ++ and -- are statements and only come after the variable.
- Adding b minus one before dividing rounds a positive division up.

The next lesson **Comparison Operators** covers equality and ordering and what types Go lets you compare.

