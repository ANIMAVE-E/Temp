# Minimum Absolute Difference

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: Sorting, Array · Category: Sorting

> Find all pairs achieving the minimum absolute difference in an array, using sorting so only adjacent pairs need to be checked.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-absolute-difference  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-absolute-difference

## 1. Problem Statement

Given an array of distinct integers arr, find the minimum absolute difference between any two elements, then return every pair [a, b] (with a < b) achieving that minimum difference. Return the pairs sorted in ascending order.

![](../images/minimum-absolute-difference/1785062587950-516897338.png)

*After sorting, only adjacent elements can achieve the minimum gap.*

| Field | Details |
|---|---|
| Input | arr[] (distinct integers, may include negatives) |
| Output | All pairs achieving the minimum absolute difference, sorted ascending |
| Key insight | In a sorted array, the minimum gap can only occur between adjacent elements |

---

## 2. Pattern Detection

Any problem about the minimum (or maximum) difference between pairs of numbers is a strong signal to sort first: once sorted, the closest pair of numbers can only be adjacent in the sorted order, since any non-adjacent pair has at least one element between them that is closer to one side or the other.

> 💡 **Connection**
> 
> This "sort first, then only adjacent pairs matter" insight is one of the most common uses of sorting as a preprocessing step for pairwise comparison problems.

---

## 3. Understand the Problem

Picture runners lined up in order of their finish times. The two runners with the closest finish times must be standing next to each other in this lineup, since any runner standing between two others is closer to at least one of them than they are to each other.

![](../images/minimum-absolute-difference/1785062589753-460347798.png)

*The closest pair can only be neighbors once everyone is lined up in order.*

- Sort the array first, O(n log n).
- Scan adjacent pairs to find the minimum gap.
- Scan again, collecting every adjacent pair whose gap equals that minimum; since the array is sorted, these pairs are automatically in ascending order.

---

## 4. Understand with Examples

arr = [4,2,1,3]. Sorted: [1,2,3,4].

| Adjacent pair | Gap |
|---|---|
| (1, 2) | 1 |
| (2, 3) | 1 |
| (3, 4) | 1 |

> **Answer**
> 
> Every adjacent gap is exactly 1, the minimum possible, so all three pairs qualify: [[1,2],[2,3],[3,4]], matching the expected output exactly.

---

## 5. How Should We Think?

A direct approach checks every possible pair of elements, computing the absolute difference for each, to find both the minimum and the qualifying pairs. This is correct but quadratic.

Since the closest pair can only ever be adjacent in sorted order, sorting first reduces the search to just the n-1 adjacent gaps, both for finding the minimum and for collecting all qualifying pairs, each scan being a single linear pass.

---

## 6. Brute Force Solution

Check every pair of elements directly to find the minimum absolute difference, then check every pair again to collect all pairs matching that minimum.

**python**

```python
def minimum_abs_difference(arr):
    n = len(arr)
    min_diff = float('inf')
    for i in range(n):
        for j in range(i + 1, n):
            min_diff = min(min_diff, abs(arr[i] - arr[j]))

    result = []
    for i in range(n):
        for j in range(i + 1, n):
            if abs(arr[i] - arr[j]) == min_diff:
                a, b = min(arr[i], arr[j]), max(arr[i], arr[j])
                result.append([a, b])

    result.sort()
    return result


if __name__ == "__main__":
    print(minimum_abs_difference([4, 2, 1, 3]))
    print(minimum_abs_difference([1, 3, 6, 10, 15]))
```

**java**

```java
import java.util.*;

public class Main {
    static List<List<Integer>> minimumAbsDifference(int[] arr) {
        int n = arr.length;
        int minDiff = Integer.MAX_VALUE;
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                minDiff = Math.min(minDiff, Math.abs(arr[i] - arr[j]));
            }
        }

        List<List<Integer>> result = new ArrayList<>();
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                if (Math.abs(arr[i] - arr[j]) == minDiff) {
                    int a = Math.min(arr[i], arr[j]), b = Math.max(arr[i], arr[j]);
                    result.add(Arrays.asList(a, b));
                }
            }
        }
        result.sort((p, q) -> p.get(0) - q.get(0));
        return result;
    }

    public static void main(String[] args) {
        System.out.println(minimumAbsDifference(new int[]{4, 2, 1, 3}));
        System.out.println(minimumAbsDifference(new int[]{1, 3, 6, 10, 15}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> minimumAbsDifference(vector<int>& arr) {
    int n = arr.size();
    int minDiff = INT_MAX;
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            minDiff = min(minDiff, abs(arr[i] - arr[j]));
        }
    }

    vector<vector<int>> result;
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            if (abs(arr[i] - arr[j]) == minDiff) {
                result.push_back({min(arr[i], arr[j]), max(arr[i], arr[j])});
            }
        }
    }
    sort(result.begin(), result.end());
    return result;
}

int main() {
    vector<int> arr1 = {4, 2, 1, 3};
    for (auto& p : minimumAbsDifference(arr1)) cout << "[" << p[0] << "," << p[1] << "] ";
    cout << endl;
    vector<int> arr2 = {1, 3, 6, 10, 15};
    for (auto& p : minimumAbsDifference(arr2)) cout << "[" << p[0] << "," << p[1] << "] ";
    cout << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n^2 log n) | Two O(n^2) scans over all pairs, plus a final sort of the result pairs |
| Space | O(n^2) | Result pairs in the worst case, though typically much smaller |

> **Bottleneck**
> 
> Checking every pair is unnecessary once it is recognized that only adjacent elements in sorted order can ever achieve the minimum gap.

---

## 8. Optimize the Solution

Sort the array once, O(n log n). Scan adjacent pairs to find the minimum gap, O(n). Scan adjacent pairs again to collect every pair matching that minimum, O(n); since the array is already sorted, these pairs come out in ascending order automatically, no extra sort needed.

- Sort the array, O(n log n).
- First pass over adjacent pairs finds the minimum gap.
- Second pass over adjacent pairs collects every pair matching that minimum, already in sorted order.

---

## 9. Optimized Solution

**python**

```python
def minimum_abs_difference(arr):
    sorted_arr = sorted(arr)
    min_diff = min(sorted_arr[i] - sorted_arr[i - 1] for i in range(1, len(sorted_arr)))

    result = []
    for i in range(1, len(sorted_arr)):
        if sorted_arr[i] - sorted_arr[i - 1] == min_diff:
            result.append([sorted_arr[i - 1], sorted_arr[i]])

    return result


if __name__ == "__main__":
    print(minimum_abs_difference([4, 2, 1, 3]))
    print(minimum_abs_difference([1, 3, 6, 10, 15]))
```

**java**

```java
import java.util.*;

public class Main {
    static List<List<Integer>> minimumAbsDifference(int[] arr) {
        int[] sortedArr = arr.clone();
        Arrays.sort(sortedArr);

        int minDiff = Integer.MAX_VALUE;
        for (int i = 1; i < sortedArr.length; i++) {
            minDiff = Math.min(minDiff, sortedArr[i] - sortedArr[i - 1]);
        }

        List<List<Integer>> result = new ArrayList<>();
        for (int i = 1; i < sortedArr.length; i++) {
            if (sortedArr[i] - sortedArr[i - 1] == minDiff) {
                result.add(Arrays.asList(sortedArr[i - 1], sortedArr[i]));
            }
        }
        return result;
    }

    public static void main(String[] args) {
        System.out.println(minimumAbsDifference(new int[]{4, 2, 1, 3}));
        System.out.println(minimumAbsDifference(new int[]{1, 3, 6, 10, 15}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> minimumAbsDifference(vector<int>& arr) {
    vector<int> sortedArr = arr;
    sort(sortedArr.begin(), sortedArr.end());

    int minDiff = INT_MAX;
    for (int i = 1; i < (int)sortedArr.size(); i++) {
        minDiff = min(minDiff, sortedArr[i] - sortedArr[i - 1]);
    }

    vector<vector<int>> result;
    for (int i = 1; i < (int)sortedArr.size(); i++) {
        if (sortedArr[i] - sortedArr[i - 1] == minDiff) {
            result.push_back({sortedArr[i - 1], sortedArr[i]});
        }
    }
    return result;
}

int main() {
    vector<int> arr1 = {4, 2, 1, 3};
    for (auto& p : minimumAbsDifference(arr1)) cout << "[" << p[0] << "," << p[1] << "] ";
    cout << endl;
    vector<int> arr2 = {1, 3, 6, 10, 15};
    for (auto& p : minimumAbsDifference(arr2)) cout << "[" << p[0] << "," << p[1] << "] ";
    cout << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, all-pairs check | O(n^2 log n) | O(n^2) |
| Optimized, sort then adjacent scan | O(n log n) | O(n) |

---

## 11. Key Takeaways

- Sorting is a powerful preprocessing step whenever a problem asks about the minimum or maximum difference between pairs.
- Once sorted, only adjacent elements need to be compared, reducing an O(n^2) all-pairs check to an O(n) linear scan.
- Results derived from a sorted array often come out already in sorted order, avoiding a separate final sort.

---

## 12. Final Summary

Minimum Absolute Difference is solved by sorting the array first, since the closest pair of numbers can only be adjacent once sorted. One scan finds the minimum gap, and a second scan collects every adjacent pair matching it, already in ascending order, for an overall O(n log n) solution.

---

# Practice in the code editor

## Problem

Given an array of distinct integers arr, find all pairs of elements with the minimum absolute difference of any two elements.

Return a list of pairs in ascending order (with respect to pairs), each pair [a, b] follows:
- a, b are from arr
- a < b
- b - a equals to the minimum absolute difference of any two elements in arr

Ascending order with respect to pairs means the pairs are sorted by a, and since all elements are distinct each a appears in at most one pair with the minimum difference.

Input format: the first line contains an integer n, the length of arr. The second line contains the n distinct integers of arr separated by spaces.

Output format: print each pair on its own line as two integers a and b separated by a space, in ascending order.

## Examples

**Example 1**

```
Input:  arr = [4,2,1,3]
Output: 1 2
2 3
3 4
```

The minimum absolute difference is 1. List all pairs with difference equal to 1 in ascending order: [1,2], [2,3], [3,4].
**Example 2**

```
Input:  arr = [1,3,6,10,15]
Output: 1 3
```

Sorted, the gaps between neighbours are 2, 3, 4 and 5. The minimum is 2 and only the pair [1,3] has it.
**Example 3**

```
Input:  arr = [3,8,-10,23,19,-4,-14,27]
Output: -14 -10
19 23
23 27
```

Sorted, the array is [-14,-10,-4,3,8,19,23,27]. The smallest gap is 4, reached by [-14,-10], [19,23] and [23,27].

## Constraints

- `2 <= arr.length <= 10^5`
- `-10^6 <= arr[i] <= 10^6`
- `All elements of arr are distinct`

## Hints

<details><summary>Hint 1</summary>

Sort the array first; the closest pair of values can only be adjacent once sorted.

</details>

<details><summary>Hint 2</summary>

Scan adjacent pairs once to find the minimum gap.

</details>

<details><summary>Hint 3</summary>

Scan adjacent pairs again to collect every pair matching that minimum gap, already in sorted order.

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
    // Sort the array. Scan adjacent pairs to find the minimum gap.
    // Scan again, collecting every adjacent pair matching that
    // minimum. Print one pair per line as "a b" (already in ascending
    // order since the array is sorted).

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
        // Sort the array. Scan adjacent pairs to find the minimum gap.
        // Scan again, collecting every adjacent pair matching that
        // minimum. Print one pair per line as "a b" (already in ascending
        // order since the array is sorted).
    }
}

```

**python**

```python
def main():
    n = int(input())
    arr = list(map(int, input().split()))

    # Write your solution here.
    # Sort the array. Scan adjacent pairs to find the minimum gap.
    # Scan again, collecting every adjacent pair matching that
    # minimum. Print one pair per line as "a b" (already in ascending
    # order since the array is sorted).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const arr = data[1].split(' ').map(Number);

// Write your solution here.
// Sort the array. Scan adjacent pairs to find the minimum gap.
// Scan again, collecting every adjacent pair matching that
// minimum. Print one pair per line as "a b" (already in ascending
// order since the array is sorted).

```

## Sample test cases

**Test 1**

Input:

```
4
4 2 1 3
```

Expected output:

```
1 2
2 3
3 4
```
**Test 2**

Input:

```
5
1 3 6 10 15
```

Expected output:

```
1 3
```
**Test 3**

Input:

```
8
3 8 -10 23 19 -4 -14 27
```

Expected output:

```
-14 -10
19 23
23 27
```

