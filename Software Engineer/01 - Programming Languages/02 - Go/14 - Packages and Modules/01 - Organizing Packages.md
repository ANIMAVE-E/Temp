# Organizing Packages

*Go › Packages and Modules*

Source: https://algorithmxlr8.io/languages/go/module-14-packages-and-modules/go-organizing-packages

A small Go program fits in one main.go file. Once it grows past a few hundred lines you want to split it into packages so each part has one job and its own name. Go makes this simple because a package is just a folder of .go files that share the same package line.

![A module named example.com/clinic holds main.go and the schedule and patient folders where main imports both and schedule imports patient](../images/go-organizing-packages/overview.png)

*A small module split into three packages*

This lesson shows how to decide where code should live and how folders map to import paths. You will learn naming rules that Go developers follow and why the compiler rejects import cycles. The demo is a clinic appointment program split into three packages.

---

## 1. The Problem

One giant file works for a weekend project and then becomes a burden.

### 1.1 A story from Vellore

> 💡 **Step by Step**
> 
> - Karthik runs a small eye clinic in Vellore and keeps appointments in a Go program his nephew wrote.
> - The program lived in one 1,800 line main.go file with patients and slots and printing all mixed together.
> - His developer Nithya could not change the slot logic without scrolling past patient code every time.
> - She moved patients into one package and the day schedule into another and each file became short enough to read in one sitting.

> 💡 **Think of It Like This**
> 
> Think of a large kirana store. Rice and dal sit in one aisle and soaps in another and the billing counter is at the front. The shopkeeper never mixes them just because they all belong to the same shop.
> 
> **The shop is the module. Each aisle is a package with one kind of item. The billing counter is package main which pulls items from the aisles. Aisle names on the boards are the import paths.**

---

## 2. Folders and Import Paths

Go ties packages to folders with a few fixed rules.

```plaintext
clinic/
  go.mod
  main.go
  patient/
    patient.go
  schedule/
    schedule.go
```

1. Every .go file in one folder must declare the same package name.
2. The import path is the module path from go.mod followed by the folder path.
3. So the folder patient becomes `example.com/clinic/patient` in import lines.
4. The package name is usually the last part of that path and code refers to it as `patient.New`.
5. Only package main with a main function builds into a program.

---

## 3. Deciding What Goes Where

Good package boundaries follow what the code does and not what kind of code it is.

| Prefer | Avoid |
|---|---|
| patient and schedule and billing | models and helpers and utils |
| Short lower case single words | MixedCase or snake_case names |
| Names that read well as patient.New | Stutter like patient.PatientNew |
| Small packages with one purpose | One package per type or per file |
| main kept thin with only wiring | Business rules written inside main |

### 3.1 Naming

Package names are short and lower case with no extra symbols. Callers always write the package name before each identifier. That is why a function called `New` inside package patient reads clearly as `patient.New`.

### 3.2 A common layout

Larger projects often keep each runnable program in its own folder under `cmd/` such as `cmd/clinic` and `cmd/report`. Shared packages sit at the root or in clearly named folders. Start flat and add folders only when a real need appears.

---

## 4. Dependency Direction

Imports must form a one way graph. The compiler refuses any loop.

![On the left main imports schedule which imports patient in one direction while on the right schedule and patient import each other and the compiler reports an import cycle](../images/go-organizing-packages/cycle.png)

*Imports must point one way with no loops*

If patient tried to import schedule while schedule already imports patient the build fails with this message.

```plaintext
package example.com/clinic
	imports example.com/clinic/patient from main.go
	imports example.com/clinic/schedule from patient.go
	imports example.com/clinic/patient from schedule.go: import cycle not allowed
```

The usual fix is to move the shared piece into a lower package that both can import. Low level packages such as patient should know nothing about the higher ones that use them.

---

## 5. Full Demo Program

The clinic module has three packages. It needs Go 1.22 or newer because of the go line in go.mod. Here is the patient package.

```go
package patient

import "fmt"

type Patient struct {
	ID   int
	Name string
}

func New(id int, name string) Patient {
	return Patient{ID: id, Name: name}
}

func (p Patient) Label() string {
	return fmt.Sprintf("P%03d %s", p.ID, p.Name)
}
```

The schedule package imports patient by its full path.

```go
package schedule

import (
	"fmt"

	"example.com/clinic/patient"
)

type Slot struct {
	Time    string
	Patient patient.Patient
}

type Day struct {
	slots []Slot
}

func (d *Day) Book(time string, p patient.Patient) {
	d.slots = append(d.slots, Slot{Time: time, Patient: p})
}

func (d *Day) Print() {
	for _, s := range d.slots {
		fmt.Println(s.Time, s.Patient.Label())
	}
	fmt.Println("total:", len(d.slots))
}
```

And main only wires the two together.

```go
package main

import (
	"example.com/clinic/patient"
	"example.com/clinic/schedule"
)

func main() {
	var day schedule.Day
	day.Book("09:00", patient.New(7, "Anbu"))
	day.Book("09:30", patient.New(12, "Revti"))
	day.Book("10:00", patient.New(31, "Jose"))
	day.Print()
}
```

From the clinic folder run `go run .` to build all packages and run main.

```plaintext
09:00 P007 Anbu
09:30 P012 Revti
10:00 P031 Jose
total: 3
```

1. go.mod names the module `example.com/clinic` which is the root of every import path.
2. `patient.New` builds a value and `Label` formats the id with three digits.
3. `schedule.Day` stores slots and imports patient but patient imports nothing from the project.
4. main creates a day and books three slots and then prints them in booking order.

Try these changes yourself.

- Add a billing package that imports patient and prints a fee for each visit.
- Make patient import schedule and read the cycle error yourself.
- Move main.go into `cmd/clinic` and run it with `go run ./cmd/clinic`.

---

## 6. Common Mistakes

These slow teams down as a codebase grows.

- Creating catch all packages named utils or common that every other package imports.
- Splitting too early into dozens of tiny packages with one function each.
- Putting business rules in package main where tests and other programs cannot reuse them.
- Letting a low level package import a high level one and then fighting cycles.

> **Golden Rule**
> 
> Name packages after what they provide and keep imports flowing in one direction from main down to the simplest packages.

---

## 7. Interview Questions

Project layout questions are common for backend roles.

| Question | Short answer |
|---|---|
| How does Go map packages to folders? | One folder holds one package and all its files share the package name |
| What is an import path made of? | The module path from go.mod plus the folder path |
| Why avoid a utils package? | It has no clear purpose and becomes a dumping ground |
| Does Go allow import cycles? | No. The compiler rejects them |
| What is the cmd folder used for? | Holding one folder per runnable program |

---

## 8. Quick Revision

Remember these points about structure.

- A package is a folder of .go files with the same package line.
- Import paths start with the module path written in go.mod.
- Name packages with short lower case words that describe what they provide.
- Keep main thin and put real logic in importable packages.
- Imports must never form a loop.

The next lesson **Exported and Unexported Names** explains how a capital letter decides what other packages can see.

