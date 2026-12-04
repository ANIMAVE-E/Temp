# How Maps Work Internally

*Go › Maps*

Source: https://algorithmxlr8.io/languages/go/module-8-maps/go-how-maps-work-internally

A Go map looks like a simple box of key value pairs but inside it is a carefully tuned hash table. Since Go 1.24 the runtime uses a design called a Swiss table. Knowing its shape explains why lookups are fast and why order is random and why maps are not safe for concurrent writes.

![A key is hashed with a per map seed and the hash is split into H1 to pick a group and H2 to match control bytes before the full key is compared](../images/go-how-maps-work-internally/overview.png)

*How one lookup finds its slot*

This lesson walks through hashing and groups and control bytes. You will see how a map grows without long pauses in the program. The demo checks a few facts you can observe from outside the runtime.

---

## 1. Why Look Inside

Map behaviour that seems strange becomes obvious once you see the table.

### 1.1 A story from Nizamabad

> 💡 **Step by Step**
> 
> - Srinivas runs a turmeric trading yard in Nizamabad and tracks lots in a big map.
> - His service slowed for a moment every time the map crossed a size limit.
> - Another day it crashed with concurrent map writes when two goroutines updated prices.
> - Swathi explained groups and growth and added a size hint and a mutex and both issues went away.

### 1.2 A post office sorting rack

> 💡 **Think of It Like This**
> 
> A post office sorts letters into racks. The pin code picks the rack. Each rack has eight pigeonholes with a tiny coloured sticker on each one. The clerk scans the stickers first and opens only the holes whose sticker matches.
> 
> **The pin code is H1 which picks the group. The pigeonholes are the eight slots. The stickers are the control bytes holding H2. Opening a hole and reading the full address is the key comparison.**

---

## 2. Hashing the Key

Every map gets a random seed when it is created.

The runtime hashes the key together with that seed into a 64 bit number. The seed means two maps with the same keys spread them differently. It also makes it hard for an attacker to craft keys that all collide. The hash is then split into two parts.

| Part | Bits | Used for |
|---|---|---|
| H1 | Upper 57 bits | Choosing which group to probe first |
| H2 | Lower 7 bits | Stored in a control byte for quick filtering |

---

## 3. Groups and Control Bytes

A table is an array of groups and each group has eight slots.

- Each group carries an 8 byte control word with one byte per slot.
- A control byte marks its slot as empty or deleted or full with the H2 value.
- A lookup compares H2 against all eight control bytes at once with bit tricks.
- Only slots whose byte matches get a full key comparison.
- If the group has an empty slot and no match the key is absent. Otherwise the probe moves to the next group.

Maps with eight or fewer entries skip the table and use a single group. That makes tiny maps very cheap.

---

## 4. Growth Without Long Pauses

A map is really a directory that points to one or more tables.

![A directory points to tables and a table that reaches 7/8 full doubles if small or splits into two tables at 1024 slots](../images/go-how-maps-work-internally/grow.png)

*Each table grows on its own*

A table grows when it becomes 7/8 full. Small tables double in place. A table never grows past 1024 slots. Instead it splits into two tables and the directory is updated. Only one table is rebuilt at a time so a huge map never copies everything in one go.

| Fact | Value |
|---|---|
| Slots per group | 8 |
| Maximum load before growth | 7/8 |
| Largest single table | 1024 slots |
| Map variable size | One pointer |
| Design before Go 1.24 | Buckets of 8 with overflow chains |

Deleting entries marks slots as deleted but tables do not shrink. A map that once held a million keys keeps its memory until the map itself is dropped.

---

## 5. Full Demo Program

This program checks map facts from the outside. It needs Go 1.24 or newer for the Swiss table design though the printed results hold on older versions too.

```go
package main

import (
	"fmt"
	"math"
	"testing"
	"unsafe"
)

func fill(m map[int]int, n int) {
	for i := 0; i < n; i++ {
		m[i] = i * 2
	}
}

func main() {
	var lots map[string]int
	fmt.Println("map variable size:", unsafe.Sizeof(lots), "bytes")

	noHint := testing.AllocsPerRun(20, func() {
		m := make(map[int]int)
		fill(m, 5000)
	})
	withHint := testing.AllocsPerRun(20, func() {
		m := make(map[int]int, 5000)
		fill(m, 5000)
	})
	fmt.Println("fewer allocations with a hint:", withHint < noHint)

	small := map[string]int{"Armoor": 3, "Bodhan": 5}
	alias := small
	alias["Kamareddy"] = 7
	fmt.Println("same table:", len(small))

	odd := map[float64]string{}
	odd[math.NaN()] = "lot A"
	odd[math.NaN()] = "lot B"
	_, found := odd[math.NaN()]
	fmt.Println("NaN keys:", len(odd), "found:", found)
}
```

Save it as turmeric.go and run `go run turmeric.go` to see this output.

```plaintext
map variable size: 8 bytes
fewer allocations with a hint: true
same table: 3
NaN keys: 2 found: false
```

1. A map variable is 8 bytes because it only holds a pointer to the runtime map.
2. A size hint cuts allocations because tables are built at the right size once.
3. Assigning a map shares the same table so the alias adds a third lot.
4. NaN is never equal to itself so each NaN key lands in a new slot and can never be found.
5. No line prints raw iteration order so the output is the same every run.

Try these changes yourself.

- Print the two allocation counts and compare them.
- Raise the fill size to 50000 and check the hint still helps.
- Write to one map from two goroutines and read the fatal error.

---

## 6. Common Mistakes

These mistakes come from treating a map as a magic box.

- Writing to a map from several goroutines without a lock.
- Expecting memory to return after deleting most keys.
- Using floating point keys where NaN can appear.
- Skipping the size hint for a map that will clearly hold many entries.

> **Golden Rule**
> 
> A map is a hash table with a pointer handle. Guard it with a lock across goroutines and give it a size hint when you know the size.

---

## 7. Interview Questions

Senior Go interviews often reach into map internals.

| Question | Short answer |
|---|---|
| What design do Go maps use since 1.24? | Swiss tables with groups of eight slots |
| What are H1 and H2? | Hash parts that pick a group and filter slots |
| When does a table grow? | When it is 7/8 full |
| Why are concurrent writes fatal? | The table has no internal locking and can corrupt |
| Do maps shrink after deletes? | No. Memory stays until the map is dropped |

---

## 8. Quick Revision

The map internals in five lines.

- Keys are hashed with a random per map seed.
- H1 chooses a group and H2 filters its eight slots.
- Tables grow at 7/8 load and split at 1024 slots.
- A map variable is a single pointer so assignment shares the table.
- Maps never shrink and are unsafe for concurrent writes.

This completes Module 8. The next lesson **The strings Package** starts Module 9 with Go's toolkit for text.

