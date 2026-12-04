# The go Command

*Go › Introduction to Go*

Source: https://algorithmxlr8.io/languages/go/module-1-introduction-to-go/go-the-go-command

Go ships with one command line tool named `go` that does almost every job a developer needs. It builds and runs programs and runs tests and formats code and manages dependencies. You do not install separate build tools or test runners as you would in many other languages.

![The go command branches into build and run tools and quality tools and project management tools](../images/go-the-go-command/overview.png)

*The three families of go subcommands*

This lesson tours the subcommands you will use every day. You will see where each one puts its output and run a small module through format and vet and test and build.

---

## 1. Why One Tool Helps

In some languages a new developer must learn a build tool and a test tool and a formatter before writing real code. Go puts all of them behind one command.

### 1.1 A story from Amritsar

> 💡 **Step by Step**
> 
> - Gurpreet runs a dhaba near the Golden Temple in Amritsar and wants a small tool that plans how many rotis to make.
> - Her nephew Harleen writes it in Go on his laptop and sends it to a friend for review.
> - The friend runs `go vet` and finds a print statement with a missing value before it reaches the kitchen.
> - Harleen adds a test and runs `go build` and copies one binary to the counter computer.

### 1.2 A single toolbox

> 💡 **Think of It Like This**
> 
> Think of the tandoor at the dhaba. One oven bakes rotis and naans and roasts paneer tikka. The cook does not walk to a different machine for every dish.
> 
> **The go command is that tandoor. Each subcommand is a different dish from the same oven. You learn one tool and it covers building and testing and formatting.**

---

## 2. The Everyday Subcommands

These are the subcommands you will type most often.

| Command | What it does |
|---|---|
| go run . | Builds the package in this folder and runs it |
| go build | Builds a binary and keeps it |
| go install | Builds a binary and puts it in GOPATH/bin |
| go test ./... | Runs every test in the module |
| go vet ./... | Reports code that compiles but is likely wrong |
| go fmt ./... | Rewrites files in the standard Go style |
| go mod tidy | Fixes the requirement list in go.mod |
| go env | Prints settings such as GOPATH and GOOS |
| go doc fmt.Println | Shows the documentation for a name |

### 2.1 The ./... pattern

Three dots after a path mean that folder and every folder below it. So `go test ./...` tests the whole module while `go test .` tests only the current folder.

### 2.2 Getting help

Run `go help` to list every subcommand. Run `go help build` to read the flags of one of them.

---

## 3. Where Each Build Goes

Three subcommands compile code and the only difference is where the binary ends up.

![go run builds into a temp folder that is deleted while go build writes to the current folder and go install writes to GOPATH bin](../images/go-the-go-command/outputs.png)

*Where run and build and install put the binary*

- `go run` is for quick tries during development.
- `go build` is for a binary you will copy to a server.
- `go install` is for tools you want to use from any folder. Add GOPATH/bin to PATH so the shell finds them.
- Use `go build -o name` to choose the output file name.

---

## 4. A Full Check on a Small Module

Harleen's roti planner is a module named example.com/dhaba with one main file and one test file. Any recent Go release can run it.

```go
package main

import "fmt"

func Rotis(guests int) int {
	return guests * 3
}

func main() {
	fmt.Println("Guests 12 need rotis:", Rotis(12))
	fmt.Println("Guests 40 need rotis:", Rotis(40))
}
```

Run `go run .` from the module folder.

```plaintext
Guests 12 need rotis: 36
Guests 40 need rotis: 120
```

The test file sits next to main.go and its name ends in _test.go.

```go
package main

import "testing"

func TestRotis(t *testing.T) {
	if got := Rotis(10); got != 30 {
		t.Errorf("Rotis(10) = %d, want 30", got)
	}
}
```

Run `go test -v .` to see each test by name.

```plaintext
=== RUN   TestRotis
--- PASS: TestRotis (0.00s)
PASS
```

A final line with ok and the package path and the time taken follows. The time changes on every run.

1. `Rotis` multiplies guests by three so 12 guests need 36 rotis.
2. `go test` finds every function that starts with Test in files ending in _test.go.
3. The test calls `Rotis(10)` and fails only if the answer is not 30.
4. `go build -o dhaba .` then leaves a binary named dhaba in the folder.

Try these changes yourself.

- Change the test to expect 31 and read the failure message.
- Run `go doc strings.Repeat` and read the description.
- Run `go env GOPATH` and find where go install would put the binary.

---

## 5. What go vet Catches

The compiler checks that code is legal. go vet checks that legal code makes sense.

```go
guests := 12
fmt.Printf("Guests: %d %d\n", guests)
```

This compiles because Printf accepts any number of values. go vet notices that the format asks for two numbers and only one is given.

```plaintext
main.go:7:25: fmt.Printf format %d reads arg #2, but call has 1 arg
```

go test runs a subset of vet checks before every test run. That is why the same mistake also stops `go test`.

![Code goes through go fmt and go vet then go test and go build before it ships](../images/go-the-go-command/check.png)

*A simple check order before every commit*

---

## 6. Common Mistakes

New Go developers often slip on these.

- Running `go run main.go` in a folder with several files. Only that one file is compiled. Use `go run .` instead.
- Forgetting the dots and running `go test` only in the top folder.
- Installing a tool with go install and then wondering why the shell cannot find it. GOPATH/bin is missing from PATH.
- Skipping go vet because the code compiles.

> **Golden Rule**
> 
> Run go fmt and go vet and go test on ./... before every commit. Most bugs are caught before review.

---

## 7. Interview Questions

Interviewers like to check that you know the standard tools.

| Question | Short answer |
|---|---|
| go build or go install? | build keeps the binary in the folder and install puts it in GOPATH/bin |
| What does ./... mean? | The current folder and every folder under it |
| What is go vet for? | Finding code that compiles but is probably wrong |
| How does go test find tests? | Functions named TestXxx in files that end with _test.go |
| How do you read package docs offline? | Run go doc with the package or name |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- One go command builds and runs and tests and formats code.
- go run uses a temp folder and go build keeps the binary.
- go install puts binaries in GOPATH/bin.
- The ./... pattern covers every package in the module.
- go vet finds mistakes the compiler allows.

The next lesson **Packages and Imports** explains how Go code is split into packages and how one package uses another.

