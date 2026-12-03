# Find the Distance Value Between Two Arrays

Difficulty: **Beginner** · Level 1 · 9 min read · Tags: binary-search, sorting · Category: Fenwick Tree Binary Indexed Tree

> Brute force to optimized: checking every pair directly versus sorting arr2 once and binary searching the closest candidate per arr1 element.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-the-distance-value-between-two-arrays  
Code editor: https://algorithmxlr8.io/solve-dsa/find-the-distance-value-between-two-arrays

## 1. Problem Statement

**Problem Summary:** Given two integer arrays arr1 and arr2, and an integer d, return the number of elements in arr1 such that there is NO element in arr2 within a distance d of it (meaning, for every element y in arr2, the absolute difference between them is strictly greater than d).

![](../images/find-the-distance-value-between-two-arrays/1785409342082-871393430.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | arr1, arr2, d |
| Output | The count of arr1 elements with no arr2 element within distance d |
| Goal | Check each arr1 element efficiently, without comparing it against every arr2 element directly |
| Constraints | 1 <= arr1.length, arr2.length <= 500; 0 <= d <= 100 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The SAME arr2 is checked against every arr1 element | Sort arr2 once, and reuse that sorted order for every check |
| "No element within distance d" means checking the CLOSEST arr2 value | Binary search for the nearest candidate in the sorted array |

---

## 3. Understand the Problem

For each element in arr1, check whether every element in arr2 is more than d away from it; count how many elements in arr1 satisfy this "no close neighbor" condition.

> **Analogy: Finding Isolated Houses Far From Any Fire Station**
> 
> Picture a set of houses (arr1) and a set of fire stations (arr2), and needing to count how many houses have NO fire station within a certain safe distance d, meaning every station is too far away to help quickly.

![](../images/find-the-distance-value-between-two-arrays/1785409343976-838651931.png)

*Sort arr2 once; binary search finds the closest candidate for each arr1 element*

---

## 4. Understand with Examples

### Example: arr1 = [4, 5, 8], arr2 = [10, 9, 1, 8], d = 2

For 4: closest values in arr2 are 1(diff 3) and 8,9,10(diff>=4), none within 2. For 5: same, none within 2. For 8: 8 itself is in arr2, diff 0, so it FAILS. Only 4 and 5 qualify, giving 2.

---

## 5. How Should We Think?

Before checking every arr1 element against every arr2 element directly, notice that sorting arr2 once lets binary search quickly find the closest candidate for each arr1 element.

> 💡 **Building the Intuition**
> 
> Observation 1: An arr1 element x fails the condition (has a close neighbor) if ANY arr2 element falls within [x minus d, x plus d].  
>   
> Observation 2: If arr2 is sorted, the elements closest to x are found directly with binary search, specifically the first element at least x minus d.  
>   
> Observation 3: If that closest candidate (or the absence of one) falls outside [x minus d, x plus d], then x has no close neighbor and qualifies.  
>   
> Observation 4: Sorting arr2 once, up front, lets every arr1 element be checked in O(log(arr2 length)) instead of O(arr2 length).

This leads to sorting arr2 once, then for every arr1 element, binary searching for the first candidate at least x minus d, and checking whether it falls outside the [x minus d, x plus d] window.

---

## 6. Brute Force Solution

For every arr1 element, check every arr2 element directly for closeness.

### Step by step algorithm

- For every x in arr1, check every y in arr2.
- If any y is within d of x, x fails the condition.
- Count every x that has no such close y.

**python**

```python
def find_the_distance_value(arr1, arr2, d):
    count = 0
    for x in arr1:
        if all(abs(x - y) > d for y in arr2):        # check every element of arr2 directly
            count += 1
    return count
```

**java**

```java
public class Main {
    static int findTheDistanceValue(int[] arr1, int[] arr2, int d) {
        int count = 0;
        for (int x : arr1) {
            boolean ok = true;
            for (int y : arr2) {                          // check every element of arr2 directly
                if (Math.abs(x - y) <= d) { ok = false; break; }
            }
            if (ok) count++;
        }
        return count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findTheDistanceValue(vector<int>& arr1, vector<int>& arr2, int d) {
    int count = 0;
    for (int x : arr1) {
        bool ok = true;
        for (int y : arr2) {                              // check every element of arr2 directly
            if (abs(x - y) <= d) { ok = false; break; }
        }
        if (ok) count++;
    }
    return count;
}
```

### Why the code is written this way

- Every arr1 element is compared against every arr2 element directly, with no reuse of prior comparisons.
- The same arr2 is re-scanned in full for every single arr1 element.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(arr1.length times arr2.length).  
> **Space:** O(1) extra.

**Limitation:** since the same arr2 is checked against every arr1 element, sorting it once and reusing that order via binary search would avoid re-scanning it in full each time.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why re-scanning arr2 per element is wasteful: arr2 never changes, so preparing it once (by sorting) lets every later check be much faster.  
>   
> What sorting enables: binary search for the smallest arr2 value at least x minus d, the natural starting point for checking nearby values.  
>   
> How to confirm no close neighbor exists: if that candidate does not exist, or its value exceeds x plus d, then no arr2 element falls in the danger zone.  
>   
> The core idea: sort arr2 once, then binary search the closest candidate for every arr1 element in O(log(arr2 length)).

Sort arr2 once. For each x in arr1, binary search for the first arr2 element at least x minus d. If no such element exists, or that element is greater than x plus d, then x has no close neighbor, and counts toward the answer.

---

## 9. Optimized Solution

![](../images/find-the-distance-value-between-two-arrays/1785409346852-362565923.png)

*Optimized flow: sort arr2 once, binary search the closest candidate per element*

**python**

```python
import bisect

def find_the_distance_value(arr1, arr2, d):
    arr2_sorted = sorted(arr2)                     # sort once
    count = 0
    for x in arr1:
        idx = bisect.bisect_left(arr2_sorted, x - d)   # first candidate at least x - d
        if idx == len(arr2_sorted) or arr2_sorted[idx] > x + d:
            count += 1
    return count
```

**java**

```java
import java.util.*;

public class Main {
    static int findTheDistanceValue(int[] arr1, int[] arr2, int d) {
        int[] sorted2 = arr2.clone();
        Arrays.sort(sorted2);                            // sort once
        int count = 0;
        for (int x : arr1) {
            int idx = lowerBound(sorted2, x - d);            // first candidate at least x - d
            if (idx == sorted2.length || sorted2[idx] > x + d) count++;
        }
        return count;
    }

    static int lowerBound(int[] arr, int target) {
        int lo = 0, hi = arr.length;
        while (lo < hi) {
            int mid = (lo + hi) / 2;
            if (arr[mid] < target) lo = mid + 1; else hi = mid;
        }
        return lo;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findTheDistanceValue(vector<int>& arr1, vector<int>& arr2, int d) {
    vector<int> sorted2 = arr2;
    sort(sorted2.begin(), sorted2.end());              // sort once
    int count = 0;
    for (int x : arr1) {
        auto it = lower_bound(sorted2.begin(), sorted2.end(), x - d);  // first candidate at least x - d
        if (it == sorted2.end() || *it > x + d) count++;
    }
    return count;
}
```

### Why This Works

Once arr2 is sorted, the smallest element at least x minus d is found directly via binary search; if that element (or the fact that none exists) confirms no arr2 value falls within [x minus d, x plus d], then x truly has no close neighbor. This check costs O(log(arr2 length)) per arr1 element, instead of a full O(arr2 length) scan.

> **Time and Space Complexity**
> 
> **Time:** O((arr1.length plus arr2.length) log(arr2.length)), sorting once plus one binary search per arr1 element.  
> **Space:** O(arr2.length) for the sorted copy.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every pair directly) | O(arr1.length times arr2.length) | O(1) | Correct, fine for the small given constraints, but not the most scalable. |
| Optimized (sort once, binary search per element) | O((n+m) log m) | O(m) | A genuine complexity class improvement, especially with larger arrays. |

---

## 11. Key Takeaways

Find the Distance Value Between Two Arrays is a direct "sort once, binary search repeatedly" optimization: since arr2 never changes, preparing it once turns every later closeness check from a full scan into a fast binary search.

### Common Mistakes

- Re-sorting arr2 inside the loop over arr1, instead of sorting it once outside the loop.
- Checking only one neighboring candidate instead of confirming both the found candidate and the fact that no smaller candidate could also be within range.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| d = 0 | An arr1 element only fails if it exactly matches some arr2 element. |
| arr2 is empty (though constraints guarantee at least 1 element) | Every arr1 element would trivially qualify. |

### Interview Tips

Pointing out that arr2 is fixed across every check, so sorting it once amortizes the cost across all of arr1, demonstrates recognizing the repeated-query structure clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the same arr2 is checked repeatedly"**, think: sort it once, and binary search for each arr1 element instead of a full scan.

### Interview Follow-up Questions

- How would you adapt this if arr2 could be updated between queries?
- How would you find the SPECIFIC arr1 elements that qualify, not just the count?

### Pattern Connections

- Any "sort once, binary search repeatedly" optimization for a fixed reference array checked against many queries.

> **Complexity Summary**
> 
> The brute force runs in O(arr1.length times arr2.length) time. The optimized sort-plus-binary-search approach runs in O((n+m) log m) time. Both use O(m) or O(1) space respectively.

---

## 12. Final Summary

- **Pattern:** sort a fixed reference array once, then binary search it repeatedly for each query.
- **Core Idea:** sort arr2, then for each arr1 element, binary search for the closest candidate at least x minus d, and confirm it (or its absence) falls outside the danger zone.
- **Time:** O(arr1.length times arr2.length) for the brute force, O((n+m) log m) for the optimized approach.
- **Space:** O(1) for the brute force, O(m) for the optimized approach.
- **Most Important Observation:** since arr2 is fixed across every check, sorting it once amortizes the preparation cost across all of arr1.
- **Interview Difficulty:** a clean, standard "sort once, binary search per query" optimization.
- **One line memory trick:** sort the fixed array once, binary search the closest candidate per query.

---

# Practice in the code editor

## Problem

Given two integer arrays arr1 and arr2, and the integer d, return the distance value between the two arrays.

The distance value is defined as the number of elements arr1[i] such that there is not any element arr2[j] where |arr1[i] - arr2[j]| <= d.

In other words, an element of arr1 is counted when every element of arr2 is strictly more than d away from it. Each position of arr1 is checked on its own, so equal values in arr1 are counted separately.

Input format: the first line contains three integers: the length of arr1, the length of arr2, and d. The second line contains the elements of arr1 separated by spaces. The third line contains the elements of arr2 separated by spaces.

Output format: print a single integer, the distance value.

## Examples

**Example 1**

```
Input:  arr1 = [4,5,8], arr2 = [10,9,1,8], d = 2
Output: 2
```

For arr1[0] = 4: |4-10| = 6 > 2, |4-9| = 5 > 2, |4-1| = 3 > 2, |4-8| = 4 > 2, so it counts. For arr1[1] = 5: |5-10| = 5, |5-9| = 4, |5-1| = 4, |5-8| = 3, all > 2, so it counts. For arr1[2] = 8: |8-8| = 0 <= 2, so it does not count. The distance value is 2.
**Example 2**

```
Input:  arr1 = [2,1,100,3], arr2 = [-5,-2,10,-3,7], d = 6
Output: 1
```

2 is within 6 of -2 (distance 4), 1 is within 6 of -2 (distance 3) and 3 is within 6 of 7 (distance 4), so they do not count. The closest element to 100 is 10 at distance 90 > 6, so only 100 counts.

## Constraints

- `1 <= arr1.length, arr2.length <= 500`
- `-1000 <= arr1[i], arr2[j] <= 1000`
- `0 <= d <= 100`

## Hints

<details><summary>Hint 1</summary>

Sort arr2 once, since it never changes across checks.

</details>

<details><summary>Hint 2</summary>

For each arr1 element x, binary search for the first arr2 value at least x - d.

</details>

<details><summary>Hint 3</summary>

x qualifies if that candidate (or its absence) confirms no value falls in [x-d, x+d].

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m, d;
    cin >> n >> m >> d;
    vector<int> arr1(n), arr2(m);
    for (auto& x : arr1) cin >> x;
    for (auto& x : arr2) cin >> x;

    // Write your solution here.
    // Print the count of arr1 elements with no arr2 element within distance d.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), m = sc.nextInt(), d = sc.nextInt();
        int[] arr1 = new int[n], arr2 = new int[m];
        for (int i = 0; i < n; i++) arr1[i] = sc.nextInt();
        for (int i = 0; i < m; i++) arr2[i] = sc.nextInt();

        // Write your solution here.
        // Print the count of arr1 elements with no arr2 element within distance d.
    }
}

```

**python**

```python
def main():
    n, m, d = map(int, input().split())
    arr1 = list(map(int, input().split()))
    arr2 = list(map(int, input().split()))

    # Write your solution here.
    # Print the count of arr1 elements with no arr2 element within distance d.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m, d] = data[0].split(/\s+/).map(Number);
const arr1 = data[1].split(/\s+/).map(Number);
const arr2 = data[2].split(/\s+/).map(Number);

// Write your solution here.
// Print the count of arr1 elements with no arr2 element within distance d.

```

## Sample test cases

**Test 1**

Input:

```
3 4 2
4 5 8
10 9 1 8
```

Expected output:

```
2
```

