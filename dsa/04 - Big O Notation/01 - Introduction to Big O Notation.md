# Introduction to Big O Notation

> Understand what Big O notation is and why it is important in algorithm analysis

Source: https://algorithmxlr8.io/dsa-topic/big-o-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/big-o-introduction-c0a1ec31958f01ff02db.mp4)

[![Video lesson](images/big-o-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/big-o-introduction-c0a1ec31958f01ff02db.mp4)

## Introduction

**Big O notation** is a short way to say how the work done by an algorithm grows when its input gets bigger.

Think of finding a word in a dictionary with a million pages. Reading every page from the start would take days. Opening the middle and cutting the book in half each time takes about 20 looks. Big O is the language that describes this difference.

Code that works on 10 values can time out on 1,000,000 values. In every interview you will be asked for the time and space complexity of your solution. The right Big O tells you whether your idea is fast enough before you run anything.

By the end of this doc you will be able to look at a piece of code and work out its Big O by hand.

![Finding one value in 1,000,000 sorted cells. Linear search needs up to 1,000,000 checks and grows like n. Binary search needs at most 20 checks and grows like log n.](images/big-o-introduction/01-overview-79a7fa69.png)

*Same task with two algorithms. One grows like n and the other like log n.*

## 1. The Problem It Solves

Here is a small task. Given the sorted array `arr = [1, 3, 5, 7, 9, 11]`, find the index of `target = 11`.

### The Naive Way to Compare Algorithms

**Linear search** checks the cells one by one from the left. It looks at 1, 3, 5, 7, 9 and finally 11. That is **6 checks**.

![Array 1, 3, 5, 7, 9, 11. Linear search checks indices 0 to 4 and finds 11 at index 5 after 6 checks.](images/big-o-introduction/02-linear-scan-9896e32c.png)

*Linear search looks at every cell until it finds 11. That takes 6 checks.*

**Binary search** uses the fact that the array is sorted. First it checks the middle cell, 5. Then it checks 9, the middle of the right half, and then 11. It needs only **3 checks**.

![Array 1, 3, 5, 7, 9, 11. Binary search checks index 2 (5) and then index 4 (9). It finds 11 at index 5 and skips the other cells.](images/big-o-introduction/03-binary-checks-6ca1a5d0.png)

*Binary search jumps to the middle each time. It needs only 3 checks.*

Which one is faster in general? The first idea is to time both with a stopwatch. That does not work well.

### Why Timing in Seconds Fails

- The same code runs faster on a new laptop than on an old server. So seconds depend on the machine.
- C++ runs faster than Python. So seconds also depend on the language.
- On 6 values both searches finish in a blink. A small test hides the real difference.
- Counting every single step by hand is slow. The exact count also depends on what you call a step.

What we really want to know is how the work **grows**. With 1,000,000 values linear search can need 1,000,000 checks. Binary search needs at most 20. We need a way to describe that growth without any machine or stopwatch.

## 2. The Core Idea

Count the work as a function of the input size, called **n**, and keep only the part that decides how fast it grows.

Say a function walks once over an array of n numbers. For each element it does 3 steps. It reads the element, compares it and updates a variable. It also does 2 steps outside the loop to set up and return. Its total is **3n + 2** steps.

| n | 3n + 2 | Change |
|---|---|---|
| 10 | 32 | start |
| 20 | 62 | about ×2 |
| 1,000 | 3,002 | about ×100 |
| 1,000,000 | 3,000,002 | about ×100,000 |

The +2 barely matters once n is large. The ×3 depends on the machine and on what we call one step. What never changes is the shape. Double n and the work doubles. So we drop both and write **O(n)**.

![3n + 2 steps. Drop the + 2 to get 3n, then drop the × 3 to get O(n).](images/big-o-introduction/04-core-idea-8388a984.png)

*Drop the constant parts and keep the growth. So 3n + 2 becomes O(n).*

> 💡 **Big O keeps only how fast the work grows as n grows.** Constants and smaller terms are dropped.

Why is this allowed? Big O is an **upper bound**. It is a ceiling that the work never goes above once n is big enough. In maths we say f(n) is O(g(n)) if some constant c makes f(n) ≤ c × g(n) for every n from some size onwards.

In our example 3n + 2 ≤ 5n for every n ≥ 1. At n = 1 both sides are 5. So 3n + 2 is O(n) with c = 5. A ceiling only cares about the shape of the curve. That is why the constants disappear.

Big O does not tell you the exact time. It is **machine independent**. On a fast laptop or on a slow server, an O(n) algorithm still doubles its work when n doubles.

## 3. Common Time Complexities

**Time complexity** is the Big O of the number of steps an algorithm takes. Here are the four fast ones you will meet most often. They go from fastest to slowest, and each one comes with a real function and its step count.

### Constant Time O(1)

An algorithm is O(1) when it does a fixed number of steps, no matter how big the input is. Checking whether a number is even takes one remainder and one comparison.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <utility>
using namespace std;

bool isEven(int n) {
    return n % 2 == 0;
}

int main() {
    cout << boolalpha << isEven(7) << "\n";
    cout << isEven(7000000) << "\n";
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static boolean isEven(int n) {
        return n % 2 == 0;
    }

    public static void main(String[] args) {
        System.out.println(isEven(7));
        System.out.println(isEven(7000000));
    }
}
```

**python**

```python
def is_even(n):
    return n % 2 == 0


if __name__ == "__main__":
    print(is_even(7))
    print(is_even(7000000))
```

**csharp**

```csharp
using System;

class Program
{
    static bool IsEven(int n)
    {
        return n % 2 == 0;
    }

    static void Main()
    {
        Console.WriteLine(IsEven(7));
        Console.WriteLine(IsEven(7000000));
    }
}
```

**go**

```go
package main

import "fmt"

func isEven(n int) bool {
	return n%2 == 0
}

func main() {
	fmt.Println(isEven(7))
	fmt.Println(isEven(7000000))
}
```

`isEven(7)` and `isEven(7000000)` do the same work. Reading `arr[i]` from an array and pushing onto a stack are O(1) too.

### Logarithmic Time O(log n)

An algorithm is O(log n) when every step cuts the problem in half. **log n** (base 2) answers one question. How many times can you halve n before only 1 is left? For n = 8 the answer is 3.

![8 cells halve to 4, then to 2 and then to 1 cell. That is three halvings.](images/big-o-introduction/05-halving-597e98a6.png)

*8 halves to 1 in 3 steps. So log₂ 8 = 3.*

Binary search is the classic example. `lo` and `hi` mark the part of the array that can still hold the target, and `mid` is its middle.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <utility>
using namespace std;

int binarySearch(vector<int>& arr, int target) {
    int lo = 0, hi = arr.size() - 1;
    while (lo <= hi) {
        int mid = lo + (hi - lo) / 2;
        if (arr[mid] == target) return mid;
        if (arr[mid] < target) lo = mid + 1;
        else hi = mid - 1;
    }
    return -1;
}

int main() {
    vector<int> arr = {1, 3, 5, 7, 9, 11};
    cout << binarySearch(arr, 11) << "\n";
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static int binarySearch(int[] arr, int target) {
        int lo = 0, hi = arr.length - 1;
        while (lo <= hi) {
            int mid = lo + (hi - lo) / 2;
            if (arr[mid] == target) return mid;
            if (arr[mid] < target) lo = mid + 1;
            else hi = mid - 1;
        }
        return -1;
    }

    public static void main(String[] args) {
        int[] arr = {1, 3, 5, 7, 9, 11};
        System.out.println(binarySearch(arr, 11));
    }
}
```

**python**

```python
def binary_search(arr, target):
    lo, hi = 0, len(arr) - 1
    while lo <= hi:
        mid = lo + (hi - lo) // 2
        if arr[mid] == target:
            return mid
        if arr[mid] < target:
            lo = mid + 1
        else:
            hi = mid - 1
    return -1


if __name__ == "__main__":
    arr = [1, 3, 5, 7, 9, 11]
    print(binary_search(arr, 11))
```

**csharp**

```csharp
using System;

class Program
{
    static int BinarySearch(int[] arr, int target)
    {
        int lo = 0, hi = arr.Length - 1;
        while (lo <= hi)
        {
            int mid = lo + (hi - lo) / 2;
            if (arr[mid] == target) return mid;
            if (arr[mid] < target) lo = mid + 1;
            else hi = mid - 1;
        }
        return -1;
    }

    static void Main()
    {
        int[] arr = { 1, 3, 5, 7, 9, 11 };
        Console.WriteLine(BinarySearch(arr, 11));
    }
}
```

**go**

```go
package main

import "fmt"

func binarySearch(arr []int, target int) int {
	lo, hi := 0, len(arr)-1
	for lo <= hi {
		mid := lo + (hi-lo)/2
		if arr[mid] == target {
			return mid
		}
		if arr[mid] < target {
			lo = mid + 1
		} else {
			hi = mid - 1
		}
	}
	return -1
}

func main() {
	arr := []int{1, 3, 5, 7, 9, 11}
	fmt.Println(binarySearch(arr, 11))
}
```

Each check throws away half of the cells that are left. The **worst case** is the input that needs the most work. In the worst case binary search makes ⌊log₂ n⌋ + 1 checks. That is the halvings plus one last check on the final cell. On `[1, 3, 5, 7, 9, 11]` it finds 11 in 3 checks and returns index 5.

| n | Worst case checks |
|---|---|
| 8 | 4 |
| 1,000 | 10 |
| 1,000,000 | 20 |
| 1,000,000,000 | 30 |

A billion values need only 30 checks. The work grows very slowly.

### Linear Time O(n)

An algorithm is O(n) when it touches each element a fixed number of times. Double the input and the work doubles. Finding the largest value must look at every element once, because any element it skips could be the largest.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <utility>
using namespace std;

int findMax(vector<int>& arr) {
    int maxVal = arr[0];
    for (int num : arr) {
        if (num > maxVal) maxVal = num;
    }
    return maxVal;
}

int main() {
    vector<int> arr = {3, 1, 4, 2};
    cout << findMax(arr) << "\n";
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static int findMax(int[] arr) {
        int maxVal = arr[0];
        for (int num : arr) {
            if (num > maxVal) maxVal = num;
        }
        return maxVal;
    }

    public static void main(String[] args) {
        int[] arr = {3, 1, 4, 2};
        System.out.println(findMax(arr));
    }
}
```

**python**

```python
def find_max(arr):
    max_val = arr[0]
    for num in arr:
        if num > max_val:
            max_val = num
    return max_val


if __name__ == "__main__":
    arr = [3, 1, 4, 2]
    print(find_max(arr))
```

**csharp**

```csharp
using System;

class Program
{
    static int FindMax(int[] arr)
    {
        int maxVal = arr[0];
        foreach (int num in arr)
        {
            if (num > maxVal) maxVal = num;
        }
        return maxVal;
    }

    static void Main()
    {
        int[] arr = { 3, 1, 4, 2 };
        Console.WriteLine(FindMax(arr));
    }
}
```

**go**

```go
package main

import "fmt"

func findMax(arr []int) int {
	maxVal := arr[0]
	for _, num := range arr {
		if num > maxVal {
			maxVal = num
		}
	}
	return maxVal
}

func main() {
	arr := []int{3, 1, 4, 2}
	fmt.Println(findMax(arr))
}
```

On `[3, 1, 4, 2]` it compares 4 values and returns 4. With 1,000,000 values it does 1,000,000 comparisons. Summing an array is O(n) too. So are the linear search from section 1 and a visit to every node of a tree.

### Linearithmic Time O(n log n)

O(n log n) is also called **linearithmic**. It appears when you split the input in half again and again (log n levels) and do O(n) work on each level. Merge sort is the classic example. `mergeSort` splits the range in half and sorts both halves. Then `merge` joins the two sorted halves.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <utility>
using namespace std;

void merge(vector<int>& arr, int lo, int mid, int hi) {
    vector<int> temp(hi - lo + 1);
    int i = lo, j = mid + 1, k = 0;
    while (i <= mid && j <= hi) {
        if (arr[i] <= arr[j]) temp[k++] = arr[i++];
        else temp[k++] = arr[j++];
    }
    while (i <= mid) temp[k++] = arr[i++];
    while (j <= hi) temp[k++] = arr[j++];
    for (k = 0; k < (int)temp.size(); k++) arr[lo + k] = temp[k];
}

void mergeSort(vector<int>& arr, int lo, int hi) {
    if (lo >= hi) return;
    int mid = lo + (hi - lo) / 2;
    mergeSort(arr, lo, mid);
    mergeSort(arr, mid + 1, hi);
    merge(arr, lo, mid, hi);
}

int main() {
    vector<int> arr = {5, 2, 4, 1};
    mergeSort(arr, 0, arr.size() - 1);
    for (int x : arr) cout << x << " ";
    cout << "\n";
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static void merge(int[] arr, int lo, int mid, int hi) {
        int[] temp = new int[hi - lo + 1];
        int i = lo, j = mid + 1, k = 0;
        while (i <= mid && j <= hi) {
            if (arr[i] <= arr[j]) temp[k++] = arr[i++];
            else temp[k++] = arr[j++];
        }
        while (i <= mid) temp[k++] = arr[i++];
        while (j <= hi) temp[k++] = arr[j++];
        for (k = 0; k < temp.length; k++) arr[lo + k] = temp[k];
    }

    static void mergeSort(int[] arr, int lo, int hi) {
        if (lo >= hi) return;
        int mid = lo + (hi - lo) / 2;
        mergeSort(arr, lo, mid);
        mergeSort(arr, mid + 1, hi);
        merge(arr, lo, mid, hi);
    }

    public static void main(String[] args) {
        int[] arr = {5, 2, 4, 1};
        mergeSort(arr, 0, arr.length - 1);
        System.out.println(Arrays.toString(arr));
    }
}
```

**python**

```python
def merge(arr, lo, mid, hi):
    temp = []
    i, j = lo, mid + 1
    while i <= mid and j <= hi:
        if arr[i] <= arr[j]:
            temp.append(arr[i])
            i += 1
        else:
            temp.append(arr[j])
            j += 1
    temp.extend(arr[i:mid + 1])
    temp.extend(arr[j:hi + 1])
    arr[lo:hi + 1] = temp


def merge_sort(arr, lo, hi):
    if lo >= hi:
        return
    mid = lo + (hi - lo) // 2
    merge_sort(arr, lo, mid)
    merge_sort(arr, mid + 1, hi)
    merge(arr, lo, mid, hi)


if __name__ == "__main__":
    arr = [5, 2, 4, 1]
    merge_sort(arr, 0, len(arr) - 1)
    print(arr)
```

**csharp**

```csharp
using System;

class Program
{
    static void Merge(int[] arr, int lo, int mid, int hi)
    {
        int[] temp = new int[hi - lo + 1];
        int i = lo, j = mid + 1, k = 0;
        while (i <= mid && j <= hi)
        {
            if (arr[i] <= arr[j]) temp[k++] = arr[i++];
            else temp[k++] = arr[j++];
        }
        while (i <= mid) temp[k++] = arr[i++];
        while (j <= hi) temp[k++] = arr[j++];
        for (k = 0; k < temp.Length; k++) arr[lo + k] = temp[k];
    }

    static void MergeSort(int[] arr, int lo, int hi)
    {
        if (lo >= hi) return;
        int mid = lo + (hi - lo) / 2;
        MergeSort(arr, lo, mid);
        MergeSort(arr, mid + 1, hi);
        Merge(arr, lo, mid, hi);
    }

    static void Main()
    {
        int[] arr = { 5, 2, 4, 1 };
        MergeSort(arr, 0, arr.Length - 1);
        Console.WriteLine(string.Join(" ", arr));
    }
}
```

**go**

```go
package main

import "fmt"

func merge(arr []int, lo, mid, hi int) {
	temp := make([]int, 0, hi-lo+1)
	i, j := lo, mid+1
	for i <= mid && j <= hi {
		if arr[i] <= arr[j] {
			temp = append(temp, arr[i])
			i++
		} else {
			temp = append(temp, arr[j])
			j++
		}
	}
	temp = append(temp, arr[i:mid+1]...)
	temp = append(temp, arr[j:hi+1]...)
	copy(arr[lo:], temp)
}

func mergeSort(arr []int, lo, hi int) {
	if lo >= hi {
		return
	}
	mid := lo + (hi-lo)/2
	mergeSort(arr, lo, mid)
	mergeSort(arr, mid+1, hi)
	merge(arr, lo, mid, hi)
}

func main() {
	arr := []int{5, 2, 4, 1}
	mergeSort(arr, 0, len(arr)-1)
	fmt.Println(arr)
}
```

![Merge sort on 5, 2, 4, 1. It splits into 5, 2 and 4, 1 and then into single values. It merges them into 2, 5 and 1, 4 and finally into 1, 2, 4, 5.](images/big-o-introduction/06-merge-levels-2956c029.png)

*There are 2 levels of splitting. Every merge level touches all 4 values.*

For `[5, 2, 4, 1]` there are log₂ 4 = 2 merge levels. The first level merges into 2, 5 and 1, 4 and moves 4 values. The second level gives 1, 2, 4, 5 and also moves 4 values. That is 2 × 4 = 8 moves, which is n × log n.

O(n log n) is the best a sorting algorithm can do when it only compares values. That is why the sort built into most languages runs in O(n log n).

## 4. Slower Time Complexities

The next three grow fast. They are fine for small inputs but too slow for large ones. So you must learn to spot them.

### Quadratic Time O(n²)

An algorithm is O(n²) when it has a loop over n inside another loop over n. It works on every pair of elements. Bubble sort compares neighbours and swaps them when they are in the wrong order.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <utility>
using namespace std;

void bubbleSort(vector<int>& arr) {
    int n = arr.size();
    for (int i = 0; i < n - 1; i++) {
        for (int j = 0; j < n - i - 1; j++) {
            if (arr[j] > arr[j + 1]) {
                swap(arr[j], arr[j + 1]);
            }
        }
    }
}

int main() {
    vector<int> arr = {5, 2, 4, 1};
    bubbleSort(arr);
    for (int x : arr) cout << x << " ";
    cout << "\n";
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static void bubbleSort(int[] arr) {
        int n = arr.length;
        for (int i = 0; i < n - 1; i++) {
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
        int[] arr = {5, 2, 4, 1};
        bubbleSort(arr);
        System.out.println(Arrays.toString(arr));
    }
}
```

**python**

```python
def bubble_sort(arr):
    n = len(arr)
    for i in range(n - 1):
        for j in range(n - i - 1):
            if arr[j] > arr[j + 1]:
                arr[j], arr[j + 1] = arr[j + 1], arr[j]


if __name__ == "__main__":
    arr = [5, 2, 4, 1]
    bubble_sort(arr)
    print(arr)
```

**csharp**

```csharp
using System;

class Program
{
    static void BubbleSort(int[] arr)
    {
        int n = arr.Length;
        for (int i = 0; i < n - 1; i++)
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
        int[] arr = { 5, 2, 4, 1 };
        BubbleSort(arr);
        Console.WriteLine(string.Join(" ", arr));
    }
}
```

**go**

```go
package main

import "fmt"

func bubbleSort(arr []int) {
	n := len(arr)
	for i := 0; i < n-1; i++ {
		for j := 0; j < n-i-1; j++ {
			if arr[j] > arr[j+1] {
				arr[j], arr[j+1] = arr[j+1], arr[j]
			}
		}
	}
}

func main() {
	arr := []int{5, 2, 4, 1}
	bubbleSort(arr)
	fmt.Println(arr)
}
```

The outer loop runs n − 1 times. In round `i` the inner loop makes n − i − 1 comparisons. The total is (n − 1) + (n − 2) + ... + 1 = n(n − 1) / 2. This grows like n², so bubble sort is O(n²). On `[5, 2, 4, 1]` that is 3 + 2 + 1 = 6 comparisons. The result is 1, 2, 4, 5.

| n | Comparisons n(n − 1) / 2 |
|---|---|
| 4 | 6 |
| 1,000 | 499,500 |
| 10,000 | 49,995,000 |

Ten times more values means about a hundred times more work. In interviews you will often be asked to bring an O(n²) idea down to O(n log n) or O(n).

### Exponential Time O(2ⁿ)

Exponential time appears when each call makes two more calls. The work roughly doubles every time n grows by 1. It is the opposite of binary search. Instead of halving the work at each step, you double it. The plain recursive Fibonacci is the classic example.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <utility>
using namespace std;

int fibonacci(int n) {
    if (n <= 1) return n;
    return fibonacci(n - 1) + fibonacci(n - 2);
}

int main() {
    cout << fibonacci(10) << "\n";
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static int fibonacci(int n) {
        if (n <= 1) return n;
        return fibonacci(n - 1) + fibonacci(n - 2);
    }

    public static void main(String[] args) {
        System.out.println(fibonacci(10));
    }
}
```

**python**

```python
def fibonacci(n):
    if n <= 1:
        return n
    return fibonacci(n - 1) + fibonacci(n - 2)


if __name__ == "__main__":
    print(fibonacci(10))
```

**csharp**

```csharp
using System;

class Program
{
    static int Fibonacci(int n)
    {
        if (n <= 1) return n;
        return Fibonacci(n - 1) + Fibonacci(n - 2);
    }

    static void Main()
    {
        Console.WriteLine(Fibonacci(10));
    }
}
```

**go**

```go
package main

import "fmt"

func fibonacci(n int) int {
	if n <= 1 {
		return n
	}
	return fibonacci(n-1) + fibonacci(n-2)
}

func main() {
	fmt.Println(fibonacci(10))
}
```

![Call tree of fib(4). It calls fib(3) and fib(2). Then fib(3) calls fib(2) and fib(1). Each fib(2) calls fib(1) and fib(0), so fib(2) appears twice.](images/big-o-introduction/07-fib-tree-66590d3a.png)

*fib(4) makes 9 calls and computes fib(2) twice.*

`fibonacci(4)` makes 9 calls in total. The red `fib(2)` work is done twice. Each level of the tree can have up to twice as many calls as the level above. So 2ⁿ is a safe upper bound.

| n | Real number of calls | Upper bound 2ⁿ |
|---|---|---|
| 10 | 177 | 1,024 |
| 20 | 21,891 | 1,048,576 |
| 30 | 2,692,537 | 1,073,741,824 |

The real count grows about 1.6 times per step. So it stays below 2ⁿ, but it still explodes. Each +10 on n multiplies the calls by about 123. `fibonacci(10)` returns 55 after 177 calls. Saving each answer the first time is called **memoization**. It is the start of dynamic programming, and it brings the time down to O(n).

### Factorial Time O(n!)

**n!** (n factorial) is n × (n − 1) × ... × 1. An algorithm is O(n!) when it tries every order of n elements. Each order is called a **permutation**. The first slot has n choices and the next slot has n − 1. It goes on like this down to 1.

![Slot 1 has 3 choices and slot 2 has 2 choices. Slot 3 has 1 choice. So there are 3! = 6 orders.](images/big-o-introduction/08-permutations-1a31fcce.png)

*3 × 2 × 1 = 6 orders of three values.*

`permute` puts each remaining value into position `start` with a swap. It fills the rest by recursion and then swaps back to undo the change.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <utility>
using namespace std;

void permute(vector<int>& arr, int start) {
    if (start == (int)arr.size()) {
        for (int x : arr) cout << x << " ";
        cout << "\n";
        return;
    }
    for (int i = start; i < (int)arr.size(); i++) {
        swap(arr[start], arr[i]);
        permute(arr, start + 1);
        swap(arr[start], arr[i]);
    }
}

int main() {
    vector<int> arr = {1, 2, 3};
    permute(arr, 0);
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static void permute(int[] arr, int start) {
        if (start == arr.length) {
            for (int x : arr) System.out.print(x + " ");
            System.out.println();
            return;
        }
        for (int i = start; i < arr.length; i++) {
            int temp = arr[start]; arr[start] = arr[i]; arr[i] = temp;
            permute(arr, start + 1);
            temp = arr[start]; arr[start] = arr[i]; arr[i] = temp;
        }
    }

    public static void main(String[] args) {
        int[] arr = {1, 2, 3};
        permute(arr, 0);
    }
}
```

**python**

```python
def permute(arr, start):
    if start == len(arr):
        print(*arr)
        return
    for i in range(start, len(arr)):
        arr[start], arr[i] = arr[i], arr[start]
        permute(arr, start + 1)
        arr[start], arr[i] = arr[i], arr[start]


if __name__ == "__main__":
    arr = [1, 2, 3]
    permute(arr, 0)
```

**csharp**

```csharp
using System;

class Program
{
    static void Permute(int[] arr, int start)
    {
        if (start == arr.Length)
        {
            Console.WriteLine(string.Join(" ", arr));
            return;
        }
        for (int i = start; i < arr.Length; i++)
        {
            (arr[start], arr[i]) = (arr[i], arr[start]);
            Permute(arr, start + 1);
            (arr[start], arr[i]) = (arr[i], arr[start]);
        }
    }

    static void Main()
    {
        int[] arr = { 1, 2, 3 };
        Permute(arr, 0);
    }
}
```

**go**

```go
package main

import "fmt"

func permute(arr []int, start int) {
	if start == len(arr) {
		for _, x := range arr {
			fmt.Print(x, " ")
		}
		fmt.Println()
		return
	}
	for i := start; i < len(arr); i++ {
		arr[start], arr[i] = arr[i], arr[start]
		permute(arr, start+1)
		arr[start], arr[i] = arr[i], arr[start]
	}
}

func main() {
	arr := []int{1, 2, 3}
	permute(arr, 0)
}
```

On `[1, 2, 3]` it prints 6 orders: 1 2 3, 1 3 2, 2 1 3, 2 3 1, 3 2 1, 3 1 2. Printing each order also costs n steps. So the full work is O(n × n!). We usually still call it factorial time.

| n | n! |
|---|---|
| 3 | 6 |
| 5 | 120 |
| 10 | 3,628,800 |
| 15 | 1,307,674,368,000 |

### All Seven Side by Side

Here is the work for n = 16, which is still a small input. Look how far apart the classes already are.

| Big O | Name | Steps at n = 16 |
|---|---|---|
| O(1) | Constant | 1 |
| O(log n) | Logarithmic | 4 |
| O(n) | Linear | 16 |
| O(n log n) | Linearithmic | 64 |
| O(n²) | Quadratic | 256 |
| O(2ⁿ) | Exponential | 65,536 |
| O(n!) | Factorial | 20,922,789,888,000 |

> **Note:** Use O(2ⁿ) and O(n!) only when n is tiny. That means about 20 or less for 2ⁿ and about 10 or less for n!.

## 5. Space Complexity

**Space complexity** is the Big O of the extra memory an algorithm uses on top of its input. A solution can be fast and still use too much memory. That is why interviewers ask for both.

Extra memory comes from three places:

- New data structures such as arrays, hash maps, stacks and queues.
- The **call stack**. Every call keeps a **frame** (its own local variables) in memory until it returns.
- Temporary buffers such as the `temp` array in `merge`.

### Constant Space O(1)

Only a fixed number of variables is used, however long the input is. In Python the function is called `total_sum` because `sum` would hide Python's built in `sum`.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <utility>
using namespace std;

int sum(vector<int>& arr) {
    int total = 0;
    for (int num : arr) total += num;
    return total;
}

int main() {
    vector<int> arr = {3, 1, 4, 2};
    cout << sum(arr) << "\n";
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static int sum(int[] arr) {
        int total = 0;
        for (int num : arr) total += num;
        return total;
    }

    public static void main(String[] args) {
        int[] arr = {3, 1, 4, 2};
        System.out.println(sum(arr));
    }
}
```

**python**

```python
def total_sum(arr):
    total = 0
    for num in arr:
        total += num
    return total


if __name__ == "__main__":
    arr = [3, 1, 4, 2]
    print(total_sum(arr))
```

**csharp**

```csharp
using System;

class Program
{
    static int Sum(int[] arr)
    {
        int total = 0;
        foreach (int num in arr) total += num;
        return total;
    }

    static void Main()
    {
        int[] arr = { 3, 1, 4, 2 };
        Console.WriteLine(Sum(arr));
    }
}
```

**go**

```go
package main

import "fmt"

func sum(arr []int) int {
	total := 0
	for _, num := range arr {
		total += num
	}
	return total
}

func main() {
	arr := []int{3, 1, 4, 2}
	fmt.Println(sum(arr))
}
```

`sum` keeps only `total` and the current `num`. On `[3, 1, 4, 2]` it returns 10. A million values would need no more memory than that.

### Linear Space O(n)

A new structure grows with the input. Copying an array of n values makes a second array of n values.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <utility>
using namespace std;

vector<int> copyArray(vector<int>& arr) {
    vector<int> copy(arr.size());
    for (size_t i = 0; i < arr.size(); i++) copy[i] = arr[i];
    return copy;
}

int main() {
    vector<int> arr = {3, 1, 4, 2};
    vector<int> result = copyArray(arr);
    for (int x : result) cout << x << " ";
    cout << "\n";
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static int[] copyArray(int[] arr) {
        int[] copy = new int[arr.length];
        for (int i = 0; i < arr.length; i++) copy[i] = arr[i];
        return copy;
    }

    public static void main(String[] args) {
        int[] arr = {3, 1, 4, 2};
        System.out.println(Arrays.toString(copyArray(arr)));
    }
}
```

**python**

```python
def copy_array(arr):
    copy = [0] * len(arr)
    for i in range(len(arr)):
        copy[i] = arr[i]
    return copy


if __name__ == "__main__":
    arr = [3, 1, 4, 2]
    print(copy_array(arr))
```

**csharp**

```csharp
using System;

class Program
{
    static int[] CopyArray(int[] arr)
    {
        int[] copy = new int[arr.Length];
        for (int i = 0; i < arr.Length; i++) copy[i] = arr[i];
        return copy;
    }

    static void Main()
    {
        int[] arr = { 3, 1, 4, 2 };
        Console.WriteLine(string.Join(" ", CopyArray(arr)));
    }
}
```

**go**

```go
package main

import "fmt"

func copyArray(arr []int) []int {
	cp := make([]int, len(arr))
	for i := 0; i < len(arr); i++ {
		cp[i] = arr[i]
	}
	return cp
}

func main() {
	arr := []int{3, 1, 4, 2}
	fmt.Println(copyArray(arr))
}
```

### Quadratic Space O(n²)

A full n × n grid takes O(n²) space. An adjacency matrix for a graph with n nodes is one example. A graph with 1,000 nodes needs 1,000,000 cells.

### Space Used by Recursion

A recursive function uses memory even when it creates no arrays. The space is the deepest chain of calls that are open at the same time, not the total number of calls.

![Call stack for fib(4) with the frames fib(4) down to fib(1) open together. There are at most 4 frames, so depth n gives O(n) space.](images/big-o-introduction/09-call-stack-18fc92fe.png)

*fib(4) makes 9 calls, but at most 4 frames are open at once.*

`fibonacci(n)` makes O(2ⁿ) calls but uses only O(n) space. The deepest chain is fib(n) then fib(n − 1) and so on down to fib(1). In the same way a **depth first search** (DFS) on a tree uses O(h) space, where h is the height of the tree. That is O(log n) for a balanced tree and O(n) for a tree that is one long chain.

> 💡 **Time counts every call. Space counts only the calls open at the same time.**

## 6. Rules for Calculating Big O

To find the Big O of any code, split it into blocks and find each block's cost. Then combine the costs with these four rules.

### Rule 1. Add Blocks in a Row

If one block runs after another, add their costs. `sequentialSteps` has an O(n) loop and then an O(n²) double loop.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <utility>
using namespace std;

int sequentialSteps(int n) {
    int steps = 0;
    for (int i = 0; i < n; i++) {
        steps++;
    }
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n; j++) {
            steps++;
        }
    }
    return steps;
}

int main() {
    cout << sequentialSteps(4) << "\n";
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static int sequentialSteps(int n) {
        int steps = 0;
        for (int i = 0; i < n; i++) {
            steps++;
        }
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n; j++) {
                steps++;
            }
        }
        return steps;
    }

    public static void main(String[] args) {
        System.out.println(sequentialSteps(4));
    }
}
```

**python**

```python
def sequential_steps(n):
    steps = 0
    for i in range(n):
        steps += 1
    for i in range(n):
        for j in range(n):
            steps += 1
    return steps


if __name__ == "__main__":
    print(sequential_steps(4))
```

**csharp**

```csharp
using System;

class Program
{
    static int SequentialSteps(int n)
    {
        int steps = 0;
        for (int i = 0; i < n; i++)
        {
            steps++;
        }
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
        Console.WriteLine(SequentialSteps(4));
    }
}
```

**go**

```go
package main

import "fmt"

func sequentialSteps(n int) int {
	steps := 0
	for i := 0; i < n; i++ {
		steps++
	}
	for i := 0; i < n; i++ {
		for j := 0; j < n; j++ {
			steps++
		}
	}
	return steps
}

func main() {
	fmt.Println(sequentialSteps(4))
}
```

For n = 4 it counts 4 + 16 = 20 steps. The total is O(n) + O(n²) = O(n²) after Rule 4.

### Rule 2. Multiply Nested Blocks

If a loop sits inside another loop, multiply their costs. The inner loop runs fully once for every pass of the outer loop.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <utility>
using namespace std;

int nestedSteps(int n, int m) {
    int steps = 0;
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < m; j++) {
            steps++;
        }
    }
    return steps;
}

int main() {
    cout << nestedSteps(3, 4) << "\n";
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static int nestedSteps(int n, int m) {
        int steps = 0;
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < m; j++) {
                steps++;
            }
        }
        return steps;
    }

    public static void main(String[] args) {
        System.out.println(nestedSteps(3, 4));
    }
}
```

**python**

```python
def nested_steps(n, m):
    steps = 0
    for i in range(n):
        for j in range(m):
            steps += 1
    return steps


if __name__ == "__main__":
    print(nested_steps(3, 4))
```

**csharp**

```csharp
using System;

class Program
{
    static int NestedSteps(int n, int m)
    {
        int steps = 0;
        for (int i = 0; i < n; i++)
        {
            for (int j = 0; j < m; j++)
            {
                steps++;
            }
        }
        return steps;
    }

    static void Main()
    {
        Console.WriteLine(NestedSteps(3, 4));
    }
}
```

**go**

```go
package main

import "fmt"

func nestedSteps(n, m int) int {
	steps := 0
	for i := 0; i < n; i++ {
		for j := 0; j < m; j++ {
			steps++
		}
	}
	return steps
}

func main() {
	fmt.Println(nestedSteps(3, 4))
}
```

For n = 3 and m = 4 it counts 3 × 4 = 12 steps. So it is O(n × m). Use two letters when the two sizes come from different inputs. Write O(n²) only when both loops run over the same n.

![Decision chart that asks if one loop is inside the other. No means add. O(n) + O(n²) keeps the biggest term, O(n²). Yes means multiply. O(n) × O(m) gives O(n × m).](images/big-o-introduction/10-rules-bd7074f2.png)

*Blocks in a row are added and nested blocks are multiplied.*

### Rule 3. Drop Constant Factors

Constants change the exact count but not the growth. So remove them.

| Count | Big O | Why |
|---|---|---|
| 2n | O(n) | ×2 is a constant |
| 500 | O(1) | a fixed count |
| 3n² | O(n²) | ×3 is a constant |

### Rule 4. Drop Lower Order Terms

Keep only the term that grows fastest. At n = 1,000 the value of n² + n is 1,001,000. The n part is less than 0.1% of it.

| Count | Big O | Fastest term |
|---|---|---|
| n² + n | O(n²) | n² |
| n³ + n² | O(n³) | n³ |
| 2ⁿ + n¹⁰⁰ | O(2ⁿ) | 2ⁿ once n is large enough |

> 💡 **Add blocks in a row, multiply nested blocks, then drop constants and smaller terms.**

## 7. Step by Step Example

Let us use the rules on a new function. `hasDuplicate` returns true if any value appears twice. It compares every pair `(i, j)` with `j > i` exactly once.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <utility>
using namespace std;

bool hasDuplicate(vector<int>& arr) {
    int n = arr.size();
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            if (arr[i] == arr[j]) return true;
        }
    }
    return false;
}

int main() {
    vector<int> arr = {3, 1, 4, 2};
    vector<int> other = {4, 2, 7, 2};
    cout << boolalpha << hasDuplicate(arr) << "\n";
    cout << hasDuplicate(other) << "\n";
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static boolean hasDuplicate(int[] arr) {
        int n = arr.length;
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                if (arr[i] == arr[j]) return true;
            }
        }
        return false;
    }

    public static void main(String[] args) {
        int[] arr = {3, 1, 4, 2};
        int[] other = {4, 2, 7, 2};
        System.out.println(hasDuplicate(arr));
        System.out.println(hasDuplicate(other));
    }
}
```

**python**

```python
def has_duplicate(arr):
    n = len(arr)
    for i in range(n):
        for j in range(i + 1, n):
            if arr[i] == arr[j]:
                return True
    return False


if __name__ == "__main__":
    arr = [3, 1, 4, 2]
    other = [4, 2, 7, 2]
    print(has_duplicate(arr))
    print(has_duplicate(other))
```

**csharp**

```csharp
using System;

class Program
{
    static bool HasDuplicate(int[] arr)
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

    static void Main()
    {
        int[] arr = { 3, 1, 4, 2 };
        int[] other = { 4, 2, 7, 2 };
        Console.WriteLine(HasDuplicate(arr));
        Console.WriteLine(HasDuplicate(other));
    }
}
```

**go**

```go
package main

import "fmt"

func hasDuplicate(arr []int) bool {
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

func main() {
	arr := []int{3, 1, 4, 2}
	other := []int{4, 2, 7, 2}
	fmt.Println(hasDuplicate(arr))
	fmt.Println(hasDuplicate(other))
}
```

We run it on `arr = [3, 1, 4, 2]`, so n = 4. No value repeats. So it never returns early, and this is its worst case. Let us count the comparisons.

### Round with i = 0

`j` goes from 1 to 3. Compare 3 with 1, 3 with 4 and 3 with 2. None are equal. That is 3 comparisons, and the total is 3.

![i at index 0 (value 3). j compares it with indices 1 to 3: 3 vs 1, 3 vs 4 and 3 vs 2. That is 3 compares and the total is 3.](images/big-o-introduction/11-dry-i0-0eea7dc5.png)

*Round i = 0 makes three comparisons.*

### Round with i = 1

`j` goes from 2 to 3. Compare 1 with 4 and 1 with 2. That is 2 comparisons, and the total is 5.

![Index 0 is done and i is at index 1 (value 1). j compares it with indices 2 and 3: 1 vs 4 and 1 vs 2. The total is 5.](images/big-o-introduction/12-dry-i1-0fb16ae9.png)

*Round i = 1 makes two comparisons.*

### Round with i = 2

Here `j` is only 3. Compare 4 with 2. That is 1 comparison, and the total is 6.

![Indices 0 and 1 are done and i is at index 2 (value 4). j compares it with index 3: 4 vs 2. The total is 6.](images/big-o-introduction/13-dry-i2-e79ad6a9.png)

*Round i = 2 makes one comparison.*

### Round with i = 3

`j` would start at 4, which is past the end. So there are no comparisons. The function returns false after **6 comparisons**.

| Step | i | Pairs compared | Comparisons | Total |
|---|---|---|---|---|
| 1 | 0 | 3 vs 1, 3 vs 4, 3 vs 2 | 3 | 3 |
| 2 | 1 | 1 vs 4, 1 vs 2 | 2 | 5 |
| 3 | 2 | 4 vs 2 | 1 | 6 |
| 4 | 3 | none | 0 | 6 |

### From the Count to Big O

The rounds give 3 + 2 + 1 = 6. For any n the total is (n − 1) + ... + 1 = n(n − 1) / 2 = n²/2 − n/2. Drop the ½ (Rule 3) and the − n/2 (Rule 4) and you get **O(n²)**.

Check it by doubling n. If the work grows like n², doubling n should make it about 4 times bigger.

![n = 4 gives 6 compares. n = 8 gives 28 compares and n = 16 gives 120 compares.](images/big-o-introduction/14-doubling-aacbaad3.png)

*Each time n doubles, the comparisons grow about 4 times.*

28 / 6 is about 4.7 and 120 / 28 is about 4.3. The ratio gets closer to 4 as n grows. That is the fingerprint of O(n²).

> **Note:** On `[4, 2, 7, 2]` the function finds 2 and 2 after 5 comparisons and returns true early. Big O is usually given for the worst case because that is a guarantee for every input.

## 8. Time and Space Complexity

Here is every function from this doc with its time and space. n is the length of the array, or the number itself for `fibonacci`.

| Function | Time | Space | Why |
|---|---|---|---|
| isEven | O(1) | O(1) | One remainder and one compare |
| binarySearch | O(log n) | O(1) | Halves the range each check |
| findMax, sum | O(n) | O(1) | One pass and a few variables |
| copyArray | O(n) | O(n) | Builds a new array of n values |
| mergeSort | O(n log n) | O(n) | log n levels with an O(n) merge each, plus the temp array |
| bubbleSort, hasDuplicate | O(n²) | O(1) | Two nested loops over n |
| fibonacci | O(2ⁿ) | O(n) | Two calls per call and stack depth n |
| permute | O(n × n!) | O(n) | n! orders with n steps to print each, depth n |

Time and space are separate. `fibonacci` is slow in time but light in space. `copyArray` is fast but needs a second array.

`mergeSort` also keeps O(log n) frames on the call stack. The O(n) `temp` array is bigger, so its space is O(n).

## 9. Common Mistakes

These are the mistakes beginners make most often with Big O.

- **Thinking Big O gives the time in seconds.** It only gives the growth. Fix: say what happens to the work when n doubles.
- **Keeping constants and small terms.** Writing O(2n + 5) is not wrong in maths but it is not the answer anyone wants. Fix: drop them and write O(n).
- **Calling every double loop O(n²).** Two loops one after another are O(n + n) = O(n). Nested loops over different inputs are O(n × m). Fix: add the costs of blocks in a row and multiply only for nested ones.
- **Counting the loop and forgetting the work inside.** A loop of n steps that calls an O(n) function or slices a list each time is O(n²). Fix: multiply by the cost of the body.
- **Forgetting the call stack in space.** Recursion uses memory even with no arrays. Fix: count the deepest chain of open calls.
- **Adding the call count to space.** `fibonacci` makes O(2ⁿ) calls but needs only O(n) space. Fix: space counts only the calls open at the same time.

## 10. When To Use It

You use Big O in every problem twice. Before coding it checks that your idea is fast enough. After coding it is how you state the time and space of your answer.

Look for these signals in the problem statement:

- The **constraints** line, such as 1 ≤ n ≤ 100,000. It tells you how slow your solution is allowed to be.
- Words like **efficient**, **optimal** or **in O(n) time**. They mean the interviewer has a target complexity in mind.
- A follow up such as **can you do better?** It usually means your current answer is one class too slow.
- Limits on memory or the words **in place**. They ask for O(1) extra space.

A typical judge runs roughly 10⁸ simple steps per second. Put n into your Big O and keep the result under that. This chart gives the usual targets.

![Decision chart. If n ≤ 20 even O(2ⁿ) can pass. Else if n ≤ 5,000 O(n²) is fine. Else if n ≤ 1,000,000 aim for O(n log n). Otherwise aim for O(n) or O(log n).](images/big-o-introduction/15-when-to-use-5da6fbd9.png)

*Read the constraint on n first. Then pick an approach that fits.*

| Largest n | Fits | Steps at that n |
|---|---|---|
| about 10 | O(n!) | 10! = 3,628,800 |
| about 20 | O(2ⁿ) | 2²⁰ = 1,048,576 |
| about 5,000 | O(n²) | 25,000,000 |
| about 1,000,000 | O(n log n) | about 20,000,000 |
| above 1,000,000 | O(n) or O(log n) | n or fewer |

### Classic Problems

- Two Sum (LeetCode 1). The O(n²) pair check becomes O(n) with a hash map.
- Contains Duplicate (LeetCode 217). `hasDuplicate` above is O(n²) and a hash set makes it O(n).
- Binary Search (LeetCode 704). It is the O(log n) search from this doc.
- Fibonacci Number (LeetCode 509). Plain recursion is O(2ⁿ) and memoization makes it O(n).
- Sort an Array (LeetCode 912). It needs an O(n log n) sort such as merge sort.

## 11. Key Takeaways

- Big O describes how the work of an algorithm grows as the input size n grows. It is not the time in seconds.
- It is an upper bound. Drop constant factors and lower order terms, so 3n + 2 becomes O(n).
- From fastest to slowest: O(1) → O(log n) → O(n) → O(n log n) → O(n²) → O(2ⁿ) → O(n!).
- Add the costs of blocks in a row and multiply the costs of nested blocks.
- Space complexity counts extra memory, including the deepest chain of recursive calls.
- We usually quote the worst case. A quick doubling test (×2, ×4, ...) confirms the class.
- Use the constraint on n to pick the complexity your solution must reach before you write code.
