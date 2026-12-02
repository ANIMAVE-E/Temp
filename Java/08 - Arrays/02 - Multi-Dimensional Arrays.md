# Multi-Dimensional Arrays

*Java › Arrays*

Source: https://algorithmxlr8.io/languages/java/module-8-arrays/multi-dimensional-arrays

A one-dimensional array is a single row of values. A lot of real data does not fit that shape naturally: a spreadsheet, a chessboard, a seating chart, or a small image are all fundamentally **grids**, with both rows and columns.  
Java models this with **multi-dimensional arrays**, most commonly two-dimensional arrays. Under the hood they are built from exactly the same array machinery you already know, just nested one level deeper.

Understanding that nesting, an array whose elements are themselves arrays, is the single most important idea in this topic. Once it clicks, double indexing, uneven row lengths, and even three-dimensional arrays all stop being mysterious.

---

## 1. What Is a Multi-Dimensional Array

A **two-dimensional array** represents data arranged in **rows** and **columns**. In Java, this is not a special new kind of container, it is simply an array whose elements are themselves arrays.  
The outer array holds one reference per row, and each of those references points to its own separate one-dimensional array holding the actual values for that row. This is why Java arrays with more than one dimension are often described as an **array of arrays**.

![An outer array named grid holding three references, each pointing to its own row array of four ints](images/multi-dimensional-arrays/1784222108483-588564082.png)

*The outer array does not hold numbers directly, it holds references to three independent row arrays.*

| Term | Meaning |
|---|---|
| Row | A single one-dimensional array nested inside the outer array. |
| Column | The index position of a value within a specific row. |
| Element | A single value, identified by both a row index and a column index. |

- **Grids and tables**: spreadsheets, seating charts, and calendars all map naturally onto rows and columns.
- **Matrices**: mathematical operations like matrix addition and multiplication are usually implemented directly on 2D arrays.
- **Game boards**: tic tac toe, chess, and Sudoku boards are classic small 2D array examples.
- **Image data**: a grayscale image can be modeled as a 2D array of pixel intensity values.

---

## 2. Declaring and Instantiating a 2D Array

Declaring a 2D array adds a second pair of square brackets after the type. Instantiating it with new requires you to specify both dimensions, the number of rows first, then the number of columns.

```java
int[][] grid;                 // declaration only, no array yet
grid = new int[3][4];         // 3 rows, 4 columns, all filled with 0

System.out.println(grid[0][0]); // 0, the default value for int
```

| Declaration Style | Example | Recommended |
|---|---|---|
| Java style, both brackets after the type | int[][] grid; | Yes |
| Mixed style, brackets split across type and name | int[] grid[]; | No, legal but confusing |
| C style, both brackets after the name | int grid[][]; | No, legal but avoid it |

> **You can allocate just the rows**
>
> new int[3][] creates the outer array with 3 empty row slots and leaves every row itself as null, without any columns yet. Filling each row in separately like that is exactly how you build a jagged array, the subject of the next topic.

---

## 3. The Three Initialization Forms for a 2D Array

Just like a one-dimensional array, a 2D array can be filled with real starting values in three equivalent ways. The nested form simply wraps one set of curly braces inside another, one inner group per row.

![Three parallel forms for initializing a 2D array: new with dimensions, nested initializer lists, or nested literal shorthand](images/multi-dimensional-arrays/1784222112048-797991661.png)

*All three forms produce an identical array of arrays at run time.*

```java
// Form 1: new with explicit row and column counts, default values
int[][] a = new int[2][3];

// Form 2: new with a nested initializer list
int[][] b = new int[][]{
    {1, 2, 3},
    {4, 5, 6}
};

// Form 3: nested array literal shorthand, legal only at declaration
int[][] c = {
    {1, 2, 3},
    {4, 5, 6}
};
```

> **Each inner brace group is one full row**
>
> The number of comma-separated values inside each inner pair of braces becomes the length of that particular row. Right now all three forms above happen to use equal-length rows, but nothing forces that, as the next topic covers in depth.

---

## 4. Accessing Elements with Double Indexing

Reading or writing a single element requires two indices in sequence: the first selects the row, the second selects the position within that row. Java evaluates these left to right, first resolving the row array, then indexing into it.

![Accessing grid at row 1, column 2 first resolves the row 1 array, then indexes into it at column 2](images/multi-dimensional-arrays/1784222113695-79560366.png)

*Double indexing is two lookups chained together, not one combined operation.*

```java
int[][] grid = {
    {10, 20, 30},
    {40, 50, 60}
};

int value = grid[1][2]; // row 1, column 2: 60
grid[0][0] = 99;          // overwrite the first element
```

> **Row first, then column, always**
>
> Swapping the two indices, writing grid[column][row] by mistake, is a very common bug when translating a matrix or image algorithm from math notation into code. Double check which index is meant to be the row before writing the loop.

---

## 5. A Real Example: Representing a Grid

A tic tac toe board is a small, concrete example of a 2D array in action: a 3 by 3 grid where each cell holds a character marking it empty, X, or O.

![A 3 by 3 tic tac toe board represented as a 2D char array with rows of X and O values](images/multi-dimensional-arrays/1784222115224-417164647.png)

*Each row of the board is its own char array, three rows together form the full 2D grid.*

```java
char[][] board = {
    {'X', 'O', 'X'},
    {'O', 'X', 'O'},
    {'X', 'O', 'X'}
};

for (int row = 0; row < board.length; row++) {
    for (int col = 0; col < board[row].length; col++) {
        System.out.print(board[row][col] + " ");
    }
    System.out.println();
}
```

This prints the board three rows at a time, which is exactly the traversal pattern, nested loops walking rows then columns, that the next topic covers in more depth for every kind of array.

---

## 6. Getting Dimensions: Rows and Columns

Because a 2D array is really an outer array of row arrays, there is no single length field that reports both dimensions at once. Instead, grid.length gives the number of rows, and grid at a specific row index, then length, gives the number of columns in that particular row.

![grid.length reports the row count, grid at row 0 then length reports that row's column count](images/multi-dimensional-arrays/1784222116805-786718216.png)

*Two separate length lookups: one on the outer array, one on a chosen inner row array.*

```java
int[][] grid = new int[3][5];
System.out.println(grid.length);    // 3, number of rows
System.out.println(grid[0].length); // 5, number of columns in row 0
```

| Expression | Meaning |
|---|---|
| grid.length | The number of rows, the length of the outer array. |
| grid[0].length | The number of columns in row 0 specifically. |

---

## 7. Three or More Dimensions

Java does not stop at two dimensions. A third pair of brackets produces a 3D array, an array of 2D arrays, useful for representing something like a small cube of values or a stack of grids.

```java
int[][][] cube = new int[2][3][4];
System.out.println(cube.length);        // 2
System.out.println(cube[0].length);     // 3
System.out.println(cube[0][0].length);  // 4
```

> **Higher dimensions are rare in everyday code**
>
> Two dimensions cover the overwhelming majority of real problems, grids, tables, and boards. Three or more dimensions mostly show up in scientific computing, simulations, and specialized image or signal processing, so reach for them only when the data genuinely has that many independent axes.

---

## 8. Key Takeaways

- In Java, a 2D array is really an array of array references, an array of arrays, not one solid rectangular memory block.
- Declare with int[][] name and instantiate with new int[rows][columns], every element starts at the same default value a plain 1D array of that type would use.
- Access or modify an element with double indexing, grid[row][column], the first index resolves the row array, the second indexes into it.
- grid.length gives the number of rows, grid[0].length gives the number of columns in that specific row, there is no single field for both.
- Java supports three or more dimensions, such as int[][][] for a small cube of values, though two dimensions handle the vast majority of real use cases.
- Because each row is its own independent array object, rows are not required to share the same length, the idea explored fully in the next topic, jagged arrays.
