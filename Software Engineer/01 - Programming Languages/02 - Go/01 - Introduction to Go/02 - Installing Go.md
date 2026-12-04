# Installing Go

*Go › Introduction to Go*

Source: https://algorithmxlr8.io/languages/go/module-1-introduction-to-go/go-installing-go

Before you can write any Go you need the Go toolchain on your machine. The toolchain is one download that contains the compiler and the standard library and the `go` command. Installing it takes about five minutes on Windows or macOS or Linux.

![The download page gives an installer that places Go in GOROOT and links it into PATH so go version works](../images/go-installing-go/overview.png)

*The four steps of a Go install*

This lesson shows how to install Go on each operating system and how to check that it works. You will learn what GOROOT and GOPATH mean and how to fix the common command not found error. At the end you will run a small program that reports your Go version.

---

## 1. Why a Clean Install Matters

Most first day problems with Go come from a broken install and not from the language.

### 1.1 A story from Agra

> 💡 **Step by Step**
> 
> - Rohit runs a small team in Agra that builds billing software for marble shops.
> - His new intern Sneha copied a Go folder from an old laptop instead of using the installer.
> - Her terminal kept saying command not found and her editor showed red lines everywhere.
> - Rohit asked her to remove the copy and run the official installer from go.dev and the problem vanished in ten minutes.

### 1.2 What the installer does for you

> 💡 **Think of It Like This**
> 
> Think of getting a new gas connection at home. The agency fits the cylinder and the regulator and the pipe to the stove. If the pipe is missing the stove stays cold even though the cylinder is full.
> 
> **The Go folder is the cylinder full of tools. The PATH entry is the pipe that carries them to your terminal. Typing go version is lighting the stove to check that the gas reaches it.**

---

## 2. Installing on Each System

Always download from the official page at go.dev/dl and pick the newest stable release.

### 2.1 Windows

Download the file that ends in .msi and run it. The installer puts Go in C:\Program Files\Go and updates PATH for you. Close any open terminal and open a fresh one so it picks up the new PATH.

### 2.2 macOS

Download the .pkg file for your chip. Apple silicon Macs use the arm64 file and older Intel Macs use the amd64 file. The package installs Go in /usr/local/go and adds /usr/local/go/bin to PATH. Homebrew users can run `brew install go` instead.

### 2.3 Linux

Remove any older copy first. Then extract the tarball into /usr/local and list its bin folder in your shell profile.

```bash
sudo rm -rf /usr/local/go
sudo tar -C /usr/local -xzf go1.27.4.linux-amd64.tar.gz
echo 'export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin' >> ~/.profile
source ~/.profile
```

Replace the file name with the version you downloaded. Packages from apt are often several releases behind so the tarball is the safer choice.

| System | File to download | Default install folder |
|---|---|---|
| Windows | .msi installer | C:\Program Files\Go |
| macOS | .pkg for arm64 or amd64 | /usr/local/go |
| Linux | .tar.gz archive | /usr/local/go after you extract it |

---

## 3. Checking the Install

Open a new terminal and ask Go to report itself.

```bash
go version
go env GOOS GOARCH
```

On a Mac with an Apple chip you should see output like the block below.

```plaintext
go version go1.27.4 darwin/arm64
darwin
arm64
```

GOOS is the operating system and GOARCH is the processor family. Go uses these two values to decide what kind of binary to build.

---

## 4. GOROOT and GOPATH

Two folders matter once Go is installed and they are easy to mix up.

![The go command reads the compiler and standard library from GOROOT and downloads modules into the cache under GOPATH](../images/go-installing-go/folders.png)

*What lives in GOROOT and what lives in GOPATH*

- GOROOT is where Go itself lives. It holds the compiler and the source of the standard library. You never edit files here.
- GOPATH defaults to a folder named go in your home directory. It holds the module cache in pkg/mod and the programs you install with `go install` in its bin folder.
- Your own projects can sit in any folder you like. Modern Go uses modules so code no longer has to live inside GOPATH.

Run `go env GOROOT GOPATH` to print both folders on your machine.

---

## 5. How the Terminal Finds Go

When you type a command the shell looks through each folder listed in PATH until it finds a matching program.

![The shell searches PATH folders and either runs go from GOROOT bin or shows command not found until PATH is fixed](../images/go-installing-go/path.png)

*Why command not found happens*

If the Go bin folder is missing from PATH the shell gives up with an error. Fix the profile file and open a new terminal. Old terminals keep the PATH they started with.

---

## 6. Your First Check Program

This program confirms that the compiler works and prints details about your setup. Any Go release from the last few years can run it.

```go
package main

import (
	"fmt"
	"runtime"
)

func main() {
	fmt.Println("Go is installed")
	fmt.Println("version:", runtime.Version())
	fmt.Println("system: ", runtime.GOOS)
	fmt.Println("chip:   ", runtime.GOARCH)
}
```

Save it as check.go and run `go run check.go` in a terminal. On a Mac with an Apple chip and Go 1.27.4 the output is below.

```plaintext
Go is installed
version: go1.27.4
system:  darwin
chip:    arm64
```

1. The `runtime` package gives facts about the running program.
2. `runtime.Version` returns the Go release that built the binary.
3. `runtime.GOOS` and `runtime.GOARCH` hold the target system and chip.
4. On Windows you would see windows and amd64 and on most Linux servers linux and amd64.

Try these changes yourself.

- Run `go build check.go` and then run the binary it creates without go run.
- Run `GOOS=linux go build check.go` and notice that the file builds for another system.
- Add a line that prints `runtime.NumCPU()` to see how many cores your machine has.

---

## 7. Editor Setup and Updates

A good editor makes Go much more pleasant from day one.

- Install VS Code with the official Go extension or use GoLand from JetBrains.
- Let the extension install gopls which gives autocomplete and jump to definition.
- Turn on format on save so gofmt tidies every file for you.
- To upgrade Go run the newer installer. On Linux delete /usr/local/go and extract the new tarball.

Since Go 1.21 a project can ask for a newer toolchain in its go.mod file. With the default setting GOTOOLCHAIN=auto the go command downloads that version for you when needed.

---

## 8. Common Mistakes

These cause most install trouble for beginners.

- Testing in a terminal that was open before the install. It still has the old PATH.
- Extracting a new tarball on top of an old Linux install. Mixed files cause strange build errors.
- Downloading the amd64 file on an Apple silicon Mac and running Go through translation.
- Setting GOROOT by hand. The go command finds its own GOROOT and a wrong value breaks it.

> **Golden Rule**
> 
> Install only from go.dev and check every install with go version in a fresh terminal.

---

## 9. Interview Questions

Setup questions show up in screening rounds and pairing interviews.

| Question | Short answer |
|---|---|
| What is GOROOT? | The folder where the Go toolchain and standard library are installed |
| What is GOPATH used for today? | The module cache and binaries from go install |
| Do projects need to live in GOPATH? | No. Modules let a project live in any folder |
| How do you see the target system? | Run go env GOOS GOARCH |
| What does GOTOOLCHAIN=auto do? | It downloads a newer Go when go.mod asks for one |

---

## 10. Quick Revision

Keep these points in mind before moving on.

- Download Go only from go.dev/dl and pick the newest stable release.
- The installer places Go in GOROOT and puts GOROOT/bin on PATH.
- Check the install with go version in a new terminal.
- GOPATH holds the module cache and installed tools while projects live anywhere.
- runtime.Version and runtime.GOOS tell a program how it was built.

The next lesson **Your First Go Program** walks through every line of a real program and explains how main and packages fit together.

