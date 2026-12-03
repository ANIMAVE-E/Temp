# Relative Sort Array

Difficulty: **Beginner** · Level 2 · 8 min read · Tags: Sorting, Hash Map, Array · Category: Sorting

> Sort one array to match another array's relative order, with unlisted elements appended in ascending order, using a rank-lookup comparator.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/relative-sort-array  
Code editor: https://algorithmxlr8.io/solve-dsa/relative-sort-array

## 1. Problem Statement

Given arr1 and arr2 (arr2 has distinct elements, all present in arr1, arr1 may have duplicates), sort arr1 so elements appear in the same relative order as arr2. Elements not present in arr2 should be appended at the end, sorted in ascending order.

![](../images/relative-sort-array/1785093092023-375336766.png)

*Mapping each arr2 value to its position gives a sort key covering both listed and unlisted elements.*

| Field | Details |
|---|---|
| Input | arr1[] (may have duplicates), arr2[] (distinct, all present in arr1) |
| Output | arr1 sorted by arr2's order first, then unlisted elements ascending |

---

## 2. Pattern Detection

Sorting by a CUSTOM priority order (defined by another array) rather than natural numeric order is a custom-comparator sorting problem: build a lookup from value to its priority rank, then sort using that rank as the key, with a sensible fallback rank for values outside the priority list.

> 💡 **Connection**
> 
> The "map to a rank, then sort by that rank" technique reapplies whenever an external ordering (not the values themselves) determines the sort order.

---

## 3. Understand the Problem

Picture arr2 as a priority list handed out in advance. Every item in arr1 that appears on this priority list gets grouped and ordered exactly as the list specifies. Anything not on the list is placed at the very end, sorted normally among themselves.

![](../images/relative-sort-array/1785093093881-496866532.png)

*Priority-listed items come first in their specified order; everything else follows, sorted normally.*

- Build a map from each arr2 value to its index (its priority rank).
- Sort arr1 using that rank as the primary key; assign an "infinite" rank (larger than any real rank) to values not in arr2.
- For values sharing the same fallback (not-in-arr2) rank, break ties by their natural value, ascending.

---

## 4. Understand with Examples

arr1 = [2,3,1,3,2,4,6,7,9,2,19], arr2 = [2,1,4,3,9,6]. Ranks: 2->0, 1->1, 4->2, 3->3, 9->4, 6->5.

| Value | Rank (or fallback) |
|---|---|
| 2 | 0 |
| 1 | 1 |
| 4 | 2 |
| 3 | 3 |
| 9 | 4 |
| 6 | 5 |
| 7 (not in arr2) | fallback, sorted by value |
| 19 (not in arr2) | fallback, sorted by value |

> **Answer**
> 
> Sorting by rank produces [2,2,2,1,4,3,3,9,6,7,19], matching the expected output. 7 and 19 (both not in arr2) fall after everything else, in ascending order.

---

## 5. How Should We Think?

A direct approach scans arr1 once per arr2 value, collecting matches in order, then separately collects and sorts the leftovers. This is correct but does an O(n) scan for every value in arr2.

Building a rank lookup once, then sorting arr1 directly with a comparator using that rank, achieves the same result in a single efficient sort, without needing repeated linear scans.

---

## 6. Brute Force Solution

For each value in arr2 (in order), scan arr1 collecting all matching unused elements. Then collect and sort the remaining unmatched elements.

**python**

```python
def relative_sort_array(arr1, arr2):
    result = []
    used = [False] * len(arr1)

    for v in arr2:
        for i in range(len(arr1)):
            if not used[i] and arr1[i] == v:
                result.append(arr1[i])
                used[i] = True

    remaining = sorted(arr1[i] for i in range(len(arr1)) if not used[i])
    return result + remaining


if __name__ == "__main__":
    print(relative_sort_array([2, 3, 1, 3, 2, 4, 6, 7, 9, 2, 19], [2, 1, 4, 3, 9, 6]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[] relativeSortArray(int[] arr1, int[] arr2) {
        int n = arr1.length;
        boolean[] used = new boolean[n];
        List<Integer> result = new ArrayList<>();

        for (int v : arr2) {
            for (int i = 0; i < n; i++) {
                if (!used[i] && arr1[i] == v) {
                    result.add(arr1[i]);
                    used[i] = true;
                }
            }
        }

        List<Integer> remaining = new ArrayList<>();
        for (int i = 0; i < n; i++) {
            if (!used[i]) remaining.add(arr1[i]);
        }
        Collections.sort(remaining);
        result.addAll(remaining);

        int[] arr = new int[n];
        for (int i = 0; i < n; i++) arr[i] = result.get(i);
        return arr;
    }

    public static void main(String[] args) {
        System.out.println(Arrays.toString(relativeSortArray(new int[]{2, 3, 1, 3, 2, 4, 6, 7, 9, 2, 19}, new int[]{2, 1, 4, 3, 9, 6})));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> relativeSortArray(vector<int>& arr1, vector<int>& arr2) {
    int n = arr1.size();
    vector<bool> used(n, false);
    vector<int> result;

    for (int v : arr2) {
        for (int i = 0; i < n; i++) {
            if (!used[i] && arr1[i] == v) {
                result.push_back(arr1[i]);
                used[i] = true;
            }
        }
    }

    vector<int> remaining;
    for (int i = 0; i < n; i++) {
        if (!used[i]) remaining.push_back(arr1[i]);
    }
    sort(remaining.begin(), remaining.end());
    result.insert(result.end(), remaining.begin(), remaining.end());
    return result;
}

int main() {
    vector<int> arr1 = {2, 3, 1, 3, 2, 4, 6, 7, 9, 2, 19};
    vector<int> arr2 = {2, 1, 4, 3, 9, 6};
    for (int x : relativeSortArray(arr1, arr2)) cout << x << " ";
    cout << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n * m) | n = arr1 length, m = arr2 length, each arr2 value scans all of arr1 |
| Space | O(n) | The result and remaining arrays |

> **Bottleneck**
> 
> Scanning all of arr1 for every arr2 value is unnecessary once a rank lookup can answer "where does this value belong" in O(1).

---

## 8. Optimize the Solution

Build a hash map from each arr2 value to its index. Sort arr1 directly using a comparator: values in the map use their rank; values not in the map use a fallback rank (larger than any real rank), with ties among fallback values broken by natural ascending order.

- Build the rank map from arr2, O(m).
- Sort arr1 with a comparator using that map, O(n log n).
- Values not in the map naturally sort after all ranked values and among themselves in ascending order.

---

## 9. Optimized Solution

**python**

```python
def relative_sort_array(arr1, arr2):
    rank = {v: i for i, v in enumerate(arr2)}

    def sort_key(x):
        return (rank[x], 0) if x in rank else (len(arr2), x)

    return sorted(arr1, key=sort_key)


if __name__ == "__main__":
    print(relative_sort_array([2, 3, 1, 3, 2, 4, 6, 7, 9, 2, 19], [2, 1, 4, 3, 9, 6]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[] relativeSortArray(int[] arr1, int[] arr2) {
        Map<Integer, Integer> rank = new HashMap<>();
        for (int i = 0; i < arr2.length; i++) rank.put(arr2[i], i);

        Integer[] boxed = Arrays.stream(arr1).boxed().toArray(Integer[]::new);
        Arrays.sort(boxed, (a, b) -> {
            int ra = rank.getOrDefault(a, Integer.MAX_VALUE);
            int rb = rank.getOrDefault(b, Integer.MAX_VALUE);
            if (ra != rb) return ra - rb;
            return a - b;
        });

        int[] result = new int[boxed.length];
        for (int i = 0; i < boxed.length; i++) result[i] = boxed[i];
        return result;
    }

    public static void main(String[] args) {
        System.out.println(Arrays.toString(relativeSortArray(new int[]{2, 3, 1, 3, 2, 4, 6, 7, 9, 2, 19}, new int[]{2, 1, 4, 3, 9, 6})));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> relativeSortArray(vector<int>& arr1, vector<int>& arr2) {
    unordered_map<int, int> rank;
    for (int i = 0; i < (int)arr2.size(); i++) rank[arr2[i]] = i;

    vector<int> result = arr1;
    sort(result.begin(), result.end(), [&](int a, int b) {
        int ra = rank.count(a) ? rank[a] : INT_MAX;
        int rb = rank.count(b) ? rank[b] : INT_MAX;
        if (ra != rb) return ra < rb;
        return a < b;
    });
    return result;
}

int main() {
    vector<int> arr1 = {2, 3, 1, 3, 2, 4, 6, 7, 9, 2, 19};
    vector<int> arr2 = {2, 1, 4, 3, 9, 6};
    for (int x : relativeSortArray(arr1, arr2)) cout << x << " ";
    cout << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, scan arr1 per arr2 value | O(n * m) | O(n) |
| Optimized, rank map + custom sort | O(n log n + m) | O(n) |

---

## 11. Key Takeaways

- Sorting by an external, pre-defined order is done by mapping values to a rank, then sorting by that rank.
- A large fallback rank cleanly pushes unlisted values to the end without special-casing them separately.
- This rank-lookup-then-sort pattern generalizes to any "custom priority order" sorting requirement.

---

## 12. Final Summary

Relative Sort Array is solved by mapping each value in arr2 to its index (its priority rank), then sorting arr1 with a comparator using that rank, falling back to natural ascending order (with a rank larger than any listed value) for elements not in arr2, giving an O(n log n) solution.

---

# Practice in the code editor

## Problem

Given two arrays arr1 and arr2, the elements of arr2 are distinct, and all elements in arr2 are also in arr1.

Sort the elements of arr1 such that the relative ordering of items in arr1 are the same as in arr2. Elements that do not appear in arr2 should be placed at the end of arr1 in ascending order.

arr1 can contain duplicates. Every copy of a value from arr2 is kept, and all copies of that value are placed together at that value's turn in the order of arr2. Values of arr1 that are not in arr2 (which may also repeat) come after all of them, sorted in ascending order. The result has the same length as arr1.

Input format: the first line contains n1, the length of arr1. The second line contains the n1 integers of arr1. The third line contains n2, the length of arr2. The fourth line contains the n2 integers of arr2.

Output format: print the sorted arr1 on one line, values separated by single spaces.

## Examples

**Example 1**

```
Input:  arr1 = [2,3,1,3,2,4,6,7,9,2,19], arr2 = [2,1,4,3,9,6]
Output: [2,2,2,1,4,3,3,9,6,7,19]
```

Following arr2: the three 2s, then 1, then 4, then the two 3s, then 9, then 6. The values 7 and 19 are not in arr2, so they go at the end in ascending order.
**Example 2**

```
Input:  arr1 = [28,6,22,8,44,17], arr2 = [22,28,8,6]
Output: [22,28,8,6,17,44]
```

22, 28, 8 and 6 follow the order of arr2. 44 and 17 are not in arr2, so they are appended in ascending order: 17, 44.

## Constraints

- `1 <= arr1.length, arr2.length <= 1000`
- `0 <= arr1[i], arr2[i] <= 1000`
- `All the elements of arr2 are distinct`
- `Each arr2[i] is in arr1`

## Hints

<details><summary>Hint 1</summary>

Build a hash map from each arr2 value to its index, its priority rank.

</details>

<details><summary>Hint 2</summary>

Sort arr1 using a comparator based on that rank.

</details>

<details><summary>Hint 3</summary>

Values not present in arr2 should get a rank larger than any real rank, so they sort after everything else, in ascending order among themselves.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n1;
    cin >> n1;
    vector<int> arr1(n1);
    for (int i = 0; i < n1; i++) cin >> arr1[i];
    int n2;
    cin >> n2;
    vector<int> arr2(n2);
    for (int i = 0; i < n2; i++) cin >> arr2[i];

    // Write your solution here.
    // Build a map from each arr2 value to its index. Sort arr1 using
    // that rank; values not in arr2 get an infinite rank so they sort
    // last, ascending among themselves. Print the sorted array, space
    // separated.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n1 = sc.nextInt();
        int[] arr1 = new int[n1];
        for (int i = 0; i < n1; i++) arr1[i] = sc.nextInt();
        int n2 = sc.nextInt();
        int[] arr2 = new int[n2];
        for (int i = 0; i < n2; i++) arr2[i] = sc.nextInt();

        // Write your solution here.
        // Build a map from each arr2 value to its index. Sort arr1 using
        // that rank; values not in arr2 get an infinite rank so they sort
        // last, ascending among themselves. Print the sorted array, space
        // separated.
    }
}

```

**python**

```python
def main():
    n1 = int(input())
    arr1 = list(map(int, input().split()))
    n2 = int(input())
    arr2 = list(map(int, input().split()))

    # Write your solution here.
    # Build a map from each arr2 value to its index. Sort arr1 using
    # that rank; values not in arr2 get an infinite rank so they sort
    # last, ascending among themselves. Print the sorted array, space
    # separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n1 = parseInt(data[0]);
const arr1 = data[1].split(' ').map(Number);
const n2 = parseInt(data[2]);
const arr2 = data[3].split(' ').map(Number);

// Write your solution here.
// Build a map from each arr2 value to its index. Sort arr1 using
// that rank; values not in arr2 get an infinite rank so they sort
// last, ascending among themselves. Print the sorted array, space
// separated.

```

## Sample test cases

**Test 1**

Input:

```
11
2 3 1 3 2 4 6 7 9 2 19
6
2 1 4 3 9 6
```

Expected output:

```
2 2 2 1 4 3 3 9 6 7 19
```
**Test 2**

Input:

```
6
28 6 22 8 44 17
4
22 28 8 6
```

Expected output:

```
22 28 8 6 17 44
```

