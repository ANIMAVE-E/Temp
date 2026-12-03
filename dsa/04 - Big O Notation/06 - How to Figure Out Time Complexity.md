# How to Figure Out Time Complexity

> Learn a practical, step-by-step method to determine the time complexity of any piece of code

Source: https://algorithmxlr8.io/dsa-topic/how-to-figure-out-time-complexity

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/how-to-figure-out-time-complexity-bcc84b12566167a1ccae.mp4)

[![Video lesson](images/how-to-figure-out-time-complexity/video-poster.webp)](https://media.algorithmxlr8.io/dsa/how-to-figure-out-time-complexity-bcc84b12566167a1ccae.mp4)

## Introduction

**Time complexity** tells you how the number of steps a piece of code takes grows as its input gets bigger. It is not the number of seconds the code runs.

Think of looking for a friend's name on a printed list. With 10 names you finish at once. With 10 million names you want to know how much longer it will take before you start reading. Time complexity answers that question from the code alone.

In DSA every solution is judged by it. Interviewers ask "what is the time complexity?" after almost every answer. The input limits in a problem also tell you which complexity will pass.

By the end you will be able to read any loop or recursive function and work out its Big O by hand.

![Pipeline from your code to counting steps as n grows, then keeping the biggest term to get Big O such as O(n²)](images/how-to-figure-out-time-complexity/01-overview-567d0d8d.png)

*Count the steps and keep the biggest term. That is the Big O.*

## 1. The Problem It Solves

Here is the problem we will use throughout this doc. Given an array of numbers, does any value appear twice? For `arr = [5, 3, 8, 1]` the answer is false. For `[5, 3, 8, 3]` it is true.

There are two common solutions. The slow one compares every pair of values. The fast one walks the array once and remembers what it has seen in a set.

### The Naive Way to Compare Them

The first idea is to time both with a stopwatch. That does give an answer. But it is a weak one.

- The same code runs faster on a new laptop than on an old phone.
- C++ usually runs the same steps faster than Python.
- A small test hides a slow solution. Both finish instantly for 4 numbers.
- You can only time code after you write it. But you want to pick the right idea before you write it.

### Counting Steps Instead

So instead of seconds we count how many basic steps each solution takes for an input of size n. A **basic step** is one simple action that takes a fixed time. An assignment, a comparison, an addition and reading `arr[i]` are all basic steps.

The **input size** n is how many items the code works on. Here it is the length of the array.

| n | Slow way (comparisons) | Fast way (lookups) |
|---|---|---|
| 4 | 6 | 4 |
| 1,000 | 499,500 | 1,000 |
| 1,000,000 | 499,999,500,000 | 1,000,000 |

![For 1,000 numbers the pair check does 499,500 comparisons in O(n²) and the set check does 1,000 lookups in O(n)](images/how-to-figure-out-time-complexity/02-naive-vs-count-a3c101e9.png)

*Same question, very different amounts of work.*

At a million numbers the slow way does about 500 billion comparisons. A computer does roughly 100 million simple steps per second. So the slow way takes over an hour while the fast way takes about 10 milliseconds.

The count does not depend on the machine or the language. That is exactly what we want. It lets us compare ideas on paper.

## 2. The Core Idea

Write the number of steps as a formula in n, called **f(n)**. Then ask only one thing: which part of the formula grows fastest?

Say some code takes f(n) = 3n² + 5n + 2 steps. At n = 1,000 the 3n² part gives 3,000,000. The 5n part gives 5,000 and the last part is just 2. So 3n² is over 99.8% of the work.

![At n = 1,000 the parts of 3n² + 5n + 2 are 3,000,000 and 5,000 and 2. The 3n² part is almost all the work, so the answer is O(n²)](images/how-to-figure-out-time-complexity/03-core-idea-6d8893ee.png)

*At n = 1,000 the 3n² part dwarfs the other two.*

So we keep only the fastest growing part and drop the number in front of it. 3n² + 5n + 2 becomes **O(n²)**. We read it as "order n squared".

This is **Big O notation**. O(...) names the shape of growth, not the exact count. O(n²) says that if n doubles, the work grows about four times.

> 💡 **Count how many times the most repeated step runs for input size n. Keep the biggest term and drop everything else.** That is the whole method.

Why is it fair to throw the rest away? For large n the biggest term wins by so much that the others cannot change the picture. And large n is exactly where speed matters.

Dropping the 3 is fair too. A constant factor depends on the machine and the language. That is exactly the noise we wanted to remove. The shape of growth does not depend on them.

## 3. Common Complexity Classes

Almost every piece of code you meet in DSA falls into one of a few classes. The table lists them from slowest growth to fastest growth. In other words it goes from fast code to slow code.

| Notation | Name | Example |
|---|---|---|
| O(1) | Constant | Read an array cell by index |
| O(log n) | Logarithmic | Binary search |
| O(n) | Linear | Loop through an array once |
| O(n log n) | Linearithmic | Merge sort, heap sort |
| O(n²) | Quadratic | Two nested loops |
| O(2ⁿ) | Exponential | Plain recursive Fibonacci |
| O(n!) | Factorial | Try every ordering (permutation) |

To feel the difference, look at the step counts for n = 10, 100 and 1,000.

| Notation | n = 10 | n = 100 | n = 1,000 |
|---|---|---|---|
| O(1) | 1 | 1 | 1 |
| O(log n) | about 3 | about 7 | about 10 |
| O(n) | 10 | 100 | 1,000 |
| O(n log n) | about 33 | about 664 | about 9,966 |
| O(n²) | 100 | 10,000 | 1,000,000 |
| O(2ⁿ) | 1,024 | a 31 digit number | a 302 digit number |
| O(n!) | 3,628,800 | a 158 digit number | far bigger |

![Ladder of classes at n = 1,000: O(1) 1 step, O(log n) about 10, O(n) 1,000, O(n log n) about 10,000, O(n²) 1,000,000, O(2ⁿ) a 302 digit number, O(n!) even bigger](images/how-to-figure-out-time-complexity/04-growth-ladder-3128e99e.png)

*The ladder of growth at n = 1,000. Blue scales well and red does not.*

This is why an O(n²) solution passes a small test in an interview but times out on the full input. The shape of growth is everything.

> **Note:** In complexity work log n means log base 2 unless someone says otherwise. log₂ n is the number of times you can halve n before you reach 1. So log₂ 1,000 is about 10. The base never changes the Big O class, because logs in different bases differ only by a constant factor.

## 4. The Three Rules of Counting

Three rules turn any step count into a Big O answer. Learn them before reading any code.

### Drop the Constants

Rule 1 is to drop constant factors. O(2n) becomes O(n) and O(500) becomes O(1). Two passes over the data still grow in a straight line. Double n and the work doubles.

### Drop the Lower Order Terms

Rule 2 is to drop lower order terms. O(n² + n) becomes O(n²). A **lower order term** is a part that grows slower than the biggest part. At n = 1,000,000 the n² part is 10¹². The n part is only 10⁶, which is a million times smaller.

### Analyse the Worst Case

Rule 3 is to analyse the worst case. Unless told otherwise, assume the input that makes the code do the most work. That input is the **worst case**. When you search an array, the worst case is a target at the very end or not there at all. Then every element is checked.

| Rule | Before | After |
|---|---|---|
| Drop constants | O(2n), O(500) | O(n), O(1) |
| Drop lower order terms | O(n² + n), O(n + log n) | O(n²), O(n) |
| Worst case | target found at index 0 on a lucky run | assume all n are checked, O(n) |

> **Note:** Best case and average case exist too, and they have their own doc. In this doc complexity always means the worst case.

## 5. Single Statements and Loops

Now we read code. Start with the smallest pieces.

### A Single Statement

Each line below runs once, no matter how big the data is. Each is a basic step, so the block is O(1). This is called **constant time**.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main() {
    vector<int> arr = {5, 3, 8, 1};
    int x = 5;
    int a = x + 3;
    int first = arr[0];
    cout << x << " " << a << " " << first << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        int[] arr = {5, 3, 8, 1};
        int x = 5;
        int a = x + 3;
        int first = arr[0];
        System.out.println(x + " " + a + " " + first);
    }
}
```

**python**

```python
if __name__ == "__main__":
    arr = [5, 3, 8, 1]
    x = 5
    a = x + 3
    first = arr[0]
    print(x, a, first)
```

**csharp**

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] arr = { 5, 3, 8, 1 };
        int x = 5;
        int a = x + 3;
        int first = arr[0];
        Console.WriteLine($"{x} {a} {first}");
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	arr := []int{5, 3, 8, 1}
	x := 5
	a := x + 3
	first := arr[0]
	fmt.Println(x, a, first)
}
```

No loop and no recursion means O(1), even with ten such lines. Ten constant steps are still a constant.

### A Single Loop

To count the steps of a loop, count how many times its body runs. Each run of the body is called a **turn** (or iteration).

`singleLoop` adds 1 to `steps` on each turn and returns the total. In this way it counts its own work.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int singleLoop(int n) {
    int steps = 0;
    for (int i = 0; i < n; i++) {
        steps++;
    }
    return steps;
}

int main() {
    cout << singleLoop(4) << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    static int singleLoop(int n) {
        int steps = 0;
        for (int i = 0; i < n; i++) {
            steps++;
        }
        return steps;
    }

    public static void main(String[] args) {
        System.out.println(singleLoop(4));
    }
}
```

**python**

```python
def single_loop(n):
    steps = 0
    for i in range(n):
        steps += 1
    return steps


if __name__ == "__main__":
    print(single_loop(4))
```

**csharp**

```csharp
using System;

class Program
{
    static int SingleLoop(int n)
    {
        int steps = 0;
        for (int i = 0; i < n; i++)
        {
            steps++;
        }
        return steps;
    }

    static void Main()
    {
        Console.WriteLine(SingleLoop(4));
    }
}
```

**go**

```go
package main

import "fmt"

func singleLoop(n int) int {
	steps := 0
	for i := 0; i < n; i++ {
		steps++
	}
	return steps
}

func main() {
	fmt.Println(singleLoop(4))
}
```

With n = 4 the body runs for i = 0, 1, 2 and 3. The check i < 4 fails at i = 4 and the loop stops. The function returns 4. For any n it returns n, so it is **O(n)**. This is called **linear time**.

![Four turns with i = 0 to 3 run steps++. The check at i = 4 stops the loop and steps = 4](images/how-to-figure-out-time-complexity/05-single-loop-ed8bd238.png)

*n = 4 gives 4 turns, one turn per item.*

A loop body with 3 or 20 constant lines is still O(n). The work is n × a constant. Rule 1 drops the constant.

### Two Loops One After Another

`twoLoops` runs one loop and then a second loop. Loops written one after the other are called **sequential**. They are not inside each other.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int twoLoops(int n) {
    int steps = 0;
    for (int i = 0; i < n; i++) {
        steps++;
    }
    for (int j = 0; j < n; j++) {
        steps++;
    }
    return steps;
}

int main() {
    cout << twoLoops(4) << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    static int twoLoops(int n) {
        int steps = 0;
        for (int i = 0; i < n; i++) {
            steps++;
        }
        for (int j = 0; j < n; j++) {
            steps++;
        }
        return steps;
    }

    public static void main(String[] args) {
        System.out.println(twoLoops(4));
    }
}
```

**python**

```python
def two_loops(n):
    steps = 0
    for i in range(n):
        steps += 1
    for j in range(n):
        steps += 1
    return steps


if __name__ == "__main__":
    print(two_loops(4))
```

**csharp**

```csharp
using System;

class Program
{
    static int TwoLoops(int n)
    {
        int steps = 0;
        for (int i = 0; i < n; i++)
        {
            steps++;
        }
        for (int j = 0; j < n; j++)
        {
            steps++;
        }
        return steps;
    }

    static void Main()
    {
        Console.WriteLine(TwoLoops(4));
    }
}
```

**go**

```go
package main

import "fmt"

func twoLoops(n int) int {
	steps := 0
	for i := 0; i < n; i++ {
		steps++
	}
	for j := 0; j < n; j++ {
		steps++
	}
	return steps
}

func main() {
	fmt.Println(twoLoops(4))
}
```

For n = 4 it returns 4 + 4 = 8. In general n + n = 2n. Rule 1 turns O(2n) into **O(n)**. Sequential parts **add**.

![The first loop does 4 steps and the second loop does 4 more. The total is 4 + 4 = 8 and 2n becomes O(n)](images/how-to-figure-out-time-complexity/06-two-loops-e83802eb.png)

*Two loops in a row add up. 2n is still O(n).*

### A Loop With a Hash Map

`countElements` counts how many times each value appears. A **hash map** (a dictionary) finds a key in O(1) time on average. So each turn does a constant amount of work.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <unordered_map>
using namespace std;

unordered_map<int, int> countElements(const vector<int>& arr) {
    unordered_map<int, int> counts;
    for (int item : arr) {
        counts[item]++;
    }
    return counts;
}

int main() {
    unordered_map<int, int> c = countElements({2, 7, 2, 1, 7, 2});
    cout << c[2] << " " << c[7] << " " << c[1] << "\n";
    return 0;
}
```

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    static Map<Integer, Integer> countElements(int[] arr) {
        Map<Integer, Integer> counts = new HashMap<>();
        for (int item : arr) {
            counts.merge(item, 1, Integer::sum);
        }
        return counts;
    }

    public static void main(String[] args) {
        Map<Integer, Integer> c = countElements(new int[] {2, 7, 2, 1, 7, 2});
        System.out.println(c.get(2) + " " + c.get(7) + " " + c.get(1));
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


if __name__ == "__main__":
    c = count_elements([2, 7, 2, 1, 7, 2])
    print(c[2], c[7], c[1])
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static Dictionary<int, int> CountElements(int[] arr)
    {
        var counts = new Dictionary<int, int>();
        foreach (int item in arr)
        {
            counts.TryGetValue(item, out int count);
            counts[item] = count + 1;
        }
        return counts;
    }

    static void Main()
    {
        Dictionary<int, int> c = CountElements(new int[] { 2, 7, 2, 1, 7, 2 });
        Console.WriteLine($"{c[2]} {c[7]} {c[1]}");
    }
}
```

**go**

```go
package main

import "fmt"

func countElements(arr []int) map[int]int {
	counts := make(map[int]int)
	for _, item := range arr {
		counts[item]++
	}
	return counts
}

func main() {
	c := countElements([]int{2, 7, 2, 1, 7, 2})
	fmt.Println(c[2], c[7], c[1])
}
```

For `[2, 7, 2, 1, 7, 2]` it returns 2 → 3, 7 → 2 and 1 → 1. The program prints these three counts as 3 2 1. One loop of n turns with O(1) work each gives **O(n)**.

> **Note:** Hash map lookups are O(1) on average but not always. In a rare worst case with many collisions one lookup can cost O(n). In interviews the average O(1) is the accepted answer.

## 6. Nested Loops

A **nested loop** is a loop inside another loop. This is where most beginners slip. So count slowly.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int nestedLoops(int n) {
    int steps = 0;
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n; j++) {
            steps++;
        }
    }
    return steps;
}

int main() {
    cout << nestedLoops(4) << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    static int nestedLoops(int n) {
        int steps = 0;
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n; j++) {
                steps++;
            }
        }
        return steps;
    }

    public static void main(String[] args) {
        System.out.println(nestedLoops(4));
    }
}
```

**python**

```python
def nested_loops(n):
    steps = 0
    for i in range(n):
        for j in range(n):
            steps += 1
    return steps


if __name__ == "__main__":
    print(nested_loops(4))
```

**csharp**

```csharp
using System;

class Program
{
    static int NestedLoops(int n)
    {
        int steps = 0;
        for (int i = 0; i < n; i++)
        {
            for (int j = 0; j < n; j++)
            {
                steps++;
            }
        }
        return steps;
    }

    static void Main()
    {
        Console.WriteLine(NestedLoops(4));
    }
}
```

**go**

```go
package main

import "fmt"

func nestedLoops(n int) int {
	steps := 0
	for i := 0; i < n; i++ {
		for j := 0; j < n; j++ {
			steps++
		}
	}
	return steps
}

func main() {
	fmt.Println(nestedLoops(4))
}
```

The outer loop makes n turns. On **each** of those turns the inner loop makes n turns. For n = 4 that is 4 rows of 4 steps, so `nestedLoops(4)` returns 16.

![Outer turns i = 0 to 3 each run the inner loop for j = 0 to 3. That is 4 steps each and 4 × 4 = 16 in total](images/how-to-figure-out-time-complexity/07-nested-grid-f2a81859.png)

*Every outer turn runs the whole inner loop. 4 × 4 = 16.*

In general n × n = n², so this is **O(n²)**. This is called **quadratic time**. Nested parts **multiply**.

> 💡 **Side by side, add. Inside each other, multiply.** Two loops in a row are O(n + n) = O(n). One loop inside another is O(n × n) = O(n²).

### An Inner Loop That Depends on i

In `triangleLoops` the inner loop runs only up to `i`, not up to n.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int triangleLoops(int n) {
    int steps = 0;
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < i; j++) {
            steps++;
        }
    }
    return steps;
}

int main() {
    cout << triangleLoops(4) << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    static int triangleLoops(int n) {
        int steps = 0;
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < i; j++) {
                steps++;
            }
        }
        return steps;
    }

    public static void main(String[] args) {
        System.out.println(triangleLoops(4));
    }
}
```

**python**

```python
def triangle_loops(n):
    steps = 0
    for i in range(n):
        for j in range(i):
            steps += 1
    return steps


if __name__ == "__main__":
    print(triangle_loops(4))
```

**csharp**

```csharp
using System;

class Program
{
    static int TriangleLoops(int n)
    {
        int steps = 0;
        for (int i = 0; i < n; i++)
        {
            for (int j = 0; j < i; j++)
            {
                steps++;
            }
        }
        return steps;
    }

    static void Main()
    {
        Console.WriteLine(TriangleLoops(4));
    }
}
```

**go**

```go
package main

import "fmt"

func triangleLoops(n int) int {
	steps := 0
	for i := 0; i < n; i++ {
		for j := 0; j < i; j++ {
			steps++
		}
	}
	return steps
}

func main() {
	fmt.Println(triangleLoops(4))
}
```

For n = 4 the inner loop runs 0, 1, 2 and 3 times. So the total is 0 + 1 + 2 + 3 = 6.

![Row i runs i inner steps for i = 0 to 3. The total is 0 + 1 + 2 + 3 = 6, which is 4 × 3 / 2](images/how-to-figure-out-time-complexity/08-triangle-bc2604b8.png)

*The inner loop grows by one each turn. 0 + 1 + 2 + 3 = 6.*

In general 0 + 1 + ... + (n − 1) = n(n − 1)/2 = n²/2 − n/2. Drop the constant ½ and the lower order term n/2 and you still get **O(n²)**. Half a square is still a square.

### Bubble Sort

Bubble sort has the same shape. After each outer turn the largest remaining value has bubbled to the end. So the inner loop can stop one cell earlier.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <utility>
using namespace std;

void bubbleSort(vector<int>& arr) {
    int n = arr.size();
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n - i - 1; j++) {
            if (arr[j] > arr[j + 1]) {
                swap(arr[j], arr[j + 1]);
            }
        }
    }
}

int main() {
    vector<int> b = {5, 3, 8, 1};
    bubbleSort(b);
    cout << b[0] << " " << b[1] << " " << b[2] << " " << b[3] << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    static void bubbleSort(int[] arr) {
        int n = arr.length;
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n - i - 1; j++) {
                if (arr[j] > arr[j + 1]) {
                    int temp = arr[j];
                    arr[j] = arr[j + 1];
                    arr[j + 1] = temp;
                }
            }
        }
    }

    public static void main(String[] args) {
        int[] b = {5, 3, 8, 1};
        bubbleSort(b);
        System.out.println(b[0] + " " + b[1] + " " + b[2] + " " + b[3]);
    }
}
```

**python**

```python
def bubble_sort(arr):
    n = len(arr)
    for i in range(n):
        for j in range(n - i - 1):
            if arr[j] > arr[j + 1]:
                arr[j], arr[j + 1] = arr[j + 1], arr[j]


if __name__ == "__main__":
    b = [5, 3, 8, 1]
    bubble_sort(b)
    print(b[0], b[1], b[2], b[3])
```

**csharp**

```csharp
using System;

class Program
{
    static void BubbleSort(int[] arr)
    {
        int n = arr.Length;
        for (int i = 0; i < n; i++)
        {
            for (int j = 0; j < n - i - 1; j++)
            {
                if (arr[j] > arr[j + 1])
                {
                    int temp = arr[j];
                    arr[j] = arr[j + 1];
                    arr[j + 1] = temp;
                }
            }
        }
    }

    static void Main()
    {
        int[] b = { 5, 3, 8, 1 };
        BubbleSort(b);
        Console.WriteLine($"{b[0]} {b[1]} {b[2]} {b[3]}");
    }
}
```

**go**

```go
package main

import "fmt"

func bubbleSort(arr []int) {
	n := len(arr)
	for i := 0; i < n; i++ {
		for j := 0; j < n-i-1; j++ {
			if arr[j] > arr[j+1] {
				arr[j], arr[j+1] = arr[j+1], arr[j]
			}
		}
	}
}

func main() {
	b := []int{5, 3, 8, 1}
	bubbleSort(b)
	fmt.Println(b[0], b[1], b[2], b[3])
}
```

For `[5, 3, 8, 1]` the inner loop makes 3 + 2 + 1 + 0 = 6 comparisons. The array becomes 1, 3, 5, 8. In general that is n(n − 1)/2 comparisons, so bubble sort is **O(n²)**.

### Three Loops Deep

Each extra level of nesting multiplies by n again. `tripleLoops` has three nested loops of n turns each.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int tripleLoops(int n) {
    int steps = 0;
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n; j++) {
            for (int k = 0; k < n; k++) {
                steps++;
            }
        }
    }
    return steps;
}

int main() {
    cout << tripleLoops(4) << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    static int tripleLoops(int n) {
        int steps = 0;
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n; j++) {
                for (int k = 0; k < n; k++) {
                    steps++;
                }
            }
        }
        return steps;
    }

    public static void main(String[] args) {
        System.out.println(tripleLoops(4));
    }
}
```

**python**

```python
def triple_loops(n):
    steps = 0
    for i in range(n):
        for j in range(n):
            for k in range(n):
                steps += 1
    return steps


if __name__ == "__main__":
    print(triple_loops(4))
```

**csharp**

```csharp
using System;

class Program
{
    static int TripleLoops(int n)
    {
        int steps = 0;
        for (int i = 0; i < n; i++)
        {
            for (int j = 0; j < n; j++)
            {
                for (int k = 0; k < n; k++)
                {
                    steps++;
                }
            }
        }
        return steps;
    }

    static void Main()
    {
        Console.WriteLine(TripleLoops(4));
    }
}
```

**go**

```go
package main

import "fmt"

func tripleLoops(n int) int {
	steps := 0
	for i := 0; i < n; i++ {
		for j := 0; j < n; j++ {
			for k := 0; k < n; k++ {
				steps++
			}
		}
	}
	return steps
}

func main() {
	fmt.Println(tripleLoops(4))
}
```

`tripleLoops(4)` returns 4 × 4 × 4 = 64. That is **O(n³)**, which is called cubic time.

> **Note:** Count turns, not loop keywords. A nested loop whose inner loop always runs 3 times is O(3n) = O(n). One whose inner loop halves each time is O(n log n).

## 7. Halving Loops and Logarithms

Some loops do not step by 1. They cut the remaining work in half on every turn.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int halvingLoop(int n) {
    int steps = 0;
    int i = n;
    while (i > 1) {
        i = i / 2;
        steps++;
    }
    return steps;
}

int main() {
    cout << halvingLoop(16) << " " << halvingLoop(1000000) << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    static int halvingLoop(int n) {
        int steps = 0;
        int i = n;
        while (i > 1) {
            i = i / 2;
            steps++;
        }
        return steps;
    }

    public static void main(String[] args) {
        System.out.println(halvingLoop(16) + " " + halvingLoop(1000000));
    }
}
```

**python**

```python
def halving_loop(n):
    steps = 0
    i = n
    while i > 1:
        i = i // 2
        steps += 1
    return steps


if __name__ == "__main__":
    print(halving_loop(16), halving_loop(1000000))
```

**csharp**

```csharp
using System;

class Program
{
    static int HalvingLoop(int n)
    {
        int steps = 0;
        int i = n;
        while (i > 1)
        {
            i = i / 2;
            steps++;
        }
        return steps;
    }

    static void Main()
    {
        Console.WriteLine($"{HalvingLoop(16)} {HalvingLoop(1000000)}");
    }
}
```

**go**

```go
package main

import "fmt"

func halvingLoop(n int) int {
	steps := 0
	i := n
	for i > 1 {
		i = i / 2
		steps++
	}
	return steps
}

func main() {
	fmt.Println(halvingLoop(16), halvingLoop(1000000))
}
```

Trace it with n = 16. `i` goes 16 → 8 → 4 → 2 → 1. The loop stops once i is no longer greater than 1. That is 4 turns, so `halvingLoop(16)` returns 4.

![i starts at 16 and halves to 8, 4, 2 and 1 in 4 steps. Then i > 1 is false. 4 steps = log₂ 16](images/how-to-figure-out-time-complexity/09-halving-d3352bae.png)

*Four halvings take 16 down to 1.*

Why 4? Because 16 = 2⁴. The number of times you can halve n before you reach 1 is the **logarithm** of n in base 2. We write it as log₂ n. So this loop is **O(log n)**. This is called **logarithmic time**.

Logarithms grow very slowly. `halvingLoop(1000000)` returns just 19, because 2¹⁹ = 524,288 is the biggest power of 2 that is not above one million.

> 💡 **If each turn divides the remaining work by a constant (2, 3, 10), the loop is O(log n).**

### Linear Search Versus Binary Search

`linearSearch` checks items one by one, so it is O(n) in the worst case. `binarySearch` works on a sorted array and halves the search range on every check.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

bool linearSearch(const vector<int>& arr, int target) {
    for (int item : arr) {
        if (item == target) return true;
    }
    return false;
}

int binarySearch(const vector<int>& arr, int target) {
    int low = 0, high = (int)arr.size() - 1;
    while (low <= high) {
        int mid = low + (high - low) / 2;
        if (arr[mid] == target) {
            return mid;
        } else if (arr[mid] < target) {
            low = mid + 1;
        } else {
            high = mid - 1;
        }
    }
    return -1;
}

int main() {
    cout << boolalpha;
    vector<int> s = {1, 3, 5, 7, 9, 11, 13, 15};
    cout << linearSearch(s, 13) << " " << linearSearch(s, 4) << " " << binarySearch(s, 13) << " " << binarySearch(s, 4) << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    static boolean linearSearch(int[] arr, int target) {
        for (int item : arr) {
            if (item == target) return true;
        }
        return false;
    }

    static int binarySearch(int[] arr, int target) {
        int low = 0, high = arr.length - 1;
        while (low <= high) {
            int mid = low + (high - low) / 2;
            if (arr[mid] == target) {
                return mid;
            } else if (arr[mid] < target) {
                low = mid + 1;
            } else {
                high = mid - 1;
            }
        }
        return -1;
    }

    public static void main(String[] args) {
        int[] s = {1, 3, 5, 7, 9, 11, 13, 15};
        System.out.println(linearSearch(s, 13) + " " + linearSearch(s, 4) + " " + binarySearch(s, 13) + " " + binarySearch(s, 4));
    }
}
```

**python**

```python
def linear_search(arr, target):
    for item in arr:
        if item == target:
            return True
    return False


def binary_search(arr, target):
    low, high = 0, len(arr) - 1
    while low <= high:
        mid = low + (high - low) // 2
        if arr[mid] == target:
            return mid
        elif arr[mid] < target:
            low = mid + 1
        else:
            high = mid - 1
    return -1


if __name__ == "__main__":
    s = [1, 3, 5, 7, 9, 11, 13, 15]
    print(linear_search(s, 13), linear_search(s, 4), binary_search(s, 13), binary_search(s, 4))
```

**csharp**

```csharp
using System;

class Program
{
    static bool LinearSearch(int[] arr, int target)
    {
        foreach (int item in arr)
        {
            if (item == target) return true;
        }
        return false;
    }

    static int BinarySearch(int[] arr, int target)
    {
        int low = 0, high = arr.Length - 1;
        while (low <= high)
        {
            int mid = low + (high - low) / 2;
            if (arr[mid] == target)
            {
                return mid;
            }
            else if (arr[mid] < target)
            {
                low = mid + 1;
            }
            else
            {
                high = mid - 1;
            }
        }
        return -1;
    }

    static void Main()
    {
        int[] s = { 1, 3, 5, 7, 9, 11, 13, 15 };
        Console.WriteLine($"{Lower(LinearSearch(s, 13))} {Lower(LinearSearch(s, 4))} {BinarySearch(s, 13)} {BinarySearch(s, 4)}");
    }

    static string Lower(bool value)
    {
        return value ? "true" : "false";
    }
}
```

**go**

```go
package main

import "fmt"

func linearSearch(arr []int, target int) bool {
	for _, item := range arr {
		if item == target {
			return true
		}
	}
	return false
}

func binarySearch(arr []int, target int) int {
	low, high := 0, len(arr)-1
	for low <= high {
		mid := low + (high-low)/2
		if arr[mid] == target {
			return mid
		} else if arr[mid] < target {
			low = mid + 1
		} else {
			high = mid - 1
		}
	}
	return -1
}

func main() {
	s := []int{1, 3, 5, 7, 9, 11, 13, 15}
	fmt.Println(linearSearch(s, 13), linearSearch(s, 4), binarySearch(s, 13), binarySearch(s, 4))
}
```

`mid = low + (high − low) / 2` gives the same index as `(low + high) / 2`. The difference is that it cannot overflow when `low` and `high` are huge.

Run `binarySearch` on `[1, 3, 5, 7, 9, 11, 13, 15]` with target 13. The range starts as indices 0 to 7.

| Step | low | high | mid | arr[mid] | Action |
|---|---|---|---|---|---|
| 1 | 0 | 7 | 3 | 7 | 7 < 13, so low = 4 |
| 2 | 4 | 7 | 5 | 11 | 11 < 13, so low = 6 |
| 3 | 6 | 7 | 6 | 13 | found, return 6 |

Three checks find 13 among 8 items. That matches log₂ 8 = 3. Linear search needs 7 checks for the same target.

In general the range has n / 2ᵏ items left after k checks. It is down to 1 item when n / 2ᵏ = 1, which means k = log₂ n. Add the last check on that 1 item and the worst case is log₂ n + 1 checks. So binary search is **O(log n)**.

## 8. Recursion

A **recursive** function is one that calls itself. To find its complexity, ask two things. How many calls happen in total? And how much work does each call do besides its own recursive calls?

### One Call Each Time

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int countdown(int n) {
    if (n == 0) return 1;
    return 1 + countdown(n - 1);
}

int main() {
    cout << countdown(3) << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    static int countdown(int n) {
        if (n == 0) return 1;
        return 1 + countdown(n - 1);
    }

    public static void main(String[] args) {
        System.out.println(countdown(3));
    }
}
```

**python**

```python
def countdown(n):
    if n == 0:
        return 1
    return 1 + countdown(n - 1)


if __name__ == "__main__":
    print(countdown(3))
```

**csharp**

```csharp
using System;

class Program
{
    static int Countdown(int n)
    {
        if (n == 0) return 1;
        return 1 + Countdown(n - 1);
    }

    static void Main()
    {
        Console.WriteLine(Countdown(3));
    }
}
```

**go**

```go
package main

import "fmt"

func countdown(n int) int {
	if n == 0 {
		return 1
	}
	return 1 + countdown(n-1)
}

func main() {
	fmt.Println(countdown(3))
}
```

`countdown(3)` calls `countdown(2)`, then 1 and then 0. There the **base case** `n == 0` stops it. This version returns how many calls were made. Here it returns 4.

For any n it makes n + 1 calls with O(1) work each, so it is **O(n)**.

### Two Calls Each Time

The classic slow Fibonacci calls itself twice.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int fib(int n) {
    if (n <= 1) return n;
    return fib(n - 1) + fib(n - 2);
}

int main() {
    cout << fib(4) << " " << fib(10) << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    static int fib(int n) {
        if (n <= 1) return n;
        return fib(n - 1) + fib(n - 2);
    }

    public static void main(String[] args) {
        System.out.println(fib(4) + " " + fib(10));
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
    print(fib(4), fib(10))
```

**csharp**

```csharp
using System;

class Program
{
    static int Fib(int n)
    {
        if (n <= 1) return n;
        return Fib(n - 1) + Fib(n - 2);
    }

    static void Main()
    {
        Console.WriteLine($"{Fib(4)} {Fib(10)}");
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
	fmt.Println(fib(4), fib(10))
}
```

Draw the **call tree**. Each call is a node and its children are the calls it makes. Here is the tree for `fib(4)`.

![Call tree of fib(4). It calls fib(3) and fib(2). fib(3) calls fib(2) and fib(1). Each fib(2) calls fib(1) and fib(0). There are 9 calls and fib(2) appears twice](images/how-to-figure-out-time-complexity/10-fib-tree-78e5ed04.png)

*fib(4) makes 9 calls and computes fib(2) twice (red).*

`fib(4)` makes 9 calls in total. `fib(2)` is computed twice from scratch. `fib(10)` already makes 177 calls just to return 55.

Every call can branch into two more. The tree is up to n levels deep, so there are at most about 2ⁿ calls. That is why this code is called **O(2ⁿ)**, or exponential time. The true count grows a little slower at about 1.6ⁿ. Still O(2ⁿ) is the standard answer and a correct upper bound.

> 💡 **The cost of recursion is the work of every call in the call tree added up.** Count the calls or add up the work level by level.

### Halving With Two Calls

Merge sort splits the array into two halves and sorts each half by recursion. Then it merges them with O(n) work. `mergeSortWork` copies that call pattern and returns how many steps the merges take. That is n for the current call plus the work of both halves.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int mergeSortWork(int n) {
    if (n <= 1) return 0;
    int mid = n / 2;
    int left = mergeSortWork(mid);
    int right = mergeSortWork(n - mid);
    return left + right + n;
}

int main() {
    cout << mergeSortWork(8) << " " << mergeSortWork(1024) << "\n";
    return 0;
}
```

**java**

```java
public class Main {
    static int mergeSortWork(int n) {
        if (n <= 1) return 0;
        int mid = n / 2;
        int left = mergeSortWork(mid);
        int right = mergeSortWork(n - mid);
        return left + right + n;
    }

    public static void main(String[] args) {
        System.out.println(mergeSortWork(8) + " " + mergeSortWork(1024));
    }
}
```

**python**

```python
def merge_sort_work(n):
    if n <= 1:
        return 0
    mid = n // 2
    left = merge_sort_work(mid)
    right = merge_sort_work(n - mid)
    return left + right + n


if __name__ == "__main__":
    print(merge_sort_work(8), merge_sort_work(1024))
```

**csharp**

```csharp
using System;

class Program
{
    static int MergeSortWork(int n)
    {
        if (n <= 1) return 0;
        int mid = n / 2;
        int left = MergeSortWork(mid);
        int right = MergeSortWork(n - mid);
        return left + right + n;
    }

    static void Main()
    {
        Console.WriteLine($"{MergeSortWork(8)} {MergeSortWork(1024)}");
    }
}
```

**go**

```go
package main

import "fmt"

func mergeSortWork(n int) int {
	if n <= 1 {
		return 0
	}
	mid := n / 2
	left := mergeSortWork(mid)
	right := mergeSortWork(n - mid)
	return left + right + n
}

func main() {
	fmt.Println(mergeSortWork(8), mergeSortWork(1024))
}
```

For n = 8 there are 3 levels of merging. Each level merges all 8 items in total, so each level costs 8.

![Levels for n = 8. One piece of 8, then 2 pieces of 4, then 4 pieces of 2 each do merge work 8. The 8 pieces of 1 have nothing to merge. 3 × 8 = 24](images/how-to-figure-out-time-complexity/11-merge-levels-4f4c08a8.png)

*Every level does 8 work and there are log₂ 8 = 3 levels.*

`mergeSortWork(8)` returns 3 × 8 = 24. `mergeSortWork(1024)` returns 10 × 1,024 = 10,240. There are log₂ n levels with n work each, so merge sort is **O(n log n)**.

## 9. Five Questions to Ask Any Code

Put the rules together into one checklist. Ask these five questions in order.

- **Is there a loop or recursion?** If not, the code is O(1).
- **How many turns does each loop make?** n turns is O(n). Halving each turn is O(log n).
- **Are the loops nested or sequential?** Nested loops multiply. Sequential loops add.
- **Is there recursion?** Draw the call tree and add up the work of every call.
- **What is the biggest term?** Keep it and drop constants and lower order terms.

![Decision chart. No loop or recursion gives O(1). Nested loops multiply the turn counts and sequential loops add them. Then keep the biggest term](images/how-to-figure-out-time-complexity/12-five-questions-4a1628dd.png)

*The checklist as a chart. Add or multiply, then keep the biggest term.*

Here is every function from this doc run through the checklist.

| Function | Loops or calls | Result |
|---|---|---|
| singleLoop | one loop, n turns | O(n) |
| twoLoops | two sequential loops | n + n → O(n) |
| nestedLoops | n turns inside n turns | O(n²) |
| triangleLoops | inner loop runs i times | n(n − 1)/2 → O(n²) |
| tripleLoops | three levels of n | O(n³) |
| halvingLoop | i halves each turn | O(log n) |
| binarySearch | range halves each check | O(log n) |
| countdown | n + 1 calls, O(1) each | O(n) |
| fib | 2 calls each, depth n | O(2ⁿ) |
| mergeSortWork | log₂ n levels, n work each | O(n log n) |

> **Note:** Built in functions are not free. Sorting with `sort` or `sorted` is O(n log n). `list.index(x)` and a `contains` check on a list are O(n). Count them like the loops they hide.

## 10. Step by Step Example

Let us fully analyse the two duplicate checkers from Section 1 using `arr = [5, 3, 8, 1]`. It has no duplicate, which is the worst case. Neither function can stop early.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <unordered_set>
using namespace std;

bool hasDuplicateSlow(const vector<int>& arr) {
    int n = arr.size();
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            if (arr[i] == arr[j]) return true;
        }
    }
    return false;
}

bool hasDuplicateFast(const vector<int>& arr) {
    unordered_set<int> seen;
    for (int item : arr) {
        if (seen.count(item)) return true;
        seen.insert(item);
    }
    return false;
}

int main() {
    cout << boolalpha;
    cout << hasDuplicateSlow({5, 3, 8, 1}) << " " << hasDuplicateSlow({5, 3, 8, 3}) << " " << hasDuplicateFast({5, 3, 8, 1}) << " " << hasDuplicateFast({5, 3, 8, 3}) << "\n";
    return 0;
}
```

**java**

```java
import java.util.HashSet;
import java.util.Set;

public class Main {
    static boolean hasDuplicateSlow(int[] arr) {
        int n = arr.length;
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                if (arr[i] == arr[j]) return true;
            }
        }
        return false;
    }

    static boolean hasDuplicateFast(int[] arr) {
        Set<Integer> seen = new HashSet<>();
        for (int item : arr) {
            if (seen.contains(item)) return true;
            seen.add(item);
        }
        return false;
    }

    public static void main(String[] args) {
        System.out.println(hasDuplicateSlow(new int[] {5, 3, 8, 1}) + " " + hasDuplicateSlow(new int[] {5, 3, 8, 3}) + " " + hasDuplicateFast(new int[] {5, 3, 8, 1}) + " " + hasDuplicateFast(new int[] {5, 3, 8, 3}));
    }
}
```

**python**

```python
def has_duplicate_slow(arr):
    n = len(arr)
    for i in range(n):
        for j in range(i + 1, n):
            if arr[i] == arr[j]:
                return True
    return False


def has_duplicate_fast(arr):
    seen = set()
    for item in arr:
        if item in seen:
            return True
        seen.add(item)
    return False


if __name__ == "__main__":
    print(has_duplicate_slow([5, 3, 8, 1]), has_duplicate_slow([5, 3, 8, 3]), has_duplicate_fast([5, 3, 8, 1]), has_duplicate_fast([5, 3, 8, 3]))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static bool HasDuplicateSlow(int[] arr)
    {
        int n = arr.Length;
        for (int i = 0; i < n; i++)
        {
            for (int j = i + 1; j < n; j++)
            {
                if (arr[i] == arr[j]) return true;
            }
        }
        return false;
    }

    static bool HasDuplicateFast(int[] arr)
    {
        var seen = new HashSet<int>();
        foreach (int item in arr)
        {
            if (seen.Contains(item)) return true;
            seen.Add(item);
        }
        return false;
    }

    static void Main()
    {
        Console.WriteLine($"{Lower(HasDuplicateSlow(new int[] { 5, 3, 8, 1 }))} {Lower(HasDuplicateSlow(new int[] { 5, 3, 8, 3 }))} {Lower(HasDuplicateFast(new int[] { 5, 3, 8, 1 }))} {Lower(HasDuplicateFast(new int[] { 5, 3, 8, 3 }))}");
    }

    static string Lower(bool value)
    {
        return value ? "true" : "false";
    }
}
```

**go**

```go
package main

import "fmt"

func hasDuplicateSlow(arr []int) bool {
	n := len(arr)
	for i := 0; i < n; i++ {
		for j := i + 1; j < n; j++ {
			if arr[i] == arr[j] {
				return true
			}
		}
	}
	return false
}

func hasDuplicateFast(arr []int) bool {
	seen := make(map[int]bool)
	for _, item := range arr {
		if seen[item] {
			return true
		}
		seen[item] = true
	}
	return false
}

func main() {
	fmt.Println(hasDuplicateSlow([]int{5, 3, 8, 1}), hasDuplicateSlow([]int{5, 3, 8, 3}), hasDuplicateFast([]int{5, 3, 8, 1}), hasDuplicateFast([]int{5, 3, 8, 3}))
}
```

### Analyse the Slow Version

Question 1 gets a yes because there are loops. For Question 2 the outer loop makes n turns and the inner loop starts at `j = i + 1`. For Question 3 the loops are nested, but the inner count changes with `i`. So we add up the turns row by row.

![Row i = 0 compares 5 with 3, 8 and 1. Row i = 1 compares 3 with 8 and 1. Row i = 2 compares 8 with 1. No pair of the 6 is equal, so the result is false](images/how-to-figure-out-time-complexity/13-dup-slow-93d6bb0f.png)

*Every pair is compared once. 3 + 2 + 1 = 6.*

| i | j values | Pairs compared | Comparisons |
|---|---|---|---|
| 0 | 1, 2, 3 | 5 vs 3, 5 vs 8, 5 vs 1 | 3 |
| 1 | 2, 3 | 3 vs 8, 3 vs 1 | 2 |
| 2 | 3 | 8 vs 1 | 1 |
| 3 | none | none | 0 |
| Total |  | no pair is equal | **6** |

That is 3 + 2 + 1 + 0 = 6 = 4 × 3 / 2. For n items it is n(n − 1)/2 comparisons. This is the triangle shape from Section 6. Question 5 drops the ½ and the lower order term, so `hasDuplicateSlow` is **O(n²)**.

### Analyse the Fast Version

Question 1 gets a yes because there is one loop. For Question 2 it makes n turns. Each turn does one set lookup and one insert. Both are O(1) on average.

![Each value 5, 3, 8 and 1 is looked up and then added to seen. After 4 lookups seen holds 5, 3, 8 and 1 with no repeat, so the result is false](images/how-to-figure-out-time-complexity/14-dup-fast-1649a61d.png)

*One lookup per item. That is 4 lookups for 4 items.*

| Turn | item | In seen? | seen after |
|---|---|---|---|
| 1 | 5 | no | {5} |
| 2 | 3 | no | {5, 3} |
| 3 | 8 | no | {5, 3, 8} |
| 4 | 1 | no | {5, 3, 8, 1} |

That is 4 lookups for 4 items. n turns of O(1) work make `hasDuplicateFast` **O(n)**.

### Compare the Two

Both return false for `[5, 3, 8, 1]` and true for `[5, 3, 8, 3]`. The answers are the same but the growth is not. At n = 1,000,000 the slow one does about 500 billion comparisons. The fast one does just 1 million lookups.

The price of the fast version is memory. The set can hold up to n values, so it uses O(n) extra space. The slow version uses only O(1). Trading space for time like this is very common.

## 11. Code Implementation

The program below puts every function from this doc in one place. Each counting function returns how many steps it did. So you can run it with other values of n and watch the growth yourself.

C# uses PascalCase names and Python uses snake_case names. C++ uses `boolalpha` and C# uses a small `Lower` helper. That way they print true and false in lowercase like Java and Go.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <unordered_map>
#include <unordered_set>
using namespace std;

int singleLoop(int n) {
    int steps = 0;
    for (int i = 0; i < n; i++) {
        steps++;
    }
    return steps;
}

int twoLoops(int n) {
    int steps = 0;
    for (int i = 0; i < n; i++) {
        steps++;
    }
    for (int j = 0; j < n; j++) {
        steps++;
    }
    return steps;
}

int nestedLoops(int n) {
    int steps = 0;
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n; j++) {
            steps++;
        }
    }
    return steps;
}

int triangleLoops(int n) {
    int steps = 0;
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < i; j++) {
            steps++;
        }
    }
    return steps;
}

int tripleLoops(int n) {
    int steps = 0;
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n; j++) {
            for (int k = 0; k < n; k++) {
                steps++;
            }
        }
    }
    return steps;
}

int halvingLoop(int n) {
    int steps = 0;
    int i = n;
    while (i > 1) {
        i = i / 2;
        steps++;
    }
    return steps;
}

int countdown(int n) {
    if (n == 0) return 1;
    return 1 + countdown(n - 1);
}

int fib(int n) {
    if (n <= 1) return n;
    return fib(n - 1) + fib(n - 2);
}

int mergeSortWork(int n) {
    if (n <= 1) return 0;
    int mid = n / 2;
    int left = mergeSortWork(mid);
    int right = mergeSortWork(n - mid);
    return left + right + n;
}

bool linearSearch(const vector<int>& arr, int target) {
    for (int item : arr) {
        if (item == target) return true;
    }
    return false;
}

int binarySearch(const vector<int>& arr, int target) {
    int low = 0, high = (int)arr.size() - 1;
    while (low <= high) {
        int mid = low + (high - low) / 2;
        if (arr[mid] == target) {
            return mid;
        } else if (arr[mid] < target) {
            low = mid + 1;
        } else {
            high = mid - 1;
        }
    }
    return -1;
}

void bubbleSort(vector<int>& arr) {
    int n = arr.size();
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n - i - 1; j++) {
            if (arr[j] > arr[j + 1]) {
                swap(arr[j], arr[j + 1]);
            }
        }
    }
}

unordered_map<int, int> countElements(const vector<int>& arr) {
    unordered_map<int, int> counts;
    for (int item : arr) {
        counts[item]++;
    }
    return counts;
}

bool hasDuplicateSlow(const vector<int>& arr) {
    int n = arr.size();
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            if (arr[i] == arr[j]) return true;
        }
    }
    return false;
}

bool hasDuplicateFast(const vector<int>& arr) {
    unordered_set<int> seen;
    for (int item : arr) {
        if (seen.count(item)) return true;
        seen.insert(item);
    }
    return false;
}

int main() {
    cout << boolalpha;
    cout << singleLoop(4) << " " << twoLoops(4) << " " << nestedLoops(4) << " " << triangleLoops(4) << " " << tripleLoops(4) << " " << halvingLoop(16) << " " << halvingLoop(1000000) << "\n";
    cout << countdown(3) << " " << fib(4) << " " << fib(10) << " " << mergeSortWork(8) << " " << mergeSortWork(1024) << "\n";
    vector<int> s = {1, 3, 5, 7, 9, 11, 13, 15};
    cout << linearSearch(s, 13) << " " << linearSearch(s, 4) << " " << binarySearch(s, 13) << " " << binarySearch(s, 4) << "\n";
    vector<int> b = {5, 3, 8, 1};
    bubbleSort(b);
    cout << b[0] << " " << b[1] << " " << b[2] << " " << b[3] << "\n";
    unordered_map<int, int> c = countElements({2, 7, 2, 1, 7, 2});
    cout << c[2] << " " << c[7] << " " << c[1] << "\n";
    cout << hasDuplicateSlow({5, 3, 8, 1}) << " " << hasDuplicateSlow({5, 3, 8, 3}) << " " << hasDuplicateFast({5, 3, 8, 1}) << " " << hasDuplicateFast({5, 3, 8, 3}) << "\n";
    return 0;
}
```

**java**

```java
import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;

public class Main {
    static int singleLoop(int n) {
        int steps = 0;
        for (int i = 0; i < n; i++) {
            steps++;
        }
        return steps;
    }

    static int twoLoops(int n) {
        int steps = 0;
        for (int i = 0; i < n; i++) {
            steps++;
        }
        for (int j = 0; j < n; j++) {
            steps++;
        }
        return steps;
    }

    static int nestedLoops(int n) {
        int steps = 0;
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n; j++) {
                steps++;
            }
        }
        return steps;
    }

    static int triangleLoops(int n) {
        int steps = 0;
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < i; j++) {
                steps++;
            }
        }
        return steps;
    }

    static int tripleLoops(int n) {
        int steps = 0;
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n; j++) {
                for (int k = 0; k < n; k++) {
                    steps++;
                }
            }
        }
        return steps;
    }

    static int halvingLoop(int n) {
        int steps = 0;
        int i = n;
        while (i > 1) {
            i = i / 2;
            steps++;
        }
        return steps;
    }

    static int countdown(int n) {
        if (n == 0) return 1;
        return 1 + countdown(n - 1);
    }

    static int fib(int n) {
        if (n <= 1) return n;
        return fib(n - 1) + fib(n - 2);
    }

    static int mergeSortWork(int n) {
        if (n <= 1) return 0;
        int mid = n / 2;
        int left = mergeSortWork(mid);
        int right = mergeSortWork(n - mid);
        return left + right + n;
    }

    static boolean linearSearch(int[] arr, int target) {
        for (int item : arr) {
            if (item == target) return true;
        }
        return false;
    }

    static int binarySearch(int[] arr, int target) {
        int low = 0, high = arr.length - 1;
        while (low <= high) {
            int mid = low + (high - low) / 2;
            if (arr[mid] == target) {
                return mid;
            } else if (arr[mid] < target) {
                low = mid + 1;
            } else {
                high = mid - 1;
            }
        }
        return -1;
    }

    static void bubbleSort(int[] arr) {
        int n = arr.length;
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n - i - 1; j++) {
                if (arr[j] > arr[j + 1]) {
                    int temp = arr[j];
                    arr[j] = arr[j + 1];
                    arr[j + 1] = temp;
                }
            }
        }
    }

    static Map<Integer, Integer> countElements(int[] arr) {
        Map<Integer, Integer> counts = new HashMap<>();
        for (int item : arr) {
            counts.merge(item, 1, Integer::sum);
        }
        return counts;
    }

    static boolean hasDuplicateSlow(int[] arr) {
        int n = arr.length;
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                if (arr[i] == arr[j]) return true;
            }
        }
        return false;
    }

    static boolean hasDuplicateFast(int[] arr) {
        Set<Integer> seen = new HashSet<>();
        for (int item : arr) {
            if (seen.contains(item)) return true;
            seen.add(item);
        }
        return false;
    }

    public static void main(String[] args) {
        System.out.println(singleLoop(4) + " " + twoLoops(4) + " " + nestedLoops(4) + " " + triangleLoops(4) + " " + tripleLoops(4) + " " + halvingLoop(16) + " " + halvingLoop(1000000));
        System.out.println(countdown(3) + " " + fib(4) + " " + fib(10) + " " + mergeSortWork(8) + " " + mergeSortWork(1024));
        int[] s = {1, 3, 5, 7, 9, 11, 13, 15};
        System.out.println(linearSearch(s, 13) + " " + linearSearch(s, 4) + " " + binarySearch(s, 13) + " " + binarySearch(s, 4));
        int[] b = {5, 3, 8, 1};
        bubbleSort(b);
        System.out.println(b[0] + " " + b[1] + " " + b[2] + " " + b[3]);
        Map<Integer, Integer> c = countElements(new int[] {2, 7, 2, 1, 7, 2});
        System.out.println(c.get(2) + " " + c.get(7) + " " + c.get(1));
        System.out.println(hasDuplicateSlow(new int[] {5, 3, 8, 1}) + " " + hasDuplicateSlow(new int[] {5, 3, 8, 3}) + " " + hasDuplicateFast(new int[] {5, 3, 8, 1}) + " " + hasDuplicateFast(new int[] {5, 3, 8, 3}));
    }
}
```

**python**

```python
def single_loop(n):
    steps = 0
    for i in range(n):
        steps += 1
    return steps


def two_loops(n):
    steps = 0
    for i in range(n):
        steps += 1
    for j in range(n):
        steps += 1
    return steps


def nested_loops(n):
    steps = 0
    for i in range(n):
        for j in range(n):
            steps += 1
    return steps


def triangle_loops(n):
    steps = 0
    for i in range(n):
        for j in range(i):
            steps += 1
    return steps


def triple_loops(n):
    steps = 0
    for i in range(n):
        for j in range(n):
            for k in range(n):
                steps += 1
    return steps


def halving_loop(n):
    steps = 0
    i = n
    while i > 1:
        i = i // 2
        steps += 1
    return steps


def countdown(n):
    if n == 0:
        return 1
    return 1 + countdown(n - 1)


def fib(n):
    if n <= 1:
        return n
    return fib(n - 1) + fib(n - 2)


def merge_sort_work(n):
    if n <= 1:
        return 0
    mid = n // 2
    left = merge_sort_work(mid)
    right = merge_sort_work(n - mid)
    return left + right + n


def linear_search(arr, target):
    for item in arr:
        if item == target:
            return True
    return False


def binary_search(arr, target):
    low, high = 0, len(arr) - 1
    while low <= high:
        mid = low + (high - low) // 2
        if arr[mid] == target:
            return mid
        elif arr[mid] < target:
            low = mid + 1
        else:
            high = mid - 1
    return -1


def bubble_sort(arr):
    n = len(arr)
    for i in range(n):
        for j in range(n - i - 1):
            if arr[j] > arr[j + 1]:
                arr[j], arr[j + 1] = arr[j + 1], arr[j]


def count_elements(arr):
    counts = {}
    for item in arr:
        counts[item] = counts.get(item, 0) + 1
    return counts


def has_duplicate_slow(arr):
    n = len(arr)
    for i in range(n):
        for j in range(i + 1, n):
            if arr[i] == arr[j]:
                return True
    return False


def has_duplicate_fast(arr):
    seen = set()
    for item in arr:
        if item in seen:
            return True
        seen.add(item)
    return False


if __name__ == "__main__":
    print(single_loop(4), two_loops(4), nested_loops(4), triangle_loops(4), triple_loops(4), halving_loop(16), halving_loop(1000000))
    print(countdown(3), fib(4), fib(10), merge_sort_work(8), merge_sort_work(1024))
    s = [1, 3, 5, 7, 9, 11, 13, 15]
    print(linear_search(s, 13), linear_search(s, 4), binary_search(s, 13), binary_search(s, 4))
    b = [5, 3, 8, 1]
    bubble_sort(b)
    print(b[0], b[1], b[2], b[3])
    c = count_elements([2, 7, 2, 1, 7, 2])
    print(c[2], c[7], c[1])
    print(has_duplicate_slow([5, 3, 8, 1]), has_duplicate_slow([5, 3, 8, 3]), has_duplicate_fast([5, 3, 8, 1]), has_duplicate_fast([5, 3, 8, 3]))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static int SingleLoop(int n)
    {
        int steps = 0;
        for (int i = 0; i < n; i++)
        {
            steps++;
        }
        return steps;
    }

    static int TwoLoops(int n)
    {
        int steps = 0;
        for (int i = 0; i < n; i++)
        {
            steps++;
        }
        for (int j = 0; j < n; j++)
        {
            steps++;
        }
        return steps;
    }

    static int NestedLoops(int n)
    {
        int steps = 0;
        for (int i = 0; i < n; i++)
        {
            for (int j = 0; j < n; j++)
            {
                steps++;
            }
        }
        return steps;
    }

    static int TriangleLoops(int n)
    {
        int steps = 0;
        for (int i = 0; i < n; i++)
        {
            for (int j = 0; j < i; j++)
            {
                steps++;
            }
        }
        return steps;
    }

    static int TripleLoops(int n)
    {
        int steps = 0;
        for (int i = 0; i < n; i++)
        {
            for (int j = 0; j < n; j++)
            {
                for (int k = 0; k < n; k++)
                {
                    steps++;
                }
            }
        }
        return steps;
    }

    static int HalvingLoop(int n)
    {
        int steps = 0;
        int i = n;
        while (i > 1)
        {
            i = i / 2;
            steps++;
        }
        return steps;
    }

    static int Countdown(int n)
    {
        if (n == 0) return 1;
        return 1 + Countdown(n - 1);
    }

    static int Fib(int n)
    {
        if (n <= 1) return n;
        return Fib(n - 1) + Fib(n - 2);
    }

    static int MergeSortWork(int n)
    {
        if (n <= 1) return 0;
        int mid = n / 2;
        int left = MergeSortWork(mid);
        int right = MergeSortWork(n - mid);
        return left + right + n;
    }

    static bool LinearSearch(int[] arr, int target)
    {
        foreach (int item in arr)
        {
            if (item == target) return true;
        }
        return false;
    }

    static int BinarySearch(int[] arr, int target)
    {
        int low = 0, high = arr.Length - 1;
        while (low <= high)
        {
            int mid = low + (high - low) / 2;
            if (arr[mid] == target)
            {
                return mid;
            }
            else if (arr[mid] < target)
            {
                low = mid + 1;
            }
            else
            {
                high = mid - 1;
            }
        }
        return -1;
    }

    static void BubbleSort(int[] arr)
    {
        int n = arr.Length;
        for (int i = 0; i < n; i++)
        {
            for (int j = 0; j < n - i - 1; j++)
            {
                if (arr[j] > arr[j + 1])
                {
                    int temp = arr[j];
                    arr[j] = arr[j + 1];
                    arr[j + 1] = temp;
                }
            }
        }
    }

    static Dictionary<int, int> CountElements(int[] arr)
    {
        var counts = new Dictionary<int, int>();
        foreach (int item in arr)
        {
            counts.TryGetValue(item, out int count);
            counts[item] = count + 1;
        }
        return counts;
    }

    static bool HasDuplicateSlow(int[] arr)
    {
        int n = arr.Length;
        for (int i = 0; i < n; i++)
        {
            for (int j = i + 1; j < n; j++)
            {
                if (arr[i] == arr[j]) return true;
            }
        }
        return false;
    }

    static bool HasDuplicateFast(int[] arr)
    {
        var seen = new HashSet<int>();
        foreach (int item in arr)
        {
            if (seen.Contains(item)) return true;
            seen.Add(item);
        }
        return false;
    }

    static void Main()
    {
        Console.WriteLine($"{SingleLoop(4)} {TwoLoops(4)} {NestedLoops(4)} {TriangleLoops(4)} {TripleLoops(4)} {HalvingLoop(16)} {HalvingLoop(1000000)}");
        Console.WriteLine($"{Countdown(3)} {Fib(4)} {Fib(10)} {MergeSortWork(8)} {MergeSortWork(1024)}");
        int[] s = { 1, 3, 5, 7, 9, 11, 13, 15 };
        Console.WriteLine($"{Lower(LinearSearch(s, 13))} {Lower(LinearSearch(s, 4))} {BinarySearch(s, 13)} {BinarySearch(s, 4)}");
        int[] b = { 5, 3, 8, 1 };
        BubbleSort(b);
        Console.WriteLine($"{b[0]} {b[1]} {b[2]} {b[3]}");
        Dictionary<int, int> c = CountElements(new int[] { 2, 7, 2, 1, 7, 2 });
        Console.WriteLine($"{c[2]} {c[7]} {c[1]}");
        Console.WriteLine($"{Lower(HasDuplicateSlow(new int[] { 5, 3, 8, 1 }))} {Lower(HasDuplicateSlow(new int[] { 5, 3, 8, 3 }))} {Lower(HasDuplicateFast(new int[] { 5, 3, 8, 1 }))} {Lower(HasDuplicateFast(new int[] { 5, 3, 8, 3 }))}");
    }

    static string Lower(bool value)
    {
        return value ? "true" : "false";
    }
}
```

**go**

```go
package main

import "fmt"

func singleLoop(n int) int {
	steps := 0
	for i := 0; i < n; i++ {
		steps++
	}
	return steps
}

func twoLoops(n int) int {
	steps := 0
	for i := 0; i < n; i++ {
		steps++
	}
	for j := 0; j < n; j++ {
		steps++
	}
	return steps
}

func nestedLoops(n int) int {
	steps := 0
	for i := 0; i < n; i++ {
		for j := 0; j < n; j++ {
			steps++
		}
	}
	return steps
}

func triangleLoops(n int) int {
	steps := 0
	for i := 0; i < n; i++ {
		for j := 0; j < i; j++ {
			steps++
		}
	}
	return steps
}

func tripleLoops(n int) int {
	steps := 0
	for i := 0; i < n; i++ {
		for j := 0; j < n; j++ {
			for k := 0; k < n; k++ {
				steps++
			}
		}
	}
	return steps
}

func halvingLoop(n int) int {
	steps := 0
	i := n
	for i > 1 {
		i = i / 2
		steps++
	}
	return steps
}

func countdown(n int) int {
	if n == 0 {
		return 1
	}
	return 1 + countdown(n-1)
}

func fib(n int) int {
	if n <= 1 {
		return n
	}
	return fib(n-1) + fib(n-2)
}

func mergeSortWork(n int) int {
	if n <= 1 {
		return 0
	}
	mid := n / 2
	left := mergeSortWork(mid)
	right := mergeSortWork(n - mid)
	return left + right + n
}

func linearSearch(arr []int, target int) bool {
	for _, item := range arr {
		if item == target {
			return true
		}
	}
	return false
}

func binarySearch(arr []int, target int) int {
	low, high := 0, len(arr)-1
	for low <= high {
		mid := low + (high-low)/2
		if arr[mid] == target {
			return mid
		} else if arr[mid] < target {
			low = mid + 1
		} else {
			high = mid - 1
		}
	}
	return -1
}

func bubbleSort(arr []int) {
	n := len(arr)
	for i := 0; i < n; i++ {
		for j := 0; j < n-i-1; j++ {
			if arr[j] > arr[j+1] {
				arr[j], arr[j+1] = arr[j+1], arr[j]
			}
		}
	}
}

func countElements(arr []int) map[int]int {
	counts := make(map[int]int)
	for _, item := range arr {
		counts[item]++
	}
	return counts
}

func hasDuplicateSlow(arr []int) bool {
	n := len(arr)
	for i := 0; i < n; i++ {
		for j := i + 1; j < n; j++ {
			if arr[i] == arr[j] {
				return true
			}
		}
	}
	return false
}

func hasDuplicateFast(arr []int) bool {
	seen := make(map[int]bool)
	for _, item := range arr {
		if seen[item] {
			return true
		}
		seen[item] = true
	}
	return false
}

func main() {
	fmt.Println(singleLoop(4), twoLoops(4), nestedLoops(4), triangleLoops(4), tripleLoops(4), halvingLoop(16), halvingLoop(1000000))
	fmt.Println(countdown(3), fib(4), fib(10), mergeSortWork(8), mergeSortWork(1024))
	s := []int{1, 3, 5, 7, 9, 11, 13, 15}
	fmt.Println(linearSearch(s, 13), linearSearch(s, 4), binarySearch(s, 13), binarySearch(s, 4))
	b := []int{5, 3, 8, 1}
	bubbleSort(b)
	fmt.Println(b[0], b[1], b[2], b[3])
	c := countElements([]int{2, 7, 2, 1, 7, 2})
	fmt.Println(c[2], c[7], c[1])
	fmt.Println(hasDuplicateSlow([]int{5, 3, 8, 1}), hasDuplicateSlow([]int{5, 3, 8, 3}), hasDuplicateFast([]int{5, 3, 8, 1}), hasDuplicateFast([]int{5, 3, 8, 3}))
}
```

- Line 1 of the output is `4 8 16 6 64 4 19`. The first five numbers come from `singleLoop`, `twoLoops`, `nestedLoops`, `triangleLoops` and `tripleLoops` for n = 4. The last two come from `halvingLoop` for 16 and for 1,000,000. They match n, 2n, n², n(n − 1)/2, n³ and log₂ n.
- Line 2 is `4 3 55 24 10240`. `countdown(3)` makes 4 calls. `fib(4)` is 3 and `fib(10)` is 55. The merge work for 8 and 1,024 items is 24 and 10,240.
- Line 3 is `true false 6 -1`. Linear search finds 13 but not 4. Binary search finds 13 at index 6 and returns -1 for 4.
- Line 4 is `1 3 5 8`, the array after bubble sort.
- Line 5 is `3 2 1`. In `[2, 7, 2, 1, 7, 2]` the value 2 appears 3 times, 7 appears twice and 1 appears once.
- Line 6 is `false true false true`. Both duplicate checkers say no for `[5, 3, 8, 1]` and yes for `[5, 3, 8, 3]`. Python prints `True` and `False` with a capital letter.
- Try `nestedLoops(8)`. Doubling n from 4 to 8 makes the count jump from 16 to 64. That is four times as much, exactly what O(n²) predicts.

## 12. Time and Space Complexity

Here is every pattern from this doc with its time and its extra memory. **Space complexity** is the extra memory the code needs as n grows, counted the same way as time.

| Approach | Time | Space | Why |
|---|---|---|---|
| Single statements | O(1) | O(1) | A fixed number of steps |
| singleLoop, twoLoops | O(n) | O(1) | n or 2n turns, one counter |
| linearSearch | O(n) | O(1) | May check all n items |
| nestedLoops, triangleLoops, bubbleSort | O(n²) | O(1) | n × n or n(n − 1)/2 turns |
| hasDuplicateSlow | O(n²) | O(1) | Compares every pair once |
| tripleLoops | O(n³) | O(1) | n × n × n turns |
| halvingLoop, binarySearch | O(log n) | O(1) | The range halves each turn |
| countElements, hasDuplicateFast | O(n) | O(n) | n turns and the map or set holds up to n keys |
| countdown | O(n) | O(n) | n + 1 calls wait on the call stack |
| fib | O(2ⁿ) | O(n) | Up to about 2ⁿ calls, at most n deep |
| mergeSortWork | O(n log n) | O(log n) | log₂ n levels of n work, log₂ n deep |

Recursion uses space too. Every call that has not returned yet waits on the **call stack**, so the deepest chain of calls sets the space.

That is why `fib` uses only O(n) space and not O(2ⁿ). At most n calls are waiting at the same time.

A real merge sort also needs O(n) extra space for the merged arrays. `mergeSortWork` only counts steps, so it needs just the O(log n) stack.

## 13. Common Mistakes

These are the mistakes beginners make most often, each with its fix.

- **Counting lines instead of turns.** A loop body with 20 lines is still O(n) if nothing inside it loops. The fix is to count how many times the body runs, not how long it is.
- **Calling every nested loop O(n²).** An inner loop that always runs 3 times gives O(3n) = O(n). An inner loop that halves gives O(n log n). The fix is to count the inner turns before you multiply.
- **Forgetting that built in operations cost time.** `sorted(arr)` is O(n log n). `list.index(x)` and `x in list` are O(n). The fix is to know the cost of every library call you use and add it in.
- **Using one n for two different inputs.** A loop over an array of size n followed by a loop over an array of size m is O(n + m). Nesting them gives O(n × m), not O(n²). The fix is to give every independent input its own letter.
- **Thinking recursion is always slow or always fast.** Recursive binary search is O(log n) and a tree traversal is O(n). Plain Fibonacci is O(2ⁿ). The fix is to draw the call tree and add up the work.
- **Ignoring space and the worst case.** A set of n items costs O(n) memory. A lucky test input can also hide the slow path. The fix is to state both time and space for the worst case unless asked otherwise.

## 14. When To Use It

Work out the time complexity every time you write or read a solution. These signals tell you it really matters.

- The interviewer asks "what is the complexity?" or "can you do better?".
- The problem gives limits such as n ≤ 10⁵. Use them to pick the target complexity before you code.
- Your solution passes small tests but gets Time Limit Exceeded (TLE) on large ones.
- You have two ideas and must choose one.
- You see nested loops, a loop that halves, or a function that calls itself more than once.

### Reading the Input Limits

A typical judge runs about 10⁸ simple steps per second. This table turns the limit on n into the slowest complexity that usually passes in about one second. It is a rule of thumb, not an exact law.

| Limit on n | Complexity that fits | Typical idea |
|---|---|---|
| n ≤ 10 | O(n!) | Try every ordering |
| n ≤ 20 | O(2ⁿ) | Try every subset |
| n ≤ 500 | O(n³) | Three nested loops |
| n ≤ 5,000 | O(n²) | Two nested loops |
| n ≤ 10⁶ | O(n log n) | Sorting, binary search, heaps |
| n ≤ 10⁸ | O(n) | One pass, two pointers |
| Larger | O(log n) or O(1) | Math or binary search on the answer |

### Classic Problems to Practise On

- Contains Duplicate: an O(n²) pair check versus an O(n) set. This is the example from this doc.
- Two Sum: O(n²) pair check versus an O(n) hash map.
- Search in a sorted array: O(n) linear search versus O(log n) binary search.
- Fibonacci Number: O(2ⁿ) plain recursion versus O(n) when each answer is saved and reused.
- Sort an Array: O(n²) bubble sort versus O(n log n) merge sort.

## 15. Key Takeaways

- Time complexity measures how the number of steps grows with the input size n, not seconds.
- Count how many times the most repeated step runs. Keep the biggest term and drop constants, so 3n² + 5n + 2 is O(n²).
- Sequential loops add and nested loops multiply. Two loops in a row are O(n) and one inside another is O(n²).
- A loop that halves its range is O(log n). 16 needs 4 halvings and a million needs only 19.
- For recursion, draw the call tree and add up the work of every call. countdown is O(n), fib is O(2ⁿ) and merge sort is O(n log n).
- Analyse the worst case and include the cost of built in calls. State the space complexity too.
