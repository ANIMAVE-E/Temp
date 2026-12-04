# Command Line Arguments

*Go › Input and Output*

Source: https://algorithmxlr8.io/languages/go/module-4-input-and-output/go-command-line-arguments

Command line arguments are the words you type after a program name when you start it. They let one binary behave differently on each run without asking questions. Go gives you the raw words in `os.Args` and a neat parser for named options in the `flag` package.

![The command invoice qty 4 gst 3 is split by the operating system into the os.Args slice and flag.Parse turns it into qty 4 and gst true with 3 left over](../images/go-command-line-arguments/overview.png)

*From a typed command to parsed values*

This lesson covers `os.Args` and the flag package. You will define typed flags with defaults and help text and read leftover positional values and see what happens when a user types a bad value.

---

## 1. Why Programs Take Arguments

Tools that run from scripts or cron jobs cannot stop and ask questions. Everything they need must arrive when they start.

### 1.1 A story from Faizabad

> 💡 **Step by Step**
> 
> - Alok runs a sweet shop in Faizabad that sends boxes to temples and weddings around Ayodhya.
> - His invoice tool asked four questions every time and staff typed the answers by hand.
> - His developer Zoya changed it to read flags so a single line printed any invoice.
> - Now a shell script prints the whole day's invoices in one go with a different line for each order.

### 1.2 An order slip

> 💡 **Think of It Like This**
> 
> Think of a printed order slip at a sweet shop with labelled boxes for quantity and rate and a tick box for GST. The customer fills the slip once and hands it over. Nobody has to ask anything.
> 
> **Flags are the labelled boxes on the slip. The tick box is a bool flag. Anything written below the boxes is a positional argument. flag.Parse is the cashier who reads the whole slip in one go.**

---

## 2. Raw Arguments with os.Args

`os.Args` is a slice of strings. The first element is the program path and the rest are the words the user typed.

- `os.Args[0]` is the program path such as ./invoice.
- `os.Args[1:]` holds every argument as a string.
- `len(os.Args)` is one more than the number of arguments.
- Numbers arrive as text so convert them with strconv.Atoi and check the error.

With go run the path in `os.Args[0]` points to a temporary build folder. Build a binary when the program name matters.

---

## 3. Named Options with flag

The flag package turns `-qty 4` style options into typed values.

```go
qty := flag.Int("qty", 1, "number of boxes")
gst := flag.Bool("gst", false, "add 5 percent GST")
flag.Parse()
fmt.Println(*qty, *gst)
```

![Flags are defined then flag.Parse fills known flags through pointers and puts leftover words in flag.Args or prints an error and usage for a bad value](../images/go-command-line-arguments/parse.png)

*What flag.Parse does with the arguments*

1. Each definition takes a name and a default and a help line.
2. It returns a pointer so you read the value with a star such as `*qty`.
3. `flag.Parse` must run before you read any flag.
4. Words after the flags are returned by `flag.Args()`.

### 3.1 Ways to write a flag

A flag can be written as `-qty 4` or `-qty=4` or `--qty 4`. A bool flag alone such as `-gst` means true and `-gst=false` turns it off.

### 3.2 Where parsing stops

Parsing stops at the first word that is not a flag. Everything after it goes into `flag.Args()` even if it starts with a dash.

![For the words qty 4 then 3 then gst the parser reads qty 4 and stops at 3 so 3 and gst are left in flag.Args as plain text](../images/go-command-line-arguments/forms.png)

*Parsing stops at the first word that is not a flag*

---

## 4. An Invoice Program

Zoya's invoice tool uses four flags and one optional positional value for delivery days. Any recent Go release can run it.

```go
package main

import (
	"flag"
	"fmt"
	"os"
	"strconv"
)

func main() {
	shop := flag.String("shop", "Ayodhya Sweets", "name printed on the invoice")
	qty := flag.Int("qty", 1, "number of boxes")
	rate := flag.Float64("rate", 250, "price of one box in rupees")
	gst := flag.Bool("gst", false, "add 5 percent GST")
	flag.Parse()

	total := float64(*qty) * *rate
	if *gst {
		total = total * 1.05
	}
	fmt.Printf("%s: %d boxes at Rs %.2f = Rs %.2f\n", *shop, *qty, *rate, total)

	extra := flag.Args()
	fmt.Println("Extra arguments:", len(extra), extra)
	if len(extra) > 0 {
		days, err := strconv.Atoi(extra[0])
		fmt.Println("Delivery in days:", days, "error:", err)
	}
	fmt.Println("Raw os.Args count:", len(os.Args))
}
```

Build it with `go build -o invoice` and run it three ways.

```plaintext
$ ./invoice
Ayodhya Sweets: 1 boxes at Rs 250.00 = Rs 250.00
Extra arguments: 0 []
Raw os.Args count: 1
$ ./invoice -qty 4 -rate 320 -gst 3
Ayodhya Sweets: 4 boxes at Rs 320.00 = Rs 1344.00
Extra arguments: 1 [3]
Delivery in days: 3 error: <nil>
Raw os.Args count: 7
$ ./invoice -shop "Zoya Bakers" -qty=2 two
Zoya Bakers: 2 boxes at Rs 250.00 = Rs 500.00
Extra arguments: 1 [two]
Delivery in days: 0 error: strconv.Atoi: parsing "two": invalid syntax
Raw os.Args count: 5
```

1. With no flags every default is used.
2. Four boxes at 320 rupees make 1280 and GST lifts it to 1344.
3. The 3 after the flags lands in flag.Args and converts to a number.
4. `-qty=2` works as well as `-qty 2`.
5. The word two fails to convert so Atoi returns 0 and an error.
6. `os.Args` counts every word including the program name.

### 4.1 Free help text

Run `./invoice -h` and the flag package prints usage built from your help lines.

```plaintext
Usage of ./invoice:
  -gst
    	add 5 percent GST
  -qty int
    	number of boxes (default 1)
  -rate float
    	price of one box in rupees (default 250)
  -shop string
    	name printed on the invoice (default "Ayodhya Sweets")
```

A bad value such as `-qty many` prints `invalid value "many" for flag -qty: parse error` followed by the same usage and the program exits with status 2.

Try these changes yourself.

- Add a `-customer` string flag and print it on the invoice.
- Run `./invoice -gst=false -qty 3` and check the total.
- Put the 3 before the flags and see the flags land in flag.Args instead.

---

## 5. Common Mistakes

These trip up most first command line tools.

- Reading a flag before calling flag.Parse and getting only the starting value.
- Forgetting the star and printing a pointer address instead of the value.
- Placing positional words before flags so parsing stops early.
- Reading os.Args[1] without checking the length first and crashing.

> **Golden Rule**
> 
> Define every option with the flag package and a clear help line. Users get free usage text and you get typed values.

---

## 6. Interview Questions

These come up when interviewers ask about building CLIs in Go.

| Question | Short answer |
|---|---|
| What is os.Args[0]? | The path of the running program |
| What does flag.Int return? | A pointer to an int that Parse fills |
| How do you read leftover words after flags? | flag.Args() |
| How do you get help text for flags? | Run the program with -h |
| What happens on a bad flag value? | An error and usage are printed and the program exits with status 2 |

---

## 7. Quick Revision

Keep these points in mind before moving on.

- os.Args holds the program path and every argument as strings.
- flag.String and flag.Int and flag.Bool define typed options.
- Call flag.Parse before reading flags through their pointers.
- flag.Args returns positional words after the flags.
- -h prints usage built from your help lines.

This completes Module 4. The next lesson **If and Else** starts Module 5 and shows how Go programs make decisions.

