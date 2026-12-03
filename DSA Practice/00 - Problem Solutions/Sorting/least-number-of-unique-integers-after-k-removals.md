# Least Number of Unique Integers After K Removals

Difficulty: **Advanced** · Level 3 · 8 min read · Tags: Sorting, Greedy, Hash Table · Category: Sorting

> Minimize distinct values remaining after removing exactly k elements, using a greedy sort-by-frequency elimination strategy.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/least-number-of-unique-integers-after-k-removals  
Code editor: https://algorithmxlr8.io/solve-dsa/least-number-of-unique-integers-after-k-removals

## 1. Problem Statement

Given an integer array arr and an integer k, remove exactly k elements from the array (choosing which ones freely) to minimize the number of distinct values remaining. Return that minimum count.

![](../images/least-number-of-unique-integers-after-k-removals/1785096274914-788093886.png)

*Fully removing the rarest value groups first eliminates the most distinct values for the fewest total removals.*

| Field | Details |
|---|---|
| Input | arr[] (can have repeated values), k (exact number of elements to remove) |
| Goal | Minimize the number of distinct values remaining after removing exactly k elements |

---

## 2. Pattern Detection

To eliminate a distinct value entirely, EVERY occurrence of it must be removed. To minimize the remaining distinct count for a fixed removal budget, always target the value with the FEWEST occurrences first, since it costs the least to eliminate completely. This is a classic greedy-by-frequency problem.

> 💡 **Connection**
> 
> Sorting by frequency (not by value) and greedily consuming the smallest groups first is the same idea as Task Scheduler's frequency-driven greedy reasoning, just applied to elimination instead of scheduling.

---

## 3. Understand the Problem

Picture jars of marbles, one color per jar, holding however many marbles of that color exist in the array. To empty out (eliminate) a color entirely, every marble in that jar must be removed. With a limited removal budget, emptying the jar with the FEWEST marbles first eliminates a color for the cheapest possible cost, always the best use of the budget.

![](../images/least-number-of-unique-integers-after-k-removals/1785096276958-423194708.png)

*Emptying the smallest jars first eliminates the most colors for a given budget.*

- Count the frequency of every distinct value.
- Sort these frequencies ascending.
- Greedily "spend" the removal budget k on the smallest frequency groups first, fully eliminating each one (reducing the distinct count by one) as long as the budget covers its full frequency.

---

## 4. Understand with Examples

arr = [4,3,1,1,3,3,2], k = 3. Frequencies: 4 appears 1 time, 1 appears 2 times, 3 appears 3 times, 2 appears 1 time. Sorted frequencies: [1, 1, 2, 3].

| Frequency group processed | k remaining before | Fits within budget? | k remaining after | Unique count |
|---|---|---|---|---|
| 1 (either 4 or 2) | 3 | yes (1 <= 3) | 2 | 3 (started at 4) |
| 1 (the other of 4 or 2) | 2 | yes (1 <= 2) | 1 | 2 |
| 2 (value 1) | 1 | no (2 > 1), stop | 1 | 2 (final) |

> **Answer**
> 
> After removing both single-occurrence values (4 and 2) using 2 of the 3 removal budget, the last removal is not enough to eliminate the frequency-2 group (value 1), so 2 distinct values remain: 1 and 3, matching the expected output of 2.

---

## 5. How Should We Think?

A direct simulation repeatedly finds the current smallest-frequency value and removes one occurrence of it, one at a time, for k total removal steps. This directly implements the greedy rule but rescans the frequency map at every single step.

Sorting the frequencies once up front lets the greedy elimination proceed in a single pass: process frequency groups in ascending order, fully consuming the budget on the smallest group before moving to the next, stopping the moment the budget can no longer fully eliminate the current group.

---

## 6. Brute Force Solution

Repeatedly find the value with the current smallest frequency and remove one occurrence, k times total.

**python**

```python
def find_least_num_of_unique_ints(arr, k):
    freq = {}
    for v in arr:
        freq[v] = freq.get(v, 0) + 1

    values = list(freq.keys())
    remaining = k
    while remaining > 0:
        min_val = min(values, key=lambda v: freq[v])
        freq[min_val] -= 1
        remaining -= 1
        if freq[min_val] == 0:
            values.remove(min_val)

    return len(values)


if __name__ == "__main__":
    print(find_least_num_of_unique_ints([5, 5, 4], 1))
    print(find_least_num_of_unique_ints([4, 3, 1, 1, 3, 3, 2], 3))
```

**java**

```java
import java.util.*;

public class Main {
    static int findLeastNumOfUniqueInts(int[] arr, int k) {
        Map<Integer, Integer> freq = new HashMap<>();
        for (int v : arr) freq.merge(v, 1, Integer::sum);

        for (int step = 0; step < k; step++) {
            int minKey = -1, minVal = Integer.MAX_VALUE;
            for (Map.Entry<Integer, Integer> e : freq.entrySet()) {
                if (e.getValue() < minVal) { minVal = e.getValue(); minKey = e.getKey(); }
            }
            freq.put(minKey, freq.get(minKey) - 1);
            if (freq.get(minKey) == 0) freq.remove(minKey);
        }
        return freq.size();
    }

    public static void main(String[] args) {
        System.out.println(findLeastNumOfUniqueInts(new int[]{5, 5, 4}, 1));
        System.out.println(findLeastNumOfUniqueInts(new int[]{4, 3, 1, 1, 3, 3, 2}, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findLeastNumOfUniqueInts(vector<int>& arr, int k) {
    unordered_map<int, int> freq;
    for (int v : arr) freq[v]++;

    for (int step = 0; step < k; step++) {
        int minKey = -1, minVal = INT_MAX;
        for (auto& [key, val] : freq) {
            if (val < minVal) { minVal = val; minKey = key; }
        }
        freq[minKey]--;
        if (freq[minKey] == 0) freq.erase(minKey);
    }
    return freq.size();
}

int main() {
    vector<int> arr1 = {5, 5, 4};
    cout << findLeastNumOfUniqueInts(arr1, 1) << endl;
    vector<int> arr2 = {4, 3, 1, 1, 3, 3, 2};
    cout << findLeastNumOfUniqueInts(arr2, 3) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(k * d) | d is the number of distinct values, rescanned every one of the k removal steps |
| Space | O(d) | The frequency map |

> **Bottleneck**
> 
> Rescanning for the current minimum on every single removal step is unnecessary once frequencies are sorted once up front.

---

## 8. Optimize the Solution

Count frequencies once, then sort them ascending. Walk the sorted frequencies; for each, if the remaining budget k is at least that frequency, spend k on fully eliminating it (decrementing k and the unique count); otherwise, the budget cannot fully eliminate this or any later (larger) group, so stop.

- Count frequencies, O(n).
- Sort the frequency values, O(d log d).
- Walk sorted frequencies once, greedily eliminating groups the budget can fully afford, O(d).

---

## 9. Optimized Solution

**python**

```python
def find_least_num_of_unique_ints(arr, k):
    freq = {}
    for v in arr:
        freq[v] = freq.get(v, 0) + 1

    counts = sorted(freq.values())
    unique = len(counts)

    for c in counts:
        if k >= c:
            k -= c
            unique -= 1
        else:
            break

    return unique


if __name__ == "__main__":
    print(find_least_num_of_unique_ints([5, 5, 4], 1))
    print(find_least_num_of_unique_ints([4, 3, 1, 1, 3, 3, 2], 3))
```

**java**

```java
import java.util.*;

public class Main {
    static int findLeastNumOfUniqueInts(int[] arr, int k) {
        Map<Integer, Integer> freq = new HashMap<>();
        for (int v : arr) freq.merge(v, 1, Integer::sum);

        List<Integer> counts = new ArrayList<>(freq.values());
        Collections.sort(counts);
        int unique = counts.size();

        for (int c : counts) {
            if (k >= c) {
                k -= c;
                unique--;
            } else {
                break;
            }
        }
        return unique;
    }

    public static void main(String[] args) {
        System.out.println(findLeastNumOfUniqueInts(new int[]{5, 5, 4}, 1));
        System.out.println(findLeastNumOfUniqueInts(new int[]{4, 3, 1, 1, 3, 3, 2}, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findLeastNumOfUniqueInts(vector<int>& arr, int k) {
    unordered_map<int, int> freq;
    for (int v : arr) freq[v]++;

    vector<int> counts;
    for (auto& [key, val] : freq) counts.push_back(val);
    sort(counts.begin(), counts.end());
    int unique = counts.size();

    for (int c : counts) {
        if (k >= c) {
            k -= c;
            unique--;
        } else {
            break;
        }
    }
    return unique;
}

int main() {
    vector<int> arr1 = {5, 5, 4};
    cout << findLeastNumOfUniqueInts(arr1, 1) << endl;
    vector<int> arr2 = {4, 3, 1, 1, 3, 3, 2};
    cout << findLeastNumOfUniqueInts(arr2, 3) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, repeated min-scan | O(k * d) | O(d) |
| Optimized, sort frequencies then single pass | O(n + d log d) | O(d) |

---

## 11. Key Takeaways

- Minimizing distinct values under a removal budget is a greedy-by-frequency problem: always target the smallest frequency group first.
- Sorting frequencies once, rather than repeatedly rescanning for the current minimum, turns a per-step search into a single linear sweep.
- The moment the budget cannot fully afford the current (smallest remaining) group, no later group can be afforded either, since frequencies are sorted ascending.

---

## 12. Final Summary

Least Number of Unique Integers After K Removals is solved by counting frequencies, sorting them ascending, and greedily eliminating the smallest frequency groups first while the removal budget allows, since fully eliminating the rarest values first always minimizes the remaining distinct count.

---

# Practice in the code editor

## Problem

Given an array of integers arr and an integer k, find the least number of unique integers after removing exactly k elements.

You remove k elements of the array (k positions, not k distinct values), and you want as few distinct values as possible to remain. A value disappears completely only when all of its copies are removed, so it is best to remove the values that occur the fewest times first.

If k equals the length of the array, every element is removed and the answer is 0.

Input format: The first line contains two integers n and k, where n is the length of arr. The second line contains the n integers of arr separated by spaces.

Output format: Print a single integer, the least number of unique integers left after removing exactly k elements.

## Examples

**Example 1**

```
Input:  arr = [5,5,4], k = 1
Output: 1
```

Remove the single 4. Only the value 5 is left, so there is 1 unique integer.
**Example 2**

```
Input:  arr = [4,3,1,1,3,3,2], k = 3
Output: 2
```

Remove 4, 2 and either one of the two 1s. The remaining values are 1 and 3, so 2 unique integers are left.

## Constraints

- `1 <= arr.length <= 10^5`
- `1 <= arr[i] <= 10^9`
- `0 <= k <= arr.length`

## Hints

<details><summary>Hint 1</summary>

Count the frequency of every distinct value.

</details>

<details><summary>Hint 2</summary>

Sort these frequencies ascending; eliminating a value entirely requires removing ALL of its occurrences.

</details>

<details><summary>Hint 3</summary>

Greedily eliminate the smallest frequency groups first, since that removes the most distinct values for the fewest total removals; stop once the remaining budget cannot fully eliminate the next group.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> arr(n);
    for (int i = 0; i < n; i++) cin >> arr[i];

    // Write your solution here.
    // Count frequencies, sort them ascending. Greedily eliminate the
    // smallest frequency groups first while k allows, decrementing
    // both k and the unique count. Stop once k can no longer fully
    // eliminate the current group. Print the final unique count.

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
        int k = sc.nextInt();
        int[] arr = new int[n];
        for (int i = 0; i < n; i++) arr[i] = sc.nextInt();

        // Write your solution here.
        // Count frequencies, sort them ascending. Greedily eliminate the
        // smallest frequency groups first while k allows, decrementing
        // both k and the unique count. Stop once k can no longer fully
        // eliminate the current group. Print the final unique count.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    arr = list(map(int, input().split()))

    # Write your solution here.
    # Count frequencies, sort them ascending. Greedily eliminate the
    # smallest frequency groups first while k allows, decrementing
    # both k and the unique count. Stop once k can no longer fully
    # eliminate the current group. Print the final unique count.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(' ').map(Number);
const arr = data[1].split(' ').map(Number);

// Write your solution here.
// Count frequencies, sort them ascending. Greedily eliminate the
// smallest frequency groups first while k allows, decrementing
// both k and the unique count. Stop once k can no longer fully
// eliminate the current group. Print the final unique count.

```

## Sample test cases

**Test 1**

Input:

```
3 1
5 5 4
```

Expected output:

```
1
```
**Test 2**

Input:

```
7 3
4 3 1 1 3 3 2
```

Expected output:

```
2
```

