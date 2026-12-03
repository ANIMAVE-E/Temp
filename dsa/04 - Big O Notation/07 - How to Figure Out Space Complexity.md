# How to Figure Out Space Complexity

> Learn how to analyze and calculate the space complexity of algorithms, including auxiliary space

Source: https://algorithmxlr8.io/dsa-topic/how-to-figure-out-space-complexity

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/how-to-figure-out-space-complexity-2020a4c57edc75d3c58c.mp4)

[![Video lesson](images/how-to-figure-out-space-complexity/video-poster.webp)](https://media.algorithmxlr8.io/dsa/how-to-figure-out-space-complexity-2020a4c57edc75d3c58c.mp4)

## Introduction

**Space complexity** tells you how much extra memory an algorithm needs as its input grows. It is written in Big O notation, just like time complexity.

Think of doing homework at a desk. The textbook was handed to you, so it is the input. The rough paper you fill while solving is the extra space. Space complexity asks: if the homework doubles, how much more rough paper do you need?

Every judge on LeetCode or Codeforces has a memory limit. It is often 256 MB. Interviewers also like to ask "can you do it in O(1) extra space?". Many of the best answers in DSA trade memory for speed, so you must be able to count both.

By the end you will be able to look at any function and say how much extra memory it needs, and why.

![Memory a program uses splits into input space and auxiliary space. Auxiliary space is made of variables, data structures and the call stack](images/how-to-figure-out-space-complexity/01-overview-266abcef.png)

*Space complexity usually means the blue part: the extra memory your code creates.*

## 1. The Problem It Solves

Two programs can solve the same problem and both be fast, yet one of them crashes with **Memory Limit Exceeded**. To avoid that, you need to know how much memory your code will use before you submit it.

### The Naive Way

The first idea is to run the program on a small test and measure its memory in megabytes.

That number changes with the language, the compiler and the machine. Worse, a test with n = 10 tells you almost nothing about a test with n = 100,000.

### Why the Naive Way Fails

What matters is how memory **grows** when n grows. An `int` takes 4 bytes in C++, Java and C#. Compare two structures for n = 100,000.

| Structure | Cells for n = 100,000 | Memory at 4 bytes each |
|---|---|---|
| 1D array of n ints | 100,000 | ≈ 400 KB |
| n × n grid of ints | 10,000,000,000 | ≈ 40 GB |

![For n = 100,000 a 1D array of ints needs about 400 KB and fits, while an n × n grid needs about 40 GB and exceeds the memory limit](images/how-to-figure-out-space-complexity/02-problem-86052cb4.png)

*Same n but two shapes of growth. One fits and the other is over 150 times the limit.*

A 256 MB limit holds the array easily, but the grid is more than 150 times too big. A small test would never warn you.

You can only see this coming if you know the shape of the growth: n cells versus n × n cells. That shape is exactly what space complexity describes.

## 2. The Core Idea

You do not count bytes. You count **units of memory** (variables, array cells, map entries, pending function calls) and write how many there are as a function of n.

Then you keep only the shape of that function. 2n + 3 cells and n cells both grow in a straight line, so both are O(n).

![Three steps. Find what grows with n, measure it at the peak and keep the biggest term](images/how-to-figure-out-space-complexity/03-core-idea-54127d9f.png)

*Every space analysis follows the same three steps.*

> 💡 **Space complexity = the largest amount of extra memory the code holds at any one moment, as a function of n.**

Why the peak and not the total? Memory that is freed gets reused. Suppose a loop builds a temporary array of n cells, uses it and then drops it. It does this n times, yet it never needs more than one such array at once. Its space is O(n), not O(n²).

Why drop constants? The exact count depends on the language, but the growth does not. When n doubles, an O(n) program needs about twice the memory and an O(n²) program needs about four times.

## 3. Input Space and Auxiliary Space

Two kinds of memory are involved in every program.

- **Input space** is the memory that holds the input itself, such as the array you are given. Your code did not create it.
- **Auxiliary space** is the extra memory your algorithm creates to do its work. It includes new variables and data structures, and also the call stack. Auxiliary simply means helping.

When people say space complexity, they almost always mean auxiliary space. **Total space** is input space plus auxiliary space.

Here are two small functions. `add` returns the sum of two numbers, and `sumArray` adds every element of an array with one loop.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int add(int a, int b) {
    int result = a + b;
    return result;
}

int sumArray(const vector<int>& arr) {
    int total = 0;
    for (int i = 0; i < (int)arr.size(); i++) {
        total += arr[i];
    }
    return total;
}

int main() {
    vector<int> arr = {3, 1, 4, 6};
    cout << "add(2, 3) = " << add(2, 3) << endl;
    cout << "sumArray = " << sumArray(arr) << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static int add(int a, int b) {
        int result = a + b;
        return result;
    }

    static int sumArray(int[] arr) {
        int total = 0;
        for (int i = 0; i < arr.length; i++) {
            total += arr[i];
        }
        return total;
    }

    public static void main(String[] args) {
        int[] arr = {3, 1, 4, 6};
        System.out.println("add(2, 3) = " + add(2, 3));
        System.out.println("sumArray = " + sumArray(arr));
    }
}
```

**python**

```python
def add(a, b):
    result = a + b
    return result


def sum_array(arr):
    total = 0
    for i in range(len(arr)):
        total += arr[i]
    return total


if __name__ == "__main__":
    arr = [3, 1, 4, 6]
    print("add(2, 3) =", add(2, 3))
    print("sum_array =", sum_array(arr))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static int Add(int a, int b)
    {
        int result = a + b;
        return result;
    }

    static int SumArray(int[] arr)
    {
        int total = 0;
        for (int i = 0; i < arr.Length; i++)
        {
            total += arr[i];
        }
        return total;
    }

    static void Main()
    {
        int[] arr = { 3, 1, 4, 6 };
        Console.WriteLine("Add(2, 3) = " + Add(2, 3));
        Console.WriteLine("SumArray = " + SumArray(arr));
    }
}
```

**go**

```go
package main

import "fmt"

func add(a int, b int) int {
	result := a + b
	return result
}

func sumArray(arr []int) int {
	total := 0
	for i := 0; i < len(arr); i++ {
		total += arr[i]
	}
	return total
}

func main() {
	arr := []int{3, 1, 4, 6}
	fmt.Println("add(2, 3) =", add(2, 3))
	fmt.Println("sumArray =", sumArray(arr))
}
```

Every code block in this doc shows the same functions in five languages. Python uses snake_case names such as `sum_array`, and C# uses PascalCase such as `SumArray`. Each one is a complete program that you can run.

Run `sumArray` on `arr = [3, 1, 4, 6]`. It returns 3 + 1 + 4 + 6 = 14.

![Input array 3, 1, 4, 6 is given to the function. The only extra memory is the two variables total and i, which is O(1)](images/how-to-figure-out-space-complexity/04-input-aux-87178dcf.png)

*The array is input space. Only total and i are extra.*

The input holds n = 4 cells, but the function only creates `total` and `i`. For n = 4 or n = 4 million it still creates 2 variables, so its auxiliary space is **O(1)** and its total space is O(n).

`add` works the same way. It creates one variable `result` however large the numbers are, so it uses O(1) space.

> 💡 When a question says "solve it in O(1) extra space", it means O(1) **auxiliary** space: a fixed number of variables, however big the input is.

## 4. The Big O Space Cheat Sheet

These are the space classes you will meet most often, from smallest to largest. The last column shows roughly how many memory units each one needs when n = 1,000.

| Notation | Name | Typical example | Units for n = 1,000 |
|---|---|---|---|
| O(1) | Constant | A few variables, no new structure | a few |
| O(log n) | Logarithmic | Call stack of recursive binary search | about 10 |
| O(n) | Linear | A copy of the array, a map of n items | 1,000 |
| O(n log n) | Linearithmic | A table of n rows × log n cells | about 10,000 |
| O(n²) | Quadratic | An n × n grid of numbers | 1,000,000 |

Here log n means log base 2: how many times you can halve n before you reach 1. For n = 1,000 that is about 10, because 2¹⁰ = 1,024.

Notice how fast the last row grows. Going from O(n) to O(n²) at n = 1,000 means 1,000 times more memory.

> **Note:** Merge sort is not O(n log n) space. Its merge step needs one helper array of n cells and its recursion is only about log n deep, so it uses O(n) extra space.

## 5. Four Rules for Counting Space

Use these four rules every time you count space. The first three match the rules for time complexity. The fourth is the one people forget most.

- **Rule 1. Count only extra memory.** The input is already in memory before your code runs. Do not count it unless the question asks for total space.
- **Rule 2. Count the call stack.** Every function call that has not returned yet holds memory. Deep recursion uses real memory even if you create no arrays.
- **Rule 3. Drop constants and keep the biggest term.** Two arrays of n cells plus one counter is 2n + 1 units, which is O(n). An n × n grid plus an array of n cells is n² + n, which is O(n²).
- **Rule 4. Measure at the peak.** Freed memory is reused. So take the largest amount held at one moment, not the sum of everything ever created.

### Rule 4 in Action

Say a loop runs n times, and on every pass it builds a temporary array of n cells, uses it and drops it. Over the whole run it creates n × n cells in total.

But only one temporary array is alive at any moment. The peak is n cells. So the space is **O(n)**, not O(n²). The time is still O(n²), because filling each array takes n steps.

> **Note:** In Java, C#, Go and Python a dropped object is freed later by the garbage collector. It is not freed at once. Space complexity still counts only what your code keeps reachable, which here is one array.

## 6. Reading Code Pattern by Pattern

Most code is built from four simple patterns. Learn to spot them and you can read the space of a function in seconds.

### A Few Variables

`add` and `sumArray` from section 3 create only a fixed number of variables. The loop in `sumArray` runs n times but reuses the same `total` on every pass. So the space stays O(1).

> 💡 **A loop alone does not mean O(n) space.** It becomes O(n) only when the loop stores something new on every pass.

### A New Array or List

`doubleArray` returns a new array in which every element is doubled.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

vector<int> doubleArray(const vector<int>& arr) {
    vector<int> result;
    for (int item : arr) {
        result.push_back(item * 2);
    }
    return result;
}

int main() {
    vector<int> arr = {3, 1, 4, 6};
    vector<int> result = doubleArray(arr);
    for (int item : result) {
        cout << item << " ";
    }
    cout << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static int[] doubleArray(int[] arr) {
        int[] result = new int[arr.length];
        for (int i = 0; i < arr.length; i++) {
            result[i] = arr[i] * 2;
        }
        return result;
    }

    public static void main(String[] args) {
        int[] arr = {3, 1, 4, 6};
        System.out.println(Arrays.toString(doubleArray(arr)));
    }
}
```

**python**

```python
def double_array(arr):
    result = []
    for item in arr:
        result.append(item * 2)
    return result


if __name__ == "__main__":
    arr = [3, 1, 4, 6]
    print(double_array(arr))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static int[] DoubleArray(int[] arr)
    {
        int[] result = new int[arr.Length];
        for (int i = 0; i < arr.Length; i++)
        {
            result[i] = arr[i] * 2;
        }
        return result;
    }

    static void Main()
    {
        int[] arr = { 3, 1, 4, 6 };
        Console.WriteLine("[" + string.Join(", ", DoubleArray(arr)) + "]");
    }
}
```

**go**

```go
package main

import "fmt"

func doubleArray(arr []int) []int {
	result := []int{}
	for _, item := range arr {
		result = append(result, item*2)
	}
	return result
}

func main() {
	arr := []int{3, 1, 4, 6}
	fmt.Println(doubleArray(arr))
}
```

![Each of 3, 1, 4, 6 is doubled into a new result array 6, 2, 8, 12, which is 4 new cells and O(n)](images/how-to-figure-out-space-complexity/05-double-array-2cf29dab.png)

*One new cell per input cell: the result grows to n cells.*

For `arr = [3, 1, 4, 6]` it returns [6, 2, 8, 12]. The new array has one cell per input cell, so it uses **O(n)** auxiliary space.

> **Note:** Most analyses count a returned array as auxiliary space. Some leave it out when the question forces you to return it, so in an interview say which way you count.

### A Hash Map or Set

`countElements` counts how often each value appears. `hasDuplicate` returns true as soon as it sees a value for the second time.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <unordered_map>
#include <unordered_set>
using namespace std;

unordered_map<int, int> countElements(const vector<int>& arr) {
    unordered_map<int, int> counts;
    for (int item : arr) {
        counts[item]++;
    }
    return counts;
}

bool hasDuplicate(const vector<int>& arr) {
    unordered_set<int> seen;
    for (int item : arr) {
        if (seen.count(item)) {
            return true;
        }
        seen.insert(item);
    }
    return false;
}

int main() {
    vector<int> arr = {3, 1, 4, 1};
    unordered_map<int, int> counts = countElements(arr);
    for (int key : {3, 1, 4}) {
        cout << key << " -> " << counts[key] << endl;
    }
    cout << "entries = " << counts.size() << endl;
    cout << "hasDuplicate = " << boolalpha << hasDuplicate(arr) << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static Map<Integer, Integer> countElements(int[] arr) {
        Map<Integer, Integer> counts = new HashMap<>();
        for (int item : arr) {
            counts.merge(item, 1, Integer::sum);
        }
        return counts;
    }

    static boolean hasDuplicate(int[] arr) {
        Set<Integer> seen = new HashSet<>();
        for (int item : arr) {
            if (seen.contains(item)) {
                return true;
            }
            seen.add(item);
        }
        return false;
    }

    public static void main(String[] args) {
        int[] arr = {3, 1, 4, 1};
        Map<Integer, Integer> counts = countElements(arr);
        for (int key : new int[]{3, 1, 4}) {
            System.out.println(key + " -> " + counts.get(key));
        }
        System.out.println("entries = " + counts.size());
        System.out.println("hasDuplicate = " + hasDuplicate(arr));
    }
}
```

**python**

```python
def count_elements(arr):
    counts = {}
    for item in arr:
        counts[item] = counts.get(item, 0) + 1
    return counts


def has_duplicate(arr):
    seen = set()
    for item in arr:
        if item in seen:
            return True
        seen.add(item)
    return False


if __name__ == "__main__":
    arr = [3, 1, 4, 1]
    counts = count_elements(arr)
    for key in [3, 1, 4]:
        print(key, "->", counts[key])
    print("entries =", len(counts))
    print("has_duplicate =", has_duplicate(arr))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static Dictionary<int, int> CountElements(int[] arr)
    {
        Dictionary<int, int> counts = new Dictionary<int, int>();
        foreach (int item in arr)
        {
            if (counts.ContainsKey(item))
            {
                counts[item]++;
            }
            else
            {
                counts[item] = 1;
            }
        }
        return counts;
    }

    static bool HasDuplicate(int[] arr)
    {
        HashSet<int> seen = new HashSet<int>();
        foreach (int item in arr)
        {
            if (seen.Contains(item))
            {
                return true;
            }
            seen.Add(item);
        }
        return false;
    }

    static void Main()
    {
        int[] arr = { 3, 1, 4, 1 };
        Dictionary<int, int> counts = CountElements(arr);
        foreach (int key in new int[] { 3, 1, 4 })
        {
            Console.WriteLine(key + " -> " + counts[key]);
        }
        Console.WriteLine("entries = " + counts.Count);
        Console.WriteLine("HasDuplicate = " + HasDuplicate(arr));
    }
}
```

**go**

```go
package main

import "fmt"

func countElements(arr []int) map[int]int {
	counts := map[int]int{}
	for _, item := range arr {
		counts[item]++
	}
	return counts
}

func hasDuplicate(arr []int) bool {
	seen := map[int]bool{}
	for _, item := range arr {
		if seen[item] {
			return true
		}
		seen[item] = true
	}
	return false
}

func main() {
	arr := []int{3, 1, 4, 1}
	counts := countElements(arr)
	for _, key := range []int{3, 1, 4} {
		fmt.Println(key, "->", counts[key])
	}
	fmt.Println("entries =", len(counts))
	fmt.Println("hasDuplicate =", hasDuplicate(arr))
}
```

For `[3, 1, 4, 1]` the function `countElements` returns 3→1, 1→2 and 4→1. That is 3 entries. `hasDuplicate` returns true when it meets the second 1.

In the worst case all n values are different, so the map or set grows to n entries: **O(n)** space. In return, each lookup takes O(1) on average. So `hasDuplicate` runs in O(n) time.

### A 2D Grid

`createGrid` builds an n × n grid filled with zeros.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

vector<vector<int>> createGrid(int n) {
    vector<vector<int>> grid;
    for (int i = 0; i < n; i++) {
        vector<int> row(n, 0);
        grid.push_back(row);
    }
    return grid;
}

int main() {
    vector<vector<int>> grid = createGrid(3);
    for (const vector<int>& row : grid) {
        for (int cell : row) {
            cout << cell << " ";
        }
        cout << endl;
    }
    cout << "cells = " << grid.size() * grid[0].size() << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static int[][] createGrid(int n) {
        int[][] grid = new int[n][];
        for (int i = 0; i < n; i++) {
            grid[i] = new int[n];
        }
        return grid;
    }

    public static void main(String[] args) {
        int[][] grid = createGrid(3);
        for (int[] row : grid) {
            System.out.println(Arrays.toString(row));
        }
        System.out.println("cells = " + grid.length * grid[0].length);
    }
}
```

**python**

```python
def create_grid(n):
    grid = []
    for i in range(n):
        row = [0] * n
        grid.append(row)
    return grid


if __name__ == "__main__":
    grid = create_grid(3)
    for row in grid:
        print(row)
    print("cells =", len(grid) * len(grid[0]))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static int[][] CreateGrid(int n)
    {
        int[][] grid = new int[n][];
        for (int i = 0; i < n; i++)
        {
            grid[i] = new int[n];
        }
        return grid;
    }

    static void Main()
    {
        int[][] grid = CreateGrid(3);
        foreach (int[] row in grid)
        {
            Console.WriteLine("[" + string.Join(", ", row) + "]");
        }
        Console.WriteLine("cells = " + grid.Length * grid[0].Length);
    }
}
```

**go**

```go
package main

import "fmt"

func createGrid(n int) [][]int {
	grid := [][]int{}
	for i := 0; i < n; i++ {
		row := make([]int, n)
		grid = append(grid, row)
	}
	return grid
}

func main() {
	grid := createGrid(3)
	for _, row := range grid {
		fmt.Println(row)
	}
	fmt.Println("cells =", len(grid)*len(grid[0]))
}
```

![createGrid(3) makes 3 rows of 3 zeros. That is 9 cells, which is n × n and O(n²)](images/how-to-figure-out-space-complexity/06-grid-4ab9de3d.png)

*n rows of n cells each: n² cells in total.*

For n = 3 that is 3 rows × 3 cells = 9 cells. In general it is n × n = n² cells, so **O(n²)** space. You meet this in dynamic programming tables and in adjacency matrices of graphs.

### Pattern Summary

| Code pattern | Space |
|---|---|
| A few `int` or `bool` variables | O(1) |
| A loop that stores nothing new | O(1) |
| A copy of an array or string | O(n) |
| A hash map or set with up to n entries | O(n) |
| An n × n grid | O(n²) |
| Recursion d calls deep | O(d), see the next section |

## 7. Recursion and the Call Stack

The **call stack** is the memory area where the computer keeps every function call that has started but not yet returned. Each such call gets a **stack frame**: a block that holds its parameters, its local variables and the place to return to.

When a function calls itself, a new frame is pushed on top. When a call returns, its frame is popped off. So the stack space of a recursion is its **maximum depth**: the largest number of frames alive at the same time.

### Linear Recursion

`countdown` calls itself with n − 1 until n reaches 0.

**cpp**

```cpp
#include <iostream>
using namespace std;

void countdown(int n) {
    if (n == 0) {
        return;
    }
    countdown(n - 1);
}

int main() {
    countdown(3);
    cout << "countdown(3) finished" << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static void countdown(int n) {
        if (n == 0) {
            return;
        }
        countdown(n - 1);
    }

    public static void main(String[] args) {
        countdown(3);
        System.out.println("countdown(3) finished");
    }
}
```

**python**

```python
def countdown(n):
    if n == 0:
        return
    countdown(n - 1)


if __name__ == "__main__":
    countdown(3)
    print("countdown(3) finished")
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Countdown(int n)
    {
        if (n == 0)
        {
            return;
        }
        Countdown(n - 1);
    }

    static void Main()
    {
        Countdown(3);
        Console.WriteLine("Countdown(3) finished");
    }
}
```

**go**

```go
package main

import "fmt"

func countdown(n int) {
	if n == 0 {
		return
	}
	countdown(n - 1)
}

func main() {
	countdown(3)
	fmt.Println("countdown(3) finished")
}
```

`countdown(3)` calls `countdown(2)`. That one calls `countdown(1)`, and `countdown(1)` calls `countdown(0)`. None of them can finish until the call above it returns.

![Call stack for countdown(3): countdown(3), countdown(2) and countdown(1) are waiting and countdown(0) is on top, 4 frames in total](images/how-to-figure-out-space-complexity/07-countdown-stack-7ef943ac.png)

*At the deepest point 4 frames are alive at once.*

At the deepest point there are 4 frames, which is n + 1 for n = 3. The function creates no array at all, yet it uses **O(n)** space.

### Two Calls per Level

The naive `fib` returns the n-th Fibonacci number by calling itself twice.

**cpp**

```cpp
#include <iostream>
using namespace std;

int fib(int n) {
    if (n <= 1) {
        return n;
    }
    return fib(n - 1) + fib(n - 2);
}

int main() {
    cout << "fib(4) = " << fib(4) << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static int fib(int n) {
        if (n <= 1) {
            return n;
        }
        return fib(n - 1) + fib(n - 2);
    }

    public static void main(String[] args) {
        System.out.println("fib(4) = " + fib(4));
    }
}
```

**python**

```python
def fib(n):
    if n <= 1:
        return n
    return fib(n - 1) + fib(n - 2)


if __name__ == "__main__":
    print("fib(4) =", fib(4))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static int Fib(int n)
    {
        if (n <= 1)
        {
            return n;
        }
        return Fib(n - 1) + Fib(n - 2);
    }

    static void Main()
    {
        Console.WriteLine("Fib(4) = " + Fib(4));
    }
}
```

**go**

```go
package main

import "fmt"

func fib(n int) int {
	if n <= 1 {
		return n
	}
	return fib(n-1) + fib(n-2)
}

func main() {
	fmt.Println("fib(4) =", fib(4))
}
```

`fib(4)` returns 3 and makes 9 calls in total. The number of calls grows exponentially with n, which is why this version takes about O(2ⁿ) time.

![Call tree of fib(4) with 9 calls. The deepest path from fib(4) down to fib(1) is highlighted](images/how-to-figure-out-space-complexity/08-fib-tree-0e85aa16.png)

*9 calls in total, but at most 4 frames are alive at once.*

But the calls are not all alive at once. The program goes down one branch and comes back. Only then does it start the next one. The deepest path is fib(4) → fib(3) → fib(2) → fib(1). That is 4 frames, so the space is only **O(n)**.

> 💡 **Time counts every call ever made. Space counts only the calls alive at the same moment.**

### Halving Recursion

Recursive binary search looks at the middle cell `mid` of a sorted range and then searches only one half of it.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int binarySearch(const vector<int>& arr, int low, int high, int target) {
    if (low > high) {
        return -1;
    }
    int mid = low + (high - low) / 2;
    if (arr[mid] == target) {
        return mid;
    } else if (arr[mid] < target) {
        return binarySearch(arr, mid + 1, high, target);
    } else {
        return binarySearch(arr, low, mid - 1, target);
    }
}

int main() {
    vector<int> arr = {1, 3, 5, 7, 9, 11, 13, 15};
    cout << "index of 15 = " << binarySearch(arr, 0, 7, 15) << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static int binarySearch(int[] arr, int low, int high, int target) {
        if (low > high) {
            return -1;
        }
        int mid = low + (high - low) / 2;
        if (arr[mid] == target) {
            return mid;
        } else if (arr[mid] < target) {
            return binarySearch(arr, mid + 1, high, target);
        } else {
            return binarySearch(arr, low, mid - 1, target);
        }
    }

    public static void main(String[] args) {
        int[] arr = {1, 3, 5, 7, 9, 11, 13, 15};
        System.out.println("index of 15 = " + binarySearch(arr, 0, 7, 15));
    }
}
```

**python**

```python
def binary_search(arr, low, high, target):
    if low > high:
        return -1
    mid = low + (high - low) // 2
    if arr[mid] == target:
        return mid
    elif arr[mid] < target:
        return binary_search(arr, mid + 1, high, target)
    else:
        return binary_search(arr, low, mid - 1, target)


if __name__ == "__main__":
    arr = [1, 3, 5, 7, 9, 11, 13, 15]
    print("index of 15 =", binary_search(arr, 0, 7, 15))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static int BinarySearch(int[] arr, int low, int high, int target)
    {
        if (low > high)
        {
            return -1;
        }
        int mid = low + (high - low) / 2;
        if (arr[mid] == target)
        {
            return mid;
        }
        else if (arr[mid] < target)
        {
            return BinarySearch(arr, mid + 1, high, target);
        }
        else
        {
            return BinarySearch(arr, low, mid - 1, target);
        }
    }

    static void Main()
    {
        int[] arr = { 1, 3, 5, 7, 9, 11, 13, 15 };
        Console.WriteLine("index of 15 = " + BinarySearch(arr, 0, 7, 15));
    }
}
```

**go**

```go
package main

import "fmt"

func binarySearch(arr []int, low int, high int, target int) int {
	if low > high {
		return -1
	}
	mid := low + (high-low)/2
	if arr[mid] == target {
		return mid
	} else if arr[mid] < target {
		return binarySearch(arr, mid+1, high, target)
	} else {
		return binarySearch(arr, low, mid-1, target)
	}
}

func main() {
	arr := []int{1, 3, 5, 7, 9, 11, 13, 15}
	fmt.Println("index of 15 =", binarySearch(arr, 0, 7, 15))
}
```

Search for 15 in `arr = [1, 3, 5, 7, 9, 11, 13, 15]` with `low = 0` and `high = 7`.

| Call | low | high | mid | arr[mid] | Action |
|---|---|---|---|---|---|
| 1 | 0 | 7 | 3 | 7 | 7 < 15, go right |
| 2 | 4 | 7 | 5 | 11 | 11 < 15, go right |
| 3 | 6 | 7 | 6 | 13 | 13 < 15, go right |
| 4 | 7 | 7 | 7 | 15 | found, return 7 |

![Call stack of binary search for 15 in 8 sorted numbers: four frames, the top one finds 15 at index 7](images/how-to-figure-out-space-complexity/09-binary-search-stack-0f4eb8f3.png)

*Each call halves the range, so only 4 frames are needed for 8 numbers.*

Every call halves the range, so the depth is about log₂ n + 1. For n = 8 that is 3 + 1 = 4 frames. So the space is **O(log n)**. An iterative binary search with a `while` loop creates no extra frames and uses O(1).

> **Note:** `mid` is written as `low + (high − low) / 2` instead of `(low + high) / 2`. Both give the same value, but `low + high` can overflow an `int` on a very large array.

### Recursion That Builds a Result

`reverseList` takes off the last element and reverses the rest. Then it puts the removed element at the front.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

vector<int> reverseList(vector<int>& lst) {
    if (lst.empty()) {
        return {};
    }
    int last = lst.back();
    lst.pop_back();
    vector<int> rest = reverseList(lst);
    rest.insert(rest.begin(), last);
    return rest;
}

int main() {
    vector<int> lst = {1, 2, 3};
    vector<int> result = reverseList(lst);
    for (int item : result) {
        cout << item << " ";
    }
    cout << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static List<Integer> reverseList(List<Integer> lst) {
        if (lst.isEmpty()) {
            return new ArrayList<>();
        }
        int last = lst.remove(lst.size() - 1);
        List<Integer> rest = reverseList(lst);
        rest.add(0, last);
        return rest;
    }

    public static void main(String[] args) {
        List<Integer> lst = new ArrayList<>(Arrays.asList(1, 2, 3));
        System.out.println(reverseList(lst));
    }
}
```

**python**

```python
def reverse_list(lst):
    if not lst:
        return []
    last = lst.pop()
    rest = reverse_list(lst)
    rest.insert(0, last)
    return rest


if __name__ == "__main__":
    lst = [1, 2, 3]
    print(reverse_list(lst))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static List<int> ReverseList(List<int> lst)
    {
        if (lst.Count == 0)
        {
            return new List<int>();
        }
        int last = lst[lst.Count - 1];
        lst.RemoveAt(lst.Count - 1);
        List<int> rest = ReverseList(lst);
        rest.Insert(0, last);
        return rest;
    }

    static void Main()
    {
        List<int> lst = new List<int> { 1, 2, 3 };
        Console.WriteLine("[" + string.Join(", ", ReverseList(lst)) + "]");
    }
}
```

**go**

```go
package main

import "fmt"

func reverseList(lst []int) []int {
	if len(lst) == 0 {
		return []int{}
	}
	last := lst[len(lst)-1]
	rest := reverseList(lst[:len(lst)-1])
	rest = append(rest, 0)
	copy(rest[1:], rest)
	rest[0] = last
	return rest
}

func main() {
	lst := []int{1, 2, 3}
	fmt.Println(reverseList(lst))
}
```

For [1, 2, 3] it returns [3, 2, 1]. Two things use memory here. The call stack goes n + 1 frames deep, and the result list grows to n elements. Together that is O(n) + O(n) = **O(n)**.

This holds only because every frame shares the same list. The C++ version takes `lst` by reference (`vector<int>&`). Passed by value, every frame would hold its own copy of the list. Those copies add up to about n²/2 cells, which is O(n²) space.

The time is O(n²), because inserting at the front shifts every element already in the result. The C++, Java, Python and C# versions also empty the list they are given.

## 8. Time vs Space Trade-off

You often choose between spending more memory to save time and spending more time to save memory. Two Sum shows this clearly.

**Two Sum**: given `arr = [3, 1, 4, 6]` and `target = 10`, return the indices of two numbers that add up to the target. Here 4 + 6 = 10, so the answer is [2, 3].

### Brute Force Uses Less Memory

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

vector<int> twoSumSlow(const vector<int>& arr, int target) {
    for (int i = 0; i < (int)arr.size(); i++) {
        for (int j = i + 1; j < (int)arr.size(); j++) {
            if (arr[i] + arr[j] == target) {
                return {i, j};
            }
        }
    }
    return {};
}

int main() {
    vector<int> arr = {3, 1, 4, 6};
    vector<int> answer = twoSumSlow(arr, 10);
    cout << "[" << answer[0] << ", " << answer[1] << "]" << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static int[] twoSumSlow(int[] arr, int target) {
        for (int i = 0; i < arr.length; i++) {
            for (int j = i + 1; j < arr.length; j++) {
                if (arr[i] + arr[j] == target) {
                    return new int[]{i, j};
                }
            }
        }
        return new int[]{};
    }

    public static void main(String[] args) {
        int[] arr = {3, 1, 4, 6};
        System.out.println(Arrays.toString(twoSumSlow(arr, 10)));
    }
}
```

**python**

```python
def two_sum_slow(arr, target):
    for i in range(len(arr)):
        for j in range(i + 1, len(arr)):
            if arr[i] + arr[j] == target:
                return [i, j]
    return []


if __name__ == "__main__":
    arr = [3, 1, 4, 6]
    print(two_sum_slow(arr, 10))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static int[] TwoSumSlow(int[] arr, int target)
    {
        for (int i = 0; i < arr.Length; i++)
        {
            for (int j = i + 1; j < arr.Length; j++)
            {
                if (arr[i] + arr[j] == target)
                {
                    return new int[] { i, j };
                }
            }
        }
        return new int[0];
    }

    static void Main()
    {
        int[] arr = { 3, 1, 4, 6 };
        Console.WriteLine("[" + string.Join(", ", TwoSumSlow(arr, 10)) + "]");
    }
}
```

**go**

```go
package main

import "fmt"

func twoSumSlow(arr []int, target int) []int {
	for i := 0; i < len(arr); i++ {
		for j := i + 1; j < len(arr); j++ {
			if arr[i]+arr[j] == target {
				return []int{i, j}
			}
		}
	}
	return []int{}
}

func main() {
	arr := []int{3, 1, 4, 6}
	fmt.Println(twoSumSlow(arr, 10))
}
```

It tries every pair `i`, `j`. For n numbers that is about n²/2 pairs, so O(n²) time. But it only keeps `i` and `j`, so it needs O(1) space.

### Hash Map Uses More Memory

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <unordered_map>
using namespace std;

vector<int> twoSumFast(const vector<int>& arr, int target) {
    unordered_map<int, int> seen;
    for (int i = 0; i < (int)arr.size(); i++) {
        int complement = target - arr[i];
        if (seen.count(complement)) {
            return {seen[complement], i};
        }
        seen[arr[i]] = i;
    }
    return {};
}

int main() {
    vector<int> arr = {3, 1, 4, 6};
    vector<int> answer = twoSumFast(arr, 10);
    cout << "[" << answer[0] << ", " << answer[1] << "]" << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static int[] twoSumFast(int[] arr, int target) {
        Map<Integer, Integer> seen = new HashMap<>();
        for (int i = 0; i < arr.length; i++) {
            int complement = target - arr[i];
            if (seen.containsKey(complement)) {
                return new int[]{seen.get(complement), i};
            }
            seen.put(arr[i], i);
        }
        return new int[]{};
    }

    public static void main(String[] args) {
        int[] arr = {3, 1, 4, 6};
        System.out.println(Arrays.toString(twoSumFast(arr, 10)));
    }
}
```

**python**

```python
def two_sum_fast(arr, target):
    seen = {}
    for i in range(len(arr)):
        complement = target - arr[i]
        if complement in seen:
            return [seen[complement], i]
        seen[arr[i]] = i
    return []


if __name__ == "__main__":
    arr = [3, 1, 4, 6]
    print(two_sum_fast(arr, 10))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static int[] TwoSumFast(int[] arr, int target)
    {
        Dictionary<int, int> seen = new Dictionary<int, int>();
        for (int i = 0; i < arr.Length; i++)
        {
            int complement = target - arr[i];
            if (seen.ContainsKey(complement))
            {
                return new int[] { seen[complement], i };
            }
            seen[arr[i]] = i;
        }
        return new int[0];
    }

    static void Main()
    {
        int[] arr = { 3, 1, 4, 6 };
        Console.WriteLine("[" + string.Join(", ", TwoSumFast(arr, 10)) + "]");
    }
}
```

**go**

```go
package main

import "fmt"

func twoSumFast(arr []int, target int) []int {
	seen := map[int]int{}
	for i := 0; i < len(arr); i++ {
		complement := target - arr[i]
		if j, ok := seen[complement]; ok {
			return []int{j, i}
		}
		seen[arr[i]] = i
	}
	return []int{}
}

func main() {
	arr := []int{3, 1, 4, 6}
	fmt.Println(twoSumFast(arr, 10))
}
```

For each number it works out the **complement**. That is the value that would complete the pair, `target − arr[i]`. It looks the complement up in the map `seen`. Then it stores the current value with its index.

Each lookup takes O(1) on average, so it runs in O(n) time. The map can hold up to n entries, so it uses O(n) space.

| Approach | Time | Space | Why |
|---|---|---|---|
| Brute force | O(n²) | O(1) | Tries every pair, keeps two indices |
| Hash map | O(n) | O(n) | One pass, stores up to n values |

> 💡 **Extra memory often buys speed.** Spending O(n) space to turn O(n²) time into O(n) is usually worth it, unless the question limits extra space.

## 9. Step by Step Example

Now let us analyse one whole function from start to finish. Ask these five questions, in order, for any code.

- Does it create new variables, arrays, maps or sets? How big can each one get compared with n?
- Does a structure grow inside a loop? A loop that stores one item per pass stores n items.
- Is there recursion? How deep can the call stack get?
- Does it copy the input? A slice such as `arr[:]` in Python, or a C++ vector passed by value, is a full copy: O(n).
- Which term is the biggest? Add the parts that are alive together, then keep the biggest term.

![Checklist for space. Add the maximum stack depth if there is recursion. Add the peak size of any new array, map, set or copy. Then keep the biggest term](images/how-to-figure-out-space-complexity/10-checklist-d61054a2.png)

*Recursion first, then new structures, then keep the biggest term.*

Let us apply it to `twoSumFast` from section 8 with `arr = [3, 1, 4, 6]` and `target = 10`. We will trace the memory it holds after every step.

### First Number 3

`arr[0] = 3`, so the complement is 10 − 3 = 7. 7 is not in `seen`, so store 3→0. `seen` now has 1 entry.

### Second Number 1

`arr[1] = 1`, so the complement is 10 − 1 = 9. 9 is not in `seen`, so store 1→1. `seen` has 2 entries.

### Third Number 4

`arr[2] = 4`, so the complement is 10 − 4 = 6. 6 has not been stored yet, so store 4→2. `seen` has 3 entries.

### Fourth Number 6 Finds the Pair

`arr[3] = 6`, so the complement is 10 − 6 = 4. 4 is in `seen` with index 2, so return [2, 3]. Nothing new is stored.

![Array 3, 1, 4, 6. The values 3 and 1 are stored in seen. 4 at index 2 is the complement of 6 at index 3, so the answer is 2, 3](images/how-to-figure-out-space-complexity/11-two-sum-step-b09a403f.png)

*At i = 3 the map holds 3 entries and finds the complement 4.*

| Step | i | arr[i] | complement | In seen? | seen after | Entries |
|---|---|---|---|---|---|---|
| 1 | 0 | 3 | 7 | no | 3→0 | 1 |
| 2 | 1 | 1 | 9 | no | 3→0, 1→1 | 2 |
| 3 | 2 | 4 | 6 | no | 3→0, 1→1, 4→2 | 3 |
| 4 | 3 | 6 | 4 | yes, index 2 | unchanged | 3 |

### Answering the Five Questions

- New structures: one map `seen`, plus the variables `i` and `complement`.
- Growth in a loop: yes, one entry per pass. Here it peaked at 3 entries, which is n − 1. If no pair exists, all n values are stored.
- Recursion: none, so the call stack adds only O(1).
- Copies of the input: none.
- Biggest term: O(n) for the map + O(1) for the variables = **O(n) auxiliary space**.

> 💡 Size every structure by its **worst case**, not by one lucky input. Here the lucky input stopped at 3 entries, but the bound is n.

## 10. DFS and BFS Space

Trees show how the same job can need very different memory depending on how you walk. Both functions below visit every node of a binary tree once. `TreeNode` is a node with a value `val` and two children, `left` and `right`.

**DFS** (depth first search) goes as deep as possible down one path before it comes back. **BFS** (breadth first search) visits the tree level by level using a **queue**. A queue is a line where the first node added is the first one taken out.

**cpp**

```cpp
#include <iostream>
#include <queue>
using namespace std;

struct TreeNode {
    int val;
    TreeNode* left;
    TreeNode* right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

void dfs(TreeNode* node) {
    if (node == nullptr) {
        return;
    }
    cout << node->val << " ";
    dfs(node->left);
    dfs(node->right);
}

void bfs(TreeNode* root) {
    queue<TreeNode*> q;
    q.push(root);
    while (!q.empty()) {
        TreeNode* node = q.front();
        q.pop();
        cout << node->val << " ";
        if (node->left) {
            q.push(node->left);
        }
        if (node->right) {
            q.push(node->right);
        }
    }
}

int main() {
    TreeNode* root = new TreeNode(1);
    root->left = new TreeNode(2);
    root->right = new TreeNode(3);
    root->left->left = new TreeNode(4);
    root->left->right = new TreeNode(5);
    root->right->left = new TreeNode(6);
    root->right->right = new TreeNode(7);
    cout << "DFS: ";
    dfs(root);
    cout << endl;
    cout << "BFS: ";
    bfs(root);
    cout << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static void dfs(TreeNode node) {
        if (node == null) {
            return;
        }
        System.out.print(node.val + " ");
        dfs(node.left);
        dfs(node.right);
    }

    static void bfs(TreeNode root) {
        Queue<TreeNode> q = new LinkedList<>();
        q.add(root);
        while (!q.isEmpty()) {
            TreeNode node = q.poll();
            System.out.print(node.val + " ");
            if (node.left != null) {
                q.add(node.left);
            }
            if (node.right != null) {
                q.add(node.right);
            }
        }
    }

    public static void main(String[] args) {
        TreeNode root = new TreeNode(1);
        root.left = new TreeNode(2);
        root.right = new TreeNode(3);
        root.left.left = new TreeNode(4);
        root.left.right = new TreeNode(5);
        root.right.left = new TreeNode(6);
        root.right.right = new TreeNode(7);
        System.out.print("DFS: ");
        dfs(root);
        System.out.println();
        System.out.print("BFS: ");
        bfs(root);
        System.out.println();
    }
}

class TreeNode {
    int val;
    TreeNode left;
    TreeNode right;

    TreeNode(int val) {
        this.val = val;
    }
}

```

**python**

```python
from collections import deque


class TreeNode:
    def __init__(self, val):
        self.val = val
        self.left = None
        self.right = None


def dfs(node):
    if node is None:
        return
    print(node.val, end=" ")
    dfs(node.left)
    dfs(node.right)


def bfs(root):
    q = deque([root])
    while q:
        node = q.popleft()
        print(node.val, end=" ")
        if node.left:
            q.append(node.left)
        if node.right:
            q.append(node.right)


if __name__ == "__main__":
    root = TreeNode(1)
    root.left = TreeNode(2)
    root.right = TreeNode(3)
    root.left.left = TreeNode(4)
    root.left.right = TreeNode(5)
    root.right.left = TreeNode(6)
    root.right.right = TreeNode(7)
    print("DFS:", end=" ")
    dfs(root)
    print()
    print("BFS:", end=" ")
    bfs(root)
    print()
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class TreeNode
{
    public int val;
    public TreeNode left;
    public TreeNode right;

    public TreeNode(int val)
    {
        this.val = val;
    }
}

class Program
{
    static void Dfs(TreeNode node)
    {
        if (node == null)
        {
            return;
        }
        Console.Write(node.val + " ");
        Dfs(node.left);
        Dfs(node.right);
    }

    static void Bfs(TreeNode root)
    {
        Queue<TreeNode> q = new Queue<TreeNode>();
        q.Enqueue(root);
        while (q.Count > 0)
        {
            TreeNode node = q.Dequeue();
            Console.Write(node.val + " ");
            if (node.left != null)
            {
                q.Enqueue(node.left);
            }
            if (node.right != null)
            {
                q.Enqueue(node.right);
            }
        }
    }

    static void Main()
    {
        TreeNode root = new TreeNode(1);
        root.left = new TreeNode(2);
        root.right = new TreeNode(3);
        root.left.left = new TreeNode(4);
        root.left.right = new TreeNode(5);
        root.right.left = new TreeNode(6);
        root.right.right = new TreeNode(7);
        Console.Write("DFS: ");
        Dfs(root);
        Console.WriteLine();
        Console.Write("BFS: ");
        Bfs(root);
        Console.WriteLine();
    }
}
```

**go**

```go
package main

import "fmt"

type TreeNode struct {
	val   int
	left  *TreeNode
	right *TreeNode
}

func dfs(node *TreeNode) {
	if node == nil {
		return
	}
	fmt.Print(node.val, " ")
	dfs(node.left)
	dfs(node.right)
}

func bfs(root *TreeNode) {
	q := []*TreeNode{root}
	for len(q) > 0 {
		node := q[0]
		q = q[1:]
		fmt.Print(node.val, " ")
		if node.left != nil {
			q = append(q, node.left)
		}
		if node.right != nil {
			q = append(q, node.right)
		}
	}
}

func main() {
	root := &TreeNode{val: 1}
	root.left = &TreeNode{val: 2}
	root.right = &TreeNode{val: 3}
	root.left.left = &TreeNode{val: 4}
	root.left.right = &TreeNode{val: 5}
	root.right.left = &TreeNode{val: 6}
	root.right.right = &TreeNode{val: 7}
	fmt.Print("DFS: ")
	dfs(root)
	fmt.Println()
	fmt.Print("BFS: ")
	bfs(root)
	fmt.Println()
}
```

Take the tree below. Its root is 1 with children 2 and 3, and its leaves are 4, 5, 6 and 7. DFS prints 1 2 4 5 3 6 7 and BFS prints 1 2 3 4 5 6 7.

### DFS Uses the Height

DFS is recursive, so its memory is the call stack. When it reaches node 4, the frames for 1, 2 and 4 are all waiting. A call on an empty child adds one short lived frame on top.

![Tree with nodes 1 to 7: DFS at node 4 holds frames for 1, 2 and 4, and the height h is 3 levels](images/how-to-figure-out-space-complexity/12-dfs-stack-7bdc4615.png)

*DFS keeps one frame per level of the current path.*

The **height** h is the number of levels from the root to the deepest leaf. Here it is 3. DFS needs about h + 1 frames, so **O(h)** space. A balanced tree has h ≈ log₂ n, which gives O(log n). In a skewed tree every node has only one child. Its height is h = n, which gives O(n).

### BFS Uses the Width

BFS keeps the nodes it has found but not visited yet in the queue. After it visits 1 the queue is 2, 3. After 2 it is 3, 4, 5. After 3 it is 4, 5, 6, 7.

![Tree with nodes 1 to 7: after BFS visits 1, 2 and 3 the queue holds 4, 5, 6 and 7, the widest level](images/how-to-figure-out-space-complexity/13-bfs-queue-196670e9.png)

*BFS keeps about one full level in its queue.*

The **width** w is the largest number of nodes on one level. Here it is 4. The queue only ever holds parts of two neighbouring levels, so BFS uses **O(w)** space. In a complete binary tree the last level holds about n/2 nodes, so that is O(n). In a skewed tree w = 1, so it is O(1).

| Tree shape | DFS space | BFS space |
|---|---|---|
| Balanced | O(log n) | O(n) |
| Skewed (a chain) | O(n) | O(1) |

> 💡 **DFS pays for depth, BFS pays for width.** The shape of the tree decides which one needs less memory.

## 11. Space of Common Algorithms

Here is the extra space of algorithms you will meet again and again. Each one follows from the rules you just learned.

| Algorithm | Time | Space | Why |
|---|---|---|---|
| Linear search | O(n) | O(1) | One loop and an index |
| Binary search, iterative | O(log n) | O(1) | Only low, high and mid |
| Binary search, recursive | O(log n) | O(log n) | About log n frames on the stack |
| Bubble sort | O(n²) | O(1) | Swaps inside the array |
| Merge sort | O(n log n) | O(n) | Helper array for merging |
| Quick sort | O(n log n) average | O(log n) average | Stack depth, O(n) in the worst case |
| Two Sum with a hash map | O(n) | O(n) | Up to n entries in the map |
| DFS on a tree | O(n) | O(h) | One frame per level of the path |
| BFS on a tree | O(n) | O(w) | Queue holds about one level |

Note the two binary searches. They do the same work in the same time, but the recursive one pays O(log n) for its call stack.

## 12. Common Mistakes

These are the slips beginners make most often when they count space.

- **Forgetting the call stack.** A recursive function with no arrays is not automatically O(1): `countdown(n)` holds n + 1 frames. Fix: always ask how deep the recursion goes.
- **Counting the input as extra space.** `sumArray` reads n cells but creates only 2 variables, so its auxiliary space is O(1). Fix: count only what your code creates, unless total space is asked.
- **Adding up memory that was freed.** A temporary array of n cells built n times is O(n) space, not O(n²). Only one of them is alive at a time. Fix: measure at the peak.
- **Thinking in place means O(1).** Recursive quick sort sorts inside the array but still uses O(log n) stack on average and O(n) in the worst case. Fix: in place code still pays for its recursion.
- **Missing hidden copies.** Each of these builds a new copy: a slice like `arr[1:]`, a C++ vector passed by value and `s = s + c` on a string. Building a string this way in a loop copies 1 + 2 + ... + n characters, which is O(n²) time. Fix: pass by reference and use indices. Build strings with a builder or a list.
- **Confusing space complexity with bytes.** O(1) means the memory does not grow with n, not that it is small. Fix: ask what happens to memory when n doubles.

## 13. When To Use It

Work out the space of every idea before you code it. These signals in a question tell you that space matters most.

- It says **O(1) extra space**, **in place** or **constant memory**.
- The constraints are large, such as n up to 10⁵ or 10⁶. An n × n table cannot fit then.
- Your idea needs a 2D table, a memo of many states, or deep recursion.
- The input can form a long chain, such as a skewed tree or a linked list. Recursion can then reach depth n and overflow the stack.
- The interviewer asks a follow up: can you use less memory?

### Will an n × n Table Fit

Here is the check with 4 bytes per `int` and a common limit of 256 MB.

| n | n² cells | Memory | Fits in 256 MB? |
|---|---|---|---|
| 1,000 | 1,000,000 | ≈ 4 MB | yes |
| 5,000 | 25,000,000 | ≈ 100 MB | yes |
| 100,000 | 10,000,000,000 | ≈ 40 GB | no |

### Classic Problems

- Two Sum, LeetCode 1 (a hash map trades O(n) space for O(n) time)
- Contains Duplicate, LeetCode 217 (a set uses O(n) space, sorting in place avoids it)
- Move Zeroes, LeetCode 283 (must be done in place with O(1) extra space)
- Climbing Stairs, LeetCode 70 (an O(n) dynamic programming array shrinks to two variables, O(1))
- Maximum Depth of Binary Tree, LeetCode 104 (DFS uses O(h), BFS uses O(w))

## 14. Key Takeaways

- Space complexity is the largest amount of extra memory an algorithm holds at one moment, written as a function of n.
- Auxiliary space is what your code creates. The input does not count unless total space is asked.
- A few variables are O(1). A copy or a map of n items is O(n). An n × n grid is O(n²).
- Recursion uses the call stack. Its space is the maximum depth: O(n) for countdown and O(log n) for binary search.
- Measure at the peak because freed memory is reused. Time counts every call. Space counts only the calls alive at once.
- Drop constants and keep the biggest term, just like time complexity.
- Extra memory often buys speed: Two Sum drops from O(n²) to O(n) time with an O(n) map.
