# Writing Files

*Go › File Handling and I/O*

Source: https://algorithmxlr8.io/languages/go/module-21-file-handling-and-io/go-writing-files

Writing a file in Go uses the same `os` package you read with. `os.WriteFile` replaces a whole file in one call. `os.Create` and `os.OpenFile` give you a file handle so you can write in many steps or add lines to the end. The hard part is not the call but choosing the right mode and making sure the data really lands on disk.

![Data in memory either replaces a file with os.WriteFile or os.Create or is added to the end with os.OpenFile and O_APPEND](../images/go-writing-files/overview.png)

*Replace a file or append to it*

This lesson covers the three ways to open a file for writing and the flags and permissions they take. You will see why the error from Close matters and how to replace a file safely with a temporary file and a rename. A full program keeps a tea garden log and a rate card.

---

## 1. Lost and Broken Files

A write that looks fine can still leave a broken file behind.

### 1.1 A story from Nagaon

> 💡 **Step by Step**
> 
> - Bhaskar runs a tea estate near Nagaon that records how many kilos each garden plucks every day.
> - His developer Mousumi wrote a Go tool that rewrites the rate card file every morning.
> - One day the power went off halfway through a write and the rate card was left half empty.
> - The billing tool read the broken file and printed invoices with no rate for orthodox tea.
> - Mousumi changed the tool to write a temporary file first and rename it so a reader always sees a complete file.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of the notice board at a railway station. The clerk does not erase the old timetable and write the new one by hand while passengers watch. He prints the new sheet in the office and swaps it in one move.
> 
> **Printing in the office is writing a temporary file. Swapping the sheet is `os.Rename`. Passengers are readers who see either the old timetable or the new one and never a half written board.**

---

## 2. Three Ways to Open for Writing

Each function suits a different job.

| Function | Behaviour | Use it for |
|---|---|---|
| `os.WriteFile(name, data, perm)` | Creates or truncates then writes all data | Small files written in one go |
| `os.Create(name)` | Creates or truncates and returns a file | Writing a new file in many steps |
| `os.OpenFile(name, flags, perm)` | Opens with the exact flags you choose | Appending and special modes |

### 2.1 Flags

Flags are combined with the bitwise OR operator. You need one access mode and any number of extras.

- `os.O_WRONLY` or `os.O_RDWR` picks write only or read and write.
- `os.O_CREATE` makes the file if it is missing.
- `os.O_APPEND` sends every write to the end of the file.
- `os.O_TRUNC` empties an existing file when it opens.
- `os.O_EXCL` with O_CREATE fails if the file already exists.

### 2.2 Permissions

The perm argument like `0o644` sets who can read and write a new file. 644 means the owner can read and write while everyone else can only read. The process umask removes bits from it so `os.Create` asks for 0o666 and usually gets `-rw-r--r--`.

---

## 3. Writing Methods

Once you have an `*os.File` you can write bytes or text or formatted lines.

- `f.Write(b)` writes a byte slice and returns the count and an error.
- `f.WriteString(s)` writes a string without converting it yourself.
- `fmt.Fprintf(f, ...)` writes formatted text because a file is an `io.Writer`.

---

## 4. Where Your Bytes Go

A successful Write does not mean the bytes are on the disk yet.

![f.Write puts data in the kernel page cache in RAM and f.Sync forces it to disk while a power cut before the flush loses the data](../images/go-writing-files/path.png)

*Writes land in the page cache before the disk*

1. Write copies your bytes into the kernel page cache and returns quickly.
2. The kernel flushes the cache to disk a little later.
3. `f.Sync()` forces the flush now and waits for the disk.
4. `f.Close()` can report a delayed write error so always check it on files you wrote.

### 4.1 Safe replace

To replace a file safely write a temporary file in the same folder and then rename it over the old name. On Linux and macOS a rename inside one file system is atomic.

![Write to a temp file then Sync and Close and then rename it over rates.txt so readers see only the old or new file](../images/go-writing-files/atomic.png)

*Temp file then rename gives an atomic replace*

---

## 5. Full Example

The program writes a rate card with WriteFile and a log with Create and then appends a line and safely replaces the rate card. It runs on any recent Go version and writes only inside a temporary folder.

```go
package main

import (
	"fmt"
	"os"
	"path/filepath"
)

func saveAtomic(path string, data []byte) error {
	tmp, err := os.CreateTemp(filepath.Dir(path), "rates-*.tmp")
	if err != nil {
		return err
	}
	if _, err := tmp.Write(data); err != nil {
		tmp.Close()
		os.Remove(tmp.Name())
		return err
	}
	if err := tmp.Sync(); err != nil {
		tmp.Close()
		os.Remove(tmp.Name())
		return err
	}
	if err := tmp.Close(); err != nil {
		os.Remove(tmp.Name())
		return err
	}
	return os.Rename(tmp.Name(), path)
}

func main() {
	dir, err := os.MkdirTemp("", "tea")
	if err != nil {
		panic(err)
	}
	defer os.RemoveAll(dir)

	rates := filepath.Join(dir, "rates.txt")
	if err := os.WriteFile(rates, []byte("CTC 210\n"), 0o644); err != nil {
		panic(err)
	}

	log := filepath.Join(dir, "plucking.log")
	f, err := os.Create(log)
	if err != nil {
		panic(err)
	}
	n, _ := f.WriteString("garden 1 plucked 420 kg\n")
	fmt.Fprintf(f, "garden %d plucked %d kg\n", 2, 380)
	if err := f.Close(); err != nil {
		panic(err)
	}
	fmt.Println("first write bytes:", n)

	af, err := os.OpenFile(log, os.O_APPEND|os.O_CREATE|os.O_WRONLY, 0o644)
	if err != nil {
		panic(err)
	}
	fmt.Fprintln(af, "garden 3 plucked 455 kg")
	if err := af.Close(); err != nil {
		panic(err)
	}

	if err := saveAtomic(rates, []byte("CTC 225\nOrthodox 340\n")); err != nil {
		panic(err)
	}

	logData, _ := os.ReadFile(log)
	rateData, _ := os.ReadFile(rates)
	fmt.Print("plucking.log:\n", string(logData))
	fmt.Print("rates.txt:\n", string(rateData))

	info, _ := os.Stat(log)
	fmt.Println("log permissions:", info.Mode().Perm())
	entries, _ := os.ReadDir(dir)
	fmt.Println("files in folder:", len(entries))
}
```

Save it as tea.go and run `go run tea.go` to get this output.

```plaintext
first write bytes: 24
plucking.log:
garden 1 plucked 420 kg
garden 2 plucked 380 kg
garden 3 plucked 455 kg
rates.txt:
CTC 225
Orthodox 340
log permissions: -rw-r--r--
files in folder: 2
```

1. `WriteString` reports 24 bytes for the first log line.
2. `Fprintf` adds the second line through the same handle.
3. OpenFile with O_APPEND adds the third line after reopening.
4. `saveAtomic` writes a temp file and renames it so the rate card changes in one step.
5. The folder ends with two files because the temp file was renamed and not left behind.

Try these changes yourself.

- Drop `os.O_APPEND` from the flags and see the first line overwritten.
- Add `os.O_EXCL` to the OpenFile call and print the error.
- Change the perm of WriteFile to `0o600` and print the mode of the rate card.

---

## 6. Common Mistakes

Writing bugs often show up only after a crash.

- Ignoring the error from Close on a file you wrote.
- Using O_WRONLY without O_APPEND and overwriting from the start.
- Writing the temp file in another folder so the rename crosses file systems and fails.
- Using `0644` without the `0o` prefix and forgetting it is octal. Both work but `0o` is clearer.

> **Golden Rule**
> 
> Check the error from Close on every file you write. For files others read use a temp file and a rename.

---

## 7. Interview Questions

These test whether you understand durability as well as syntax.

| Question | Short answer |
|---|---|
| Create versus OpenFile? | Create always truncates while OpenFile uses the flags you choose |
| How do you append to a file? | OpenFile with O_APPEND and O_CREATE and O_WRONLY |
| Does Write put data on disk? | Not always. It reaches the page cache and Sync forces the disk |
| Why check the Close error? | Delayed write errors can show up only at Close |
| What is the safest way to swap a file? | Write a temp file in the same folder then rename it |

---

## 8. Quick Revision

Keep these handy.

- WriteFile replaces a file in one call.
- Create truncates and OpenFile takes flags like O_APPEND.
- Perm 0o644 lets the owner write and others read.
- Sync flushes to disk and Close can return write errors.
- Temp file plus rename makes an atomic replace.

The next lesson **io.Reader and io.Writer** shows the two small interfaces behind files and network connections and buffers.

