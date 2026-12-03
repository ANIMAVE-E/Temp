# First Bad Version

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: binary-search · Category: Binary Search

> Brute force to optimized: sequential version checking versus binary search on the monotonic good-then-bad boundary.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/first-bad-version  
Code editor: https://algorithmxlr8.io/solve-dsa/first-bad-version

## 1. Problem Statement

**Problem Summary:** You are given n versions [1, 2, ..., n], and you want to find the first bad one, given that once a version is bad, all versions after it are bad too. You are given an API isBadVersion(version) that returns whether a given version is bad. Find the first bad version using as few calls to this API as possible.

![](../images/first-bad-version/1785419152834-359100606.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | n (total versions), an isBadVersion(v) API |
| Output | The first (smallest) bad version |
| Goal | Minimize calls to isBadVersion, ideally O(log n) |
| Constraints | 1 <= bad <= n <= 2^31 - 1 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Once true, always true afterward" (a monotonic boolean condition) | Binary search on the answer: find the exact boundary where the condition flips |
| "Minimize calls to an expensive check function" | Binary search minimizes the number of isBadVersion calls to O(log n) |

---

## 3. Understand the Problem

Versions form a sequence where everything before the first bad version is good, and everything from the first bad version onward is bad. This "good...good, bad...bad" monotonic shape is exactly the structure binary search exploits to find the exact transition point.

> **Analogy: Finding Where a Product Recall Batch Begins**
> 
> Picture a production line's output numbered sequentially, where a defect started at some unknown point and every unit after it is also defective. Testing a middle unit tells you whether the defect started before or at-or-after that point, letting you narrow down the exact starting unit quickly.

![](../images/first-bad-version/1785419154646-201358380.png)

*Good versions then bad versions is a monotonic boolean sequence, letting binary search find the exact boundary*

---

## 4. Understand with Examples

### Example: n = 5, first bad version = 4

Result: 4. Versions 1-3 are good, versions 4-5 are bad; the first bad one is 4.

---

## 5. How Should We Think?

Before checking every version sequentially from 1 upward, notice that isBadVersion forms a monotonic "false, false, ..., true, true, ..." sequence, and binary search can directly locate the exact index where it flips from false to true.

> 💡 **Building the Intuition**
> 
> Observation 1: If isBadVersion(mid) is true, the first bad version is at mid or somewhere before it, so the search range's upper bound can move to mid.  
>   
> Observation 2: If isBadVersion(mid) is false, the first bad version must be strictly after mid, so the lower bound can move to mid+1.  
>   
> Observation 3: This is the standard "find the first true in a monotonic false-then-true sequence" binary search template, converging when lo equals hi.  
>   
> Observation 4: Minimizing calls to isBadVersion (an expensive API call, conceptually) is exactly what binary search achieves, reducing calls from O(n) to O(log n).

This leads to binary searching directly on the version number: if isBadVersion(mid) is true, search the left half (including mid); otherwise, search the right half (excluding mid).

---

## 6. Brute Force Solution

Check versions 1, 2, 3, ... in order, calling isBadVersion on each, stopping at the first one that is bad.

### Step by step algorithm

- Starting from version 1, call isBadVersion(v) for each v in increasing order.
- Return the first v for which isBadVersion(v) is true.

**python**

```python
def first_bad_version_brute(n, is_bad_version):
    for v in range(1, n + 1):                  # check every version in order
        if is_bad_version(v):
            return v
    return -1
```

**java**

```java
public class Main {
    static int firstBadVersionBrute(int n) {
        for (int v = 1; v <= n; v++) {                 // check every version in order
            if (isBadVersion(v)) return v;
        }
        return -1;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int firstBadVersionBrute(int n) {
    for (int v = 1; v <= n; v++) {                    // check every version in order
        if (isBadVersion(v)) return v;
    }
    return -1;
}
```

### Why the code is written this way

- Checking versions sequentially directly finds the first bad one, guaranteed correct.
- This could call isBadVersion up to n times, far more than necessary given the monotonic structure.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n) calls to isBadVersion in the worst case.  
> **Space:** O(1).

**Limitation:** the monotonic good-then-bad structure allows binary search to find the exact boundary in O(log n) calls instead of O(n).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why sequential checking is unnecessary: the monotonic nature of isBadVersion (once true, always true afterward) means a single check at any midpoint tells you definitively which half contains the boundary.  
>   
> How the search proceeds: if isBadVersion(mid) is true, the answer is mid or earlier, so move hi to mid; if false, the answer is strictly later, so move lo to mid+1.  
>   
> Convergence: since the range strictly shrinks each step, lo and hi converge to the exact first bad version.  
>   
> The core idea: binary search directly on the version number, using isBadVersion as the monotonic condition.

Binary search with lo=1, hi=n. At each step, check isBadVersion(mid); move hi to mid if bad, or lo to mid+1 if not. Stop when lo equals hi.

---

## 9. Optimized Solution

### Dry run for n = 5, first bad version = 4

| lo | hi | mid | isBadVersion(mid) | Action |
|---|---|---|---|---|
| 1 | 5 | 3 | false | lo = 4 |
| 4 | 5 | 4 | true | hi = 4 |
| 4 | 4 | - | lo == hi | return 4 |

![](../images/first-bad-version/1785419157593-310163108.png)

*Binary search on the monotonic boolean condition converges on the exact boundary*

**python**

```python
def first_bad_version(n, is_bad_version):
    lo, hi = 1, n
    while lo < hi:
        mid = lo + (hi - lo) // 2
        if is_bad_version(mid):
            hi = mid                    # bad at or before mid, search left (inclusive)
        else:
            lo = mid + 1                 # good, search strictly right
    return lo
```

**java**

```java
public class Main {
    static int firstBadVersion(int n) {
        int lo = 1, hi = n;
        while (lo < hi) {
            int mid = lo + (hi - lo) / 2;
            if (isBadVersion(mid)) hi = mid;      // bad at or before mid
            else lo = mid + 1;                       // good, search strictly right
        }
        return lo;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int firstBadVersion(int n) {
    int lo = 1, hi = n;
    while (lo < hi) {
        int mid = lo + (hi - lo) / 2;
        if (isBadVersion(mid)) hi = mid;            // bad at or before mid
        else lo = mid + 1;                             // good, search strictly right
    }
    return lo;
}
```

### Why This Works

Because the sequence of versions is monotonic (all good versions come before all bad versions), the binary search invariant "the first bad version lies within [lo, hi]" is preserved at every step: moving hi to mid when isBadVersion(mid) is true never excludes a smaller valid answer (since mid itself is a valid candidate), and moving lo to mid+1 when false correctly excludes mid (known good). This converges exactly on the first bad version.

> **Time and Space Complexity**
> 
> **Time:** O(log n) calls to isBadVersion.  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Sequential check from version 1 | O(n) | O(1) | Correct, but far more API calls than necessary. |
| Binary search on the boundary | O(log n) | O(1) | The expected, efficient solution. |

---

## 11. Key Takeaways

First Bad Version is the canonical "binary search on a monotonic boolean condition" problem, minimizing calls to an expensive check function by finding the exact true/false boundary directly.

### Common Mistakes

- Using hi = mid - 1 instead of hi = mid when the version is bad, which could skip over the actual first bad version.
- Not minimizing API calls at all by checking versions sequentially, missing the point of the problem.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Version 1 is already bad | Correctly returns 1 immediately. |
| Only the last version, n, is bad | Still found correctly in O(log n) steps. |

### Interview Tips

Explicitly naming this as "binary search on the answer, using a monotonic predicate" ties it to a widely reusable technique beyond just this specific problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"minimize calls to an expensive check with a monotonic true/false result"**, think: binary search directly on the boundary.

### Interview Follow-up Questions

- How would you handle this if isBadVersion had a rate limit or cost per call?
- How would you find the LAST good version instead, using the same technique?

### Pattern Connections

- Any "binary search on the answer" problem where a monotonic condition replaces a direct value comparison.
- Capacity to Ship Packages Within D Days, Koko Eating Bananas, and similar problems using the identical monotonic-boundary binary search template.

> **Complexity Summary**
> 
> Sequential checking costs O(n) API calls; binary search costs O(log n), the expected and required solution.

---

## 12. Final Summary

- **Pattern:** binary search on a monotonic boolean condition, finding the exact false-to-true boundary.
- **Core Idea:** if isBadVersion(mid) is true, search left (inclusive of mid); otherwise search strictly right.
- **Time:** O(n) for sequential checking, O(log n) for binary search.
- **Space:** O(1) for both.
- **Most Important Observation:** a monotonic true/false sequence is just as valid a binary-search target as a sorted array of values.
- **Interview Difficulty:** a foundational, widely applicable binary-search-on-a-predicate problem.
- **One line memory trick:** bad means search left (inclusive), good means search right (exclusive).

---

# Practice in the code editor

## Problem

You are a product manager and currently leading a team to develop a new product. Unfortunately, the latest version of your product fails the quality check. Since each version is developed based on the previous version, all the versions after a bad version are also bad.

Suppose you have n versions [1, 2, ..., n] and you want to find out the first bad one, which causes all the following ones to be bad.

You are given an API bool isBadVersion(version) which returns whether version is bad. Implement a function to find the first bad version. You should minimize the number of calls to the API.

On this page the API is simulated from the input: you are given n and bad, and isBadVersion(v) returns true exactly when v >= bad. Use binary search over [1, n] so that only O(log n) checks are needed, and compute the middle as lo + (hi - lo) / 2 so it does not overflow when n is close to 2^31 - 1.

Input format: a single line with two integers n and bad separated by a space.

Output format: print a single integer, the first bad version.

## Examples

**Example 1**

```
Input:  n = 5, bad = 4
Output: 4
```

call isBadVersion(3) -> false, call isBadVersion(5) -> true, call isBadVersion(4) -> true. Version 3 is good and version 4 is bad, so 4 is the first bad version.
**Example 2**

```
Input:  n = 1, bad = 1
Output: 1
```

There is only one version and it is bad, so the answer is 1.

## Constraints

- `1 <= bad <= n <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

Binary search lo=1, hi=n.

</details>

<details><summary>Hint 2</summary>

If isBadVersion(mid), move hi to mid (mid is a valid candidate).

</details>

<details><summary>Hint 3</summary>

Otherwise move lo to mid+1; stop when lo equals hi.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long n, bad;
    cin >> n >> bad;

    // Write your solution here.
    // Print the first bad version.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long n = sc.nextLong(), bad = sc.nextLong();

        // Write your solution here.
        // Print the first bad version.
    }
}

```

**python**

```python
def main():
    n, bad = map(int, input().split())

    # Write your solution here.
    # Print the first bad version.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, bad] = data[0].split(' ').map(Number);

// Write your solution here.
// Print the first bad version.

```

## Sample test cases

**Test 1**

Input:

```
5 4
```

Expected output:

```
4
```

