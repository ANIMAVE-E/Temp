# Introduction to Array

> Understand what arrays are, how they store data, and how to access elements using index

Source: https://algorithmxlr8.io/dsa-topic/arrays-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/arrays-introduction-421fd33b99534c20b663.mp4)

[![Video lesson](images/arrays-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/arrays-introduction-421fd33b99534c20b663.mp4)

## Introduction

An **array** is a list of values of the same type stored one after another in memory. Each value has a number called its **index**, and you use that number to reach it.

Think of a row of numbered lockers in a school corridor. Every locker is the same size and they stand side by side. If you know the locker number, you walk straight to it without opening the others.

Arrays are the first data structure you learn and the one you use most. Strings, stacks, queues and hash tables are all built on top of them. Most interview questions also begin with "given an array".

By the end you will know how an array works inside and what each operation on it really costs.

![Array 10, 42, 7, 88, 23 at indices 0 to 4, with arr0 the first value and arr4 the last](images/arrays-introduction/01-overview-77db14be.png)

*Five values sit side by side with indices 0 to 4.*

## 1. The Problem It Solves

Imagine you need to store the scores of 50 players in a game. First let us see how you would do it without arrays and why that breaks down.

### The Naive Way

Make one variable for each player, such as `score1` and `score2`, all the way up to `score50`. That is 50 names to type and remember.

To add up all the scores you must write 50 additions by hand, because a loop cannot step through different names. If a 51st player joins, you have to change the code.

### The Array Way

Put all the scores under one name and give each one a number. So you get `scores[0]`, `scores[1]`, `scores[2]` and so on. The number in square brackets is the index.

![Array scores holding 95, 82, 74, 60, 88, with scores3 pointing at 60](images/arrays-introduction/02-scores-445c9799.png)

*One name holds every value, and the index picks one of them.*

Now a loop can visit every score with `scores[i]` while `i` goes 0, 1, 2 and so on. The same code works for 5 players or 5 million.

| Task | Separate variables | Array |
|---|---|---|
| Store 50 scores | 50 names | 1 name |
| Add up all scores | 50 written additions | 1 loop |
| Read player 4 | `score4` | `scores[3]` |
| Add a 51st player | Change the code | Use a bigger array |

Most languages count from 0. The first element is at index 0 and the last of n elements is at index n − 1. So player 4 is `scores[3]`, which holds 60.

## 2. The Core Idea

An array keeps two promises. Every element has the **same type**, so every element takes the same number of bytes. All elements also sit in one **contiguous** block of memory. Contiguous means side by side with no gaps.

Because of these two promises, the computer can work out where any element lives with one small calculation. It never has to walk past the elements before it.

Say `scores` starts at memory address 1000. This starting address is called the **base address**, and each int takes 4 bytes. So `scores[0]` is at 1000, `scores[1]` is at 1004 and `scores[2]` is at 1008. In the same way `scores[3]` is at 1000 + 3 × 4 = 1012.

![scores 95, 82, 74, 60, 88 at addresses 1000, 1004, 1008, 1012, 1016. scores3 is found at 1000 + 3 × 4 = 1012](images/arrays-introduction/03-memory-a4f9467d.png)

*The address of scores[3] comes from one formula, without visiting scores[0] to scores[2].*

> 💡 **address of arr[i] = base address + i × size of one element**. One multiply and one add, so reading any index takes O(1) time.

Why does this always work? The gap between neighbours is always the same size. So element i is always exactly i steps of that size from the start, and reading index 0 or index 999,999 costs the same.

This also explains why indices start at 0. The index is the distance from the start, and the first element is 0 steps away.

> **Note:** Same type does not mean only numbers. An array can hold booleans such as true and false or strings such as "apple". For strings most languages store a fixed size reference to each string. So every slot still has the same size.

## 3. Static and Dynamic Arrays

A **static array** has a size that is fixed when it is created. The built-in arrays of C++ (`int arr[5]`), Java (`new int[5]`), C# (`new int[5]`) and Go (`[5]int`) work this way.

If a static array of 50 is full and you need a 51st element, you must create a bigger array and copy all 50 values across. That copy costs O(n) time.

### Dynamic Arrays

A **dynamic array** grows by itself as you add elements. Each of our five languages has one.

- C++: `vector<int>`
- Java: `ArrayList<Integer>`
- Python: `list`
- C#: `List<int>`
- Go: a slice `[]int` that grows with `append`

Inside, a dynamic array is still a normal static array. The trick is that it reserves more slots than it uses. Two numbers describe it. The **length** (or size) is how many elements are stored, and the **capacity** is how many slots are reserved.

![Dynamic array with length 4 holding 10, 20, 30, 40 and four free slots, capacity 8](images/arrays-introduction/04-capacity-4d0de277.png)

*Length counts the used slots, capacity counts the reserved slots.*

While the length is below the capacity, an append just writes into the next free slot. That is O(1).

### When the Array Is Full

When the length equals the capacity, the next append triggers a **resize**. The array allocates a new block that is usually 1.5 to 2 times bigger. It copies every value into the new block and then appends.

![A full array of capacity 4 is copied into a new array of capacity 8, then 50 is appended, giving length 5](images/arrays-introduction/05-resize-07b6b428.png)

*A resize copies every value once, then the append goes ahead.*

A resize costs O(n), but it is rare. With doubling, n appends copy about 1 + 2 + 4 + ... + n values. That is less than 2n in total. So each append costs O(1) on average, and we call this **amortized O(1)**.

## 4. Access and Traversal

**Access** means reading or writing one element by its index. With `scores = [95, 82, 74, 60, 88]`, `scores[3]` is 60. The address formula finds it in one step, so access is O(1).

Writing works the same way. `scores[3] = 65` replaces 60 with 65, also in O(1).

Valid indices are 0 to n − 1. Reading `scores[5]` in an array of 5 is **out of bounds**. Java, C#, Python and Go stop with an error. In C++ it is undefined behaviour, and you often get a garbage value.

### Traversal

**Traversal** means visiting every element once in order. Usually it is a loop from index 0 to n − 1. You use it to print, add up, count or look for something.

Example: add up the temperatures `[31, 28, 35, 29, 33]`. The loop keeps a running `total` that starts at 0.

| Step | i | temperatures[i] | total |
|---|---|---|---|
| 1 | 0 | 31 | 0 + 31 = 31 |
| 2 | 1 | 28 | 31 + 28 = 59 |
| 3 | 2 | 35 | 59 + 35 = 94 |
| 4 | 3 | 29 | 94 + 29 = 123 |
| 5 | 4 | 33 | 123 + 33 = **156** |

The total is 156 and the average is 156 / 5 = 31.2. Each element was visited exactly once, so traversal is O(n).

## 5. Insertion and Deletion

Elements sit side by side with no gaps, so you cannot squeeze a new value in between two others. Where you insert or delete decides the cost.

### At the End

Appending writes into the slot right after the last element. Nothing else moves, so it is O(1). For a dynamic array it is amortized O(1) because of the occasional resize.

Removing the last element only shrinks the length by 1. That is O(1).

### At the Start or in the Middle

To insert at index k, every element from k to the end must first move one slot right to open a gap. To delete at index k, every element after k must move one slot left to close the gap.

Example: delete index 2 from `[10, 20, 30, 40, 50]`. 30 is removed, then 40 and 50 each move one step left. The result is `[10, 20, 40, 50]`.

![Deleting 30 at index 2 from 10, 20, 30, 40, 50: 40 and 50 shift one step left, giving 10, 20, 40, 50](images/arrays-introduction/06-delete-middle-3ee2d144.png)

*Deleting from the middle shifts every later element one step left.*

The worst case is index 0, where all the other elements move. Remove index 0 from an array of 5,000 elements and 4,999 elements shift. That is O(n).

> 💡 **At the end it costs O(1). At the start or in the middle it costs O(n)** because every element after that position has to shift.

### Built-in Methods

In real code you call a library method and it does the shifting for you. The cost stays the same even though you do not see the loop. This program starts with `[10, 20, 40, 50]` and prints the array after each call.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

void show(const vector<int>& arr) {
    for (int i = 0; i < (int)arr.size(); i++) {
        cout << arr[i] << (i + 1 < (int)arr.size() ? " " : "\n");
    }
}

int main() {
    vector<int> arr = {10, 20, 40, 50};
    arr.insert(arr.begin() + 2, 30);
    show(arr);
    arr.push_back(60);
    show(arr);
    arr.insert(arr.begin(), 5);
    show(arr);
    arr.pop_back();
    show(arr);
    arr.erase(arr.begin());
    show(arr);
    arr.erase(arr.begin() + 2);
    show(arr);
    return 0;
}
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    static void show(List<Integer> arr) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < arr.size(); i++) {
            if (i > 0) {
                sb.append(" ");
            }
            sb.append(arr.get(i));
        }
        System.out.println(sb);
    }

    public static void main(String[] args) {
        List<Integer> arr = new ArrayList<>(List.of(10, 20, 40, 50));
        arr.add(2, 30);
        show(arr);
        arr.add(60);
        show(arr);
        arr.add(0, 5);
        show(arr);
        arr.remove(arr.size() - 1);
        show(arr);
        arr.remove(0);
        show(arr);
        arr.remove(2);
        show(arr);
    }
}
```

**python**

```python
def show(arr):
    print(" ".join(str(x) for x in arr))


def main():
    arr = [10, 20, 40, 50]
    arr.insert(2, 30)
    show(arr)
    arr.append(60)
    show(arr)
    arr.insert(0, 5)
    show(arr)
    arr.pop()
    show(arr)
    arr.pop(0)
    show(arr)
    del arr[2]
    show(arr)


if __name__ == "__main__":
    main()
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Show(List<int> arr)
    {
        Console.WriteLine(string.Join(" ", arr));
    }

    public static void Main()
    {
        List<int> arr = new List<int> { 10, 20, 40, 50 };
        arr.Insert(2, 30);
        Show(arr);
        arr.Add(60);
        Show(arr);
        arr.Insert(0, 5);
        Show(arr);
        arr.RemoveAt(arr.Count - 1);
        Show(arr);
        arr.RemoveAt(0);
        Show(arr);
        arr.RemoveAt(2);
        Show(arr);
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func insertAt(arr []int, i int, x int) []int {
	arr = append(arr, 0)
	copy(arr[i+1:], arr[i:])
	arr[i] = x
	return arr
}

func deleteAt(arr []int, i int) []int {
	return append(arr[:i], arr[i+1:]...)
}

func show(arr []int) {
	parts := make([]string, len(arr))
	for i, x := range arr {
		parts[i] = strconv.Itoa(x)
	}
	fmt.Println(strings.Join(parts, " "))
}

func main() {
	arr := []int{10, 20, 40, 50}
	arr = insertAt(arr, 2, 30)
	show(arr)
	arr = append(arr, 60)
	show(arr)
	arr = insertAt(arr, 0, 5)
	show(arr)
	arr = arr[:len(arr)-1]
	show(arr)
	arr = deleteAt(arr, 0)
	show(arr)
	arr = deleteAt(arr, 2)
	show(arr)
}
```

| Call | Array after | Cost |
|---|---|---|
| Insert 30 at index 2 | 10 20 30 40 50 | O(n) |
| Append 60 | 10 20 30 40 50 60 | O(1) amortized |
| Insert 5 at index 0 | 5 10 20 30 40 50 60 | O(n) |
| Remove the last | 5 10 20 30 40 50 | O(1) |
| Remove index 0 | 10 20 30 40 50 | O(n) |
| Remove index 2 | 10 20 40 50 | O(n) |

> **Note:** Python `pop(0)`, Java `remove(0)` and C# `RemoveAt(0)` look cheap but shift every element. If you need fast removal at the front, use a deque such as `collections.deque` or `ArrayDeque`.

## 6. Searching

Searching means finding the index of a value. How fast it can be depends on one thing. Is the array sorted?

### Linear Search

**Linear search** checks the elements one by one from index 0 until it finds the target. It works on any array, sorted or not.

Find 78 in `[45, 12, 78, 34, 23]`. First 45 ≠ 78, then 12 ≠ 78, and then 78 = 78. So 78 is found at index 2 after 3 checks.

In the worst case the target is last or missing, and all n elements are checked. That is O(n).

### Binary Search

If the array is **sorted**, **binary search** is much faster. It looks at the middle element and throws away the half that cannot contain the target.

Find 40 in `[10, 20, 30, 40, 50]`. Start with `left = 0` and `right = 4`. These are the two ends of the range that is still in play.

| Step | left | right | mid | arr[mid] | Action |
|---|---|---|---|---|---|
| 1 | 0 | 4 | 2 | 30 | 30 < 40, so left = 3 |
| 2 | 3 | 4 | 3 | 40 | Found, return 3 |

![Indices 0 to 2 ruled out, mid = 3 points at 40 which is the target, right = 4](images/arrays-introduction/07-binary-search-001d1bdf.png)

*After one check half the array is gone, and the second check finds 40.*

Each step halves the range, so n elements need at most about log₂ n + 1 checks. That is O(log n). For 1,000,000 elements it needs about 20 checks instead of 1,000,000.

> **Note:** Binary search on an unsorted array gives wrong answers without any error. Sort the array first, or use linear search.

## 7. Step by Step Example

Let us insert by hand, the way a library method does it inside. We have a static array with capacity 5 holding `[10, 20, 40, 50]`, so `size = 4` and slot 4 is empty. We want to insert 30 at index 2.

Start from the end and copy each element one slot to the right until the gap reaches index 2. Then write the new value. We go from the end so that no value is overwritten before it has been copied.

### The Starting Array

Index 2 holds 40 and index 3 holds 50. Both must move right. Slot 4 is free.

![Array 10, 20, 40, 50 with an empty slot at index 4; 40 and 50 must shift right](images/arrays-introduction/08-insert-start-f5b8932f.png)

*Before inserting, 40 and 50 sit where the new value needs room.*

### Move 50 One Slot Right

With `i = 4` we copy `arr[3]` into `arr[4]`. Now 50 is at index 4. For the moment it is also still at index 3.

![arr4 = arr3, so 50 is copied from index 3 into index 4](images/arrays-introduction/09-shift-50-35bb349d.png)

*First shift. 50 moves into the free slot.*

### Move 40 One Slot Right

With `i = 3` we copy `arr[2]` into `arr[3]`. Now 40 is at index 3. The loop stops here because the next `i` would be 2, which is the insert position.

![arr3 = arr2, so 40 is copied from index 2 into index 3, while 50 is already at index 4](images/arrays-introduction/10-shift-40-b597a261.png)

*Second shift. 40 moves right and the gap reaches index 2.*

### Write 30 Into the Gap

Write `arr[2] = 30` and increase `size` to 5. The array is now `[10, 20, 30, 40, 50]`.

![Final array 10, 20, 30, 40, 50 with 30 written at index 2 and size 5](images/arrays-introduction/11-insert-done-0280c421.png)

*30 fills the gap after 2 shifts and 1 write.*

| Step | i | Action | Array | size |
|---|---|---|---|---|
| 0 | none | Start | 10, 20, 40, 50, empty | 4 |
| 1 | 4 | arr[4] = arr[3] | 10, 20, 40, 50, 50 | 4 |
| 2 | 3 | arr[3] = arr[2] | 10, 20, 40, 40, 50 | 4 |
| 3 | none | arr[2] = 30 | 10, 20, 30, 40, 50 | 5 |

Two elements sat at or after index 2, so it took **2 shifts and 1 write**. Inserting at index 0 would shift all 4. In general, inserting at index k into n elements takes n − k shifts.

Deletion works the same way in reverse. Start at the deleted index and copy each next element one slot left. Then decrease `size`. Deleting index 2 from `[10, 20, 30, 40, 50]` gives back `[10, 20, 40, 50]` in 2 shifts.

> **Note:** Shifting right must go from the end backwards. If you start at index 2 and copy forwards, 40 overwrites 50 before 50 is saved, and the array ends up as 10, 20, 30, 40, 40.

## 8. Code Implementation

The program below writes each operation by hand on a fixed size array, so you can see the work that library methods hide. `insertAt` and `deleteAt` shift elements and return the new size. `linearSearch` and `binarySearch` return the index of the target, or −1 if it is missing. `printArray` traverses the first `size` elements.

C# uses PascalCase names such as `InsertAt` and `BinarySearch`. Python uses snake_case names such as `insert_at` and `binary_search`.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

int insertAt(vector<int>& arr, int size, int index, int value) {
    for (int i = size; i > index; i--) {
        arr[i] = arr[i - 1];
    }
    arr[index] = value;
    return size + 1;
}

int deleteAt(vector<int>& arr, int size, int index) {
    for (int i = index; i < size - 1; i++) {
        arr[i] = arr[i + 1];
    }
    return size - 1;
}

int linearSearch(const vector<int>& arr, int target) {
    for (int i = 0; i < (int)arr.size(); i++) {
        if (arr[i] == target) {
            return i;
        }
    }
    return -1;
}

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

void printArray(const vector<int>& arr, int size) {
    for (int i = 0; i < size; i++) {
        cout << arr[i] << (i + 1 < size ? " " : "\n");
    }
}

int main() {
    vector<int> arr = {10, 20, 40, 50, 0};
    int size = 4;

    cout << "Start: ";
    printArray(arr, size);

    size = insertAt(arr, size, 2, 30);
    cout << "After insert: ";
    printArray(arr, size);

    size = deleteAt(arr, size, 2);
    cout << "After delete: ";
    printArray(arr, size);

    vector<int> unsortedArr = {45, 12, 78, 34, 23};
    cout << "Linear search 78: index " << linearSearch(unsortedArr, 78) << endl;

    vector<int> sortedArr = {10, 20, 30, 40, 50};
    cout << "Binary search 40: index " << binarySearch(sortedArr, 40) << endl;

    return 0;
}
```

**java**

```java
public class Main {
    static int insertAt(int[] arr, int size, int index, int value) {
        for (int i = size; i > index; i--) {
            arr[i] = arr[i - 1];
        }
        arr[index] = value;
        return size + 1;
    }

    static int deleteAt(int[] arr, int size, int index) {
        for (int i = index; i < size - 1; i++) {
            arr[i] = arr[i + 1];
        }
        return size - 1;
    }

    static int linearSearch(int[] arr, int target) {
        for (int i = 0; i < arr.length; i++) {
            if (arr[i] == target) {
                return i;
            }
        }
        return -1;
    }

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

    static void printArray(int[] arr, int size) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < size; i++) {
            if (i > 0) {
                sb.append(" ");
            }
            sb.append(arr[i]);
        }
        System.out.println(sb);
    }

    public static void main(String[] args) {
        int[] arr = new int[5];
        arr[0] = 10;
        arr[1] = 20;
        arr[2] = 40;
        arr[3] = 50;
        int size = 4;

        System.out.print("Start: ");
        printArray(arr, size);

        size = insertAt(arr, size, 2, 30);
        System.out.print("After insert: ");
        printArray(arr, size);

        size = deleteAt(arr, size, 2);
        System.out.print("After delete: ");
        printArray(arr, size);

        int[] unsortedArr = {45, 12, 78, 34, 23};
        System.out.println("Linear search 78: index " + linearSearch(unsortedArr, 78));

        int[] sortedArr = {10, 20, 30, 40, 50};
        System.out.println("Binary search 40: index " + binarySearch(sortedArr, 40));
    }
}
```

**python**

```python
def insert_at(arr, size, index, value):
    for i in range(size, index, -1):
        arr[i] = arr[i - 1]
    arr[index] = value
    return size + 1


def delete_at(arr, size, index):
    for i in range(index, size - 1):
        arr[i] = arr[i + 1]
    return size - 1


def linear_search(arr, target):
    for i in range(len(arr)):
        if arr[i] == target:
            return i
    return -1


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


def print_array(arr, size):
    print(" ".join(str(arr[i]) for i in range(size)))


def main():
    arr = [10, 20, 40, 50, 0]
    size = 4

    print("Start: ", end="")
    print_array(arr, size)

    size = insert_at(arr, size, 2, 30)
    print("After insert: ", end="")
    print_array(arr, size)

    size = delete_at(arr, size, 2)
    print("After delete: ", end="")
    print_array(arr, size)

    unsorted_arr = [45, 12, 78, 34, 23]
    print("Linear search 78: index", linear_search(unsorted_arr, 78))

    sorted_arr = [10, 20, 30, 40, 50]
    print("Binary search 40: index", binary_search(sorted_arr, 40))


if __name__ == "__main__":
    main()
```

**csharp**

```csharp
using System;
using System.Text;

public class Program
{
    static int InsertAt(int[] arr, int size, int index, int value)
    {
        for (int i = size; i > index; i--)
        {
            arr[i] = arr[i - 1];
        }
        arr[index] = value;
        return size + 1;
    }

    static int DeleteAt(int[] arr, int size, int index)
    {
        for (int i = index; i < size - 1; i++)
        {
            arr[i] = arr[i + 1];
        }
        return size - 1;
    }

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

    static void PrintArray(int[] arr, int size)
    {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < size; i++)
        {
            if (i > 0)
            {
                sb.Append(' ');
            }
            sb.Append(arr[i]);
        }
        Console.WriteLine(sb.ToString());
    }

    public static void Main()
    {
        int[] arr = new int[5];
        arr[0] = 10;
        arr[1] = 20;
        arr[2] = 40;
        arr[3] = 50;
        int size = 4;

        Console.Write("Start: ");
        PrintArray(arr, size);

        size = InsertAt(arr, size, 2, 30);
        Console.Write("After insert: ");
        PrintArray(arr, size);

        size = DeleteAt(arr, size, 2);
        Console.Write("After delete: ");
        PrintArray(arr, size);

        int[] unsortedArr = { 45, 12, 78, 34, 23 };
        Console.WriteLine("Linear search 78: index " + LinearSearch(unsortedArr, 78));

        int[] sortedArr = { 10, 20, 30, 40, 50 };
        Console.WriteLine("Binary search 40: index " + BinarySearch(sortedArr, 40));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func insertAt(arr []int, size, index, value int) int {
	for i := size; i > index; i-- {
		arr[i] = arr[i-1]
	}
	arr[index] = value
	return size + 1
}

func deleteAt(arr []int, size, index int) int {
	for i := index; i < size-1; i++ {
		arr[i] = arr[i+1]
	}
	return size - 1
}

func linearSearch(arr []int, target int) int {
	for i := 0; i < len(arr); i++ {
		if arr[i] == target {
			return i
		}
	}
	return -1
}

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

func printArray(arr []int, size int) {
	parts := make([]string, size)
	for i := 0; i < size; i++ {
		parts[i] = strconv.Itoa(arr[i])
	}
	fmt.Println(strings.Join(parts, " "))
}

func main() {
	var arr [5]int
	arr[0], arr[1], arr[2], arr[3] = 10, 20, 40, 50
	size := 4

	fmt.Print("Start: ")
	printArray(arr[:], size)

	size = insertAt(arr[:], size, 2, 30)
	fmt.Print("After insert: ")
	printArray(arr[:], size)

	size = deleteAt(arr[:], size, 2)
	fmt.Print("After delete: ")
	printArray(arr[:], size)

	unsortedArr := []int{45, 12, 78, 34, 23}
	fmt.Println("Linear search 78: index", linearSearch(unsortedArr, 78))

	sortedArr := []int{10, 20, 30, 40, 50}
	fmt.Println("Binary search 40: index", binarySearch(sortedArr, 40))
}
```

| Line | Output |
|---|---|
| 1 | Start: 10 20 40 50 |
| 2 | After insert: 10 20 30 40 50 |
| 3 | After delete: 10 20 40 50 |
| 4 | Linear search 78: index 2 |
| 5 | Binary search 40: index 3 |

- The array has capacity 5 but `size` 4. `size` counts the slots that hold real values. The last slot starts as 0 and is not part of the array yet.
- `insertAt` moves `i` from `size` down to `index + 1` and copies `arr[i − 1]` into `arr[i]`, exactly as in the dry run. It assumes `size` is below the capacity.
- `deleteAt` moves `i` from `index` up to `size − 2` and copies `arr[i + 1]` into `arr[i]`, closing the gap from left to right.
- `linearSearch` returns as soon as it finds a match. If the loop ends without one, the target is missing and it returns −1.
- `binarySearch` computes `mid = left + (right − left) / 2`. This gives the same value as `(left + right) / 2` but cannot overflow when both indices are very large.
- The output matches the hand work. 30 lands at index 2 after 2 shifts. 78 is found at index 2 and 40 at index 3.

## 9. Common Array Patterns

Most array interview questions use a few standard patterns. Each one has its own doc. Here you get the short idea and one example of each, so you can recognise them.

### Two Pointers

Keep two indices, often one at each end, and move them toward each other based on what you see. Example: in the sorted array `[2, 3, 4, 8, 9, 13, 16, 20]`, find two numbers that add up to 24.

| Check | left | right | Sum | Action |
|---|---|---|---|---|
| 1 | 0 (value 2) | 7 (value 20) | 22 | 22 < 24, move left |
| 2 | 1 (value 3) | 7 (value 20) | 23 | 23 < 24, move left |
| 3 | 2 (value 4) | 7 (value 20) | 24 | Found the pair |

![Sorted array 2, 3, 4, 8, 9, 13, 16, 20 with left at index 2 (value 4) and right at index 7 (value 20). 4 + 20 = 24](images/arrays-introduction/12-two-pointers-fffa9a38.png)

*After 3 checks, 4 and 20 add up to the target 24.*

A sum that is too small means the left value is too small, so `left` moves right. A sum that is too big would move `right` left. Checking every pair is O(n²), but two pointers does it in O(n).

### Sliding Window

For a block of neighbouring elements, keep its sum and update it as the block slides. Add the element that enters and subtract the one that leaves. In `[3, 6, 2, 8, 5]` with a window of size 3, the first sum is 3 + 6 + 2 = 11. Next it becomes 11 − 3 + 8 = 16, and then 16 − 6 + 5 = 15.

### Prefix Sum

Build a running total once. `prefix[i]` is the sum of `arr[0]` to `arr[i]`. For `[3, 5, 7, 4, 5]` it is `[3, 8, 15, 19, 24]`.

Then the sum from index L to index R is `prefix[R] − prefix[L − 1]`, or just `prefix[R]` when L = 0.

![Array 3, 5, 7, 4, 5 with prefix sums 3, 8, 15, 19, 24; the sum from index 1 to 4 is 24 − 3 = 21](images/arrays-introduction/13-prefix-sum-48b5edfd.png)

*Any range sum is one subtraction of two prefix values.*

The sum from index 1 to 4 is prefix[4] − prefix[0] = 24 − 3 = 21. This matches 5 + 7 + 4 + 5 = 21. After an O(n) setup each query is O(1), instead of O(n) per query.

### Dynamic Programming

Dynamic programming stores the answer to each smaller problem in an array so it is never worked out twice. For the fewest coins from `[1, 3, 4]` that make 6, `dp[i]` holds the fewest coins for amount i.

Filling it from 0 to 6 gives `dp = [0, 1, 2, 1, 1, 2, 2]`. The answer is `dp[6] = 2`, using 3 + 3.

## 10. Time and Space Complexity

Every cost here comes from two facts. The address formula makes index access instant, and the no gaps rule forces shifting.

| Operation | Time | Space | Why |
|---|---|---|---|
| Access or update arr[i] | O(1) | O(1) | Address formula, one step |
| Traversal | O(n) | O(1) | Every element visited once |
| Append at the end | O(1) amortized | O(1) | No shifting, rare resize |
| Remove from the end | O(1) | O(1) | Only the length shrinks |
| Insert or delete at start or middle | O(n) | O(1) | Up to n elements shift |
| Linear search | O(n) | O(1) | May check every element |
| Binary search (sorted) | O(log n) | O(1) | The range halves each step |
| Resize of a dynamic array | O(n) | O(n) | Every value copied to a new block |

Access is O(1) because finding `arr[i]` is one multiply and one add, whatever i is.

Insert and delete in the middle are O(n) because of the shifting, while at the end nothing shifts. Amortized O(1) for appends is an average over many appends. The single append that triggers a resize still costs O(n).

Binary search is O(log n) because each check halves the range. Linear search and traversal are O(n) because they may touch every element.

The array itself takes O(n) space for n elements. A dynamic array may reserve up to about twice that, which is still O(n). The operations above need only O(1) extra space, apart from a resize.

## 11. Common Mistakes

These are the bugs beginners hit most often with arrays.

- **Off by one at the end.** A loop with `i ≤ n` reads `arr[n]`, one past the last element. Fix: the last index is n − 1, so loop while `i < n`.
- **Shifting in the wrong direction.** Copying forwards while making room overwrites values and gives 10, 20, 30, 40, 40 instead of 10, 20, 30, 40, 50. Fix: to open a gap, shift from the end backwards. To close a gap, shift from the gap forwards.
- **Binary search on an unsorted array.** It returns wrong answers with no error. Fix: sort the array first, or use linear search.
- **Thinking built-in insert or remove is free.** Calling `insert(0, x)` or `pop(0)` inside a loop of n steps costs O(n²). Fix: append at the end or use a deque for the front. You can also build a new array in one pass.
- **Mixing up length and capacity.** Capacity is reserved space, not stored values. In the manual array from the code, slots after `size` hold old or empty values. Fix: always loop up to the length.
- **Integer overflow in mid.** In C++, Java and C#, `(left + right) / 2` overflows when the sum passes about 2.1 billion. Fix: use `left + (right − left) / 2`.

## 12. When To Use It

Reach for an array when you see these signals.

- You need to read or update elements by their **position**, fast.
- The data is a **sequence** such as scores, prices or the characters of a string.
- The size is known in advance, or the data grows mostly **at the end**.
- You will loop over all elements, often many times. Arrays are fast to loop over because neighbours sit together in memory.
- The question says "given an array" or "subarray", which points to the patterns above.

![Decision chart. If you need fast access by index and few inserts or deletes at the front or middle, use an array. Otherwise consider a deque, a linked list or another structure](images/arrays-introduction/14-when-to-use-9c9f2397.png)

*Arrays win on index access; many front or middle changes call for another structure.*

### Classic Problems

- Running Sum of 1d Array, LeetCode 1480 (traversal and prefix sum)
- Remove Element, LeetCode 27 (deleting in place)
- Move Zeroes, LeetCode 283 (shifting elements)
- Binary Search, LeetCode 704 (search in a sorted array)
- Two Sum II (Input Array Is Sorted), LeetCode 167 (two pointers)

## 13. Key Takeaways

- An array stores values of the same type side by side in one block of memory, numbered by index from 0 to n − 1.
- address of arr[i] = base address + i × size of one element, so reading or writing any index is O(1).
- Static arrays have a fixed size. Dynamic arrays (vector, ArrayList, list, List, slice) track length and capacity and resize by copying, which makes appends amortized O(1).
- Insert or delete at the end is O(1). At the start or in the middle it is O(n), because elements must shift.
- Linear search is O(n) on any array. Binary search is O(log n) but needs a sorted array.
- Arrays are the base of two pointers, sliding window, prefix sum and dynamic programming.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Move Zeroes](https://leetcode.com/problems/move-zeroes/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Arrays/move-zeroes.md) |
| 2 | [Majority Element](https://leetcode.com/problems/majority-element/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Arrays/majority-element.md) |
| 3 | [Remove Duplicates from Sorted Array](https://leetcode.com/problems/remove-duplicates-from-sorted-array/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Two%20Pointers/remove-duplicates-from-sorted-array.md) |
| 4 | [Best Time to Buy and Sell Stock](https://leetcode.com/problems/best-time-to-buy-and-sell-stock/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Arrays/best-time-to-buy-and-sell-stock.md) |
| 5 | [Rotate Array](https://leetcode.com/problems/rotate-array/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Arrays/rotate-array.md) |
| 6 | [Product of Array Except Self](https://leetcode.com/problems/product-of-array-except-self/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Arrays/product-of-array-except-self.md) |
| 7 | [Best Time to Buy and Sell Stock II](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-ii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Greedy/best-time-to-buy-and-sell-stock-ii.md) |
| 8 | [Number of Zero-Filled Subarrays](https://leetcode.com/problems/number-of-zero-filled-subarrays/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Arrays/number-of-zero-filled-subarrays.md) |
| 9 | [Increasing Triplet Subsequence](https://leetcode.com/problems/increasing-triplet-subsequence/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Arrays/increasing-triplet-subsequence.md) |
| 10 | [First Missing Positive](https://leetcode.com/problems/first-missing-positive/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Arrays/first-missing-positive.md) |
