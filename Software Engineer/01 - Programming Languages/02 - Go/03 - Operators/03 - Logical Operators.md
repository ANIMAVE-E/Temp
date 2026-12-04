# Logical Operators

*Go › Operators*

Source: https://algorithmxlr8.io/languages/go/module-3-operators/go-logical-operators

Logical operators join bool values into one answer. Go has three of them. `&&` means both must be true and `||` means at least one must be true and `!` flips a bool to its opposite. Real business rules are almost always built from these three.

![Amount over 3000 and member both true pass through AND to give a discount while festival false and member true pass through OR to give a free gift](../images/go-logical-operators/overview.png)

*Two shop offers decided by logical operators*

This lesson shows each operator with its truth table and explains short circuit evaluation. You will learn the order in which Go evaluates mixed conditions and a guard pattern that prevents crashes.

---

## 1. Rules Need More Than One Check

Most decisions in software depend on two or three facts at once.

### 1.1 A story from Cuttack

> 💡 **Step by Step**
> 
> - Debashish sells silver filigree jewellery from a shop in Cuttack.
> - He gives a discount when a bill crosses 3000 rupees and the buyer is a member.
> - His first script checked only the amount and gave discounts to every walk in buyer.
> - His developer Sasmita joined the two checks with `&&` and the margin came back the next week.

### 1.2 Two keys for one locker

> 💡 **Think of It Like This**
> 
> Think of a bank locker that needs the customer key and the manager key together. Either key alone does nothing. A fire exit is different. Any one of several doors lets you out.
> 
> **The locker is `&&` and needs every key. The fire exit is `||` and needs any one door. Turning a closed sign into an open sign is `!`.**

---

## 2. The Three Operators

All three work only on bool values. Go never treats numbers or strings as bools.

| a | b | a && b | a \|\| b | !a |
|---|---|---|---|---|
| true | true | true | true | false |
| true | false | false | true | false |
| false | true | false | true | true |
| false | false | false | false | true |

Using an int where a bool is expected fails to build.

```plaintext
./main.go:7:5: invalid operation: amount && true (mismatched types int and untyped bool)
```

---

## 3. Short Circuit Evaluation

Go evaluates from left to right and stops as soon as the answer is known.

![For AND a false left side gives false without running the right side and for OR a true left side gives true without running the right side](../images/go-logical-operators/short.png)

*When Go skips the right side*

- With `&&` a false left side settles the answer at once and the right side is skipped.
- With `||` a true left side settles the answer at once and the right side is skipped too.
- Put the cheap check first and the slow check second such as a database call.
- Never rely on a function on the right side to run every time. It may be skipped.

### 3.1 The nil guard

Short circuiting lets you check that something exists before you read from it.

![shop not nil AND shop.open stops at false when shop is nil so it never crashes and reads shop.open safely otherwise](../images/go-logical-operators/guard.png)

*A nil check that protects the next condition*

---

## 4. Order of Evaluation

When the three operators are mixed Go applies them in a fixed order.

1. `!` is applied first.
2. `&&` comes next.
3. `||` comes last.

So `a || b && c` means `a || (b && c)`. Add brackets whenever a reader might be unsure. The operator precedence lesson in this module covers the full order.

### 4.1 De Morgan's laws

These two rules help you flip a condition without mistakes. `!(a && b)` equals `!a || !b`. `!(a || b)` equals `!a && !b`.

---

## 5. A Jewellery Offer Program

Sasmita's program prints a line whenever the stock check runs so you can see short circuiting. Any recent Go release can run it.

```go
package main

import "fmt"

func inStock(item string) bool {
	fmt.Println("  checking stock for", item)
	return item != "anklet"
}

func main() {
	amount := 4200
	member := true
	festival := false

	discount := amount >= 3000 && member
	fmt.Println("Member discount:", discount)

	freeGift := member || festival
	fmt.Println("Free gift:", freeGift)

	fmt.Println("Not festival:", !festival)

	fmt.Println("AND with false first:")
	ok := festival && inStock("brooch")
	fmt.Println("Result:", ok)

	fmt.Println("OR with true first:")
	ok = member || inStock("earrings")
	fmt.Println("Result:", ok)

	fmt.Println("AND that runs both:")
	ok = member && inStock("anklet")
	fmt.Println("Result:", ok)

	a, b := true, false
	fmt.Println("!(a && b) == (!a || !b):", !(a && b) == (!a || !b))
	c := false
	fmt.Println("a || b && c:", a || b && c)
}
```

Save it as filigree.go and run `go run filigree.go` to see this output.

```plaintext
Member discount: true
Free gift: true
Not festival: true
AND with false first:
Result: false
OR with true first:
Result: true
AND that runs both:
  checking stock for anklet
Result: false
!(a && b) == (!a || !b): true
a || b && c: true
```

1. 4200 is at least 3000 and the buyer is a member so the discount applies.
2. The member flag alone is enough for the free gift.
3. With festival false on the left the stock check for the brooch never prints.
4. With member true on the left of `||` the earrings check never prints.
5. Only the last AND runs the check because its left side holds.
6. The De Morgan line prints true and `a || b && c` is true because AND binds first.

Try these changes yourself.

- Set festival to true and predict which stock checks now print.
- Swap the sides of the brooch check and see the extra line appear.
- Write `(a || b) && c` and compare it with the version without brackets.

---

## 6. Common Mistakes

These slip into conditions all the time.

- Putting an expensive call on the left so it runs on every check.
- Expecting a function on the right side to run when it may be skipped.
- Mixing `&&` and `||` without brackets and getting the wrong grouping.
- Writing `!a == b` and expecting `!(a == b)`.

> **Golden Rule**
> 
> Put the cheapest and safest check first and add brackets whenever both kinds of operator share a condition.

---

## 7. Interview Questions

Logical operator questions often hide a short circuit trick.

| Question | Short answer |
|---|---|
| Does Go have truthy values? | No. Only bool values work with logical operators |
| What is short circuit evaluation? | Skipping the right side once the left side decides the answer |
| Which binds tighter && or \|\|? | && binds tighter than \|\| |
| How do you safely read a field of a pointer? | Check p != nil first and join with && |
| What is !(a && b) by De Morgan? | !a \|\| !b |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- && needs both sides to hold while || needs only one.
- ! flips a bool and applies first.
- Go stops evaluating once the answer is known.
- && binds tighter than || so add brackets when mixing them.
- Use a nil check on the left to guard the right side.

The next lesson **Bitwise Operators** works on the individual bits inside integers.

