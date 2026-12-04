# Printing with fmt

*Go › Input and Output*

Source: https://algorithmxlr8.io/languages/go/module-4-input-and-output/go-printing-with-fmt

The fmt package is how Go programs print text. It turns numbers and strings and other values into readable characters and sends them to the terminal or into a string or into a file. Nine functions cover almost every need and their names follow one simple pattern.

![Values go through fmt which formats them and sends them to standard output with Print or into a string with Sprint or to any writer with Fprint](../images/go-printing-with-fmt/overview.png)

*Where the three fmt families send their text*

This lesson explains the Print and Sprint and Fprint families and the spacing rules that surprise beginners. You will also meet Printf briefly before the next lesson covers format verbs in depth.

---

## 1. Why Printing Needs Care

Printing looks trivial until a receipt has missing spaces or a log line runs into the next one.

### 1.1 A story from Dharwad

> 💡 **Step by Step**
> 
> - Girish runs a bookshop near the university in Dharwad and prints a small slip for every sale.
> - His first slip used `fmt.Print` and the title ran straight into the price.
> - Two slips also printed on one line because nothing added a newline.
> - His developer Sudha switched to Println and Printf and every slip came out neat.

### 1.2 Three ways to send a letter

> 💡 **Think of It Like This**
> 
> Think of a letter you have written. You can read it aloud in the shop or keep it in your drawer or post it to any address.
> 
> **Print reads it aloud on the terminal. Sprint keeps it in a drawer as a string. Fprint posts it to any address you give such as a file or a network connection.**

---

## 2. The Naming Pattern

Every print function name has a start and an ending. Learn both parts and you know all nine.

![The start of the name picks the destination Print Sprint or Fprint and the ending picks the style ln or f or nothing](../images/go-printing-with-fmt/suffix.png)

*How fmt function names are built*

| Function | Destination | Style |
|---|---|---|
| Print and Println and Printf | Standard output | Plain or line or format |
| Sprint and Sprintln and Sprintf | Returned as a string | Plain or line or format |
| Fprint and Fprintln and Fprintf | Any io.Writer | Plain or line or format |

---

## 3. Spacing Rules

Println and Print treat spaces differently and this is the part most people get wrong.

![Println always adds spaces and a newline while Print adds a space only when neither neighbour is a string](../images/go-printing-with-fmt/spacing.png)

*When fmt adds a space between values*

- `Println` puts a space between every pair of values and a newline at the end.
- `Print` adds a space only between two values that are both not strings.
- `Print` never adds a newline. Add `"\n"` yourself.
- `Printf` adds nothing at all. The format string controls every character.

---

## 4. A First Look at Printf

Printf takes a format string with placeholders called verbs. Each verb is replaced by the next value in order.

```go
fmt.Printf("%s x %d = Rs %.2f\n", title, copies, total)
```

- `%s` prints a string and `%d` prints a whole number.
- `%.2f` prints a float with two digits after the point.
- `\n` ends the line because Printf never adds one.

The next lesson lists all the common verbs and the width and padding options.

---

## 5. Sprint and Fprint

You often need formatted text without printing it straight away.

- `fmt.Sprintf` returns the text so you can save it or send it or measure it.
- `fmt.Fprintln(os.Stdout, ...)` writes to standard output like Println.
- `fmt.Fprintln(os.Stderr, ...)` writes to the error stream which tools treat separately.
- `fmt.Errorf` works like Sprintf but returns an error value.

---

## 6. A Bookshop Slip Program

Sudha's test program tries every family and both spacing rules. Any recent Go release can run it.

```go
package main

import (
	"fmt"
	"os"
)

func main() {
	title := "Kannada Grammar"
	copies := 3
	price := 245.5

	fmt.Println("Book:", title, "Copies:", copies)

	fmt.Print("Dharwad", "Books", "\n")
	fmt.Print(copies, 12, "\n")
	fmt.Print("Shelf", 4, 7, "B", "\n")

	fmt.Printf("%s x %d = Rs %.2f\n", title, copies, price*float64(copies))

	line := fmt.Sprintf("%d copies of %s", copies, title)
	fmt.Println("Saved line:", line, "length:", len(line))

	tag := fmt.Sprint("Rack", 2, "Row", 5)
	fmt.Println(tag)

	fmt.Fprintln(os.Stdout, "Written to standard output")

	err := fmt.Errorf("only %d copies left of %s", 1, title)
	fmt.Println("Error:", err)
}
```

Save it as books.go and run `go run books.go` to see this output.

```plaintext
Book: Kannada Grammar Copies: 3
DharwadBooks
3 12
Shelf4 7B
Kannada Grammar x 3 = Rs 736.50
Saved line: 3 copies of Kannada Grammar length: 27
Rack2Row5
Written to standard output
Error: only 1 copies left of Kannada Grammar
```

1. Println puts spaces between all four values.
2. Print joins two strings with no space so Dharwad and Books touch.
3. Two numbers next to each other get one space so 3 and 12 are apart.
4. In the shelf line only 4 and 7 are both numbers so only they get a space.
5. Printf builds the price line exactly as the format string says.
6. Sprintf and Sprint return strings and Errorf returns an error with the same formatting.

Try these changes yourself.

- Remove the `"\n"` from the first Print call and see the lines join.
- Print the error with `fmt.Fprintln(os.Stderr, err)` and run with `2>/dev/null`.
- Change `%.2f` to `%.0f` and check the rounding.

---

## 7. Common Mistakes

These cause messy output in logs and receipts.

- Forgetting `\n` at the end of Printf.
- Using Println with a format string and seeing the verbs printed as text.
- Expecting Print to add spaces between strings.
- Building strings with many `+` signs when Sprintf would be clearer.

> **Golden Rule**
> 
> Use Println for quick output and Printf when layout matters. go vet warns when a Println call contains a format verb.

---

## 8. Interview Questions

These checks come up in Go fundamentals rounds.

| Question | Short answer |
|---|---|
| Print or Println for spaces? | Println always adds spaces and Print only between non strings |
| What does Sprintf return? | A formatted string instead of printing it |
| How do you print to standard error? | fmt.Fprintln(os.Stderr, ...) |
| Does Printf add a newline? | No. Add \n to the format string |
| What does fmt.Errorf return? | An error value with formatted text |

---

## 9. Quick Revision

Keep these points in mind before moving on.

- Print goes to the terminal and Sprint returns a string and Fprint writes to any writer.
- ln adds spaces and a newline and f uses a format string.
- Print puts a gap just between two non string values.
- Printf prints exactly what the format string says.
- fmt.Errorf builds an error with the same verbs as Sprintf.

The next lesson **Format Verbs** covers every common verb along with width and precision and padding.

