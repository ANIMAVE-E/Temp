# Introduction to Divide and Conquer

> Understand how dividing a problem into smaller subproblems makes complex tasks easier

Source: https://algorithmxlr8.io/dsa-topic/divide-and-conquer-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/divide-and-conquer-introduction-925016f71465a8e0162a.mp4)

[![Video lesson](images/divide-and-conquer-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/divide-and-conquer-introduction-925016f71465a8e0162a.mp4)

## Introduction

**Divide and conquer** is a way to solve a big problem by splitting it into smaller problems of the same kind. You solve each small problem and then join their answers into the answer for the big one.

Think of a teacher with a tall pile of exam papers to arrange by roll number. She splits the pile in half and gives each half to a helper. Each helper splits their half again and passes it on. Small piles are easy to arrange. Then the sorted piles are merged back together two at a time.

Merge sort, quick sort and binary search are all built on this idea. Many fast algorithms get their speed from it, and interviewers ask about it all the time.

By the end you will be able to split a problem into smaller copies of itself and write merge sort and quick sort on your own.

![The array 8, 3, 5, 1, 7, 2, 6, 4 is divided into two halves. Each half is sorted and the two sorted halves are combined into 1 to 8](images/divide-and-conquer-introduction/01-overview-7a78776d.png)

*Divide the array, sort each half the same way, then combine the answers.*

## 1. The Problem It Solves

Here is the problem we will use through the whole doc. Sort `arr = [8, 3, 5, 1, 7, 2, 6, 4]` in increasing order.

### The Naive Way

A simple method is **selection sort**. Find the smallest number and put it first. Then find the smallest of the rest and put it second. Repeat until every number is in place.

Finding the first smallest needs 7 comparisons. The next search needs 6, then 5 and so on. In total that is 7 + 6 + 5 + 4 + 3 + 2 + 1 = **28 comparisons**.

### Why the Naive Way Is Slow

For n numbers selection sort does n × (n − 1) ÷ 2 comparisons. That grows like n², so it is **O(n²)**. For n = 100,000 it is about 5 billion comparisons.

Now see what happens if we split first. Sorting a half of 4 numbers the same way costs 4 × 3 ÷ 2 = 6 comparisons. Joining the two sorted halves costs at most 7 more, as you will see in section 4. That is at most 19 instead of 28.

![8 numbers sorted in one go cost 28 comparisons. Split in half they cost 6 plus 6 for the halves and at most 7 for the merge, so at most 19](images/divide-and-conquer-introduction/02-split-helps-b52927ff.png)

*Splitting first already cuts the work from 28 to at most 19.*

The reason is the square. A problem of half the size costs about a quarter of the work. Two halves cost about half of the original, and the join is cheap. If splitting once helps, splitting again and again helps even more.

## 2. The Core Idea

Every divide and conquer algorithm has the same three steps.

- **Divide**: split the problem into smaller problems of the same kind.
- **Conquer**: solve each smaller problem with the same method. This is a **recursive call**, which means the function calls itself on a smaller input.
- **Combine**: join the small answers into the answer for the whole problem.

![Three boxes in a row. Divide splits into smaller parts, then Conquer solves each part the same way, then Combine joins the answers](images/divide-and-conquer-introduction/03-core-idea-f543b709.png)

*The three steps every divide and conquer algorithm follows.*

The splitting cannot go on forever. At some point a problem is so small that its answer is obvious. This is the **base case**. For sorting it is a list with 0 or 1 numbers, which is already sorted.

> 💡 **Split the problem into smaller copies and solve each copy the same way. Then combine the answers.** Stop splitting when the problem is small enough to answer directly.

Why is the answer correct? The base case is correct because one number is always sorted. If the combine step is correct, a bigger problem is solved correctly whenever its parts are. So correct answers climb from the smallest problems up to the full one.

Why is it fast? The combine step only has to join two answers that are already done. Merge sort joins two sorted halves in one pass. It never compares every pair of numbers, so it never pays the n² cost.

## 3. The Recursion Tree

Each call splits its input and makes new calls. Draw every call as a box and link it to the calls it makes. The picture you get is called a **recursion tree**.

The full problem is the **root** at the top. The base cases are the **leaves** at the bottom. Each row of the tree is a **level**.

### Splitting Down

Our array has 8 numbers. The first split gives two halves of 4. The next split cuts each half into pairs.

![8, 3, 5, 1, 7, 2, 6, 4 splits into 8, 3, 5, 1 and 7, 2, 6, 4. These split into the pairs 8, 3 and 5, 1 and 7, 2 and 6, 4](images/divide-and-conquer-introduction/04-split-tree-99b5ed40.png)

*Each level of the tree halves the size of the problems.*

Each pair splits once more into single numbers. A single number cannot be split, and it is already sorted. So the splitting stops there.

![The left half 8, 3, 5, 1 splits into 8, 3 and 5, 1 and then into the single numbers 8, 3, 5 and 1, which are the base cases](images/divide-and-conquer-introduction/05-base-case-1fe744e1.png)

*Single numbers are the leaves. They are the base case.*

The sizes go 8 → 4 → 2 → 1. Each split halves the size, and 8 can be halved only 3 times. In general there are about **log₂ n** levels of splitting. For n = 8 that is log₂ 8 = 3.

### Combining Back Up

Now the answers travel back up. Each box joins the two sorted lists that its children return.

![The sorted pairs 3, 8 and 1, 5 join into 1, 3, 5, 8. The pairs 2, 7 and 4, 6 join into 2, 4, 6, 7. These two join into 1 to 8](images/divide-and-conquer-introduction/06-merge-up-8b005972.png)

*Sorted answers are joined level by level until one sorted array is left.*

First the four pairs come back sorted as `[3, 8] [1, 5] [2, 7] [4, 6]`. Then the halves become `[1, 3, 5, 8]` and `[2, 4, 6, 7]`. The last join gives the sorted array.

> **Note:** Every divide and conquer algorithm makes a tree like this. Drawing it is the easiest way to trace the recursion by hand and to count the work.

## 4. Merge Sort

**Merge sort** is the purest divide and conquer algorithm. Here is how its three steps look.

- **Divide**: cut the array at the middle index `mid = n / 2`.
- **Conquer**: sort the left half and the right half with merge sort itself.
- **Combine**: **merge** the two sorted halves into one sorted array.

Finding the middle is easy. All the real work happens in the merge.

### How the Merge Works

We merge two sorted lists with two pointers. `i` points to the smallest unused number in `left` and `j` points to the smallest unused number in `right`.

Compare `left[i]` with `right[j]`. Copy the smaller one to the result and move that pointer one step. When one list runs out, copy the rest of the other list as it is.

Why does one comparison find the next number? Both lists are sorted. So the smallest number not yet used must sit at `i` or at `j`.

### Merge the Last Two Halves

Take the final merge from our tree. `left = [1, 3, 5, 8]` and `right = [2, 4, 6, 7]`. At the start `i` points to 1 and `j` points to 2.

1 is smaller than 2. So take 1 and move `i` to 3. Now compare 3 and 2. This time 2 is smaller, so take 2 and move `j` to 4.

![left 1, 3, 5, 8 with i at 3 and right 2, 4, 6, 7 with j at 2. Compare 3 and 2, take 2 and move j. Result is 1, 2](images/divide-and-conquer-introduction/07-merge-step-5677c5c8.png)

*Step 2 of the merge: 2 is smaller than 3, so it goes next.*

Keep going the same way. The table shows every step.

| Step | i at | j at | Compare | Take | Result |
|---|---|---|---|---|---|
| 1 | 1 | 2 | 1 vs 2 | 1 | 1 |
| 2 | 3 | 2 | 3 vs 2 | 2 | 1, 2 |
| 3 | 3 | 4 | 3 vs 4 | 3 | 1, 2, 3 |
| 4 | 5 | 4 | 5 vs 4 | 4 | 1 to 4 |
| 5 | 5 | 6 | 5 vs 6 | 5 | 1 to 5 |
| 6 | 8 | 6 | 8 vs 6 | 6 | 1 to 6 |
| 7 | 8 | 7 | 8 vs 7 | 7 | 1 to 7 |
| 8 | 8 | past end | none | 8 | 1 to 8 |

After step 7 `j` has moved past the end of `right`. The comparing loop stops and the leftover 8 is copied as it is.

![left 1, 3, 5, 8 with i at 8 and right used up. The rest of left, which is 8, is copied. Result is 1 to 8](images/divide-and-conquer-introduction/08-merge-end-a34bb6c6.png)

*When one list is used up the rest of the other list is copied.*

This merge did 7 comparisons for 8 numbers. A merge of n numbers in total never needs more than n − 1 comparisons, so merging is **O(n)**.

The whole sort of our array uses 17 comparisons. That is 4 for the pairs, 6 for building the two halves of 4 and 7 for the last merge. Selection sort needed 28.

> 💡 **To merge two sorted lists, always take the smaller of the two front numbers.** One pass is enough, so a merge costs O(n).

## 5. Quick Sort

**Quick sort** also splits the array in two. It does the hard work while dividing, so nothing is left to do when combining.

- **Divide**: pick a **pivot** value and **partition** the array. Partition means rearranging it so every number ≤ pivot comes before the pivot and every bigger number comes after it.
- **Conquer**: quick sort the part before the pivot and the part after it.
- **Combine**: nothing to do. Each side is sorted where it already sits.

Our code picks the last element as the pivot. This way of partitioning is called the **Lomuto partition**.

### Partition Around 6

Take `nums = [8, 3, 5, 1, 4, 7, 2, 6]`. The pivot is 6, the last number at index 7.

The variable `i` marks the last index of the small part. It starts at −1, which means the small part is empty. The index `j` scans from 0 to 6. When `nums[j] ≤ 6` we add 1 to `i` and swap `nums[j]` into index `i`.

| j | nums[j] | ≤ 6? | Action | Array after |
|---|---|---|---|---|
| 0 | 8 | no | nothing | 8, 3, 5, 1, 4, 7, 2, 6 |
| 1 | 3 | yes | i = 0, swap 0 and 1 | 3, 8, 5, 1, 4, 7, 2, 6 |
| 2 | 5 | yes | i = 1, swap 1 and 2 | 3, 5, 8, 1, 4, 7, 2, 6 |
| 3 | 1 | yes | i = 2, swap 2 and 3 | 3, 5, 1, 8, 4, 7, 2, 6 |
| 4 | 4 | yes | i = 3, swap 3 and 4 | 3, 5, 1, 4, 8, 7, 2, 6 |
| 5 | 7 | no | nothing | 3, 5, 1, 4, 8, 7, 2, 6 |
| 6 | 2 | yes | i = 4, swap 4 and 6 | 3, 5, 1, 4, 2, 7, 8, 6 |
| end | 6 | pivot | swap 5 and 7 | 3, 5, 1, 4, 2, **6**, 8, 7 |

After the loop every number at index 0 to 4 is ≤ 6. One last swap moves the pivot from index 7 to index `i + 1 = 5`. The function returns 5.

![8, 3, 5, 1, 4, 7, 2, 6 with pivot 6 becomes 3, 5, 1, 4, 2 which are all at most 6, then 6 at index 5, then 8, 7 which are bigger](images/divide-and-conquer-introduction/09-partition-e676e749.png)

*After the partition 6 sits at index 5 with smaller numbers on its left.*

6 is now in its **final place**. Five numbers are ≤ 6 and two are bigger. So in the sorted array 6 must sit at index 5, and it never moves again.

### Recurse on Both Sides

Quick sort now runs on index 0 to 4 and on index 6 to 7. Each side is partitioned the same way until a part has 0 or 1 numbers.

![Quick sort calls. 8, 3, 5, 1, 4, 7, 2, 6 with pivot 6 gives 3, 5, 1, 4, 2 and 8, 7. Pivot 2 gives 1 and 3, 4, 5. Pivot 5 gives 3, 4 and pivot 4 gives 3. Pivot 7 gives 8](images/divide-and-conquer-introduction/10-quick-tree-db42248c.png)

*Each pivot lands in its final place. The two sides are not always the same size.*

Look at the shape. The pivot 2 leaves only `[1]` on its left and `[3, 4, 5]` on its right. The split is not even. How even it is depends on the pivot, and that decides how fast quick sort runs.

| Step | Merge sort | Quick sort |
|---|---|---|
| Divide | cut at the middle | partition around a pivot, O(n) |
| Conquer | sort both halves | sort both sides |
| Combine | merge, O(n) | nothing |
| Split size | always even | depends on the pivot |

> **Note:** Quick sort works inside the same array and needs no extra lists. Merge sort builds new lists while merging. This is why quick sort is often faster in practice even though its worst case is worse.

## 6. Code Implementation

The program below has both algorithms. `mergeSort` returns a new sorted list and calls `merge` to join two sorted lists. `quickSort` sorts the array in place between index `low` and `high`. It calls `partition` to place one pivot. The `main` function runs both examples from this doc and prints the results.

C# uses PascalCase names. Python uses snake_case names and calls the result `sorted_arr`, because `sorted` is a built in function there.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

vector<int> merge(const vector<int>& left, const vector<int>& right) {
    vector<int> result;
    int i = 0, j = 0;
    int n1 = left.size(), n2 = right.size();

    while (i < n1 && j < n2) {
        if (left[i] <= right[j]) {
            result.push_back(left[i]);
            i++;
        } else {
            result.push_back(right[j]);
            j++;
        }
    }

    while (i < n1) {
        result.push_back(left[i]);
        i++;
    }

    while (j < n2) {
        result.push_back(right[j]);
        j++;
    }

    return result;
}

vector<int> mergeSort(const vector<int>& arr) {
    if (arr.size() <= 1) return arr;

    int mid = arr.size() / 2;

    vector<int> left(arr.begin(), arr.begin() + mid);
    vector<int> right(arr.begin() + mid, arr.end());

    left = mergeSort(left);
    right = mergeSort(right);

    return merge(left, right);
}

int partition(vector<int>& arr, int low, int high) {
    int pivot = arr[high];
    int i = low - 1;

    for (int j = low; j < high; j++) {
        if (arr[j] <= pivot) {
            i++;
            swap(arr[i], arr[j]);
        }
    }

    swap(arr[i + 1], arr[high]);
    return i + 1;
}

void quickSort(vector<int>& arr, int low, int high) {
    if (low < high) {
        int pivotIdx = partition(arr, low, high);

        quickSort(arr, low, pivotIdx - 1);
        quickSort(arr, pivotIdx + 1, high);
    }
}

int main() {
    vector<int> arr = {8, 3, 5, 1, 7, 2, 6, 4};
    vector<int> sorted = mergeSort(arr);
    cout << "Merge sort:";
    for (int x : sorted) {
        cout << " " << x;
    }
    cout << endl;

    vector<int> nums = {8, 3, 5, 1, 4, 7, 2, 6};
    quickSort(nums, 0, nums.size() - 1);
    cout << "Quick sort:";
    for (int x : nums) {
        cout << " " << x;
    }
    cout << endl;

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static List<Integer> merge(List<Integer> left, List<Integer> right) {
        List<Integer> result = new ArrayList<>();
        int i = 0, j = 0;

        while (i < left.size() && j < right.size()) {
            if (left.get(i) <= right.get(j)) {
                result.add(left.get(i));
                i++;
            } else {
                result.add(right.get(j));
                j++;
            }
        }

        while (i < left.size()) {
            result.add(left.get(i));
            i++;
        }

        while (j < right.size()) {
            result.add(right.get(j));
            j++;
        }

        return result;
    }

    public static List<Integer> mergeSort(List<Integer> arr) {
        if (arr.size() <= 1) return arr;

        int mid = arr.size() / 2;

        List<Integer> left = new ArrayList<>(arr.subList(0, mid));
        List<Integer> right = new ArrayList<>(arr.subList(mid, arr.size()));

        left = mergeSort(left);
        right = mergeSort(right);

        return merge(left, right);
    }

    public static int partition(int[] arr, int low, int high) {
        int pivot = arr[high];
        int i = low - 1;

        for (int j = low; j < high; j++) {
            if (arr[j] <= pivot) {
                i++;
                int temp = arr[i];
                arr[i] = arr[j];
                arr[j] = temp;
            }
        }

        int temp = arr[i + 1];
        arr[i + 1] = arr[high];
        arr[high] = temp;
        return i + 1;
    }

    public static void quickSort(int[] arr, int low, int high) {
        if (low < high) {
            int pivotIdx = partition(arr, low, high);

            quickSort(arr, low, pivotIdx - 1);
            quickSort(arr, pivotIdx + 1, high);
        }
    }

    public static void main(String[] args) {
        List<Integer> arr = new ArrayList<>(List.of(8, 3, 5, 1, 7, 2, 6, 4));
        List<Integer> sorted = mergeSort(arr);
        System.out.print("Merge sort:");
        for (int x : sorted) {
            System.out.print(" " + x);
        }
        System.out.println();

        int[] nums = {8, 3, 5, 1, 4, 7, 2, 6};
        quickSort(nums, 0, nums.length - 1);
        System.out.print("Quick sort:");
        for (int x : nums) {
            System.out.print(" " + x);
        }
        System.out.println();
    }
}

```

**python**

```python
def merge(left, right):
    result = []
    i, j = 0, 0

    while i < len(left) and j < len(right):
        if left[i] <= right[j]:
            result.append(left[i])
            i += 1
        else:
            result.append(right[j])
            j += 1

    while i < len(left):
        result.append(left[i])
        i += 1

    while j < len(right):
        result.append(right[j])
        j += 1

    return result


def merge_sort(arr):
    if len(arr) <= 1:
        return arr

    mid = len(arr) // 2

    left = merge_sort(arr[:mid])
    right = merge_sort(arr[mid:])

    return merge(left, right)


def partition(arr, low, high):
    pivot = arr[high]
    i = low - 1

    for j in range(low, high):
        if arr[j] <= pivot:
            i += 1
            arr[i], arr[j] = arr[j], arr[i]

    arr[i + 1], arr[high] = arr[high], arr[i + 1]
    return i + 1


def quick_sort(arr, low, high):
    if low < high:
        pivot_idx = partition(arr, low, high)

        quick_sort(arr, low, pivot_idx - 1)
        quick_sort(arr, pivot_idx + 1, high)


if __name__ == "__main__":
    arr = [8, 3, 5, 1, 7, 2, 6, 4]
    sorted_arr = merge_sort(arr)
    print("Merge sort:", *sorted_arr)

    nums = [8, 3, 5, 1, 4, 7, 2, 6]
    quick_sort(nums, 0, len(nums) - 1)
    print("Quick sort:", *nums)

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    public static List<int> Merge(List<int> left, List<int> right)
    {
        List<int> result = new List<int>();
        int i = 0, j = 0;

        while (i < left.Count && j < right.Count)
        {
            if (left[i] <= right[j])
            {
                result.Add(left[i]);
                i++;
            }
            else
            {
                result.Add(right[j]);
                j++;
            }
        }

        while (i < left.Count)
        {
            result.Add(left[i]);
            i++;
        }

        while (j < right.Count)
        {
            result.Add(right[j]);
            j++;
        }

        return result;
    }

    public static List<int> MergeSort(List<int> arr)
    {
        if (arr.Count <= 1) return arr;

        int mid = arr.Count / 2;

        List<int> left = arr.GetRange(0, mid);
        List<int> right = arr.GetRange(mid, arr.Count - mid);

        left = MergeSort(left);
        right = MergeSort(right);

        return Merge(left, right);
    }

    public static int Partition(int[] arr, int low, int high)
    {
        int pivot = arr[high];
        int i = low - 1;

        for (int j = low; j < high; j++)
        {
            if (arr[j] <= pivot)
            {
                i++;
                int temp = arr[i];
                arr[i] = arr[j];
                arr[j] = temp;
            }
        }

        int last = arr[i + 1];
        arr[i + 1] = arr[high];
        arr[high] = last;
        return i + 1;
    }

    public static void QuickSort(int[] arr, int low, int high)
    {
        if (low < high)
        {
            int pivotIdx = Partition(arr, low, high);

            QuickSort(arr, low, pivotIdx - 1);
            QuickSort(arr, pivotIdx + 1, high);
        }
    }

    static void Main()
    {
        List<int> arr = new List<int> { 8, 3, 5, 1, 7, 2, 6, 4 };
        List<int> sorted = MergeSort(arr);
        Console.WriteLine("Merge sort: " + string.Join(" ", sorted));

        int[] nums = { 8, 3, 5, 1, 4, 7, 2, 6 };
        QuickSort(nums, 0, nums.Length - 1);
        Console.WriteLine("Quick sort: " + string.Join(" ", nums));
    }
}

```

**go**

```go
package main

import "fmt"

func merge(left, right []int) []int {
	result := []int{}
	i, j := 0, 0

	for i < len(left) && j < len(right) {
		if left[i] <= right[j] {
			result = append(result, left[i])
			i++
		} else {
			result = append(result, right[j])
			j++
		}
	}

	for i < len(left) {
		result = append(result, left[i])
		i++
	}

	for j < len(right) {
		result = append(result, right[j])
		j++
	}

	return result
}

func mergeSort(arr []int) []int {
	if len(arr) <= 1 {
		return arr
	}

	mid := len(arr) / 2

	left := mergeSort(arr[:mid])
	right := mergeSort(arr[mid:])

	return merge(left, right)
}

func partition(arr []int, low, high int) int {
	pivot := arr[high]
	i := low - 1

	for j := low; j < high; j++ {
		if arr[j] <= pivot {
			i++
			arr[i], arr[j] = arr[j], arr[i]
		}
	}

	arr[i+1], arr[high] = arr[high], arr[i+1]
	return i + 1
}

func quickSort(arr []int, low, high int) {
	if low < high {
		pivotIdx := partition(arr, low, high)

		quickSort(arr, low, pivotIdx-1)
		quickSort(arr, pivotIdx+1, high)
	}
}

func main() {
	arr := []int{8, 3, 5, 1, 7, 2, 6, 4}
	sorted := mergeSort(arr)
	fmt.Print("Merge sort:")
	for _, x := range sorted {
		fmt.Print(" ", x)
	}
	fmt.Println()

	nums := []int{8, 3, 5, 1, 4, 7, 2, 6}
	quickSort(nums, 0, len(nums)-1)
	fmt.Print("Quick sort:")
	for _, x := range nums {
		fmt.Print(" ", x)
	}
	fmt.Println()
}

```

- The first line of `mergeSort` is the base case. A list of size ≤ 1 is returned as it is.
- `mid = n / 2` cuts at the middle. For 8 numbers `mid = 4`, so the halves are index 0 to 3 and index 4 to 7.
- In `merge` the first loop runs while both lists still have numbers. On a tie it takes from `left`. This keeps equal values in their original order, which makes merge sort **stable**.
- The two short loops after it copy whatever is left in one of the lists.
- In `partition` the loop runs `j` from `low` to `high − 1`. The pivot at `high` is not compared with itself.
- The final swap puts the pivot at `i + 1` and returns that index. `quickSort` then recurses on `low` to `pivotIdx − 1` and on `pivotIdx + 1` to `high`.
- The check that `low` is less than `high` is the base case of quick sort. A part with 0 or 1 numbers needs no work.
- Both output lines print 1 2 3 4 5 6 7 8, which matches the dry runs.

## 7. Time and Space Complexity

The running time of a divide and conquer algorithm is written as a **recurrence**. It is a formula that gives the time for size n using the time for smaller sizes.

For merge sort it is **T(n) = 2T(n/2) + O(n)**. In words, two sorts of half the size plus one merge of n numbers.

Read it on the tree one level at a time. On every level the merges together handle all n numbers once, so each level costs O(n). There are log₂ n levels. So the total is **O(n log n)**.

![Merging 1 plus 1 four times writes 8 numbers. Merging 2 plus 2 two times writes 8. Merging 4 plus 4 once writes 8. 3 levels times 8 is 24, which is n times log n](images/divide-and-conquer-introduction/11-levels-work-93becad0.png)

*Every level handles all 8 numbers, and there are log₂ 8 = 3 levels.*

For our 8 numbers there are 3 levels. Each level writes 8 numbers, so the merges write 24 numbers in total.

| Approach | Time | Space | Why |
|---|---|---|---|
| Selection sort (naive) | O(n²) | O(1) | about n²/2 comparisons |
| Merge sort | O(n log n) always | O(n) | log n levels of O(n) merging, plus new lists |
| Quick sort, average | O(n log n) | O(log n) | pivots split fairly evenly, stack is log n deep |
| Quick sort, worst | O(n²) | O(n) | pivot is always the smallest or largest |

Merge sort is O(n log n) on every input because it always splits at the middle. Its extra O(n) space comes from the new lists built while merging.

### Quick Sort Worst Case

Quick sort only follows the merge sort recurrence when the pivot lands near the middle. If the pivot is always the largest number, one side gets everything and the other side is empty.

![Sorted array 1, 2, 3, 4 with pivot 4 leaves 1, 2, 3 and nothing on the right. Then pivot 3 leaves 1, 2. Then pivot 2 leaves 1](images/divide-and-conquer-introduction/12-quick-worst-2a3ff55a.png)

*On a sorted array the last element pivot removes only one number per level.*

A sorted array `[1, 2, 3, 4]` shows this. With the last element as pivot the parts have 3 numbers, then 2, then 1. The comparisons are 3 + 2 + 1 = 6. That is n × (n − 1) ÷ 2 again, so the worst case is **O(n²)**.

The recursion is also n levels deep in this case. So the call stack uses O(n) space instead of O(log n).

> **Note:** Picking a random pivot makes the worst case very unlikely. Another common choice is the **median of three**. It takes the first, middle and last numbers and uses the middle value of the three as the pivot.

## 8. Common Mistakes

These are the bugs beginners hit most often with divide and conquer.

- **Missing the base case.** Without the size ≤ 1 check the function keeps calling itself and crashes with a stack overflow. Fix: write the base case first and test it with 0 and 1 elements.
- **Parts that do not get smaller.** If a range of 2 elements is split into 2 and 0, the same call repeats forever. Fix: check by hand that every part is strictly smaller than the whole.
- **Forgetting the leftovers in merge.** The main loop stops as soon as one list runs out. In our merge the 8 would be lost. Fix: always copy what is left from both lists.
- **Keeping the pivot in a recursive call.** Calling `quickSort(arr, low, pivotIdx)` keeps the pivot in the range. When the pivot is the largest number the range never shrinks. Fix: recurse on `pivotIdx − 1` and `pivotIdx + 1`.
- **A fixed pivot on sorted data.** The last element pivot turns a sorted array into the O(n²) case. Fix: use a random pivot or the median of three.
- **Splitting when the parts overlap.** Plain recursive Fibonacci splits fib(n) into fib(n − 1) and fib(n − 2). These parts solve the same smaller problems again and again, so the time becomes exponential. Fix: save each answer once with dynamic programming.

## 9. When To Use It

Look for these signals in the problem statement.

- The input can be cut into **smaller parts of the same kind**, such as two halves of an array or the two subtrees of a tree.
- The answer for the whole can be **built from the answers of the parts** with a cheap combine step.
- The parts are **independent**. Solving one part does not need another part, and no part is solved twice.
- A slow O(n²) idea exists and the limits hint that O(n log n) is expected.
- The input is sorted and half of it can be thrown away at each step. Binary search is this case with only one part left to solve.

![Decision: if the problem cannot split into smaller copies try another pattern. If it can and the parts are independent use divide and conquer. If the parts repeat use dynamic programming](images/divide-and-conquer-introduction/13-when-to-use-af7a39e4.png)

*First check that the problem splits into smaller copies, then check that the parts are independent.*

If the same small problem comes up again and again, use dynamic programming instead. It splits the problem in the same way but remembers each answer.

### Classic Problems

- Sort an Array, LeetCode 912 (merge sort or quick sort)
- Binary Search, LeetCode 704 (one half is thrown away each step)
- Maximum Subarray, LeetCode 53 (the divide and conquer version also checks the best sum that crosses the middle)
- Count inversions in an array (count them while merging in merge sort)
- Kth Largest Element in an Array, LeetCode 215 (quickselect uses the quick sort partition)

## 10. Key Takeaways

- Divide and conquer splits a problem into smaller problems of the same kind. It solves each one the same way and combines the answers.
- Every divide and conquer algorithm needs a base case. For sorting it is a list of 0 or 1 numbers.
- The calls form a recursion tree. Halving the input each time gives about log₂ n levels.
- Merge sort splits at the middle and does its work in the merge. It always runs in O(n log n) time and uses O(n) extra space.
- Quick sort does its work in the partition and has nothing to combine. It is O(n log n) on average but O(n²) when the pivot is always the smallest or largest.
- Use it when the parts are independent and easy to combine. If the parts overlap, use dynamic programming.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Convert Sorted List to Binary Search Tree](https://leetcode.com/problems/convert-sorted-list-to-binary-search-tree/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Divide%20And%20Conquer/convert-sorted-list-to-binary-search-tree.md) |
| 2 | [Construct Quad Tree](https://leetcode.com/problems/construct-quad-tree/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Divide%20And%20Conquer/construct-quad-tree.md) |
| 3 | [Maximum Binary Tree](https://leetcode.com/problems/maximum-binary-tree/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Divide%20And%20Conquer/maximum-binary-tree.md) |
