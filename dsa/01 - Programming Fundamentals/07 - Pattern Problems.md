# Pattern Problems

*Programming Fundamentals › Pattern Problems*

> Pattern problems ask you to print shapes made of stars or numbers. They feel like a fun game, and they are the single best way to truly master nested 

Source: https://algorithmxlr8.io/dsa-topic/programming-pattern-problems

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/programming-pattern-problems-c30e0394cbd75baeb453.mp4)

[![Video lesson](images/programming-pattern-problems/video-poster.webp)](https://media.algorithmxlr8.io/dsa/programming-pattern-problems-c30e0394cbd75baeb453.mp4)

## Introduction

**Pattern problems** ask you to print a shape made of stars, numbers or letters using loops. The shape can be a triangle, a pyramid or a diamond.

Think of laying tiles on a floor. You finish one row of tiles from left to right and then start the next row below it. A program prints text the same way. It prints one row at a time, from left to right.

Patterns are the best way to practise **nested loops**. A nested loop is a loop inside another loop. The same two loop shape walks every grid, matrix and table you will meet in DSA. Pattern questions are also common in coding tests and first round interviews.

By the end you will be able to look at any shape and print it with two simple loops.

![A right triangle with n = 4 drawn on a 4 by 4 grid. Rows 1 to 4 have 1, 2, 3 and 4 stars and the other cells are empty](images/programming-pattern-problems/01-overview-2daf5ad8.png)

*A right triangle with n = 4. Row i has i stars and the dashed cells stay empty.*

## 1. The Problem It Solves

Here is the first pattern we will use. Given `n = 4`, print a **right triangle** of stars. Row 1 has 1 star and row 2 has 2 stars. Each row adds one more star until row 4 has 4 stars.

| Row | Stars printed | Columns with a star |
|---|---|---|
| 1 | 1 | 1 |
| 2 | 2 | 1 to 2 |
| 3 | 3 | 1 to 3 |
| 4 | 4 | 1 to 4 |

### The Naive Way

The first idea is to write one print statement for each row. The first line prints one star and the second prints two. The third prints three and the fourth prints four.

![Four hand written print lines, one for each row. A red box says that n = 100 needs 100 lines and that an n read from input cannot be handled](images/programming-pattern-problems/02-naive-a9a1ee9e.png)

*One print line for each row works only for n = 4.*

### Why the Naive Way Breaks

It works for n = 4 and nothing else. For n = 100 you would have to write 100 lines by hand. And if n is read from input when the program runs, you cannot even know how many lines to write.

The rows clearly follow a rule. Row i has i stars. We need code that follows this rule, so that one short program can print the shape for any n.

## 2. The Core Idea

Every pattern answers two questions. How many **rows** are there? And what is printed on **each row**?

- A **row** is one horizontal line of output. A **column** is one position inside a row, counted from the left.
- The **outer loop** runs once for each row. Its counter is usually `i` and it stands for the row number.
- The **inner loop** runs inside the outer loop and prints the characters of that one row. Its counter is usually `j` and it stands for the column.

For the right triangle the outer loop runs `i` from 1 to 4 and the inner loop prints `i` stars. After the inner loop, one new line moves the output down to the next row.

![The outer loop i = 1 to n leads to the inner loop j = 1 to i, which prints one star each time. Then a new line is printed and control goes back to the outer loop for the next i](images/programming-pattern-problems/03-core-idea-7b37fe5b.png)

*The outer loop picks the row and the inner loop fills it. A new line ends the row.*

> 💡 **The outer loop chooses the row and the inner loop fills that row.** End every row with exactly one new line.

### Why It Works

The console prints like a typewriter. It writes from left to right and then moves down to the next line. It can never go back up. So the program must finish row 1 completely before it starts row 2.

A nested loop does exactly that. The inner loop finishes one whole row, and only then does the outer loop move to the next row.

### Two Printing Tricks

Patterns need two kinds of print. The first prints a character and stays on the same line, so the characters sit side by side. The second prints nothing and only moves the output down to the next line.

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    cout << "*";
    cout << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.print("*");
        System.out.println();
    }
}
```

**python**

```python
if __name__ == "__main__":
    print("*", end="")
    print()
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("*");
        Console.WriteLine();
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	fmt.Print("*")
	fmt.Println()
}
```

### The Right Triangle in Code

Here is the right triangle with both loops written out. The inner loop bound is `i`, so row 1 gets 1 star and row 4 gets 4 stars.

**cpp**

```cpp
#include <iostream>
using namespace std;

void rightTriangle(int n) {
    for (int i = 1; i <= n; i++) {
        for (int j = 1; j <= i; j++) {
            cout << "*";
        }
        cout << "\n";
    }
}

int main() {
    rightTriangle(4);
    return 0;
}
```

**java**

```java
public class Main {
    static void rightTriangle(int n) {
        for (int i = 1; i <= n; i++) {
            for (int j = 1; j <= i; j++) {
                System.out.print("*");
            }
            System.out.println();
        }
    }

    public static void main(String[] args) {
        rightTriangle(4);
    }
}
```

**python**

```python
def right_triangle(n):
    for i in range(1, n + 1):
        for j in range(1, i + 1):
            print("*", end="")
        print()


if __name__ == "__main__":
    right_triangle(4)
```

**csharp**

```csharp
using System;

class Program
{
    static void RightTriangle(int n)
    {
        for (int i = 1; i <= n; i++)
        {
            for (int j = 1; j <= i; j++)
            {
                Console.Write("*");
            }
            Console.WriteLine();
        }
    }

    static void Main()
    {
        RightTriangle(4);
    }
}
```

**go**

```go
package main

import "fmt"

func rightTriangle(n int) {
	for i := 1; i <= n; i++ {
		for j := 1; j <= i; j++ {
			fmt.Print("*")
		}
		fmt.Println()
	}
}

func main() {
	rightTriangle(4)
}
```

For `n = 4` it prints 1 + 2 + 3 + 4 = 10 stars on 4 rows. That is the exact shape from section 1. Changing `n` changes the shape without any new code.

## 3. How It Works

Every pattern program has the same skeleton. The simplest one is a **solid rectangle** with `rows = 3` rows and `cols = 4` stars on each row.

**cpp**

```cpp
#include <iostream>
using namespace std;

void solidRectangle(int rows, int cols) {
    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++) {
            cout << "*";
        }
        cout << "\n";
    }
}

int main() {
    solidRectangle(3, 4);
    return 0;
}
```

**java**

```java
public class Main {
    static void solidRectangle(int rows, int cols) {
        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {
                System.out.print("*");
            }
            System.out.println();
        }
    }

    public static void main(String[] args) {
        solidRectangle(3, 4);
    }
}
```

**python**

```python
def solid_rectangle(rows, cols):
    for i in range(rows):
        for j in range(cols):
            print("*", end="")
        print()


if __name__ == "__main__":
    solid_rectangle(3, 4)
```

**csharp**

```csharp
using System;

class Program
{
    static void SolidRectangle(int rows, int cols)
    {
        for (int i = 0; i < rows; i++)
        {
            for (int j = 0; j < cols; j++)
            {
                Console.Write("*");
            }
            Console.WriteLine();
        }
    }

    static void Main()
    {
        SolidRectangle(3, 4);
    }
}
```

**go**

```go
package main

import "fmt"

func solidRectangle(rows, cols int) {
	for i := 0; i < rows; i++ {
		for j := 0; j < cols; j++ {
			fmt.Print("*")
		}
		fmt.Println()
	}
}

func main() {
	solidRectangle(3, 4)
}
```

Here the inner loop bound is the fixed number `cols`, because every row is the same. Both counters start at 0. So `i` goes 0, 1, 2 and `j` goes 0, 1, 2, 3.

![A 3 by 4 grid of stars. Each cell is labelled with its row i from 0 to 2 and its column j from 0 to 3. There are 12 stars in total](images/programming-pattern-problems/04-rectangle-c6659e06.png)

*Every pair (i, j) prints one star. 3 rows × 4 columns = 12 stars.*

### The Recipe for Any Pattern

- Count the rows. That gives the outer loop, for example `i` from 1 to n.
- For row i, count the **leading spaces**. These are the blanks printed before the first symbol.
- For row i, count the symbols. A symbol can be a star, a number or a letter.
- Print the spaces first, then the symbols and then one new line.

### Turning Counts Into a Formula

Draw the shape on paper and number the rows. Write down the counts for each row. Then see how each count changes from one row to the next.

- If it goes up by 1 each row, it is i plus a fixed number. Often it is just i.
- If it goes down by 1 each row, it is n − i plus a fixed number.
- If it goes up by 2 each row, it is 2i plus a fixed number. Find that number from row 1. For example, 1 = 2 × 1 − 1 gives 2i − 1.
- If it stays the same in every row, it is a constant such as `cols`.

Always test the formula on the first and the last row before you write code.

> **Note:** Most languages can repeat a character for you, so you do not have to write the inner loop yourself. You can use `string(i, '*')` in C++, `"*".repeat(i)` in Java, `"*" * i` in Python, `new string('*', i)` in C# and `strings.Repeat("*", i)` in Go. Each one is still an inner loop that runs i times. It is just hidden inside the library.

## 4. Step by Step Example

Let us print a **pyramid** with `n = 4`. It has 4 centred rows with 1, 3, 5 and 7 stars. Each row needs some leading spaces to push its stars to the middle.

### Count on Paper First

| Row i | Leading spaces | Stars | Characters printed |
|---|---|---|---|
| 1 | 3 | 1 | 4 |
| 2 | 2 | 3 | 5 |
| 3 | 1 | 5 | 6 |
| 4 | 0 | 7 | 7 |

The spaces go 3, 2, 1, 0. They drop by 1 each row and reach 0 on the last row, so **spaces = n − i**. The stars go 1, 3, 5, 7. They grow by 2 each row and start at 1 on row 1, so **stars = 2i − 1**.

Why is the shape centred? Each row adds 2 stars and loses one leading space, which moves the row one step to the left. So the extra stars spread evenly with one on each side of the middle column. The middle column is column 4.

### Print Row 1

Here spaces = 4 − 1 = 3 and stars = 2 × 1 − 1 = 1. The row prints 3 spaces and then 1 star in column 4.

![Row 1 with i = 1, 3 spaces and 1 star. Columns 1 to 3 are spaces and column 4 is a star](images/programming-pattern-problems/05-pyramid-row-1-5a2b1817.png)

*Row 1 has 3 spaces that push the single star to column 4.*

### Print Row 2

Here spaces = 4 − 2 = 2 and stars = 2 × 2 − 1 = 3. The stars fill columns 3 to 5 and stay centred on column 4.

![Row 2 with i = 2, 2 spaces and 3 stars. Columns 1 and 2 are spaces and columns 3 to 5 are stars](images/programming-pattern-problems/06-pyramid-row-2-43da0736.png)

*Row 2 has one space fewer and two stars more.*

### Print Row 3

Here spaces = 4 − 3 = 1 and stars = 2 × 3 − 1 = 5. The stars fill columns 2 to 6.

![Row 3 with i = 3, 1 space and 5 stars. Column 1 is a space and columns 2 to 6 are stars](images/programming-pattern-problems/07-pyramid-row-3-3ab0f4ed.png)

*Row 3 has a single space and 5 stars.*

### Print Row 4

Here spaces = 4 − 4 = 0 and stars = 2 × 4 − 1 = 7. The last row has no spaces. Its 7 stars fill columns 1 to 7.

![Row 4 with i = 4, 0 spaces and 7 stars. Columns 1 to 7 are all stars](images/programming-pattern-problems/08-pyramid-row-4-b319c247.png)

*Row 4 has no spaces. It is the widest row with 7 stars.*

| Step | i | spaces = n − i | stars = 2i − 1 | Star columns |
|---|---|---|---|---|
| 1 | 1 | 3 | 1 | 4 to 4 |
| 2 | 2 | 2 | 3 | 3 to 5 |
| 3 | 3 | 1 | 5 | 2 to 6 |
| 4 | 4 | 0 | 7 | 1 to 7 |

The finished pyramid has 4 rows and 1 + 3 + 5 + 7 = **16 stars**. That is n² = 4 × 4. It also printed 3 + 2 + 1 + 0 = 6 leading spaces.

> **Note:** This doc counts rows from 1 whenever a formula uses i, as in 2i − 1. If you start i at 0 instead, the formulas shift. The stars become 2i + 1 and the spaces become n − 1 − i.

## 5. Star Triangles

The right triangle from section 2 is the parent of several shapes. Each child shape changes just one thing. It may reverse the outer loop, add leading spaces or make the stars grow faster.

![The right triangle with i stars per row leads to three shapes. Counting i down gives the inverted triangle. Printing n − i spaces first gives the right aligned triangle. Using n − i spaces and 2i − 1 stars gives the pyramid](images/programming-pattern-problems/09-triangle-family-64da0ddd.png)

*Three shapes grow from one parent.*

| Shape | Outer loop | Spaces in row i | Stars in row i | Stars per row for n = 4 |
|---|---|---|---|---|
| Right triangle | i = 1 to n | 0 | i | 1, 2, 3, 4 |
| Inverted triangle | i = n down to 1 | 0 | i | 4, 3, 2, 1 |
| Right aligned triangle | i = 1 to n | n − i | i | 1, 2, 3, 4 |
| Pyramid | i = 1 to n | n − i | 2i − 1 | 1, 3, 5, 7 |
| Inverted pyramid | i = n down to 1 | n − i | 2i − 1 | 7, 5, 3, 1 |

### Inverted Triangle

Start wide and shrink. The only change from the right triangle is that `i` counts down from n to 1, so the first row has 4 stars and the last row has 1.

### Right Aligned Triangle

Print `n − i` spaces before the `i` stars. Spaces plus stars always add up to n = 4. So every row ends in column 4 and the right edge stays straight.

### Inverted Pyramid

Keep the pyramid formulas but let `i` count down from n to 1. The widest row with 0 spaces and 7 stars now comes first.

> 💡 To flip a shape upside down, keep the formulas and reverse the outer loop.

## 6. Diamond and Butterfly

Big shapes are usually two small shapes printed one after the other. You already know both halves of the next two shapes.

### The Diamond

A **diamond** is a pyramid with an inverted pyramid under it. The top half is the pyramid with `i` from 1 to 4. The bottom half reuses the same formulas with `i` from 3 down to 1.

The bottom half starts at n − 1, not n, so the widest row of 7 stars is printed only once.

![The upper pyramid with i from 1 to 4 gives 4 rows. The lower pyramid with i from 3 down to 1 gives 3 rows. Together they make a diamond of 7 rows](images/programming-pattern-problems/10-diamond-ba003f6f.png)

*The diamond for n = 4 has 4 rows going up and 3 rows going down. That is 7 rows in total.*

| Row | i | Spaces | Stars |
|---|---|---|---|
| 1 | 1 | 3 | 1 |
| 2 | 2 | 2 | 3 |
| 3 | 3 | 1 | 5 |
| 4 | 4 | 0 | 7 |
| 5 | 3 | 1 | 5 |
| 6 | 2 | 2 | 3 |
| 7 | 1 | 3 | 1 |

### The Butterfly

Each **butterfly** row has `i` stars, then a gap of `2 × (n − i)` spaces and then `i` more stars. The top half runs i from 1 to n, and the bottom half runs i from n down to 1.

| i | Left stars | Gap | Right stars | Row width |
|---|---|---|---|---|
| 1 | 1 | 6 | 1 | 8 |
| 2 | 2 | 4 | 2 | 8 |
| 3 | 3 | 2 | 3 | 8 |
| 4 | 4 | 0 | 4 | 8 |

Every row is i + 2(n − i) + i = 2n = 8 characters wide, so both wings line up. The gap is widest at the top and bottom and closes to 0 in the middle.

Both halves include i = 4. So the full row of 8 stars appears twice and the butterfly has 2n = 8 rows. If you want that row only once, start the bottom loop at n − 1 as in the diamond.

> 💡 Break a scary shape into halves you already know, then print the halves one after the other.

## 7. Number and Character Patterns

The loops do not care what they print. Swap the star for a number or a letter and the same skeleton prints a new family of patterns. In these patterns every value is followed by one space so the values stay apart.

### Floyd's Triangle

**Floyd's triangle** prints 1, 2, 3 and so on. Row i is filled with i numbers. One counter `num` starts at 1 before both loops and goes up by 1 after every print.

![Row 1 prints 1, row 2 prints 2 3, row 3 prints 4 5 6 and row 4 prints 7 8 9 10. num is 2, 4 and 7 at the start of rows 2, 3 and 4. It is 11 at the end](images/programming-pattern-problems/11-floyd-225be10b.png)

*num is never reset, so each row continues where the last one stopped.*

Because `num` is created outside the outer loop, it is never reset. For n = 4 it prints 1 + 2 + 3 + 4 = 10 numbers and ends with `num = 11`.

### Row Number Patterns

| Pattern | Outer loop | Row i prints | Output for n = 4 |
|---|---|---|---|
| Repeated number | i = 1 to n | i written i times | 1   2 2   3 3 3   4 4 4 4 |
| Downward number | i = n down to 1 | i written i times | 4 4 4 4   3 3 3   2 2   1 |
| Centred number pyramid | i = 1 to n | n − i spaces and then i written i times | 1   2 2   3 3 3   4 4 4 4, centred |

Why does the number pyramid look centred with only n − i spaces? Each value takes 2 characters: a digit and a space. Each new row adds one value and removes one leading space. So the row grows by one character on each side.

### Character Triangle

A computer stores every letter as a number called its **character code**. The codes of A to Z are in order. So `'A' + j` is the letter j steps after A. For example, j = 0 gives A and j = 1 gives B.

Row i prints the first i letters. For n = 4 the rows are A, A B, A B C and A B C D. C++, Java and C# turn the code back into a letter with a `(char)` cast. Python uses `chr(ord("A") + j)` and Go uses `string(rune('A' + j))`.

### Zero One Triangle

Print `(i + j) % 2`. This is the remainder after dividing i + j by 2. It is 0 when i + j is even and 1 when it is odd, so the values flip as j grows.

Here `i` runs from 1 to n and `j` from 0 to i − 1. Each row starts with i % 2, so the rows start with 1, 0, 1, 0, 1.

| i | j values | Row printed |
|---|---|---|
| 1 | 0 | 1 |
| 2 | 0 to 1 | 0 1 |
| 3 | 0 to 2 | 1 0 1 |
| 4 | 0 to 3 | 0 1 0 1 |
| 5 | 0 to 4 | 1 0 1 0 1 |

> 💡 The skeleton never changes. Only the value printed inside the inner loop changes. It can be a star, a counter or the row number. It can also be a letter or a formula of i and j.

## 8. Hollow Patterns

A **hollow** shape prints symbols only on its border and spaces inside. Now the inner loop needs an `if`. For every cell it decides whether to print a star or a space.

### Hollow Rectangle

Take `rows = 4` and `cols = 5` and count rows and columns from 0. A cell is on the border when it sits in the first or last row, or in the first or last column. In numbers that means i = 0, i = rows − 1 = 3, j = 0 or j = cols − 1 = 4.

![A 4 by 5 grid. The whole first and last rows and the first and last columns are stars. The 6 inner cells are dashed spaces](images/programming-pattern-problems/12-hollow-rectangle-0fc9c7e7.png)

*Border cells print a star and the 6 inner cells print a space.*

Every other cell is inside, so it prints a space. Here the inside is rows 1 and 2 across columns 1 to 3. That makes 2 × 3 = 6 spaces.

### Hollow Triangle

For a right triangle with `n = 5`, row i has columns j = 1 to i. A cell is a star in three cases. It is in the first column (j = 1), it is the last cell of its row (j = i) or it is on the last row (i = n).

| Row i | Columns j | Star columns | Space columns |
|---|---|---|---|
| 1 | 1 | 1 | none |
| 2 | 1 to 2 | 1, 2 | none |
| 3 | 1 to 3 | 1, 3 | 2 |
| 4 | 1 to 4 | 1, 4 | 2, 3 |
| 5 | 1 to 5 | 1 to 5, last row | none |

> **Note:** Inside a hollow shape, print a real space for every empty cell before the last star of the row. If you skip them, the right edge moves left and the border breaks.

## 9. Code Implementation

The program below has one function for each pattern in this doc. Each function takes the size and prints the shape. The size is `n`, or `rows` and `cols` for the rectangles. `main` prints every pattern with the values used above.

C# uses PascalCase names and Python uses snake_case names. The star shapes use the repeat helpers from section 3. The number, letter and hollow shapes write the inner loop out in full.

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

void solidRectangle(int rows, int cols) {
    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++) {
            cout << "*";
        }
        cout << "\n";
    }
}

void rightTriangle(int n) {
    for (int i = 1; i <= n; i++) {
        cout << string(i, '*') << "\n";
    }
}

void invertedTriangle(int n) {
    for (int i = n; i >= 1; i--) {
        cout << string(i, '*') << "\n";
    }
}

void rightAlignedTriangle(int n) {
    for (int i = 1; i <= n; i++) {
        cout << string(n - i, ' ') << string(i, '*') << "\n";
    }
}

void pyramid(int n) {
    for (int i = 1; i <= n; i++) {
        string spaces(n - i, ' ');
        string stars(2 * i - 1, '*');
        cout << spaces + stars << "\n";
    }
}

void invertedPyramid(int n) {
    for (int i = n; i >= 1; i--) {
        string spaces(n - i, ' ');
        string stars(2 * i - 1, '*');
        cout << spaces + stars << "\n";
    }
}

void diamond(int n) {
    for (int i = 1; i <= n; i++) {
        cout << string(n - i, ' ') << string(2 * i - 1, '*') << "\n";
    }
    for (int i = n - 1; i >= 1; i--) {
        cout << string(n - i, ' ') << string(2 * i - 1, '*') << "\n";
    }
}

void butterfly(int n) {
    for (int i = 1; i <= n; i++) {
        cout << string(i, '*') << string(2 * (n - i), ' ') << string(i, '*') << "\n";
    }
    for (int i = n; i >= 1; i--) {
        cout << string(i, '*') << string(2 * (n - i), ' ') << string(i, '*') << "\n";
    }
}

void floydTriangle(int n) {
    int num = 1;
    for (int i = 1; i <= n; i++) {
        for (int j = 0; j < i; j++) {
            cout << num << " ";
            num++;
        }
        cout << "\n";
    }
}

void repeatedNumberTriangle(int n) {
    for (int i = 1; i <= n; i++) {
        for (int j = 0; j < i; j++) {
            cout << i << " ";
        }
        cout << "\n";
    }
}

void downwardNumberTriangle(int n) {
    for (int i = n; i >= 1; i--) {
        for (int j = 0; j < i; j++) {
            cout << i << " ";
        }
        cout << "\n";
    }
}

void numberPyramid(int n) {
    for (int i = 1; i <= n; i++) {
        string num;
        for (int k = 0; k < i; k++) {
            num += to_string(i) + " ";
        }
        cout << string(n - i, ' ') << num << "\n";
    }
}

void characterTriangle(int n) {
    for (int i = 1; i <= n; i++) {
        for (int j = 0; j < i; j++) {
            cout << (char)('A' + j) << " ";
        }
        cout << "\n";
    }
}

void zeroOneTriangle(int n) {
    for (int i = 1; i <= n; i++) {
        for (int j = 0; j < i; j++) {
            cout << (i + j) % 2 << " ";
        }
        cout << "\n";
    }
}

void hollowRectangle(int rows, int cols) {
    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++) {
            if (i == 0 || i == rows - 1 || j == 0 || j == cols - 1) {
                cout << "*";
            } else {
                cout << " ";
            }
        }
        cout << "\n";
    }
}

void hollowTriangle(int n) {
    for (int i = 1; i <= n; i++) {
        for (int j = 1; j <= i; j++) {
            if (j == 1 || j == i || i == n) {
                cout << "*";
            } else {
                cout << " ";
            }
        }
        cout << "\n";
    }
}

int main() {
    solidRectangle(3, 4);
    rightTriangle(4);
    invertedTriangle(4);
    rightAlignedTriangle(4);
    pyramid(4);
    invertedPyramid(4);
    diamond(4);
    butterfly(4);
    floydTriangle(4);
    repeatedNumberTriangle(4);
    downwardNumberTriangle(4);
    numberPyramid(4);
    characterTriangle(4);
    zeroOneTriangle(5);
    hollowRectangle(4, 5);
    hollowTriangle(5);
    return 0;
}
```

**java**

```java
public class Main {
    static void solidRectangle(int rows, int cols) {
        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {
                System.out.print("*");
            }
            System.out.println();
        }
    }

    static void rightTriangle(int n) {
        for (int i = 1; i <= n; i++) {
            System.out.println("*".repeat(i));
        }
    }

    static void invertedTriangle(int n) {
        for (int i = n; i >= 1; i--) {
            System.out.println("*".repeat(i));
        }
    }

    static void rightAlignedTriangle(int n) {
        for (int i = 1; i <= n; i++) {
            System.out.println(" ".repeat(n - i) + "*".repeat(i));
        }
    }

    static void pyramid(int n) {
        for (int i = 1; i <= n; i++) {
            String spaces = " ".repeat(n - i);
            String stars = "*".repeat(2 * i - 1);
            System.out.println(spaces + stars);
        }
    }

    static void invertedPyramid(int n) {
        for (int i = n; i >= 1; i--) {
            String spaces = " ".repeat(n - i);
            String stars = "*".repeat(2 * i - 1);
            System.out.println(spaces + stars);
        }
    }

    static void diamond(int n) {
        for (int i = 1; i <= n; i++) {
            System.out.println(" ".repeat(n - i) + "*".repeat(2 * i - 1));
        }
        for (int i = n - 1; i >= 1; i--) {
            System.out.println(" ".repeat(n - i) + "*".repeat(2 * i - 1));
        }
    }

    static void butterfly(int n) {
        for (int i = 1; i <= n; i++) {
            System.out.println("*".repeat(i) + " ".repeat(2 * (n - i)) + "*".repeat(i));
        }
        for (int i = n; i >= 1; i--) {
            System.out.println("*".repeat(i) + " ".repeat(2 * (n - i)) + "*".repeat(i));
        }
    }

    static void floydTriangle(int n) {
        int num = 1;
        for (int i = 1; i <= n; i++) {
            for (int j = 0; j < i; j++) {
                System.out.print(num + " ");
                num++;
            }
            System.out.println();
        }
    }

    static void repeatedNumberTriangle(int n) {
        for (int i = 1; i <= n; i++) {
            for (int j = 0; j < i; j++) {
                System.out.print(i + " ");
            }
            System.out.println();
        }
    }

    static void downwardNumberTriangle(int n) {
        for (int i = n; i >= 1; i--) {
            for (int j = 0; j < i; j++) {
                System.out.print(i + " ");
            }
            System.out.println();
        }
    }

    static void numberPyramid(int n) {
        for (int i = 1; i <= n; i++) {
            StringBuilder num = new StringBuilder();
            for (int k = 0; k < i; k++) {
                num.append(i).append(" ");
            }
            System.out.println(" ".repeat(n - i) + num);
        }
    }

    static void characterTriangle(int n) {
        for (int i = 1; i <= n; i++) {
            for (int j = 0; j < i; j++) {
                System.out.print((char) ('A' + j) + " ");
            }
            System.out.println();
        }
    }

    static void zeroOneTriangle(int n) {
        for (int i = 1; i <= n; i++) {
            for (int j = 0; j < i; j++) {
                System.out.print((i + j) % 2 + " ");
            }
            System.out.println();
        }
    }

    static void hollowRectangle(int rows, int cols) {
        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {
                if (i == 0 || i == rows - 1 || j == 0 || j == cols - 1) {
                    System.out.print("*");
                } else {
                    System.out.print(" ");
                }
            }
            System.out.println();
        }
    }

    static void hollowTriangle(int n) {
        for (int i = 1; i <= n; i++) {
            for (int j = 1; j <= i; j++) {
                if (j == 1 || j == i || i == n) {
                    System.out.print("*");
                } else {
                    System.out.print(" ");
                }
            }
            System.out.println();
        }
    }

    public static void main(String[] args) {
        solidRectangle(3, 4);
        rightTriangle(4);
        invertedTriangle(4);
        rightAlignedTriangle(4);
        pyramid(4);
        invertedPyramid(4);
        diamond(4);
        butterfly(4);
        floydTriangle(4);
        repeatedNumberTriangle(4);
        downwardNumberTriangle(4);
        numberPyramid(4);
        characterTriangle(4);
        zeroOneTriangle(5);
        hollowRectangle(4, 5);
        hollowTriangle(5);
    }
}
```

**python**

```python
def solid_rectangle(rows, cols):
    for i in range(rows):
        for j in range(cols):
            print("*", end="")
        print()


def right_triangle(n):
    for i in range(1, n + 1):
        print("*" * i)


def inverted_triangle(n):
    for i in range(n, 0, -1):
        print("*" * i)


def right_aligned_triangle(n):
    for i in range(1, n + 1):
        print(" " * (n - i) + "*" * i)


def pyramid(n):
    for i in range(1, n + 1):
        spaces = " " * (n - i)
        stars = "*" * (2 * i - 1)
        print(spaces + stars)


def inverted_pyramid(n):
    for i in range(n, 0, -1):
        spaces = " " * (n - i)
        stars = "*" * (2 * i - 1)
        print(spaces + stars)


def diamond(n):
    for i in range(1, n + 1):
        print(" " * (n - i) + "*" * (2 * i - 1))
    for i in range(n - 1, 0, -1):
        print(" " * (n - i) + "*" * (2 * i - 1))


def butterfly(n):
    for i in range(1, n + 1):
        print("*" * i + " " * (2 * (n - i)) + "*" * i)
    for i in range(n, 0, -1):
        print("*" * i + " " * (2 * (n - i)) + "*" * i)


def floyd_triangle(n):
    num = 1
    for i in range(1, n + 1):
        for j in range(i):
            print(num, end=" ")
            num += 1
        print()


def repeated_number_triangle(n):
    for i in range(1, n + 1):
        for j in range(i):
            print(i, end=" ")
        print()


def downward_number_triangle(n):
    for i in range(n, 0, -1):
        for j in range(i):
            print(i, end=" ")
        print()


def number_pyramid(n):
    for i in range(1, n + 1):
        print(" " * (n - i) + (str(i) + " ") * i)


def character_triangle(n):
    for i in range(1, n + 1):
        for j in range(i):
            print(chr(ord("A") + j), end=" ")
        print()


def zero_one_triangle(n):
    for i in range(1, n + 1):
        for j in range(i):
            print((i + j) % 2, end=" ")
        print()


def hollow_rectangle(rows, cols):
    for i in range(rows):
        for j in range(cols):
            if i == 0 or i == rows - 1 or j == 0 or j == cols - 1:
                print("*", end="")
            else:
                print(" ", end="")
        print()


def hollow_triangle(n):
    for i in range(1, n + 1):
        for j in range(1, i + 1):
            if j == 1 or j == i or i == n:
                print("*", end="")
            else:
                print(" ", end="")
        print()


if __name__ == "__main__":
    solid_rectangle(3, 4)
    right_triangle(4)
    inverted_triangle(4)
    right_aligned_triangle(4)
    pyramid(4)
    inverted_pyramid(4)
    diamond(4)
    butterfly(4)
    floyd_triangle(4)
    repeated_number_triangle(4)
    downward_number_triangle(4)
    number_pyramid(4)
    character_triangle(4)
    zero_one_triangle(5)
    hollow_rectangle(4, 5)
    hollow_triangle(5)
```

**csharp**

```csharp
using System;
using System.Text;

public class Patterns
{
    static void SolidRectangle(int rows, int cols)
    {
        for (int i = 0; i < rows; i++)
        {
            for (int j = 0; j < cols; j++)
            {
                Console.Write("*");
            }
            Console.WriteLine();
        }
    }

    static void RightTriangle(int n)
    {
        for (int i = 1; i <= n; i++)
        {
            Console.WriteLine(new string('*', i));
        }
    }

    static void InvertedTriangle(int n)
    {
        for (int i = n; i >= 1; i--)
        {
            Console.WriteLine(new string('*', i));
        }
    }

    static void RightAlignedTriangle(int n)
    {
        for (int i = 1; i <= n; i++)
        {
            Console.WriteLine(new string(' ', n - i) + new string('*', i));
        }
    }

    static void Pyramid(int n)
    {
        for (int i = 1; i <= n; i++)
        {
            string spaces = new string(' ', n - i);
            string stars = new string('*', 2 * i - 1);
            Console.WriteLine(spaces + stars);
        }
    }

    static void InvertedPyramid(int n)
    {
        for (int i = n; i >= 1; i--)
        {
            string spaces = new string(' ', n - i);
            string stars = new string('*', 2 * i - 1);
            Console.WriteLine(spaces + stars);
        }
    }

    static void Diamond(int n)
    {
        for (int i = 1; i <= n; i++)
        {
            Console.WriteLine(new string(' ', n - i) + new string('*', 2 * i - 1));
        }
        for (int i = n - 1; i >= 1; i--)
        {
            Console.WriteLine(new string(' ', n - i) + new string('*', 2 * i - 1));
        }
    }

    static void Butterfly(int n)
    {
        for (int i = 1; i <= n; i++)
        {
            Console.WriteLine(new string('*', i) + new string(' ', 2 * (n - i)) + new string('*', i));
        }
        for (int i = n; i >= 1; i--)
        {
            Console.WriteLine(new string('*', i) + new string(' ', 2 * (n - i)) + new string('*', i));
        }
    }

    static void FloydTriangle(int n)
    {
        int num = 1;
        for (int i = 1; i <= n; i++)
        {
            for (int j = 0; j < i; j++)
            {
                Console.Write(num + " ");
                num++;
            }
            Console.WriteLine();
        }
    }

    static void RepeatedNumberTriangle(int n)
    {
        for (int i = 1; i <= n; i++)
        {
            for (int j = 0; j < i; j++)
            {
                Console.Write(i + " ");
            }
            Console.WriteLine();
        }
    }

    static void DownwardNumberTriangle(int n)
    {
        for (int i = n; i >= 1; i--)
        {
            for (int j = 0; j < i; j++)
            {
                Console.Write(i + " ");
            }
            Console.WriteLine();
        }
    }

    static void NumberPyramid(int n)
    {
        for (int i = 1; i <= n; i++)
        {
            StringBuilder num = new StringBuilder();
            for (int k = 0; k < i; k++)
            {
                num.Append(i).Append(' ');
            }
            Console.WriteLine(new string(' ', n - i) + num);
        }
    }

    static void CharacterTriangle(int n)
    {
        for (int i = 1; i <= n; i++)
        {
            for (int j = 0; j < i; j++)
            {
                Console.Write((char)('A' + j) + " ");
            }
            Console.WriteLine();
        }
    }

    static void ZeroOneTriangle(int n)
    {
        for (int i = 1; i <= n; i++)
        {
            for (int j = 0; j < i; j++)
            {
                Console.Write((i + j) % 2 + " ");
            }
            Console.WriteLine();
        }
    }

    static void HollowRectangle(int rows, int cols)
    {
        for (int i = 0; i < rows; i++)
        {
            for (int j = 0; j < cols; j++)
            {
                if (i == 0 || i == rows - 1 || j == 0 || j == cols - 1)
                {
                    Console.Write("*");
                }
                else
                {
                    Console.Write(" ");
                }
            }
            Console.WriteLine();
        }
    }

    static void HollowTriangle(int n)
    {
        for (int i = 1; i <= n; i++)
        {
            for (int j = 1; j <= i; j++)
            {
                if (j == 1 || j == i || i == n)
                {
                    Console.Write("*");
                }
                else
                {
                    Console.Write(" ");
                }
            }
            Console.WriteLine();
        }
    }

    public static void Main()
    {
        SolidRectangle(3, 4);
        RightTriangle(4);
        InvertedTriangle(4);
        RightAlignedTriangle(4);
        Pyramid(4);
        InvertedPyramid(4);
        Diamond(4);
        Butterfly(4);
        FloydTriangle(4);
        RepeatedNumberTriangle(4);
        DownwardNumberTriangle(4);
        NumberPyramid(4);
        CharacterTriangle(4);
        ZeroOneTriangle(5);
        HollowRectangle(4, 5);
        HollowTriangle(5);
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

func solidRectangle(rows, cols int) {
	for i := 0; i < rows; i++ {
		for j := 0; j < cols; j++ {
			fmt.Print("*")
		}
		fmt.Println()
	}
}

func rightTriangle(n int) {
	for i := 1; i <= n; i++ {
		fmt.Println(strings.Repeat("*", i))
	}
}

func invertedTriangle(n int) {
	for i := n; i >= 1; i-- {
		fmt.Println(strings.Repeat("*", i))
	}
}

func rightAlignedTriangle(n int) {
	for i := 1; i <= n; i++ {
		fmt.Println(strings.Repeat(" ", n-i) + strings.Repeat("*", i))
	}
}

func pyramid(n int) {
	for i := 1; i <= n; i++ {
		spaces := strings.Repeat(" ", n-i)
		stars := strings.Repeat("*", 2*i-1)
		fmt.Println(spaces + stars)
	}
}

func invertedPyramid(n int) {
	for i := n; i >= 1; i-- {
		spaces := strings.Repeat(" ", n-i)
		stars := strings.Repeat("*", 2*i-1)
		fmt.Println(spaces + stars)
	}
}

func diamond(n int) {
	for i := 1; i <= n; i++ {
		fmt.Println(strings.Repeat(" ", n-i) + strings.Repeat("*", 2*i-1))
	}
	for i := n - 1; i >= 1; i-- {
		fmt.Println(strings.Repeat(" ", n-i) + strings.Repeat("*", 2*i-1))
	}
}

func butterfly(n int) {
	for i := 1; i <= n; i++ {
		fmt.Println(strings.Repeat("*", i) + strings.Repeat(" ", 2*(n-i)) + strings.Repeat("*", i))
	}
	for i := n; i >= 1; i-- {
		fmt.Println(strings.Repeat("*", i) + strings.Repeat(" ", 2*(n-i)) + strings.Repeat("*", i))
	}
}

func floydTriangle(n int) {
	num := 1
	for i := 1; i <= n; i++ {
		for j := 0; j < i; j++ {
			fmt.Print(num, " ")
			num++
		}
		fmt.Println()
	}
}

func repeatedNumberTriangle(n int) {
	for i := 1; i <= n; i++ {
		for j := 0; j < i; j++ {
			fmt.Print(i, " ")
		}
		fmt.Println()
	}
}

func downwardNumberTriangle(n int) {
	for i := n; i >= 1; i-- {
		for j := 0; j < i; j++ {
			fmt.Print(i, " ")
		}
		fmt.Println()
	}
}

func numberPyramid(n int) {
	for i := 1; i <= n; i++ {
		num := strings.Repeat(fmt.Sprint(i)+" ", i)
		fmt.Println(strings.Repeat(" ", n-i) + num)
	}
}

func characterTriangle(n int) {
	for i := 1; i <= n; i++ {
		for j := 0; j < i; j++ {
			fmt.Print(string(rune('A'+j)), " ")
		}
		fmt.Println()
	}
}

func zeroOneTriangle(n int) {
	for i := 1; i <= n; i++ {
		for j := 0; j < i; j++ {
			fmt.Print((i+j)%2, " ")
		}
		fmt.Println()
	}
}

func hollowRectangle(rows, cols int) {
	for i := 0; i < rows; i++ {
		for j := 0; j < cols; j++ {
			if i == 0 || i == rows-1 || j == 0 || j == cols-1 {
				fmt.Print("*")
			} else {
				fmt.Print(" ")
			}
		}
		fmt.Println()
	}
}

func hollowTriangle(n int) {
	for i := 1; i <= n; i++ {
		for j := 1; j <= i; j++ {
			if j == 1 || j == i || i == n {
				fmt.Print("*")
			} else {
				fmt.Print(" ")
			}
		}
		fmt.Println()
	}
}

func main() {
	solidRectangle(3, 4)
	rightTriangle(4)
	invertedTriangle(4)
	rightAlignedTriangle(4)
	pyramid(4)
	invertedPyramid(4)
	diamond(4)
	butterfly(4)
	floydTriangle(4)
	repeatedNumberTriangle(4)
	downwardNumberTriangle(4)
	numberPyramid(4)
	characterTriangle(4)
	zeroOneTriangle(5)
	hollowRectangle(4, 5)
	hollowTriangle(5)
}
```

- `solidRectangle` and `hollowRectangle` count rows and columns from 0. The other functions count rows from 1, so formulas such as `2 * i - 1` work as written.
- Each star shape builds row i from `n - i` spaces and its stars, then prints the row with its new line. The butterfly puts a gap of `2 * (n - i)` spaces between its two groups of stars.
- `diamond` runs its second loop from `n - 1`, so the 7 star row is printed once. `butterfly` runs both loops through i = n, so its full row appears twice.
- `floydTriangle` creates `num` before the outer loop. Creating it inside would restart every row at 1.
- `characterTriangle` adds j to the code of 'A' to get the next letter. `zeroOneTriangle` prints `(i + j) % 2`.
- The hollow functions use an `if` inside the inner loop. It prints a star for a border cell and a space for every other cell.

## 10. Time and Space Complexity

The work of a pattern is the number of characters it prints, because each character costs one print step. Count them row by row and add them up.

| Approach | Time | Space | Why |
|---|---|---|---|
| Solid or hollow rectangle | O(rows × cols) | O(1) | One print for each of the rows × cols cells and nothing stored |
| Triangle printed one character at a time | O(n²) | O(1) | 1 + 2 + ... + n = n(n + 1) / 2 prints |
| Row built with a repeat helper | O(n²) | O(n) | Same characters, but one row string of up to 2n characters is held |
| Diamond and butterfly | O(n²) | O(n) | About 2n rows of at most 2n characters each |

For the right triangle with n = 4 that is 1 + 2 + 3 + 4 = 10 stars. The formula also gives 4 × 5 / 2 = 10. When n doubles, the count grows about four times. That is what O(n²) means.

No program can beat the size of its output. A shape with about n² characters needs about n² print steps. Space is O(1) when you print one character at a time. It is O(n) when you build a whole row as a string first.

## 11. Common Mistakes

These are the bugs beginners hit most often with pattern problems.

- **Missing the new line after a row.** Everything prints on one long line. Fix: print exactly one new line after the inner loop, inside the outer loop.
- **New line inside the inner loop.** Every star lands on its own line and the shape becomes a single column. Fix: the new line belongs to the outer loop.
- **Wrong spaces formula.** The shape leans or breaks. Fix: count the spaces for each row on paper and test the formula on the first and last row. For the pyramid with n = 4, row 1 needs 3 spaces and row 4 needs 0.
- **Off by one in the inner loop.** Starting `j` at 1 but writing `j < i` prints only i − 1 stars. Fix: start at 0 with `j < i` or start at 1 with `j <= i`. Then check that row 1 prints 1 star.
- **Resetting a running counter.** In Floyd's triangle, creating `num` inside the outer loop restarts every row at 1. Fix: create it once, before both loops.
- **Repeating the middle row of a diamond.** Running the bottom half from n instead of n − 1 prints the 7 star row twice. Fix: start the second loop at n − 1.

## 12. When To Use It

Look for these signals in the problem statement.

- It asks you to **print a shape**. The shape may be a triangle, a pyramid or a diamond. It may also be a square or a border.
- The output is a grid of **rows and columns**. Each row follows a rule based on its row number.
- The size is given as n or as rows and columns. So the code must work for any size.
- It walks a 2D structure cell by cell. This could be a matrix, a board or a table. The same outer loop for rows and inner loop for columns applies here too.

![A decision chart. If the output is rows and columns, use a fixed inner bound when every row has the same count. Otherwise use an inner bound that is a formula of i](images/programming-pattern-problems/13-when-to-use-2882b518.png)

*First check for rows and columns. Then check whether every row has the same count.*

### Classic Problems

- Print a pyramid, diamond or butterfly of size n (common in coding tests)
- Floyd's triangle and number pyramids (number patterns)
- Pascal's Triangle, LeetCode 118 (row i has i values, built from the row above)
- Transpose Matrix, LeetCode 867 (outer loop over rows, inner loop over columns)
- Matrix Diagonal Sum, LeetCode 1572 (a condition on i and j, like the hollow shapes)

## 13. Key Takeaways

- A pattern prints a shape row by row with a nested loop. The outer loop picks the row and the inner loop fills it.
- End every row with exactly one new line, printed after the inner loop.
- Count the spaces and symbols for each row on paper. Turn the counts into formulas such as n − i and 2i − 1, then test them on the first and last row.
- Reverse the outer loop to flip a shape. Build big shapes by stacking small ones. A diamond is a pyramid plus an inverted pyramid of n − 1 rows.
- Numbers, letters and hollow shapes keep the same skeleton. They only change what is printed or add an `if` for border cells.
- A shape with about n² characters costs O(n²) time. Space is O(1) when you print one character at a time and O(n) when you build a row string.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Pascal's Triangle](https://leetcode.com/problems/pascals-triangle/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/pascals-triangle.md) |
| 2 | [Pascal's Triangle II](https://leetcode.com/problems/pascals-triangle-ii/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/pascals-triangle-ii.md) |
| 3 | [Spiral Matrix II](https://leetcode.com/problems/spiral-matrix-ii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/spiral-matrix-ii.md) |
