# Short Variable Declaration

*Go › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/go/module-2-variables-and-data-types/go-short-variable-declaration

Inside a function most Go programmers do not write `var` at all. They use the short declaration operator `:=` which declares a variable and gives it a value in one step. The type comes from the value on the right.

![var litres int equals 42 and litres colon equals 42 give the same int variable inside a function](../images/go-short-variable-declaration/overview.png)

*The long form and the short form side by side*

This lesson shows where `:=` works and where it does not. You will learn the rule about new variables on the left and the swap trick and the blank identifier. You will also meet shadowing which causes real bugs in production code.

---

## 1. Why a Shorter Form Exists

Writing `var name type = value` for every small helper value makes functions long and noisy. Go added a compact form for everyday use.

### 1.1 A story from Belgaum

> 💡 **Step by Step**
> 
> - Vinay runs a milk delivery service with three routes around Belgaum.
> - His developer Shruti wrote the route report with a full var line for every value.
> - The report function was forty lines and half of them only declared things.
> - She switched to `:=` inside the function and it fit on one screen with the same behaviour.

### 1.2 A quick name tag

> 💡 **Think of It Like This**
> 
> Think of a wedding hall where guests stick a name tag on themselves at the door. Nobody fills a long form. The tag shows the name and the guest is already standing there.
> 
> **The := operator is that quick name tag. The name goes on the left and the guest who arrives is the value on the right. Go reads the value to know what kind of guest it is so you skip writing the type.**

---

## 2. How := Works

The short form declares and assigns in one statement.

```go
route := "Tilakwadi"
litres := 42
price := 56.0
```

| Statement | Inferred type |
|---|---|
| route := "Tilakwadi" | string |
| litres := 42 | int |
| price := 56.0 | float64 |
| done := true | bool |

### 2.1 Only inside functions

At package level the short form is a syntax error. Every statement outside a function must start with a keyword such as var or func.

```plaintext
u.go:3:1: syntax error: non-declaration statement outside function body
```

### 2.2 := versus =

The colon makes all the difference. `:=` creates a variable and `=` changes one that already exists.

---

## 3. The New Variable Rule

A short declaration may mix old and new names. At least one name on the left must be new in the current scope.

![A short declaration checks if at least one name is new and either declares the new names and assigns the old ones or fails with no new variables](../images/go-short-variable-declaration/rule.png)

*The one rule that := always checks*

```go
count, err := strconv.Atoi("120")
extra, err := strconv.Atoi("12x")
```

The second line is legal because extra is a fresh name. The name err already exists so it is simply assigned a new value. Writing the same single name twice fails.

```plaintext
u.go:5:9: no new variables on left side of :=
```

---

## 4. Multiple Values and the Blank Identifier

Go lets you declare or assign several names at once.

- `morning, evening := 42, 35` declares two variables in one line.
- `morning, evening = evening, morning` swaps them without a temporary variable because the right side is read first.
- Functions that return two values fit neatly such as a number and an error.
- The blank identifier `_` throws away a value you do not need. It is never a real variable so it never counts as unused.

---

## 5. Shadowing

A pair of braces starts a new scope. Using `:=` inside it with an outer name creates a brand new variable that hides the outer one.

![Inside an inner block a short declaration creates a new total of 999 that hides the outer total of 42 which is seen again after the block ends](../images/go-short-variable-declaration/shadow.png)

*How an inner := hides an outer variable*

The outer variable is untouched. When the inner block ends the outer name is visible again with its old value. This is useful on purpose and painful by accident.

---

## 6. A Milk Route Program

Shruti's report uses every idea from this lesson. Any recent Go release can run it.

```go
package main

import (
	"fmt"
	"strconv"
)

func main() {
	route := "Tilakwadi"
	litres := 42
	price := 56.0
	fmt.Println(route, litres, price)

	morning, evening := 42, 35
	fmt.Println("Morning:", morning, "Evening:", evening)

	morning, evening = evening, morning
	fmt.Println("After swap:", morning, evening)

	count, err := strconv.Atoi("120")
	fmt.Println("Count:", count, "Error:", err)

	extra, err := strconv.Atoi("12x")
	fmt.Println("Extra:", extra, "Error:", err)

	total := litres
	{
		total := 999
		fmt.Println("Inner total:", total)
	}
	fmt.Println("Outer total:", total)

	_, err = strconv.Atoi("7")
	fmt.Println("Only the error:", err)
}
```

Save it as dairy.go and run `go run dairy.go` to see this output.

```plaintext
Tilakwadi 42 56
Morning: 42 Evening: 35
After swap: 35 42
Count: 120 Error: <nil>
Extra: 0 Error: strconv.Atoi: parsing "12x": invalid syntax
Inner total: 999
Outer total: 42
Only the error: <nil>
```

1. The first three lines infer string and int and float64. Println prints 56.0 as 56.
2. The swap line reads 35 and 42 first and then stores them the other way round.
3. `strconv.Atoi` turns text into an int and returns an error value that is `<nil>` on success.
4. The second Atoi call reuses err and declares extra. Bad input gives 0 and an error message.
5. The inner total of 999 is a separate variable so the outer total stays 42.
6. `_` drops the number and keeps only the error.

Try these changes yourself.

- Change the inner `total := 999` to `total = 999` and predict the outer value.
- Write `litres := 50` right after the first litres and read the error.
- Move `route := "Tilakwadi"` above func main and see the syntax error.

---

## 7. Common Mistakes

These bugs come from := more than from any other operator.

- Shadowing err inside a block so the outer err is never checked.
- Using := when you meant = and creating a second variable by accident.
- Trying := at package level.
- Expecting := to pick a smaller type such as int32. It always picks the default type for the value.

> **Golden Rule**
> 
> Use := for new local values and = for updates. Run go vet with the shadow checker in CI if your team works with many nested blocks.

---

## 8. Interview Questions

Short declaration questions are a favourite in Go interviews.

| Question | Short answer |
|---|---|
| Where can you use :=? | Only inside functions |
| When is a, err := f() legal if err exists? | When a is new in the same scope |
| What is shadowing? | An inner := creating a new variable with the same name as an outer one |
| How do you swap two variables in Go? | Assign both at once with the names reversed on the right |
| What is the blank identifier? | _ which discards a value you do not need |

---

## 9. Quick Revision

Keep these points in mind before moving on.

- := declares and assigns in one step and infers the type.
- It works only inside functions.
- One or more names on the left must be new in that scope.
- An inner := with an outer name shadows it until the block ends.
- Use _ to throw away values and a single double assignment to swap.

The next lesson **Constants and iota** covers values that never change and the iota counter that numbers them for you.

