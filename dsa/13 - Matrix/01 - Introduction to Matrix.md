# Introduction to Matrix

> Understand how 2D arrays work and how to move across rows and columns

Source: https://algorithmxlr8.io/dsa-topic/matrix-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/matrix-introduction-c018a7a4ccff61e8d795.mp4)

[![Video lesson](images/matrix-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/matrix-introduction-c018a7a4ccff61e8d795.mp4)

## Introduction

A **matrix** is a table of values arranged in **rows** and **columns**. In code it is a **2D array**, which means an array whose elements are themselves arrays.

Think of a cinema hall. Every seat has a row number and a seat number in that row. Tell the usher "row 1, seat 2" and they walk straight to it. A matrix finds a value the same way.

Grids show up everywhere in interviews. Game boards, maps, images and spreadsheets are all matrices. Problems like counting islands or printing a matrix in spiral order are built on a few basic moves you will learn here.

After this doc you will be able to read any cell, walk a matrix in the common orders and visit the neighbours of a cell without ever stepping outside the grid.

![A 3 by 4 matrix with values 1 to 12. The cell at row 1 and column 2 holds 7 and is highlighted.](images/matrix-introduction/01-overview-d006e22c.png)

*Every cell has a row index and a column index. matrix[1][2] is 7.*

## 1. The Problem It Solves

Say a small hall has 3 rows with 4 seats in each row. The seats are numbered 1 to 12, row after row. We want to read any seat and find the seats next to it.

### The Naive Way

A first idea is to keep all 12 seats in one plain array called `flat`. Seat 1 sits at index 0 and seat 12 at index 11.

To read the seat at row 1 and column 2 you must work out the index yourself. Each row holds 4 seats, so the index is 1 × 4 + 2 = 6. `flat[6]` is 7.

Finding a neighbour is worse. Seat 4 is the last seat of row 0 at index 3. Add 1 to move right and you land on index 4, which holds 5. But 5 is the first seat of row 1. It is not next to seat 4 at all.

![A flat array of six cells. Index 3 holds 4 and is blue. Index 4 holds 5 and is red because it belongs to row 1.](images/matrix-introduction/02-flat-wrap-5a2b4f10.png)

*Moving right from the end of a row wraps into the next row without any error.*

### Why the Naive Way Is Awkward

The flat array is not slow. Reading an index is still O(1). The trouble is that the row and column are hidden inside one number. Every move needs extra maths and an extra check for the row edges.

A small slip gives a wrong neighbour and no error at all. That kind of bug is very hard to find in a big grid.

## 2. The Core Idea

Keep the two directions apart. Store each row as its own array and keep all the rows in an outer array. Now a cell has two separate numbers: the **row index** `r` and the **column index** `c`.

`matrix[1]` gives the whole row 1, which is the plain array 5, 6, 7, 8. Then `[2]` picks index 2 inside that row. So `matrix[1][2]` is 7.

![The outer array matrix points to three rows. Row 1 holds 5, 6, 7 and 8 and is blue. Index 2 of row 1 gives 7.](images/matrix-introduction/03-array-of-arrays-fb31e6e9.png)

*The first index picks a row. The second index picks a cell inside that row.*

> 💡 **matrix[r][c]: row first, then column.** A cell exists only when 0 ≤ r < rows and 0 ≤ c < cols.

Why does this fix the seat 4 problem? The right neighbour of `(0,3)` is `(0,4)`. Column 4 is not less than 4, so we know at once that no such seat exists. The row can never wrap by mistake because it is a separate number.

Reading a cell is still O(1). When a matrix sits in one block of memory, the computer does the same sum we did by hand. Row r starts after r full rows, so the cell is at position r × cols + c.

![matrix12 turns into position 1 × 4 + 2 = 6 and slot 6 holds 7.](images/matrix-introduction/04-address-17cac244.png)

*The row major formula r × cols + c finds a cell in one step.*

> **Note:** C++ arrays such as `int matrix[3][4]` keep all 12 values in one block, row after row. This layout is called **row major**. Java, Python, Go and C# `int[][]` keep each row as its own array. The outer array holds the rows. Either way, `matrix[r][c]` is O(1).

## 3. Creating and Accessing a Matrix

A matrix with m rows and n columns is called an **m × n** matrix. Our example has 3 rows and 4 columns, so it is a 3 × 4 matrix with 12 cells.

Rows run across from left to right. Columns run down from top to bottom. Both indices start at 0, so the first cell is `matrix[0][0]` and the last is `matrix[2][3]`.

| Access | Row | Column | Value |
|---|---|---|---|
| `matrix[0][0]` | 0 | 0 | 1 |
| `matrix[0][3]` | 0 | 3 | 4 |
| `matrix[1][2]` | 1 | 2 | 7 |
| `matrix[2][1]` | 2 | 1 | 10 |

You never hard code the size. The number of rows is the length of the outer array. The number of columns is the length of any row, usually row 0.

The program below builds the 3 × 4 matrix and prints its size and four cells. Then it creates a 2 × 3 grid of zeros and sets one cell to 5.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main() {
    vector<vector<int>> matrix = {
        {1, 2, 3, 4},
        {5, 6, 7, 8},
        {9, 10, 11, 12}
    };
    int rows = matrix.size();
    int cols = matrix[0].size();
    cout << "rows = " << rows << ", cols = " << cols << "\n";
    cout << "matrix[0][0] = " << matrix[0][0] << "\n";
    cout << "matrix[0][3] = " << matrix[0][3] << "\n";
    cout << "matrix[1][2] = " << matrix[1][2] << "\n";
    cout << "matrix[2][1] = " << matrix[2][1] << "\n";

    vector<vector<int>> grid(2, vector<int>(3, 0));
    grid[0][1] = 5;
    for (auto& row : grid) {
        for (int c = 0; c < (int)row.size(); c++) {
            cout << row[c] << (c + 1 < (int)row.size() ? " " : "\n");
        }
    }
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int[][] matrix = {
            {1, 2, 3, 4},
            {5, 6, 7, 8},
            {9, 10, 11, 12}
        };
        int rows = matrix.length;
        int cols = matrix[0].length;
        System.out.println("rows = " + rows + ", cols = " + cols);
        System.out.println("matrix[0][0] = " + matrix[0][0]);
        System.out.println("matrix[0][3] = " + matrix[0][3]);
        System.out.println("matrix[1][2] = " + matrix[1][2]);
        System.out.println("matrix[2][1] = " + matrix[2][1]);

        int[][] grid = new int[2][3];
        grid[0][1] = 5;
        for (int[] row : grid) {
            StringBuilder sb = new StringBuilder();
            for (int c = 0; c < row.length; c++) {
                if (c > 0) sb.append(" ");
                sb.append(row[c]);
            }
            System.out.println(sb);
        }
    }
}
```

**python**

```python
def main():
    matrix = [
        [1, 2, 3, 4],
        [5, 6, 7, 8],
        [9, 10, 11, 12]
    ]
    rows = len(matrix)
    cols = len(matrix[0])
    print(f"rows = {rows}, cols = {cols}")
    print(f"matrix[0][0] = {matrix[0][0]}")
    print(f"matrix[0][3] = {matrix[0][3]}")
    print(f"matrix[1][2] = {matrix[1][2]}")
    print(f"matrix[2][1] = {matrix[2][1]}")

    grid = [[0] * 3 for _ in range(2)]
    grid[0][1] = 5
    for row in grid:
        print(" ".join(str(x) for x in row))


if __name__ == "__main__":
    main()
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int[][] matrix =
        {
            new int[] { 1, 2, 3, 4 },
            new int[] { 5, 6, 7, 8 },
            new int[] { 9, 10, 11, 12 }
        };
        int rows = matrix.Length;
        int cols = matrix[0].Length;
        Console.WriteLine("rows = " + rows + ", cols = " + cols);
        Console.WriteLine("matrix[0][0] = " + matrix[0][0]);
        Console.WriteLine("matrix[0][3] = " + matrix[0][3]);
        Console.WriteLine("matrix[1][2] = " + matrix[1][2]);
        Console.WriteLine("matrix[2][1] = " + matrix[2][1]);

        int[][] grid = new int[2][];
        for (int r = 0; r < 2; r++)
        {
            grid[r] = new int[3];
        }
        grid[0][1] = 5;
        foreach (int[] row in grid)
        {
            Console.WriteLine(string.Join(" ", row));
        }
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

func main() {
	matrix := [][]int{
		{1, 2, 3, 4},
		{5, 6, 7, 8},
		{9, 10, 11, 12},
	}
	rows := len(matrix)
	cols := len(matrix[0])
	fmt.Printf("rows = %d, cols = %d\n", rows, cols)
	fmt.Printf("matrix[0][0] = %d\n", matrix[0][0])
	fmt.Printf("matrix[0][3] = %d\n", matrix[0][3])
	fmt.Printf("matrix[1][2] = %d\n", matrix[1][2])
	fmt.Printf("matrix[2][1] = %d\n", matrix[2][1])

	grid := make([][]int, 2)
	for r := range grid {
		grid[r] = make([]int, 3)
	}
	grid[0][1] = 5
	for _, row := range grid {
		parts := make([]string, len(row))
		for c, x := range row {
			parts[c] = fmt.Sprint(x)
		}
		fmt.Println(strings.Join(parts, " "))
	}
}
```

- `rows` is the length of the outer array and `cols` is the length of `matrix[0]`. Here they are 3 and 4.
- Java `new int[2][3]` fills every cell with 0 by itself. C++ uses `vector<vector<int>>(2, vector<int>(3, 0))`.
- C# and Go first create the outer array. Then a loop gives each row its own array of 3 zeros.
- Python builds each row with `[[0] * 3 for _ in range(2)]`. Each pass of the loop makes a brand new row.
- The output ends with the rows 0 5 0 and 0 0 0. Only `grid[0][1]` changed.

### Common Matrix Shapes

Problems often name the shape of the matrix. Knowing the names helps you guess what the question wants.

| Shape | What it means | Example |
|---|---|---|
| Square | rows = cols | 3 × 3, used in rotate and transpose |
| Row matrix | only 1 row | 1 × 5, works like a plain array |
| Column matrix | only 1 column | 5 × 1, a vertical array |
| Identity | square, 1 on the main diagonal, 0 elsewhere | multiplying by it changes nothing |
| Sparse | most cells are 0 | store only the non zero cells |

Many grid problems are **not** square. A map can be 3 × 4 or 100 × 2. So always keep `rows` and `cols` as two separate numbers.

## 4. Row Major and Column Major Traversal

**Traversal** means visiting every cell once. It needs two loops, one inside the other. The outer loop decides the order.

### Row Major Order

The outer loop goes over rows and the inner loop goes over columns. You read row 0 from left to right, then row 1, then row 2. This is how you read a page of a book.

![Row 0 is grey because it is done. Row 1 is blue because it is being read. Row 2 is still white.](images/matrix-introduction/05-row-major-a87caac1.png)

*Row major order finishes one whole row before it starts the next.*

On our matrix this gives 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12.

### Column Major Order

Swap the two loops. Now the outer loop goes over columns and the inner loop goes over rows. You read column 0 from top to bottom, then column 1, and so on.

| Order | Outer loop | Inner loop | Visit order |
|---|---|---|---|
| Row major | r = 0 to rows − 1 | c = 0 to cols − 1 | 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 |
| Column major | c = 0 to cols − 1 | r = 0 to rows − 1 | 1, 5, 9, 2, 6, 10, 3, 7, 11, 4, 8, 12 |

Both orders touch all m × n cells once, so both cost O(m × n). Row major is usually a little faster in practice. The cells of one row sit next to each other in memory, and the CPU cache likes reading neighbouring memory.

> **Note:** Whichever order you pick, keep `r` with `rows` and `c` with `cols`. On a 3 × 4 matrix a loop like `c < rows` skips column 3 without any error.

## 5. Neighbours and Direction Arrays

Many grid problems ask you to move from a cell to the cells next to it. These are its **neighbours**. From `(r, c)` one step up is `(r − 1, c)` and one step down is `(r + 1, c)`. One step left is `(r, c − 1)` and one step right is `(r, c + 1)`.

Writing four separate blocks of code for four moves is long and easy to get wrong. Instead, store each move as a pair `(dr, dc)`. `dr` is the change in row and `dc` is the change in column. A list of these pairs is called a **direction array**.

### Four Directions

| Direction | (dr, dc) | From (1,2) | Value |
|---|---|---|---|
| Up | (−1, 0) | (0,2) | 3 |
| Down | (1, 0) | (2,2) | 11 |
| Left | (0, −1) | (1,1) | 6 |
| Right | (0, 1) | (1,3) | 8 |

![Cell (1,2) with value 7 is blue. Its four neighbours 3, 11, 6 and 8 are grey.](images/matrix-introduction/06-four-directions-36e46b70.png)

*The four neighbours of 7 are found by adding each pair to (1,2).*

One loop now handles every move. For each pair, `newRow = row + dr` and `newCol = col + dc`. Adding a new direction only means adding one more pair.

### Eight Directions

Some problems also count the diagonal cells as neighbours. A king in chess moves like this. Add four more pairs.

| Direction | (dr, dc) | From (1,2) | Value |
|---|---|---|---|
| Up left | (−1, −1) | (0,1) | 2 |
| Up right | (−1, 1) | (0,3) | 4 |
| Down left | (1, −1) | (2,1) | 10 |
| Down right | (1, 1) | (2,3) | 12 |

![Cell (1,2) with value 7 is blue. All eight cells around it are grey.](images/matrix-introduction/07-eight-directions-a2ea6adc.png)

*With diagonals, 7 has eight neighbours.*

> 💡 **Next cell = (row + dr, col + dc).** Loop over the direction array instead of writing each move by hand.

## 6. Boundary Checking

Cells on the edge of the grid have fewer neighbours. Take `(0,3)`, the top right corner holding 4. Adding the four pairs gives four positions, but two of them do not exist.

| Move | New cell | Check | Result |
|---|---|---|---|
| Up | (−1,3) | row −1 is below 0 | outside, skip |
| Down | (1,3) | 0 ≤ 1 < 3 and 0 ≤ 3 < 4 | valid, value 8 |
| Left | (0,2) | 0 ≤ 0 < 3 and 0 ≤ 2 < 4 | valid, value 3 |
| Right | (0,4) | column 4 is not less than 4 | outside, skip |

![Corner cell (0,3) with value 4 is blue. Its valid neighbours 3 and 8 are grey.](images/matrix-introduction/08-boundary-727d22e6.png)

*At a corner only two of the four moves stay inside the grid.*

So you check every new position before you read it. The check is one small function called `isValid`. It returns true only when the row is between 0 and `rows − 1` and the column is between 0 and `cols − 1`.

A corner cell has 2 neighbours. A cell on an edge but not a corner has 3. A cell inside the grid has all 4.

> 💡 **Check first, then read.** Call `isValid(newRow, newCol, rows, cols)` before every `matrix[newRow][newCol]`.

> **Note:** Java, C# and Go stop with an error when an index is out of range. Python does too for big indices, but `matrix[-1]` quietly gives the last row. C++ may read random memory and carry on, so the bug can hide. The check protects you in every language.

## 7. Diagonal and Spiral Traversal

Some problems want the cells in a special order. Two orders come up often.

### Diagonal Order

Look at 2, 7 and 12. Each step moves one row down and one column right. These cells form one **diagonal**. For every cell on it `r − c` is the same, here −1.

![Cells 4, 3 and 8 are grey as done. Cells 2, 7 and 12 are blue as the current diagonal.](images/matrix-introduction/09-diagonal-62ad3a59.png)

*Diagonal d = 2 holds 2, 7 and 12.*

A 3 × 4 matrix has 3 + 4 − 1 = 6 such diagonals. The loop numbers them `d = 0` to `d = 5`, starting from the top right corner. Diagonal d starts at row `max(0, d − cols + 1)` and column `max(0, cols − 1 − d)`. From there it keeps adding 1 to both indices until it leaves the grid.

| d | Start cell | Cells |
|---|---|---|
| 0 | (0,3) | 4 |
| 1 | (0,2) | 3, 8 |
| 2 | (0,1) | 2, 7, 12 |
| 3 | (0,0) | 1, 6, 11 |
| 4 | (1,0) | 5, 10 |
| 5 | (2,0) | 9 |

For d = 2 the start row is max(0, 2 − 3) = 0 and the start column is max(0, 4 − 1 − 2) = 1. So it starts at `(0,1)`. The full order is 4, 3, 8, 2, 7, 12, 1, 6, 11, 5, 10, 9.

### Spiral Order

**Spiral order** walks around the outside of the matrix and then moves inwards, layer by layer. It keeps four **boundaries**: `top`, `bottom`, `left` and `right`. They mark the first and last row and column not visited yet.

- Walk the top row from `left` to `right`, then move `top` down by 1.
- Walk the right column from `top` to `bottom`, then move `right` left by 1.
- If `top ≤ bottom`, walk the bottom row from `right` to `left`, then move `bottom` up by 1.
- If `left ≤ right`, walk the left column from `bottom` to `top`, then move `left` right by 1.
- Repeat while `top ≤ bottom` and `left ≤ right`.

The two checks matter when only one row or one column is left. Without them that row is walked twice. Section 9 runs the whole spiral by hand.

## 8. Matrix as a Graph

A **graph** is a set of points called nodes joined by lines called edges. A matrix is a graph in disguise. Every cell is a node and it has an edge to each of its neighbours.

You never store these edges. The direction array works them out whenever you need them. This is called an **implicit graph**. It means graph searches work on a grid with no extra setup.

### DFS and Counting Islands

Take a grid where 1 is land and 0 is water. An **island** is a group of land cells joined up, down, left or right. How many islands are there?

![A 3 by 4 grid of 1s and 0s. Land cells (0,0), (0,1) and (1,0) are blue. Land cells (1,3), (2,2) and (2,3) are red. Water cells are dashed.](images/matrix-introduction/14-islands-905b0e34.png)

*Blue is the first island and red is the second.*

Scan the grid in row major order. When you find a 1, you have found a new island, so add 1 to the count. Then run **DFS** (depth first search) from that cell. DFS goes as deep as it can in one direction before it comes back, and it turns every land cell of this island into 0.

Turning a visited cell into 0 is called **in place marking**. It means the scan will never count that island again, and you do not need a separate visited array.

| Scan reaches | Value | Action | Islands |
|---|---|---|---|
| (0,0) | 1 | new island, DFS clears (0,0), (1,0) and (0,1) | 1 |
| (0,1) to (1,2) | 0 | already water or cleared, skip | 1 |
| (1,3) | 1 | new island, DFS clears (1,3), (2,3) and (2,2) | 2 |
| (2,0) to (2,3) | 0 | water or cleared, skip | 2 |

The answer is **2 islands**. Each cell is cleared once, so DFS does O(m × n) work in total.

### BFS and Shortest Steps

**BFS** (breadth first search) uses a queue and visits cells level by level. All cells 1 step away come first, then all cells 2 steps away. So in a grid where every move costs 1, BFS finds the fewest steps from a start cell to any other cell.

> **Note:** In BFS, mark a cell as visited when you **push** it into the queue, not when you pop it. Otherwise the same cell can be pushed many times. In place marking changes the input grid, so copy the grid first if you still need it later.

## 9. Step by Step Example

Let us run spiral order by hand on our 3 × 4 matrix. At the start `top = 0`, `bottom = 2`, `left = 0` and `right = 3`. The list `order` starts empty.

### Walk the Top Row

Walk row 0 from column 0 to column 3 and add 1, 2, 3, 4. Row 0 is finished, so `top` becomes 1.

![Row 0 with values 1, 2, 3 and 4 is blue. All other cells are white.](images/matrix-introduction/10-spiral-top-107ea872.png)

*The top row adds 1, 2, 3 and 4.*

### Walk the Right Column

Walk column 3 from row 1 to row 2 and add 8 and 12. Column 3 is finished, so `right` becomes 2.

![Row 0 is grey. Cells 8 and 12 in column 3 are blue.](images/matrix-introduction/11-spiral-right-7d1d1577.png)

*The right column adds 8 and 12.*

### Walk the Bottom Row and Left Column

`top` is 1 and `bottom` is 2. Since 1 ≤ 2, walk row 2 from column 2 back to column 0 and add 11, 10, 9. Then `bottom` becomes 1.

`left` is 0 and `right` is 2. Since 0 ≤ 2, walk column 0 from row 1 up to row 1 and add 5. Then `left` becomes 1. The outer layer is done.

![The outer cells already added are grey. Cells 11, 10, 9 and 5 are blue. Cells 6 and 7 are still white.](images/matrix-introduction/12-spiral-bottom-left-ebe45720.png)

*The bottom row adds 11, 10 and 9. The left column adds 5.*

### Walk the Inner Row

Now `top = 1`, `bottom = 1`, `left = 1` and `right = 2`. The loop runs again. Walk row 1 from column 1 to column 2 and add 6 and 7. Then `top` becomes 2.

The right column runs from row 2 to row 1, which is empty. `right` becomes 1. Now `top = 2` is bigger than `bottom = 1`, so the bottom row is skipped. The left column would go from row 1 up to row 2. That range is empty too. `left` becomes 2 and the loop stops.

![All outer cells are grey. Cells 6 and 7 are red as the last ones added.](images/matrix-introduction/13-spiral-inner-9635d077.png)

*The inner row adds 6 and 7 and the spiral is complete.*

| Step | top, bottom, left, right | Walk | Adds | Then |
|---|---|---|---|---|
| 1 | 0, 2, 0, 3 | top row 0 | 1, 2, 3, 4 | top = 1 |
| 2 | 1, 2, 0, 3 | right column 3 | 8, 12 | right = 2 |
| 3 | 1, 2, 0, 2 | bottom row 2 | 11, 10, 9 | bottom = 1 |
| 4 | 1, 1, 0, 2 | left column 0 | 5 | left = 1 |
| 5 | 1, 1, 1, 2 | top row 1 | 6, 7 | top = 2 |
| 6 | 2, 1, 1, 2 | right column 2 | nothing | right = 1 |
| 7 | 2, 1, 1, 1 | bottom row skipped, left column empty | nothing | left = 2, stop |

The spiral order is **1, 2, 3, 4, 8, 12, 11, 10, 9, 5, 6, 7**. All 12 cells were added exactly once.

Now see why the checks matter. Without the `top ≤ bottom` check, step 7 would walk row 1 again from column 1 to column 1. It would add 6 a second time.

## 10. Code Implementation

The program below puts every idea of this doc together. It walks the 3 × 4 matrix in row major, column major, diagonal and spiral order. It prints the neighbours of `(1,2)` and of the corner `(0,3)`. Finally `countIslands` counts the islands in the 1 and 0 grid.

C# uses PascalCase names such as `IsValid` and `SpiralOrder`. Python uses snake_case names such as `is_valid` and `spiral_order`.

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

int directions[4][2] = {{-1, 0}, {1, 0}, {0, -1}, {0, 1}};

bool isValid(int r, int c, int rows, int cols) {
    return r >= 0 && r < rows && c >= 0 && c < cols;
}

vector<int> rowMajor(const vector<vector<int>>& matrix) {
    vector<int> order;
    int rows = matrix.size(), cols = matrix[0].size();
    for (int r = 0; r < rows; r++) {
        for (int c = 0; c < cols; c++) {
            order.push_back(matrix[r][c]);
        }
    }
    return order;
}

vector<int> colMajor(const vector<vector<int>>& matrix) {
    vector<int> order;
    int rows = matrix.size(), cols = matrix[0].size();
    for (int c = 0; c < cols; c++) {
        for (int r = 0; r < rows; r++) {
            order.push_back(matrix[r][c]);
        }
    }
    return order;
}

vector<int> neighbours(const vector<vector<int>>& matrix, int row, int col) {
    vector<int> result;
    int rows = matrix.size(), cols = matrix[0].size();
    for (auto& dir : directions) {
        int newRow = row + dir[0];
        int newCol = col + dir[1];
        if (isValid(newRow, newCol, rows, cols)) {
            result.push_back(matrix[newRow][newCol]);
        }
    }
    return result;
}

vector<int> diagonalOrder(const vector<vector<int>>& matrix) {
    vector<int> order;
    int rows = matrix.size(), cols = matrix[0].size();
    for (int d = 0; d < rows + cols - 1; d++) {
        int r = max(0, d - cols + 1);
        int c = max(0, cols - 1 - d);
        while (r < rows && c < cols) {
            order.push_back(matrix[r][c]);
            r++;
            c++;
        }
    }
    return order;
}

vector<int> spiralOrder(const vector<vector<int>>& matrix) {
    vector<int> order;
    int top = 0, bottom = matrix.size() - 1;
    int left = 0, right = matrix[0].size() - 1;
    while (top <= bottom && left <= right) {
        for (int c = left; c <= right; c++) order.push_back(matrix[top][c]);
        top++;
        for (int r = top; r <= bottom; r++) order.push_back(matrix[r][right]);
        right--;
        if (top <= bottom) {
            for (int c = right; c >= left; c--) order.push_back(matrix[bottom][c]);
            bottom--;
        }
        if (left <= right) {
            for (int r = bottom; r >= top; r--) order.push_back(matrix[r][left]);
            left++;
        }
    }
    return order;
}

void dfs(vector<vector<int>>& grid, int r, int c) {
    int rows = grid.size(), cols = grid[0].size();
    if (!isValid(r, c, rows, cols) || grid[r][c] != 1) return;
    grid[r][c] = 0;
    for (auto& dir : directions) {
        dfs(grid, r + dir[0], c + dir[1]);
    }
}

int countIslands(vector<vector<int>>& grid) {
    int islands = 0;
    for (int r = 0; r < (int)grid.size(); r++) {
        for (int c = 0; c < (int)grid[0].size(); c++) {
            if (grid[r][c] == 1) {
                islands++;
                dfs(grid, r, c);
            }
        }
    }
    return islands;
}

void show(const string& label, const vector<int>& values) {
    cout << label << ":";
    for (int x : values) cout << " " << x;
    cout << "\n";
}

int main() {
    vector<vector<int>> matrix = {
        {1, 2, 3, 4},
        {5, 6, 7, 8},
        {9, 10, 11, 12}
    };
    show("row major", rowMajor(matrix));
    show("column major", colMajor(matrix));
    show("neighbours of (1,2)", neighbours(matrix, 1, 2));
    show("neighbours of (0,3)", neighbours(matrix, 0, 3));
    show("diagonal", diagonalOrder(matrix));
    show("spiral", spiralOrder(matrix));

    vector<vector<int>> grid = {
        {1, 1, 0, 0},
        {1, 0, 0, 1},
        {0, 0, 1, 1}
    };
    cout << "islands: " << countIslands(grid) << "\n";
    return 0;
}
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    static int[][] directions = {{-1, 0}, {1, 0}, {0, -1}, {0, 1}};

    static boolean isValid(int r, int c, int rows, int cols) {
        return r >= 0 && r < rows && c >= 0 && c < cols;
    }

    static List<Integer> rowMajor(int[][] matrix) {
        List<Integer> order = new ArrayList<>();
        int rows = matrix.length, cols = matrix[0].length;
        for (int r = 0; r < rows; r++) {
            for (int c = 0; c < cols; c++) {
                order.add(matrix[r][c]);
            }
        }
        return order;
    }

    static List<Integer> colMajor(int[][] matrix) {
        List<Integer> order = new ArrayList<>();
        int rows = matrix.length, cols = matrix[0].length;
        for (int c = 0; c < cols; c++) {
            for (int r = 0; r < rows; r++) {
                order.add(matrix[r][c]);
            }
        }
        return order;
    }

    static List<Integer> neighbours(int[][] matrix, int row, int col) {
        List<Integer> result = new ArrayList<>();
        int rows = matrix.length, cols = matrix[0].length;
        for (int[] dir : directions) {
            int newRow = row + dir[0];
            int newCol = col + dir[1];
            if (isValid(newRow, newCol, rows, cols)) {
                result.add(matrix[newRow][newCol]);
            }
        }
        return result;
    }

    static List<Integer> diagonalOrder(int[][] matrix) {
        List<Integer> order = new ArrayList<>();
        int rows = matrix.length, cols = matrix[0].length;
        for (int d = 0; d < rows + cols - 1; d++) {
            int r = Math.max(0, d - cols + 1);
            int c = Math.max(0, cols - 1 - d);
            while (r < rows && c < cols) {
                order.add(matrix[r][c]);
                r++;
                c++;
            }
        }
        return order;
    }

    static List<Integer> spiralOrder(int[][] matrix) {
        List<Integer> order = new ArrayList<>();
        int top = 0, bottom = matrix.length - 1;
        int left = 0, right = matrix[0].length - 1;
        while (top <= bottom && left <= right) {
            for (int c = left; c <= right; c++) order.add(matrix[top][c]);
            top++;
            for (int r = top; r <= bottom; r++) order.add(matrix[r][right]);
            right--;
            if (top <= bottom) {
                for (int c = right; c >= left; c--) order.add(matrix[bottom][c]);
                bottom--;
            }
            if (left <= right) {
                for (int r = bottom; r >= top; r--) order.add(matrix[r][left]);
                left++;
            }
        }
        return order;
    }

    static void dfs(int[][] grid, int r, int c) {
        if (!isValid(r, c, grid.length, grid[0].length) || grid[r][c] != 1) return;
        grid[r][c] = 0;
        for (int[] dir : directions) {
            dfs(grid, r + dir[0], c + dir[1]);
        }
    }

    static int countIslands(int[][] grid) {
        int islands = 0;
        for (int r = 0; r < grid.length; r++) {
            for (int c = 0; c < grid[0].length; c++) {
                if (grid[r][c] == 1) {
                    islands++;
                    dfs(grid, r, c);
                }
            }
        }
        return islands;
    }

    static void show(String label, List<Integer> values) {
        StringBuilder sb = new StringBuilder(label + ":");
        for (int x : values) sb.append(" ").append(x);
        System.out.println(sb);
    }

    public static void main(String[] args) {
        int[][] matrix = {
            {1, 2, 3, 4},
            {5, 6, 7, 8},
            {9, 10, 11, 12}
        };
        show("row major", rowMajor(matrix));
        show("column major", colMajor(matrix));
        show("neighbours of (1,2)", neighbours(matrix, 1, 2));
        show("neighbours of (0,3)", neighbours(matrix, 0, 3));
        show("diagonal", diagonalOrder(matrix));
        show("spiral", spiralOrder(matrix));

        int[][] grid = {
            {1, 1, 0, 0},
            {1, 0, 0, 1},
            {0, 0, 1, 1}
        };
        System.out.println("islands: " + countIslands(grid));
    }
}
```

**python**

```python
DIRECTIONS = [(-1, 0), (1, 0), (0, -1), (0, 1)]


def is_valid(r, c, rows, cols):
    return 0 <= r < rows and 0 <= c < cols


def row_major(matrix):
    order = []
    rows, cols = len(matrix), len(matrix[0])
    for r in range(rows):
        for c in range(cols):
            order.append(matrix[r][c])
    return order


def col_major(matrix):
    order = []
    rows, cols = len(matrix), len(matrix[0])
    for c in range(cols):
        for r in range(rows):
            order.append(matrix[r][c])
    return order


def neighbours(matrix, row, col):
    result = []
    rows, cols = len(matrix), len(matrix[0])
    for dr, dc in DIRECTIONS:
        new_row = row + dr
        new_col = col + dc
        if is_valid(new_row, new_col, rows, cols):
            result.append(matrix[new_row][new_col])
    return result


def diagonal_order(matrix):
    order = []
    rows, cols = len(matrix), len(matrix[0])
    for d in range(rows + cols - 1):
        r = max(0, d - cols + 1)
        c = max(0, cols - 1 - d)
        while r < rows and c < cols:
            order.append(matrix[r][c])
            r += 1
            c += 1
    return order


def spiral_order(matrix):
    order = []
    top, bottom = 0, len(matrix) - 1
    left, right = 0, len(matrix[0]) - 1
    while top <= bottom and left <= right:
        for c in range(left, right + 1):
            order.append(matrix[top][c])
        top += 1
        for r in range(top, bottom + 1):
            order.append(matrix[r][right])
        right -= 1
        if top <= bottom:
            for c in range(right, left - 1, -1):
                order.append(matrix[bottom][c])
            bottom -= 1
        if left <= right:
            for r in range(bottom, top - 1, -1):
                order.append(matrix[r][left])
            left += 1
    return order


def dfs(grid, r, c):
    if not is_valid(r, c, len(grid), len(grid[0])) or grid[r][c] != 1:
        return
    grid[r][c] = 0
    for dr, dc in DIRECTIONS:
        dfs(grid, r + dr, c + dc)


def count_islands(grid):
    islands = 0
    for r in range(len(grid)):
        for c in range(len(grid[0])):
            if grid[r][c] == 1:
                islands += 1
                dfs(grid, r, c)
    return islands


def show(label, values):
    print(label + ": " + " ".join(str(x) for x in values))


if __name__ == "__main__":
    matrix = [
        [1, 2, 3, 4],
        [5, 6, 7, 8],
        [9, 10, 11, 12]
    ]
    show("row major", row_major(matrix))
    show("column major", col_major(matrix))
    show("neighbours of (1,2)", neighbours(matrix, 1, 2))
    show("neighbours of (0,3)", neighbours(matrix, 0, 3))
    show("diagonal", diagonal_order(matrix))
    show("spiral", spiral_order(matrix))

    grid = [
        [1, 1, 0, 0],
        [1, 0, 0, 1],
        [0, 0, 1, 1]
    ]
    print(f"islands: {count_islands(grid)}")
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static int[][] directions =
    {
        new int[] { -1, 0 },
        new int[] { 1, 0 },
        new int[] { 0, -1 },
        new int[] { 0, 1 }
    };

    static bool IsValid(int r, int c, int rows, int cols)
    {
        return r >= 0 && r < rows && c >= 0 && c < cols;
    }

    static List<int> RowMajor(int[][] matrix)
    {
        List<int> order = new List<int>();
        int rows = matrix.Length, cols = matrix[0].Length;
        for (int r = 0; r < rows; r++)
        {
            for (int c = 0; c < cols; c++)
            {
                order.Add(matrix[r][c]);
            }
        }
        return order;
    }

    static List<int> ColMajor(int[][] matrix)
    {
        List<int> order = new List<int>();
        int rows = matrix.Length, cols = matrix[0].Length;
        for (int c = 0; c < cols; c++)
        {
            for (int r = 0; r < rows; r++)
            {
                order.Add(matrix[r][c]);
            }
        }
        return order;
    }

    static List<int> Neighbours(int[][] matrix, int row, int col)
    {
        List<int> result = new List<int>();
        int rows = matrix.Length, cols = matrix[0].Length;
        foreach (int[] dir in directions)
        {
            int newRow = row + dir[0];
            int newCol = col + dir[1];
            if (IsValid(newRow, newCol, rows, cols))
            {
                result.Add(matrix[newRow][newCol]);
            }
        }
        return result;
    }

    static List<int> DiagonalOrder(int[][] matrix)
    {
        List<int> order = new List<int>();
        int rows = matrix.Length, cols = matrix[0].Length;
        for (int d = 0; d < rows + cols - 1; d++)
        {
            int r = Math.Max(0, d - cols + 1);
            int c = Math.Max(0, cols - 1 - d);
            while (r < rows && c < cols)
            {
                order.Add(matrix[r][c]);
                r++;
                c++;
            }
        }
        return order;
    }

    static List<int> SpiralOrder(int[][] matrix)
    {
        List<int> order = new List<int>();
        int top = 0, bottom = matrix.Length - 1;
        int left = 0, right = matrix[0].Length - 1;
        while (top <= bottom && left <= right)
        {
            for (int c = left; c <= right; c++) order.Add(matrix[top][c]);
            top++;
            for (int r = top; r <= bottom; r++) order.Add(matrix[r][right]);
            right--;
            if (top <= bottom)
            {
                for (int c = right; c >= left; c--) order.Add(matrix[bottom][c]);
                bottom--;
            }
            if (left <= right)
            {
                for (int r = bottom; r >= top; r--) order.Add(matrix[r][left]);
                left++;
            }
        }
        return order;
    }

    static void Dfs(int[][] grid, int r, int c)
    {
        if (!IsValid(r, c, grid.Length, grid[0].Length) || grid[r][c] != 1) return;
        grid[r][c] = 0;
        foreach (int[] dir in directions)
        {
            Dfs(grid, r + dir[0], c + dir[1]);
        }
    }

    static int CountIslands(int[][] grid)
    {
        int islands = 0;
        for (int r = 0; r < grid.Length; r++)
        {
            for (int c = 0; c < grid[0].Length; c++)
            {
                if (grid[r][c] == 1)
                {
                    islands++;
                    Dfs(grid, r, c);
                }
            }
        }
        return islands;
    }

    static void Show(string label, List<int> values)
    {
        Console.WriteLine(label + ": " + string.Join(" ", values));
    }

    static void Main()
    {
        int[][] matrix =
        {
            new int[] { 1, 2, 3, 4 },
            new int[] { 5, 6, 7, 8 },
            new int[] { 9, 10, 11, 12 }
        };
        Show("row major", RowMajor(matrix));
        Show("column major", ColMajor(matrix));
        Show("neighbours of (1,2)", Neighbours(matrix, 1, 2));
        Show("neighbours of (0,3)", Neighbours(matrix, 0, 3));
        Show("diagonal", DiagonalOrder(matrix));
        Show("spiral", SpiralOrder(matrix));

        int[][] grid =
        {
            new int[] { 1, 1, 0, 0 },
            new int[] { 1, 0, 0, 1 },
            new int[] { 0, 0, 1, 1 }
        };
        Console.WriteLine("islands: " + CountIslands(grid));
    }
}
```

**go**

```go
package main

import "fmt"

var directions = [][2]int{{-1, 0}, {1, 0}, {0, -1}, {0, 1}}

func isValid(r, c, rows, cols int) bool {
	return r >= 0 && r < rows && c >= 0 && c < cols
}

func maxInt(a, b int) int {
	if a > b {
		return a
	}
	return b
}

func rowMajor(matrix [][]int) []int {
	order := []int{}
	rows, cols := len(matrix), len(matrix[0])
	for r := 0; r < rows; r++ {
		for c := 0; c < cols; c++ {
			order = append(order, matrix[r][c])
		}
	}
	return order
}

func colMajor(matrix [][]int) []int {
	order := []int{}
	rows, cols := len(matrix), len(matrix[0])
	for c := 0; c < cols; c++ {
		for r := 0; r < rows; r++ {
			order = append(order, matrix[r][c])
		}
	}
	return order
}

func neighbours(matrix [][]int, row, col int) []int {
	result := []int{}
	rows, cols := len(matrix), len(matrix[0])
	for _, dir := range directions {
		newRow := row + dir[0]
		newCol := col + dir[1]
		if isValid(newRow, newCol, rows, cols) {
			result = append(result, matrix[newRow][newCol])
		}
	}
	return result
}

func diagonalOrder(matrix [][]int) []int {
	order := []int{}
	rows, cols := len(matrix), len(matrix[0])
	for d := 0; d < rows+cols-1; d++ {
		r := maxInt(0, d-cols+1)
		c := maxInt(0, cols-1-d)
		for r < rows && c < cols {
			order = append(order, matrix[r][c])
			r++
			c++
		}
	}
	return order
}

func spiralOrder(matrix [][]int) []int {
	order := []int{}
	top, bottom := 0, len(matrix)-1
	left, right := 0, len(matrix[0])-1
	for top <= bottom && left <= right {
		for c := left; c <= right; c++ {
			order = append(order, matrix[top][c])
		}
		top++
		for r := top; r <= bottom; r++ {
			order = append(order, matrix[r][right])
		}
		right--
		if top <= bottom {
			for c := right; c >= left; c-- {
				order = append(order, matrix[bottom][c])
			}
			bottom--
		}
		if left <= right {
			for r := bottom; r >= top; r-- {
				order = append(order, matrix[r][left])
			}
			left++
		}
	}
	return order
}

func dfs(grid [][]int, r, c int) {
	if !isValid(r, c, len(grid), len(grid[0])) || grid[r][c] != 1 {
		return
	}
	grid[r][c] = 0
	for _, dir := range directions {
		dfs(grid, r+dir[0], c+dir[1])
	}
}

func countIslands(grid [][]int) int {
	islands := 0
	for r := 0; r < len(grid); r++ {
		for c := 0; c < len(grid[0]); c++ {
			if grid[r][c] == 1 {
				islands++
				dfs(grid, r, c)
			}
		}
	}
	return islands
}

func show(label string, values []int) {
	fmt.Print(label + ":")
	for _, x := range values {
		fmt.Print(" ", x)
	}
	fmt.Println()
}

func main() {
	matrix := [][]int{
		{1, 2, 3, 4},
		{5, 6, 7, 8},
		{9, 10, 11, 12},
	}
	show("row major", rowMajor(matrix))
	show("column major", colMajor(matrix))
	show("neighbours of (1,2)", neighbours(matrix, 1, 2))
	show("neighbours of (0,3)", neighbours(matrix, 0, 3))
	show("diagonal", diagonalOrder(matrix))
	show("spiral", spiralOrder(matrix))

	grid := [][]int{
		{1, 1, 0, 0},
		{1, 0, 0, 1},
		{0, 0, 1, 1},
	}
	fmt.Println("islands:", countIslands(grid))
}
```

- `directions` holds the four pairs up, down, left and right. Both `neighbours` and `dfs` loop over it, so neither writes a move by hand.
- `isValid` is the boundary check. `neighbours` calls it before it reads a cell, so `(0,3)` prints only 8 and 3.
- `rowMajor` and `colMajor` differ only in which loop is outside.
- In `diagonalOrder` the `while` loop adds 1 to both `r` and `c`. It stops as soon as either one leaves the grid.
- In `spiralOrder` the two `if` checks stop the last row or column from being walked twice.
- `dfs` returns at once for a cell that is outside or not land. Otherwise it sets the cell to 0 and calls itself on all four neighbours.
- The output lines match the hand work. Row major is 1 to 12 and the spiral is 1, 2, 3, 4, 8, 12, 11, 10, 9, 5, 6, 7. The diagonal is 4, 3, 8, 2, 7, 12, 1, 6, 11, 5, 10, 9 and the island count is 2.

## 11. Time and Space Complexity

Let m be the number of rows and n the number of columns. The matrix itself takes O(m × n) space. The table shows the extra cost of each operation.

| Operation | Time | Space | Why |
|---|---|---|---|
| Access matrix[r][c] | O(1) | O(1) | One index into the row, one into the cell |
| Row or column major traversal | O(m × n) | O(1) | Every cell is visited once |
| Neighbours of one cell | O(1) | O(1) | At most 4 or 8 fixed checks |
| Diagonal or spiral order | O(m × n) | O(1) | Every cell is added once |
| Count islands with DFS | O(m × n) | O(m × n) | Each cell cleared once, deep recursion in the worst case |

The space column ignores the output list, since any order that returns all cells must hold m × n values.

In island counting each cell is cleared once. It can also be looked at from up to 4 neighbours, so the total is at most about 5 × m × n checks. That is still O(m × n).

DFS space comes from the recursion stack. If the whole grid is one big island, the calls can go m × n levels deep. BFS has the same worst case for its queue.

## 12. Common Mistakes

These are the bugs beginners hit most often with matrices.

- **Swapping row and column.** Writing `matrix[c][r]` or checking `r < cols`. Fix: always row first and keep `r` with `rows` and `c` with `cols`.
- **Reading a neighbour without a boundary check.** This crashes at the edges or reads garbage in C++. Fix: call `isValid` before every neighbour read.
- **Assuming the matrix is square.** Using `n` for both loops skips cells or crashes on a 3 × 4 matrix. Fix: take `rows` from the outer array and `cols` from `matrix[0]`.
- **Building a Python grid with `[[0] * cols] * rows`.** Every row is the same list, so setting `grid[0][1] = 5` changes every row. Fix: use `[[0] * cols for _ in range(rows)]`.
- **Forgetting to mark visited cells.** DFS or BFS then walks in circles or counts the same island twice. Fix: mark a cell the moment you first reach it.
- **Dropping the spiral checks.** On a 1 × 3 matrix the walk gives 1, 2, 3, 2, 1. Fix: check `top ≤ bottom` before the bottom row and `left ≤ right` before the left column.

## 13. When To Use It

Look for these signals in the problem statement.

- The input is a **grid** or a 2D array. It may be called a board, a map or an image.
- It talks about **cells** and moving **up, down, left or right**. Some problems allow all 8 directions.
- It asks about **islands**, **regions** or areas joined together.
- It asks for the fewest steps from one cell to another.
- It asks for a special order such as **spiral** or **diagonal**, or to **rotate** the matrix.

### Classic Problems

- Spiral Matrix, LeetCode 54 (spiral order, the dry run above)
- Number of Islands, LeetCode 200 (DFS with in place marking)
- Rotate Image, LeetCode 48 (square matrix, transpose then reverse each row)
- Set Matrix Zeroes, LeetCode 73 (row and column scans)
- Rotting Oranges, LeetCode 994 (BFS level by level on a grid)

## 14. Key Takeaways

- A matrix is an array of arrays. `matrix[r][c]` means row first, then column, and reading it is O(1).
- Take `rows` from the outer array and `cols` from `matrix[0]`. Never assume the matrix is square.
- Row major reads row by row and column major reads column by column. Both visit all m × n cells.
- A direction array of `(dr, dc)` pairs gives the 4 or 8 neighbours of a cell in one loop.
- Check `0 ≤ r < rows` and `0 ≤ c < cols` before you read any neighbour.
- Spiral order shrinks four boundaries. Its two extra checks stop the last row or column from repeating.
- A grid is an implicit graph. DFS counts islands and BFS finds the fewest steps.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Spiral Matrix](https://leetcode.com/problems/spiral-matrix/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Arrays/spiral-matrix.md) |
| 2 | [Rotate Image](https://leetcode.com/problems/rotate-image/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Matrix/rotate-image.md) |
| 3 | [Set Matrix Zeroes](https://leetcode.com/problems/set-matrix-zeroes/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Matrix/set-matrix-zeroes.md) |
| 4 | [Valid Sudoku](https://leetcode.com/problems/valid-sudoku/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Matrix/valid-sudoku.md) |
| 5 | [Game of Life](https://leetcode.com/problems/game-of-life/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Matrix/game-of-life.md) |
