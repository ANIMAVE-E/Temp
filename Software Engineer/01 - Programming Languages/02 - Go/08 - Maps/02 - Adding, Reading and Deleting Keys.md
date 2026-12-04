# Adding, Reading and Deleting Keys

*Go › Maps*

Source: https://algorithmxlr8.io/languages/go/module-8-maps/go-adding-reading-and-deleting-keys

Once a map exists you spend most of your time doing three things with it. You add or change entries and you read them and you remove them. Go uses the same square bracket syntax for most of this and one built in function for removal.

![Writing a key checks whether it exists and then either adds a new pair or overwrites the old value in the map](../images/go-adding-reading-and-deleting-keys/overview.png)

*One write statement both adds and updates*

This lesson walks through each operation and the quiet rules behind it. You will see what a lookup returns for a missing key and why delete never panics. The demo tracks litchi boxes packed at an orchard.

---

## 1. Everyday Map Work

A map changes all day long in a real program.

### 1.1 A story from Muzaffarpur

> 💡 **Step by Step**
> 
> - Manish packs litchi from his orchard near Muzaffarpur into boxes by variety.
> - His counter app stored counts in a map but each new variety needed a special check.
> - He also feared that deleting a variety that was never added would crash the app.
> - Kavita showed him that `m[k]++` works on new keys and delete is always safe.

### 1.2 A notice board

> 💡 **Think of It Like This**
> 
> Think of a notice board at a packing shed with a hook for each variety name. Hanging a new card on a hook replaces whatever card was there. Looking at an empty hook tells you nothing is there. Taking a card off an empty hook is harmless.
> 
> **The board is the map. Each hook name is a key and the card is the value. Replacing a card is an overwrite. An empty hook reads as the zero value. Removing from an empty hook is a delete of a missing key.**

---

## 2. Adding and Updating

Assignment with a key both adds and updates.

```go
boxes["Shahi"] = 40
boxes["Shahi"] = 55
boxes["China"] += 10
boxes["Bedana"]++
```

If the key is new the pair is added and the length goes up. If the key exists the old value is replaced and the length stays the same. Operators like `+=` and `++` read the current value first. For a missing key that value is zero so `boxes["Bedana"]++` sets it to 1.

---

## 3. Reading Values

Read with the key in square brackets.

![A lookup returns the stored value when the key exists and the zero value when it does not while delete of a missing key does nothing](../images/go-adding-reading-and-deleting-keys/read.png)

*Missing keys read as zero and delete never panics*

A lookup never fails. A missing key returns the zero value of the value type. For an int that is 0 and for a string it is empty. This is handy for counters but it hides the difference between a stored zero and a missing key. The next lesson shows how to tell them apart.

| Operation | Syntax | Missing key behaviour |
|---|---|---|
| Add or update | `m[k] = v` | Adds the key |
| Read | `v := m[k]` | Gives the zero value |
| Increment | `m[k]++` | Starts from zero |
| Delete | `delete(m, k)` | Does nothing |
| Count | `len(m)` | Counts only stored keys |

---

## 4. Deleting and Clearing

The built in `delete` removes one key.

Call it with the map and the key. If the key is not there nothing happens. It is safe even on a nil map. Since Go 1.21 the built in `clear` removes every entry at once and keeps the map ready for new writes.

One more rule matters here. You cannot take the address of a map element. Writing `&boxes["Shahi"]` does not compile because the runtime may move entries when the map grows.

---

## 5. Full Demo Program

This program counts litchi boxes by variety. It needs Go 1.21 or newer for `clear`.

```go
package main

import "fmt"

func main() {
	boxes := map[string]int{}

	boxes["Shahi"] = 40
	boxes["China"] = 25
	fmt.Println("after add:", boxes, len(boxes))

	boxes["Shahi"] = 55
	fmt.Println("after overwrite:", boxes["Shahi"], len(boxes))

	boxes["China"] += 10
	boxes["Bedana"]++
	fmt.Println("after update:", boxes)

	fmt.Println("missing key:", boxes["Purbi"])

	delete(boxes, "Bedana")
	delete(boxes, "Purbi")
	fmt.Println("after delete:", boxes, len(boxes))

	labels := map[string][]string{}
	labels["Shahi"] = append(labels["Shahi"], "export")
	labels["Shahi"] = append(labels["Shahi"], "grade A")
	fmt.Println("labels:", labels)

	clear(boxes)
	fmt.Println("after clear:", boxes, len(boxes), boxes == nil)
}
```

Save it as litchi.go and run `go run litchi.go` to see this output.

```plaintext
after add: map[China:25 Shahi:40] 2
after overwrite: 55 2
after update: map[Bedana:1 China:35 Shahi:55]
missing key: 0
after delete: map[China:35 Shahi:55] 2
labels: map[Shahi:[export grade A]]
after clear: map[] 0 false
```

1. Two assignments add two keys and the length becomes 2.
2. Writing Shahi again replaces 40 with 55 and the length stays 2.
3. `+=` updates China and `++` creates Bedana with value 1.
4. Reading Purbi returns 0 and deleting it later does nothing.
5. Appending to a missing slice value works because the zero value is a nil slice.

Try these changes yourself.

- Delete a key from a nil map and confirm there is no panic.
- Try `p := &boxes["China"]` and read the compiler error.
- Store a value of 0 for a key and compare its lookup with a missing key.

---

## 6. Common Mistakes

These map mistakes are quiet and easy to ship.

- Treating a zero result as proof that the key is missing.
- Checking for a key before deleting it when delete is already safe.
- Trying to take the address of a map value.
- Expecting `clear` to set the map to nil.

> **Golden Rule**
> 
> Writes add or replace and reads never fail. A zero value may mean missing or may mean stored zero so check when it matters.

---

## 7. Interview Questions

These are quick checks of map behaviour.

| Question | Short answer |
|---|---|
| What does m[k] return for a missing key? | The zero value of the value type |
| Does delete panic on a missing key? | No. It does nothing |
| Does assigning an existing key change len? | No. It only replaces the value |
| Can you write &m[k]? | No. Map elements are not addressable |
| What does clear do to a map? | Removes all entries and keeps the map usable |

---

## 8. Quick Revision

Five rules for daily map work.

- m[k] = v adds a new key or replaces an old value.
- Reading a missing key gives zero for its type.
- m[k]++ works on new keys because they start at zero.
- delete removes one key and is safe when the key is absent.
- clear removes every entry while the map stays non nil.

The next lesson **The Comma Ok Idiom** shows how to tell a missing key from a stored zero.

