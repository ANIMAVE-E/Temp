# Packages and Imports

*Go › Introduction to Go*

Source: https://algorithmxlr8.io/languages/go/module-1-introduction-to-go/go-packages-and-imports

Every Go file belongs to a package and a package is simply a folder of Go files that are compiled together. Packages let you split a program into small parts with clear jobs. An import line lets one package use the names that another package shares.

![package main imports two packages from the same module and two packages from the standard library](../images/go-packages-and-imports/overview.png)

*One main package that imports local and standard packages*

This lesson covers the package clause and the rules for folders. You will learn every form of the import statement and the capital letter rule that decides what a package shares. You will also see why Go refuses import cycles.

---

## 1. Why Programs Are Split into Packages

A program that lives in one huge file is hard to read and hard to test. Packages give each idea its own home.

### 1.1 A story from Aurangabad

> 💡 **Step by Step**
> 
> - Sameer runs a guide service for tourists who visit the Ellora and Ajanta caves near Aurangabad.
> - His developer Pooja first wrote the ticket rules and guide badges and printing all inside main.go.
> - Every small change to ticket prices meant scrolling past badge code and print code.
> - She moved ticket rules into a tickets package and badge rules into a guides package and main shrank to a few lines.

### 1.2 A picture to remember

> 💡 **Think of It Like This**
> 
> Think of a government office with separate counters. The ticket counter sells tickets and the guide desk hands out badges. Visitors talk only to the window at each counter and never walk into the back room.
> 
> **Each package is a counter. Names that start with a capital letter are the window that visitors use. Small letter names are the back room that only staff of that counter can touch.**

---

## 2. Rules for Packages

A few simple rules cover nearly every situation.

- The first line of every Go file is `package name`.
- All files in one folder must use the same package name.
- By convention the package name matches the last part of the folder path.
- Package names are short single lower case words such as tickets or strconv.
- Only `package main` builds into a program and every other package is a library.

---

## 3. Forms of the Import Statement

An import names a package by its import path. Inside the file you then use the package name followed by a dot.

| Form | Example | Use |
|---|---|---|
| Single | import "fmt" | One package |
| Grouped | import ( "fmt" "os" ) | The normal style for several packages |
| Alias | import str "strings" | Rename a package when two names clash |
| Blank | import _ "image/png" | Run the package setup code only |
| Dot | import . "math" | Use names without a prefix. Avoid it in real code |

### 3.1 How gofmt groups imports

Inside a grouped import gofmt sorts paths in each block. Most teams keep standard library packages in the first block and module packages in a second block after a blank line.

### 3.2 Every import must be used

An unused import stops the build. A blank import written with `_` is the only way to import a package you never call.

---

## 4. What a Package Shares

Go has no public or private keywords. The first letter of a name decides who can see it.

![Inside package tickets Price is visible because it starts with a capital letter while half and indianFee stay hidden from package main](../images/go-packages-and-imports/visibility.png)

*The capital letter rule for sharing names*

A name that starts with a capital letter is exported and other packages can use it. A name that starts with a small letter stays inside its own package. Calling a hidden name gives a clear error.

```plaintext
./main.go:14:57: name half not exported by package tickets
```

The lesson on exported and unexported names later in the course covers this rule in more depth.

---

## 5. A Program with Three Packages

Pooja's caves tool is a module named example.com/caves. It has a main package and a tickets package and a guides package. Any recent Go release can build it.

This is tickets/tickets.go.

```go
package tickets

const indianFee = 40

func Price(adults, children int) int {
	return adults*indianFee + children*half()
}

func half() int {
	return indianFee / 2
}
```

This is guides/guides.go.

```go
package guides

import "strings"

func Badge(name string) string {
	return "Guide " + strings.ToUpper(name)
}
```

And this is main.go at the root of the module.

```go
package main

import (
	"fmt"
	str "strings"

	"example.com/caves/guides"
	"example.com/caves/tickets"
)

func main() {
	fmt.Println(guides.Badge("sameer"))
	fmt.Println("Family of 2 adults and 3 kids pays Rs", tickets.Price(2, 3))
	fmt.Println("School group of 30 kids pays Rs", tickets.Price(0, 30))
	fmt.Println(str.Repeat("-", 20))
}
```

Run `go run .` from the module folder to get this output.

```plaintext
Guide SAMEER
Family of 2 adults and 3 kids pays Rs 140
School group of 30 kids pays Rs 600
--------------------
```

1. The import block has standard packages first then the two module packages.
2. `str` is an alias so main writes `str.Repeat` instead of `strings.Repeat`.
3. `tickets.Price` charges 40 rupees per adult and half of that per child.
4. Two adults and three children pay 80 plus 60 which is 140.
5. guides imports strings on its own because each file lists the packages it uses.

Try these changes yourself.

- Change `indianFee` to 50 and predict both prices before running.
- Remove the alias and use `strings.Repeat` directly.
- Call `tickets.half()` from main and read the error.

---

## 6. Import Cycles Are Not Allowed

Package A may import package B but then B can never import A, directly or through other packages.

![main importing guides and tickets is allowed while guides and tickets importing each other forms a cycle that Go rejects](../images/go-packages-and-imports/cycle.png)

*A clean import tree next to a forbidden cycle*

When guides and tickets import each other the build stops with this message.

```plaintext
package example.com/caves
	imports example.com/caves/guides from main.go
	imports example.com/caves/tickets from cycle.go
	imports example.com/caves/guides from cycle.go: import cycle not allowed
```

The usual fix is to move the shared piece into a third small package that both can import.

---

## 7. Common Mistakes

These errors show up in almost every beginner project.

- Putting two different package names in the same folder.
- Writing the folder name in an import instead of the full module path.
- Naming a package util or common so it slowly collects unrelated code.
- Using a dot import and then losing track of where a name came from.

> **Golden Rule**
> 
> One folder holds one package and a capital first letter is the only way to share a name.

---

## 8. Interview Questions

Package questions appear in most Go interviews.

| Question | Short answer |
|---|---|
| How does Go decide if a name is public? | A capital first letter exports it |
| Can one folder hold two packages? | No. Every file in a folder uses one package name |
| Why use a blank import? | To run a package's setup code without calling it |
| Does Go allow import cycles? | No. The build fails with import cycle not allowed |
| When do you alias an import? | When two packages share a name or a name is long |

---

## 9. Quick Revision

Keep these points in mind before moving on.

- A package is a folder of files that share one package name.
- Imports use the full path and code uses the package name.
- Capital first letters export names and small letters keep them hidden.
- Aliases and blank imports are useful and dot imports are best avoided.
- Import cycles are rejected so shared code moves to a third package.

The next lesson **Comments and gofmt Style** shows how to document Go code and why every Go file looks the same.

