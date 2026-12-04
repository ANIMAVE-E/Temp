# Declaring Variables with var

*Go › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/go/module-2-variables-and-data-types/go-declaring-variables-with-var

A variable is a named box in memory that holds one value of one type. Go creates variables with the `var` keyword. You give the box a name and a type and an optional starting value and the compiler makes sure only values of that type ever go inside.

![The statement var quintals int equals 18 makes the compiler reserve a memory slot with a name and a type and a value](../images/go-declaring-variables-with-var/overview.png)

*What a var declaration creates*

This lesson covers every form of the `var` statement. You will see var blocks and package level variables and the strict rules Go applies when a variable is never used or given the wrong type.

---

## 1. Why Programs Need Variables

A program that only prints fixed text cannot react to anything. Variables let it remember values and change them as work happens.

### 1.1 A story from Bathinda

> 💡 **Step by Step**
> 
> - Jaspreet runs a commission agent shop in the Bathinda grain market where farmers sell wheat by the quintal.
> - Every day he wrote each farmer's quintals and the rate on paper and multiplied by hand.
> - His son Navdeep wrote a Go program that keeps the rate in one variable and the quintals in another.
> - When the government rate changed he edited one line and every payment came out right.

### 1.2 Labelled jars

> 💡 **Think of It Like This**
> 
> Think of the steel jars in a kitchen with a label on each lid. The jar marked sugar holds only sugar. You can empty it and fill it again but you never pour salt into it.
> 
> **A variable is a labelled jar. The label is the name. The kind of food is the type. What is inside right now is the value and you can replace it any time with more of the same kind.**

---

## 2. The Three Forms of var

Every var statement has a name. You may then give a type or a value or both.

![var with type and value writes both while var with value lets the compiler infer the type and var with only a type starts at zero](../images/go-declaring-variables-with-var/forms.png)

*Three ways to write a var declaration*

| Form | Example | Result |
|---|---|---|
| Type and value | var bags int = 36 | bags is an int holding 36 |
| Value only | var quintals = 18 | Go infers int from 18 |
| Type only | var total int | total starts at 0 |

### 2.1 Type inference

When you give a value Go can work out the type. A whole number becomes int and a number with a decimal point becomes float64. Text in double quotes becomes string.

### 2.2 Starting values

A var with no value is never empty garbage. Go fills it with the zero value of its type such as 0 for numbers and false for bool and an empty string for text. A later lesson covers zero values in detail.

---

## 3. Declaring Several Variables

Go offers two neat ways to declare more than one variable.

### 3.1 Several names on one line

```go
var bags, loaders int = 36, 3
var name, age = "Navdeep", 24
```

The values are matched to the names from left to right. The second line even mixes types because each type is inferred.

### 3.2 A var block

```go
var (
	ratePerQuintal int     = 2425
	moisture       float64 = 12.5
	graded         bool
)
```

A block groups related variables. gofmt lines up the names and the types into tidy columns.

---

## 4. Package Level and Function Level

Where you write a var decides who can see it.

![Variables at package level are visible inside main while variables declared inside main cannot be seen by other functions](../images/go-declaring-variables-with-var/scope.png)

*Where a variable can be seen*

- A var outside every function belongs to the package and every function in that package can use it.
- A var inside a function exists only inside that function.
- Only var works at package level. The short `:=` form that you meet in the next lesson works only inside functions.
- Package level variables that nobody uses are allowed. Unused local variables are not.

---

## 5. A Grain Market Program

Navdeep's program uses every form of var. Any recent Go release can run it.

```go
package main

import "fmt"

var market = "Bathinda grain market"

var (
	ratePerQuintal int     = 2425
	moisture       float64 = 12.5
	graded         bool
)

func main() {
	var farmer string = "Navdeep"
	var quintals = 18
	var bags, loaders int = 36, 3

	fmt.Println(market)
	fmt.Println("Farmer:", farmer)
	fmt.Println("Quintals:", quintals, "Bags:", bags, "Loaders:", loaders)
	fmt.Println("Moisture:", moisture, "Graded:", graded)

	var total int
	total = quintals * ratePerQuintal
	fmt.Println("Payment:", total)

	graded = true
	quintals = quintals + 2
	fmt.Println("After grading:", graded, "Quintals:", quintals)
}
```

Save it as mandi.go and run `go run mandi.go` to see this output.

```plaintext
Bathinda grain market
Farmer: Navdeep
Quintals: 18 Bags: 36 Loaders: 3
Moisture: 12.5 Graded: false
Payment: 43650
After grading: true Quintals: 20
```

1. `market` is a package level string with an inferred type.
2. The var block sets the rate and moisture and leaves `graded` at its zero value `false`.
3. `var bags, loaders int = 36, 3` declares two ints on one line.
4. `total` starts at 0 and then receives 18 times 2425 which is 43650.
5. Plain `=` changes a variable that already exists so quintals becomes 20.

Try these changes yourself.

- Change `ratePerQuintal` to 2500 and predict the new payment.
- Declare a variable inside main and never use it. Read the error.
- Move `var farmer` outside main and check that the program still runs.

---

## 6. Errors the Compiler Catches

Go stops many mistakes before the program ever runs. These are the three you will see most.

```plaintext
u.go:4:6: declared and not used: bags
```

```plaintext
u.go:5:9: cannot use "forty" (untyped string constant) as int value in assignment
```

```plaintext
u.go:5:6: bags redeclared in this block
```

1. A local variable that is never read stops the build.
2. A value of the wrong type cannot go into a variable. An int stays an int forever.
3. The same name cannot be declared twice in one block.

---

## 7. Common Mistakes

These trip up people who come from Python or JavaScript.

- Writing the type before the name as in C. In Go the name comes first.
- Using `var` again to change a value. Use plain `=` after the first declaration.
- Expecting a variable to change type later. The type is fixed at declaration.
- Keeping many package level variables. They are shared by every function and make code harder to follow.

> **Golden Rule**
> 
> Declare a variable close to where you use it and let Go infer the type when the value makes it obvious.

---

## 8. Interview Questions

These checks appear in many Go screening rounds.

| Question | Short answer |
|---|---|
| What does var x int hold before assignment? | The zero value 0 |
| Can a Go variable change its type? | No. The type is fixed when it is declared |
| Is an unused local variable an error? | Yes. The build fails with declared and not used |
| Is an unused package level variable an error? | No. Only unused locals are rejected |
| Which form works outside functions? | Only var. The short form works only inside functions |

---

## 9. Quick Revision

Keep these points in mind before moving on.

- var name type = value declares a variable with a fixed type.
- Leave out the type and Go infers it from the value.
- Leave out the value and the variable starts at its zero value.
- var blocks group related variables and work at package level.
- Unused locals and wrong types are compile errors.

The next lesson **Short Variable Declaration** shows the compact `:=` form that Go programmers use inside functions every day.

