# The init Function

*Go › Packages and Modules*

Source: https://algorithmxlr8.io/languages/go/module-14-packages-and-modules/go-the-init-function

Some setup has to happen before any of your code runs. A package might need to fill a lookup table or register itself with another package or check that its configuration makes sense. Go gives every package a special function named `init` for that job and runs it automatically.

![When the program starts imported packages are set up then package level variables are set and then init functions run and only then does main run](../images/go-the-init-function/overview.png)

*Where init fits in program startup*

This lesson explains when init runs and in what order across files and packages. You will learn the rules that make init special and the blank import that exists only to trigger it. You will also see why many teams keep init small or avoid it.

---

## 1. The Problem

Some values cannot be written as a simple expression on one line.

### 1.1 A story from Warangal

> 💡 **Step by Step**
> 
> - Raghav sells handloom sarees from Warangal through a small online catalogue.
> - His price table was filled inside main and a second package read it during a test before main had ever run.
> - The test saw an empty table and reported every saree as free.
> - His developer Swathi moved the filling into an init function inside the rates package so the table is ready before anyone can use it.

> 💡 **Think of It Like This**
> 
> Think of a shop that opens at ten in the morning. Before the shutter goes up the staff switch on the lights and fill the shelves and count the cash box. Customers never see this work but it is always done before they walk in.
> 
> **Opening the shutter is main. The morning routine is init. Each department in a big store does its own routine first which is how imported packages run their init before yours.**

---

## 2. Rules of init

The function looks ordinary but follows its own rules.

```go
func init() {
	prices["cotton saree"] = 1200
}
```

| Rule | Detail |
|---|---|
| Signature | No parameters and no results |
| How many | Any number per file and per package |
| Who calls it | Only the runtime. Your code cannot call init |
| When | After package variables are set and before main |
| How often | Exactly once per package even if imported many times |

---

## 3. Order of Initialization

Go follows a fixed order so startup is predictable.

1. Imported packages are initialized first so a package never sees a dependency that is half ready.
2. Inside one package all package level variables are set first in dependency order.
3. Then the init functions run in the order the files are given to the compiler which the go tool sorts by file name.
4. Within one file several init functions run from top to bottom.
5. Once every package is ready `main` starts.

![Package rates sets gst and runs its two init functions first and only after that package main sets shop and runs its init and then main starts](../images/go-the-init-function/order.png)

*Dependencies finish their setup before the importing package starts*

---

## 4. Blank Imports

Sometimes you import a package only for what its init does.

```go
import _ "image/png"
```

The blank identifier tells the compiler you will not use any name from the package. Its init still runs and in this case registers the PNG decoder with the image package. Database drivers often work the same way and register themselves with `database/sql`.

---

## 5. Full Demo Program

The textiles module has a rates package with two init functions and a main package with one. It needs Go 1.22 or newer as written in go.mod.

```go
package rates

import "fmt"

var gst = loadGST()

var prices = map[string]int{}

func loadGST() int {
	fmt.Println("rates: package variable gst set")
	return 5
}

func init() {
	fmt.Println("rates: first init fills prices")
	prices["cotton saree"] = 1200
	prices["silk saree"] = 4800
}

func init() {
	fmt.Println("rates: second init checks prices")
	if len(prices) == 0 {
		panic("no prices loaded")
	}
}

func WithTax(item string) int {
	return prices[item] * (100 + gst) / 100
}
```

main imports rates and has its own setup.

```go
package main

import (
	"fmt"

	"example.com/textiles/rates"
)

var shop = setShop()

func setShop() string {
	fmt.Println("main: package variable shop set")
	return "Warangal Weaves"
}

func init() {
	fmt.Println("main: init runs")
}

func main() {
	fmt.Println("main: main starts for", shop)
	fmt.Println("cotton saree with tax:", rates.WithTax("cotton saree"))
	fmt.Println("silk saree with tax:", rates.WithTax("silk saree"))
}
```

Run `go run .` from the module folder.

```plaintext
rates: package variable gst set
rates: first init fills prices
rates: second init checks prices
main: package variable shop set
main: init runs
main: main starts for Warangal Weaves
cotton saree with tax: 1260
silk saree with tax: 5040
```

1. rates is a dependency of main so all of its setup prints first.
2. Inside rates the variable `gst` is set before either init runs.
3. The two init functions run top to bottom and the second one checks the work of the first.
4. Only then does main set `shop` and run its own init.
5. main finally starts and the prices with five percent tax are 1260 and 5040.

Try these changes yourself.

- Comment out the first init body and watch the second init panic before main runs.
- Try calling `init()` from main and read the compile error.
- Add a file named `a_setup.go` to rates with its own init and see where its line appears.

---

## 6. Common Mistakes

init is easy to overuse because it runs without being asked.

- Doing slow work like network calls in init which delays every program and every test that imports the package.
- Depending on the order of init across files and then breaking it by renaming a file.
- Hiding configuration in init so readers cannot see where values come from.
- Reading flags in init before `flag.Parse` has run in main.

> **Golden Rule**
> 
> Keep init short and free of side effects that can fail. Prefer an explicit setup function that main calls when the work is heavy.

---

## 7. Interview Questions

Startup order is a favourite tricky question.

| Question | Short answer |
|---|---|
| When does init run? | After package variables are set and before main |
| Can a package have several init functions? | Yes. Even one file can have several |
| Can you call init yourself? | No. Only the runtime calls it |
| Which package initializes first? | Imported packages before the packages that import them |
| What is a blank import for? | Running a package init for its side effects such as registering a driver |

---

## 8. Quick Revision

Run through these once more.

- init takes no arguments and returns nothing.
- A package may have many init functions and each runs exactly once.
- Dependencies finish their setup before the packages that import them.
- Variables are set before init and init runs before main.
- A blank import runs a package init without using its names.

The next lesson **go.mod and go.sum** looks inside the two files that describe a module and its dependencies.

