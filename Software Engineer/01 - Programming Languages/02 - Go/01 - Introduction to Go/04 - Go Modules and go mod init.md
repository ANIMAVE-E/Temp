# Go Modules and go mod init

*Go › Introduction to Go*

Source: https://algorithmxlr8.io/languages/go/module-1-introduction-to-go/go-go-modules-and-go-mod-init

A Go module is a folder of Go code with a file named go.mod at its root. The go.mod file gives the project a name and records which Go version and which outside packages it needs. Every real Go project today is a module and `go mod init` is the command that starts one.

![go mod init turns an empty folder into a module by creating go.mod with a module line and a go line so go run builds every package](../images/go-go-modules-and-go-mod-init/overview.png)

*What go mod init gives a project*

This lesson explains why modules exist and what each line of go.mod means. You will create a small module with two packages and see how Go turns an import path into a folder on disk.

---

## 1. The Problem Modules Solve

A single hello.go file is fine for practice. A real project has many files and many packages and it depends on code written by other people.

### 1.1 A story from Allahabad

> 💡 **Step by Step**
> 
> - Pranav runs a small boat tour desk near the Sangam in Allahabad.
> - His cousin Ritika wrote a Go tool that prints boat fares for each group size.
> - She split the fare logic into its own folder and the import kept failing with package not found.
> - Running `go mod init` once at the project root gave the code a name and every import started working.

### 1.2 Life before modules

Before Go 1.11 all code had to live inside one GOPATH folder and there was no record of which version of a library a project used. Two projects that needed different versions of the same library could not live on one machine. Modules fixed both problems and became the default in Go 1.16.

> 💡 **Think of It Like This**
> 
> Think of a ration card. It names the head of the family and lists every member and the shop that serves them. The shop does not need to guess who belongs to the house.
> 
> **go.mod is the ration card of your project. The module line is the family name. The require lines list the outside packages that belong to it. The go command reads it so it never has to guess.**

---

## 2. Creating a Module

Make a folder and run `go mod init` with a module path.

```bash
mkdir sangamtours
cd sangamtours
go mod init example.com/sangamtours
```

The go command prints one line and creates go.mod.

```plaintext
go: creating new go.mod: module example.com/sangamtours
```

Here is the file it writes with Go 1.27.4 installed.

```plaintext
module example.com/sangamtours

go 1.27.4
```

| Line | Meaning |
|---|---|
| module example.com/sangamtours | The module path. Every import inside the project starts with it |
| go 1.27.4 | The lowest Go version this module expects |
| require ... | Added later when you use outside packages |

### 2.1 Choosing a module path

If the code will live on GitHub use the repository path such as github.com/ritika/sangamtours. Other people can then fetch it with `go get`. For code that never leaves your laptop any name works and example.com is a safe choice because that domain is reserved for examples.

---

## 3. How Import Paths Find Code

Inside a module an import path is the module path followed by a folder name.

![An import that starts with the module path is found in a folder of the project and other imports come from the standard library or a dependency](../images/go-go-modules-and-go-mod-init/resolve.png)

*How Go turns an import path into files*

1. The go command compares the import with the module path in go.mod.
2. If it matches the rest of the path is a folder inside the project.
3. Paths like fmt belong to the standard library.
4. Anything else must be listed as a dependency in go.mod.

---

## 4. A Module with Two Packages

Ritika's fare tool has a main package at the root and a fares package in its own folder. It needs Go 1.22 or newer because the go line names a recent release.

![The sangamtours folder holds go.mod and main.go and imports the fares folder which holds fares.go](../images/go-go-modules-and-go-mod-init/tree.png)

*Folders and packages in the fare tool*

This is fares/fares.go.

```go
package fares

func Boat(people int) int {
	return 150 + people*60
}
```

This is main.go at the root of the module.

```go
package main

import (
	"fmt"

	"example.com/sangamtours/fares"
)

func main() {
	groups := []int{2, 5, 8}
	for _, people := range groups {
		fmt.Println("Group of", people, "pays Rs", fares.Boat(people))
	}
}
```

From the sangamtours folder run `go run .` and you get this output.

```plaintext
Group of 2 pays Rs 270
Group of 5 pays Rs 450
Group of 8 pays Rs 630
```

1. The dot in `go run .` means the package in the current folder.
2. The import `example.com/sangamtours/fares` points to the fares folder.
3. `Boat` starts with a capital letter so main can call it.
4. Each group pays 150 rupees for the boat plus 60 rupees per person.
5. `go list ./...` prints both package paths and is a quick way to check the layout.

Try these changes yourself.

- Rename the function to `boat` and read the error that main gets.
- Add a second file in fares with a function for evening tours.
- Run `go mod init` again in the same folder and read what it says.

---

## 5. Commands That Change go.mod

You rarely edit go.mod by hand. A few commands keep it correct for you.

| Command | What it does |
|---|---|
| go mod init path | Creates go.mod with the module path |
| go get pkg@version | Adds or upgrades a dependency |
| go mod tidy | Adds missing requirements and removes unused ones |
| go list ./... | Lists every package in the module |

A second file named go.sum appears once you add dependencies. It stores checksums so nobody can swap the code behind a version. A later lesson covers go.mod and go.sum in depth.

---

## 6. Common Mistakes

These cause most module trouble for newcomers.

- Running go mod init inside a subfolder so the module root is in the wrong place.
- Importing a local package by its folder name alone such as fares instead of the full path.
- Changing the module line without updating the imports that use it.
- Creating a module inside another module by accident and getting confusing errors.

> **Golden Rule**
> 
> Run go mod init once at the top folder of a project and start every local import with the module path.

---

## 7. Interview Questions

Module questions are common in Go backend interviews.

| Question | Short answer |
|---|---|
| What is a Go module? | A folder tree of packages with a go.mod file at its root |
| What does the module line in go.mod do? | It names the module and is the prefix for its import paths |
| What does the go line mean? | The lowest Go version the module expects |
| Must code live in GOPATH now? | No. A module can live in any folder |
| What does go mod tidy do? | It adds missing requirements and drops unused ones |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- A module is a project with go.mod at its root.
- go mod init path creates go.mod with a module line and a go line.
- Local imports are the module path plus the folder name.
- go mod tidy and go get keep the requirements correct.
- Modules replaced GOPATH and became the default in Go 1.16.

The next lesson **The go Command** tours the build and run and test and format tools that the go command gives you.

