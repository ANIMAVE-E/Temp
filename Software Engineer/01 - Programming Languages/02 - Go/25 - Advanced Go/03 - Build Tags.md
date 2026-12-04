# Build Tags

*Go › Advanced Go*

Source: https://algorithmxlr8.io/languages/go/module-25-advanced-go/go-build-tags

A build tag is a condition at the top of a Go file that decides whether the file is part of a build. Go checks the line `//go:build expr` before compiling. If the expression is true the file is included and if not it is skipped completely. This lets one codebase hold platform specific code or test only code or optional features.

![go build with tags dev checks each file's go:build line and includes config_dev and storage_sqlite and main while skipping config_prod and storage_postgres](../images/go-build-tags/overview.png)

*Build tags pick which files are compiled*

This lesson shows the syntax of build constraints and the tags Go sets for you. You will write two versions of the same function and choose between them with `-tags`. You will also learn the file name rules that act like build tags.

---

## 1. One Codebase and Many Builds

Real projects often need slightly different code for different targets.

### 1.1 A story from Unnao

> 💡 **Step by Step**
> 
> - Ashutosh runs a leather goods exporter in Unnao that sells to buyers in Europe through a Go web shop.
> - His developer Pragya tested checkout on her laptop against the real bank gateway.
> - Test orders sometimes reached the bank and caused refund work for the accounts team.
> - She moved the gateway code into two files guarded by a `dev` build tag.
> - Local builds with `-tags dev` now use a fake gateway and production builds can never include it.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of a wedding caterer with two menus in one folder. One page is marked veg function and the other non veg function. For each event the manager pulls only the pages whose label matches.
> 
> **The folder is the package. The page labels are build constraints. The event type is the tag you pass with `-tags`. Pages that do not match never reach the kitchen just as skipped files never reach the compiler.**

---

## 2. Writing a Constraint

The constraint must be the first line of the file and must be followed by a blank line before the package clause.

```go
//go:build dev || demo

package main
```

| Expression | File included when |
|---|---|
| `dev` | The dev tag is set |
| `!dev` | The dev tag is not set |
| `dev \|\| demo` | Either tag is set |
| `linux && amd64` | Building for 64 bit Linux on Intel or AMD |
| `ignore` | Never in a normal build since nobody sets ignore |

Old code may show `// +build` lines. That syntax is replaced by `//go:build` and `gofmt` keeps the two in step when both exist.

---

## 3. Tags Go Sets for You

You rarely need custom tags for platforms because Go already sets them.

![The set tags are GOOS and GOARCH and the Go version and your own tags from the tags flag and an expression with and or not decides if a file is kept](../images/go-build-tags/inputs.png)

*Where build tags come from*

- File names work too. `net_linux.go` builds only on Linux and `asm_arm64.go` only on arm64.
- Files ending in `_test.go` are built only by go test.
- Pass several custom tags with commas such as `-tags dev,trace`.

---

## 4. Two Versions of One Function

The common pattern is a pair of files with opposite constraints.

![paymentGateway exists in config_dev with a fake gateway and config_prod with the real bank gateway and the dev tag decides which one is compiled](../images/go-build-tags/pairs.png)

*Opposite constraints give exactly one version*

Both files declare the same names. Because exactly one of them is compiled there is never a duplicate. If you forget the negation in one file the build fails with a redeclared error which is a helpful guard.

---

## 5. Full Example

The demo folder has a go.mod and five files. Two pairs of files use opposite constraints. It needs Go 1.17 or newer for the go:build syntax.

```go
package main

import "fmt"

func main() {
	fmt.Println("mode:", mode)
	fmt.Println("payments go to:", paymentGateway())
	fmt.Println("orders saved in:", storage())
}
```

```go
//go:build dev

package main

const mode = "development"

func paymentGateway() string {
	return "fake gateway that approves everything"
}
```

```go
//go:build !dev

package main

const mode = "production"

func paymentGateway() string {
	return "real bank gateway"
}
```

```go
//go:build dev || demo

package main

func storage() string {
	return "local sqlite file"
}
```

```go
//go:build !dev && !demo

package main

func storage() string {
	return "postgres cluster"
}
```

Run it with no tags and then with each tag.

```plaintext
$ go run .
mode: production
payments go to: real bank gateway
orders saved in: postgres cluster

$ go run -tags dev .
mode: development
payments go to: fake gateway that approves everything
orders saved in: local sqlite file

$ go run -tags demo .
mode: production
payments go to: real bank gateway
orders saved in: local sqlite file
```

`go list` shows exactly which files each build uses.

```plaintext
$ go list -f "{{.GoFiles}}" .
[config_prod.go main.go storage_postgres.go]
$ go list -tags dev -f "{{.GoFiles}}" .
[config_dev.go main.go storage_sqlite.go]
```

1. With no tags the not dev files are chosen so production values print.
2. With dev both dev files are chosen and main never changes.
3. With demo the storage expression is true but the config one is not so the build mixes them.
4. go list confirms the selected files for each set of tags.

Try these changes yourself.

- Remove the `!` from config_prod.go and read the build error.
- Add a file named `notify_windows.go` and check it is skipped on your machine.
- Run `go vet -tags dev ./...` so vet checks the dev files too.

---

## 6. Common Mistakes

Build tag bugs hide because skipped files are never compiled.

- Putting a comment or blank line before the constraint so Go ignores it.
- Forgetting the blank line between the constraint and the package clause.
- Running tests and vet only without tags so tagged files are never checked.
- Using tags for small switches that a config value would handle better.

> **Golden Rule**
> 
> Give every tagged file a partner with the opposite constraint. Run vet and tests once for each tag set in CI.

---

## 7. Interview Questions

These come up when discussing cross platform Go code.

| Question | Short answer |
|---|---|
| What does a go:build line do? | Includes the file only when its expression is true |
| How do you set a custom tag? | Pass it with the tags flag to go build or test or run |
| How do file names act as tags? | Suffixes like _linux or _arm64 limit the platform |
| Old versus new syntax? | // +build is replaced by //go:build |
| How do you see which files are built? | go list with the GoFiles template |

---

## 8. Quick Revision

Five lines to remember.

- //go:build expr at the top of a file controls inclusion.
- Use and or not with GOOS and GOARCH and your own tags.
- File name suffixes like _linux.go also act as constraints.
- Pair files with opposite constraints for two versions of one function.
- Check every tag set with vet and tests in CI.

The next lesson **Cross Compilation** uses GOOS and GOARCH to build binaries for other platforms from one machine.

