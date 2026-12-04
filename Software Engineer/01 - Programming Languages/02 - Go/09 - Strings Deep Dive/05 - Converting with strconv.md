# Converting with strconv

*Go › Strings Deep Dive*

Source: https://algorithmxlr8.io/languages/go/module-9-strings-deep-dive/go-converting-with-strconv

Everything that arrives from a form or a file or a URL is text. Before you can add or compare it you must turn it into a number or a bool. The `strconv` package does these conversions in both directions and reports clear errors when text is not a valid number.

![Atoi parses the form text 12 into an int with a nil error or returns ErrSyntax for letters and Itoa turns the int back into text](../images/go-converting-with-strconv/overview.png)

*Text to number and back with strconv*

This lesson covers parsing integers and floats and bools and formatting them back into text. You will read the error values that strconv returns. You will also see why `string(65)` is not the way to turn a number into text.

---

## 1. Why Conversion Needs Care

Users type mistakes and programs must catch them.

### 1.1 A story from Patiala

> 💡 **Step by Step**
> 
> - Harjit sells phulkari dupattas online from his shop in Patiala.
> - His order form sent quantity and price and PIN code as plain text.
> - One customer typed the letter O instead of zero in the PIN code and the order crashed the billing step.
> - Mandeep added strconv with error checks and wrong fields now return a friendly message.

### 1.2 A currency exchange counter

> 💡 **Think of It Like This**
> 
> At a currency exchange counter the clerk checks every note before converting it. A torn note is refused with a reason. A note bigger than the counter can handle is refused with a different reason. A good note is exchanged and you get a receipt.
> 
> **The note is the input text. Converting it is a parse function. The torn note is a syntax error and the oversized note is a range error. The receipt is the number together with a nil error.**

---

## 2. Parsing Text

Parse functions return a value and an error.

| Function | Example | Result |
|---|---|---|
| `Atoi` | `Atoi("12")` | 12 as an int |
| `ParseInt` | `ParseInt("ff", 16, 64)` | 255 as an int64 |
| `ParseFloat` | `ParseFloat("1499.50", 64)` | 1499.5 as a float64 |
| `ParseBool` | `ParseBool("true")` | true as a bool |

ParseInt takes a base and a bit size. Base 10 is normal decimal and base 16 reads hex. A base of 0 lets prefixes like 0x decide. The bit size says which integer type the result must fit.

---

## 3. Reading the Errors

Every parse error is a `*strconv.NumError`.

![ParseInt first checks whether the text can be read and returns ErrSyntax if not and then checks the bit size and returns ErrRange if the value is too big](../images/go-converting-with-strconv/errors.png)

*Two kinds of parse error*

The error message names the function and the input and the reason. You can test the reason with `errors.Is(err, strconv.ErrSyntax)` or `errors.Is(err, strconv.ErrRange)`. A syntax error means the text has characters that are not part of a number. A range error means the number is valid but too large for the bit size you requested.

Always check the error. When parsing fails the value is zero or the closest limit and that can look like a real result.

---

## 4. Formatting Numbers

Going the other way is just as easy.

- `strconv.Itoa(1200)` gives the text 1200.
- `strconv.FormatInt(255, 2)` gives 11111111 in binary.
- `strconv.FormatFloat(1499.5, 'f', 1, 64)` gives 1499.5 with one decimal place.
- `strconv.Quote(s)` wraps text in quotes and escapes special characters.

Never use `string(65)` to make the text 65. A conversion from an integer to a string treats the number as a code point so you get the letter A. Go vet warns about that conversion. Use `strconv.Itoa` for digits and `string(rune(n))` only when you really want a character.

---

## 5. Full Demo Program

This program reads an order form for a phulkari shop. It runs on any recent Go version.

```go
package main

import (
	"errors"
	"fmt"
	"strconv"
)

func main() {
	form := map[string]string{
		"qty":     "12",
		"price":   "1499.50",
		"gift":    "true",
		"pincode": "147OO1",
		"stock":   "300",
	}

	qty, err := strconv.Atoi(form["qty"])
	fmt.Println("qty:", qty, err)

	price, _ := strconv.ParseFloat(form["price"], 64)
	fmt.Println("total:", float64(qty)*price)

	gift, _ := strconv.ParseBool(form["gift"])
	fmt.Println("gift wrap:", gift)

	_, err = strconv.Atoi(form["pincode"])
	fmt.Println("pincode error:", err)
	fmt.Println("is syntax error:", errors.Is(err, strconv.ErrSyntax))

	_, err = strconv.ParseInt(form["stock"], 10, 8)
	fmt.Println("range error:", errors.Is(err, strconv.ErrRange))

	code, _ := strconv.ParseInt("ff", 16, 64)
	fmt.Println("hex ff:", code, "binary:", strconv.FormatInt(code, 2))

	invoice := "INV-" + strconv.Itoa(qty*100)
	fmt.Println(invoice, string(rune(65)), strconv.Itoa(65))
	fmt.Println(strconv.FormatFloat(price, 'f', 1, 64), strconv.Quote("Harjit \"HK\""))
}
```

Save it as phulkari.go and run `go run phulkari.go` to see this output.

```plaintext
qty: 12 <nil>
total: 17994
gift wrap: true
pincode error: strconv.Atoi: parsing "147OO1": invalid syntax
is syntax error: true
range error: true
hex ff: 255 binary: 11111111
INV-1200 A 65
1499.5 "Harjit \"HK\""
```

1. Atoi turns 12 into an int and ParseFloat reads the price for the total.
2. ParseBool turns the gift flag text into a real bool.
3. The PIN code has letters so Atoi returns an invalid syntax error.
4. 300 does not fit in 8 bits so ParseInt returns a range error.
5. Itoa builds the invoice number while `string(rune(65))` prints the letter A.

Try these changes yourself.

- Parse the stock with a bit size of 16 and check the error disappears.
- Use base 0 to parse `"0x1F"` and print the result.
- Format the price with two decimal places using FormatFloat.

---

## 6. Common Mistakes

Conversion bugs are some of the most common production errors.

- Ignoring the error and using a zero value as if it were real.
- Using `string(n)` to turn a number into digits.
- Forgetting the bit size and accepting values too big for the target field.
- Parsing money as a float when an integer count of paise would be exact.

> **Golden Rule**
> 
> Every parse can fail. Check the error before you use the value.

---

## 7. Interview Questions

strconv questions test careful input handling.

| Question | Short answer |
|---|---|
| What does Atoi return for "12a"? | 0 and an invalid syntax error |
| What is the bit size argument of ParseInt? | The integer size the result must fit |
| How do you tell a syntax error from a range error? | errors.Is with ErrSyntax or ErrRange |
| What does string(65) produce? | The letter A |
| How do you turn an int into its digits? | strconv.Itoa |

---

## 8. Quick Revision

Five strconv facts.

- Atoi and ParseInt and ParseFloat and ParseBool turn text into values.
- Every parse returns a value and an error that you must check.
- NumError wraps ErrSyntax for bad text and ErrRange for numbers too big.
- Itoa and FormatInt and FormatFloat turn values back into text.
- string of an integer gives a character so use Itoa for digits.

This completes Module 9. The next lesson **Defining Structs** starts Module 10 by grouping related data into your own types.

