# Managing Dependencies

*Go › Packages and Modules*

Source: https://algorithmxlr8.io/languages/go/module-14-packages-and-modules/go-managing-dependencies

Real projects pull in code from other modules for logging and databases and HTTP routing. Those modules change over time. Go gives you a small set of commands to add them and move them to newer or older versions and remove them cleanly. The go command keeps both module files in step for you.

![go get and go mod tidy and go list edit or inspect go.mod and go.sum which go build then uses to pick the same versions every time](../images/go-managing-dependencies/overview.png)

*The commands that manage dependencies*

This lesson walks through adding a dependency and upgrading it and asking why a module is in your build. You will learn how Go picks one version when several modules ask for different ones. You will also see how major versions change the import path and how private modules are fetched.

---

## 1. The Problem

Dependencies drift unless someone manages them on purpose.

### 1.1 A story from Akola

> 💡 **Step by Step**
> 
> - Nilesh owns a dal mill in Akola and his billing service is written in Go.
> - Over two years the team added modules for PDF invoices and SMS and never removed old ones.
> - go.mod listed eleven modules that no code imported any more and nobody knew which ones were safe to drop.
> - His developer Pooja ran `go mod tidy` and `go mod why` and removed the dead weight in one small pull request.

> 💡 **Think of It Like This**
> 
> Think of the stock register in the mill office. Every bag of raw dal that comes in is entered with its supplier and lot number. When a lot is used up the clerk strikes it out so the register always matches the godown.
> 
> **The register is go.mod. Entering a new lot is the go get command. Striking out lots that are no longer in the godown is go mod tidy. Asking which order used a lot is go mod why.**

---

## 2. The Everyday Commands

Five commands cover almost all dependency work.

| Command | What it does |
|---|---|
| `go get m@v1.4.0` | Adds or moves a module to that exact version |
| `go get m@latest` | Moves to the newest tagged release |
| `go get m@none` | Removes the requirement |
| go mod tidy | Adds missing modules and drops unused ones based on your imports |
| go list -m all | Prints every module in the build with its version |
| go list -m -u all | Shows which modules have newer versions |
| go mod why pkg | Prints the import chain that pulls a package in |

Upgrades and downgrades are both just `go get` with a different version after the at sign. Run your tests after every change.

---

## 3. A Real Session

The dal mill module starts with an empty go.mod and a main.go that imports rsc.io/quote. Each command below was run in order and the output is real.

```go
package main

import (
	"fmt"

	"rsc.io/quote"
)

func main() {
	fmt.Println(quote.Go())
}
```

```plaintext
$ go get rsc.io/quote@v1.5.1
go: downloading rsc.io/quote v1.5.1
go: added golang.org/x/text v0.0.0-20170915032832-14c0d48ead0c
go: added rsc.io/quote v1.5.1
go: added rsc.io/sampler v1.3.0

$ go list -m all
example.com/dalmill
golang.org/x/text v0.0.0-20170915032832-14c0d48ead0c
rsc.io/quote v1.5.1
rsc.io/sampler v1.3.0

$ go list -m -versions rsc.io/quote
rsc.io/quote v0.9.9-pre1 v1.0.0 v1.1.0 v1.2.0 v1.2.1 v1.3.0 v1.4.0 v1.5.0 v1.5.1 v1.5.2 v1.5.3-pre1

$ go get rsc.io/quote@v1.5.2
go: upgraded rsc.io/quote v1.5.1 => v1.5.2

$ go mod why golang.org/x/text/language
# golang.org/x/text/language
example.com/dalmill
rsc.io/quote
rsc.io/sampler
golang.org/x/text/language

$ go mod tidy

$ go run .
Don't communicate by sharing memory, share memory by communicating.
```

1. The first `go get` pins quote at v1.5.1 and adds its two dependencies.
2. `go list -m all` shows the full build list with one version per module.
3. `-versions` lists every tagged release so you can choose a target.
4. The second `go get` upgrades quote to v1.5.2 and the output says so.
5. `go mod why` explains that text is in the build only because sampler imports it.
6. `go mod tidy` has nothing to change and the program runs. It needs Go 1.22 or newer.

The final go.mod after the session has one direct and two indirect requirements.

```plaintext
module example.com/dalmill

go 1.22

require rsc.io/quote v1.5.2

require (
	golang.org/x/text v0.0.0-20170915032832-14c0d48ead0c // indirect
	rsc.io/sampler v1.3.0 // indirect
)
```

---

## 4. How Go Picks a Version

Go uses a rule called minimal version selection. Each require line is a minimum and not an exact pin.

![quote needs sampler at least v1.3.0 and a ledger module needs at least v1.2.0 so Go picks the highest minimum which is v1.3.0](../images/go-managing-dependencies/mvs.png)

*Minimal version selection picks the highest of the minimums*

1. Every module in the graph states the minimum version it needs of each dependency.
2. Go collects all those minimums for each module path.
3. It picks the highest minimum and never a newer release that nobody requested.
4. The result is the same on every machine without a separate lock file.

### 4.1 Major versions

A module at version 2 or higher puts the major version in its path such as `rsc.io/quote/v3`. To your build the v1 and v3 paths are different modules so both can live side by side during a slow migration.

### 4.2 Private modules

By default modules come through the public proxy and are checked against the public checksum database. For company code set `GOPRIVATE=example.com/yourorg` so the go command fetches it directly and skips the public checks.

---

## 5. Try These Changes Yourself

Use the session above as a starting point.

- Downgrade quote to v1.4.0 and run `go list -m all` to see what else moved.
- Import `rsc.io/quote/v3` next to the v1 path and print `quote.GoV3()`.
- Run `go list -m -u all` to see which modules have newer releases.

---

## 6. Common Mistakes

Most dependency pain comes from skipped housekeeping.

- Running `go get -u ./...` on a release day and upgrading everything at once.
- Forgetting `go mod tidy` so unused modules pile up in go.mod.
- Expecting `go get` to build or install a program. Use `go install` for that.
- Changing the import path when only the minor version changed.

> **Golden Rule**
> 
> Upgrade one dependency at a time with go get and run go mod tidy and your tests before you commit.

---

## 7. Interview Questions

Expect at least one of these for a Go backend role.

| Question | Short answer |
|---|---|
| How do you upgrade one dependency? | go get module@version or module@latest |
| How do you remove one? | Delete its imports and run go mod tidy or use go get module@none |
| What is minimal version selection? | Go uses the highest minimum version that any module requires |
| Why does v2 change the import path? | So different major versions are treated as different modules |
| What is GOPRIVATE for? | Fetching private modules directly without the public proxy or checksum database |

---

## 8. Quick Revision

Lock in these points.

- go get with a version adds or upgrades or downgrades a module.
- go mod tidy syncs the module files with the imports in your code.
- go list and go mod why tell you what is in the build and why.
- Minimal version selection picks the highest stated minimum.
- Major version 2 and above live under a new import path ending in the major number.

The next lesson **Internal Packages** shows how to share code inside your module while hiding it from other modules.

