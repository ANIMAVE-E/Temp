# Break, Continue and Labels

*Go › Control Flow*

Source: https://algorithmxlr8.io/languages/go/module-5-control-flow/go-break-continue-and-labels

Loops sometimes need to stop early or skip a round. Go gives you `break` to leave a loop and `continue` to jump to the next round. Labels let both statements target an outer loop when loops are nested.

![In one round of a loop continue skips to the next round while break leaves the loop at once and otherwise the body finishes as normal](../images/go-break-continue-and-labels/overview.png)

*What break and continue do in one round*

This lesson covers break and continue in single and nested loops. You will learn how labels work and the surprise that comes from a switch nested in a loop.

---

## 1. Why Loops Need Exits

Not every item deserves the full loop body. Some should be skipped and some should stop the whole loop.

### 1.1 A story from Hisar

> 💡 **Step by Step**
> 
> - Rajbir runs a buffalo dairy farm near Hisar and records litres of milk for each animal every morning.
> - A reading of zero means the animal was not milked that day and should be skipped.
> - A reading under five litres means the animal may be sick and the vet must be called at once.
> - His daughter Sunita used continue for the zeros and break for the low yields and the morning report became correct.

### 1.2 A security check line

> 💡 **Think of It Like This**
> 
> Think of the queue at a railway security check. A passenger with no bag is waved past and the guard turns to the next person in line. If a guard finds something dangerous the whole line is stopped and nobody else goes through.
> 
> **Waving one passenger past is `continue`. Stopping the whole line is `break`. The guard decides for each person and the rest of the line follows.**

---

## 2. break and continue

Both work in every form of the for loop.

| Statement | Effect | Typical use |
|---|---|---|
| break | Leaves the innermost loop at once | Found what you need or hit an error |
| continue | Skips the rest of this round | Bad or empty item to ignore |

- After continue in a three part loop the post statement still runs.
- After break nothing more of the loop runs. The code after the loop runs next.
- Both act on the innermost loop unless you give a label.

---

## 3. Labels for Nested Loops

A label is a name followed by a colon placed on the line before a loop. `break name` and `continue name` then act on that loop.

![Inside the inner loop a plain break exits just the inner loop while break search leaves both the inner and the outer loop at once](../images/go-break-continue-and-labels/label.png)

*A label lets break leave an outer loop*

```go
search:
	for s, shed := range sheds {
		for b, l := range shed {
			if l < 5 {
				break search
			}
		}
	}
```

- Label names follow the same rules as variable names.
- A label that is never used is a compile error.
- `continue outer` skips to the next round of the outer loop.
- Go also has goto with labels. Real Go code almost never needs it.

---

## 4. break Inside a switch

A `break` inside a switch leaves only the switch and not the loop around it. continue has no meaning in a switch so it always targets the loop.

![Inside a for loop a switch case with break exits the switch alone so the loop keeps going while a case with continue skips to the next round of the loop](../images/go-break-continue-and-labels/switch.png)

*break and continue inside a switch in a loop*

To leave the loop from inside a switch put a label on the loop and write `break label`.

---

## 5. A Dairy Morning Report

Sunita's program shows every exit in this lesson. Any recent Go release can run it.

```go
package main

import "fmt"

func main() {
	litres := []int{12, 0, 9, 14, 3, 11}

	total := 0
	for i, l := range litres {
		if l == 0 {
			fmt.Println("Buffalo", i+1, "not milked, skipping")
			continue
		}
		if l < 5 {
			fmt.Println("Buffalo", i+1, "gave only", l, "litres, calling the vet")
			break
		}
		total += l
	}
	fmt.Println("Litres counted:", total)

	sheds := [][]int{
		{11, 13, 10},
		{12, 4, 15},
		{9, 2, 8},
	}
search:
	for s, shed := range sheds {
		for b, l := range shed {
			if l < 5 {
				fmt.Printf("First low yield: shed %d buffalo %d (%d litres)\n", s+1, b+1, l)
				break search
			}
		}
	}

	for _, code := range []string{"ok", "sick", "ok", "stop", "ok"} {
		switch code {
		case "sick":
			fmt.Println("Sick animal noted")
			continue
		case "stop":
			fmt.Println("Break inside switch only leaves the switch")
			break
		}
		fmt.Println("Processed", code)
	}
}
```

Save it as dairy.go and run `go run dairy.go` to see this output.

```plaintext
Buffalo 2 not milked, skipping
Buffalo 5 gave only 3 litres, calling the vet
Litres counted: 35
First low yield: shed 2 buffalo 2 (4 litres)
Processed ok
Sick animal noted
Processed ok
Break inside switch only leaves the switch
Processed stop
Processed ok
```

1. The zero reading for buffalo 2 is skipped with `continue`.
2. Buffalo 5 gives 3 litres so break ends the loop and buffalo 6 is never counted.
3. Only 12 and 9 and 14 were added which makes 35.
4. `break search` stops both loops at the first low reading in shed 2.
5. In the last loop continue skips the print for sick animals.
6. The break in the stop branch exits the switch alone so stop is still printed and the loop goes on.

Try these changes yourself.

- Remove the label and use a plain break to see the search keep going in shed 3.
- Put a label on the last loop and make the stop case break out of it.
- Replace the first break with continue and see the new total.

---

## 6. Common Mistakes

These bugs hide in nested loops.

- Writing break in a switch branch and expecting the loop to end.
- Using a flag variable to leave nested loops when a label is clearer.
- Declaring a label and never using it which fails to compile.
- Putting continue in a three part loop and forgetting that the post step still runs.

> **Golden Rule**
> 
> When a switch sits inside a loop always ask which one your break should leave. Use a label when it must leave the loop.

---

## 7. Interview Questions

Nested loop exits are a favourite tricky question.

| Question | Short answer |
|---|---|
| What does break do in a nested loop? | It leaves only the innermost loop |
| How do you leave an outer loop? | Label it and write break label |
| What does break do inside a switch in a loop? | It exits the switch and the loop carries on |
| Does the post statement run after continue? | Yes. Then the condition is checked |
| Is an unused label allowed? | No. It is a compile error |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- break leaves the innermost loop at once.
- continue skips to the next round.
- Labels let break and continue target an outer loop.
- A break in a switch branch never ends the loop around it.
- Unused labels are compile errors.

This completes Module 5. The next lesson **Defining Functions** starts Module 6 and shows how to package code into reusable functions.

