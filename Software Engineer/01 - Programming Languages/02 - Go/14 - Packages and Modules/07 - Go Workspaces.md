# Go Workspaces

*Go › Packages and Modules*

Source: https://algorithmxlr8.io/languages/go/module-14-packages-and-modules/go-go-workspaces

Sometimes you change two modules at once. A library needs a new function and the app that uses it needs to call that function. Before Go 1.18 you had to publish the library or add a temporary replace line to go.mod. A workspace lets the go command treat several module folders on your machine as one build without touching any go.mod.

![A go.work file lists the app and catalog folders so go run in app uses the local catalog without publishing it](../images/go-go-workspaces/overview.png)

*A workspace joins local modules into one build*

This lesson explains the workspace file and the commands that create and edit it. You will see the error you get without a workspace and the same program working once the workspace exists. You will also learn why go.work usually stays out of version control.

---

## 1. The Problem

Changing a library and its user together used to be clumsy.

### 1.1 A story from Ambala

> 💡 **Step by Step**
> 
> - Gurpreet runs a cricket bat workshop in Ambala that sells online.
> - His developer Simran keeps the product catalog in one module and the shop app in another.
> - To add a new bat she had to tag a catalog release and then bump the app just to test one line.
> - Some days she added replace lines to the app go.mod and once she committed one by mistake and broke CI.
> - She switched to a workspace and now edits both modules side by side with nothing to undo.

> 💡 **Think of It Like This**
> 
> Think of a carpenter who makes both the bat blade and the handle in the same workshop. While testing he fits a fresh handle straight from his own bench instead of ordering one from the supplier.
> 
> **The supplier is the module proxy. The bench is your local folder. Your go.work is the note on the wall that says use parts from my own bench for now. The finished bat sent to customers still lists the supplier part in go.mod.**

---

## 2. The go.work File

A workspace is a single text file named go.work at the top of your folders.

```plaintext
shop/
  go.work
  app/
    go.mod
    main.go
  catalog/
    go.mod
    catalog.go
```

Running `go work init ./app ./catalog` in the shop folder wrote this file.

```plaintext
go 1.27.4

use (
	./app
	./catalog
)
```

| Directive | Meaning |
|---|---|
| go | The Go version for the workspace |
| use | Module folders that join the workspace |
| replace | Optional overrides that apply to every module in the workspace |

---

## 3. Commands

Four commands cover daily use.

| Command | What it does |
|---|---|
| go work init ./a ./b | Creates go.work with the listed folders |
| go work use ./c | Adds another module folder |
| go work sync | Copies the versions chosen by the workspace back into each go.mod |
| go env GOWORK | Shows which workspace is active |

Set `GOWORK=off` for one command when you want to test a module on its own exactly as CI will.

---

## 4. How the go Command Resolves Imports

The go command looks upward from the current folder for go.work before it reads go.mod requirements.

![An import of example.com/catalog uses the local folder when a go.work above lists it and otherwise reads go.mod and tries to download v0.1.0 from the proxy which fails because it was never published](../images/go-go-workspaces/resolve.png)

*With and without a workspace*

1. If one is found every module it lists is used from its local folder.
2. Versions in go.mod for those modules are ignored during this build.
3. Without a workspace the go command reads the require line and needs the version in go.sum and on the proxy.
4. Our catalog was never published so that path ends in an error.

---

## 5. Full Demo Program

Workspaces need Go 1.18 or newer and this demo uses Go 1.22 in each go.mod. The catalog module holds the bat list.

```go
package catalog

import "fmt"

type Bat struct {
	Name  string
	Price int
}

func Bats() []Bat {
	return []Bat{
		{"Kashmir willow junior", 1450},
		{"English willow pro", 7800},
	}
}

func (b Bat) Tag() string {
	return fmt.Sprintf("%s at Rs %d", b.Name, b.Price)
}
```

The app module requires catalog v0.1.0 which does not exist on any server.

```go
package main

import (
	"fmt"

	"example.com/catalog"
)

func main() {
	for _, b := range catalog.Bats() {
		fmt.Println(b.Tag())
	}
}
```

Running `go run .` inside app before the workspace existed failed with a go.sum error.

```plaintext
main.go:6:2: missing go.sum entry for module providing package example.com/catalog (imported by example.com/app); to add:
	go get example.com/app
```

After `go work init ./app ./catalog` the command `go run ./app` from the shop folder prints the bats.

```plaintext
Kashmir willow junior at Rs 1450
English willow pro at Rs 7800
```

1. The app imports catalog by its module path just like any published module.
2. Without a workspace the go command has no checksum and no download for v0.1.0 so it stops.
3. The workspace tells it to use the catalog folder next door instead.
4. Edits to catalog.go now show up in the app on the very next run.

Try these changes yourself.

- Add a third bat in catalog.go and run the app again without any other step.
- Run `GOWORK=off go run .` from inside the app folder and see the old error again.
- Create a `tools` module and add it with `go work use ./tools`.

---

## 6. Common Mistakes

Workspaces are a local convenience and that shapes how to use them.

- Committing go.work so CI builds against local paths that only exist on your laptop.
- Forgetting a workspace is active and wondering why a published version is ignored.
- Leaving old replace lines in go.mod after moving to a workspace.
- Releasing the app before the library change it depends on is tagged and published.

> **Golden Rule**
> 
> Use go.work for local multi module work and keep it out of the repository unless the whole team agrees to share it. Before release tag the library and update go.mod.

---

## 7. Interview Questions

Workspace questions show whether you have handled real multi module code.

| Question | Short answer |
|---|---|
| What problem do workspaces solve? | Building several local modules together without publishing or editing go.mod |
| Which Go version added them? | Go 1.18 |
| What does the use directive do? | Adds a local module folder to the workspace |
| How do you turn a workspace off for one command? | Set GOWORK=off |
| Should go.work be committed? | Usually no because it holds local paths |

---

## 8. Quick Revision

The key facts in five lines.

- go.work lists module folders with use lines.
- Modules in a workspace are taken from disk and not from the proxy.
- go work init and go work use create and grow the file.
- GOWORK=off checks a module alone the way CI sees it.
- Keep go.work local and publish real versions before release.

This completes Module 14. The next lesson **Type Parameters** starts Module 15 on generics with functions that work for many types.

