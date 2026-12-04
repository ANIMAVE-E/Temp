# Slicing a Slice

*Go › Arrays and Slices*

Source: https://algorithmxlr8.io/languages/go/module-7-arrays-and-slices/go-slicing-a-slice

Slicing creates a new slice that looks at part of an existing one. You write two numbers in square brackets and Go hands back a narrower view. No elements are copied. That makes slicing fast but it also means the new slice shares memory with the old one.

![crates sliced from 1 to 4 gives a middle slice of length 3 that points into the same backing array](../images/go-slicing-a-slice/overview.png)

*Slicing picks a window and copies nothing*

This lesson covers the low and high bounds and the defaults you can leave out. You will also learn how a third index caps the capacity. The demo splits a list of mango crates in a Malda godown into smaller loads.

---

## 1. Why We Slice

Programs often need just the first few items or everything after a point.

### 1.1 A story from Malda

> 💡 **Step by Step**
> 
> - Debashis runs a mango godown in Malda and keeps a slice of crate names in arrival order.
> - Each truck takes two crates from somewhere in the middle of the list.
> - He sliced the list for a truck and then appended a mixed crate to that truck slice.
> - Rina noticed that crate number 3 in the godown list had changed name and traced it to the shared array.

### 1.2 Marking a range

> 💡 **Think of It Like This**
> 
> Think of a long row of mango crates and two chalk marks on the floor. Everything between the marks goes on the next truck. The crates never move. You only changed where the marks are.
> 
> **The row of crates is the backing array. The first chalk mark is the low index and the second is the high index. The truck list is the new slice. Since the crates never moved any change to a crate shows up in both lists.**

---

## 2. Low and High Bounds

The expression `s[low:high]` starts at `low` and stops just before `high`.

| Expression | Elements you get |
|---|---|
| `s[1:4]` | Index 1 and 2 and 3 |
| `s[:2]` | The first two elements |
| `s[4:]` | Everything from index 4 onward |
| `s[:]` | A view of the whole slice |
| `s[2:2]` | An empty slice that still has capacity |

The rules are simple. Low defaults to 0 and high defaults to the length. Low must not be bigger than high. High may go up to the capacity of the original slice. Breaking a rule makes the program panic at run time.

The new length is high minus low. The new capacity is the old capacity minus low. You can slice a slice again and again and every result still points into the first array.

---

## 3. Sharing and Its Side Effects

A sliced view writes straight into the shared array.

In the demo `truck := crates[1:3]` has length 2 but capacity 5. When you append to `truck` there is room left so the value lands in index 3 of the backing array. That slot is also `crates[3]`. The godown list silently changes.

---

## 4. The Three Index Form

Go lets you set a third number that limits the capacity.

![The two index form keeps capacity to the array end so append overwrites crates while a max bound limits capacity so append makes a fresh array](../images/go-slicing-a-slice/max.png)

*The max bound decides whether append can touch the original*

```go
safe := crates[0:2:2]
```

The form is `s[low:high:max]`. The capacity becomes max minus low. Here capacity is 2 and length is 2. The next append finds no room and allocates a fresh array. The original crates stay as they were. This is the standard way to hand out a slice that callers may append to without harming your data.

---

## 5. Full Demo Program

This program splits mango crates into truck loads. It runs on any recent Go version.

```go
package main

import "fmt"

func main() {
	crates := []string{"Fazli", "Himsagar", "Langra", "Gopalbhog", "Lakshmanbhog", "Amrapali"}

	fmt.Println("first two:", crates[:2])
	fmt.Println("from 4:", crates[4:])
	fmt.Println("middle:", crates[1:4])
	fmt.Println("whole:", len(crates[:]))

	truck := crates[1:3]
	fmt.Println("truck:", truck, len(truck), cap(truck))

	truck = append(truck, "Mixed")
	fmt.Println("crates after append:", crates[3])

	safe := crates[0:2:2]
	fmt.Println("safe:", safe, len(safe), cap(safe))
	safe = append(safe, "Extra")
	fmt.Println("crates[2] still:", crates[2], "safe:", safe)

	inner := crates[2:5]
	deeper := inner[1:2]
	fmt.Println("deeper:", deeper, "same as crates[3]:", deeper[0] == crates[3])
}
```

Save it as mangoes.go and run `go run mangoes.go` to see this output.

```plaintext
first two: [Fazli Himsagar]
from 4: [Lakshmanbhog Amrapali]
middle: [Himsagar Langra Gopalbhog]
whole: 6
truck: [Himsagar Langra] 2 5
crates after append: Mixed
safe: [Fazli Himsagar] 2 2
crates[2] still: Langra safe: [Fazli Himsagar Extra]
deeper: [Mixed] same as crates[3]: true
```

1. The first four lines show the defaults for low and high in action.
2. `truck` has length 2 and capacity 5 because it starts at index 1 of six crates.
3. Appending to `truck` writes Mixed into `crates[3]` through the shared array.
4. `crates[0:2:2]` has no spare room so its append leaves `crates[2]` as Langra.
5. `deeper` is a slice of a slice and still reads the same memory as `crates[3]`.

Try these changes yourself.

- Change `truck` to `crates[1:3:3]` and confirm that Gopalbhog survives.
- Print `crates[2:2]` with its length and capacity.
- Try `crates[4:2]` with variables and read the panic message.

---

## 6. Common Mistakes

Watch for these when you cut slices.

- Forgetting that high is exclusive and losing the last element you wanted.
- Appending to a sub slice and changing data that another part of the program owns.
- Keeping a tiny sub slice of a huge slice alive which keeps the whole array in memory.
- Assuming a sliced result is a copy that is safe to change freely.

> **Golden Rule**
> 
> If someone else will append to your sub slice give it a max bound or make a real copy.

---

## 7. Interview Questions

These test whether you can reason about shared arrays.

| Question | Short answer |
|---|---|
| Does s[1:3] copy elements? | No. It shares the backing array |
| What is the capacity of s[low:high]? | The old capacity minus low |
| What does the third index do? | It limits capacity to max minus low |
| Can high go past the length? | Yes up to the capacity of the original |
| Why can a small sub slice waste memory? | It keeps the entire backing array reachable |

---

## 8. Quick Revision

Key facts about slicing.

- s[low:high] includes low and stops before high.
- Low defaults to zero and high defaults to the length.
- Slicing copies nothing so writes are visible through every view.
- Appending to a sub slice can overwrite elements of the original.
- Writing s[low:high:max] caps capacity and protects the original.

The next lesson **Copying Slices** shows how to get a truly separate slice with the copy function.

