# Reading Input with fmt.Scan

*Go › Input and Output*

Source: https://algorithmxlr8.io/languages/go/module-4-input-and-output/go-reading-input-with-fmt-scan

Programs often need to read what a person types. The simplest way in Go is `fmt.Scan`. It reads words and numbers separated by spaces from standard input and stores each one in a variable you point it to.

![Keyboard text Revathi 4 38.5 goes into fmt.Scan which splits on spaces and fills name looms and rate through their addresses](../images/go-reading-input-with-fmt-scan/overview.png)

*fmt.Scan splitting a line into three variables*

This lesson shows how Scan and Scanln and Scanf read input and why each variable needs an ampersand. You will see how to check the count and error that Scan returns and what happens when the input has the wrong type.

---

## 1. Why Programs Read Input

Command line tools and practice problems on judge sites both read values from the keyboard or from a piped file.

### 1.1 A story from Erode

> 💡 **Step by Step**
> 
> - Senthil runs a handloom weaving unit in Erode and pays weavers by the metre.
> - Every evening he opened a spreadsheet and typed each weaver's metres by hand.
> - His niece Revathi wrote a Go tool that asks for a name and the looms and the rate and then the metres.
> - Senthil now types four values and the tool prints each weaver's earnings at once.

### 1.2 Filling labelled boxes

> 💡 **Think of It Like This**
> 
> Think of a sorting clerk at a post office with a row of numbered pigeon holes. Letters arrive one after another. The clerk drops the first letter into the first hole and the second into the second.
> 
> **fmt.Scan is that clerk. The typed words are the letters. The variables you pass are the pigeon holes. The ampersand gives the clerk the exact hole number so the letter lands in the right place.**

---

## 2. How fmt.Scan Works

Scan takes the addresses of the variables you want to fill.

```go
var name string
var looms int
n, err := fmt.Scan(&name, &looms)
```

- Input is split into tokens on spaces and tabs and newlines.
- Each token is converted to the type of the next variable.
- `n` is how many variables were filled.
- `err` is nil on success and explains the problem otherwise.
- Scan waits until it has filled every variable even if that takes several lines.

### 2.1 Why the ampersand

A function gets copies of the values you pass. To change your variable Scan needs its address. The `&` operator gives that address. Pointers get a full module later in the course.

![main passes the address of looms to fmt.Scan which writes 4 into that address so looms becomes 4](../images/go-reading-input-with-fmt-scan/pointer.png)

*Why Scan needs the address of a variable*

---

## 3. Scan and Scanln and Scanf

Three functions read standard input in slightly different ways.

![With input 12 newline 30 Scan reads both numbers while Scanln stops at the newline and Scanf follows a format string](../images/go-reading-input-with-fmt-scan/variants.png)

*How the three scan functions treat a newline*

| Function | Newline | Best for |
|---|---|---|
| fmt.Scan | Treated like a space | Reading a fixed number of values |
| fmt.Scanln | Stops reading | Values that must be on one line |
| fmt.Scanf | Must match the format | Input with a fixed pattern |

Each one has a twin that reads from a string instead of the keyboard. `fmt.Sscan` and `fmt.Sscanln` and `fmt.Sscanf` make testing easy.

```go
package main

import "fmt"

func main() {
	var a, b int
	n, err := fmt.Sscan("12\n30", &a, &b)
	fmt.Println("Sscan:", n, err, a, b)

	var c, d int
	n, err = fmt.Sscanln("12\n30", &c, &d)
	fmt.Println("Sscanln:", n, err, c, d)

	var loom string
	var metres int
	n, err = fmt.Sscanf("loom-7 woven 45m", "loom-%s woven %dm", &loom, &metres)
	fmt.Println("Sscanf:", n, err, loom, metres)
}
```

Running this file prints the output below.

```plaintext
Sscan: 2 <nil> 12 30
Sscanln: 1 unexpected newline 12 0
Sscanf: 2 <nil> 7 45
```

---

## 4. A Weaver Earnings Program

Revathi's tool reads three values and then one more. Any recent Go release can run it.

```go
package main

import "fmt"

func main() {
	var name string
	var looms int
	var rate float64

	fmt.Print("Weaver name, looms and rate per metre: ")
	n, err := fmt.Scan(&name, &looms, &rate)
	fmt.Println()
	fmt.Println("Values read:", n, "Error:", err)
	fmt.Printf("%s runs %d looms at Rs %.2f per metre\n", name, looms, rate)

	var metres int
	fmt.Print("Metres woven today: ")
	n, err = fmt.Scan(&metres)
	fmt.Println()
	fmt.Println("Values read:", n, "Error:", err)
	fmt.Printf("Earnings: Rs %.2f\n", float64(metres)*rate)
}
```

Save it as looms.go. To feed input without typing run this command.

```bash
printf 'Revathi 4\n38.5\n120\n' | go run looms.go
```

The output is below. The extra Println moves to a new line because piped input does not echo.

```plaintext
Weaver name, looms and rate per metre: 
Values read: 3 Error: <nil>
Revathi runs 4 looms at Rs 38.50 per metre
Metres woven today: 
Values read: 1 Error: <nil>
Earnings: Rs 4620.00
```

1. The first Scan fills three variables even though the rate sits on the next line.
2. `n` is 3 and `err` is nil so every value is valid.
3. The second Scan reads 120 metres.
4. 120 times 38.5 gives 4620 rupees.

### 4.1 When the input is wrong

Feed `Revathi four 38.5` instead and Scan stops at the word four.

```plaintext
Weaver name, looms and rate per metre: 
Values read: 1 Error: expected integer
Revathi runs 0 looms at Rs 0.00 per metre
Metres woven today: 
Values read: 0 Error: expected integer
Earnings: Rs 0.00
```

Only the name was read so `n` is 1. The bad word stays in the input so the next Scan fails too. Always check `err` before using the values.

Try these changes yourself.

- Replace the first Scan with Scanln and feed the same input split over two lines.
- Print a clear message and stop when err is not nil.
- Read the metres with Scanf using the format `"%dm"` and type 120m.

---

## 5. Common Mistakes

These cause most input bugs.

- Forgetting the ampersand. Scan returns an error and the variable never changes.
- Ignoring the error and using zero values from bad input.
- Using Scan to read a full name with spaces. It stops at the first space.
- Reading huge inputs with Scan on judge sites where it is slow. The next lesson shows a faster way.

> **Golden Rule**
> 
> Pass addresses with the ampersand and check the error after every Scan call.

---

## 6. Interview Questions

Input questions come up in coding round setups.

| Question | Short answer |
|---|---|
| Why does Scan need &x? | It must write into your variable so it needs its address |
| How does Scan treat newlines? | As spaces between tokens |
| How is Scanln different? | It stops at the end of the line |
| What does Scan return? | The count of filled values and an error |
| How can you test scanning without a keyboard? | Use Sscan on a string or pipe input |

---

## 7. Quick Revision

Keep these points in mind before moving on.

- fmt.Scan splits input on spaces and newlines.
- Pass each variable with & so Scan can fill it.
- Check the count and the error after scanning.
- Scanln stops at a newline and Scanf follows a pattern.
- Sscan and friends read from a string for easy testing.

The next lesson **Reading Lines with bufio.Scanner** reads whole lines quickly including names with spaces.

