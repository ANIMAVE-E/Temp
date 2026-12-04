# Bytes versus Runes

*Go › Strings Deep Dive*

Source: https://algorithmxlr8.io/languages/go/module-9-strings-deep-dive/go-bytes-versus-runes

A Go string is a read only sequence of bytes. Most of the time each English letter is one byte so you never notice. The moment a string holds a rupee sign or Hindi or Tamil text one character can take two or three or four bytes. Go gives you two views of a string: bytes and runes.

![The label Rug ₹499 is stored as 10 bytes and can be viewed as 10 bytes or as 8 characters](../images/go-bytes-versus-runes/overview.png)

*One string with a byte view and a rune view*

This lesson explains the byte and rune types and when each view applies. You will see why `len` and indexing work on bytes while a range loop works on runes. The demo handles a price label from a textile shop.

---

## 1. Why Two Views

Counting characters and counting bytes give different answers for most of the world's text.

### 1.1 A story from Panipat

> 💡 **Step by Step**
> 
> - Sandeep sells handloom rugs and blankets from a shop in Panipat.
> - His label printer cut every label at 8 characters using `label[:8]`.
> - Labels with a rupee sign came out as garbage symbols at the end.
> - Neha changed the code to work with runes and every label printed cleanly.

### 1.2 Beads and threads

> 💡 **Think of It Like This**
> 
> Think of a necklace made of beads. Small beads use one hook on the thread and big beads use three hooks. If you count hooks you get one number. If you count beads you get another.
> 
> **The hooks are bytes. The beads are runes which are the characters a person sees. `len` counts hooks. A range loop moves bead by bead. Cutting the thread at a hook in the middle of a big bead breaks that bead.**

---

## 2. The Two Types

Go names both views with simple aliases.

| Type | Alias for | Holds |
|---|---|---|
| `byte` | `uint8` | One raw byte from 0 to 255 |
| `rune` | `int32` | One Unicode code point |

A character literal like `'A'` or `'₹'` has the rune type unless you say otherwise. The rupee sign is code point 8377. It needs three bytes when stored inside a string.

---

## 3. Byte Operations

Some string operations always work in bytes.

- `len(s)` returns the number of bytes.
- `s[i]` returns the byte at position i.
- `s[a:b]` slices by byte positions and can split a character.
- `[]byte(s)` copies the bytes into a slice that you can change.

Byte access is fast and perfect for ASCII text like codes and numbers. It is risky for user text because a byte position can land inside a multi byte character.

---

## 4. Rune Operations

Other operations decode the bytes into characters.

![A range loop decodes one rune at each byte index and moves 1 byte for letters and 3 bytes for the rupee sign while indexing only returns one byte](../images/go-bytes-versus-runes/range.png)

*range walks runes while indexing reads raw bytes*

- `for i, r := range s` gives the byte index and the rune.
- `[]rune(s)` copies the characters into a slice of runes.
- `utf8.RuneCountInString(s)` counts characters without making a slice.
- `string(r)` turns a rune back into a string.

Notice that the index from a range loop jumps. After the rupee sign at index 4 the next character starts at index 7. Converting to `[]rune` gives you simple character positions at the cost of a copy.

---

## 5. Full Demo Program

This program inspects a rug label and a city name. It runs on any recent Go version.

```go
package main

import (
	"fmt"
	"unicode/utf8"
)

func reverseRunes(s string) string {
	r := []rune(s)
	for i, j := 0, len(r)-1; i < j; i, j = i+1, j-1 {
		r[i], r[j] = r[j], r[i]
	}
	return string(r)
}

func main() {
	label := "Rug ₹499"
	fmt.Println("bytes:", len(label), "runes:", utf8.RuneCountInString(label))

	fmt.Println("byte at 4:", label[4])
	for i, r := range label {
		fmt.Printf("%d:%c ", i, r)
	}
	fmt.Println()

	b := []byte(label)
	b[0] = 'r'
	fmt.Println("changed copy:", string(b), "original:", label)

	runes := []rune(label)
	fmt.Println("rune 4:", string(runes[4]), "type size:", len(runes))

	city := "पानीपत"
	fmt.Println(city, "bytes:", len(city), "runes:", utf8.RuneCountInString(city))
	fmt.Println("reversed label:", reverseRunes("Rug ₹499"))

	var x byte = 'A'
	var y rune = '₹'
	fmt.Printf("byte %d %T, rune %d %T\n", x, x, y, y)
}
```

Save it as label.go and run `go run label.go` to see this output.

```plaintext
bytes: 10 runes: 8
byte at 4: 226
0:R 1:u 2:g 3:  4:₹ 7:4 8:9 9:9 
changed copy: rug ₹499 original: Rug ₹499
rune 4: ₹ type size: 8
पानीपत bytes: 18 runes: 6
reversed label: 994₹ guR
byte 65 uint8, rune 8377 int32
```

1. The label has 10 bytes but only 8 characters because the rupee sign takes 3 bytes.
2. Index 4 holds 226 which is only the first byte of the rupee sign.
3. The range loop prints index 7 right after index 4.
4. Changing a `[]byte` copy leaves the original string untouched.
5. Reversing by runes keeps the rupee sign whole and the Hindi city name has 18 bytes for 6 runes.

Try these changes yourself.

- Reverse the label by bytes and see the broken symbol.
- Print `label[:5]` and explain the strange output.
- Count the runes of your own name written in your mother tongue.

---

## 6. Common Mistakes

These bugs only appear once real users type real text.

- Using `len` to count characters for a limit shown to users.
- Cutting a string by byte position in the middle of a character.
- Reversing a string one byte at a time.
- Thinking a range loop index counts characters.

> **Golden Rule**
> 
> Bytes are for storage and speed. Runes are for characters that people read. Pick the view that matches the question you are asking.

---

## 7. Interview Questions

Byte and rune questions appear in almost every Go round.

| Question | Short answer |
|---|---|
| What does len return for a string? | The number of bytes |
| What is a rune? | An alias for int32 that holds one Unicode code point |
| What does range over a string give? | The byte index and the rune at that index |
| How do you count characters? | utf8.RuneCountInString or len of a rune slice |
| How do you reverse a string safely? | Convert to []rune and swap the runes |

---

## 8. Quick Revision

Five facts about bytes and runes.

- A string is read only bytes and len counts those bytes.
- byte is uint8 and rune is int32.
- Indexing and slicing work on byte positions.
- range decodes runes and gives byte indexes that can jump.
- Convert to []rune when you need character positions.

The next lesson **UTF-8 and Unicode in Go** explains how runes are encoded into those bytes.

