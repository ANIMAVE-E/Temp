# Internal Packages

*Go › Packages and Modules*

Source: https://algorithmxlr8.io/languages/go/module-14-packages-and-modules/go-internal-packages

Exported names make a package usable by anyone who can import it. Sometimes you want a package that every part of your own project can use but no outside project can. Go has a built in rule for that. Any package whose path contains a folder named `internal` can only be imported by code that sits next to or under the parent of that folder.

![Code inside the dairy module can import internal/rates while a different module trying to import it gets a use of internal package not allowed error](../images/go-internal-packages/overview.png)

*internal packages are shared inside a tree and hidden from everyone else*

This lesson explains the exact import rule and how it works for nested internal folders. You will see the real error message and a small dairy billing module that uses two internal packages. You will also learn when to choose internal over simply leaving names unexported.

---

## 1. The Problem

Anything you publish can become something you must support forever.

### 1.1 A story from Alwar

> 💡 **Step by Step**
> 
> - Vikram runs a milk collection centre in Alwar that bills about two hundred houses every month.
> - His developer Neha published the billing module so a sister centre could reuse it.
> - The sister centre imported a helper package for rate tables that Neha had meant only for her own code.
> - When Neha changed the helper the other centre's build broke and they asked her to undo it.
> - Neha moved the helper under an internal folder so outside modules could no longer import it.

> 💡 **Think of It Like This**
> 
> Think of the staff room at the back of a dairy shop. Everyone who works in that shop can walk in and use the kettle and the ledgers. A customer cannot walk in even though the room is in the same building.
> 
> **The shop is the folder that holds internal. The staff room is the internal package. Workers are packages inside that folder tree. Customers are packages from other trees or other modules.**

---

## 2. The Rule

The go command checks every import path that contains an internal element.

1. Find the folder that holds the internal folder. Call it the parent.
2. Code in the parent folder or anywhere below it may import the internal package.
3. Code anywhere else gets a build error even inside the same module.
4. The check happens at build time and needs no keyword in the code.

| Internal package | Who may import it |
|---|---|
| example.com/dairy/internal/rates | Anything under example.com/dairy |
| example.com/dairy/billing/internal/round | Only billing and folders below it |
| example.com/dairy/internal/rates from another module | Nobody. The build fails |

---

## 3. Nested internal Folders

An internal folder deep in the tree has a smaller circle of trust.

![billing.go may import billing/internal/round and internal/rates while main.go may import internal/rates but not billing/internal/round](../images/go-internal-packages/scope.png)

*Each internal folder is visible only inside the tree of its parent*

Here is the folder layout of the demo module.

```plaintext
dairy/
  go.mod
  main.go
  internal/
    rates/rates.go
  billing/
    billing.go
    internal/
      round/round.go
```

If main.go tries to import the rounding helper the build stops with this message.

```plaintext
package example.com/dairy
	main.go:7:2: use of internal package example.com/dairy/billing/internal/round not allowed
```

---

## 4. Full Demo Program

The dairy module bills houses by the millilitre and rounds each bill to the nearest five rupees. It needs Go 1.22 or newer as stated in go.mod. The shared rate table is internal to the whole module.

```go
package rates

var perLitre = map[string]int{"cow": 56, "buffalo": 68}

func PerLitre(kind string) int {
	return perLitre[kind]
}
```

The rounding helper is internal to billing only.

```go
package round

func ToFive(paise int) int {
	return (paise + 250) / 500 * 500
}
```

The billing package imports both.

```go
package billing

import (
	"fmt"

	"example.com/dairy/billing/internal/round"
	"example.com/dairy/internal/rates"
)

func Bill(name, kind string, millilitres int) string {
	paise := rates.PerLitre(kind) * millilitres / 10
	return fmt.Sprintf("%s: %d ml %s milk = Rs %d", name, millilitres, kind, round.ToFive(paise)/100)
}
```

main imports billing and the module wide rates package.

```go
package main

import (
	"fmt"

	"example.com/dairy/billing"
	"example.com/dairy/internal/rates"
)

func main() {
	fmt.Println("cow rate:", rates.PerLitre("cow"))
	fmt.Println(billing.Bill("House 12", "cow", 1500))
	fmt.Println(billing.Bill("House 31", "buffalo", 2500))
}
```

Run `go run .` from the dairy folder.

```plaintext
cow rate: 56
House 12: 1500 ml cow milk = Rs 85
House 31: 2500 ml buffalo milk = Rs 170
```

1. main may read the cow rate because internal/rates sits directly under the module root.
2. House 12 takes 1500 ml at 56 rupees a litre which is 8400 paise and rounds to 85 rupees.
3. House 31 takes 2500 ml of buffalo milk at 68 rupees which is exactly 170 rupees.
4. Only billing uses the rounding helper so a change to it can never break main or another module.

Try these changes yourself.

- Add a `report` package at the root and import internal/rates from it.
- Move `round` up to the root internal folder and import it from main.
- Create a second module next to dairy with a replace directive and try to import internal/rates.

---

## 5. internal or Unexported?

Both hide things but at different levels.

| Tool | Hides from | Use it when |
|---|---|---|
| Small first letter | Other packages | A detail belongs to one package only |
| internal folder | Code outside the parent tree | Several of your packages share a helper |

---

## 6. Common Mistakes

Watch for these when you lay out a module.

- Putting internal too deep so sibling packages that need it cannot reach it.
- Assuming internal hides code from people reading the source. It only blocks imports.
- Publishing every helper at the top level and then being stuck with it as public API.
- Spelling the folder Internal with a capital letter which the rule does not recognise.

> **Golden Rule**
> 
> Put helpers your own packages share under internal from day one. You can always make a package public later but you can rarely take one back.

---

## 7. Interview Questions

These test whether you have built a real multi package project.

| Question | Short answer |
|---|---|
| What does an internal folder do? | Limits imports to code under the folder that contains it |
| Who enforces the rule? | The go command at build time |
| Can another module import your internal package? | No. The build fails with use of internal package not allowed |
| How is it different from unexported names? | It hides whole packages from other trees instead of names from other packages |
| Why use it in a library? | To share helpers without making them public API |

---

## 8. Quick Revision

Five lines to remember.

- A path element named internal limits who can import that package.
- Allowed importers live in the parent folder of internal or below it.
- Nested internal folders have a smaller allowed tree.
- The build fails with a clear error when the rule is broken.
- Use internal for shared helpers you do not want to support as public API.

The next lesson **Go Workspaces** shows how to work on several modules together with a go.work file.

