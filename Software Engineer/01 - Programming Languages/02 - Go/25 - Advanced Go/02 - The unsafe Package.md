# The unsafe Package

*Go › Advanced Go*

Source: https://algorithmxlr8.io/languages/go/module-25-advanced-go/go-the-unsafe-package

The `unsafe` package lets Go code step around the type system. It can tell you exactly how a struct is laid out in memory and it can convert any pointer into any other pointer. The compiler stops protecting you once you use it. That is why the package has this name and why most programs never import it.

![Normal type checked Go code imports unsafe to get Sizeof Alignof and Offsetof or to convert pointers and share memory between strings and slices with no compiler safety](../images/go-the-unsafe-package/overview.png)

*What the unsafe package opens up*

This lesson shows the safe looking parts of unsafe first. You will measure struct size and padding and shrink a struct by reordering its fields. Then you will see how `unsafe.String` shares memory with a byte slice and the rules you must follow when you do that.

---

## 1. Memory You Did Not Know You Used

Struct fields are not always packed tight. The compiler adds padding so each field sits at an address its type likes.

### 1.1 A story from Udupi

> 💡 **Step by Step**
> 
> - Prakash runs a chain of vegetarian restaurants in Udupi whose ordering system keeps millions of meal records in memory.
> - His developer Shraddha noticed the cache used a third more memory than the field sizes added up to.
> - She used `unsafe.Sizeof` and `unsafe.Offsetof` to print the layout of the meal struct.
> - Padding after two bool fields was wasting eight bytes per record.
> - Reordering the fields from largest to smallest cut the cache size by a third with no other change.

### 1.2 The idea

> 💡 **Think of It Like This**
> 
> Think of loading steel tiffin boxes into a delivery bag with fixed slots. A small box in a big slot leaves empty space. Packing the big boxes first and the small ones together fills the bag with less waste.
> 
> **The bag is the struct. The slots are alignment rules. Empty space is padding. Reordering the boxes is reordering fields. The unsafe functions are the measuring tape that shows the gaps.**

---

## 2. Measuring Layout

Three functions are evaluated by the compiler and are always safe to call.

| Function | Returns |
|---|---|
| `unsafe.Sizeof(x)` | Bytes used by x including padding |
| `unsafe.Alignof(x)` | The address multiple x must start at |
| `unsafe.Offsetof(s.f)` | Bytes from the start of struct s to field f |

On 64 bit systems an int64 needs 8 byte alignment and an int32 needs 4. A bool needs 1. A struct's size is rounded up to a multiple of its largest alignment.

![MealLoose wastes 7 bytes after Veg and 3 after Hot for 24 bytes while MealPacked puts Plates then Table then the two bools for 16 bytes](../images/go-the-unsafe-package/padding.png)

*Reordering fields removes padding*

---

## 3. Pointer Tricks

The dangerous part of the package converts between pointer types.

- `unsafe.Pointer` can hold any pointer and be turned into any other pointer type.
- `unsafe.String(ptr, len)` builds a string over existing bytes without copying.
- `unsafe.Slice(ptr, len)` builds a slice over existing memory.
- `unsafe.StringData` and `unsafe.SliceData` return the pointer behind a string or slice.

![A raw byte slice and a string made with unsafe.String point at one block of 11 bytes so changing raw later changes s too](../images/go-the-unsafe-package/share.png)

*unsafe.String shares memory with the slice*

Go strings are supposed to never change. If you build one over a byte slice and then edit the slice the string changes too. That breaks code that assumed the string was fixed such as map keys. Only use this when the bytes are never written again.

---

## 4. Full Example

The program measures two versions of a meal struct and builds a string without copying. It needs Go 1.20 or newer for `unsafe.String` and `unsafe.SliceData`.

```go
package main

import (
	"fmt"
	"unsafe"
)

type MealLoose struct {
	Veg    bool
	Plates int64
	Hot    bool
	Table  int32
}

type MealPacked struct {
	Plates int64
	Table  int32
	Veg    bool
	Hot    bool
}

func main() {
	var loose MealLoose
	var packed MealPacked
	fmt.Println("loose size:", unsafe.Sizeof(loose), "align:", unsafe.Alignof(loose))
	fmt.Println("  Veg at", unsafe.Offsetof(loose.Veg), "Plates at", unsafe.Offsetof(loose.Plates),
		"Hot at", unsafe.Offsetof(loose.Hot), "Table at", unsafe.Offsetof(loose.Table))
	fmt.Println("packed size:", unsafe.Sizeof(packed))
	fmt.Println("  Plates at", unsafe.Offsetof(packed.Plates), "Table at", unsafe.Offsetof(packed.Table),
		"Veg at", unsafe.Offsetof(packed.Veg), "Hot at", unsafe.Offsetof(packed.Hot))

	meals := make([]MealLoose, 1000)
	packedMeals := make([]MealPacked, 1000)
	fmt.Println("1000 loose meals use", len(meals)*int(unsafe.Sizeof(meals[0])), "bytes")
	fmt.Println("1000 packed meals use", len(packedMeals)*int(unsafe.Sizeof(packedMeals[0])), "bytes")

	raw := []byte("masala dosa")
	s := unsafe.String(unsafe.SliceData(raw), len(raw))
	fmt.Println("string without copy:", s)
	fmt.Println("same memory:", unsafe.StringData(s) == &raw[0])
}
```

Save it as layout.go and run `go run layout.go` on a 64 bit machine to see this output.

```plaintext
loose size: 24 align: 8
  Veg at 0 Plates at 8 Hot at 16 Table at 20
packed size: 16
  Plates at 0 Table at 8 Veg at 12 Hot at 13
1000 loose meals use 24000 bytes
1000 packed meals use 16000 bytes
string without copy: masala dosa
same memory: true
```

1. Veg sits at 0 but Plates must start at 8 so seven bytes of padding follow Veg.
2. Hot sits at 16 and Table at 20 so the loose struct ends at 24 bytes.
3. The packed order puts Plates and Table first and both bools after them for 16 bytes.
4. A thousand records drop from 24000 to 16000 bytes.
5. The string shares the same first byte address as the slice so no copy was made.

Try these changes yourself.

- Add a third bool to MealPacked and check if the size changes.
- Change `raw[0]` after building s and print s again.
- Run the `fieldalignment` analyzer from golang.org/x/tools on your own structs.

---

## 5. Common Mistakes

unsafe bugs often show up far from where they were written.

- Storing a pointer as a `uintptr` where the GC cannot see it and using it later.
- Changing bytes that a string built with `unsafe.String` still points at.
- Assuming struct layout is the same on 32 bit and 64 bit systems.
- Reaching for unsafe for speed before a profile shows a real need.

> **Golden Rule**
> 
> Use the measuring functions freely. Treat pointer conversions as a last resort and cover them with tests.

---

## 6. Interview Questions

These test whether you understand memory layout.

| Question | Short answer |
|---|---|
| What does unsafe.Sizeof include? | The field bytes plus any padding |
| Why does field order change struct size? | Fields are aligned so gaps appear between mixed sizes |
| What is unsafe.Pointer for? | Converting between pointer types the compiler would reject |
| Risk of unsafe.String? | The string changes if the bytes under it change |
| Is a program with unsafe portable? | Not always. Layout and rules can differ by platform and Go version |

---

## 7. Quick Revision

Five points to keep.

- unsafe skips the type system and its safety checks.
- Sizeof Alignof and Offsetof reveal struct layout.
- Order fields from largest to smallest to cut padding.
- unsafe.String and unsafe.Slice share memory without copying.
- Use pointer tricks only with a measured reason.

The next lesson **Build Tags** shows how to include or skip whole files depending on the platform or a custom flag.

