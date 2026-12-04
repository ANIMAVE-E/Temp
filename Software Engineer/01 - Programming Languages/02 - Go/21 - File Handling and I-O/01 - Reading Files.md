# Reading Files

*Go › File Handling and I/O*

Source: https://algorithmxlr8.io/languages/go/module-21-file-handling-and-io/go-reading-files

Reading a file in Go comes down to two choices. For small files you call `os.ReadFile` and get every byte in one slice. For large files or line based data you open the file with `os.Open` and read it piece by piece. Both live in the standard `os` package.

![A file on disk is read whole with os.ReadFile when small or opened with os.Open and read in pieces when large](../images/go-reading-files/overview.png)

*Two ways to read a file in Go*

This lesson covers both ways and shows what happens at the end of a file. You will read a file in chunks and line by line and get its size with `Stat`. You will also learn how to check for a missing file the right way.

---

## 1. Why Reading Style Matters

The code to read a file is short. Picking the wrong style is what hurts.

### 1.1 A story from Morena

> 💡 **Step by Step**
> 
> - Devendra runs a mustard oil mill in Morena that buys seed from villages around the district.
> - His developer Rachna wrote a Go tool that reads the daily purchase ledger exported by the weighbridge.
> - She used `os.ReadFile` and it worked well for daily files of a few kilobytes.
> - At year end the accountant fed it a combined ledger of two gigabytes and the laptop ran out of memory.
> - Rachna switched to opening the file and reading it line by line so memory stayed flat at any size.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of a long ration register in a village shop. For a thin register you can photocopy all of it at once. For a thick one you turn page by page and note what you need.
> 
> **Photocopying the whole register is `os.ReadFile`. Turning one page at a time is opening the file and calling Read. Your finger marking the page is the file offset that the operating system keeps.**

---

## 2. Reading a Whole File

`os.ReadFile(name)` opens the file and reads every byte and closes it for you.

```go
data, err := os.ReadFile("mustard.txt")
if err != nil {
	return err
}
text := string(data)
```

- It returns a `[]byte` and an error.
- A successful read returns a nil error even though it reached the end of the file.
- Convert to a string only when you need text.
- Use it for config files and small inputs where the size is known to be small.

---

## 3. Opening and Reading in Pieces

`os.Open` returns an `*os.File` opened for reading only. The operating system gives it a file descriptor and keeps a position called the offset.

![Your program calls os.Open then f.Read into a buffer and defers f.Close while system calls reach the operating system file descriptor and the bytes on disk](../images/go-reading-files/open.png)

*What os.Open and Read do under the hood*

| Call | What it does |
|---|---|
| `f.Read(buf)` | Fills up to `len(buf)` bytes and moves the offset forward |
| `f.Seek(0, io.SeekStart)` | Moves the offset back to the start |
| `f.Stat()` | Returns name and size and mode and modification time |
| `f.Close()` | Releases the file descriptor |

### 3.1 Reaching the end

Read returns how many bytes it filled. When nothing is left it returns 0 and `io.EOF`. A Read can also return fewer bytes than the buffer holds before the end so always use `buf[:n]`.

![A 16 byte buffer reads the file in pieces of 16 bytes until the last 8 bytes and the fifth read returns 0 and io.EOF](../images/go-reading-files/chunks.png)

*Reading a 56 byte file in 16 byte pieces*

### 3.2 Line by line

Most text files are read one line at a time. Wrap the file in `bufio.NewScanner` and loop on `Scan`. The lesson on bufio covers it in depth.

---

## 4. Handling Errors

File errors are normal and your code must expect them.

- Check for a missing file with `errors.Is(err, fs.ErrNotExist)`.
- Check for a permission problem with `errors.Is(err, fs.ErrPermission)`.
- Always check the error from `scanner.Err()` after the loop ends.
- Never compare error strings because the text differs across operating systems.

---

## 5. Full Example

The program writes a small mustard ledger into a temporary folder and then reads it four ways. It runs on any recent Go version.

```go
package main

import (
	"bufio"
	"errors"
	"fmt"
	"io"
	"io/fs"
	"os"
	"path/filepath"
	"strings"
)

func main() {
	dir, err := os.MkdirTemp("", "ledger")
	if err != nil {
		panic(err)
	}
	defer os.RemoveAll(dir)

	path := filepath.Join(dir, "mustard.txt")
	data := "Kailaras 120 quintal\nJoura 85 quintal\nAmbah 140 quintal\n"
	if err := os.WriteFile(path, []byte(data), 0o644); err != nil {
		panic(err)
	}

	whole, err := os.ReadFile(path)
	if err != nil {
		panic(err)
	}
	fmt.Println("bytes read at once:", len(whole))

	f, err := os.Open(path)
	if err != nil {
		panic(err)
	}
	defer f.Close()

	buf := make([]byte, 16)
	n, err := f.Read(buf)
	fmt.Printf("first chunk: %q err=%v\n", buf[:n], err)

	if _, err := f.Seek(0, io.SeekStart); err != nil {
		panic(err)
	}
	scanner := bufio.NewScanner(f)
	line := 0
	for scanner.Scan() {
		line++
		fields := strings.Fields(scanner.Text())
		fmt.Printf("line %d: %s sent %s\n", line, fields[0], fields[1])
	}
	if err := scanner.Err(); err != nil {
		panic(err)
	}

	info, err := f.Stat()
	if err != nil {
		panic(err)
	}
	fmt.Println("file name:", info.Name(), "size:", info.Size())

	_, err = os.ReadFile(filepath.Join(dir, "wheat.txt"))
	fmt.Println("missing file is ErrNotExist:", errors.Is(err, fs.ErrNotExist))
}
```

Save it as ledger.go and run `go run ledger.go` for this output.

```plaintext
bytes read at once: 56
first chunk: "Kailaras 120 qui" err=<nil>
line 1: Kailaras sent 120
line 2: Joura sent 85
line 3: Ambah sent 140
file name: mustard.txt size: 56
missing file is ErrNotExist: true
```

1. `os.MkdirTemp` makes a fresh folder and the deferred `RemoveAll` cleans it up.
2. `os.ReadFile` returns all 56 bytes at once.
3. One Read with a 16 byte buffer returns the first 16 bytes only.
4. Seek moves back to the start so the scanner sees all three lines.
5. `Stat` reports the name and size and the missing wheat file matches `fs.ErrNotExist`.

Try these changes yourself.

- Loop on `f.Read` until `io.EOF` and count the chunks.
- Remove the Seek call and see which lines the scanner prints.
- Print `info.ModTime` and think about why the course demos avoid it.

---

## 6. Common Mistakes

These cause leaks and crashes in real tools.

- Forgetting `defer f.Close()` and running out of file descriptors in a loop.
- Using `buf` instead of `buf[:n]` and printing stale bytes.
- Treating `io.EOF` as a failure instead of the normal end.
- Reading a huge file with `os.ReadFile` and filling memory.

> **Golden Rule**
> 
> Close every file you open with a defer right after the error check. Read small files whole and stream large ones.

---

## 7. Interview Questions

These are common in Go screening rounds.

| Question | Short answer |
|---|---|
| ReadFile or Open? | ReadFile for small files and Open with streaming for large ones |
| What does Read return at the end? | Zero bytes and io.EOF |
| Why use buf[:n]? | Read may fill fewer bytes than the buffer holds |
| How do you detect a missing file? | errors.Is with fs.ErrNotExist |
| Why defer Close? | To free the file descriptor on every return path |

---

## 8. Quick Revision

Five points to keep.

- `os.ReadFile` reads the whole file into memory.
- `os.Open` gives a file you read in pieces.
- Read returns n bytes and `io.EOF` at the end.
- Seek moves the offset and Stat gives the size.
- Defer Close and check missing files with `fs.ErrNotExist`.

The next lesson **Writing Files** shows how to create and append to files with the right permissions.

