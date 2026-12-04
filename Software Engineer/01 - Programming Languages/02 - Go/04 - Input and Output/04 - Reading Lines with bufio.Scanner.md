# Reading Lines with bufio.Scanner

*Go › Input and Output*

Source: https://algorithmxlr8.io/languages/go/module-4-input-and-output/go-reading-lines-with-bufio-scanner

fmt.Scan reads one word at a time and stops at spaces. Real input often comes as whole lines such as a full name or an address or a log entry. The `bufio.Scanner` type reads input line by line and does it quickly because it pulls data in large chunks.

![Standard input flows in big chunks into the bufio Scanner buffer which hands one line at a time to scanner.Text for your code](../images/go-reading-lines-with-bufio-scanner/overview.png)

*How bufio.Scanner hands out one line at a time*

This lesson shows the standard scanning loop and how to check for errors after it. You will learn to split input into words instead of lines and how to handle very long lines.

---

## 1. Why Read Whole Lines

Names and addresses contain spaces. A word based reader cuts them into pieces.

### 1.1 A story from Etawah

> 💡 **Step by Step**
> 
> - Harish runs a bus booking counter in Etawah and keeps a list of passenger names in a text file.
> - His first tool used fmt.Scan and printed Ramesh and Kumar and Gupta as three separate passengers.
> - His developer Shabnam switched to bufio.Scanner so each full line became one passenger.
> - The count matched the seats sold and the tool also skipped blank lines in the file.

### 1.2 A tea stall with a large kettle

> 💡 **Think of It Like This**
> 
> Think of a tea stall at Etawah bus stand. The owner boils a large kettle once and pours one glass at a time as each customer arrives. Boiling a fresh pot for every glass would be far slower.
> 
> **The kettle is the scanner buffer filled in one large read. Each glass is one line handed to your code by Text. Reading in big batches is why the scanner is fast.**

---

## 2. The Scanning Loop

Every program that uses a scanner follows the same three steps.

```go
scanner := bufio.NewScanner(os.Stdin)
for scanner.Scan() {
	line := scanner.Text()
	fmt.Println(line)
}
if err := scanner.Err(); err != nil {
	fmt.Println("read error:", err)
}
```

![scanner.Scan returns true while lines remain and Text reads each line then when Scan returns false scanner.Err tells a normal end from a real error](../images/go-reading-lines-with-bufio-scanner/loop.png)

*The scan loop and the final error check*

1. `bufio.NewScanner` wraps any reader such as standard input or a file.
2. `Scan` moves to the next line and returns false at the end of input or on an error.
3. `Text` returns the current line without the newline character.
4. `Err` after the loop tells you whether the loop ended normally.

The loop uses `for` in its while style. Module 5 explains loops in detail.

---

## 3. Choosing How to Split

By default the scanner splits on lines. Call `Split` before the first Scan to change that.

![The same text gives one token with ScanLines and five tokens with ScanWords and one token per character with ScanRunes](../images/go-reading-lines-with-bufio-scanner/split.png)

*Three split functions on the same text*

| Split function | Each token is |
|---|---|
| bufio.ScanLines | One line without the newline. This is the default |
| bufio.ScanWords | One word separated by spaces |
| bufio.ScanRunes | One UTF-8 character |
| bufio.ScanBytes | One byte |

---

## 4. Very Long Lines

A scanner holds each token in a buffer that can grow up to 64 KB unless you change it. A longer line stops the loop and Err reports the problem.

```plaintext
bufio.Scanner: token too long
```

Raise the limit with `scanner.Buffer` before scanning.

```go
scanner.Buffer(make([]byte, 1024*1024), 1024*1024)
```

Competitive programmers often add this line for problems with huge single line inputs.

---

## 5. A Passenger List Program

Shabnam's tool reads names from standard input and then counts words in a route string. Any recent Go release can run it.

```go
package main

import (
	"bufio"
	"fmt"
	"os"
	"strings"
)

func main() {
	scanner := bufio.NewScanner(os.Stdin)
	count := 0
	for scanner.Scan() {
		line := strings.TrimSpace(scanner.Text())
		if line == "" {
			continue
		}
		count++
		fmt.Printf("%d. %s (%d bytes)\n", count, line, len(line))
	}
	if err := scanner.Err(); err != nil {
		fmt.Println("read error:", err)
	}
	fmt.Println("Passengers:", count)

	words := bufio.NewScanner(strings.NewReader("Etawah to Agra 120 km"))
	words.Split(bufio.ScanWords)
	total := 0
	for words.Scan() {
		total++
	}
	fmt.Println("Words in route:", total)
}
```

Save it as riders.go and feed it four lines with one blank line in the middle.

```bash
printf 'Neelam Yadav\nRamesh Kumar Gupta\n\nFatima Bano\n' | go run riders.go
```

```plaintext
1. Neelam Yadav (12 bytes)
2. Ramesh Kumar Gupta (18 bytes)
3. Fatima Bano (11 bytes)
Passengers: 3
Words in route: 5
```

1. Each full name with its spaces arrives as one line.
2. `strings.TrimSpace` removes stray spaces and the blank line is skipped with `continue`.
3. The count shows three real passengers.
4. `len(line)` counts bytes so the space inside each name is counted too.
5. A second scanner reads from a string with `strings.NewReader` and ScanWords finds five words.

Try these changes yourself.

- Save the names in a file and run `go run riders.go < names.txt`.
- Switch the second scanner to `bufio.ScanRunes` and count characters.
- Feed a 70000 character line and print the error from Err.

---

## 6. Common Mistakes

These bugs are common in scanner code.

- Skipping the Err check so a long line silently ends the loop early.
- Calling Text before the first Scan and getting an empty string.
- Mixing fmt.Scan and a scanner on the same input. Each buffers data the other never sees.
- Keeping the slice from `scanner.Bytes` after the next Scan. The scanner reuses that memory.

> **Golden Rule**
> 
> Always pair a scan loop with a scanner.Err check and use one reader per input stream.

---

## 7. Interview Questions

Scanner questions appear in Go practical rounds.

| Question | Short answer |
|---|---|
| Why is bufio.Scanner faster than fmt.Scan? | It reads input in large chunks into a buffer |
| What does Scan return? | true while a token is ready and false at the end or on error |
| How do you read words instead of lines? | Call Split with bufio.ScanWords |
| What is the default token limit? | 64 KB unless you raise it with Buffer |
| How do you tell end of input from an error? | Check scanner.Err after the loop |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- bufio.NewScanner wraps any reader and reads it in chunks.
- Loop with for scanner.Scan and read each line with Text.
- Check scanner.Err after the loop.
- Split changes tokens to words or runes or bytes.
- Use Buffer to allow lines longer than 64 KB.

The next lesson **Command Line Arguments** reads values passed to the program when it starts.

