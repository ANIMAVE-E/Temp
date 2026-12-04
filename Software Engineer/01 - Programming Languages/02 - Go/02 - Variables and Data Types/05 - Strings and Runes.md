# Strings and Runes

*Go › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/go/module-2-variables-and-data-types/go-strings-and-runes

A Go string is a read only sequence of bytes. Most of the time those bytes are UTF-8 text so English letters take one byte and letters from Gujarati or Hindi or symbols like the rupee sign take two to four. A rune is a single Unicode character stored as an int32.

![The string Rs rupee sign 5 is stored as 6 bytes because the rupee sign takes 3 bytes and range decodes it into 4 runes](../images/go-strings-and-runes/overview.png)

*Bytes inside a string and the runes they form*

This lesson explains how strings are stored and why `len` counts bytes and not letters. You will learn when indexing gives a byte and when range gives a rune and how to write raw and escaped string literals.

---

## 1. Why Bytes and Runes Differ

If every letter took one byte strings would be simple. Indian languages and symbols make that assumption fail.

### 1.1 A story from Bhavnagar

> 💡 **Step by Step**
> 
> - Chirag runs a salt packing unit in Bhavnagar and prints labels in English and Gujarati.
> - His developer Mitali cut each name to the first six bytes to fit a small label.
> - English names looked fine but Gujarati names printed broken boxes at the end.
> - She switched to cutting by runes and every Gujarati letter came out whole.

### 1.2 Letters and their weight

> 💡 **Think of It Like This**
> 
> Think of a parcel counter that charges by weight. A small envelope weighs one unit and a box of sweets weighs three. Counting parcels and counting weight give different answers.
> 
> **A string is the full parcel load. Bytes are the weight and runes are the count of parcels. len tells you the weight. utf8.RuneCountInString tells you how many parcels there are.**

---

## 2. Strings Are Read Only Bytes

Inside the runtime a string is a small header with a pointer to the bytes and a length.

![A string header holds a pointer and a length that point to read only bytes while joining strings with plus creates new bytes in memory](../images/go-strings-and-runes/header.png)

*What a string value really holds*

- Copying a string copies only the header so it is cheap.
- You can never change a byte inside a string. Writing `label[0] = 74` fails to compile.
- Joining strings with `+` builds a new string and leaves the old ones alone.
- Strings compare with `==` and `<` byte by byte in dictionary order.

```plaintext
u.go:5:2: cannot assign to label[0] (neither addressable nor a map index expression)
```

---

## 3. len and Indexing Work on Bytes

This is the rule that surprises most beginners.

| Expression | Result for Salt | Result for the Gujarati word for salt |
|---|---|---|
| len(s) | 4 | 15 |
| utf8.RuneCountInString(s) | 4 | 5 |
| s[0] | 83 which is S | 224 which is half of a letter |

![Indexing the Gujarati word gives one byte of value 224 while converting to a rune slice gives five whole letters](../images/go-strings-and-runes/index.png)

*Byte access next to a rune slice*

Converting with `[]rune(s)` decodes the whole string into a slice of runes. Then each index is one full character.

---

## 4. range Walks Runes

A `for range` loop over a string decodes UTF-8 for you. Each step gives the byte position where the rune starts and the rune itself.

```go
for i, r := range "Rs₹5" {
	fmt.Println(i, r, string(r))
}
```

The positions jump from 2 to 5 because the rupee sign takes three bytes. Loops get a full lesson in Module 5.

---

## 5. Writing String Literals

Go has two kinds of string literal.

| Kind | Example | Notes |
|---|---|---|
| Interpreted | "Bags\t40\n" | Escapes such as \n and \t and \" work |
| Raw | `C:\salt\stock.txt` | Backticks keep every character exactly and may span lines |
| Rune | '₹' | Single quotes hold one rune and not a string |

Raw literals are handy for Windows paths and regular expressions and JSON samples.

---

## 6. A Salt Label Program

Mitali's test program shows every rule in this lesson. It needs any recent Go release and a terminal that shows Gujarati text.

```go
package main

import (
	"fmt"
	"unicode/utf8"
)

func main() {
	english := "Salt"
	gujarati := "મીઠું"

	fmt.Println(english, "bytes:", len(english), "runes:", utf8.RuneCountInString(english))
	fmt.Println(gujarati, "bytes:", len(gujarati), "runes:", utf8.RuneCountInString(gujarati))

	fmt.Println("First byte of Salt:", english[0], string(english[0]))
	fmt.Println("First byte of the Gujarati word:", gujarati[0])

	for i, r := range "Rs₹5" {
		fmt.Println(i, r, string(r))
	}

	runes := []rune(gujarati)
	fmt.Println("Rune slice length:", len(runes), "first rune:", string(runes[0]))

	label := "Bhavnagar " + "Salt Works"
	fmt.Println(label, label == "Bhavnagar Salt Works", "apple" < "banana")

	path := `C:\salt\stock.txt`
	tabbed := "Bags\t40\nTonnes\t2"
	fmt.Println(path)
	fmt.Println(tabbed)
}
```

Save it as label.go and run `go run label.go` to see this output.

```plaintext
Salt bytes: 4 runes: 4
મીઠું bytes: 15 runes: 5
First byte of Salt: 83 S
First byte of the Gujarati word: 224
0 82 R
1 115 s
2 8377 ₹
5 53 5
Rune slice length: 5 first rune: મ
Bhavnagar Salt Works true true
C:\salt\stock.txt
Bags	40
Tonnes	2
```

1. Salt has four bytes and four runes because English letters need only one byte each.
2. The Gujarati word has five runes in fifteen bytes.
3. `english[0]` is the byte 83 and `string(english[0])` turns it back into S.
4. The range loop prints the rupee sign as rune 8377 starting at byte 2.
5. `[]rune` gives five runes so `runes[0]` is a whole letter.
6. The raw literal prints the backslashes and the interpreted literal turns \t and \n into a tab and a new line.

Try these changes yourself.

- Print `gujarati[0:3]` and then `gujarati[0:2]` and compare the output.
- Add the word Bhavnagar in Gujarati and count its bytes and runes.
- Compare `"Salt" < "salt"` and explain the answer from byte values.

---

## 7. Common Mistakes

These bugs reach production when apps serve Indian languages.

- Using len to count letters for a form limit.
- Slicing a string by byte positions in the middle of a letter.
- Building a long string with + inside a loop. The strings.Builder lesson later shows a faster way.
- Writing a string with single quotes. Single quotes make a rune.

> **Golden Rule**
> 
> Count and cut text by runes whenever users may type anything other than plain English.

---

## 8. Interview Questions

String questions are common in Go interviews.

| Question | Short answer |
|---|---|
| What does len return for a string? | The number of bytes |
| What is a rune? | An int32 that holds one Unicode code point |
| Can you change a byte in a string? | No. Strings are read only |
| What does range over a string yield? | The byte index and the rune at that position |
| What is a raw string literal? | Text in backticks with no escape processing |

---

## 9. Quick Revision

Keep these points in mind before moving on.

- A string is read only bytes and usually holds UTF-8 text.
- len counts bytes and utf8.RuneCountInString counts characters.
- Indexing gives a byte while range and []rune give runes.
- Interpreted literals process escapes and raw literals in backticks do not.
- Joining with + always creates a new string.

The next lesson **Zero Values** shows what every type holds before you assign anything and why Go never has uninitialised memory.

