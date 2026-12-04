# If and Else

*Go › Control Flow*

Source: https://algorithmxlr8.io/languages/go/module-5-control-flow/go-if-and-else

Programs need to make choices. The `if` statement runs a block of code only when a condition holds. An `else` block runs when it does not. Go keeps the syntax strict and short with no brackets around the condition and braces that are always required.

![With stock 40 the check stock less than 50 is true so the if block runs and then the program carries on](../images/go-if-and-else/overview.png)

*One if and else decision*

This lesson covers the if and else and else if forms and the rules Go enforces. You will also learn the guard clause style that keeps Go functions flat and easy to read.

---

## 1. Why Programs Branch

Prices and permissions and error handling all depend on conditions. Without branches a program would do the same thing for every input.

### 1.1 A story from Firozabad

> 💡 **Step by Step**
> 
> - Pankaj makes glass bangles in Firozabad and sells them by the dozen to traders.
> - Big buyers get a lower rate per dozen and small buyers pay the full price.
> - His manager worked out each rate by hand from a printed table and often picked the wrong row.
> - His developer Rubina wrote the table as a chain of if and else checks and the tool now picks the right rate every time.

### 1.2 A fork in the road

> 💡 **Think of It Like This**
> 
> Think of a signboard at a fork on the Agra road. If you are going to Agra take the left road. Otherwise take the right road. Every traveller reads the same board and each takes exactly one road.
> 
> **The signboard is the condition. The left road is the if block and the right road is the else block. Exactly one of them is taken and both meet again further along.**

---

## 2. The Syntax and Its Rules

Go's if looks like C without the brackets.

```go
if stock < 50 {
	fmt.Println("Reorder glass")
} else {
	fmt.Println("Stock is fine")
}
```

- No round brackets around the condition. gofmt removes them if you add them.
- Braces are always required even for a single line.
- The opening brace must sit on the same line as the condition.
- `else` must be on the same line as the closing brace before it.
- The condition must be a bool. Numbers never stand in for a bool.

| Mistake | Compiler message |
|---|---|
| if stock { ... } | non-boolean condition in if statement |
| Brace missing after the condition | unexpected newline, expected { after if clause |
| else on its own line | unexpected keyword else, expected } |

---

## 3. else if Chains

Use else if to test several conditions in order. Go checks them from the top and runs the first block whose condition holds.

![dozens is checked against 100 then 50 then 10 and the first true check picks a rate of 90 or 100 or 110 with 120 as the fallback](../images/go-if-and-else/chain.png)

*How a chain of checks picks one rate*

Order matters. Put the narrowest check first. If the check for 10 came first every big order would match it and get the wrong rate.

---

## 4. Guard Clauses

Go code prefers to handle bad cases early and leave the function. The main path then stays at the left edge with no deep nesting.

![checkOrder returns rejected when dozens is zero or less then returns on hold when not paid and only then returns accepted](../images/go-if-and-else/guard.png)

*Guard clauses return early for bad cases*

This style is called the happy path on the left. You will see it in almost every Go codebase together with `if err != nil` checks. Functions get their own module next and these checks will feel natural by then.

---

## 5. A Bangle Pricing Program

Rubina's program uses a rate chain and guard clauses and one plain two way choice. Any recent Go release can run it.

```go
package main

import "fmt"

func ratePerDozen(dozens int) int {
	if dozens >= 100 {
		return 90
	} else if dozens >= 50 {
		return 100
	} else if dozens >= 10 {
		return 110
	}
	return 120
}

func checkOrder(dozens int, paid bool) string {
	if dozens <= 0 {
		return "rejected: no bangles ordered"
	}
	if !paid {
		return "on hold: advance not paid"
	}
	return "accepted"
}

func main() {
	orders := []int{5, 10, 64, 150}
	for _, d := range orders {
		rate := ratePerDozen(d)
		fmt.Printf("%3d dozen at Rs %d = Rs %d\n", d, rate, d*rate)
	}

	fmt.Println(checkOrder(0, true))
	fmt.Println(checkOrder(20, false))
	fmt.Println(checkOrder(20, true))

	stock := 40
	if stock < 50 {
		fmt.Println("Reorder glass: stock is", stock)
	} else {
		fmt.Println("Stock is fine")
	}
}
```

Save it as bangles.go and run `go run bangles.go` to see this output.

```plaintext
  5 dozen at Rs 120 = Rs 600
 10 dozen at Rs 110 = Rs 1100
 64 dozen at Rs 100 = Rs 6400
150 dozen at Rs 90 = Rs 13500
rejected: no bangles ordered
on hold: advance not paid
accepted
Reorder glass: stock is 40
```

1. 5 dozen matches no check so it falls through to the full rate of 120.
2. 10 dozen matches the last check and gets 110.
3. 64 dozen passes the 50 check and 150 dozen passes the 100 check.
4. `checkOrder` returns at the first failed guard.
5. Only an order with dozens and payment reaches accepted.
6. Stock of 40 is below 50 so the if block runs.

Try these changes yourself.

- Move the check for 10 to the top of the chain and watch every rate change.
- Add a tier for 500 dozen or more at 80 rupees.
- Put else on its own line and read the compiler message.

---

## 6. Common Mistakes

These show up in early Go code reviews.

- Ordering a chain of checks from the widest to the narrowest.
- Nesting if inside if inside if when guard clauses would be flatter.
- Writing else after a block that already returns. Drop the else and keep the code flat.
- Using a number as a condition out of habit from C.

> **Golden Rule**
> 
> Handle errors and bad input first and leave the function early. Keep the main logic at the left edge of the function.

---

## 7. Interview Questions

These checks appear in Go basics rounds.

| Question | Short answer |
|---|---|
| Are brackets needed around an if condition? | No. Braces around the body are required instead |
| Can an if condition be an int? | No. It must be a bool |
| Where must else go? | On the same line as the closing brace |
| What is a guard clause? | An early return for a bad case so the main path stays flat |
| How does an else if chain decide? | It runs the first block whose condition is true |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- An if runs its block only when the bool condition holds.
- Braces are required and brackets are not.
- else sits on the same line as the closing brace.
- else if chains test in order and stop at the first match.
- Guard clauses return early and keep code flat.

The next lesson **If with a Short Statement** shows how to declare a variable inside the if line itself.

