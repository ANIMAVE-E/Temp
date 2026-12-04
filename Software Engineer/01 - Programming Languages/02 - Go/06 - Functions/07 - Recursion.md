# Recursion

*Go › Functions*

Source: https://algorithmxlr8.io/languages/go/module-6-functions/go-recursion

A recursive function is a function that calls itself. Each call works on a smaller piece of the problem until it reaches a case simple enough to answer directly. That simple case is called the base case and every recursive function must have one.

![factorial of n checks if n is at most 1 and returns 1 as the base case or returns n times factorial of n minus 1 which calls itself on a smaller problem](../images/go-recursion/overview.png)

*The two parts of every recursive function*

This lesson explains base and recursive cases and what happens on the call stack. You will walk a nested shipment with recursion and learn when a plain loop is the better choice.

---

## 1. Why Recursion Helps

Some data is nested inside itself. Folders hold folders and menus hold sub menus and crates hold boxes. Recursion follows that shape naturally.

### 1.1 A story from Kakinada

> 💡 **Step by Step**
> 
> - Ravi exports frozen prawns from Kakinada port in containers that hold pallets that hold boxes.
> - His weight tool used two nested loops and broke when a pallet arrived with boxes inside boxes.
> - Adding a third loop would break again for a fourth level.
> - His developer Sravani wrote one recursive function that adds a crate's weight and then calls itself on whatever is inside.

### 1.2 Nested steel tiffin

> 💡 **Think of It Like This**
> 
> Think of a stack of steel tiffin boxes where each box may hold a smaller box. To count the food you open one box and note what is inside. If you find another box you repeat the same steps on it. You stop when a box holds no further box.
> 
> **Opening a box and repeating on the inner one is the recursive step. The box with nothing more inside is the base step. The same small set of steps handles any depth.**

---

## 2. Base Case and Recursive Case

Every recursive function has the same two parts.

```go
func factorial(n int) int {
	if n <= 1 {
		return 1
	}
	return n * factorial(n-1)
}
```

1. The base case answers without calling the function again. Here n of 1 or less returns 1.
2. The recursive case calls the function on a smaller input. Here n becomes n minus 1.
3. Each call must move closer to the base case or the calls never stop.

---

## 3. What Happens on the Call Stack

Each call gets its own frame with its own copy of n. Frames pile up until the base case returns and then unwind one by one.

![factorial 4 calls 3 then 2 then 1 which returns 1 and the results come back up as 2 then 6 then 24](../images/go-recursion/stack.png)

*Calls going down and results coming back up*

- Go goroutine stacks start small and grow as needed so deep recursion usually works.
- There is still a limit. A function with no base case ends in a fatal stack overflow.
- Go does not optimise tail calls. A loop uses less memory than deep recursion.

```plaintext
runtime: goroutine stack exceeds 1000000000-byte limit
fatal error: stack overflow
```

---

## 4. Walking Nested Data

Recursion shines when data has the same shape at every level.

![A container holds pallet 1 and pallet 2 and pallet 1 holds box a and box b and totalKilos adds every level to 47 kg](../images/go-recursion/tree.png)

*A shipment nested several levels deep*

```go
func totalKilos(c crate) int {
	sum := c.prawns
	for _, child := range c.inside {
		sum += totalKilos(child)
	}
	return sum
}
```

A crate with an empty inside list is the base case because the loop runs zero times.

---

## 5. A Shipment Program

Sravani's program uses four recursive functions. It uses a small struct type that a later module covers. Any recent Go release can run it.

```go
package main

import "fmt"

type crate struct {
	label  string
	prawns int
	inside []crate
}

func factorial(n int) int {
	if n <= 1 {
		return 1
	}
	return n * factorial(n-1)
}

func digitSum(n int) int {
	if n < 10 {
		return n
	}
	return n%10 + digitSum(n/10)
}

func totalKilos(c crate) int {
	sum := c.prawns
	for _, child := range c.inside {
		sum += totalKilos(child)
	}
	return sum
}

func countdown(n int) {
	if n == 0 {
		fmt.Println("Ship leaves")
		return
	}
	fmt.Println("Loading crate", n)
	countdown(n - 1)
}

func main() {
	fmt.Println("4! =", factorial(4))
	fmt.Println("digit sum of 98765 =", digitSum(98765))

	shipment := crate{"container", 0, []crate{
		{"pallet 1", 20, []crate{{"box a", 5, nil}, {"box b", 7, nil}}},
		{"pallet 2", 15, nil},
	}}
	fmt.Println("total kilos:", totalKilos(shipment))

	countdown(3)
}
```

Save it as crates.go and run `go run crates.go` to see this output.

```plaintext
4! = 24
digit sum of 98765 = 35
total kilos: 47
Loading crate 3
Loading crate 2
Loading crate 1
Ship leaves
```

1. 4 times 3 times 2 times 1 gives 24.
2. digitSum peels off the last digit each call so 9 and 8 and 7 and 6 and 5 add to 35.
3. totalKilos adds 20 and 5 and 7 and 15 for a total of 47.
4. countdown prints before the recursive call so lines appear from 3 down to 1.

Try these changes yourself.

- Move the print in countdown after the recursive call and see the order flip.
- Add a box inside box a and check that totalKilos still works.
- Write a loop version of factorial and compare it with the recursive one.

---

## 6. Common Mistakes

Recursion bugs usually crash the program.

- Forgetting the base case or never reaching it.
- Calling the function with the same input instead of a smaller one.
- Using naive recursion for Fibonacci and repeating the same work again and again.
- Recursing a million levels deep where a loop would be simpler and safer.

> **Golden Rule**
> 
> Write the base case first. Then make sure every recursive call moves closer to it.

---

## 7. Interview Questions

Recursion is a staple of coding interviews.

| Question | Short answer |
|---|---|
| What is a base case? | The input the function answers without calling itself |
| What happens without a base case? | The calls never stop and Go dies with a stack overflow |
| Does Go optimise tail calls? | No. Deep recursion keeps every frame |
| Why is naive Fibonacci slow? | It solves the same smaller cases many times |
| When is recursion a good fit? | For nested data such as trees and folders |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- A recursive function calls itself on a smaller input.
- The base case stops the calls.
- Each call has its own stack frame and its own variables.
- Go stacks grow but a missing base case still overflows.
- Use recursion for nested data and loops for simple counting.

The next lesson **The defer Statement** shows how to schedule cleanup code that runs when a function returns.

