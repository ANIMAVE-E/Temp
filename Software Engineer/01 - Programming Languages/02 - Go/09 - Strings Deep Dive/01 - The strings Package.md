# The strings Package

*Go › Strings Deep Dive*

Source: https://algorithmxlr8.io/languages/go/module-9-strings-deep-dive/go-the-strings-package

Almost every program cleans or searches or splits text. Go keeps those tools in the standard `strings` package. It has small functions with clear names that work on any string and never change the string you pass in.

![A raw register line is trimmed then split on semicolons then cut on equals into key value pairs stored in a map](../images/go-the-strings-package/overview.png)

*Turning a messy text line into data with strings*

This lesson groups the most used functions by job: searching and splitting and joining and changing case and trimming. You will see why each one returns a new string. The demo parses a line from the register of a cattle fair.

---

## 1. Why a Text Toolkit Matters

Text from users and files is rarely clean.

### 1.1 A story from Ongole

> 💡 **Step by Step**
> 
> - Naresh keeps the register of bulls at a cattle fair near Ongole.
> - Each entry looked like `tag=OGL-104 ; breed=ongole ; owner=naresh` with random spaces around it.
> - His first parser used index arithmetic on every character and broke on any extra space.
> - Bhavani rewrote it with TrimSpace and Split and Cut and the parser shrank to a few clear lines.

### 1.2 A tailor's kit

> 💡 **Think of It Like This**
> 
> A tailor keeps scissors and a measuring tape and chalk in one kit. Each tool does one job. He never cuts the original cloth roll. He cuts a fresh piece from it.
> 
> **The kit is the strings package. Each tool is one function such as Split or Trim. The cloth roll is your original string that stays whole. The fresh piece is the new string each function returns.**

---

## 2. Searching

These functions answer questions about a string.

| Function | Returns |
|---|---|
| `Contains(s, sub)` | Whether sub appears anywhere |
| `HasPrefix(s, p)` | Whether s starts with p |
| `HasSuffix(s, x)` | Whether s ends with x |
| `Index(s, sub)` | Byte position of sub or -1 |
| `Count(s, sub)` | How many times sub appears |
| `EqualFold(a, b)` | Equality ignoring upper and lower case |

Index returns a byte position and not a character count. That matters for text outside plain English which a later lesson covers.

---

## 3. Splitting and Joining

Most parsing starts by breaking text into parts.

- `Split(s, sep)` cuts at every separator and keeps empty parts.
- `Fields(s)` splits on any run of spaces and drops empty parts.
- `Cut(s, sep)` splits once and returns before and after and a found flag.
- `Join(parts, sep)` glues a slice of strings back with a separator.

Cut arrived in Go 1.18 and is the cleanest way to split a key from a value. Fields is best for words typed by people because it ignores repeated spaces and tabs and newlines between the words.

---

## 4. Changing and Trimming

These functions return a changed copy.

| Function | Effect |
|---|---|
| `ToUpper` and `ToLower` | Change letter case |
| `TrimSpace` | Remove spaces and tabs and newlines at both ends |
| `Trim(s, cutset)` | Remove any of the given characters at both ends |
| `TrimPrefix` and `TrimSuffix` | Remove one exact prefix or suffix |
| `ReplaceAll(s, old, new)` | Replace every match |
| `Repeat(s, n)` | Repeat a string n times |

![ReplaceAll builds a new string with sturdy while the original notes string keeps its bytes unchanged](../images/go-the-strings-package/immutable.png)

*Strings never change and every function returns a new one*

Go strings are immutable. No function can edit a string in place. Each call builds a fresh string so you must use the return value. Trim and TrimPrefix are easy to confuse. Trim treats its second argument as a set of characters while TrimPrefix removes one exact text.

---

## 5. Full Demo Program

This program parses one line of a cattle fair register. It needs Go 1.18 or newer for `strings.Cut`.

```go
package main

import (
	"fmt"
	"strings"
)

func main() {
	raw := "  tag=OGL-104 ; breed=ongole ; owner=naresh ; weight=720kg  "

	line := strings.TrimSpace(raw)
	fmt.Printf("trimmed: %q\n", line)

	fields := strings.Split(line, ";")
	info := map[string]string{}
	for _, f := range fields {
		key, value, ok := strings.Cut(strings.TrimSpace(f), "=")
		if ok {
			info[key] = value
		}
	}
	fmt.Println("tag:", info["tag"], "owner:", strings.ToUpper(info["owner"]))

	fmt.Println("is Ongole tag:", strings.HasPrefix(info["tag"], "OGL-"))
	fmt.Println("in kg:", strings.HasSuffix(info["weight"], "kg"), strings.TrimSuffix(info["weight"], "kg"))
	fmt.Println("same breed:", strings.EqualFold(info["breed"], "ONGOLE"))

	notes := "strong bull   calm  strong   horns"
	words := strings.Fields(notes)
	fmt.Println("words:", len(words), strings.Join(words, "|"))
	fmt.Println("strong count:", strings.Count(notes, "strong"))
	fmt.Println("index of calm:", strings.Index(notes, "calm"), strings.Index(notes, "hump"))
	fmt.Println(strings.ReplaceAll(notes, "strong", "sturdy"))
	fmt.Println(strings.Repeat("=", 12))
}
```

Save it as cattle.go and run `go run cattle.go` to see this output.

```plaintext
trimmed: "tag=OGL-104 ; breed=ongole ; owner=naresh ; weight=720kg"
tag: OGL-104 owner: NARESH
is Ongole tag: true
in kg: true 720
same breed: true
words: 5 strong|bull|calm|strong|horns
strong count: 2
index of calm: 14 -1
sturdy bull   calm  sturdy   horns
============
```

1. TrimSpace removes the spaces at both ends of the raw line.
2. Split on the semicolon and Cut on the equals sign build the info map.
3. HasPrefix and HasSuffix check the tag and weight and TrimSuffix drops kg.
4. Fields collapses repeated spaces into five clean words.
5. Count and Index and ReplaceAll answer questions about the notes text.

Try these changes yourself.

- Replace Fields with Split on a single space and count the empty parts.
- Use `strings.Trim(info["weight"], "kg")` and compare it with TrimSuffix.
- Check for a missing equals sign by printing the ok value from Cut.

---

## 6. Common Mistakes

Text bugs tend to hide in edge cases.

- Calling ToUpper and ignoring the result because strings are immutable.
- Using Split on spaces typed by people and getting empty parts.
- Mixing up Trim with TrimPrefix and losing extra characters.
- Treating the result of Index as a character count on non English text.

> **Golden Rule**
> 
> Every strings function returns a new value. Assign it or it is lost.

---

## 7. Interview Questions

These test everyday fluency with text.

| Question | Short answer |
|---|---|
| Can a strings function change its input? | No. Strings are immutable so a new one is returned |
| Split versus Fields? | Split keeps empty parts and Fields splits on runs of spaces |
| What does Cut return? | Text before and after the separator and a found flag |
| How do you compare ignoring case? | strings.EqualFold |
| What does Index return when nothing matches? | -1 |

---

## 8. Quick Revision

Five lines to remember.

- The strings package holds small text tools in the standard library.
- Search with Contains and HasPrefix and Index and Count.
- Split and Fields and Cut break text and Join glues it.
- Trim functions and ToUpper return changed copies.
- Strings never change so always use the returned value.

The next lesson **Building Strings with strings.Builder** shows how to build long text efficiently.

