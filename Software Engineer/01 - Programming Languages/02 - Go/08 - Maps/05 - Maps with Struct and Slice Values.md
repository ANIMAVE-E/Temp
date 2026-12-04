# Maps with Struct and Slice Values

*Go › Maps*

Source: https://algorithmxlr8.io/languages/go/module-8-maps/go-maps-with-struct-and-slice-values

Real data rarely fits in a single number. A map value can be a struct with several fields or a slice that holds a list or even another map. Each choice has one rule you must know to update the value correctly.

![Looking up Ramaiah returns a copy of the struct which is changed to 50 bags and then stored back under the same key](../images/go-maps-with-struct-and-slice-values/overview.png)

*A struct value in a map is updated by copy and store*

This lesson shows maps of structs and maps of pointers to structs. You will also use maps of slices and maps of maps. The demo keeps records for a rice mill that buys paddy from farmers.

---

## 1. Richer Values Need Care

The moment a value has fields the update rules change.

### 1.1 A story from Nellore

> 💡 **Step by Step**
> 
> - Venkat runs a rice mill near Nellore and records each farmer with a village and a bag count.
> - He wrote `farmers[name].Bags += 10` and the build failed.
> - He then tried a map of slices for deliveries and forgot to assign the append result back.
> - Padma showed him the copy and store pattern and the append assignment and both bugs went away.

### 1.2 Files in an office cabinet

> 💡 **Think of It Like This**
> 
> A clerk keeps farmer files in a cabinet. When you ask for a file you get a photocopy and not the original. To change the record you edit the photocopy and hand it back to be filed. Some cabinets hold only slips with a room number where the real file sits.
> 
> **The cabinet is the map. The photocopy is the struct value you read. Filing it back is the store step. The slip with a room number is a pointer value that lets you edit the real file directly.**

---

## 2. Maps of Structs

A lookup on a map of structs returns a copy of the struct.

```go
f := farmers["Ramaiah"]
f.Bags += 10
farmers["Ramaiah"] = f
```

You cannot write `farmers["Ramaiah"].Bags = 50`. The compiler rejects it because a map element is not addressable. Read the struct into a variable and change it and then store it back. Reading a single field such as `farmers[k].Bags` is fine.

---

## 3. Maps of Pointers to Structs

When fields change often store pointers instead.

```go
accounts := map[string]*account{
	"A1": {Name: "Ramaiah", Due: 5000},
}
accounts["A1"].Due -= 2000
```

The map now holds a pointer. The lookup copies the pointer and the pointer leads to the one real struct. So editing a field through it works in place. Be careful with a missing key because the lookup returns nil and using a field of nil panics.

![Rare field changes suit a map of structs with copy change store while frequent changes suit a map of pointers that edits one shared struct](../images/go-maps-with-struct-and-slice-values/choices.png)

*Choosing between struct values and pointer values*

| Value type | Update style | Watch out for |
|---|---|---|
| `map[string]farmer` | Copy then change then store | Field assignment does not compile |
| `map[string]*account` | Change the field directly | Missing key gives nil |
| `map[string][]int` | Append and assign back | Forgetting the assignment |
| `map[string]map[string]int` | Create the inner map first | Writing to a nil inner map panics |

---

## 4. Maps of Slices and Maps of Maps

Grouping many items under one key is very common.

### 4.1 Slice values

Write `m[k] = append(m[k], x)`. A missing key gives a nil slice and append handles nil. Without the assignment the map keeps the old slice header and the new item is lost.

### 4.2 Map values

An inner map starts as nil. Check for nil and create it before the first write. After that you can write two levels deep with `grades[v][g]++`.

---

## 5. Full Demo Program

This program keeps rice mill records. It needs Go 1.23 or newer for sorted keys.

```go
package main

import (
	"fmt"
	"maps"
	"slices"
)

type farmer struct {
	Village string
	Bags    int
}

type account struct {
	Name string
	Due  int
}

func main() {
	farmers := map[string]farmer{
		"Ramaiah": {Village: "Kovur", Bags: 40},
		"Sujatha": {Village: "Buchi", Bags: 25},
	}
	f := farmers["Ramaiah"]
	f.Bags += 10
	farmers["Ramaiah"] = f
	fmt.Println("Ramaiah bags:", farmers["Ramaiah"].Bags)

	accounts := map[string]*account{
		"A1": {Name: "Ramaiah", Due: 5000},
	}
	accounts["A1"].Due -= 2000
	fmt.Println("A1 due:", accounts["A1"].Due)

	deliveries := map[string][]int{}
	deliveries["Kovur"] = append(deliveries["Kovur"], 12, 18)
	deliveries["Buchi"] = append(deliveries["Buchi"], 9)
	deliveries["Kovur"] = append(deliveries["Kovur"], 7)
	for _, v := range slices.Sorted(maps.Keys(deliveries)) {
		fmt.Println(v, deliveries[v], len(deliveries[v]))
	}

	grades := map[string]map[string]int{}
	for _, row := range []struct{ village, grade string }{
		{"Kovur", "A"}, {"Kovur", "B"}, {"Buchi", "A"}, {"Kovur", "A"},
	} {
		if grades[row.village] == nil {
			grades[row.village] = map[string]int{}
		}
		grades[row.village][row.grade]++
	}
	fmt.Println("grades:", grades)
}
```

Save it as rice.go and run `go run rice.go` to see this output.

```plaintext
Ramaiah bags: 50
A1 due: 3000
Buchi [9] 1
Kovur [12 18 7] 3
grades: map[Buchi:map[A:1] Kovur:map[A:2 B:1]]
```

1. Ramaiah is copied and changed and stored back so the map shows 50 bags.
2. The pointer map lets `accounts["A1"].Due -= 2000` work directly.
3. Each append is assigned back so Kovur collects three deliveries.
4. The inner grade map is created on first use for each village.
5. fmt prints nested maps with sorted keys so the output is stable.

Try these changes yourself.

- Write `farmers["Sujatha"].Bags++` and read the compiler message.
- Look up a missing account and touch its Due field to see the nil panic.
- Remove the nil check for grades and run the program again.

---

## 6. Common Mistakes

These three bugs cover almost every report from beginners.

- Assigning to a field of a struct stored by value in a map.
- Calling append on a map slice value and not storing the result.
- Writing into an inner map that was never created.
- Using a pointer map without checking that the key exists.

> **Golden Rule**
> 
> Values in a map come out as copies. Store them back after a change or keep pointers when you need in place edits.

---

## 7. Interview Questions

These questions check that you know about addressability.

| Question | Short answer |
|---|---|
| Why does m[k].f = v not compile for a struct value? | Map elements are not addressable |
| How do you update a struct stored by value? | Copy it and change it and store it back |
| When would you store pointers in a map? | When fields change often and you want in place edits |
| How do you add to a map of slices? | m[k] = append(m[k], x) |
| What must you do before writing to a nested map? | Create the inner map if it is nil |

---

## 8. Quick Revision

Five rules for rich map values.

- A struct read from a map is a copy.
- Copy then change then store to update a struct value.
- Pointer values allow direct field edits but can be nil.
- Always assign the result of append back to the map.
- Create inner maps before writing to them.

The next lesson **How Maps Work Internally** explains hashing and buckets and growth inside the runtime.

