# Comments and gofmt Style

*Go › Introduction to Go*

Source: https://algorithmxlr8.io/languages/go/module-1-introduction-to-go/go-comments-and-gofmt-style

Go code is meant to be read far more often than it is written. Two habits make that easy. Short comments explain why the code exists and the gofmt tool lays out every file in exactly the same way.

![Doc comments and messy code go through gofmt and go doc so the team reads clear docs and one standard layout](../images/go-comments-and-gofmt-style/overview.png)

*How comments and gofmt help the reader*

This lesson shows both kinds of comment and the rules for doc comments that tools turn into documentation. You will see gofmt clean a messy file and learn the commands that teams run before every commit.

---

## 1. Why Style Matters in Go

On many teams people argue about tabs and braces and line breaks. Go settled those questions on day one with a tool.

### 1.1 A story from Bareilly

> 💡 **Step by Step**
> 
> - Imran runs a zari embroidery workshop in Bareilly and has a small Go tool that prices border work.
> - Two freelancers edited the code and each one used a different spacing style.
> - His new developer Kavita could not tell real changes from spacing changes in the review.
> - She turned on format on save for both freelancers and added doc comments to every exported name. Reviews dropped from an hour to ten minutes.

### 1.2 One layout for everyone

> 💡 **Think of It Like This**
> 
> Think of the railway timetable printed at every station. Each station uses the same columns in the same order. A traveller from Bareilly can read the board in Chennai without any help.
> 
> **gofmt is the timetable format. Every Go file uses the same columns of tabs and spacing. Doc comments are the notes under each train that explain what it does.**

---

## 2. Two Kinds of Comment

Go has line comments and block comments just like C.

| Kind | Syntax | Typical use |
|---|---|---|
| Line comment | // text | Almost every comment including doc comments |
| Block comment | /* text */ | Disabling a chunk of code or a long note |

Comments are ignored by the compiler. They exist only for the people who read the code.

### 2.1 Doc comments

A comment placed directly above a package or a type or a function or a constant is a doc comment. Tools attach it to that name and show it as documentation.

- Start the comment with the name it describes such as Border returns.
- Write full sentences that end with a full stop.
- Put the package comment above the package line and start it with Package and the name.
- Comment every exported name. Hidden names need comments only when the reason is not obvious.

---

## 3. A Package with Doc Comments

Kavita's pricing module is named example.com/zari and has one library package and a main package. Any recent Go release can run it.

This is zari/zari.go with doc comments on the package and the constant and the function.

```go
// Package zari prices hand embroidered zari work for a small workshop.
package zari

// PerMetre is the charge in rupees for one metre of plain border.
const PerMetre = 120

// Border returns the price of a border of the given length in metres.
// Heavy work with sequins costs double the plain rate.
func Border(metres int, heavy bool) int {
	price := metres * PerMetre
	if heavy {
		price *= 2
	}
	return price
}
```

This is main.go which also shows a block comment and a trailing line comment.

```go
package main

import (
	"fmt"

	"example.com/zari/zari"
)

func main() {
	/*
		Two orders came in today.
		The second one has sequins.
	*/
	fmt.Println("Saree border 3 m:", zari.Border(3, false))
	fmt.Println("Shawl border 5 m:", zari.Border(5, true)) // heavy work
}
```

Run `go run .` and you get this output.

```plaintext
Saree border 3 m: 360
Shawl border 5 m: 1200
```

1. Three metres of plain border cost 3 times 120 which is 360.
2. Five metres of heavy border cost 600 and the heavy flag doubles it to 1200.
3. The block comment and the trailing comment change nothing in the output.

### 3.1 Reading the docs with go doc

Run `go doc ./zari Border` from the module folder.

```plaintext
package zari // import "example.com/zari/zari"

func Border(metres int, heavy bool) int
    Border returns the price of a border of the given length in metres. Heavy
    work with sequins costs double the plain rate.
```

![A comment above func Border is attached to the name and shown by go doc in the terminal and on pkg.go.dev](../images/go-comments-and-gofmt-style/docflow.png)

*Where a doc comment ends up*

Try these changes yourself.

- Run `go doc ./zari` to see the package comment and every exported name.
- Add a constant for silk thread with its own doc comment and read it back with go doc.
- Move the Border comment one line up with a blank line in between and see go doc lose it.

---

## 4. How gofmt Works

gofmt does not edit text with search and replace. It reads the code into a syntax tree and prints it back with fixed rules.

![gofmt parses a messy file into a syntax tree and prints it back with tabs and aligned spacing then writes it with the w flag](../images/go-comments-and-gofmt-style/gofmt.png)

*What gofmt does to a file*

Here is a file written in a hurry.

```go
package main
import "fmt"
func main(){
rate:=120
    metres :=3
fmt.Println("Total:",rate*metres)
}
```

Running `gofmt messy.go` prints the cleaned version.

```go
package main

import "fmt"

func main() {
	rate := 120
	metres := 3
	fmt.Println("Total:", rate*metres)
}
```

| Command | What it does |
|---|---|
| gofmt file.go | Prints the formatted file to the screen |
| gofmt -l . | Lists files that are not formatted |
| gofmt -d file.go | Shows the changes as a diff |
| gofmt -w file.go | Writes the formatted code back to the file |
| go fmt ./... | Runs gofmt -l -w on every package in the module |

gofmt uses tabs for indentation and spaces for alignment. It also lines up trailing comments and struct fields into neat columns. Many teams also use goimports which formats the file and adds or removes import lines.

---

## 5. Common Mistakes

These habits make Go code harder to read.

- Writing comments that repeat the code such as adding one to the count.
- Starting a doc comment with This function instead of the function name.
- Leaving a blank line between a doc comment and its function so tools ignore it.
- Committing code that gofmt -l still lists.

> **Golden Rule**
> 
> Turn on format on save in your editor and write a doc comment for every exported name. That covers most of Go style.

---

## 6. Interview Questions

Style questions show how well you know Go culture.

| Question | Short answer |
|---|---|
| What is gofmt? | The standard formatter that prints Go code in one fixed layout |
| Tabs or spaces in Go? | Tabs for indentation and spaces for alignment |
| How should a doc comment start? | With the name of the thing it describes |
| Where does a package comment go? | Directly above the package line |
| How do you find unformatted files in CI? | Run gofmt -l and fail if it prints anything |

---

## 7. Quick Revision

Keep these points in mind before moving on.

- Go has // line comments and /* */ block comments.
- A doc comment sits right above a name and starts with that name.
- go doc and pkg.go.dev turn doc comments into documentation.
- gofmt rebuilds each file from its syntax tree with tabs and aligned columns.
- gofmt -l lists unformatted files and gofmt -w fixes them.

This completes Module 1. The next lesson **Declaring Variables with var** starts Module 2 and shows how Go stores values in named variables.

