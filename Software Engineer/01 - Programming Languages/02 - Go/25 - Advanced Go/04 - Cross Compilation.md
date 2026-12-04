# Cross Compilation

*Go › Advanced Go*

Source: https://algorithmxlr8.io/languages/go/module-25-advanced-go/go-cross-compilation

Cross compilation means building a program on one kind of machine for another kind of machine. Go does it with two environment variables. Set `GOOS` to the target operating system and `GOARCH` to the target processor and run `go build`. A Mac laptop can produce a Linux server binary and a Windows program in seconds.

![One Mac laptop with main.go sets GOOS and GOARCH per build and produces binaries for linux amd64 and linux arm64 and windows amd64](../images/go-cross-compilation/overview.png)

*One source tree and many target binaries*

This lesson shows how to pick a target and which targets Go supports. You will learn why cgo breaks easy cross builds and how `CGO_ENABLED=0` helps. A full example builds one small program for three platforms and checks each file.

---

## 1. Building for Machines You Do Not Own

Teams often write code on laptops but ship it to very different servers.

### 1.1 A story from Valsad

> 💡 **Step by Step**
> 
> - Chirag runs an Alphonso mango export business in Valsad that tracks boxes for shippers.
> - His developer Komal wrote the tracking tool in Go on her MacBook.
> - The office PCs ran Windows and the cloud server ran Linux on ARM processors.
> - With another language she would have needed three build machines.
> - With Go she ran three short build commands on her laptop and shipped three single files.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of a tailor who stitches the same kurta design for customers of different sizes. He keeps one pattern and only changes the measurements before cutting the cloth.
> 
> **The pattern is your Go source. The measurements are GOOS and GOARCH. Each kurta is a binary for one platform. The tailor does not need a different shop for each size just as Go needs no other machine.**

---

## 2. Choosing a Target

GOOS and GOARCH are read by the go command for each build.

| GOOS | GOARCH | Typical machine |
|---|---|---|
| linux | amd64 | Most cloud servers and Docker hosts |
| linux | arm64 | ARM cloud servers and Raspberry Pi 4 |
| windows | amd64 | Office desktops and laptops |
| darwin | arm64 | Apple silicon Macs |
| js | wasm | Browsers through WebAssembly |

Run `go tool dist list` to see every supported pair for your Go version. `go env GOOS GOARCH` shows the values for your own machine.

---

## 3. The cgo Catch

Pure Go code cross compiles with no extra tools. Code that calls C through cgo does not.

![If CGO_ENABLED is 0 the cross build works and gives a static binary that runs with no setup while CGO_ENABLED 1 with C code needs a C cross compiler and often fails](../images/go-cross-compilation/cgo.png)

*cgo decides how easy a cross build is*

- When GOOS or GOARCH differs from the host cgo is turned off unless you enable it.
- Setting `CGO_ENABLED=0` makes this explicit and gives a fully static binary.
- Some packages such as certain SQLite drivers need cgo. Pick pure Go alternatives when you cross compile.

---

## 4. Full Example

The demo folder has a go.mod and one small file. It needs Go 1.22 or newer as written but cross compilation works the same in every modern version.

```go
package main

import (
	"fmt"
	"path/filepath"
	"runtime"
)

func main() {
	fmt.Println("built for:", runtime.GOOS+"/"+runtime.GOARCH)
	fmt.Println("export file:", filepath.Join("exports", "alphonso.csv"))
	fmt.Println("orders today: 340 boxes")
}
```

Running it on an Apple silicon Mac prints its own platform.

```plaintext
built for: darwin/arm64
export file: exports/alphonso.csv
orders today: 340 boxes
```

Now build for three other targets from the same machine.

```bash
CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o mango-linux-amd64 .
GOOS=linux GOARCH=arm64 go build -o mango-linux-arm64 .
GOOS=windows GOARCH=amd64 go build -o mango-windows-amd64.exe .
file mango-*
```

The `file` command confirms each binary's format. The build IDs are removed below because they change every build.

```plaintext
mango-linux-amd64:       ELF 64-bit LSB executable, x86-64, version 1 (SYSV), statically linked, with debug_info, not stripped
mango-linux-arm64:       ELF 64-bit LSB executable, ARM aarch64, version 1 (SYSV), statically linked, with debug_info, not stripped
mango-windows-amd64.exe: PE32+ executable (console) x86-64, for MS Windows
```

![On the build machine GOOS linux and GOARCH amd64 feed go build and the single mango file is copied to the target server where it runs with no Go installed](../images/go-cross-compilation/flow.png)

*From build machine to target server*

1. Each binary was built on a Mac but targets a different system.
2. Linux builds are ELF files and the Windows build is a PE file.
3. Statically linked means no shared libraries are needed on the server.
4. `filepath.Join` uses the right separator on each target when the program runs there.

### 4.1 Shipping in a container

A static Linux binary fits into a tiny container image. Many teams build with `CGO_ENABLED=0 GOOS=linux` in one stage and copy only the binary into a minimal base image in the next stage. The final image can be a few megabytes because it holds nothing except your program and its certificates.

Try these changes yourself.

- Add `-ldflags="-s -w"` and compare the file sizes.
- Build for `GOOS=js GOARCH=wasm` and look at the output file type.
- Run the Linux binary inside a Docker container with `docker run`.

---

## 5. Common Mistakes

Most cross build failures have the same few causes.

- Depending on a cgo package and getting C compiler errors for the target.
- Forgetting the .exe suffix for Windows so users cannot double click the file.
- Building for amd64 when the server is arm64 and seeing exec format error.
- Hard coding path separators instead of using filepath.

> **Golden Rule**
> 
> Keep builds pure Go with `CGO_ENABLED=0` and check the target pair with `go tool dist list` before you ship.

---

## 6. Interview Questions

These test practical deployment knowledge.

| Question | Short answer |
|---|---|
| How do you cross compile in Go? | Set GOOS and GOARCH and run go build |
| Why can cgo break cross builds? | C code needs a C cross compiler for the target |
| What does CGO_ENABLED=0 give you? | A pure Go static binary |
| How do you list supported targets? | go tool dist list |
| What error shows a wrong GOARCH? | exec format error on the target |

---

## 7. Quick Revision

Five lines to keep.

- GOOS picks the operating system and GOARCH the processor.
- Any supported pair can be built from any machine.
- Pure Go code cross compiles with no extra tools.
- CGO_ENABLED=0 avoids C toolchain problems and makes static binaries.
- Check the result with the file command before shipping.

The next lesson **Embedding Files** shows how to put templates and assets inside that single binary.

