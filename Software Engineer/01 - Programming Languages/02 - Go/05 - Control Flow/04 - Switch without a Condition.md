# Switch without a Condition

*Go › Control Flow*

Source: https://algorithmxlr8.io/languages/go/module-5-control-flow/go-switch-without-a-condition

A switch in Go may leave out the value after the keyword. Each case then holds a full bool condition and the first case that is true runs. This form is the idiomatic Go way to write a long if else chain.

![A bare switch tests moisture over 14 then broken over 8 then the Grade A condition which is true so Grade A is chosen and the switch ends](../images/go-switch-without-a-condition/overview.png)

*A switch that tests conditions in order*

This lesson shows the form and how it maps to an if else chain. You will see why the order of cases matters and how to add a short statement before the cases.

---

## 1. Why Drop the Value

Many decisions compare ranges or several fields at once. A plain switch can only compare one value for equality.

### 1.1 A story from Gulbarga

> 💡 **Step by Step**
> 
> - Shivakumar runs a pulse grading yard in Gulbarga where farmers bring lots of pigeon peas for sale.
> - Each lot is graded by moisture and by the count of broken grains in a sample.
> - The grading rules lived in a deep if else chain that new staff could not follow.
> - His developer Anitha rewrote the rules as a bare switch and each rule now sits on its own line.

### 1.2 A checklist at the weighbridge

> 💡 **Think of It Like This**
> 
> Think of a printed checklist at the yard weighbridge. The clerk reads the first line. If it applies the clerk stamps that result and stops reading. If not the clerk moves to the next line.
> 
> **Each line of the checklist is a case with its own condition. The stamp is the code that runs. Reading stops at the first line that applies which is exactly how the switch behaves.**

---

## 2. The Form

Write `switch` and an opening brace with nothing between them.

```go
switch {
case moisture > 14:
	return "Rejected: too wet"
case broken > 8:
	return "Grade C"
default:
	return "Grade B"
}
```

- It means the same as `switch true`.
- Each case holds any bool expression with `&&` or `||` if needed.
- Cases are tested from top to bottom and the first true one runs.
- default runs when no condition holds.
- Cases stop on their own as in a switch with a value.

![An if else chain with if a else if b and else maps to a switch with case a and case b and default giving the same logic in a cleaner layout](../images/go-switch-without-a-condition/same.png)

*The same logic as an if chain and as a switch*

---

## 3. Order of Cases

Because the first true case wins the order of cases is part of the logic. A strict rule placed after a loose rule never gets a chance to run.

![For lot L4 with moisture 10 and broken 12 checking broken first gives Grade C while checking the loose Grade B rule first gives a wrong Grade B](../images/go-switch-without-a-condition/order.png)

*Why the order of cases changes the result*

Put rejection rules first and then the strictest grades and the loosest ones last.

---

## 4. Adding a Short Statement

A switch with no value can still start with a short statement. End it with a semicolon and leave the value empty.

```go
switch bags := countBags(); {
case bags >= 500:
	fmt.Println("Book a full truck")
default:
	fmt.Println("Send by tempo")
}
```

The variable lives only inside the switch just like the short statement in an if line.

---

## 5. A Pulse Grading Program

Anitha's program grades five lots and picks a truck. It stores lots in a small list of anonymous structs which a later module explains. Any recent Go release can run it.

```go
package main

import "fmt"

func grade(moisture float64, broken int) string {
	switch {
	case moisture > 14:
		return "Rejected: too wet"
	case broken > 8:
		return "Grade C"
	case moisture <= 10 && broken <= 2:
		return "Grade A"
	case moisture <= 12:
		return "Grade B"
	default:
		return "Grade C"
	}
}

func main() {
	lots := []struct {
		id       string
		moisture float64
		broken   int
	}{
		{"L1", 9.5, 1},
		{"L2", 11.8, 4},
		{"L3", 13.0, 3},
		{"L4", 10.0, 12},
		{"L5", 15.2, 0},
	}
	for _, lot := range lots {
		fmt.Printf("%s moisture %.1f broken %d -> %s\n", lot.id, lot.moisture, lot.broken, grade(lot.moisture, lot.broken))
	}

	switch bags := 340; {
	case bags >= 500:
		fmt.Println("Book a full truck")
	case bags >= 200:
		fmt.Println("Book a small truck for", bags, "bags")
	default:
		fmt.Println("Send by tempo")
	}
}
```

Save it as grading.go and run `go run grading.go` to see this output.

```plaintext
L1 moisture 9.5 broken 1 -> Grade A
L2 moisture 11.8 broken 4 -> Grade B
L3 moisture 13.0 broken 3 -> Grade C
L4 moisture 10.0 broken 12 -> Grade C
L5 moisture 15.2 broken 0 -> Rejected: too wet
Book a small truck for 340 bags
```

1. L1 is dry and almost unbroken so it reaches the Grade A rule.
2. L2 has too many broken grains for Grade A but its moisture is under 12 so it gets Grade B.
3. L3 is too wet for Grade B and falls to the last branch.
4. L4 is caught by the broken check before any grade rule.
5. L5 is over 14 percent moisture and is rejected by the first rule.
6. 340 bags match the second truck rule.

Try these changes yourself.

- Move the Grade B case to the top and grade all five lots again.
- Add a case that marks lots with 0 broken grains and moisture under 9 as Premium.
- Change bags to 600 and then to 50.

---

## 6. Common Mistakes

These errors show up in rule heavy code.

- Putting a loose case above a strict one so the strict one never runs.
- Writing `switch x` and then using bool conditions in the cases. That compares x with a bool and fails to compile unless x is a bool.
- Leaving out default and returning nothing for unexpected input.
- Repeating the same condition in two cases by accident.

> **Golden Rule**
> 
> Order cases from the most specific to the most general and always end with a default branch.

---

## 7. Interview Questions

This form is a favourite in Go style questions.

| Question | Short answer |
|---|---|
| What does a bare switch mean? | The same as switch true |
| When would you use it? | To replace a long if else chain |
| Which case runs? | The first case whose condition is true |
| Can it have a short statement? | Yes. switch x := f(); { ... } |
| Why does case order matter? | Later cases never run once an earlier case matches |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- A bare switch tests full bool conditions.
- The first true case runs and the rest are skipped.
- It is the idiomatic replacement for if else chains.
- Order cases from strict to loose.
- A short statement before the semicolon is allowed.

The next lesson **The for Loop** introduces the only loop keyword Go has.

