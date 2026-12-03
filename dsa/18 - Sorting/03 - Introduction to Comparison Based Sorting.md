# Introduction to Comparison Based Sorting

*Sorting › Comparison Based Sorting*

> How comparison sorts work, why O(n log n) is their limit, and Merge Sort as the flagship.

Source: https://algorithmxlr8.io/dsa-topic/sorting-comparison-based

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/sorting-comparison-based-c9335ada1de991ad5e20.mp4)

[![Video lesson](images/sorting-comparison-based/video-poster.webp)](https://media.algorithmxlr8.io/dsa/sorting-comparison-based-c9335ada1de991ad5e20.mp4)

## Introduction

A **comparison based sort** puts items in order by asking one question again and again: is this item smaller than that one? It never looks inside a value. It only compares two items at a time.

Think of a teacher lining up students by height without a measuring tape. She can only stand two students side by side and see who is shorter. With enough such checks the whole line ends up in order.

Bubble sort and insertion sort work this way. Merge sort, quick sort and heap sort do too. The built in sort of every popular language is a comparison sort as well. Interviewers love this family because it shows how a clever plan turns O(n²) work into **O(n log n)**.

By the end you will know why no comparison sort can beat O(n log n) and you will be able to write merge sort by hand.

![The unsorted array 5, 2, 4, 6, 1, 3 becomes 1, 2, 3, 4, 5, 6 by asking only whether a is less than b](images/sorting-comparison-based/01-overview-cc191d9b.png)

*Every comparison sort reaches the sorted order by asking only is a < b.*

## 1. The Problem It Solves

We will use one array through the whole doc: `arr = [5, 2, 4, 6, 1, 3]`. The goal is the increasing order 1, 2, 3, 4, 5, 6. The only tool we may use is a **comparison**. That means asking whether one item is smaller than another.

Why limit ourselves to comparisons? Because a comparison works on anything that has an order. Numbers, names, dates and custom objects can all be compared. So one sorting method then works for every kind of data.

### The Naive Way

The first idea most people have is to compare neighbours. Walk through the array and swap any two neighbours that are in the wrong order. One such walk is called a **pass**. Repeat passes until nothing is out of order. This method is called **bubble sort**.

Each pass pushes the largest unplaced value to the end. So the next pass can skip the cells already fixed at the end. For our 6 numbers the passes make 5, 4, 3, 2 and 1 comparisons.

![Five bubble sort passes on 6 numbers make 5, 4, 3, 2 and 1 comparisons, 15 in total](images/sorting-comparison-based/02-naive-passes-12a14c2f.png)

*Bubble sort on 6 numbers makes 15 comparisons.*

### Why the Naive Way Is Slow

For n items this is (n − 1) + (n − 2) + ... + 1 = n(n − 1) / 2 comparisons in the worst case. That is **O(n²)**.

For n = 100,000 that is about 5 billion comparisons. The trouble is that each comparison only fixes one pair of neighbours. A value far from its place needs many small steps to get there.

## 2. The Core Idea

Every comparison has only two answers: yes or no. So a comparison sort is really a game of yes or no questions. The array starts in one of many possible orders and each answer rules some of them out.

How many orders are possible? n items can be arranged in n! ways. We read n! as **n factorial**. It means n × (n − 1) × ... × 1. Three items a, b and c have 3! = 6 orders. The sort must find the one order that is sorted.

We can draw every possible run of a sort as a **decision tree**. Each box is a comparison and each edge is its answer. Each leaf at the bottom is one final order. Here is the tree for three items with a = 5, b = 2 and c = 4. These are the first three numbers of our array.

![Decision tree for three items with six leaves. For 5, 2 and 4 the answers are no then no then yes. The path ends at the order 2, 4, 5](images/sorting-comparison-based/03-decision-tree-1da20933.png)

*Three answers lead to the sorted order 2, 4, 5.*

The **height** of the tree is the number of comparisons on its longest path. A tree of height h has at most 2ʰ leaves, because each level can at most double the count. To hold 6 leaves we need 2ʰ ≥ 6, so h ≥ 3. No method can sort every set of three items with fewer than 3 comparisons in the worst case.

> 💡 **Any comparison sort needs at least log₂(n!) comparisons in the worst case.** log₂(n!) grows like n log n, so O(n log n) is the speed limit for comparison sorting.

Why does log₂(n!) grow like n log n? Half of the factors in n! are at least n/2. So n! is at least n/2 multiplied by itself n/2 times. Taking log₂ gives at least (n/2) × log₂(n/2), which grows like n log n.

| n | Orders n! | log₂(n!) | Fewest comparisons in the worst case |
|---|---|---|---|
| 3 | 6 | 2.58 | 3 |
| 4 | 24 | 4.58 | 5 |
| 6 | 720 | 9.49 | 10 |
| 10 | 3,628,800 | 21.79 | 22 |

So our 6 numbers need at least 10 comparisons in the worst case. Bubble sort used 15 on this array. Merge sort comes next and uses only 11.

## 3. How Merge Sort Works

**Merge sort** reaches the O(n log n) limit in every case. It uses **divide and conquer**. That means breaking a problem into smaller copies of itself, solving them and joining the answers.

- **Divide**: split the range `lo` to `hi` at `mid` into two halves.
- **Conquer**: sort each half by calling merge sort on it again. A piece with one item is already sorted, so the calls stop there.
- **Combine**: merge the two sorted halves into one sorted range.

### Divide Until Pieces Have One Item

Here `lo` and `hi` are the first and last index of the part we sort. The middle is `mid = lo + (hi − lo) / 2` with integer division. For indices 0 to 5 that gives mid = 2. So the left half is 5, 2, 4 and the right half is 6, 1, 3.

The left half 0 to 2 splits at mid = 1 into 5, 2 and 4. The right half 3 to 5 splits at mid = 4 into 6, 1 and 3. Then 5, 2 and 6, 1 split once more.

![5, 2, 4, 6, 1, 3 splits into 5, 2, 4 and 6, 1, 3, then into 5, 2 and 4 and 6, 1 and 3, then into single items](images/sorting-comparison-based/04-divide-55ebd6a3.png)

*Splitting stops when every piece holds one item.*

### Merge Two Sorted Halves

The real work is the **merge**. Both halves are already sorted, so the smallest remaining item is always at the front of one of them. Keep a pointer `i` at the front of the left half and a pointer `j` at the front of the right half.

Compare `a[i]` with `a[j]` and copy the smaller one into a `temp` array. Move that pointer one step. When one half runs out, copy the rest of the other half. Then copy `temp` back into the array.

![Left half 2, 4, 5 and right half 1, 3, 6. 2 and 1 are taken, i points at 4 and j points at 3. 4 is bigger than 3, so 3 is taken and temp is 1, 2, 3](images/sorting-comparison-based/06-merge-step-70d3c22f.png)

*Mid merge: 4 is compared with 3 and the smaller 3 is taken.*

> 💡 **Each comparison in a merge places one item for good.** So merging m items costs at most m − 1 comparisons.

> **Note:** On a tie we take from the left half because the test is `a[i] <= a[j]`. This keeps equal items in their original order. Section 6 explains why that matters.

## 4. Step by Step Example

Let us sort `arr = [5, 2, 4, 6, 1, 3]` with merge sort and count every comparison. The splits are already done in the picture above. Now the merges run from the smallest pieces upwards.

### Merge the Left Half

Merge 5 with 2. 2 is smaller, so we get 2, 5 after 1 comparison.

Merge 2, 5 with 4. 2 against 4 takes 2. Then 5 against 4 takes 4. The right side is empty, so 5 is copied. We get 2, 4, 5 after 2 comparisons.

### Merge the Right Half

Merge 6 with 1. 1 is smaller, so we get 1, 6 after 1 comparison.

Merge 1, 6 with 3. 1 against 3 takes 1. Then 6 against 3 takes 3. The right side is empty, so 6 is copied. We get 1, 3, 6 after 2 comparisons.

![Single items merge into 2, 5 and 1, 6, then into 2, 4, 5 and 1, 3, 6, then into 1, 2, 3, 4, 5, 6](images/sorting-comparison-based/05-combine-db469480.png)

*Sorted pieces are merged upwards until one sorted array is left.*

### The Final Merge

Now merge the left half 2, 4, 5 with the right half 1, 3, 6. The table shows every comparison.

| Step | Compare | Take | temp |
|---|---|---|---|
| 1 | 2 vs 1 | 1 from right | 1 |
| 2 | 2 vs 3 | 2 from left | 1, 2 |
| 3 | 4 vs 3 | 3 from right | 1, 2, 3 |
| 4 | 4 vs 6 | 4 from left | 1, 2, 3, 4 |
| 5 | 5 vs 6 | 5 from left | 1, 2, 3, 4, 5 |
| 6 | left is empty | copy 6 | **1, 2, 3, 4, 5, 6** |

The final merge used 5 comparisons. Here is the whole run in one table.

| Merge | Halves | Result | Comparisons |
|---|---|---|---|
| 1 | 5 and 2 | 2, 5 | 1 |
| 2 | 2, 5 and 4 | 2, 4, 5 | 2 |
| 3 | 6 and 1 | 1, 6 | 1 |
| 4 | 1, 6 and 3 | 1, 3, 6 | 2 |
| 5 | 2, 4, 5 and 1, 3, 6 | 1, 2, 3, 4, 5, 6 | 5 |

In total 1 + 2 + 1 + 2 + 5 = **11 comparisons**. Bubble sort needed 15 on the same array. The gap grows fast with n because merge sort grows like n log n and bubble sort like n².

## 5. Insertion and Bubble Sort

Not every comparison sort is fast. The two simplest ones are still worth knowing. They are short to write and quick on small or nearly sorted data.

### Insertion Sort

**Insertion sort** works like sorting a hand of playing cards. The left part of the array is always sorted. Take the next item as the `key`. Shift every bigger item in the sorted part one step right and drop the key into the gap.

On our array the key 2 moves in front of 5. Then the key 4 moves in front of 5. The key 6 is already in place. The key 1 at index 4 is the interesting one.

![Array 2, 4, 5, 6, 1, 3 with key 1 at index 4. The cells 2, 4, 5, 6 shift right and 1 lands at index 0](images/sorting-comparison-based/07-insertion-key-2f721592.png)

*Key 1 is smaller than 6, 5, 4 and 2, so all four shift right.*

| i | key | Shifted right | Array after |
|---|---|---|---|
| 1 | 2 | 5 | 2, 5, 4, 6, 1, 3 |
| 2 | 4 | 5 | 2, 4, 5, 6, 1, 3 |
| 3 | 6 | none | 2, 4, 5, 6, 1, 3 |
| 4 | 1 | 6, 5, 4, 2 | 1, 2, 4, 5, 6, 3 |
| 5 | 3 | 6, 5, 4 | **1, 2, 3, 4, 5, 6** |

Insertion sort made 12 comparisons here. On an array that is already sorted each key needs one comparison, so it runs in O(n). The worst case is a reversed array. Then it makes n(n − 1) / 2 comparisons, which is O(n²).

### Bubble Sort

**Bubble sort** is the naive way from section 1. Each pass swaps neighbours that are out of order, so the largest unplaced value bubbles to the end. Pass 1 on our array makes 5 comparisons and 4 swaps.

![After pass 1 the array is 2, 4, 5, 1, 3, 6. The 6 at index 5 is in place and the rest is not sorted yet](images/sorting-comparison-based/08-bubble-pass-6a337a4e.png)

*After pass 1 the largest value 6 sits at the end for good.*

Passes 1 to 4 each swap something and pass 5 swaps nothing. A `swapped` flag records whether a pass made any swap. If a pass makes none, the array is sorted and we stop. On an already sorted array this stops after one pass, so the best case is O(n).

> 💡 **Insertion sort and bubble sort are O(n²).** They are fine for tiny inputs. Switch to an O(n log n) sort once the data grows.

## 6. Stability and Other Properties

Speed is not the only thing that matters when you pick a sort. Two more properties decide which one fits.

- **Stable**: items with equal keys keep their original order. The **key** is the value we sort by.
- **In place**: the sort needs only a little extra memory beyond the array itself, such as O(1) or O(log n) for recursion.

Here is why stability matters. Asha has 80 marks, Ravi has 70 and Meena has 80. We sort by marks. Asha came before Meena in the input, so a stable sort keeps her before Meena.

![Asha 80, Ravi 70, Meena 80 sorted by marks. A stable sort gives Ravi, Asha, Meena. An unstable sort may give Ravi, Meena, Asha](images/sorting-comparison-based/09-stability-55dea410.png)

*A stable sort keeps Asha before Meena because both have 80.*

This lets you sort by two keys in two rounds. Sort by name first and then stably by marks. Students with equal marks stay in name order.

### The Comparison Sort Family

Three more members appear in interviews all the time. **Selection sort** finds the smallest remaining item on each pass and swaps it to the front. **Quick sort** picks a **pivot** and puts smaller items on its left and bigger ones on its right. Then it sorts both sides the same way.

**Heap sort** builds a **max heap**. That is a tree where every parent is at least as big as its children. It then moves the largest item to the end again and again.

| Algorithm | Best | Average | Worst | Stable | Extra space |
|---|---|---|---|---|---|
| Bubble sort | O(n) | O(n²) | O(n²) | Yes | O(1) |
| Insertion sort | O(n) | O(n²) | O(n²) | Yes | O(1) |
| Selection sort | O(n²) | O(n²) | O(n²) | No | O(1) |
| Merge sort | O(n log n) | O(n log n) | O(n log n) | Yes | O(n) |
| Quick sort | O(n log n) | O(n log n) | O(n²) | No | O(log n) on average |
| Heap sort | O(n log n) | O(n log n) | O(n log n) | No | O(1) |

> **Note:** Bubble sort has an O(n) best case only with the `swapped` flag. Without the flag it always makes n(n − 1) / 2 comparisons.

## 7. Code Implementation

`mergeSort` sorts `a` from index `lo` to `hi` with the help of `merge`. `insertionSort` and `bubbleSort` sort the whole array in place. The `main` function sorts three copies of our example array and prints each result.

C# uses PascalCase names and Python uses snake_case names. The Python `merge` builds `temp` as a list and writes it back with a slice. Python also names the pass counter `p` because `pass` is a keyword there.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

void merge(vector<int>& a, int lo, int mid, int hi) {
    vector<int> temp(hi - lo + 1);
    int i = lo, j = mid + 1, k = 0;
    while (i <= mid && j <= hi) {
        if (a[i] <= a[j]) temp[k++] = a[i++];
        else temp[k++] = a[j++];
    }
    while (i <= mid) temp[k++] = a[i++];
    while (j <= hi) temp[k++] = a[j++];
    for (int x = 0; x < (int)temp.size(); x++) a[lo + x] = temp[x];
}

void mergeSort(vector<int>& a, int lo, int hi) {
    if (lo >= hi) return;
    int mid = lo + (hi - lo) / 2;
    mergeSort(a, lo, mid);
    mergeSort(a, mid + 1, hi);
    merge(a, lo, mid, hi);
}

void insertionSort(vector<int>& arr) {
    for (int i = 1; i < (int)arr.size(); i++) {
        int key = arr[i];
        int j = i - 1;
        while (j >= 0 && arr[j] > key) {
            arr[j + 1] = arr[j];
            j--;
        }
        arr[j + 1] = key;
    }
}

void bubbleSort(vector<int>& arr) {
    int n = arr.size();
    for (int pass = 0; pass < n - 1; pass++) {
        bool swapped = false;
        for (int j = 0; j < n - 1 - pass; j++) {
            if (arr[j] > arr[j + 1]) {
                swap(arr[j], arr[j + 1]);
                swapped = true;
            }
        }
        if (!swapped) break;
    }
}

void printArray(const vector<int>& arr) {
    for (int i = 0; i < (int)arr.size(); i++) {
        cout << arr[i] << (i + 1 < (int)arr.size() ? " " : "\n");
    }
}

int main() {
    vector<int> a = {5, 2, 4, 6, 1, 3};
    mergeSort(a, 0, a.size() - 1);
    printArray(a);
    vector<int> b = {5, 2, 4, 6, 1, 3};
    insertionSort(b);
    printArray(b);
    vector<int> c = {5, 2, 4, 6, 1, 3};
    bubbleSort(c);
    printArray(c);
    return 0;
}

```

**java**

```java
public class Main {
    static void merge(int[] a, int lo, int mid, int hi) {
        int[] temp = new int[hi - lo + 1];
        int i = lo, j = mid + 1, k = 0;
        while (i <= mid && j <= hi) {
            if (a[i] <= a[j]) temp[k++] = a[i++];
            else temp[k++] = a[j++];
        }
        while (i <= mid) temp[k++] = a[i++];
        while (j <= hi) temp[k++] = a[j++];
        for (int x = 0; x < temp.length; x++) a[lo + x] = temp[x];
    }

    static void mergeSort(int[] a, int lo, int hi) {
        if (lo >= hi) return;
        int mid = lo + (hi - lo) / 2;
        mergeSort(a, lo, mid);
        mergeSort(a, mid + 1, hi);
        merge(a, lo, mid, hi);
    }

    static void insertionSort(int[] arr) {
        for (int i = 1; i < arr.length; i++) {
            int key = arr[i];
            int j = i - 1;
            while (j >= 0 && arr[j] > key) {
                arr[j + 1] = arr[j];
                j--;
            }
            arr[j + 1] = key;
        }
    }

    static void bubbleSort(int[] arr) {
        int n = arr.length;
        for (int pass = 0; pass < n - 1; pass++) {
            boolean swapped = false;
            for (int j = 0; j < n - 1 - pass; j++) {
                if (arr[j] > arr[j + 1]) {
                    int t = arr[j];
                    arr[j] = arr[j + 1];
                    arr[j + 1] = t;
                    swapped = true;
                }
            }
            if (!swapped) break;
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
        int[] a = {5, 2, 4, 6, 1, 3};
        mergeSort(a, 0, a.length - 1);
        printArray(a);
        int[] b = {5, 2, 4, 6, 1, 3};
        insertionSort(b);
        printArray(b);
        int[] c = {5, 2, 4, 6, 1, 3};
        bubbleSort(c);
        printArray(c);
    }
}

```

**python**

```python
def merge(a, lo, mid, hi):
    temp = []
    i, j = lo, mid + 1
    while i <= mid and j <= hi:
        if a[i] <= a[j]:
            temp.append(a[i])
            i += 1
        else:
            temp.append(a[j])
            j += 1
    temp.extend(a[i:mid + 1])
    temp.extend(a[j:hi + 1])
    a[lo:hi + 1] = temp


def merge_sort(a, lo, hi):
    if lo >= hi:
        return
    mid = lo + (hi - lo) // 2
    merge_sort(a, lo, mid)
    merge_sort(a, mid + 1, hi)
    merge(a, lo, mid, hi)


def insertion_sort(arr):
    for i in range(1, len(arr)):
        key = arr[i]
        j = i - 1
        while j >= 0 and arr[j] > key:
            arr[j + 1] = arr[j]
            j -= 1
        arr[j + 1] = key


def bubble_sort(arr):
    n = len(arr)
    for p in range(n - 1):
        swapped = False
        for j in range(n - 1 - p):
            if arr[j] > arr[j + 1]:
                arr[j], arr[j + 1] = arr[j + 1], arr[j]
                swapped = True
        if not swapped:
            break


if __name__ == "__main__":
    a = [5, 2, 4, 6, 1, 3]
    merge_sort(a, 0, len(a) - 1)
    print(*a)
    b = [5, 2, 4, 6, 1, 3]
    insertion_sort(b)
    print(*b)
    c = [5, 2, 4, 6, 1, 3]
    bubble_sort(c)
    print(*c)

```

**csharp**

```csharp
using System;

class Program
{
    static void Merge(int[] a, int lo, int mid, int hi)
    {
        int[] temp = new int[hi - lo + 1];
        int i = lo, j = mid + 1, k = 0;
        while (i <= mid && j <= hi)
        {
            if (a[i] <= a[j]) temp[k++] = a[i++];
            else temp[k++] = a[j++];
        }
        while (i <= mid) temp[k++] = a[i++];
        while (j <= hi) temp[k++] = a[j++];
        for (int x = 0; x < temp.Length; x++) a[lo + x] = temp[x];
    }

    static void MergeSort(int[] a, int lo, int hi)
    {
        if (lo >= hi) return;
        int mid = lo + (hi - lo) / 2;
        MergeSort(a, lo, mid);
        MergeSort(a, mid + 1, hi);
        Merge(a, lo, mid, hi);
    }

    static void InsertionSort(int[] arr)
    {
        for (int i = 1; i < arr.Length; i++)
        {
            int key = arr[i];
            int j = i - 1;
            while (j >= 0 && arr[j] > key)
            {
                arr[j + 1] = arr[j];
                j--;
            }
            arr[j + 1] = key;
        }
    }

    static void BubbleSort(int[] arr)
    {
        int n = arr.Length;
        for (int pass = 0; pass < n - 1; pass++)
        {
            bool swapped = false;
            for (int j = 0; j < n - 1 - pass; j++)
            {
                if (arr[j] > arr[j + 1])
                {
                    int t = arr[j];
                    arr[j] = arr[j + 1];
                    arr[j + 1] = t;
                    swapped = true;
                }
            }
            if (!swapped) break;
        }
    }

    static void Main()
    {
        int[] a = { 5, 2, 4, 6, 1, 3 };
        MergeSort(a, 0, a.Length - 1);
        Console.WriteLine(string.Join(" ", a));
        int[] b = { 5, 2, 4, 6, 1, 3 };
        InsertionSort(b);
        Console.WriteLine(string.Join(" ", b));
        int[] c = { 5, 2, 4, 6, 1, 3 };
        BubbleSort(c);
        Console.WriteLine(string.Join(" ", c));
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

func merge(a []int, lo, mid, hi int) {
	temp := make([]int, hi-lo+1)
	i, j, k := lo, mid+1, 0
	for i <= mid && j <= hi {
		if a[i] <= a[j] {
			temp[k] = a[i]
			i++
		} else {
			temp[k] = a[j]
			j++
		}
		k++
	}
	for i <= mid {
		temp[k] = a[i]
		i++
		k++
	}
	for j <= hi {
		temp[k] = a[j]
		j++
		k++
	}
	for x := 0; x < len(temp); x++ {
		a[lo+x] = temp[x]
	}
}

func mergeSort(a []int, lo, hi int) {
	if lo >= hi {
		return
	}
	mid := lo + (hi-lo)/2
	mergeSort(a, lo, mid)
	mergeSort(a, mid+1, hi)
	merge(a, lo, mid, hi)
}

func insertionSort(arr []int) {
	for i := 1; i < len(arr); i++ {
		key := arr[i]
		j := i - 1
		for j >= 0 && arr[j] > key {
			arr[j+1] = arr[j]
			j--
		}
		arr[j+1] = key
	}
}

func bubbleSort(arr []int) {
	n := len(arr)
	for pass := 0; pass < n-1; pass++ {
		swapped := false
		for j := 0; j < n-1-pass; j++ {
			if arr[j] > arr[j+1] {
				arr[j], arr[j+1] = arr[j+1], arr[j]
				swapped = true
			}
		}
		if !swapped {
			break
		}
	}
}

func printArray(arr []int) {
	parts := make([]string, len(arr))
	for i, v := range arr {
		parts[i] = strconv.Itoa(v)
	}
	fmt.Println(strings.Join(parts, " "))
}

func main() {
	a := []int{5, 2, 4, 6, 1, 3}
	mergeSort(a, 0, len(a)-1)
	printArray(a)
	b := []int{5, 2, 4, 6, 1, 3}
	insertionSort(b)
	printArray(b)
	c := []int{5, 2, 4, 6, 1, 3}
	bubbleSort(c)
	printArray(c)
}

```

- `if (lo >= hi) return` stops the recursion. A range with one item or none is already sorted.
- `mid = lo + (hi − lo) / 2` gives the same middle as `(lo + hi) / 2`. It cannot overflow when the indices are very large.
- In `merge` the first loop runs while both halves still have items. The test `a[i] <= a[j]` takes from the left on a tie, which keeps the sort stable.
- The next two loops copy what is left in either half. Only one of them ever does any work. The last loop copies `temp` back starting at `a[lo]`.
- In `insertionSort` the `while` loop shifts bigger items right until it finds the gap for `key`.
- In `bubbleSort` the inner loop stops before `n − 1 − pass` because the last `pass` cells are already in place. The `swapped` flag ends the sort early.
- All three lines of output are 1 2 3 4 5 6. This matches the dry runs.

## 8. Time and Space Complexity

Merge sort splits the array in half again and again. It takes about log₂ n levels of halving to reach pieces of one item. At each level the merges together touch every item once, which is O(n) work.

![Level 0 has 1 piece of size n, level 1 has 2 pieces of n/2, level 2 has 4 pieces of n/4. Each level costs n merge work and there are about log2 n levels, giving n log n](images/sorting-comparison-based/10-levels-09cf00fc.png)

*log₂ n levels with n work each gives O(n log n).*

So the total is O(n) per level × log n levels = **O(n log n)**. This holds in the best, average and worst case. Merge sort always splits and merges the same way whatever the input looks like.

| Approach | Time | Space | Why |
|---|---|---|---|
| Merge sort | O(n log n) | O(n) | log n levels with n work each |
| Insertion sort | O(n²) worst   O(n) best | O(1) | Each key may shift past all earlier items |
| Bubble sort | O(n²) worst   O(n) best | O(1) | Up to n − 1 passes over the array |
| Any comparison sort | at least about n log n in the worst case | depends on the sort | Must tell n! orders apart |

Merge sort needs O(n) extra space for the `temp` arrays. The recursion also adds O(log n) for the call stack. Insertion sort and bubble sort only shift or swap inside the array, so their extra space is O(1).

## 9. Common Mistakes

These are the bugs beginners hit most often with comparison sorts.

- **Using < instead of <= in the merge.** On a tie the right item jumps ahead and the sort is no longer stable. Fix: take from the left half when `a[i] <= a[j]`.
- **Forgetting the leftovers after the merge loop.** When one half runs out the other still has items. Fix: copy the rest of both halves after the main loop.
- **Splitting at the wrong place.** Calling `mergeSort(a, lo, mid − 1)` and `mergeSort(a, mid, hi)` recurses forever on two items. Fix: sort `lo` to `mid` and then `mid + 1` to `hi`.
- **Copying temp back to the wrong place.** Writing `a[x] = temp[x]` overwrites the start of the array. Fix: write `a[lo + x] = temp[x]`.
- **Bubble sort without the swapped flag.** It then makes all n(n − 1) / 2 comparisons even on sorted data. Fix: stop as soon as a pass makes no swap.
- **Hoping to beat O(n log n) with a smarter compare.** The decision tree shows that no comparison sort can do it in the worst case. Fix: if the keys are small integers, use counting sort or radix sort instead.

## 10. When To Use It

Look for these signals in the problem statement.

- The items must be put in order, or the problem gets easier once they are sorted.
- The items are strings, objects or numbers with no small fixed range. Comparing is then the only way to order them.
- A custom order is asked for, such as by length and then alphabetically.
- You need a stable result, or you must count pairs while merging as in inversion counting.
- The input is tiny or nearly sorted. Insertion sort is then a good pick.

![Decision: small integers in a known range use counting or radix sort. Otherwise tiny or nearly sorted input uses insertion sort and everything else uses the built in sort or merge sort](images/sorting-comparison-based/11-when-to-use-7ad9c5d4.png)

*Bounded integers can skip comparing. Everything else uses a comparison sort.*

### Classic Problems

- Sort an Array, LeetCode 912 (write merge sort yourself)
- Merge Sorted Array, LeetCode 88 (the merge step on its own)
- Sort List, LeetCode 148 (merge sort on a linked list)
- Count Inversions in an array (count pairs while merging)
- Reverse Pairs, LeetCode 493 (merge sort with a counting step)

> **Note:** In real code reach for the built in sort first. It is a comparison sort that has been tuned for years. Write merge sort yourself when the problem needs the merge step.

## 11. Key Takeaways

- A comparison based sort learns the order only by asking whether one item is smaller than another.
- n items have n! possible orders. Each comparison can at best halve them, so any comparison sort needs about n log n comparisons in the worst case.
- Merge sort splits the array in half, sorts both halves and merges them. It runs in O(n log n) in every case and uses O(n) extra space.
- The merge takes from the left half on a tie with <=, which makes merge sort stable.
- Insertion sort and bubble sort are O(n²) but O(n) on sorted input, so they suit tiny or nearly sorted data.
- On 5, 2, 4, 6, 1, 3 merge sort made 11 comparisons while bubble sort made 15.
- To beat O(n log n) you must stop comparing and use the values themselves, as counting sort and radix sort do.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Sort an Array (Merge Sort)](https://leetcode.com/problems/sort-an-array/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Divide%20And%20Conquer/sort-an-array.md) |
| 2 | [Sort List](https://leetcode.com/problems/sort-list/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Linked%20List/sort-list.md) |
| 3 | [Reverse Pairs](https://leetcode.com/problems/reverse-pairs/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Sorting/reverse-pairs.md) |
