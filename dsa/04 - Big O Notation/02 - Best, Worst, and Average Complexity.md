# Best, Worst, and Average Complexity

> Learn different complexity cases and how they impact algorithm performance

Source: https://algorithmxlr8.io/dsa-topic/best-worst-average-complexity

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/best-worst-average-complexity-7b85291ccbff5ae5d405.mp4)

[![Video lesson](images/best-worst-average-complexity/video-poster.webp)](https://media.algorithmxlr8.io/dsa/best-worst-average-complexity-7b85291ccbff5ae5d405.mp4)

## Introduction

**Best case**, **worst case** and **average case** describe how many steps an algorithm takes on its luckiest input, its unluckiest input and a typical input. All three use inputs of the same size.

Think of losing your phone in a house with 10 rooms. If you search room by room and you are lucky, the phone is in room 1. If you are unlucky, it is in room 10. If every room is equally likely, you need 5.5 rooms on average: (1 + 2 + ... + 10) ÷ 10 = 55 ÷ 10 = 5.5.

Interviewers ask "what is the time complexity?" for almost every solution, and they usually mean the worst case. Knowing the three cases and the symbols **O**, **Ω** and **Θ** lets you give a precise answer instead of a guess.

By the end you will be able to tell which case a question is about and write its growth with the right symbol. We will work it all out by hand on linear search and binary search.

![Phone lost in one of 10 rooms: best case room 1 after 1 room, average case 5.5 rooms, worst case room 10 after 10 rooms](images/best-worst-average-complexity/01-overview-e09d8fd3.png)

*The same search can take 1, 5.5 or 10 rooms depending on where the phone is.*

## 1. The Problem It Solves

Here is the example we will use. Given `arr = [3, 9, 1, 7]`, find the index of a `target` with **linear search**: look at the cells one by one from the left until you find it.

We measure speed in **checks**. One check means comparing the target with one cell, `arr[i] == target`. The **input size** **n** is the number of cells. Here n = 4.

### The Naive Way

The first idea is to run the search once and say "it takes this many checks". Try it with two targets on the same array.

| Target | Cells checked | Checks |
|---|---|---|
| 3 | 3 | 1 |
| 7 | 3, 9, 1, 7 | 4 |
| 5 (not there) | 3, 9, 1, 7 | 4 |

![Array 3, 9, 1, 7: target 3 is found at check 1, target 7 at check 4 after checking 9 and 1 on the way](images/best-worst-average-complexity/02-same-size-520c842c.png)

*Same array, same n = 4, yet 1 check or 4 checks.*

### Why one number is not enough

The array did not change and n did not change, yet the cost went from 1 check to 4. Only the **arrangement** of the input made the difference. In other words, it was where the target sits.

So "linear search takes 1 check" is true for one input and false for another. For n = 1,000,000 the gap is 1 check against 1,000,000 checks. We need a clear way to say which input we are talking about.

## 2. The Core Idea

Fix the input size n. Now look at **every possible input of that size** and count the checks for each one. You get many numbers, not one.

We summarise them with three values. The **best case** is the fewest steps over all inputs of size n. The **worst case** is the most steps. The **average case** is the expected number of steps when the inputs follow a stated pattern, for example "the target is equally likely to be in any cell".

![All inputs of size n split into three summaries: fewest steps is the best case, expected steps is the average case, most steps is the worst case](images/best-worst-average-complexity/03-core-idea-8f70c169.png)

*For one fixed n: fewest, expected and most steps.*

> 💡 **For a fixed input size n: best case = fewest steps, worst case = most steps, average case = expected steps over the inputs.**

Why does this work? Every input of size n costs somewhere between the best and the worst case, so these two values box in every possible run. The worst case is a **guarantee**: no input of that size can be slower.

The average case tells you what to expect in normal use. It is only as true as its assumption about the inputs, so always say what the assumption is.

> **Note:** The best case is about the arrangement of the input, not about a small n. "The best case is an array of 1 element" is wrong. Here n is fixed, and the question is which input of that size is the luckiest.

## 3. The Three Notations

Cases tell us *which input* we look at. The symbols O, Ω and Θ tell us *how fast a step count grows* as n grows. Let **f(n)** be the real number of steps for size n, and **g(n)** a simple function such as n or log n.

### Big O as a ceiling

**f(n) is O(g(n))** if f grows no faster than g. Formally, there is a constant c > 0 such that f(n) ≤ c × g(n) for every large enough n. Example: the worst case of linear search is n checks. Since n ≤ 1 × n, it is O(n).

### Big Omega as a floor

**f(n) is Ω(g(n))** (Omega) if f grows at least as fast as g: f(n) ≥ c × g(n) for every large enough n. Example: the worst case of linear search is n checks, which is also Ω(n).

### Big Theta as a tight bound

**f(n) is Θ(g(n))** (Theta) if it is both O(g(n)) and Ω(g(n)) with the same g. Then g describes the growth exactly, up to a constant. The worst case of linear search is Θ(n).

![The real step count f(n) sits under the ceiling O(g) and above the floor Ω(g). Both bounds with the same g give Θ(g)](images/best-worst-average-complexity/04-notations-0b4afd6c.png)

*O is a ceiling, Ω is a floor, both together give Θ.*

| Symbol | Meaning | Rule | Linear search worst case |
|---|---|---|---|
| O(g) | Upper bound | f(n) ≤ c × g(n) | O(n), also O(n²) but loose |
| Ω(g) | Lower bound | f(n) ≥ c × g(n) | Ω(n), also Ω(1) but loose |
| Θ(g) | Tight bound | both at once | Θ(n), exact |

> 💡 **Cases choose the input. O, Ω and Θ describe growth.** O does not mean worst case and Ω does not mean best case. Every case can be written with any of the three.

For example, the best case of linear search is 1 check. That is Θ(1). The worst case is n checks, which is Θ(n). Over all inputs together, linear search is O(n) and Ω(1).

> **Note:** In interviews and in most books, "the time complexity" means the **worst case written with Big O**, such as O(n) for linear search. Use that by default, and name the case when you mean another one.

## 4. Step by Step Example

Let us run linear search on `arr = [3, 9, 1, 7]` (n = 4) and count the checks for each case. The loop starts at `i = 0` and stops at the first match.

### Best case with target 3

The first check compares `arr[0] = 3` with 3. It matches, so we return 0 after **1 check**. The other cells are never looked at.

![Target 3 is found at index 0 on check 1 and indices 1 to 3 are never checked](images/best-worst-average-complexity/05-linear-best-ededac0b.png)

*Best case: the target sits in the first cell.*

This is the luckiest input for every size. It needs 1 check no matter how big n is. So the best case is **Θ(1)**, usually written O(1).

### Worst case with target 7

Checks 1 to 3 compare 3, 9 and 1 with 7 and fail. Check 4 compares `arr[3] = 7` and matches. That is **4 checks**, one per cell.

![Target 7. Checks 1 to 3 on indices 0 to 2 fail. Check 4 finds 7 at index 3, so it takes 4 checks in total](images/best-worst-average-complexity/06-linear-worst-b69a90f6.png)

*Worst case: the target is the last cell.*

A missing target such as 5 also costs 4 checks and then returns -1. In general the worst case is n checks. That is **Θ(n)**, usually written O(n).

### Average case over all targets

Assume the target is in the array and each of the 4 cells is equally likely. Target 3 costs 1 check, 9 costs 2, 1 costs 3 and 7 costs 4.

![Targets 3, 9, 1, 7 cost 1, 2, 3 and 4 checks. The average is (1 + 2 + 3 + 4) ÷ 4 = 2.5 checks](images/best-worst-average-complexity/07-linear-average-724a44c6.png)

*The average over the four equally likely targets is 2.5 checks.*

The average is (1 + 2 + 3 + 4) ÷ 4 = 10 ÷ 4 = **2.5 checks**. For any n the same sum gives (n + 1) ÷ 2 checks. That is about half the array.

| Target | Cells checked | Checks | Returns | Case |
|---|---|---|---|---|
| 3 | 3 | 1 | 0 | best |
| 9 | 3, 9 | 2 | 1 | middle |
| 1 | 3, 9, 1 | 3 | 2 | middle |
| 7 | 3, 9, 1, 7 | 4 | 3 | worst |
| 5 | 3, 9, 1, 7 | 4 | -1 | worst (missing) |

Half of n still grows in a straight line with n. So the average case is **Θ(n)**. That is the same growth as the worst case. Section 6 explains why the ÷ 2 disappears.

## 5. Binary Search Example

Now take a **sorted** array `arr = [1, 3, 5, 7, 9, 11, 13]` (n = 7). **Binary search** checks the middle cell. If it is not the target, it throws away the half that cannot hold the target and repeats on the other half.

It keeps two indices called `low` and `high`. They mark the first and last cell still in play. The middle is `mid = low + (high − low) / 2`, rounded down.

### Best case with target 7

At the start `low = 0` and `high = 6`, so `mid = 3`. `arr[3] = 7` matches on the first check. The best case is **1 check**, so Θ(1).

![Sorted array 1 to 13. mid = 3 points to the target 7, which is found on check 1. Neither half is checked](images/best-worst-average-complexity/08-binary-best-2d2a3524.png)

*Best case: the target is the first middle.*

### Worst case with target 1

On check 1, `mid = 3` and `arr[3] = 7`. Since 1 < 7 we keep the left half and set `high = 2`. On check 2, `mid = 1` and `arr[1] = 3`. Since 1 < 3 we set `high = 0`. On check 3, `mid = 0` and `arr[0] = 1`, so the target is found.

![Check 1 at mid 3 sees 7 and keeps the left half. Check 2 at mid 1 sees 3 and keeps the left half. Check 3 at mid 0 finds 1](images/best-worst-average-complexity/09-binary-worst-ce8dc804.png)

*Worst case: 3 checks as the range halves each time.*

Targets 5, 9 and 13 also take 3 checks. So does a missing target such as 4. Each check halves the range from 7 cells to 3 and then to 1. So the worst case is about log₂ n checks. The exact count is ⌊log₂ n⌋ + 1, which is 3 for n = 7 and only 20 for n = 1,000,000. That is **Θ(log n)**.

### Average case over all targets

Draw the order of the middles as a tree. 7 is checked first. Then come 3 and 11, and last come 1, 5, 9 and 13. The level of a value is the number of checks needed to find it.

![Tree of middles with 7 at level 1 and 3 and 11 at level 2. Values 1, 5, 9 and 13 sit at level 3. The average is (1×1 + 2×2 + 4×3) ÷ 7 = 17 ÷ 7, about 2.43 checks](images/best-worst-average-complexity/10-binary-tree-c5872b40.png)

*The average is about 2.43 checks, close to the worst case of 3.*

The average is (1 × 1 + 2 × 2 + 4 × 3) ÷ 7 = 17 ÷ 7 ≈ **2.43 checks**. More than half of the values sit on the last level. So the average is less than one check below the worst case. It is also **Θ(log n)**.

| Case | Target | Checks | Growth |
|---|---|---|---|
| Best | 7 | 1 | Θ(1) |
| Average | any, equally likely | 17 ÷ 7 ≈ 2.43 | Θ(log n) |
| Worst | 1, 5, 9, 13 or missing | 3 | Θ(log n) |

> **Note:** Binary search only works on a **sorted** array. On an unsorted array it can skip the half that holds the target and return a wrong answer.

## 6. Why Constants Are Dropped

O, Ω and Θ describe how the work **grows** when n grows, not the exact step count. So we drop constant factors and smaller terms.

Take 3n + 5. When n = 1,000,000 the + 5 is tiny, and the 3 only multiplies the time by a fixed amount. Double n and the work still roughly doubles. That is linear growth, so 3n + 5 is O(n).

| Exact steps | Biggest term | Written as |
|---|---|---|
| 3n + 5 | 3n | O(n) |
| n² + n | n² | O(n²) |
| (n + 1) ÷ 2 | n ÷ 2 | O(n) |
| 5 | 5 | O(1) |

n² + n becomes O(n²), because n² grows much faster than n. A fixed 5 steps becomes O(1), because the work does not grow with n at all.

This is why the linear search average of (n + 1) ÷ 2 checks is still O(n). That is the same class as its worst case of n checks.

> 💡 **Keep only the fastest growing term and drop its constant.** O(2n) and O(n/2) are both just O(n).

## 7. Cases of Common Algorithms

Many algorithms have different best, average and worst cases. The table writes each case with O, the way books and interviews do.

| Algorithm | Best | Average | Worst |
|---|---|---|---|
| Linear search | O(1) | O(n) | O(n) |
| Binary search | O(1) | O(log n) | O(log n) |
| Bubble sort, early stop | O(n) | O(n²) | O(n²) |
| Insertion sort | O(n) | O(n²) | O(n²) |
| Merge sort | O(n log n) | O(n log n) | O(n log n) |
| Quick sort | O(n log n) | O(n log n) | O(n²) |
| Hash map get or put | O(1) | O(1) | O(n) |

- **Bubble sort** reaches O(n) on an already sorted array only with an early stop. This is a flag that ends the sort after a pass with no swaps. Without it, the best case is O(n²) too.
- **Insertion sort** does one comparison per element on a sorted array, so its best case is O(n). A reversed array is its worst case.
- **Merge sort** always splits in half and always merges everything, so all three cases are O(n log n).
- **Quick sort** is fast when the pivot splits the array near the middle. If the pivot is always the smallest or largest value, it becomes O(n²). The last element of an already sorted array is one such pivot. A random pivot makes that very unlikely.
- **Hash map** lookups are O(1) on average with a good hash function. If every key lands in the same bucket, one lookup scans all n keys. That is O(n). Java 8 and later turn long buckets into trees. That caps it at O(log n) in Java.

> **Note:** When the average and worst case differ, as in quick sort and hash maps, say both in an interview: "O(n log n) on average, O(n²) in the worst case".

## 8. How Fast Each Growth Rate Is

To see why the growth class matters, put n = 1000 into each one. log₂ 1000 is about 10, so n log n is about 10,000.

![For n = 1000 the fast classes are fine: O(1) takes 1 step, O(log n) about 10, O(n) 1,000 and O(n log n) about 10,000. O(n²) takes 1,000,000 and O(2ⁿ) a 302 digit number, which is too slow for big n](images/best-worst-average-complexity/11-growth-199ef743.png)

*At n = 1000 the gap between the classes is huge.*

Going from O(n) to O(n²) at n = 1000 is not 2 times slower. It is **1000 times** more steps, 1,000 against 1,000,000. And 2¹⁰⁰⁰ has 302 digits, far beyond any computer.

A common rule of thumb is that a judge runs about 10⁸ simple steps per second. That gives rough limits for the worst case of a solution. They are estimates, not exact rules.

| Worst case | Largest n that runs in about 1 second | Typical source |
|---|---|---|
| O(1), O(log n) | any n | hash lookups, binary search |
| O(n) | about 10⁷ to 10⁸ | one scan |
| O(n log n) | about 10⁶ | sorting |
| O(n²) | about 10⁴ | two nested loops |
| O(2ⁿ) | about 20 to 25 | trying every subset |

So when n can be 10⁵, an O(n²) solution is too slow in the worst case and the interviewer will expect O(n log n) or better. O(2ⁿ) usually comes from plain recursion or backtracking and is often fixed with memoization or dynamic programming.

## 9. Code Implementation

`linearSearch` returns the index of `target` in any array, or -1. `binarySearch` does the same for a sorted array. Both are the exact functions used in the dry runs.

C# uses PascalCase names and Python uses snake_case names. No name here clashes with a Python built in.

**cpp**

```cpp
#include <iostream>
#include <vector>

using namespace std;

int linearSearch(const vector<int>& arr, int target) {
    for (int i = 0; i < (int)arr.size(); i++) {
        if (arr[i] == target) {
            return i;
        }
    }
    return -1;
}

int binarySearch(const vector<int>& arr, int target) {
    int low = 0;
    int high = (int)arr.size() - 1;
    while (low <= high) {
        int mid = low + (high - low) / 2;
        if (arr[mid] == target) {
            return mid;
        }
        if (target < arr[mid]) {
            high = mid - 1;
        } else {
            low = mid + 1;
        }
    }
    return -1;
}

int main() {
    vector<int> arr = {3, 9, 1, 7};
    cout << "Linear search: " << linearSearch(arr, 3) << " " << linearSearch(arr, 7) << " " << linearSearch(arr, 5) << endl;
    vector<int> sorted = {1, 3, 5, 7, 9, 11, 13};
    cout << "Binary search: " << binarySearch(sorted, 7) << " " << binarySearch(sorted, 1) << " " << binarySearch(sorted, 4) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    static int linearSearch(int[] arr, int target) {
        for (int i = 0; i < arr.length; i++) {
            if (arr[i] == target) {
                return i;
            }
        }
        return -1;
    }

    static int binarySearch(int[] arr, int target) {
        int low = 0;
        int high = arr.length - 1;
        while (low <= high) {
            int mid = low + (high - low) / 2;
            if (arr[mid] == target) {
                return mid;
            }
            if (target < arr[mid]) {
                high = mid - 1;
            } else {
                low = mid + 1;
            }
        }
        return -1;
    }

    public static void main(String[] args) {
        int[] arr = {3, 9, 1, 7};
        System.out.println("Linear search: " + linearSearch(arr, 3) + " " + linearSearch(arr, 7) + " " + linearSearch(arr, 5));
        int[] sorted = {1, 3, 5, 7, 9, 11, 13};
        System.out.println("Binary search: " + binarySearch(sorted, 7) + " " + binarySearch(sorted, 1) + " " + binarySearch(sorted, 4));
    }
}
```

**python**

```python
def linear_search(arr, target):
    for i in range(len(arr)):
        if arr[i] == target:
            return i
    return -1


def binary_search(arr, target):
    low = 0
    high = len(arr) - 1
    while low <= high:
        mid = low + (high - low) // 2
        if arr[mid] == target:
            return mid
        if target < arr[mid]:
            high = mid - 1
        else:
            low = mid + 1
    return -1


if __name__ == "__main__":
    arr = [3, 9, 1, 7]
    print("Linear search:", linear_search(arr, 3), linear_search(arr, 7), linear_search(arr, 5))
    sorted_arr = [1, 3, 5, 7, 9, 11, 13]
    print("Binary search:", binary_search(sorted_arr, 7), binary_search(sorted_arr, 1), binary_search(sorted_arr, 4))
```

**csharp**

```csharp
using System;

public class Program
{
    static int LinearSearch(int[] arr, int target)
    {
        for (int i = 0; i < arr.Length; i++)
        {
            if (arr[i] == target)
            {
                return i;
            }
        }
        return -1;
    }

    static int BinarySearch(int[] arr, int target)
    {
        int low = 0;
        int high = arr.Length - 1;
        while (low <= high)
        {
            int mid = low + (high - low) / 2;
            if (arr[mid] == target)
            {
                return mid;
            }
            if (target < arr[mid])
            {
                high = mid - 1;
            }
            else
            {
                low = mid + 1;
            }
        }
        return -1;
    }

    static void Main()
    {
        int[] arr = { 3, 9, 1, 7 };
        Console.WriteLine("Linear search: " + LinearSearch(arr, 3) + " " + LinearSearch(arr, 7) + " " + LinearSearch(arr, 5));
        int[] sorted = { 1, 3, 5, 7, 9, 11, 13 };
        Console.WriteLine("Binary search: " + BinarySearch(sorted, 7) + " " + BinarySearch(sorted, 1) + " " + BinarySearch(sorted, 4));
    }
}
```

**go**

```go
package main

import "fmt"

func linearSearch(arr []int, target int) int {
	for i := 0; i < len(arr); i++ {
		if arr[i] == target {
			return i
		}
	}
	return -1
}

func binarySearch(arr []int, target int) int {
	low := 0
	high := len(arr) - 1
	for low <= high {
		mid := low + (high-low)/2
		if arr[mid] == target {
			return mid
		}
		if target < arr[mid] {
			high = mid - 1
		} else {
			low = mid + 1
		}
	}
	return -1
}

func main() {
	arr := []int{3, 9, 1, 7}
	fmt.Println("Linear search:", linearSearch(arr, 3), linearSearch(arr, 7), linearSearch(arr, 5))
	sorted := []int{1, 3, 5, 7, 9, 11, 13}
	fmt.Println("Binary search:", binarySearch(sorted, 7), binarySearch(sorted, 1), binarySearch(sorted, 4))
}
```

- In `linearSearch` the early `return i` is what creates the best case: when `arr[0]` matches, the loop stops after 1 check.
- The final `return -1` is only reached after all n checks fail, which is the worst case of a missing target.
- In `binarySearch`, `low` and `high` are the first and last index still in play. The loop runs while `low ≤ high`.
- `mid = low + (high − low) / 2` gives the same middle as `(low + high) / 2` but cannot overflow when the indices are very large.
- Each pass either returns or moves `high` to `mid − 1` or `low` to `mid + 1`, so the range at least halves and there are at most ⌊log₂ n⌋ + 1 passes.
- `main` runs both dry runs. On `[3, 9, 1, 7]`, `linearSearch` returns 0 for 3, 3 for 7 and -1 for 5. On `[1, 3, 5, 7, 9, 11, 13]`, `binarySearch` returns 3 for 7, 0 for 1 and -1 for 4. So it prints `Linear search: 0 3 -1` and `Binary search: 3 0 -1`.

## 10. Time and Space Complexity

Here are the three cases of both searches side by side. Space means extra memory. Both functions only keep a few index variables.

| Approach | Time | Space | Why |
|---|---|---|---|
| Linear search, best | O(1) | O(1) | Target is in the first cell |
| Linear search, average | O(n) | O(1) | (n + 1) ÷ 2 checks on average |
| Linear search, worst | O(n) | O(1) | Target is last or missing, n checks |
| Binary search, best | O(1) | O(1) | Target is the first middle |
| Binary search, average | O(log n) | O(1) | Most values sit on the deepest levels |
| Binary search, worst | O(log n) | O(1) | ⌊log₂ n⌋ + 1 halvings |

Linear search pays for every cell it passes, so its cost depends on where the target sits. Binary search halves the range on every check, so even its worst case only grows with log n.

Space can have cases too. Quick sort uses a recursion stack. It is O(log n) deep when the splits are balanced and O(n) deep in its worst case.

## 11. Common Mistakes

These are the mistakes beginners make most often with cases and notations.

- **Treating O as "worst case" and Ω as "best case".** They are bounds, not cases. Fix: first pick the case and then describe its growth. The best case of linear search is Θ(1) and its worst case is Θ(n).
- **Using a small n as the best case.** "The best case is an empty array" changes n. Fix: keep n fixed and ask which arrangement of the input is the luckiest.
- **Quoting the best case as the complexity.** "Linear search is O(1)" is only true for the luckiest input. Fix: quote the worst case unless the question asks for another case.
- **Giving an average case without its assumption.** An average depends on how inputs are spread. Fix: state it, for example "the target is in the array and every cell is equally likely".
- **Keeping constants.** Writing O(2n), O(n/2) or O(3n + 5). Fix: keep the fastest growing term and drop its constant, so all three are O(n).
- **Forgetting a worst case that real inputs hit.** Quick sort with the last element as pivot meets sorted arrays, and hash maps meet colliding keys. Fix: state the worst case too and use a random pivot or a good hash.

## 12. When To Use It

Look for these signals in a question or in an interviewer’s follow up.

- "What is the time complexity?" with nothing else: give the **worst case** with Big O.
- "Expected", "on average", "randomized" or anything built on hashing: give the **average case** and also name the worst case.
- "What if the input is already sorted?" or "what is the best you can hope for?": analyse that **specific input**, often the best case.
- Large limits such as n ≤ 10⁵: the **worst case** must fit the time limit, so O(n²) is out.

![Decision chart. If you need a promise for every input, give the worst case. If the inputs are random, shuffled or hashed, give the average and the worst case. Otherwise the worst case is the safe answer](images/best-worst-average-complexity/12-which-case-6dffeedc.png)

*Default to the worst case and add the average when inputs are random or hashed.*

### Classic problems

- Binary Search, LeetCode 704 (best case O(1), worst case O(log n))
- Two Sum, LeetCode 1 (a hash map gives O(n) on average)
- Contains Duplicate, LeetCode 217 (hash set O(n) on average against sorting O(n log n) in every case)
- Sort an Array, LeetCode 912 (quick sort with a fixed pivot hits its O(n²) worst case on sorted tests)
- Kth Largest Element in an Array, LeetCode 215 (quickselect is O(n) on average and O(n²) in the worst case. A heap is O(n log k) in every case.)

## 13. Key Takeaways

- For a fixed input size n, the best case is the fewest steps, the worst case is the most steps and the average case is the expected steps under a stated assumption.
- Cases choose the input. O (ceiling), Ω (floor) and Θ (tight) describe growth. Any case can be written with any of them.
- Linear search: best O(1), average O(n) at (n + 1) ÷ 2 checks, worst O(n). Binary search: best O(1), average and worst O(log n).
- Drop constants and smaller terms: 3n + 5 and n/2 are both O(n).
- "The time complexity" means the worst case with Big O unless someone says otherwise. It is the guarantee for every input.
- When the average and worst case differ, as in quick sort and hash maps, state both.
