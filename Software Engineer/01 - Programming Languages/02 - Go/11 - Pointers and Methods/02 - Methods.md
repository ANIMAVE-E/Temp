# Methods

*Go › Pointers and Methods*

Source: https://algorithmxlr8.io/languages/go/module-11-pointers-and-methods/go-methods

A method is a function with a receiver. The receiver ties the function to a type so you call it with a dot as in `sunil.Badge()`. Go has no classes yet methods give your types behaviour in a clear and simple way.

![The method Category with a Wrestler receiver belongs to Wrestler and called on sunil returns middle while on monika it returns light](../images/go-methods/overview.png)

*A receiver attaches a function to a type*

This lesson shows how to declare methods on structs and on simple named types. You will see how a method call works under the hood. You will also meet method values and method expressions which turn methods into ordinary function values.

---

## 1. Why Methods

Loose helper functions get hard to find as a program grows.

### 1.1 A story from Rohtak

> 💡 **Step by Step**
> 
> - Sunil runs a wrestling akhada in Rohtak and keeps records of every wrestler.
> - His code had helper functions such as category and winRate and badge scattered across three files.
> - New coaches could not tell which helpers worked on which data.
> - Monika turned them into methods on `Wrestler` and the editor now lists them after a dot.

### 1.2 Buttons on a machine

> 💡 **Think of It Like This**
> 
> A weighing machine at the akhada has its own buttons for kilograms and pounds. You do not carry a separate calculator to convert its reading. The buttons belong to the machine and work on whatever is on the scale.
> 
> **The machine is the type. Its buttons are methods. The wrestler standing on the scale is the receiver value. Pressing a button is calling the method with a dot.**

---

## 2. Declaring a Method

Put the receiver in brackets between `func` and the method name.

```go
func (w Wrestler) Category() string {
	if w.Weight < 65 {
		return "light"
	}
	return "heavy"
}
```

Inside the method the receiver `w` works like a normal parameter. By convention its name is one or two letters taken from the type name. Do not use names like this or self.

| Rule | Detail |
|---|---|
| Where the type lives | Methods must be declared in the same package as the type |
| Which types | Any named type you define such as a struct or `type Kg float64` |
| Built in types | You cannot add methods to int or string directly |
| Names | Two methods on one type cannot share a name |
| Visibility | A capital first letter exports the method |

---

## 3. How a Call Works

A method call is just a function call with the receiver as the first argument.

![sunil.Badge is rewritten to Wrestler.Badge with sunil as the first argument and the receiver is copied before Badge calls Category and WinRate](../images/go-methods/call.png)

*The receiver becomes the first argument*

With a value receiver the method gets a copy of the struct. It can read every field but changes stay inside the method. The next lesson shows pointer receivers which can change the original.

---

## 4. Method Values and Expressions

Methods can be treated as values.

- `badge := sunil.Badge` is a method value. The receiver is bound so `badge()` needs no arguments.
- `rate := Wrestler.WinRate` is a method expression. It becomes a function that takes the receiver as its first argument.
- Both are handy when passing behaviour to another function such as a sorter or a callback.

Methods on simple named types are common too. `type Kg float64` with a `Pounds` method makes unit conversions read naturally as `sunil.Weight.Pounds()`.

---

## 5. Full Demo Program

This program prints badges for wrestlers. It runs on any recent Go version.

```go
package main

import (
	"fmt"
	"strings"
)

type Kg float64

func (k Kg) Pounds() float64 {
	return float64(k) * 2.20462
}

type Wrestler struct {
	Name   string
	Weight Kg
	Wins   int
	Bouts  int
}

func (w Wrestler) Category() string {
	switch {
	case w.Weight < 65:
		return "light"
	case w.Weight < 86:
		return "middle"
	default:
		return "heavy"
	}
}

func (w Wrestler) WinRate() float64 {
	if w.Bouts == 0 {
		return 0
	}
	return float64(w.Wins) * 100 / float64(w.Bouts)
}

func (w Wrestler) Badge() string {
	return fmt.Sprintf("%s [%s] %.0f%%", strings.ToUpper(w.Name), w.Category(), w.WinRate())
}

func main() {
	sunil := Wrestler{Name: "Sunil", Weight: 74, Wins: 18, Bouts: 24}
	fmt.Println(sunil.Badge())
	fmt.Printf("weight in pounds: %.1f\n", sunil.Weight.Pounds())

	squad := []Wrestler{
		sunil,
		{Name: "Monika", Weight: 62, Wins: 9, Bouts: 10},
		{Name: "Deepender", Weight: 97, Wins: 0, Bouts: 0},
	}
	for _, w := range squad {
		fmt.Println(w.Badge())
	}

	badge := sunil.Badge
	fmt.Println("method value:", badge())

	rate := Wrestler.WinRate
	fmt.Printf("method expression: %.1f\n", rate(squad[1]))
}
```

Save it as akhada.go and run `go run akhada.go` to see this output.

```plaintext
SUNIL [middle] 75%
weight in pounds: 163.1
SUNIL [middle] 75%
MONIKA [light] 90%
DEEPENDER [heavy] 0%
method value: SUNIL [middle] 75%
method expression: 90.0
```

1. `Badge` calls two other methods on the same receiver to build its text.
2. `Weight` has type Kg so it has its own `Pounds` method.
3. Each wrestler in the slice gets a category from its own weight.
4. WinRate guards against zero bouts so the new wrestler shows 0 percent.
5. The method value and the method expression give the same results as normal calls.

Try these changes yourself.

- Add a `Losses` method that returns bouts minus wins.
- Try to declare `func (n int) Double() int` and read the error.
- Pass `Wrestler.Badge` to a function that takes `func(Wrestler) string`.

---

## 6. Common Mistakes

These come up when moving from classes to Go methods.

- Naming the receiver this or self instead of a short type letter.
- Trying to add methods to a type from another package.
- Changing fields in a value receiver method and expecting the change to last.
- Writing helper functions where a method would group behaviour with its data.

> **Golden Rule**
> 
> A method is a function with a receiver. Keep receivers short and declare methods next to their type.

---

## 7. Interview Questions

Method basics are asked early in Go rounds.

| Question | Short answer |
|---|---|
| What is a receiver? | The value a method is called on written before the method name |
| Can you add methods to int? | No. Define a named type such as type Kg float64 |
| What is a method value? | A method bound to a receiver and stored as a function |
| What is a method expression? | Type.Method used as a function taking the receiver first |
| Can methods live in another package from the type? | No. Same package only |

---

## 8. Quick Revision

Five method facts.

- A method is declared with a receiver between func and the name.
- Methods can be added to any named type in the same package.
- A call passes the receiver like a first argument.
- Value receivers get a copy of the value.
- Method values bind a receiver and method expressions take it as an argument.

The next lesson **Value versus Pointer Receivers** shows when a method should take a pointer so it can change its value.

