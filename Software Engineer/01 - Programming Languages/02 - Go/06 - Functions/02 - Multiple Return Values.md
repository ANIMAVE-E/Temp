# Multiple Return Values

*Go › Functions*

Source: https://algorithmxlr8.io/languages/go/module-6-functions/go-multiple-return-values

A Go function can return more than one value. You list the result types in brackets and return values in the same order. This is how Go functions return a result together with an error and it removes the need for output parameters or special codes like -1.

![1730 metres at 120 per roll go into func rolls which returns 14 full rolls as the first value and 50 metres left as the second](../images/go-multiple-return-values/overview.png)

*One function handing back two values*

This lesson shows how to declare and receive several results. You will learn the result plus error style used across the Go standard library and the rules for ignoring or forwarding results.

---

## 1. Why Return More Than One Value

Many questions have a two part answer. Division gives a quotient and a remainder. Parsing gives a number or a reason it failed.

### 1.1 A story from Ichalkaranji

> 💡 **Step by Step**
> 
> - Sachin runs a powerloom unit in Ichalkaranji that cuts woven cloth into rolls of 120 metres.
> - His first helper function returned only the number of rolls and a second function worked out the leftover.
> - The two functions drifted apart after one change and the leftover figure became wrong.
> - His developer Madhuri merged them into one function that returns both values from one calculation.

### 1.2 Change at the counter

> 💡 **Think of It Like This**
> 
> Think of paying for cloth at a shop counter with a large note. The shopkeeper hands back two things together. You get the bill and the change. Nobody makes a second trip for the change.
> 
> **A function with two results is that shopkeeper. The first value is the bill and the second is the change. Both come back in one call.**

---

## 2. Declaring and Receiving Results

Wrap the result types in brackets and return the values separated by commas.

```go
func rolls(metres, perRoll int) (int, int) {
	return metres / perRoll, metres % perRoll
}

full, left := rolls(1730, 120)
```

- The number of variables on the left must match the number of results.
- Use `_` for a value you do not need such as `_, spare := rolls(500, 120)`.
- A call with two results cannot be used where one value is expected.

| Mistake | Compiler message |
|---|---|
| x := rolls(10, 3) | assignment mismatch: 1 variable but rolls returns 2 values |
| rolls(10, 3) + 1 | multiple-value rolls(10, 3) in single-value context |

---

## 3. The Value and Error Pattern

The most common use is returning a result and an error. The error is always the last result.

![Calling parseOrder gives metres and err and when err is not nil the error is handled and metres ignored otherwise metres is used safely](../images/go-multiple-return-values/errflow.png)

*Checking the error before the value*

- On success return the value and `nil`.
- On failure return the zero value and an error that explains the problem.
- Callers check `err != nil` right after the call before touching the value.
- `errors.New` makes a simple error and `fmt.Errorf` makes one with formatted details.

strconv.Atoi and os.Open and many other library functions follow this exact shape. A later module covers errors in depth.

---

## 4. Passing Results Straight Through

When a function returns exactly the values another function takes you can pass the call directly.

![rolls of 950 and 120 returns 7 and 110 which are passed straight into report giving 7 full rolls and 110 metres left](../images/go-multiple-return-values/pass.png)

*Forwarding two results into another call*

This works only when the call is the sole argument. `report(rolls(950, 120), 5)` fails to compile.

---

## 5. A Powerloom Program

Madhuri's program uses two value results and error checks. It needs Go 1.20 or newer because it uses strings.CutSuffix.

```go
package main

import (
	"errors"
	"fmt"
	"strconv"
	"strings"
)

func rolls(metres, perRoll int) (int, int) {
	return metres / perRoll, metres % perRoll
}

func parseOrder(text string) (int, error) {
	num, found := strings.CutSuffix(text, "m")
	if !found {
		return 0, errors.New("order must end with m")
	}
	metres, err := strconv.Atoi(num)
	if err != nil {
		return 0, fmt.Errorf("bad metres %q", num)
	}
	return metres, nil
}

func report(full, left int) string {
	return fmt.Sprintf("%d full rolls and %d metres left", full, left)
}

func minMax(a, b int) (int, int) {
	if a < b {
		return a, b
	}
	return b, a
}

func main() {
	full, left := rolls(1730, 120)
	fmt.Println(full, left)

	fmt.Println(report(rolls(950, 120)))

	_, spare := rolls(500, 120)
	fmt.Println("Spare metres:", spare)

	for _, order := range []string{"480m", "300", "4x0m"} {
		metres, err := parseOrder(order)
		if err != nil {
			fmt.Println(order, "error:", err)
			continue
		}
		fmt.Println(order, "ok:", metres, "metres")
	}

	lo, hi := minMax(90, 40)
	fmt.Println("min", lo, "max", hi)
}
```

Save it as looms.go and run `go run looms.go` to see this output.

```plaintext
14 50
7 full rolls and 110 metres left
Spare metres: 20
480m ok: 480 metres
300 error: order must end with m
4x0m error: bad metres "4x0"
min 40 max 90
```

1. 1730 metres make 14 rolls of 120 with 50 metres left.
2. `report(rolls(950, 120))` forwards both results in one line.
3. The blank identifier drops the roll count and keeps 20 spare metres.
4. `parseOrder` returns 480 and nil for a valid order.
5. Text without an m and text with a bad digit each return 0 and an error.
6. `minMax` returns the two numbers in sorted order.

Try these changes yourself.

- Make `rolls` return an error when perRoll is zero.
- Print the result of `parseOrder("0m")` and decide if zero should be an error.
- Write `x := rolls(10, 3)` and read the compiler message.

---

## 6. Common Mistakes

These show up in early Go code.

- Ignoring the error with `_` and using a zero value from bad input.
- Putting the error first instead of last.
- Returning a valid looking value together with a non nil error.
- Returning many unrelated values when a struct would be clearer.

> **Golden Rule**
> 
> Check the error immediately after every call that returns one. Use the value only when the error is nil.

---

## 7. Interview Questions

These checks are common in Go rounds.

| Question | Short answer |
|---|---|
| How do you declare two results? | List the types in brackets such as (int, error) |
| Where does the error go in the result list? | Last by convention |
| How do you ignore one result? | Use the blank identifier _ |
| Can a two value call be used in an expression? | No. Only as a full assignment or as the sole argument |
| What should a function return on failure? | The zero value and a non nil error |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- Wrap several results in brackets after the parameters.
- Receive them with the same number of variables or use _.
- Return a value and an error with the error last.
- Check err right after the call.
- A multi value call can be passed straight into a matching function.

The next lesson **Named Return Values** shows how to give results names and when a bare return helps or hurts.

