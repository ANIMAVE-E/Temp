# Multidimensional Slices

*Go › Arrays and Slices*

Source: https://algorithmxlr8.io/languages/go/module-7-arrays-and-slices/go-multidimensional-slices

Many problems are shaped like a grid. Seats in a hall or cells in a game board or trays on shelves all have rows and columns. Go has no special matrix type. You build grids from a slice whose elements are themselves slices.

![An outer slice called trays holds three row headers and each row points to its own array of four numbers](../images/go-multidimensional-slices/overview.png)

*A slice of slices is a list of separate rows*

This lesson shows how to create a two dimensional slice and fill it safely. You will see jagged rows of different lengths and compare slices of slices with fixed arrays of arrays. The demo counts pedas on the shelves of a sweet shop.

---

## 1. Why Grids Need Care

A grid looks simple but every row must get its own memory.

### 1.1 A story from Mathura

> 💡 **Step by Step**
> 
> - Gopal runs a peda shop near the Mathura market with three shelves of four trays each.
> - He made the outer slice with `make([][]int, 3)` and tried to write into a tray at once.
> - The program panicked because every row was still nil.
> - Radha added a loop that made each row and later fixed a bug where two shelves shared one row.

### 1.2 Shelves and trays

> 💡 **Think of It Like This**
> 
> A sweet shop cupboard has shelves. Each shelf holds its own row of trays. Some shelves are short and hold two trays while others hold six.
> 
> **The cupboard is the outer slice. Each shelf is an inner slice. The trays are the values. Shelves of different sizes are jagged rows. If two labels point at the same shelf then a sweet placed there appears under both labels.**

---

## 2. Creating a Slice of Slices

The type `[][]int` means a slice whose elements are `[]int`.

### 2.1 With a literal

Write rows inside braces. Each row may have a different length.

```go
orders := [][]string{
	{"peda"},
	{"peda", "barfi", "laddu"},
	{},
}
```

### 2.2 With make and a loop

For a grid of known size make the outer slice first. Then make each row in a loop.

```go
grid := make([][]int, rows)
for r := range grid {
	grid[r] = make([]int, cols)
}
```

![Making the outer slice gives nil rows and the loop makes a fresh array per row while reusing one row makes every row share it](../images/go-multidimensional-slices/build.png)

*Build every row with its own make call*

Skipping the loop leaves every row nil. Reading `grid[0][1]` then panics with index out of range. Reusing the same row slice for every row is the other trap. All rows then share one array.

---

## 3. Reading and Looping

Use two indexes. The first picks the row and the second picks the column.

- `trays[2][3]` is the fourth tray on the third shelf.
- `len(trays)` is the number of rows.
- `len(trays[r])` is the length of row r and may differ per row.
- A nested range loop visits every value row by row.

---

## 4. Arrays of Arrays

When the size is fixed you can use `[2][3]int` instead.

| Feature | Slice of slices | Array of arrays |
|---|---|---|
| Size | Decided at run time | Fixed in the type |
| Rows | Can have different lengths | Always the same length |
| Zero value | nil outer slice | Grid full of zeros |
| Memory | One array per row | One block for the whole grid |
| Assignment | Shares rows | Copies every value |

An array grid is ready to use right after `var board [2][3]int` with no loop. It suits small fixed boards like tic tac toe.

---

## 5. Full Demo Program

This program tracks peda trays on shop shelves. It runs on Go 1.22 or newer.

```go
package main

import "fmt"

func newGrid(rows, cols int) [][]int {
	grid := make([][]int, rows)
	for r := range grid {
		grid[r] = make([]int, cols)
	}
	return grid
}

func main() {
	trays := newGrid(3, 4)
	trays[0][1] = 12
	trays[2][3] = 30
	for r, row := range trays {
		fmt.Println("shelf", r, row)
	}

	orders := [][]string{
		{"peda"},
		{"peda", "barfi", "laddu"},
		{},
	}
	for i, list := range orders {
		fmt.Println("customer", i, "items:", len(list))
	}
	orders[2] = append(orders[2], "rabri")
	fmt.Println("last customer:", orders[2])

	var board [2][3]int
	board[1][2] = 9
	fmt.Println("array grid:", board, len(board), len(board[0]))

	wrong := make([][]int, 2)
	row := []int{0, 0}
	wrong[0] = row
	wrong[1] = row
	wrong[0][0] = 5
	fmt.Println("shared rows:", wrong)

	total := 0
	for _, row := range trays {
		for _, n := range row {
			total += n
		}
	}
	fmt.Println("total pedas:", total)
}
```

Save it as peda.go and run `go run peda.go` to see this output.

```plaintext
shelf 0 [0 12 0 0]
shelf 1 [0 0 0 0]
shelf 2 [0 0 0 30]
customer 0 items: 1
customer 1 items: 3
customer 2 items: 0
last customer: [rabri]
array grid: [[0 0 0] [0 0 9]] 2 3
shared rows: [[5 0] [5 0]]
total pedas: 42
```

1. `newGrid` makes three rows of four zeros and two trays are then filled.
2. The jagged `orders` slice has rows of length 1 and 3 and 0.
3. Appending to `orders[2]` grows just that row.
4. The array grid needs no setup and its two lengths come from the type.
5. The `wrong` grid reuses one row so writing to row 0 also changes row 1.

Try these changes yourself.

- Remove the inner make in `newGrid` and read the panic.
- Fix the `wrong` grid by giving row 1 its own `make` call.
- Add a column total that sums `trays[r][c]` for each c.

---

## 6. Common Mistakes

Grid bugs usually come from setup.

- Making only the outer slice and writing into nil rows.
- Assigning one row slice to several rows so they all share memory.
- Assuming every row has the same length in a jagged grid.
- Swapping row and column indexes in nested loops.

> **Golden Rule**
> 
> One make for the outer slice and one make per row. Every row needs its own memory.

---

## 7. Interview Questions

Grids show up in matrix and board problems.

| Question | Short answer |
|---|---|
| What is [][]int? | An outer slice that holds rows of int slices |
| Why can rows have different lengths? | Each row is an independent slice |
| What happens if you skip making the rows? | Rows are nil and indexing them panics |
| When would you use [3][3]int? | When the size is fixed and known at compile time |
| How do you get the column count of row r? | Call len on that row |

---

## 8. Quick Revision

Remember these points about grids.

- A two dimensional slice is a slice of slices.
- Make the outer slice and then make each row in a loop.
- Rows can be jagged with different lengths.
- Sharing a row between indexes links them together.
- Arrays of arrays are fixed and ready to use with zeros.

The next lesson **How Slices Work Internally** opens the slice header and the growth rules behind everything in this module.

