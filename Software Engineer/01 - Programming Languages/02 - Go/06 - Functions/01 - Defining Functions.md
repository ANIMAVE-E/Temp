# Defining Functions

*Go › Functions*

Source: https://algorithmxlr8.io/languages/go/module-6-functions/go-defining-functions

A function is a named block of code that takes inputs and can give back a result. Functions let you write a piece of logic once and use it in many places. In Go every function starts with the keyword `func` and declares the type of every parameter and result.

![pieces 1240 and rate 3.75 are copied into func batchCost which returns 4650.00](../images/go-defining-functions/overview.png)

*A function turns inputs into a result*

This lesson shows how to define functions with and without parameters and results. You will learn that Go copies arguments into a function and see the rules the compiler applies to every function.

---

## 1. Why Functions Matter

Copying the same lines in several places means fixing every copy when a rule changes.

### 1.1 A story from Hosur

> 💡 **Step by Step**
> 
> - Murali runs an auto parts unit in Hosur that ships bolts to car makers in boxes of fixed size.
> - The box count formula was pasted into the billing code and the dispatch code and the report.
> - When box sizes changed only two of the three copies were updated and a truck left short.
> - His developer Divya moved the formula into one function and every part of the program now calls it.

### 1.2 A machine on the shop floor

> 💡 **Think of It Like This**
> 
> Think of a cutting machine on the factory floor. Workers feed raw rods in one side and finished bolts come out the other. Nobody needs to know the gears inside to use it.
> 
> **A function is that machine. Parameters are the rods fed in. The return value is the finished bolt. The body is the gears hidden inside.**

---

## 2. Defining a Function

A definition has a signature and a body.

![A signature has the func keyword then the name then parameters then the result type followed by a body in braces that ends with return](../images/go-defining-functions/anatomy.png)

*The parts of a function definition*

```go
func boxesNeeded(pieces, perBox int) int {
	return (pieces + perBox - 1) / perBox
}
```

- Each parameter has a name and a type. Neighbours with the same type can share it as in `pieces, perBox int`.
- The result type comes after the brackets. Leave it out when the function returns nothing.
- `return` ends the function and hands back the value.
- A function with a result type must hand back a value on every path. Otherwise the build fails with `missing return`.
- Functions are declared at package level and can be called before or after their position in the file.

---

## 3. Calling a Function

Write the name and pass arguments in brackets in the same order as the parameters.

| Call | Meaning |
|---|---|
| printHeader() | No arguments and no result |
| batchCost(pieces, 3.75) | Two arguments and a float64 result |
| `label("Brake bolt", boxesNeeded(pieces, 50))` | A call used as an argument to another call |

Arguments must match the parameter types exactly. Go does not convert an int to a float64 on the way in.

---

## 4. Arguments Are Copied

Go passes every argument by value. The function gets its own copy and changes to that copy never reach the caller.

![main holds pieces 1240 and the value is copied into addScrap which changes its copy to 1225 but main still has 1240](../images/go-defining-functions/copy.png)

*Why a function cannot change the caller's variable*

To let a function change a caller's value you return the new value or pass a pointer. Pointers have their own module later in the course.

---

## 5. Rules Go Enforces

Go keeps functions simple on purpose.

- No default parameter values. Every argument must be passed.
- No overloading. Two functions with the same name in one package fail with redeclared in this block.
- Unused parameters are allowed but unused local variables are not.
- A capital first letter exports the function to other packages.

---

## 6. An Auto Parts Program

Divya's program defines five small functions and calls them from main. Any recent Go release can run it.

```go
package main

import "fmt"

func printHeader() {
	fmt.Println("Hosur Auto Parts: daily batch")
}

func batchCost(pieces int, rate float64) float64 {
	return float64(pieces) * rate
}

func boxesNeeded(pieces, perBox int) int {
	return (pieces + perBox - 1) / perBox
}

func addScrap(pieces int) {
	pieces = pieces - 15
	fmt.Println("Inside addScrap pieces is", pieces)
}

func label(part string, pieces int) string {
	return fmt.Sprintf("%s x %d", part, pieces)
}

func main() {
	printHeader()

	pieces := 1240
	cost := batchCost(pieces, 3.75)
	fmt.Printf("Cost of %d bolts: Rs %.2f\n", pieces, cost)
	fmt.Println("Boxes of 100:", boxesNeeded(pieces, 100))

	addScrap(pieces)
	fmt.Println("Back in main pieces is", pieces)

	fmt.Println(label("Brake bolt", boxesNeeded(pieces, 50)))
}
```

Save it as parts.go and run `go run parts.go` to see this output.

```plaintext
Hosur Auto Parts: daily batch
Cost of 1240 bolts: Rs 4650.00
Boxes of 100: 13
Inside addScrap pieces is 1225
Back in main pieces is 1240
Brake bolt x 25
```

1. `printHeader` takes nothing and returns nothing.
2. 1240 bolts at 3.75 rupees cost 4650 rupees.
3. 1240 bolts need 13 boxes of 100 because the formula rounds up.
4. `addScrap` changes its own copy to 1225 while main keeps 1240.
5. The result of `boxesNeeded(pieces, 50)` is 25 and goes straight into `label`.

Try these changes yourself.

- Make `addScrap` return the new count and store it in main.
- Call `batchCost(pieces, 4)` and check that the untyped 4 is accepted.
- Remove the return from `boxesNeeded` and read the error.

---

## 7. Common Mistakes

New Go developers hit these often.

- Expecting a function to change the caller's variable without a pointer.
- Writing two functions with the same name for different types.
- Forgetting a return statement on one branch of a condition.
- Writing long functions that do many jobs instead of small focused ones.

> **Golden Rule**
> 
> Keep each function small with one clear job and a name that says what it returns or does.

---

## 8. Interview Questions

Function basics come up in every Go interview.

| Question | Short answer |
|---|---|
| Does Go pass arguments by value or reference? | By value. The function gets a copy |
| Does Go support function overloading? | No. Names must be unique in a package |
| Are default parameters allowed? | No. Every argument must be passed |
| What error do you get without a return on a path? | missing return |
| How do you share one type across parameters? | Write it once after the last name as in a, b int |

---

## 9. Quick Revision

Keep these points in mind before moving on.

- func name(params) result { body } defines a function.
- Arguments are copied into parameters.
- Every path must return when a result type is declared.
- Go has no overloading and no default values.
- Small focused functions are the Go style.

The next lesson **Multiple Return Values** shows how one function can hand back a result and an error together.

