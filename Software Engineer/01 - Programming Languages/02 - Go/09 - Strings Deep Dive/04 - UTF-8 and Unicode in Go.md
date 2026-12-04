# UTF-8 and Unicode in Go

*Go › Strings Deep Dive*

Source: https://algorithmxlr8.io/languages/go/module-9-strings-deep-dive/go-utf-8-and-unicode-in-go

Unicode gives every character in every script a number called a code point. UTF-8 is the rule for turning that number into bytes. Go was designed by people who also designed UTF-8 so Go source files and Go strings use UTF-8 everywhere.

![The rupee sign gets code point U+20B9 from Unicode which UTF-8 encodes as three bytes e2 82 b9 stored in a Go string](../images/go-utf-8-and-unicode-in-go/overview.png)

*From a character to a code point to bytes*

This lesson explains how UTF-8 packs code points into one to four bytes. You will use the `unicode/utf8` package to encode and decode and validate text. You will also use the `unicode` package to classify letters and digits.

---

## 1. Why Encoding Matters

Text that crosses files and networks must agree on one encoding.

### 1.1 A story from Parbhani

> 💡 **Step by Step**
> 
> - Rahul runs a seed supply shop in Parbhani and imports farmer names from an old billing system.
> - Some names showed odd symbols after the import.
> - The old system wrote one byte per character in a legacy encoding and not UTF-8.
> - Priya added a check with `utf8.ValidString` and sent invalid rows back for cleaning.

### 1.2 PIN codes and envelopes

> 💡 **Think of It Like This**
> 
> India Post gives every area a PIN code. A sender then writes the address on an envelope. Short local addresses fit on a small envelope and long ones need a bigger envelope. The postman reads the envelope size from a mark on the corner.
> 
> **The PIN code is the Unicode code point. The envelope is UTF-8. Envelopes of different sizes fit different code points. The corner mark is the leading bits of the first byte that tell Go how many bytes to read.**

---

## 2. How UTF-8 Packs Code Points

Small code points use fewer bytes.

| Code point range | Bytes | Example |
|---|---|---|
| U+0000 to U+007F | 1 | A is 41 |
| U+0080 to U+07FF | 2 | é is c3 a9 |
| U+0800 to U+FFFF | 3 | ₹ is e2 82 b9 |
| U+10000 to U+10FFFF | 4 | 🌾 is f0 9f 8c be |

Plain ASCII text is valid UTF-8 with one byte per character. Most Indian scripts take three bytes per character. Emoji take four.

![The decoder reads the leading bits of the next byte to decide on one or two or three bytes and returns RuneError for invalid input](../images/go-utf-8-and-unicode-in-go/decode.png)

*Leading bits tell the decoder how many bytes to read*

The first byte of each character carries a pattern in its top bits that says how long the character is. Continuation bytes always start with the bits 10. That makes UTF-8 self synchronising. A reader that lands in the middle of a character can skip forward to the next real start.

---

## 3. The utf8 Package

Use `unicode/utf8` when you work with encoded bytes.

- `utf8.RuneLen(r)` says how many bytes a rune needs.
- `utf8.EncodeRune(buf, r)` writes a rune into a byte slice.
- `utf8.DecodeRuneInString(s)` reads the first rune and its size.
- `utf8.ValidString(s)` checks that the bytes are proper UTF-8.
- `utf8.RuneError` is U+FFFD which Go returns for invalid bytes.

A Go string can hold any bytes at all. Nothing stops invalid UTF-8 from getting in through a file or a network. A range loop over such a string yields RuneError for each bad byte instead of crashing.

---

## 4. The unicode Package

Use `unicode` to ask questions about a single rune.

`unicode.IsLetter` and `IsDigit` and `IsSpace` work for every script and not just English. `unicode.ToUpper` turns é into É correctly. Print a code point with the `%U` verb and bytes with `% x`.

---

## 5. Full Demo Program

This program inspects names from a seed shop. It runs on any recent Go version.

```go
package main

import (
	"fmt"
	"unicode"
	"unicode/utf8"
)

func main() {
	for _, r := range []rune{'A', 'é', '₹', '🌾'} {
		buf := make([]byte, 4)
		n := utf8.EncodeRune(buf, r)
		fmt.Printf("%c %U bytes=%d % x\n", r, r, n, buf[:n])
	}

	name := "Priya ₹ 2026"
	r, size := utf8.DecodeRuneInString(name[6:])
	fmt.Printf("decoded %c with size %d\n", r, size)

	letters, digits, spaces := 0, 0, 0
	for _, c := range name {
		switch {
		case unicode.IsLetter(c):
			letters++
		case unicode.IsDigit(c):
			digits++
		case unicode.IsSpace(c):
			spaces++
		}
	}
	fmt.Println("letters:", letters, "digits:", digits, "spaces:", spaces)

	bad := string([]byte{'o', 'k', 0xff, '!'})
	fmt.Println("valid:", utf8.ValidString(name), utf8.ValidString(bad))
	for i, c := range bad {
		if c == utf8.RuneError {
			fmt.Println("bad byte at", i, "read as", string(c))
		}
	}

	fmt.Println(string(unicode.ToUpper('é')), utf8.RuneLen('🌾'))
}
```

Save it as names.go and run `go run names.go` to see this output.

```plaintext
A U+0041 bytes=1 41
é U+00E9 bytes=2 c3 a9
₹ U+20B9 bytes=3 e2 82 b9
🌾 U+1F33E bytes=4 f0 9f 8c be
decoded ₹ with size 3
letters: 5 digits: 4 spaces: 2
valid: true false
bad byte at 2 read as �
É 4
```

1. EncodeRune shows A in one byte and é in two and ₹ in three and the paddy emoji in four.
2. DecodeRuneInString reads the rupee sign at byte 6 and reports a size of 3.
3. The unicode checks count five letters and four digits and two spaces.
4. A string with the byte 0xff fails ValidString and range shows RuneError at index 2.
5. ToUpper handles é and RuneLen confirms that the emoji needs four bytes.

Try these changes yourself.

- Add a Tamil or Marathi word and print the bytes of each character.
- Decode from `name[7:]` and explain why you get RuneError.
- Count only uppercase letters with `unicode.IsUpper`.

---

## 6. Common Mistakes

Encoding bugs often come from data outside your program.

- Assuming every string read from a file is proper UTF-8.
- Checking letters with byte ranges like a to z which misses other scripts.
- Decoding from a byte offset that is not the start of a character.
- Confusing the code point number with the bytes that store it.

> **Golden Rule**
> 
> Code points are numbers and UTF-8 is how those numbers become bytes. Validate text that comes from outside before you trust it.

---

## 7. Interview Questions

These questions check your mental model of text.

| Question | Short answer |
|---|---|
| What is a code point? | The number Unicode assigns to a character |
| How many bytes can a UTF-8 character use? | One to four |
| What does Go return for invalid UTF-8? | utf8.RuneError which is U+FFFD |
| How do you check a string is valid UTF-8? | utf8.ValidString |
| Why is UTF-8 self synchronising? | Continuation bytes have a fixed bit pattern |

---

## 8. Quick Revision

The encoding story in five lines.

- Unicode assigns code points and UTF-8 turns them into bytes.
- UTF-8 uses one to four bytes with ASCII staying at one.
- Leading bits of the first byte give the character length.
- The utf8 package encodes and decodes and validates.
- The unicode package classifies runes for every script.

The next lesson **Converting with strconv** turns strings into numbers and numbers into strings.

