# Your First Go Program

*Go › Introduction to Go*

Source: https://algorithmxlr8.io/languages/go/module-1-introduction-to-go/go-your-first-go-program

Every Go programmer starts with the same tiny program that prints one line. It looks simple but each of its five lines has a job. Once you know those jobs you can read the start of any Go file in the world.

![A hello.go file has package main then import fmt then func main which calls fmt.Println and go run shows the line on screen](../images/go-your-first-go-program/overview.png)

*The parts of a first Go program*

This lesson explains each line of a hello program and shows how `go run` turns it into output. You will then build a small shop receipt with a helper function and learn to read the most common compiler errors.

---

## 1. A Real Need for a First Program

A first program is not about printing text. It proves that your tools work and teaches the shape of every Go file.

### 1.1 A story from Aligarh

> 💡 **Step by Step**
> 
> - Usman makes padlocks in Aligarh and sells them to hardware stores across the state.
> - His niece Tanvi is learning Go and offers to print simple receipts for his counter.
> - She starts with a five line program that prints one greeting.
> - By the evening the same shape grows into a receipt that adds up padlocks and door locks.

### 1.2 The shape of every Go file

> 💡 **Think of It Like This**
> 
> Think of a letter you post from the Aligarh head post office. The envelope carries the name of the person who should get it. The stamp says what service it uses. The letter inside starts with a greeting and then gets to the point.
> 
> **The package line is the envelope that says what kind of file this is. The import lines are the stamps for each service you use. The main function is the letter itself and it is where the reading starts.**

---

## 2. The Hello Program Line by Line

Here is the complete program. Save it in a file named hello.go.

```go
package main

import "fmt"

func main() {
	fmt.Println("Hello from Aligarh")
}
```

Run `go run hello.go` in the same folder and you get this output.

```plaintext
Hello from Aligarh
```

| Line | What it does |
|---|---|
| package main | Marks the file as part of a program you can run |
| import "fmt" | Brings in the standard package for formatted printing |
| func main() | Declares the function where the program starts |
| { ... } | Holds the statements that run in order |
| fmt.Println(...) | Prints its arguments with spaces and a newline |

### 2.1 Why package main is special

Go groups code into packages. Only a package named main can become a program. Any other name builds a library that other code imports.

### 2.2 Why main has no arguments

The main function takes nothing and gives back nothing. Go starts the program by calling it and the program ends when it finishes. Command line arguments come from a separate package that a later lesson covers.

### 2.3 Calling a function from a package

You write the package name then a dot then the function name. Println starts with a capital letter because only capitalised names can be used from outside a package.

---

## 3. What go run Does

The command `go run` hides two steps behind one.

![go run sends the file to the compiler which either builds a binary in a temporary folder and runs it or reports errors with line numbers](../images/go-your-first-go-program/run.png)

*What happens when you type go run*

1. The compiler reads hello.go and checks every name and type.
2. If all is well it builds a binary in a temporary folder.
3. It runs that binary and you see the output.
4. If anything is wrong it prints the file name and the line and the column instead.

Use `go build hello.go` when you want to keep the binary. It creates a file named hello on macOS and Linux or hello.exe on Windows.

---

## 4. A Small Shop Receipt

Tanvi's receipt program adds a second function and uses another package from the standard library. Any recent Go release can run it.

```go
package main

import (
	"fmt"
	"strings"
)

func line() {
	fmt.Println(strings.Repeat("=", 28))
}

func main() {
	line()
	fmt.Println("Usman Lock Works")
	line()
	fmt.Println("Padlock 50mm  x 4 :", 4*180)
	fmt.Println("Door lock     x 2 :", 2*650)
	fmt.Println("Spare keys    x 6 :", 6*25)
	line()
	fmt.Println("Total in rupees   :", 4*180+2*650+6*25)
	line()
}
```

Save it as receipt.go and run `go run receipt.go` to see this output.

```plaintext
============================
Usman Lock Works
============================
Padlock 50mm  x 4 : 720
Door lock     x 2 : 1300
Spare keys    x 6 : 150
============================
Total in rupees   : 2170
============================
```

1. The import block lists two packages inside round brackets.
2. `strings.Repeat` builds a row of 28 equals signs.
3. The helper `line` prints that row so main does not repeat itself.
4. `fmt.Println` takes several values and puts a space between each one.
5. Go works out `4*180+2*650+6*25` before printing so the total is 2170.

![main calls line to print a border then prints each item then calls line again and finally prints the total and exits](../images/go-your-first-go-program/flow.png)

*How control moves through the receipt program*

Try these changes yourself.

- Add a row for a cycle lock that costs 120 rupees and update the total.
- Change the 28 in `strings.Repeat` to 40 and see the borders grow.
- Run `go build receipt.go` and start the binary by its name.

---

## 5. Reading Compiler Errors

Go is strict and it tells you exactly where the problem is. Here are three errors every beginner meets.

### 5.1 An import you never use

Importing os and never calling it stops the build.

```plaintext
# command-line-arguments
./main.go:5:2: "os" imported and not used
```

### 5.2 A brace on its own line

Go inserts semicolons at the end of lines. A lone opening brace on the next line breaks the function.

```plaintext
# command-line-arguments
./main.go:6:1: syntax error: unexpected semicolon or newline before {
```

### 5.3 The wrong package name

Calling the package shop and running it with go run gives this message.

```plaintext
package command-line-arguments is not a main package
```

The numbers after the file name are the line and the column. Jump straight there in your editor.

---

## 6. Common Mistakes

These small slips waste the most time in week one.

- Writing `Main` or `Println` with a small first letter by mistake. Go names are case sensitive.
- Using single quotes for text. In Go single quotes hold one character and text needs double quotes.
- Putting the opening brace of a function on the next line.
- Keeping an import after deleting the only line that used it.

> **Golden Rule**
> 
> Every program needs package main and a func main with no arguments. Check those two first when a program refuses to run.

---

## 7. Interview Questions

Freshers often hear these in their first Go round.

| Question | Short answer |
|---|---|
| Where does a Go program start? | In func main inside package main |
| What is the difference between go run and go build? | go run builds and runs in one step while go build keeps the binary |
| Why must the brace stay on the same line? | Go adds a semicolon at the end of the line and a lone brace breaks the code |
| Why is Println capitalised? | Capital names are exported and can be used from other packages |
| Does Println add spaces? | Yes. It puts spaces between values and a newline at the end |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- A runnable program needs package main and func main.
- Imports name the packages a file uses and unused imports fail the build.
- go run compiles to a temporary folder and runs the result.
- fmt.Println prints values with spaces between them and ends with a newline.
- Compiler errors show the file then the line then the column.

The next lesson **Go Modules and go mod init** turns a loose file into a proper project that can grow and use other packages.

