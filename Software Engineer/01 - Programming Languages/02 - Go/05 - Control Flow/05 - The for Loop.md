# The for Loop

*Go › Control Flow*

Source: https://algorithmxlr8.io/languages/go/module-5-control-flow/go-the-for-loop

Go has exactly one loop keyword and it is `for`. Go has no separate while keyword at all. The same keyword covers counting loops and condition loops and endless loops and loops over collections with `range`.

![The loop runs init once then checks the condition then runs the body and the post statement and checks again until the condition is false](../images/go-the-for-loop/overview.png)

*The three part for loop*

This lesson covers the classic three part loop and the range form over slices and strings and integers. You will also learn how Go 1.22 changed loop variables so each round gets its own copy.

---

## 1. Why Loops Matter

Any task that repeats for each item or each day or each record needs a loop.

### 1.1 A story from Guntur

> 💡 **Step by Step**
> 
> - Srinivas runs a cold storage near the Guntur chilli yard and logs bags stored each day.
> - His weekly report added the four daily numbers with four separate lines of code.
> - When he started opening on Sundays the report missed a day because nobody added a fifth line.
> - His developer Lavanya replaced the lines with one loop over the list of days so any number of days now works.

### 1.2 Counting bags on a conveyor

> 💡 **Think of It Like This**
> 
> Think of a worker counting chilli bags on a conveyor belt. Before starting the worker sets the counter to one. Before each bag the worker checks if the truck is full. After each bag the worker clicks the counter.
> 
> **Setting the counter is the init part. Checking the truck is the condition. Handling the bag is the body. Clicking the counter is the post statement.**

---

## 2. The Three Part Loop

The classic form has an init statement and a condition and a post statement separated by semicolons.

```go
for i := 1; i <= 3; i++ {
	fmt.Println("Loading truck", i)
}
```

1. The init statement runs once before the loop starts.
2. The condition is checked before every round. When it is false the loop ends.
3. The body runs.
4. The post statement runs after the body and the condition is checked again.

- No round brackets around the three parts.
- Braces are always required.
- Variables declared in init exist only inside the loop.

---

## 3. Looping with range

`range` walks over a collection and hands you one item per round.

![for range over a slice gives index and element and over a string gives byte index and rune and over an int gives 0 up to n minus 1 and over a map gives key and value in random order](../images/go-the-for-loop/range.png)

*What range gives for each kind of value*

| Form | Gives |
|---|---|
| for i, v := range slice | Index and a copy of the element |
| for i, r := range text | Byte index and the rune |
| for i := range 5 | 0 to 4. Needs Go 1.22 |
| for k, v := range m | Key and value in a random order |
| for _, v := range slice | Only the element |

Use `_` to skip the index. Leave out the second name to get only the index.

---

## 4. A Fresh Variable Every Round

Before Go 1.22 a loop variable was one variable reused by every round. Closures that captured it all saw the final value.

![Before Go 1.22 one shared i made every closure print the final value while newer Go hands a new i to every round so closures print 0 1 2](../images/go-the-for-loop/periter.png)

*How Go 1.22 changed loop variables*

Since that release every round gets a fresh copy. The old bug with goroutines and closures in loops is gone for modules that declare Go 1.22 or newer in go.mod.

---

## 5. A Cold Storage Report

Lavanya's program uses each loop form from this lesson. It needs Go 1.22 or newer because it ranges over an int and relies on per round variables.

```go
package main

import "fmt"

func main() {
	for i := 1; i <= 3; i++ {
		fmt.Println("Loading truck", i)
	}

	bags := []int{120, 95, 140, 88}
	total := 0
	for i, b := range bags {
		fmt.Printf("Day %d: %d bags\n", i+1, b)
		total += b
	}
	fmt.Println("Total bags:", total)

	for i := range 3 {
		fmt.Print("Shed ", i, " ")
	}
	fmt.Println()

	for _, r := range "Teja" {
		fmt.Print(string(r), "-")
	}
	fmt.Println()

	var printers []func()
	for i := range 3 {
		printers = append(printers, func() { fmt.Print(i, " ") })
	}
	for _, p := range printers {
		p()
	}
	fmt.Println()
}
```

Save it as chillies.go and run `go run chillies.go` to see this output.

```plaintext
Loading truck 1
Loading truck 2
Loading truck 3
Day 1: 120 bags
Day 2: 95 bags
Day 3: 140 bags
Day 4: 88 bags
Total bags: 443
Shed 0 Shed 1 Shed 2 
T-e-j-a-
0 1 2
```

1. The three part loop counts trucks from 1 to 3.
2. The range loop over bags adds 120 and 95 and 140 and 88 to get 443.
3. `range 3` gives 0 and 1 and 2.
4. Ranging over the string gives one rune per round.
5. Each closure captured its own i so they print 0 1 2.

Try these changes yourself.

- Add a fifth day to the bags list and check the total.
- Count trucks down from 3 to 1 with `i--`.
- Print only the index of each day by leaving out the value name.

---

## 6. Common Mistakes

These loop bugs are common in reviews.

- Using `<=` with `len(s)` and reading past the end of a slice.
- Changing the range copy `v` and expecting the slice to change.
- Expecting a map to range in the order keys were added.
- Forgetting that range over a string gives byte positions and not letter positions.

> **Golden Rule**
> 
> Prefer range when you walk a collection. Use the three part form when you need custom steps or bounds.

---

## 7. Interview Questions

Loop questions appear in every Go round.

| Question | Short answer |
|---|---|
| How many loop keywords does Go have? | One. for |
| What does range over a slice give? | The index and a copy of the element |
| Is map range order fixed? | No. It is random |
| What changed in Go 1.22 for loops? | Loop variables became per round and range over int was added |
| Can you modify a slice through the range value? | No. Use the index to write into the slice |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- for is the only loop keyword in Go.
- The three part form has init and condition and post.
- range walks slices and strings and maps and ints.
- The range value is a copy of the element.
- From Go 1.22 every round gets a fresh loop variable.

The next lesson **For as a While Loop** shows how the same keyword loops on a condition alone or forever.

