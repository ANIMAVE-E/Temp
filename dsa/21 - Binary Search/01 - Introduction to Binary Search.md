# Introduction to Binary Search

> Understand how binary search works on sorted data and how it reduces search time

Source: https://algorithmxlr8.io/dsa-topic/binary-search-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/binary-search-introduction-114376e75b6abb6d7748.mp4)

[![Video lesson](images/binary-search-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/binary-search-introduction-114376e75b6abb6d7748.mp4)

## Introduction

**Binary search** finds a value in a **sorted** array by looking at the middle element and throwing away the half that cannot hold the answer. It repeats this until it finds the value or nothing is left.

Think of finding a word in a printed dictionary. You do not read it from page 1. You open it near the middle and see that your word comes later. So you ignore the first half and open the middle of what is left.

It is one of the most asked topics in interviews. A search that takes 1,000,000 steps with a plain loop takes at most 20 steps with binary search. The same idea later powers harder problems such as searching on the answer.

By the end of this doc you will be able to run binary search by hand and write it without bugs.

![Sorted array 3, 7, 11, 15, 19, 23, 27, 31 with mid at index 3 splitting it into a left half and a right half](images/binary-search-introduction/01-overview-5ae1ce96.png)

*One look at the middle tells us which half to keep.*

## 1. The Problem It Solves

Here is the array we will use through the whole doc: `arr = [3, 7, 11, 15, 19, 23, 27, 31]`. It is sorted from small to large. We want the **index** of a value called the **target**. If the target is not there we return −1.

### The Naive Way

The simple idea is **linear search**. Check index 0, then index 1, then index 2 and so on until you find the target.

To find 23 we check 3, 7, 11, 15 and 19 before we reach 23 at index 5. That is 6 checks.

![Linear search checks indices 0 to 4 and finds 23 at index 5 after 6 checks, while 27 and 31 are not reached](images/binary-search-introduction/02-linear-search-f5f3fbcf.png)

*Linear search walks cell by cell and needs 6 checks to find 23.*

### Why the Naive Way Is Slow

Linear search does not use the fact that the array is sorted. In the worst case it checks every element. That is **O(n)** time for n elements.

Suppose you need to find 37 in a sorted array of 1000 elements. Linear search may need up to 1000 checks. Binary search needs at most 10 checks because it halves the search space every time.

| Array size n | Linear search (worst) | Binary search (worst) |
|---|---|---|
| 8 | 8 checks | 4 checks |
| 1,000 | 1,000 checks | 10 checks |
| 1,000,000 | 1,000,000 checks | 20 checks |

## 2. The Core Idea

Pick the middle element and compare it with the target. There are only three possible results.

- `arr[mid]` equals the target. You have found it, so return `mid`.
- `arr[mid]` is smaller than the target. Every element on the left of `mid` is even smaller, so the target can only be in the **right half**.
- `arr[mid]` is bigger than the target. Every element on the right of `mid` is even bigger, so the target can only be in the **left half**.

![Decision chart: if arrmid equals target return mid. Else if arrmid is smaller keep the right half with left = mid + 1. Otherwise keep the left half with right = mid − 1](images/binary-search-introduction/03-core-idea-16c3caff.png)

*Each comparison either finds the target or throws away one half.*

> 💡 **Compare with the middle and throw away the half that cannot hold the target.** This only works because the array is sorted.

Why is it safe to throw a half away? In a sorted array the values only grow as you move right. If 15 is smaller than 23 then 3, 7 and 11 are smaller too. None of them can be 23, so we never need to look at them.

### Why It Is So Fast

Every check cuts the part we still search roughly in half. With 8 cells the worst case goes 8 → 4 → 2 → 1. That is 3 halvings plus one last check, so 4 checks in total.

![8 cells shrink to 4, then 2, then 1 cell, with one check at each step and a last check on the final cell](images/binary-search-introduction/04-halving-445b298f.png)

*8 cells need at most 4 checks because each check halves the range.*

The number of times you can halve n before 1 is left is about log₂ n. That is why binary search takes **O(log n)** time. Doubling the array adds only one more check.

## 3. How It Works

We keep two indices. **`left`** is the first index that can still hold the target. **`right`** is the last such index. Everything from `left` to `right`, both included, is the **search space**.

A third index **`mid`** is the middle of the search space. It is the cell we compare with the target.

### Set the Boundaries

Start with `left = 0` and `right = n − 1`. That covers the whole array. For our array n = 8, so `right = 7`.

### Find the Middle

Compute `mid = left + (right − left) / 2` using integer division. Integer division drops the fraction, so 7 / 2 gives 3. For `left = 0` and `right = 7` this gives mid = 0 + 3 = 3.

The simpler form `(left + right) / 2` gives the same number. But in C++, Java and C# an `int` holds at most 2,147,483,647. For a very large array `left + right` can go past that limit. This is called **overflow** and it gives a wrong negative index. The form `left + (right − left) / 2` never overflows.

### Compare and Move

- If `arr[mid] == target`, return `mid`.
- If `arr[mid] < target`, set `left = mid + 1`. The `+ 1` is there because `mid` itself was already checked.
- If `arr[mid] > target`, set `right = mid − 1` for the same reason.

### Know When to Stop

Keep going `while left <= right`. When `left = right` one cell is still left and it must be checked. When `left` becomes bigger than `right` the search space is empty. The target is not in the array, so return −1.

> **Note:** Before you write any binary search, decide three things. What range do `left` and `right` cover? Is the loop `left <= right`? Does every move skip `mid` with `+ 1` or `− 1`?

## 4. Step by Step Example

Let us find **23** in `arr = [3, 7, 11, 15, 19, 23, 27, 31]`. We start with `left = 0` and `right = 7`.

### First Check

mid = 0 + (7 − 0) / 2 = 3. `arr[3]` is 15. 15 is smaller than 23, so 23 must be on the right. Set `left = 3 + 1 = 4`.

![left at index 0, mid at index 3 with value 15 and right at index 7. 15 is less than 23 so left becomes 4](images/binary-search-introduction/05-find-23-step-1-087a29ab.png)

*First check: 15 < 23, so the left half is thrown away.*

### Second Check

Now `left = 4` and `right = 7`. mid = 4 + (7 − 4) / 2 = 4 + 1 = 5. `arr[5]` is 23, which equals the target. Return **5**.

![Indices 0 to 3 are thrown away. left is 4, mid is 5 with value 23 and right is 7. 23 equals the target so the answer is 5](images/binary-search-introduction/06-find-23-step-2-b1707686.png)

*Second check: arr[5] = 23, so the answer is index 5.*

| Step | left | right | mid | arr[mid] | Action |
|---|---|---|---|---|---|
| 1 | 0 | 7 | 3 | 15 | 15 < 23, left = 4 |
| 2 | 4 | 7 | 5 | 23 | found, return 5 |

Binary search found 23 in **2 checks**. Linear search needed 6 checks for the same value.

## 5. When the Target Is Missing

Now let us search for **10** in the same array. 10 is not in it, so the search must end with −1. Again `left = 0` and `right = 7`.

### First Check

mid = 3 and `arr[3]` is 15. 15 is bigger than 10, so 10 can only be on the left. Set `right = 3 − 1 = 2`.

![left at index 0, mid at index 3 with value 15 and right at index 7. 15 is greater than 10 so right becomes 2](images/binary-search-introduction/07-find-10-step-1-8d3304aa.png)

*First check: 15 > 10, so the right half is thrown away.*

### Second Check

Now `left = 0` and `right = 2`. mid = 0 + (2 − 0) / 2 = 1. `arr[1]` is 7. 7 is smaller than 10, so set `left = 1 + 1 = 2`.

![left at 0, mid at 1 with value 7 and right at 2. Indices 3 to 7 are thrown away. 7 is less than 10 so left becomes 2](images/binary-search-introduction/08-find-10-step-2-57d39d26.png)

*Second check: 7 < 10, so left moves to 2.*

### Third Check

Now `left = 2` and `right = 2`. One cell is left. mid = 2 and `arr[2]` is 11. 11 is bigger than 10, so set `right = 2 − 1 = 1`.

Now `left = 2` is bigger than `right = 1`. The search space is empty, so the loop stops and we return **−1**.

![left, mid and right all at index 2 with value 11. 11 is greater than 10 so right becomes 1, left is greater than right and the search returns −1](images/binary-search-introduction/09-find-10-step-3-90332728.png)

*Third check: the range becomes empty, so 10 is not in the array.*

| Step | left | right | mid | arr[mid] | Action |
|---|---|---|---|---|---|
| 1 | 0 | 7 | 3 | 15 | 15 > 10, right = 2 |
| 2 | 0 | 2 | 1 | 7 | 7 < 10, left = 2 |
| 3 | 2 | 2 | 2 | 11 | 11 > 10, right = 1 |
| end | 2 | 1 | none | none | left > right, return −1 |

10 would sit between 7 and 11. The search ends exactly at that gap. This is why the final value of `left` (here 2) is the place where 10 could be inserted.

## 6. Code Implementation

`binarySearch` takes a sorted array and a target. It returns the index of the target, or −1 if it is not there. The `main` function runs both examples from the dry runs.

C# uses the PascalCase name `BinarySearch` and Python uses `binary_search`.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int binarySearch(const vector<int>& arr, int target) {
    int left = 0;
    int right = (int)arr.size() - 1;
    while (left <= right) {
        int mid = left + (right - left) / 2;
        if (arr[mid] == target) {
            return mid;
        } else if (arr[mid] < target) {
            left = mid + 1;
        } else {
            right = mid - 1;
        }
    }
    return -1;
}

int main() {
    vector<int> arr = {3, 7, 11, 15, 19, 23, 27, 31};
    cout << binarySearch(arr, 23) << endl;
    cout << binarySearch(arr, 10) << endl;
    return 0;
}

```

**java**

```java
public class Main {
    static int binarySearch(int[] arr, int target) {
        int left = 0;
        int right = arr.length - 1;
        while (left <= right) {
            int mid = left + (right - left) / 2;
            if (arr[mid] == target) {
                return mid;
            } else if (arr[mid] < target) {
                left = mid + 1;
            } else {
                right = mid - 1;
            }
        }
        return -1;
    }

    public static void main(String[] args) {
        int[] arr = {3, 7, 11, 15, 19, 23, 27, 31};
        System.out.println(binarySearch(arr, 23));
        System.out.println(binarySearch(arr, 10));
    }
}

```

**python**

```python
def binary_search(arr, target):
    left = 0
    right = len(arr) - 1
    while left <= right:
        mid = left + (right - left) // 2
        if arr[mid] == target:
            return mid
        elif arr[mid] < target:
            left = mid + 1
        else:
            right = mid - 1
    return -1


if __name__ == "__main__":
    arr = [3, 7, 11, 15, 19, 23, 27, 31]
    print(binary_search(arr, 23))
    print(binary_search(arr, 10))

```

**csharp**

```csharp
using System;

class Program
{
    static int BinarySearch(int[] arr, int target)
    {
        int left = 0;
        int right = arr.Length - 1;
        while (left <= right)
        {
            int mid = left + (right - left) / 2;
            if (arr[mid] == target)
            {
                return mid;
            }
            else if (arr[mid] < target)
            {
                left = mid + 1;
            }
            else
            {
                right = mid - 1;
            }
        }
        return -1;
    }

    static void Main()
    {
        int[] arr = { 3, 7, 11, 15, 19, 23, 27, 31 };
        Console.WriteLine(BinarySearch(arr, 23));
        Console.WriteLine(BinarySearch(arr, 10));
    }
}

```

**go**

```go
package main

import "fmt"

func binarySearch(arr []int, target int) int {
	left := 0
	right := len(arr) - 1
	for left <= right {
		mid := left + (right-left)/2
		if arr[mid] == target {
			return mid
		} else if arr[mid] < target {
			left = mid + 1
		} else {
			right = mid - 1
		}
	}
	return -1
}

func main() {
	arr := []int{3, 7, 11, 15, 19, 23, 27, 31}
	fmt.Println(binarySearch(arr, 23))
	fmt.Println(binarySearch(arr, 10))
}

```

- `left = 0` and `right = n − 1` cover the whole array at the start.
- `while (left <= right)` runs as long as at least one cell is left. The `<=` makes sure the last single cell is also checked.
- `mid = left + (right − left) / 2` finds the middle without overflow. In Python `//` is integer division.
- `left = mid + 1` and `right = mid − 1` drop the half that cannot hold the target. They also skip `mid`, which is already checked.
- If the loop ends without a match the function returns −1.
- In `main`, searching for 23 prints 5 and searching for 10 prints −1. These match the two dry runs.

## 7. Common Variations

The same halving idea solves many related questions. Here are the two you will meet first.

### First Occurrence of a Value

When the array has **duplicates**, plain binary search returns any matching index. To get the **leftmost** one, do not stop at a match. Save `mid` as the answer so far and keep searching on the left with `right = mid − 1`.

Take `arr = [1, 3, 3, 3, 5]` and target 3. The first mid is 2, which matches, so `answer = 2` and `right = 1`. Next mid is 0 with value 1. 1 is smaller than 3, so `left = 1`. Next mid is 1, which matches. Now `answer = 1` and `right = 0`. The loop stops and the answer is **1**.

![Array 1, 3, 3, 3, 5. Matches were found at index 2 and then index 1. The search stops with left 1 and right 0, so the first 3 is at index 1](images/binary-search-introduction/10-first-occurrence-ab920665.png)

*Keep moving left after each match to reach the first 3.*

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int firstOccurrence(const vector<int>& arr, int target) {
    int left = 0;
    int right = (int)arr.size() - 1;
    int answer = -1;
    while (left <= right) {
        int mid = left + (right - left) / 2;
        if (arr[mid] == target) {
            answer = mid;
            right = mid - 1;
        } else if (arr[mid] < target) {
            left = mid + 1;
        } else {
            right = mid - 1;
        }
    }
    return answer;
}

int main() {
    vector<int> arr = {1, 3, 3, 3, 5};
    cout << firstOccurrence(arr, 3) << endl;
    return 0;
}

```

**java**

```java
public class Main {
    static int firstOccurrence(int[] arr, int target) {
        int left = 0;
        int right = arr.length - 1;
        int answer = -1;
        while (left <= right) {
            int mid = left + (right - left) / 2;
            if (arr[mid] == target) {
                answer = mid;
                right = mid - 1;
            } else if (arr[mid] < target) {
                left = mid + 1;
            } else {
                right = mid - 1;
            }
        }
        return answer;
    }

    public static void main(String[] args) {
        int[] arr = {1, 3, 3, 3, 5};
        System.out.println(firstOccurrence(arr, 3));
    }
}

```

**python**

```python
def first_occurrence(arr, target):
    left = 0
    right = len(arr) - 1
    answer = -1
    while left <= right:
        mid = left + (right - left) // 2
        if arr[mid] == target:
            answer = mid
            right = mid - 1
        elif arr[mid] < target:
            left = mid + 1
        else:
            right = mid - 1
    return answer


if __name__ == "__main__":
    print(first_occurrence([1, 3, 3, 3, 5], 3))

```

**csharp**

```csharp
using System;

class Program
{
    static int FirstOccurrence(int[] arr, int target)
    {
        int left = 0;
        int right = arr.Length - 1;
        int answer = -1;
        while (left <= right)
        {
            int mid = left + (right - left) / 2;
            if (arr[mid] == target)
            {
                answer = mid;
                right = mid - 1;
            }
            else if (arr[mid] < target)
            {
                left = mid + 1;
            }
            else
            {
                right = mid - 1;
            }
        }
        return answer;
    }

    static void Main()
    {
        int[] arr = { 1, 3, 3, 3, 5 };
        Console.WriteLine(FirstOccurrence(arr, 3));
    }
}

```

**go**

```go
package main

import "fmt"

func firstOccurrence(arr []int, target int) int {
	left := 0
	right := len(arr) - 1
	answer := -1
	for left <= right {
		mid := left + (right-left)/2
		if arr[mid] == target {
			answer = mid
			right = mid - 1
		} else if arr[mid] < target {
			left = mid + 1
		} else {
			right = mid - 1
		}
	}
	return answer
}

func main() {
	arr := []int{1, 3, 3, 3, 5}
	fmt.Println(firstOccurrence(arr, 3))
}

```

### Search in a Rotated Sorted Array

A **rotated** array is a sorted array that was cut at some point and its two parts swapped. For example `[0, 1, 2, 4, 5, 6, 7]` becomes `[4, 5, 6, 7, 0, 1, 2]`.

The whole array is not sorted any more. But when you split it at `mid`, at least one half is always sorted. Check if the target lies inside the sorted half. If yes, search there. If no, search the other half.

To find 0 in `[4, 5, 6, 7, 0, 1, 2]`, mid = 3 with value 7. The left half 4 to 7 is sorted and 0 is not between 4 and 7. So we search the right half.

![Rotated array 4, 5, 6, 7, 0, 1, 2 with mid at index 3. The left half 4 to 7 is sorted and does not contain 0, so the right half 0, 1, 2 is searched](images/binary-search-introduction/11-rotated-a1d9fd97.png)

*One half is always sorted, so we can still decide which side to keep.*

> **Note:** Binary search is not only for arrays. Whenever a yes or no question flips from no to yes just once as a number grows, you can binary search on that number. This is called **binary search on the answer**.

## 8. Time and Space Complexity

Each check halves the search space. After k checks about n / 2ᵏ cells are left. The search ends when this reaches 1, which takes about log₂ n checks.

| Approach | Time | Space | Why |
|---|---|---|---|
| Linear search | O(n) | O(1) | May check every element |
| Binary search, best case | O(1) | O(1) | Target is at the first mid |
| Binary search, worst case | O(log n) | O(1) | Range halves on every check |
| Recursive binary search | O(log n) | O(log n) | One stack frame per halving |
| Sort first, then search | O(n log n) | Depends on the sort | Sorting costs more than the search |

The loop version keeps only `left`, `right` and `mid`. So its extra space is O(1). A recursive version does the same work. Each call waits on the stack until the next one returns, so it uses O(log n) space.

If the data is not sorted, sorting costs O(n log n). That only pays off when you will search the same array many times.

## 9. Common Mistakes

These are the bugs beginners hit most often with binary search.

- **Using `left < right` as the loop condition.** The loop stops while one cell is still unchecked. Searching for 31 in our array returns −1 even though 31 is at index 7. Fix: with `right = n − 1` always loop `while left <= right`.
- **Writing `left = mid` instead of `left = mid + 1`.** When `left` and `right` are next to each other, mid equals left and nothing moves. Searching for 31 gets stuck at `left = 6` forever. Fix: always move past mid with `+ 1` or `− 1`.
- **Computing mid as `(left + right) / 2`.** In C++, Java and C# the sum can overflow for huge arrays. Fix: use `left + (right − left) / 2`.
- **Starting with `right = n`.** Then `arr[mid]` can read past the end of the array. Fix: start with `right = n − 1`.
- **Running it on an unsorted array.** Throwing away a half is only safe when the data is sorted. Fix: sort first or use linear search.
- **Stopping at the first match when duplicates matter.** The question may want the first or last position. Fix: save the match and keep searching on one side.

## 10. When To Use It

Look for these signals in the problem statement.

- The array or list is **sorted**, or the question says you may sort it.
- It asks for O(log n) time, or n is huge such as 10⁹ and a loop over every value is too slow.
- It asks for the **first** or **last** position of something, or where a value should be inserted.
- It asks for the **minimum** or **maximum** value that passes some check, and the check result flips only once as the value grows.

![Decision: if the data is sorted or monotonic and one check can say go left or go right, use binary search in O(log n). Otherwise sort first or try another pattern](images/binary-search-introduction/12-when-to-use-fa716fe6.png)

*Sorted data plus a left or right decision means binary search.*

### Classic Problems

- Binary Search, LeetCode 704 (the plain template above)
- Search Insert Position, LeetCode 35 (return `left` when the target is missing)
- Find First and Last Position of Element in Sorted Array, LeetCode 34 (first occurrence and last occurrence)
- Search in Rotated Sorted Array, LeetCode 33 (pick the sorted half)
- Sqrt(x), LeetCode 69 (binary search on the answer)

## 11. Key Takeaways

- Binary search finds a value in a sorted array by comparing with the middle and throwing away half each time.
- It is safe because in sorted data everything on one side of mid is too small or too big.
- Use `left = 0`, `right = n − 1`, `while left <= right` and `mid = left + (right − left) / 2`.
- Always move past mid with `left = mid + 1` or `right = mid − 1`. If `left` passes `right`, return −1.
- It runs in O(log n) time and O(1) extra space. A million elements need at most 20 checks.
- For duplicates keep searching after a match, and for rotated arrays pick the sorted half.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Search Insert Position](https://leetcode.com/problems/search-insert-position/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Search/search-insert-position.md) |
| 2 | [Find First and Last Position of Element in Sorted Array](https://leetcode.com/problems/find-first-and-last-position-of-element-in-sorted-array/) | Medium | — |
| 3 | [Search in Rotated Sorted Array](https://leetcode.com/problems/search-in-rotated-sorted-array/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Search/search-in-rotated-sorted-array.md) |
| 4 | [Find Peak Element](https://leetcode.com/problems/find-peak-element/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Search/find-peak-element.md) |
| 5 | [Random Pick with Weight](https://leetcode.com/problems/random-pick-with-weight/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Search/random-pick-with-weight.md) |
| 6 | [Koko Eating Bananas](https://leetcode.com/problems/koko-eating-bananas/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Search/koko-eating-bananas.md) |
| 7 | [Find Minimum in Rotated Sorted Array](https://leetcode.com/problems/find-minimum-in-rotated-sorted-array/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Arrays/find-minimum-in-rotated-sorted-array.md) |
| 8 | [Search a 2D Matrix](https://leetcode.com/problems/search-a-2d-matrix/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Search/search-a-2d-matrix.md) |
| 9 | [Find in Mountain Array](https://leetcode.com/problems/find-in-mountain-array/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Search/find-in-mountain-array.md) |
| 10 | [Median of Two Sorted Arrays](https://leetcode.com/problems/median-of-two-sorted-arrays/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Divide%20And%20Conquer/median-of-two-sorted-arrays.md) |
