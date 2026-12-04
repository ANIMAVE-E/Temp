# Buffered I/O with bufio

*Go › File Handling and I/O*

Source: https://algorithmxlr8.io/languages/go/module-21-file-handling-and-io/go-buffered-io-with-bufio

The `bufio` package puts a block of memory between your code and a slow reader or writer. Instead of sending every tiny write straight to a file or socket it collects bytes and sends them in large chunks. On the read side it fills a buffer once and lets you take lines or words from it. Fewer system calls means much faster programs.

![Without bufio a thousand small Fprintf calls make a thousand writes while with bufio.Writer a 4 KB buffer turns them into five large writes](../images/go-buffered-io-with-bufio/overview.png)

*A buffer turns many small writes into a few big ones*

This lesson covers `bufio.Writer` and why it must be flushed and `bufio.Reader` for reading up to a delimiter. You will also use `bufio.Scanner` to split input into lines or words. A full program counts how many real writes a buffer saves.

---

## 1. Why Small Writes Are Slow

Each call to Write on a file asks the operating system to do work. That trip costs far more than copying a few bytes in memory.

### 1.1 A story from Nainital

> 💡 **Step by Step**
> 
> - Harish runs a boat rental counter on the lake in Nainital with two stands at Mallital and Tallital.
> - His developer Bhavna wrote a Go tool that writes one log line for every boat trip of the season.
> - Exporting a year of trips took almost a minute on the small cloud server.
> - Profiling showed most of the time inside the write system call for tiny lines.
> - Bhavna wrapped the file in `bufio.NewWriter` and the export finished in under two seconds.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of a milkman who collects milk from houses in a lane. He does not ride to the dairy after every house. He fills his big can and rides once when it is full.
> 
> **Each house is one small write. The can is the buffer. The ride to the dairy is the real system call. Riding with a half full can at the end of the day is Flush.**

---

## 2. bufio.Writer

`bufio.NewWriter(w)` wraps any `io.Writer` with a 4096 byte buffer. `NewWriterSize` lets you pick another size.

![Each Fprintf adds to the buffer and when it is full one Write goes to the real writer and Flush at the end sends the rest](../images/go-buffered-io-with-bufio/writer.png)

*How bufio.Writer decides when to write*

| Method | What it does |
|---|---|
| `Write` and `WriteString` | Copy bytes into the buffer |
| `Flush()` | Sends whatever is in the buffer to the real writer |
| `Buffered()` | Bytes waiting in the buffer |
| `Available()` | Free space left in the buffer |

Data in the buffer is not in the file. If the program exits without Flush those bytes are simply lost. Always call `Flush` and check its error before closing the file.

---

## 3. bufio.Reader

`bufio.NewReader(r)` reads a large chunk from the source and serves smaller pieces from memory.

- `ReadString(delim)` returns text up to and including the delimiter.
- `ReadByte` and `ReadRune` read one byte or one character.
- `Peek(n)` looks at the next n bytes without moving forward.

---

## 4. bufio.Scanner

A Scanner is the easiest way to walk through text. You call `Scan` in a loop and read each token with `Text`.

![A text file is read through a bufio.Reader into a Scanner whose split function gives one line or one word per Scan](../images/go-buffered-io-with-bufio/scanner.png)

*A Scanner splits buffered input into tokens*

| Split function | Token |
|---|---|
| `bufio.ScanLines` | One line without the newline. This is the default |
| `bufio.ScanWords` | One word separated by spaces |
| `bufio.ScanRunes` | One UTF 8 character |

A Scanner refuses lines longer than 64 KB by default and stops with an error. Call `sc.Buffer` with a bigger size if you expect long lines. Always check `sc.Err()` after the loop.

---

## 5. Full Example

The program counts real writes with and without a buffer and then reads a boat log three ways. It needs Go 1.22 or newer for `range 1000`.

```go
package main

import (
	"bufio"
	"fmt"
	"strings"
)

type callCounter struct {
	calls int
}

func (c *callCounter) Write(p []byte) (int, error) {
	c.calls++
	return len(p), nil
}

func main() {
	direct := &callCounter{}
	for i := range 1000 {
		fmt.Fprintf(direct, "boat %d returned\n", i)
	}
	fmt.Println("writes without bufio:", direct.calls)

	under := &callCounter{}
	w := bufio.NewWriterSize(under, 4096)
	for i := range 1000 {
		fmt.Fprintf(w, "boat %d returned\n", i)
	}
	fmt.Println("writes before Flush:", under.calls, "buffered bytes:", w.Buffered())
	if err := w.Flush(); err != nil {
		panic(err)
	}
	fmt.Println("writes after Flush:", under.calls)

	log := "Mallital pedal 4\nTallital row 6\nMallital row 3\n"
	r := bufio.NewReader(strings.NewReader(log))
	first, _ := r.ReadString('\n')
	fmt.Printf("ReadString: %q\n", first)

	sc := bufio.NewScanner(r)
	sc.Split(bufio.ScanWords)
	words := 0
	for sc.Scan() {
		words++
	}
	fmt.Println("words in the rest:", words)

	lines := bufio.NewScanner(strings.NewReader(log))
	total := 0
	for lines.Scan() {
		var stand, kind string
		var hours int
		fmt.Sscan(lines.Text(), &stand, &kind, &hours)
		total += hours
	}
	fmt.Println("boat hours today:", total)
}
```

Save it as boats.go and run `go run boats.go` to get this output.

```plaintext
writes without bufio: 1000
writes before Flush: 4 buffered bytes: 1506
writes after Flush: 5
ReadString: "Mallital pedal 4\n"
words in the rest: 6
boat hours today: 13
```

1. Without a buffer every Fprintf becomes one Write so the count is 1000.
2. With a 4096 byte buffer the lines fill it four times and 1506 bytes are still waiting.
3. Flush sends those bytes in a fifth write.
4. `ReadString` returns the first line including its newline.
5. The word scanner continues from the same reader and finds six words in the last two lines.
6. A line scanner with `fmt.Sscan` adds the hours to get 13.

Try these changes yourself.

- Remove the Flush call and print the count again.
- Change the buffer size to 64 KB and see how many writes remain.
- Use `bufio.ScanRunes` on the text `नैनीताल` and compare the rune count with its byte length.

---

## 6. Common Mistakes

Buffering bugs usually lose data quietly.

- Forgetting `Flush` so the end of the file is missing.
- Wrapping one file in two separate bufio readers and losing data held in the first buffer.
- Ignoring `sc.Err()` and missing a line that went past the limit.
- Buffering a network reply that must be sent at once and then wondering why the client waits.

> **Golden Rule**
> 
> Every `bufio.Writer` needs a Flush with its error checked. Defer it right after creating the writer only if you also handle that error.

---

## 7. Interview Questions

These test understanding of system calls and buffering.

| Question | Short answer |
|---|---|
| Why is bufio faster? | It turns many small system calls into a few large ones |
| Default buffer size of bufio.Writer? | 4096 bytes |
| What happens without Flush? | Bytes left in the buffer never reach the writer |
| Default token of bufio.Scanner? | One line without the newline |
| Longest line a Scanner accepts by default? | 64 KB unless you call Buffer |

---

## 8. Quick Revision

Keep these lines in mind.

- bufio adds a memory buffer in front of a reader or writer.
- bufio.Writer must be flushed or data is lost.
- bufio.Reader offers ReadString and Peek and ReadRune.
- bufio.Scanner splits input into lines or words or runes.
- Check Flush errors and Scanner errors every time.

The next lesson **Working with Directories** shows how to create and list and walk folders.

