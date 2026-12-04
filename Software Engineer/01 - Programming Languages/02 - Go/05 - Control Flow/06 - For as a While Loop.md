# For as a While Loop

*Go › Control Flow*

Source: https://algorithmxlr8.io/languages/go/module-5-control-flow/go-for-as-a-while-loop

Most languages have a separate while loop that runs as long as a condition holds. Go does not need one. A `for` with only a condition is a while loop. A `for` with nothing at all runs forever until something inside stops it.

![The for keyword with three parts is a counting loop and with only a condition is a while loop and with nothing is an endless loop](../images/go-for-as-a-while-loop/overview.png)

*Three shapes of the one for keyword*

This lesson covers the condition only form and the endless form. You will use them for loops whose length is unknown in advance such as paying off a loan or retrying a message. You will also see how to get do while behaviour.

---

## 1. Loops of Unknown Length

A counting loop knows its number of rounds up front. Many real loops stop when something changes instead.

### 1.1 A story from Hapur

> 💡 **Step by Step**
> 
> - Deepak runs a grain trading firm in Hapur and took a small business loan for a new warehouse.
> - He wanted to know how many months of EMI it would take with interest added each month.
> - A loop that counted to twelve gave wrong answers because the loan ended earlier.
> - His developer Suman wrote a loop that runs while the balance is above zero and it printed the exact month the loan closes.

### 1.2 Filling a water tank

> 💡 **Think of It Like This**
> 
> Think of filling an overhead water tank with a motor. You do not decide how many minutes to run it. You keep it running while the tank is not full and switch it off when water reaches the top.
> 
> **The motor running is the loop body. The check that the tank is not full is the condition. A for loop with only a condition keeps going until the tank says stop.**

---

## 2. The Condition Only Form

Drop the init and post parts and keep only the condition.

```go
for balance > 0 {
	balance -= emi
}
```

- The condition is checked before every round just like a while loop.
- If it is false at the start the body never runs.
- Something inside the body must change the condition or the loop never ends.
- Writing `for ; balance > 0 ;` also works but gofmt removes the semicolons.

![Starting with balance 50000 the loop checks balance above zero then adds interest and pays the EMI and checks again until the loan closes after month 5](../images/go-for-as-a-while-loop/loan.png)

*The loan loop round by round*

---

## 3. The Endless Form

`for { }` has no condition at all. It loops until a `break` or `return` inside it runs.

- Servers use it to accept connections one after another.
- Workers use it to read jobs from a queue.
- Retry logic uses it to try again until a call succeeds.

The next lesson covers break and continue in detail. Here you only need to know that break leaves the loop at once.

---

## 4. Do While in Go

A do while loop runs the body once before it checks. Go writes this as an endless loop with the check at the bottom.

![Inside a for with no condition the work runs at least once and then the done check either loops back or breaks out to the code after the loop](../images/go-for-as-a-while-loop/forever.png)

*Do while behaviour with an endless for*

```go
for {
	stock += 25
	if stock >= 60 {
		break
	}
}
```

---

## 5. A Loan and Retry Program

Suman's program uses the condition form twice and the endless form twice. It needs Go 1.21 or newer because it uses the built in min function.

```go
package main

import "fmt"

func main() {
	balance := 50000
	emi := 12000
	month := 0
	for balance > 0 {
		month++
		balance += balance / 100
		pay := min(emi, balance)
		balance -= pay
		fmt.Printf("Month %d: paid %d, left %d\n", month, pay, balance)
	}

	receipt := 40327
	sum := 0
	for receipt > 0 {
		sum += receipt % 10
		receipt /= 10
	}
	fmt.Println("Digit check sum:", sum)

	replies := []bool{false, false, true}
	attempt := 0
	for {
		ok := replies[attempt]
		attempt++
		fmt.Println("SMS attempt", attempt, "delivered:", ok)
		if ok {
			break
		}
	}

	stock := 0
	for {
		stock += 25
		fmt.Println("Stock after packing:", stock)
		if stock >= 60 {
			break
		}
	}
}
```

Save it as loan.go and run `go run loan.go` to see this output.

```plaintext
Month 1: paid 12000, left 38500
Month 2: paid 12000, left 26885
Month 3: paid 12000, left 15153
Month 4: paid 12000, left 3304
Month 5: paid 3337, left 0
Digit check sum: 16
SMS attempt 1 delivered: false
SMS attempt 2 delivered: false
SMS attempt 3 delivered: true
Stock after packing: 25
Stock after packing: 50
Stock after packing: 75
```

1. Each month adds one percent interest and then pays 12000 or whatever is left.
2. The loan closes in month 5 with a final payment of 3337.
3. The digit loop adds 7 and 2 and 3 and 0 and 4 to get 16 while dividing by 10.
4. The SMS loop retries until the third reply comes back delivered.
5. The packing loop runs its body before checking and stops once stock reaches 75.

Try these changes yourself.

- Raise the EMI to 15000 and count the months again.
- Change the replies so the first attempt succeeds.
- Start stock at 100 and see that the packing loop still runs once.

---

## 6. Common Mistakes

Condition loops are easy to get stuck in.

- Forgetting to update the variable in the condition and looping forever.
- Using a condition that can skip past the stopping point such as checking for exactly zero.
- Retrying forever with no limit on attempts.
- Writing an endless loop with no break or return inside.

> **Golden Rule**
> 
> Every condition loop needs one line that moves it toward the end. Every endless loop needs a clear way out.

---

## 7. Interview Questions

These checks appear in Go fundamentals rounds.

| Question | Short answer |
|---|---|
| Does Go have a while keyword? | No. for with only a condition acts as while |
| How do you write an endless loop? | for { } with no condition |
| How do you get do while behaviour? | Use for { } and check at the bottom with break |
| When does a condition only loop skip its body? | When the condition is false at the start |
| How do you stop an endless loop? | With break or return inside it |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- for condition { } is Go's while loop.
- An endless for runs until a break or a return statement stops it.
- Put the check at the bottom for do while behaviour.
- Always change something that moves the loop toward its end.
- Cap retry loops with a maximum number of attempts.

The next lesson **Break, Continue and Labels** shows how to leave or skip rounds and how to exit nested loops.

