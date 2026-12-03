# Intersection of Two Arrays

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: Sorting, Hash Table, Array · Category: Sorting

> Find the unique values present in both of two arrays, using a hash set for O(1) membership checks.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/intersection-of-two-arrays  
Code editor: https://algorithmxlr8.io/solve-dsa/intersection-of-two-arrays

## 1. Problem Statement

Given two integer arrays nums1 and nums2, return an array of their intersection. Each element in the result must be unique. Since the original problem allows any order, this document produces a sorted-ascending result for a deterministic, verifiable output.

![](../images/intersection-of-two-arrays/1785062103881-200082103.png)

*A hash set of one array lets the other array be scanned for shared values in linear time.*

| Field | Details |
|---|---|
| Input | nums1[], nums2[] (can contain duplicates within each array) |
| Output | Unique values present in BOTH arrays |
| Order | Any order accepted by the original problem; this document uses sorted-ascending for determinism |

---

## 2. Pattern Detection

"Which elements appear in both collections" is a classic hash-set membership problem: put one array into a set for O(1) lookups, then scan the other array checking membership.

> 💡 **Connection**
> 
> This is the array-intersection sibling of the far more common "does this element exist" hash-set pattern seen throughout the Hash Tables category.

---

## 3. Understand the Problem

Picture two guest lists for different events. The "common guests" list should contain every name that appears on BOTH lists, with each name listed only once even if it appeared multiple times on either original list.

![](../images/intersection-of-two-arrays/1785062106168-175627256.png)

*A name only makes the common list if it appears in both original lists, listed once.*

- Put every value from nums1 into a hash set for O(1) membership checks.
- Scan nums2, adding any value found in that set to a RESULT set (which naturally deduplicates).
- Sort the final result for a single, deterministic, verifiable output.

---

## 4. Understand with Examples

nums1 = [4,9,5], nums2 = [9,4,9,8,4].

| Value in nums2 | In set1 (built from nums1)? | Added to result? |
|---|---|---|
| 9 | yes | yes |
| 4 | yes | yes (already added, set dedupes) |
| 9 | yes | no-op, already present |
| 8 | no | no |
| 4 | yes | no-op, already present |

> **Answer**
> 
> The result set contains {4, 9}. Sorted ascending, the deterministic output is [4, 9], matching what this document's algorithm produces exactly.

---

## 5. How Should We Think?

A direct approach checks every element of nums1 against every element of nums2, which is correct but quadratic in the worst case.

Converting one array to a hash set turns each membership check into O(1), so scanning the other array once finds all shared values in linear time overall.

---

## 6. Brute Force Solution

For each value in nums1, scan all of nums2 looking for a match, adding matches to a result set.

**python**

```python
def intersection(nums1, nums2):
    result = set()
    for a in nums1:
        for b in nums2:
            if a == b:
                result.add(a)
                break
    return sorted(result)


if __name__ == "__main__":
    print(intersection([1, 2, 2, 1], [2, 2]))
    print(intersection([4, 9, 5], [9, 4, 9, 8, 4]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[] intersection(int[] nums1, int[] nums2) {
        Set<Integer> result = new TreeSet<>();
        for (int a : nums1) {
            for (int b : nums2) {
                if (a == b) {
                    result.add(a);
                    break;
                }
            }
        }
        int[] arr = new int[result.size()];
        int idx = 0;
        for (int v : result) arr[idx++] = v;
        return arr;
    }

    public static void main(String[] args) {
        System.out.println(Arrays.toString(intersection(new int[]{1, 2, 2, 1}, new int[]{2, 2})));
        System.out.println(Arrays.toString(intersection(new int[]{4, 9, 5}, new int[]{9, 4, 9, 8, 4})));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> intersection(vector<int>& nums1, vector<int>& nums2) {
    set<int> result;
    for (int a : nums1) {
        for (int b : nums2) {
            if (a == b) {
                result.insert(a);
                break;
            }
        }
    }
    return vector<int>(result.begin(), result.end());
}

int main() {
    vector<int> a1 = {1, 2, 2, 1}, b1 = {2, 2};
    for (int x : intersection(a1, b1)) cout << x << " ";
    cout << endl;
    vector<int> a2 = {4, 9, 5}, b2 = {9, 4, 9, 8, 4};
    for (int x : intersection(a2, b2)) cout << x << " ";
    cout << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n * m) | n and m are the lengths of nums1 and nums2, every pair checked |
| Space | O(min(n, m)) | The result set, at most the smaller array's unique count |

> **Bottleneck**
> 
> Repeatedly rescanning nums2 for every element of nums1 is unnecessary once membership can be checked in O(1) via a hash set.

---

## 8. Optimize the Solution

Build a hash set from nums1 once, O(n). Then scan nums2 once, adding any value found in that set to a result set, O(m). Sort the result for a deterministic output.

- Build set1 from nums1, O(n).
- Scan nums2, checking membership in set1 and collecting matches into a result set, O(m).
- Sort the result set for a single canonical output.

---

## 9. Optimized Solution

**python**

```python
def intersection(nums1, nums2):
    set1 = set(nums1)
    result = set()
    for n in nums2:
        if n in set1:
            result.add(n)
    return sorted(result)


if __name__ == "__main__":
    print(intersection([1, 2, 2, 1], [2, 2]))
    print(intersection([4, 9, 5], [9, 4, 9, 8, 4]))
```

**java**

```java
import java.util.*;

public class Main {
    static int[] intersection(int[] nums1, int[] nums2) {
        Set<Integer> set1 = new HashSet<>();
        for (int n : nums1) set1.add(n);

        Set<Integer> result = new TreeSet<>();
        for (int n : nums2) {
            if (set1.contains(n)) result.add(n);
        }

        int[] arr = new int[result.size()];
        int idx = 0;
        for (int v : result) arr[idx++] = v;
        return arr;
    }

    public static void main(String[] args) {
        System.out.println(Arrays.toString(intersection(new int[]{1, 2, 2, 1}, new int[]{2, 2})));
        System.out.println(Arrays.toString(intersection(new int[]{4, 9, 5}, new int[]{9, 4, 9, 8, 4})));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> intersection(vector<int>& nums1, vector<int>& nums2) {
    unordered_set<int> set1(nums1.begin(), nums1.end());
    set<int> result;
    for (int n : nums2) {
        if (set1.count(n)) result.insert(n);
    }
    return vector<int>(result.begin(), result.end());
}

int main() {
    vector<int> a1 = {1, 2, 2, 1}, b1 = {2, 2};
    for (int x : intersection(a1, b1)) cout << x << " ";
    cout << endl;
    vector<int> a2 = {4, 9, 5}, b2 = {9, 4, 9, 8, 4};
    for (int x : intersection(a2, b2)) cout << x << " ";
    cout << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, nested scan | O(n * m) | O(min(n, m)) |
| Optimized, hash set membership | O(n + m) | O(n + m) |

---

## 11. Key Takeaways

- Converting one collection to a hash set is the standard way to speed up repeated membership checks from O(n) to O(1) each.
- Using a set (not a list) for the result naturally deduplicates without extra bookkeeping.
- Sorting is a simple, common way to produce a single deterministic answer when a problem otherwise accepts any order.

---

## 12. Final Summary

Intersection of Two Arrays is solved by converting one array to a hash set for O(1) membership checks, then scanning the other array once to collect shared values into a deduplicated result set. Sorting that result gives a single deterministic output in O(n + m) time.

---

# Practice in the code editor

## Problem

Given two integer arrays nums1 and nums2, return an array of their intersection. Each element in the result must be unique.

A value belongs to the intersection when it appears at least once in nums1 and at least once in nums2. Values that repeat in either array still appear only once in the result.

The original problem lets you return the result in any order. This version needs one exact answer, so the values must be printed in ascending order.

Input format: the first line contains n1, the length of nums1. The second line contains the n1 values of nums1. The third line contains n2, the length of nums2. The fourth line contains the n2 values of nums2.

Output format: print the unique common values in ascending order, space separated on one line.

## Examples

**Example 1**

```
Input:  nums1 = [1,2,2,1], nums2 = [2,2]
Output: [2]
```

2 is the only value present in both arrays, and it is listed once even though it repeats.
**Example 2**

```
Input:  nums1 = [4,9,5], nums2 = [9,4,9,8,4]
Output: [4,9]
```

4 and 9 appear in both arrays, while 5 and 8 appear in only one. In ascending order the answer is [4,9].

## Constraints

- `1 <= nums1.length, nums2.length <= 1000`
- `0 <= nums1[i], nums2[i] <= 1000`

## Hints

<details><summary>Hint 1</summary>

Put all values from nums1 into a hash set for O(1) membership checks.

</details>

<details><summary>Hint 2</summary>

Scan nums2, adding any value found in that set to a result set, which naturally deduplicates.

</details>

<details><summary>Hint 3</summary>

Sort the result set ascending before printing for a deterministic output.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n1;
    cin >> n1;
    vector<int> nums1(n1);
    for (int i = 0; i < n1; i++) cin >> nums1[i];
    int n2;
    cin >> n2;
    vector<int> nums2(n2);
    for (int i = 0; i < n2; i++) cin >> nums2[i];

    // Write your solution here.
    // Build a hash set from nums1. Scan nums2, collecting values found
    // in that set into a result set (dedupes automatically). Sort the
    // result ascending and print, space separated (empty line if none).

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
        int[] nums1 = new int[n1];
        for (int i = 0; i < n1; i++) nums1[i] = sc.nextInt();
        int n2 = sc.nextInt();
        int[] nums2 = new int[n2];
        for (int i = 0; i < n2; i++) nums2[i] = sc.nextInt();

        // Write your solution here.
        // Build a hash set from nums1. Scan nums2, collecting values found
        // in that set into a result set (dedupes automatically). Sort the
        // result ascending and print, space separated (empty line if none).
    }
}

```

**python**

```python
def main():
    n1 = int(input())
    nums1 = list(map(int, input().split()))
    n2 = int(input())
    nums2 = list(map(int, input().split()))

    # Write your solution here.
    # Build a hash set from nums1. Scan nums2, collecting values found
    # in that set into a result set (dedupes automatically). Sort the
    # result ascending and print, space separated (empty line if none).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n1 = parseInt(data[0]);
const nums1 = data[1].split(' ').map(Number);
const n2 = parseInt(data[2]);
const nums2 = data[3].split(' ').map(Number);

// Write your solution here.
// Build a hash set from nums1. Scan nums2, collecting values found
// in that set into a result set (dedupes automatically). Sort the
// result ascending and print, space separated (empty line if none).

```

## Sample test cases

**Test 1**

Input:

```
4
1 2 2 1
2
2 2
```

Expected output:

```
2
```
**Test 2**

Input:

```
3
4 9 5
5
9 4 9 8 4
```

Expected output:

```
4 9
```

