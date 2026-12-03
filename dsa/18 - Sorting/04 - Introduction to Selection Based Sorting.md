# Introduction to Selection Based Sorting

*Sorting › Selection Based Sorting*

> Selection Sort, Quick Sort, QuickSelect, and Heap Sort, the family that selects and places.

Source: https://algorithmxlr8.io/dsa-topic/sorting-selection-based

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/sorting-selection-based-61741c6e74d938257d22.mp4)

[![Video lesson](images/sorting-selection-based/video-poster.webp)](https://media.algorithmxlr8.io/dsa/sorting-selection-based-61741c6e74d938257d22.mp4)

## Introduction

**Selection based sorting** is a family of sorting methods that fix one element at a time. Each step **selects** one element and puts it in its **final sorted position**. After that the element never moves again.

Think of a teacher lining up students by height. She picks the shortest student and sends them to the front. That spot is now settled for good. Then she picks the shortest of the rest for the second spot, and so on.

This family gives you Selection Sort, Quick Sort and Heap Sort. It also gives you **QuickSelect**, which finds the kth smallest value without sorting the whole array. Quick Sort and kth largest questions come up in interviews all the time. Both grow from this one idea.

By the end of this doc you will be able to run each of these methods by hand and code them from memory.

![Selection based sorting splits into Selection Sort, Quick Sort and Heap Sort, and QuickSelect grows out of Quick Sort](images/sorting-selection-based/01-overview-773824da.png)

*Three sorts that fix one element per step, and QuickSelect built on Quick Sort.*

## 1. The Problem It Solves

We will use one array through the whole doc: `arr = [6, 3, 8, 1, 5]`. We want two things. First we want it sorted as 1, 3, 5, 6, 8. Then we want the **4th smallest** value. That is 6.

The plain way to sort is to scan the whole array for the smallest value, put it first, and repeat. Each scan looks at every remaining element. For n elements that is about n²/2 comparisons, which is **O(n²)**.

For the 4th smallest value the naive way is to sort everything and then read `arr[3]`. That costs O(n log n) with a good sort. Yet we only wanted one number. The other positions were sorted for nothing.

So we need smarter ways to choose the next element to fix. Quick Sort chooses a whole position in one pass. A heap hands over the largest value in O(log n). QuickSelect skips the half that cannot hold the answer.

## 2. The Core Idea

Split the array into two parts. The **placed** part holds elements already in their final positions. The **unsorted** part holds everything else.

Each step picks the one element that belongs at the next open position and moves it there. The placed part grows by one. The unsorted part shrinks by one.

![Array 1, 3, 8, 6, 5 where 1 and 3 are placed for good and 8, 6, 5 are still unsorted](images/sorting-selection-based/02-core-idea-5676e296.png)

*After two steps, 1 and 3 are fixed and we now choose the value for index 2.*

Why does this work? An element is in its final position when everything before it is smaller or equal and everything after it is bigger or equal. A placed element already meets this rule. Later steps only move elements inside the unsorted part, so they can never break it.

Each step fixes at least one element. So after at most n steps every element is placed and the array is sorted. The three sorts differ only in how they find the next element to fix.

> 💡 Pick one element, put it in its final position, and never touch it again. The faster you can pick, the faster the sort.

## 3. Selection Sort

**Selection Sort** is the simplest member. For each position `i` from left to right, it scans the unsorted part for the smallest value and swaps it into `arr[i]`.

The variable `smallest` stores the *index* of the smallest value seen so far in the scan. We store the index and not the value, because we need to know where to swap from.

![First pass on 6, 3, 8, 1, 5. i is 0 and the smallest value 1 sits at index 3, so arr0 and arr3 are swapped](images/sorting-selection-based/03-selection-pass-1-d4e9503b.png)

*Pass 1 finds 1 at index 3 and swaps it with the 6 at index 0.*

### All Four Passes

Here is every pass on `arr = [6, 3, 8, 1, 5]`. With 5 elements we need only 4 passes. When 4 elements are placed the last one has nowhere else to go.

| i | Scan range | Smallest found | Swap | Array after |
|---|---|---|---|---|
| 0 | index 0 to 4 | 1 at index 3 | 6 and 1 | 1, 3, 8, 6, 5 |
| 1 | index 1 to 4 | 3 at index 1 | none (same cell) | 1, 3, 8, 6, 5 |
| 2 | index 2 to 4 | 5 at index 4 | 8 and 5 | 1, 3, 5, 6, 8 |
| 3 | index 3 to 4 | 6 at index 3 | none (same cell) | 1, 3, 5, 6, 8 |

The passes made 4 + 3 + 2 + 1 = 10 comparisons. In general that is n(n − 1)/2. The count stays the same even when the input is already sorted, because every scan must check every remaining element.

> **Note:** Selection Sort does at most n − 1 swaps. That makes it useful when writing to memory is very costly, even though it always does O(n²) comparisons.

## 4. Quick Sort and Partition

Quick Sort picks an element called the **pivot** and finds its final position in one pass. That pass is called **partition**. It moves every value smaller than the pivot to the left side and leaves the rest on the right side. Then it drops the pivot between the two sides.

Once that is done the pivot is in its final position. Every value on its left is smaller and every value on its right is bigger or equal. So the pivot is placed for good, just like the smallest value in Selection Sort.

We use the **Lomuto partition**. It takes the last element `arr[hi]` as the pivot. Here `lo` and `hi` are the first and last indices of the part we are working on.

![Array 6, 3, 8, 1, 5 with pivot 5 at index 4, and i and j both at index 0](images/sorting-selection-based/04-partition-start-ab4b7ce5.png)

*Partition starts with pivot 5 and both i and j at index 0.*

Two indices move through the part. `j` walks from `lo` to `hi − 1` and checks each value. `i` marks the next free slot for a value smaller than the pivot.

- If `arr[j] < pivot`, swap `arr[i]` and `arr[j]`, then move `i` one step right.
- Otherwise do nothing and let `j` move on.
- When `j` reaches `hi`, swap `arr[i]` with the pivot at `arr[hi]` and return `i`.

Quick Sort then calls itself on the left side `lo` to `p − 1` and on the right side `p + 1` to `hi`. Here `p` is the index that partition returned. A part with 0 or 1 elements is already sorted, so the recursion stops there.

> 💡 After one partition the pivot sits in its final position. Everything left of it is smaller and everything right of it is not.

## 5. Step by Step Example

Let us partition `arr = [6, 3, 8, 1, 5]` with `lo = 0` and `hi = 4`. The pivot is `arr[4] = 5` and `i` starts at 0.

### Scan the Part

`j = 0` sees 6. 6 is not less than 5, so nothing happens. `j = 1` sees 3. 3 is less than 5, so we swap `arr[0]` and `arr[1]` and `i` becomes 1.

`j = 2` sees 8, which is not less than 5. `j = 3` sees 1, which is less than 5. We swap `arr[1]` and `arr[3]` and `i` becomes 2.

| j | arr[j] | Less than 5? | Action | i after | Array after |
|---|---|---|---|---|---|
| 0 | 6 | no | nothing | 0 | 6, 3, 8, 1, 5 |
| 1 | 3 | yes | swap arr[0] and arr[1] | 1 | 3, 6, 8, 1, 5 |
| 2 | 8 | no | nothing | 1 | 3, 6, 8, 1, 5 |
| 3 | 1 | yes | swap arr[1] and arr[3] | 2 | 3, 1, 8, 6, 5 |

![After the scan the array is 3, 1, 8, 6, 5. The values 3 and 1 are left of i = 2 and the pivot 5 is still at index 4](images/sorting-selection-based/05-partition-scan-73149b2b.png)

*The scan is over. 3 and 1 sit left of i and the pivot waits at the end.*

### Drop the Pivot

Now we swap `arr[i]` and `arr[hi]`, which means `arr[2]` and `arr[4]`. The array becomes 3, 1, 5, 6, 8 and partition returns `p = 2`.

![Array 3, 1, 5, 6, 8 with 5 in its final place at index 2, smaller values 3 and 1 on the left and bigger values 6 and 8 on the right](images/sorting-selection-based/06-partition-done-81ca9c28.png)

*5 is now at index 2, which is exactly where it sits in the sorted array.*

Check it against the sorted array 1, 3, 5, 6, 8. The value 5 really is at index 2. The left side 3, 1 is not sorted yet, but both values are smaller than 5. That is all partition promises.

### Recurse on Both Sides

The left side is index 0 to 1 with values 3, 1. The pivot is 1. 3 is not less than 1, so `i` stays 0 and we swap `arr[0]` with `arr[1]`. The part becomes 1, 3 and 1 lands at index 0. Both sides of it have at most one element, so they stop.

The right side is index 3 to 4 with values 6, 8. The pivot is 8. 6 is less than 8, so it swaps with itself and `i` becomes 4. The pivot then swaps with itself too, so 8 stays at index 4. The left side holds only 6 at index 3, so it stops.

![Recursion tree: 6, 3, 8, 1, 5 places 5 at index 2. Its left part 3, 1 places 1 at index 0 and its right part 6, 8 places 8 at index 4](images/sorting-selection-based/07-quick-sort-tree-d90dd2ed.png)

*Every call places one pivot. The leaves are single values or empty parts.*

The final array is **1, 3, 5, 6, 8**. Three partitions placed 5, 1 and 8. The values 3 and 6 were left alone in parts of size 1, so they were already in place.

## 6. QuickSelect

Partition tells us the exact final index of the pivot. So for the kth smallest value we do not need to sort both sides. The answer sits at index `k − 1` of the sorted array. We call that index `target`.

After each partition we compare `p` with `target`. If they are equal we are done. Otherwise the answer is on one side only and we throw the other side away. This method is called **QuickSelect**.

![Decision: if p equals target return arrp. Else if p is less than target set lo to p + 1, otherwise set hi to p − 1](images/sorting-selection-based/08-quickselect-rule-62420445.png)

*Each round keeps only the side that can still hold the target index.*

### Find the 4th Smallest

Take `arr = [6, 3, 8, 1, 5]` and `k = 4`, so `target = 3`. The first partition is the same as above. It gives 3, 1, 5, 6, 8 and `p = 2`.

![After the first partition, indices 0 to 2 are thrown away and the search continues on 6 and 8 at indices 3 and 4](images/sorting-selection-based/09-quickselect-first-97d1003e.png)

*p = 2 is left of the target 3, so only indices 3 and 4 stay.*

2 is less than 3, so we set `lo = 3`. The next partition runs on 6, 8 and puts 8 at `p = 4`. 4 is greater than 3, so we set `hi = 3`. The last partition runs on the single value 6 and returns `p = 3`, which equals the target.

| Round | lo | hi | Values in range | p | Decision |
|---|---|---|---|---|---|
| 1 | 0 | 4 | 6, 3, 8, 1, 5 | 2 | 2 < 3 so lo = 3 |
| 2 | 3 | 4 | 6, 8 | 4 | 4 > 3 so hi = 3 |
| 3 | 3 | 3 | 6 | 3 | 3 = 3 so return 6 |

The answer is **6**, the same as `arr[3]` in the sorted array. The values 3 and 1 on the left were never sorted, because they could not hold the answer.

> 💡 QuickSelect is Quick Sort that recurses into only one side. That cuts the average cost from O(n log n) to O(n).

> **Note:** QuickSelect changes the order of the input array. If the caller still needs the original order, pass in a copy.

## 7. Heap Sort

A **binary heap** is a complete binary tree stored in a plain array. The children of index `i` sit at `2i + 1` and `2i + 2`. In a **max heap** every parent is bigger than or equal to its children. So the largest value is always at index 0.

**Heap Sort** uses this to select the largest value again and again. It places each one at the end of the array. The sorted part grows from the right while the heap shrinks on the left.

### Build the Max Heap

**Sift down** fixes one node. Compare it with its bigger child. If the child is bigger, swap them and repeat from the child's index. Stop when the node is bigger than or equal to both children or has no children.

To build the heap we sift down every parent from the last one back to the root. The last parent is at index `n/2 − 1`, which is 1 here.

- Index 1 holds 3. Its children are 1 and 5. 5 is bigger, so swap. The array becomes 6, 5, 8, 1, 3.
- Index 0 holds 6. Its children are 5 and 8. 8 is bigger, so swap. The array becomes 8, 5, 6, 1, 3. The 6 is now at index 2 with no children, so it stops.

![Max heap tree with 8 at the root, 5 and 6 as its children, and 1 and 3 under 5. The array is 8, 5, 6, 1, 3](images/sorting-selection-based/10-max-heap-a4fcf410.png)

*The built max heap. The largest value 8 sits at index 0.*

### Move the Largest to the End

Swap `arr[0]` with the last cell of the heap. The largest value is now in its final position. Shrink the heap by one and sift the new root down.

![After the first round the array is 6, 5, 3, 1, 8. The 8 at index 4 is placed and indices 0 to 3 form a max heap with 6 on top](images/sorting-selection-based/11-heap-extract-aecd24c4.png)

*Round 1 places 8 at index 4. The heap of size 4 has 6 on top.*

| Round | Swap | After swap | After sift down | Heap size |
|---|---|---|---|---|
| 1 | 8 and 3 | 3, 5, 6, 1, 8 | 6, 5, 3, 1, 8 | 4 |
| 2 | 6 and 1 | 1, 5, 3, 6, 8 | 5, 1, 3, 6, 8 | 3 |
| 3 | 5 and 3 | 3, 1, 5, 6, 8 | 3, 1, 5, 6, 8 | 2 |
| 4 | 3 and 1 | 1, 3, 5, 6, 8 | 1, 3, 5, 6, 8 | 1 |

In round 3 the root 3 has one child 1 inside the heap, so it stays. After 4 rounds the array is **1, 3, 5, 6, 8**. A heap of size 1 is already sorted.

> 💡 Heap Sort is Selection Sort with a faster way to find the largest value. The heap gives it in O(log n) instead of an O(n) scan.

## 8. Code Implementation

The program below has all four methods. `selectionSort`, `quickSort` and `heapSort` sort the array in place. `quickSelect` returns the kth smallest value, where k starts at 1, and it returns −1 if k is out of range. `partition` and `siftDown` are the helpers. The `main` function runs each one on a fresh copy of 6, 3, 8, 1, 5.

C# uses PascalCase names and Python uses snake_case names. The logic is the same in all five languages.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

void selectionSort(vector<int>& arr) {
    int n = arr.size();
    for (int i = 0; i < n - 1; i++) {
        int smallest = i;
        for (int j = i + 1; j < n; j++) {
            if (arr[j] < arr[smallest]) {
                smallest = j;
            }
        }
        swap(arr[i], arr[smallest]);
    }
}

int partition(vector<int>& arr, int lo, int hi) {
    int pivot = arr[hi];
    int i = lo;
    for (int j = lo; j < hi; j++) {
        if (arr[j] < pivot) {
            swap(arr[i], arr[j]);
            i++;
        }
    }
    swap(arr[i], arr[hi]);
    return i;
}

void quickSort(vector<int>& arr, int lo, int hi) {
    if (lo >= hi) return;
    int p = partition(arr, lo, hi);
    quickSort(arr, lo, p - 1);
    quickSort(arr, p + 1, hi);
}

int quickSelect(vector<int>& arr, int k) {
    int lo = 0, hi = arr.size() - 1;
    int target = k - 1;
    while (lo <= hi) {
        int p = partition(arr, lo, hi);
        if (p == target) {
            return arr[p];
        } else if (p < target) {
            lo = p + 1;
        } else {
            hi = p - 1;
        }
    }
    return -1;
}

void siftDown(vector<int>& arr, int i, int size) {
    while (true) {
        int largest = i;
        int left = 2 * i + 1;
        int right = 2 * i + 2;
        if (left < size && arr[left] > arr[largest]) largest = left;
        if (right < size && arr[right] > arr[largest]) largest = right;
        if (largest == i) return;
        swap(arr[i], arr[largest]);
        i = largest;
    }
}

void heapSort(vector<int>& arr) {
    int n = arr.size();
    for (int i = n / 2 - 1; i >= 0; i--) {
        siftDown(arr, i, n);
    }
    for (int end = n - 1; end > 0; end--) {
        swap(arr[0], arr[end]);
        siftDown(arr, 0, end);
    }
}

void printArray(const vector<int>& arr) {
    for (int i = 0; i < (int)arr.size(); i++) {
        cout << arr[i] << (i + 1 < (int)arr.size() ? " " : "\n");
    }
}

int main() {
    vector<int> a = {6, 3, 8, 1, 5};
    selectionSort(a);
    printArray(a);

    vector<int> b = {6, 3, 8, 1, 5};
    quickSort(b, 0, b.size() - 1);
    printArray(b);

    vector<int> c = {6, 3, 8, 1, 5};
    cout << quickSelect(c, 4) << "\n";

    vector<int> d = {6, 3, 8, 1, 5};
    heapSort(d);
    printArray(d);
    return 0;
}

```

**java**

```java
public class Main {
    static void swap(int[] arr, int i, int j) {
        int temp = arr[i];
        arr[i] = arr[j];
        arr[j] = temp;
    }

    static void selectionSort(int[] arr) {
        int n = arr.length;
        for (int i = 0; i < n - 1; i++) {
            int smallest = i;
            for (int j = i + 1; j < n; j++) {
                if (arr[j] < arr[smallest]) {
                    smallest = j;
                }
            }
            swap(arr, i, smallest);
        }
    }

    static int partition(int[] arr, int lo, int hi) {
        int pivot = arr[hi];
        int i = lo;
        for (int j = lo; j < hi; j++) {
            if (arr[j] < pivot) {
                swap(arr, i, j);
                i++;
            }
        }
        swap(arr, i, hi);
        return i;
    }

    static void quickSort(int[] arr, int lo, int hi) {
        if (lo >= hi) return;
        int p = partition(arr, lo, hi);
        quickSort(arr, lo, p - 1);
        quickSort(arr, p + 1, hi);
    }

    static int quickSelect(int[] arr, int k) {
        int lo = 0, hi = arr.length - 1;
        int target = k - 1;
        while (lo <= hi) {
            int p = partition(arr, lo, hi);
            if (p == target) {
                return arr[p];
            } else if (p < target) {
                lo = p + 1;
            } else {
                hi = p - 1;
            }
        }
        return -1;
    }

    static void siftDown(int[] arr, int i, int size) {
        while (true) {
            int largest = i;
            int left = 2 * i + 1;
            int right = 2 * i + 2;
            if (left < size && arr[left] > arr[largest]) largest = left;
            if (right < size && arr[right] > arr[largest]) largest = right;
            if (largest == i) return;
            swap(arr, i, largest);
            i = largest;
        }
    }

    static void heapSort(int[] arr) {
        int n = arr.length;
        for (int i = n / 2 - 1; i >= 0; i--) {
            siftDown(arr, i, n);
        }
        for (int end = n - 1; end > 0; end--) {
            swap(arr, 0, end);
            siftDown(arr, 0, end);
        }
    }

    static void printArray(int[] arr) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < arr.length; i++) {
            if (i > 0) sb.append(" ");
            sb.append(arr[i]);
        }
        System.out.println(sb);
    }

    public static void main(String[] args) {
        int[] a = {6, 3, 8, 1, 5};
        selectionSort(a);
        printArray(a);

        int[] b = {6, 3, 8, 1, 5};
        quickSort(b, 0, b.length - 1);
        printArray(b);

        int[] c = {6, 3, 8, 1, 5};
        System.out.println(quickSelect(c, 4));

        int[] d = {6, 3, 8, 1, 5};
        heapSort(d);
        printArray(d);
    }
}

```

**python**

```python
def selection_sort(arr):
    n = len(arr)
    for i in range(n - 1):
        smallest = i
        for j in range(i + 1, n):
            if arr[j] < arr[smallest]:
                smallest = j
        arr[i], arr[smallest] = arr[smallest], arr[i]


def partition(arr, lo, hi):
    pivot = arr[hi]
    i = lo
    for j in range(lo, hi):
        if arr[j] < pivot:
            arr[i], arr[j] = arr[j], arr[i]
            i += 1
    arr[i], arr[hi] = arr[hi], arr[i]
    return i


def quick_sort(arr, lo, hi):
    if lo >= hi:
        return
    p = partition(arr, lo, hi)
    quick_sort(arr, lo, p - 1)
    quick_sort(arr, p + 1, hi)


def quick_select(arr, k):
    lo, hi = 0, len(arr) - 1
    target = k - 1
    while lo <= hi:
        p = partition(arr, lo, hi)
        if p == target:
            return arr[p]
        elif p < target:
            lo = p + 1
        else:
            hi = p - 1
    return -1


def sift_down(arr, i, size):
    while True:
        largest = i
        left = 2 * i + 1
        right = 2 * i + 2
        if left < size and arr[left] > arr[largest]:
            largest = left
        if right < size and arr[right] > arr[largest]:
            largest = right
        if largest == i:
            return
        arr[i], arr[largest] = arr[largest], arr[i]
        i = largest


def heap_sort(arr):
    n = len(arr)
    for i in range(n // 2 - 1, -1, -1):
        sift_down(arr, i, n)
    for end in range(n - 1, 0, -1):
        arr[0], arr[end] = arr[end], arr[0]
        sift_down(arr, 0, end)


if __name__ == "__main__":
    a = [6, 3, 8, 1, 5]
    selection_sort(a)
    print(*a)

    b = [6, 3, 8, 1, 5]
    quick_sort(b, 0, len(b) - 1)
    print(*b)

    c = [6, 3, 8, 1, 5]
    print(quick_select(c, 4))

    d = [6, 3, 8, 1, 5]
    heap_sort(d)
    print(*d)

```

**csharp**

```csharp
using System;

public class Program
{
    static void Swap(int[] arr, int i, int j)
    {
        int temp = arr[i];
        arr[i] = arr[j];
        arr[j] = temp;
    }

    static void SelectionSort(int[] arr)
    {
        int n = arr.Length;
        for (int i = 0; i < n - 1; i++)
        {
            int smallest = i;
            for (int j = i + 1; j < n; j++)
            {
                if (arr[j] < arr[smallest])
                {
                    smallest = j;
                }
            }
            Swap(arr, i, smallest);
        }
    }

    static int Partition(int[] arr, int lo, int hi)
    {
        int pivot = arr[hi];
        int i = lo;
        for (int j = lo; j < hi; j++)
        {
            if (arr[j] < pivot)
            {
                Swap(arr, i, j);
                i++;
            }
        }
        Swap(arr, i, hi);
        return i;
    }

    static void QuickSort(int[] arr, int lo, int hi)
    {
        if (lo >= hi) return;
        int p = Partition(arr, lo, hi);
        QuickSort(arr, lo, p - 1);
        QuickSort(arr, p + 1, hi);
    }

    static int QuickSelect(int[] arr, int k)
    {
        int lo = 0, hi = arr.Length - 1;
        int target = k - 1;
        while (lo <= hi)
        {
            int p = Partition(arr, lo, hi);
            if (p == target)
            {
                return arr[p];
            }
            else if (p < target)
            {
                lo = p + 1;
            }
            else
            {
                hi = p - 1;
            }
        }
        return -1;
    }

    static void SiftDown(int[] arr, int i, int size)
    {
        while (true)
        {
            int largest = i;
            int left = 2 * i + 1;
            int right = 2 * i + 2;
            if (left < size && arr[left] > arr[largest]) largest = left;
            if (right < size && arr[right] > arr[largest]) largest = right;
            if (largest == i) return;
            Swap(arr, i, largest);
            i = largest;
        }
    }

    static void HeapSort(int[] arr)
    {
        int n = arr.Length;
        for (int i = n / 2 - 1; i >= 0; i--)
        {
            SiftDown(arr, i, n);
        }
        for (int end = n - 1; end > 0; end--)
        {
            Swap(arr, 0, end);
            SiftDown(arr, 0, end);
        }
    }

    static void PrintArray(int[] arr)
    {
        Console.WriteLine(string.Join(" ", arr));
    }

    static void Main()
    {
        int[] a = { 6, 3, 8, 1, 5 };
        SelectionSort(a);
        PrintArray(a);

        int[] b = { 6, 3, 8, 1, 5 };
        QuickSort(b, 0, b.Length - 1);
        PrintArray(b);

        int[] c = { 6, 3, 8, 1, 5 };
        Console.WriteLine(QuickSelect(c, 4));

        int[] d = { 6, 3, 8, 1, 5 };
        HeapSort(d);
        PrintArray(d);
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

func selectionSort(arr []int) {
	n := len(arr)
	for i := 0; i < n-1; i++ {
		smallest := i
		for j := i + 1; j < n; j++ {
			if arr[j] < arr[smallest] {
				smallest = j
			}
		}
		arr[i], arr[smallest] = arr[smallest], arr[i]
	}
}

func partition(arr []int, lo, hi int) int {
	pivot := arr[hi]
	i := lo
	for j := lo; j < hi; j++ {
		if arr[j] < pivot {
			arr[i], arr[j] = arr[j], arr[i]
			i++
		}
	}
	arr[i], arr[hi] = arr[hi], arr[i]
	return i
}

func quickSort(arr []int, lo, hi int) {
	if lo >= hi {
		return
	}
	p := partition(arr, lo, hi)
	quickSort(arr, lo, p-1)
	quickSort(arr, p+1, hi)
}

func quickSelect(arr []int, k int) int {
	lo, hi := 0, len(arr)-1
	target := k - 1
	for lo <= hi {
		p := partition(arr, lo, hi)
		if p == target {
			return arr[p]
		} else if p < target {
			lo = p + 1
		} else {
			hi = p - 1
		}
	}
	return -1
}

func siftDown(arr []int, i, size int) {
	for {
		largest := i
		left := 2*i + 1
		right := 2*i + 2
		if left < size && arr[left] > arr[largest] {
			largest = left
		}
		if right < size && arr[right] > arr[largest] {
			largest = right
		}
		if largest == i {
			return
		}
		arr[i], arr[largest] = arr[largest], arr[i]
		i = largest
	}
}

func heapSort(arr []int) {
	n := len(arr)
	for i := n/2 - 1; i >= 0; i-- {
		siftDown(arr, i, n)
	}
	for end := n - 1; end > 0; end-- {
		arr[0], arr[end] = arr[end], arr[0]
		siftDown(arr, 0, end)
	}
}

func printArray(arr []int) {
	parts := make([]string, len(arr))
	for i, x := range arr {
		parts[i] = fmt.Sprint(x)
	}
	fmt.Println(strings.Join(parts, " "))
}

func main() {
	a := []int{6, 3, 8, 1, 5}
	selectionSort(a)
	printArray(a)

	b := []int{6, 3, 8, 1, 5}
	quickSort(b, 0, len(b)-1)
	printArray(b)

	c := []int{6, 3, 8, 1, 5}
	fmt.Println(quickSelect(c, 4))

	d := []int{6, 3, 8, 1, 5}
	heapSort(d)
	printArray(d)
}

```

The program prints `1 3 5 6 8` three times and `6` once, matching the dry runs.

- `selectionSort` runs `i` only up to `n − 2`. When n − 1 values are placed the last one is already right.
- In `partition` every index before `i` holds a value smaller than the pivot. The final swap puts the pivot right after them.
- `quickSort` stops when `lo >= hi`, which means the part has 0 or 1 elements.
- `quickSelect` uses a loop instead of recursion. It moves `lo` or `hi` past the pivot so the range always shrinks.
- `siftDown` takes a `size` argument. Cells at `size` and beyond are already placed and must not be touched.
- `heapSort` builds the heap from index `n/2 − 1` down to 0. Then each round swaps the root to `end` and sifts down inside a heap of size `end`.

## 9. Time and Space Complexity

All four methods sort in place, so none of them needs a second array. They differ in how much work it takes to pick the next element.

| Approach | Time | Space | Why |
|---|---|---|---|
| Selection Sort | O(n²) in every case | O(1) | n(n − 1)/2 comparisons, even on sorted input |
| Quick Sort | O(n log n) average, O(n²) worst | O(log n) average, O(n) worst | O(n) work per level of recursion. Bad pivots make n levels |
| QuickSelect | O(n) average, O(n²) worst | O(1) | n + n/2 + n/4 + ... is at most 2n |
| Heap Sort | O(n log n) in every case | O(1) | Build is O(n), then n − 1 sift downs of O(log n) |

Quick Sort is fast when the pivot splits the part into two halves of similar size. Then there are about log n levels and each level does O(n) work in total. Its space is the recursion stack, which is as deep as the number of levels.

The worst case comes when the pivot is always the smallest or largest value. Each partition then removes only one element. With the last element as pivot this happens on an array that is **already sorted**. The sum n + (n − 1) + ... + 1 gives O(n²).

QuickSelect keeps only one side. With good pivots the range halves each round, so the total work is about 2n. It runs as a loop, so it needs no stack.

### None of These Is Stable

A sort is **stable** if equal values keep their original order. These four methods swap values across long distances, so they are not stable.

Here is a small case. Sort 5a, 5b, 2 with Selection Sort, where both 5s are equal. Pass 1 swaps 5a with 2 and gives 2, 5b, 5a. The two 5s have changed order.

## 10. Common Mistakes

These are the bugs beginners hit most often with this family.

- **Storing the smallest value instead of its index.** Then you cannot swap it into place. Fix: keep `smallest` as an index and compare `arr[j] < arr[smallest]`.
- **Forgetting the final pivot swap.** Without `swap(arr[i], arr[hi])` the pivot never reaches index `i`, so `p` is wrong. Fix: always end partition with that swap and return `i`.
- **Recursing on the pivot again.** Calling `quickSort(arr, lo, p)` can loop forever. Fix: the pivot is placed, so recurse on `lo` to `p − 1` and `p + 1` to `hi`.
- **Using k as an index in QuickSelect.** The 4th smallest value is at index 3, not 4. Fix: set `target = k − 1` before the loop.
- **Trusting the last element as pivot on sorted input.** Sorted or nearly sorted data makes it O(n²). Many equal values hurt too, because they all go to one side. Fix: pick a random index, swap it to `hi`, then partition.
- **Sifting down past the heap.** If `siftDown` checks children at or beyond `end`, it pulls placed values back into the heap. Fix: pass the current heap size and test `child < size`.

## 11. When To Use It

Look for these signals in the problem statement.

- It asks for the **kth smallest** or **kth largest** value, or the **top k** items. QuickSelect or a heap fits better than a full sort.
- It asks you to **sort an array** yourself, often with a note that built in sorts are not allowed. Quick Sort or Heap Sort is the usual answer.
- It needs O(n log n) in the worst case with O(1) extra space. That is Heap Sort.
- It asks you to **split** an array around a value, such as smaller left and bigger right. That is the partition step on its own.
- Stability does not matter, since none of these methods keeps equal values in order.

![Decision: if only one kth value is needed use QuickSelect. If the whole array must be sorted, use Heap Sort when O(n log n) worst case is needed, otherwise Quick Sort](images/sorting-selection-based/12-when-to-use-85fcb7fa.png)

*First ask if you need the whole array sorted, then how bad the worst case may be.*

Real libraries mix these ideas. C++ `std::sort` uses introsort, which runs Quick Sort and switches to Heap Sort when the recursion gets too deep. Java sorts primitive arrays with a dual pivot Quick Sort. Python uses Timsort instead, which is a stable merge based sort.

### Classic Problems

- Sort an Array, LeetCode 912 (Quick Sort or Heap Sort)
- Kth Largest Element in an Array, LeetCode 215 (QuickSelect or a heap of size k)
- Top K Frequent Elements, LeetCode 347 (count, then QuickSelect or a heap)
- K Closest Points to Origin, LeetCode 973 (QuickSelect on distance)
- Top K Frequent Words, LeetCode 692 (count, then a heap)

## 12. Key Takeaways

- Selection based sorts fix one element in its final position per step and never move it again.
- Selection Sort scans for the smallest value each time. It is simple but always O(n²).
- Quick Sort uses partition to place a pivot in one pass, then sorts both sides. It is O(n log n) on average and O(n²) with bad pivots.
- QuickSelect partitions but keeps only the side that holds index k − 1. It finds the kth smallest in O(n) on average.
- Heap Sort builds a max heap and moves the largest value to the end each round. It is O(n log n) in every case with O(1) space.
- None of these sorts is stable, so pick a merge based sort when equal values must keep their order.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Kth Largest Element in an Array (QuickSelect)](https://leetcode.com/problems/kth-largest-element-in-an-array/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sorting/kth-largest-element-in-an-array.md) |
| 2 | [Kth Largest Element in an Array](https://leetcode.com/problems/kth-largest-element-in-an-array/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sorting/kth-largest-element-in-an-array.md) |
| 3 | [Top K Frequent Words](https://leetcode.com/problems/top-k-frequent-words/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Heaps/top-k-frequent-words.md) |
| 4 | [Sort Characters By Frequency](https://leetcode.com/problems/sort-characters-by-frequency/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Hash%20Tables/sort-characters-by-frequency.md) |
