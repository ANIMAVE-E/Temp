# Pancake Sorting

Difficulty: **Beginner** · Level 1 · 9 min read · Tags: Sorting, Array, Simulation · Category: Sorting

> Sort an array using only prefix-reversal flips, with a selection-sort-style two-flip-per-round strategy.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/pancake-sorting  
Code editor: https://algorithmxlr8.io/solve-dsa/pancake-sorting

## 1. Problem Statement

Given an array of distinct integers arr, sort it using a series of pancake flips. One flip picks k (1 to arr.length) and reverses the prefix arr[0..k-1]. Return a sequence of k-values that sorts the array, using at most 10 * arr.length flips. This document uses one specific deterministic algorithm and shows its exact flip sequence and resulting output.

![](../images/pancake-sorting/1785092075050-392085156.png)

*Each round finds the largest unplaced element and flips it into position at the back of the unsorted region.*

| Field | Details |
|---|---|
| Input | arr[] (distinct integers) |
| Flip operation | Choose k, reverse arr[0..k-1] |
| Output | A sequence of k-values whose flips sort the array, within 10 * n flips |

---

## 2. Pattern Detection

Only being able to reverse a PREFIX (not swap arbitrary elements) is the defining constraint. The classic technique, "pancake sort," mimics selection sort: repeatedly find the largest element in the still-unsorted region, then use exactly two prefix flips to move it into its final position at the end of that region.

> 💡 **Connection**
> 
> Two flips bring any element to any prefix-boundary position: one flip brings it to the very front, and a second flip (of the whole unsorted region) sends it to the back of that region.

---

## 3. Understand the Problem

Picture a stack of pancakes of different sizes, all disordered. The only tool available is a spatula that can flip the top k pancakes over at once. To sort them (largest at the bottom), repeatedly find the biggest pancake not yet correctly placed, flip it to the top of the stack, then flip the whole unsorted portion to send it down to its correct position at the bottom of that portion.

![](../images/pancake-sorting/1785092077123-24243292.png)

*Two flips move the biggest unsorted pancake to the bottom of the unsorted region.*

- For each round, the "unsorted region" shrinks from the full array down to size 1.
- Find the index of the largest value within the current unsorted region.
- If it is not already at the front, flip it there first (one flip), then flip the entire unsorted region to send it to the very end of that region (a second flip).

---

## 4. Understand with Examples

arr = [3,2,4,1].

| Round (unsorted size) | Max value and index | Flips performed | Array after |
|---|---|---|---|
| 4 | 4 at index 2 | flip(3) -> [4,2,3,1], flip(4) -> [1,3,2,4] | [1,3,2,4] |
| 3 | 3 at index 1 | flip(2) -> [3,1,2,4], flip(3) -> [2,1,3,4] | [2,1,3,4] |
| 2 | 2 at index 0 | flip(2) -> [1,2,3,4] | [1,2,3,4] |

> **Answer**
> 
> The complete flip sequence is [3, 4, 2, 3, 2], and applying it to [3,2,4,1] produces the fully sorted [1,2,3,4], well within the 10 * 4 = 40 flip limit.

---

## 5. How Should We Think?

The direct implementation always performs the full two-flip pattern (flip to front, then flip to back) for every round, even when the largest element happens to already be at the front of the unsorted region (in which case the first flip is redundant but harmless).

A small refinement skips the first flip entirely when the largest element is already at index 0, saving one flip per such round without changing correctness, since the element is already positioned to be sent to the back with just the second flip.

---

## 6. Brute Force Solution

Always perform both flips (to front, then to back) every round, even when the largest element is already at the front.

**python**

```python
def pancake_sort(arr):
    a = arr[:]
    flips = []

    def reverse(k):
        lo, hi = 0, k - 1
        while lo < hi:
            a[lo], a[hi] = a[hi], a[lo]
            lo += 1
            hi -= 1

    for size in range(len(a), 1, -1):
        max_idx = 0
        for i in range(size):
            if a[i] > a[max_idx]:
                max_idx = i
        if max_idx == size - 1:
            continue
        for i in range(1, size + 1):
            reverse(i)
            flips.append(i)

    return flips


if __name__ == "__main__":
    print(pancake_sort([3, 2, 4, 1]))
    print(pancake_sort([1, 2, 3]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[] a;

    static void reverse(int k) {
        int lo = 0, hi = k - 1;
        while (lo < hi) {
            int tmp = a[lo]; a[lo] = a[hi]; a[hi] = tmp;
            lo++; hi--;
        }
    }

    static List<Integer> pancakeSort(int[] arr) {
        a = arr.clone();
        List<Integer> flips = new ArrayList<>();

        for (int size = a.length; size > 1; size--) {
            int maxIdx = 0;
            for (int i = 0; i < size; i++) {
                if (a[i] > a[maxIdx]) maxIdx = i;
            }
            if (maxIdx == size - 1) continue;
            for (int i = 1; i <= size; i++) {
                reverse(i);
                flips.add(i);
            }
        }
        return flips;
    }

    public static void main(String[] args) {
        System.out.println(pancakeSort(new int[]{3, 2, 4, 1}));
        System.out.println(pancakeSort(new int[]{1, 2, 3}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> a;

void reverseFlip(int k) {
    int lo = 0, hi = k - 1;
    while (lo < hi) {
        swap(a[lo], a[hi]);
        lo++; hi--;
    }
}

vector<int> pancakeSort(vector<int>& arr) {
    a = arr;
    vector<int> flips;

    for (int size = a.size(); size > 1; size--) {
        int maxIdx = 0;
        for (int i = 0; i < size; i++) {
            if (a[i] > a[maxIdx]) maxIdx = i;
        }
        if (maxIdx == size - 1) continue;
        for (int i = 1; i <= size; i++) {
            reverseFlip(i);
            flips.push_back(i);
        }
    }
    return flips;
}

int main() {
    vector<int> arr1 = {3, 2, 4, 1};
    for (int x : pancakeSort(arr1)) cout << x << " ";
    cout << endl;
    vector<int> arr2 = {1, 2, 3};
    for (int x : pancakeSort(arr2)) cout << x << " ";
    cout << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n^2) | n rounds, each scanning up to n elements and performing an O(n) flip |
| Flips used | Up to 2n | Two flips per round in the worst case, always performed |

> **Note**
> 
> This is already within the allowed 10n flip budget; the optimization below is a minor practical refinement, not a different complexity class.

---

## 8. Optimize the Solution

Skip the first flip (to bring the max to the front) whenever it is already there, saving one unnecessary flip per such round. The overall algorithm and complexity remain the same, but the flip sequence is slightly shorter.

- For each round, find the largest element's index in the current unsorted region.
- If it is already at the very end of the region, skip this round entirely.
- Otherwise, flip it to the front only if it is not already there, then flip the whole region to send it to the end.

---

## 9. Optimized Solution

**python**

```python
def pancake_sort(arr):
    a = arr[:]
    flips = []

    def reverse(k):
        lo, hi = 0, k - 1
        while lo < hi:
            a[lo], a[hi] = a[hi], a[lo]
            lo += 1
            hi -= 1

    for size in range(len(a), 1, -1):
        max_idx = 0
        for i in range(size):
            if a[i] > a[max_idx]:
                max_idx = i
        if max_idx == size - 1:
            continue
        if max_idx != 0:
            reverse(max_idx + 1)
            flips.append(max_idx + 1)
        reverse(size)
        flips.append(size)

    return flips


if __name__ == "__main__":
    print(pancake_sort([3, 2, 4, 1]))
    print(pancake_sort([1, 2, 3]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[] a;

    static void reverse(int k) {
        int lo = 0, hi = k - 1;
        while (lo < hi) {
            int tmp = a[lo]; a[lo] = a[hi]; a[hi] = tmp;
            lo++; hi--;
        }
    }

    static List<Integer> pancakeSort(int[] arr) {
        a = arr.clone();
        List<Integer> flips = new ArrayList<>();

        for (int size = a.length; size > 1; size--) {
            int maxIdx = 0;
            for (int i = 0; i < size; i++) {
                if (a[i] > a[maxIdx]) maxIdx = i;
            }
            if (maxIdx == size - 1) continue;
            if (maxIdx != 0) {
                reverse(maxIdx + 1);
                flips.add(maxIdx + 1);
            }
            reverse(size);
            flips.add(size);
        }
        return flips;
    }

    public static void main(String[] args) {
        System.out.println(pancakeSort(new int[]{3, 2, 4, 1}));
        System.out.println(pancakeSort(new int[]{1, 2, 3}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> a;

void reverseFlip(int k) {
    int lo = 0, hi = k - 1;
    while (lo < hi) {
        swap(a[lo], a[hi]);
        lo++; hi--;
    }
}

vector<int> pancakeSort(vector<int>& arr) {
    a = arr;
    vector<int> flips;

    for (int size = a.size(); size > 1; size--) {
        int maxIdx = 0;
        for (int i = 0; i < size; i++) {
            if (a[i] > a[maxIdx]) maxIdx = i;
        }
        if (maxIdx == size - 1) continue;
        if (maxIdx != 0) {
            reverseFlip(maxIdx + 1);
            flips.push_back(maxIdx + 1);
        }
        reverseFlip(size);
        flips.push_back(size);
    }
    return flips;
}

int main() {
    vector<int> arr1 = {3, 2, 4, 1};
    for (int x : pancakeSort(arr1)) cout << x << " ";
    cout << endl;
    vector<int> arr2 = {1, 2, 3};
    for (int x : pancakeSort(arr2)) cout << x << " ";
    cout << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Flips used |
|---|---|---|
| Brute Force, always two flips per round | O(n^2) | Up to 2n |
| Optimized, skip redundant front flip | O(n^2) | Up to 2n, often fewer |

---

## 11. Key Takeaways

- When only prefix reversal is allowed, two flips (to the front, then to a target boundary) can move any element to any position within the unsorted region.
- This mirrors selection sort's "find the extreme value, place it at the boundary, shrink the region" structure, adapted to a prefix-flip-only toolkit.
- Skipping a flip that would be a no-op (the target already being in the required position) is a simple, safe optimization for constrained-operation problems like this.

---

## 12. Final Summary

Pancake Sorting is solved with a selection-sort-style approach adapted to prefix flips: each round finds the largest unsorted element, flips it to the front if needed, then flips the whole unsorted region to send it to its final position, shrinking the unsorted region by one each round, using at most 2n flips total.

---

# Practice in the code editor

## Problem

Given an array of integers arr, sort the array by performing a series of pancake flips.

In one pancake flip we do the following steps:
- Choose an integer k where 1  0, flip with k = idx + 1 to bring size to the front (skip this flip when idx is 0).
- Then flip with k = size to move size to index size - 1.

Input format: The first line contains an integer n, the length of arr. The second line contains n space-separated integers, the elements of arr.

Output format: Print the k-values of the flips in the order they are performed, separated by single spaces. If the array is already sorted, no flip is made and the output is empty.

## Examples

**Example 1**

```
Input:  arr = [3,2,4,1]
Output: [3,4,2,3,2]
```

size 4: 4 is at index 2, flip k = 3 gives [4,2,3,1], flip k = 4 gives [1,3,2,4]. size 3: 3 is at index 1, flip k = 2 gives [3,1,2,4], flip k = 3 gives [2,1,3,4]. size 2: 2 is at index 0, so only flip k = 2, giving [1,2,3,4]. The flips are 3, 4, 2, 3, 2.
**Example 2**

```
Input:  arr = [5,1,3,2,4]
Output: [5,4,2,3,2]
```

size 5: 5 is already at index 0, so flip k = 5 gives [4,2,3,1,5]. size 4: 4 is at index 0, flip k = 4 gives [1,3,2,4,5]. size 3: 3 is at index 1, flip k = 2 gives [3,1,2,4,5], flip k = 3 gives [2,1,3,4,5]. size 2: flip k = 2 gives [1,2,3,4,5]. The flips are 5, 4, 2, 3, 2.

## Constraints

- `1 <= arr.length <= 100`
- `1 <= arr[i] <= arr.length`
- `All integers in arr are unique (i.e. arr is a permutation of the integers from 1 to arr.length)`

## Hints

<details><summary>Hint 1</summary>

Treat this like selection sort: repeatedly find the largest element in the still-unsorted prefix.

</details>

<details><summary>Hint 2</summary>

Flip it to the front first (if it is not already there), then flip the entire unsorted prefix to send it to the very end of that prefix.

</details>

<details><summary>Hint 3</summary>

Shrink the unsorted prefix by one and repeat until it has size 1.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> arr(n);
    for (int i = 0; i < n; i++) cin >> arr[i];

    // Write your solution here.
    // Selection-sort via prefix flips: each round, find the largest
    // element in the current unsorted prefix, flip it to the front if
    // needed, then flip the whole unsorted prefix to send it to the
    // end. Print the flip sequence, space separated.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[] arr = new int[n];
        for (int i = 0; i < n; i++) arr[i] = sc.nextInt();

        // Write your solution here.
        // Selection-sort via prefix flips: each round, find the largest
        // element in the current unsorted prefix, flip it to the front if
        // needed, then flip the whole unsorted prefix to send it to the
        // end. Print the flip sequence, space separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    arr = list(map(int, input().split()))

    # Write your solution here.
    # Selection-sort via prefix flips: each round, find the largest
    # element in the current unsorted prefix, flip it to the front if
    # needed, then flip the whole unsorted prefix to send it to the
    # end. Print the flip sequence, space separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const arr = data[1].split(' ').map(Number);

// Write your solution here.
// Selection-sort via prefix flips: each round, find the largest
// element in the current unsorted prefix, flip it to the front if
// needed, then flip the whole unsorted prefix to send it to the
// end. Print the flip sequence, space separated.

```

## Sample test cases

**Test 1**

Input:

```
4
3 2 4 1
```

Expected output:

```
3 4 2 3 2
```
**Test 2**

Input:

```
5
5 1 3 2 4
```

Expected output:

```
5 4 2 3 2
```

