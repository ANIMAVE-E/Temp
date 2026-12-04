# Operator Precedence

*Go › Operators*

Source: https://algorithmxlr8.io/languages/go/module-3-operators/go-operator-precedence

Operator precedence decides which part of an expression runs first when there are no brackets. Go keeps the rules short with only five levels for binary operators. Unary operators such as minus and not always come before all of them.

![Unary operators come first followed by the multiply level and the add level and comparisons with logical OR at the very end](../images/go-operator-precedence/overview.png)

*The order Go applies operators*

This lesson lists the five levels and shows how Go groups operators of the same level. You will see where Go differs from C and Java and how to use brackets so nobody has to remember the table.

---

## 1. Why the Order Matters

The same symbols in the same order can give very different answers depending on which operator runs first.

### 1.1 A story from Dehradun

> 💡 **Step by Step**
> 
> - Anurag runs a trekking company in Dehradun that charges a base fee plus a fee per day.
> - His quote script computed `base + perDay * days` and he expected the whole sum times days.
> - A three day trek showed 3900 rupees while he had told the customer 6900.
> - His developer Pallavi explained that multiplication runs first and added brackets where he wanted the other order.

### 1.2 Order of work in a kitchen

> 💡 **Think of It Like This**
> 
> Think of a busy roadside kitchen where the cook always kneads the dough before rolling and rolls before frying. Orders written on a slip do not change this order. Only a special note from the owner can change it.
> 
> **Precedence is the fixed kitchen order. Multiplication is kneading and comes before addition. Brackets are the owner's special note that says do this part first.**

---

## 2. The Five Levels

Binary operators in Go fall into five levels. A higher level runs first.

| Level | Operators | Group |
|---|---|---|
| 5 | * / % << >> & &^ | Multiply level |
| 4 | + \| ^ and binary minus | Add level |
| 3 | == != < <= > >= | Comparison |
| 2 | && | Logical AND |
| 1 | \|\| | Logical OR |

Unary operators such as `!` and unary minus and unary `^` bind tighter than any binary operator. The ++ and -- forms are statements so they never appear inside an expression.

### 2.1 Same level goes left to right

Operators on one level group from the left. So `20 - 6 - 4` is `(20 - 6) - 4` which is 10. And `48 / 4 / 2` is 6 and not 24.

---

## 3. How an Expression Is Grouped

The compiler builds a small tree for every expression. The operator with the lowest precedence sits at the top.

![In base plus perDay times days the multiply binds tighter so it sits below the plus and the result is 3900](../images/go-operator-precedence/tree.png)

*The tree Go builds for base plus perDay times days*

Brackets change the tree. `(base + perDay) * days` puts the multiply at the top and gives 6900.

---

## 4. Where Go Differs from C

Go moved the bit operators to make common expressions read naturally.

![Go reads 1 plus 2 shifted by 3 as 1 plus 16 which is 17 while C reads it as 3 shifted by 3 which is 24](../images/go-operator-precedence/shift.png)

*The same expression in Go and in C*

- Shifts sit at the multiply level in Go. In C they sit below addition.
- `&` also sits on that top level. So `mask&bit == bit` works without brackets.
- In C the same line compares first and gives a wrong answer without brackets.
- `|` and `^` sit at the add level in Go.

---

## 5. A Trek Quote Program

Pallavi's program prints each tricky expression next to its bracketed twin. Any recent Go release can run it.

```go
package main

import "fmt"

func main() {
	base, perDay, days := 1500, 800, 3
	fmt.Println("base + perDay * days =", base+perDay*days)
	fmt.Println("(base + perDay) * days =", (base+perDay)*days)

	fmt.Println("20 - 6 - 4 =", 20-6-4)
	fmt.Println("48 / 4 / 2 =", 48/4/2)
	fmt.Println("10 % 4 * 3 =", 10%4*3)

	one, two := 1, 2
	fmt.Println("1 + 2 << 3 =", one+two<<3)
	fmt.Println("(1 + 2) << 3 =", (one+two)<<3)

	mask, bit := 6, 2
	fmt.Println("mask & bit == bit:", mask&bit == bit)

	age, fit, guide := 17, true, true
	allowed := age >= 18 && fit || guide
	fmt.Println("age >= 18 && fit || guide:", allowed)
	strict := age >= 18 && (fit || guide)
	fmt.Println("age >= 18 && (fit || guide):", strict)

	n := 5
	fmt.Println("-n * 2 =", -n*2, "and !fit || guide =", !fit || guide)
}
```

Save it as trek.go and run `go run trek.go` to see this output.

```plaintext
base + perDay * days = 3900
(base + perDay) * days = 6900
20 - 6 - 4 = 10
48 / 4 / 2 = 6
10 % 4 * 3 = 6
1 + 2 << 3 = 17
(1 + 2) << 3 = 24
mask & bit == bit: true
age >= 18 && fit || guide: true
age >= 18 && (fit || guide): false
-n * 2 = -10 and !fit || guide = true
```

1. Multiplication first gives 1500 plus 2400 which is 3900.
2. Brackets make it 2300 times 3 which is 6900.
3. Subtraction and division group from the left.
4. `10 % 4 * 3` is 2 times 3 because both sit on one level.
5. The shift runs before the plus so the answer is 17.
6. AND runs before OR so a 17 year old with a guide is allowed in the first rule and refused in the bracketed rule.

Try these changes yourself.

- Set guide to false and predict both age rules.
- Write `20 - (6 - 4)` and compare it with the unbracketed line.
- Print `2 + 3 * 4 % 5` and work it out by hand first.

---

## 6. Common Mistakes

Precedence bugs are hard to spot because the code looks right.

- Assuming addition runs before multiplication because it is written first.
- Mixing `&&` with `||` in one rule without brackets.
- Porting C code with shifts and expecting the same results.
- Expecting right to left grouping for subtraction or division.

> **Golden Rule**
> 
> If you need to think about precedence for more than a second add brackets. gofmt keeps them and readers will thank you.

---

## 7. Interview Questions

Precedence puzzles show up in written tests.

| Question | Short answer |
|---|---|
| How many binary precedence levels does Go have? | Five |
| Which binds tighter && or \|\|? | && binds tighter |
| What is 1 + 2 << 3 in Go? | 17 because the shift runs first |
| How do operators of the same level group? | From left to right |
| Where does & sit in Go? | At the multiply level above comparisons |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- Unary operators bind tightest of all.
- Then multiply level then add level then comparison then && then ||.
- Shifts and & sit at the multiply level in Go.
- Same level operators group from the left.
- Brackets beat every rule and make intent clear.

This completes Module 3. The next lesson **Printing with fmt** starts Module 4 and shows every way to print values with the fmt package.

