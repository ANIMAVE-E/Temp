# Sort Array By Increasing Frequency

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: Sorting, Hash Table, Array · Category: Sorting

> Sort an array by ascending frequency, breaking ties by descending value, using a hash map and a composite sort key.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/sort-array-by-increasing-frequency  
Code editor: https://algorithmxlr8.io/solve-dsa/sort-array-by-increasing-frequency

## 1. Problem Statement

Given an array of integers nums, sort it by increasing frequency of each value. If multiple values share the same frequency, sort those values in decreasing order.

![](../images/sort-array-by-increasing-frequency/1785062407888-579839703.png)

*A custom sort key combines frequency ascending with value descending as a tiebreaker.*

| Field | Details |
|---|---|
| Input | nums[] (may contain duplicates and negatives) |
| Primary order | By frequency, ascending (rarest values first) |
| Tiebreak | Among equal frequencies, by value, descending |

---

## 2. Pattern Detection

Sorting by a DERIVED property (here, frequency) rather than the value itself is a custom-comparator sorting problem: compute the property for every element first (a hash map from value to frequency), then sort using a composite key combining that property with a tiebreaker.

> 💡 **Connection**
> 
> The composite sort key (frequency, then negated value) is the same technique as sorting by multiple criteria in one pass, common whenever a primary sort key has ties that need a secondary rule.

---

## 3. Understand the Problem

Picture a bookshelf being reorganized so the rarest titles (fewest copies) come first. When two titles are equally rare, the one with the numerically or alphabetically LATER title goes first among that tied group.

![](../images/sort-array-by-increasing-frequency/1785062410314-252049473.png)

*Rarer values sort first; among equally rare values, the larger one comes first.*

- Count the frequency of every distinct value first, using a hash map.
- Sort using a composite key: primarily by frequency ascending, and for ties, by value descending.
- Every occurrence of a value (including duplicates) uses the same frequency for sorting purposes.

---

## 4. Understand with Examples

nums = [1,1,2,2,2,3]. Frequencies: 1 appears 2 times, 2 appears 3 times, 3 appears 1 time.

| Value | Frequency | Sort key (frequency, -value) |
|---|---|---|
| 3 | 1 | (1, -3) |
| 1 | 2 | (2, -1) |
| 2 | 3 | (3, -2) |

> **Answer**
> 
> Sorted by frequency ascending, the order is 3 (freq 1), then both 1s (freq 2), then all three 2s (freq 3), giving [3, 1, 1, 2, 2, 2], matching the expected output exactly.

---

## 5. How Should We Think?

A direct approach could use a manual comparison-based sort (like bubble sort) directly comparing frequencies looked up from a precomputed map, which correctly implements the ordering rule but is quadratic.

Using a built-in efficient sort with a custom comparator (or sort key) directly encodes the two-level ordering rule: primary key is frequency ascending, secondary key is value descending, computed once per element before sorting begins.

---

## 6. Brute Force Solution

Precompute frequencies, then use a simple O(n^2) comparison-based sort (bubble sort) applying the frequency-then-value ordering rule directly.

**python**

```python
def frequency_sort(nums):
    freq = {}
    for n in nums:
        freq[n] = freq.get(n, 0) + 1

    result = list(nums)
    n = len(result)
    for i in range(n):
        for j in range(n - 1 - i):
            a, b = result[j], result[j + 1]
            swap = False
            if freq[a] > freq[b]:
                swap = True
            elif freq[a] == freq[b] and a < b:
                swap = True
            if swap:
                result[j], result[j + 1] = result[j + 1], result[j]

    return result


if __name__ == "__main__":
    print(frequency_sort([1, 1, 2, 2, 2, 3]))
    print(frequency_sort([2, 3, 1, 3, 2]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[] frequencySort(int[] nums) {
        Map<Integer, Integer> freq = new HashMap<>();
        for (int n : nums) freq.merge(n, 1, Integer::sum);

        int[] result = nums.clone();
        int n = result.length;
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n - 1 - i; j++) {
                int a = result[j], b = result[j + 1];
                boolean swap = freq.get(a) > freq.get(b) || (freq.get(a).equals(freq.get(b)) && a < b);
                if (swap) {
                    result[j] = b;
                    result[j + 1] = a;
                }
            }
        }
        return result;
    }

    public static void main(String[] args) {
        System.out.println(Arrays.toString(frequencySort(new int[]{1, 1, 2, 2, 2, 3})));
        System.out.println(Arrays.toString(frequencySort(new int[]{2, 3, 1, 3, 2})));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> frequencySort(vector<int>& nums) {
    unordered_map<int, int> freq;
    for (int n : nums) freq[n]++;

    vector<int> result = nums;
    int n = result.size();
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n - 1 - i; j++) {
            int a = result[j], b = result[j + 1];
            bool swap_needed = freq[a] > freq[b] || (freq[a] == freq[b] && a < b);
            if (swap_needed) {
                swap(result[j], result[j + 1]);
            }
        }
    }
    return result;
}

int main() {
    vector<int> nums1 = {1, 1, 2, 2, 2, 3};
    for (int x : frequencySort(nums1)) cout << x << " ";
    cout << endl;
    vector<int> nums2 = {2, 3, 1, 3, 2};
    for (int x : frequencySort(nums2)) cout << x << " ";
    cout << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n^2) | Bubble sort compares and swaps repeatedly |
| Space | O(n) | The frequency map and the result array |

> **Bottleneck**
> 
> A general-purpose efficient sort with the same comparison rule achieves the identical result in O(n log n) instead.

---

## 8. Optimize the Solution

Precompute the frequency map once, O(n). Use an efficient built-in sort with a composite key of (frequency, -value), so ties in frequency naturally break by value descending because a smaller negated value corresponds to a larger original value.

- Build the frequency map, O(n).
- Sort using key = (frequency[x], -x), O(n log n).
- The negation trick turns "descending by value" into a simple ascending sort on the negated value.

---

## 9. Optimized Solution

**python**

```python
def frequency_sort(nums):
    freq = {}
    for n in nums:
        freq[n] = freq.get(n, 0) + 1

    return sorted(nums, key=lambda x: (freq[x], -x))


if __name__ == "__main__":
    print(frequency_sort([1, 1, 2, 2, 2, 3]))
    print(frequency_sort([2, 3, 1, 3, 2]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[] frequencySort(int[] nums) {
        Map<Integer, Integer> freq = new HashMap<>();
        for (int n : nums) freq.merge(n, 1, Integer::sum);

        Integer[] boxed = Arrays.stream(nums).boxed().toArray(Integer[]::new);
        Arrays.sort(boxed, (a, b) -> {
            if (!freq.get(a).equals(freq.get(b))) return freq.get(a) - freq.get(b);
            return b - a;
        });

        int[] result = new int[boxed.length];
        for (int i = 0; i < boxed.length; i++) result[i] = boxed[i];
        return result;
    }

    public static void main(String[] args) {
        System.out.println(Arrays.toString(frequencySort(new int[]{1, 1, 2, 2, 2, 3})));
        System.out.println(Arrays.toString(frequencySort(new int[]{2, 3, 1, 3, 2})));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> frequencySort(vector<int>& nums) {
    unordered_map<int, int> freq;
    for (int n : nums) freq[n]++;

    vector<int> result = nums;
    sort(result.begin(), result.end(), [&](int a, int b) {
        if (freq[a] != freq[b]) return freq[a] < freq[b];
        return a > b;
    });
    return result;
}

int main() {
    vector<int> nums1 = {1, 1, 2, 2, 2, 3};
    for (int x : frequencySort(nums1)) cout << x << " ";
    cout << endl;
    vector<int> nums2 = {2, 3, 1, 3, 2};
    for (int x : frequencySort(nums2)) cout << x << " ";
    cout << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, bubble sort | O(n^2) | O(n) |
| Optimized, built-in sort with composite key | O(n log n) | O(n) |

---

## 11. Key Takeaways

- Sorting by a derived property means computing that property for every element first, then sorting with it as the key.
- A composite sort key (primary, secondary) elegantly encodes multi-level ordering rules without custom comparator logic in many languages.
- Negating a value turns "sort descending by this value" into a simple ascending sort, a handy trick when only one direction of sort is directly available.

---

## 12. Final Summary

Sort Array By Increasing Frequency is solved by precomputing each value's frequency, then sorting with a composite key of (frequency ascending, value descending). The negated-value trick turns the descending tiebreak into a simple ascending comparison, giving an O(n log n) solution.

---

# Practice in the code editor

## Problem

Given an array of integers nums, sort the array in increasing order based on the frequency of the values. If multiple values have the same frequency, sort them in decreasing order.

Return the sorted array.

The frequency of a value is the number of times it appears in nums. Every copy of a value is kept, and all copies of one value end up next to each other. Values with a lower frequency come first; among values with equal frequency, the larger value comes first.

Input format: The first line contains an integer n, the length of nums. The second line contains the n elements of nums separated by single spaces.

Output format: Print the sorted array on one line, with the elements separated by single spaces.

## Examples

**Example 1**

```
Input:  nums = [1,1,2,2,2,3]
Output: [3,1,1,2,2,2]
```

'3' has a frequency of 1, '1' has a frequency of 2, and '2' has a frequency of 3.
**Example 2**

```
Input:  nums = [2,3,1,3,2]
Output: [1,3,3,2,2]
```

'1' has a frequency of 1. '2' and '3' both have a frequency of 2, so they are sorted in decreasing order: 3 before 2.
**Example 3**

```
Input:  nums = [-1,1,-6,4,5,-6,1,4,1]
Output: [5,-1,4,4,-6,-6,1,1,1]
```

5 and -1 appear once (5 first because it is larger), 4 and -6 appear twice (4 first), and 1 appears three times.

## Constraints

- `1 <= nums.length <= 100`
- `-100 <= nums[i] <= 100`

## Hints

<details><summary>Hint 1</summary>

Count the frequency of every distinct value with a hash map.

</details>

<details><summary>Hint 2</summary>

Sort using a composite key: primarily by frequency ascending.

</details>

<details><summary>Hint 3</summary>

For values with equal frequency, break the tie by sorting those values in descending order.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Count each value's frequency. Sort using a composite key:
    // frequency ascending, and for ties, value descending. Print the
    // resulting array, space separated.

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
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Count each value's frequency. Sort using a composite key:
        // frequency ascending, and for ties, value descending. Print the
        // resulting array, space separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Count each value's frequency. Sort using a composite key:
    # frequency ascending, and for ties, value descending. Print the
    # resulting array, space separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Count each value's frequency. Sort using a composite key:
// frequency ascending, and for ties, value descending. Print the
// resulting array, space separated.

```

## Sample test cases

**Test 1**

Input:

```
6
1 1 2 2 2 3
```

Expected output:

```
3 1 1 2 2 2
```
**Test 2**

Input:

```
5
2 3 1 3 2
```

Expected output:

```
1 3 3 2 2
```
**Test 3**

Input:

```
9
-1 1 -6 4 5 -6 1 4 1
```

Expected output:

```
5 -1 4 4 -6 -6 1 1 1
```

