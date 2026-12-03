# Permutation Transformation

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: divide and conquer, recursion · Category: Divide And Conquer

> Compute the depth of every element in a tree built by recursively rooting each subarray at its maximum, using direct divide and conquer recursion over index ranges.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1490d-permutation-transformation  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1490d-permutation-transformation

## Problem Statement

Given a permutation of length n, build a rooted binary tree by making the maximum element the root, recursively building the left subtree from everything before it and the right subtree from everything after it. Find the depth of every element in this tree, where the root has depth 0 and every child is exactly one level deeper than its parent.

![The maximum element always becomes the root, splitting the remaining array into a left subtree and a right subtree built the same way.](../images/cf-1490d-permutation-transformation/1786271389944-756990976.png)

*The maximum element always becomes the root, splitting the remaining array into a left subtree and a right subtree built the same way.*

| Field | Detail |
|---|---|
| Problem Summary | Compute the depth of every element in the tree built by recursively rooting each subarray at its maximum value. |
| Input | Multiple test cases, each giving n and a permutation of length n. |
| Output | For each test case, the depth of every element in the original array order. |
| Constraints | n is up to 100 per test case, with at most 100 test cases. |
| Requirements | The root of any subarray is always its maximum element, with everything to its left forming the left subtree and everything to its right forming the right subtree. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Divide and conquer recursion that repeatedly finds the maximum of the current range and recurses on both sides with an incremented depth. |
| Difficulty | Beginner |
| Tags | Divide and Conquer, Recursion |
| Interview Focus | Recognizing that this construction directly mirrors building a Cartesian tree, where finding the maximum and recursing on the two resulting halves at one deeper level naturally computes every element's depth. |

---

## Understand the Problem

Every subarray, no matter how small, has a single maximum element that becomes its local root, splitting the subarray into a left and a right portion that are each recursively processed as their own smaller subtrees. Since the depth of every element is exactly one more than the depth of the subarray root that immediately contains it, tracking depth as a parameter that increases by one on every recursive call directly assigns the correct depth to each element as its subarray shrinks down to that single element.

> **A Simple Way to Picture This**
> 
> Picture repeatedly picking out the tallest person in a lineup and having them stand at the front as the current level's representative, then splitting whoever remains into those who stood to their left and those to their right, and repeating this process separately for each side one step further back.

---

## Understand with Examples

### Example: a = [3, 5, 2, 1, 4]

The maximum of the whole array is 5, at position 2 in 1 indexed terms, so it becomes the root at depth 0. The left portion is just [3], giving it depth 1. The right portion is [2, 1, 4], whose maximum is 4, giving it depth 1 as well. Within [2, 1, 4], the left portion of 4 is [2, 1], whose maximum is 2, at depth 2, and the right portion of 2 is [1], at depth 3. This produces final depths of 1, 0, 2, 3, 1 for the array in its original order, matching the expected output.

![Recursively finding the maximum and splitting into left and right portions, one depth level deeper each time, assigns every element its correct depth.](../images/cf-1490d-permutation-transformation/1786271392274-801883735.png)

*Recursively finding the maximum and splitting into left and right portions, one depth level deeper each time, assigns every element its correct depth.*

### Example: a = [4, 3, 1, 2]

The maximum is 4, at the very first position, so it becomes the root at depth 0 with no left portion at all. The entire right portion [3, 1, 2] has depth 1, with maximum 3. Within [3, 1, 2], the left portion of 3 is empty, and the right portion is [1, 2], with maximum 2 at depth 2. Within [1, 2], the left portion of 2 is [1], at depth 3. This produces final depths of 0, 1, 3, 2 for the array in its original order, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every subarray's root is always its own maximum element, uniquely determined and easy to locate with a direct linear scan.  
>   
> Observation 2: once the root of the current subarray is located, everything strictly before it forms the left subtree and everything strictly after it forms the right subtree, both processed independently.  
>   
> Observation 3: passing the current depth as a parameter, starting at 0 for the whole array and incrementing by 1 on every recursive call into either the left or right portion, directly assigns the correct depth to each subarray's root the moment it is identified.  
>   
> Observation 4: the recursion naturally terminates once a subarray becomes empty, requiring no further processing, or shrinks to a single element, which is trivially its own root at whatever depth was passed in.

![Passing the current depth downward through each recursive call and incrementing it by one at every split directly computes every element's final depth.](../images/cf-1490d-permutation-transformation/1786271393934-243357109.png)

*Passing the current depth downward through each recursive call and incrementing it by one at every split directly computes every element's final depth.*

This turns the whole problem into a direct recursive procedure, locating the maximum of the current range, recording its depth, and recursing into the left and right portions with the depth increased by one, until every element has been assigned its depth.

---

## Brute Force Solution

Since this problem is inherently defined by exactly this recursive construction, there isn't a fundamentally different brute force approach, but a less careful version might rebuild new array slices at every recursive call instead of working with index ranges directly, adding unnecessary overhead.

### Step by step algorithm

- For the current subarray, represented as a newly copied list of values, find its maximum value and its position.
- Record the depth of this maximum at its original position.
- Create a new list slice for everything before this maximum and recurse into it with depth increased by one.
- Create a new list slice for everything after this maximum and recurse into it with depth increased by one.

![Copying new array slices at every recursive call works correctly, but repeatedly allocates memory that a direct index range approach avoids entirely.](../images/cf-1490d-permutation-transformation/1786271395564-384567956.png)

*Copying new array slices at every recursive call works correctly, but repeatedly allocates memory that a direct index range approach avoids entirely.*

**python**

```python
def brute_force(a):
    n = len(a)
    depth = [0] * n

    def rec(sub, offset, d):
        if not sub:
            return
        mx = max(sub)
        mx_pos = sub.index(mx)
        depth[offset + mx_pos] = d
        rec(sub[:mx_pos], offset, d + 1)
        rec(sub[mx_pos + 1:], offset + mx_pos + 1, d + 1)

    rec(a, 0, 0)
    return depth
```

**java**

```java
static int[] bruteForce(int[] a) {
    // Copy new array slices at every recursive call instead of using index ranges.
    // Omitted here for brevity, mirrors the slicing approach described above.
    return null;
}
```

**cpp**

```cpp
vector<int> bruteForce(vector<int>& a) {
    // Copy new array slices at every recursive call instead of using index ranges.
    // Omitted here for brevity, mirrors the slicing approach described above.
    return {};
}
```

### Why the code is written this way

- Each recursive call receives its own freshly copied slice of the array, representing the current subarray being processed.
- The maximum of the current slice is located directly, and its depth is recorded at its correct position using a tracked offset.
- Two further recursive calls handle the portions strictly before and strictly after this maximum, each with a freshly copied slice.

---

## Analyze the Brute Force

This method is correct, since it faithfully implements the recursive definition, but repeatedly copying array slices at every recursive call adds unnecessary overhead, since each copy takes time proportional to its own length, and across the whole recursion this can add up to more work than strictly necessary.

> **Time and Space Complexity**
> 
> Time: O(n squared) in the worst case, due to repeated slicing and searching for the maximum.  
> Space: O(n) extra for the copied slices at each level of recursion.

Working directly with index ranges into the original array, rather than creating new copied slices, avoids this repeated copying overhead while still correctly implementing the exact same recursive structure.

---

## Optimize the Solution

Recurse directly over index ranges into the original array, avoiding any array copying, while tracking depth as a parameter passed through each call.

- Define a recursive function taking a left index, a right index, and the current depth.
- If the left index exceeds the right index, the range is empty, so return immediately.
- Scan the range to find the position of its maximum value, and record its depth.
- Recurse into the range strictly to the left of this maximum with depth increased by one.
- Recurse into the range strictly to the right of this maximum with depth increased by one.

---

## Optimized Solution

### Dry run for a = [4, 3, 1, 2]

Starting with the full range from index 0 to index 3 at depth 0, the maximum is 4 at index 0, recorded at depth 0. The left range is empty, so nothing happens there. The right range, indices 1 to 3, at depth 1, has maximum 3 at index 1, recorded at depth 1. Its left range is empty. Its right range, indices 2 to 3, at depth 2, has maximum 2 at index 3, recorded at depth 2. Its left range, just index 2, at depth 3, has maximum 1, recorded at depth 3. The final depths in original order are 0, 1, 3, 2, matching the expected output.

### Why This Works

Since every subarray's root is uniquely its own maximum, and the left and right portions relative to that maximum exactly match the problem's own recursive definition of how the tree is built, directly recursing over index ranges with an incrementing depth parameter computes precisely the depth the problem asks for. Avoiding array copies and instead working with index bounds keeps every recursive call cheap, since only the scan for the maximum within the current bounds takes real work.

![Recursing directly over index ranges, without copying any array slices, computes every element's depth efficiently.](../images/cf-1490d-permutation-transformation/1786271397273-145124039.png)

*Recursing directly over index ranges, without copying any array slices, computes every element's depth efficiently.*

### Code walkthrough

**python**

```python
def solve(a):
    n = len(a)
    depth = [0] * n

    def rec(l, r, d):
        if l > r:
            return
        mx_idx = l
        for i in range(l, r + 1):
            if a[i] > a[mx_idx]:
                mx_idx = i
        depth[mx_idx] = d
        rec(l, mx_idx - 1, d + 1)
        rec(mx_idx + 1, r, d + 1)

    rec(0, n - 1, 0)
    return depth
```

**java**

```java
static int[] solve(int[] a) {
    int n = a.length;
    int[] depth = new int[n];
    rec(a, 0, n - 1, 0, depth);
    return depth;
}

static void rec(int[] a, int l, int r, int d, int[] depth) {
    if (l > r) return;
    int mxIdx = l;
    for (int i = l; i <= r; i++) {
        if (a[i] > a[mxIdx]) mxIdx = i;
    }
    depth[mxIdx] = d;
    rec(a, l, mxIdx - 1, d + 1, depth);
    rec(a, mxIdx + 1, r, d + 1, depth);
}
```

**cpp**

```cpp
void rec(vector<int>& a, int l, int r, int d, vector<int>& depth) {
    if (l > r) return;
    int mxIdx = l;
    for (int i = l; i <= r; i++) {
        if (a[i] > a[mxIdx]) mxIdx = i;
    }
    depth[mxIdx] = d;
    rec(a, l, mxIdx - 1, d + 1, depth);
    rec(a, mxIdx + 1, r, d + 1, depth);
}

vector<int> solve(vector<int>& a) {
    int n = a.size();
    vector<int> depth(n);
    rec(a, 0, n - 1, 0, depth);
    return depth;
}
```

---

## Further Optimization (If Possible)

Since n is capped at just 100 per test case, and at most 100 test cases are given, even the straightforward maximum scan at every recursive call runs comfortably within the time limit. There is no meaningful further optimization to pursue given how small the constraints are.

> **Why There Is Only One Real Rule Here**
> 
> The recursive structure already exactly matches the problem's own definition of how the tree is built, leaving nothing further to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (copy array slices per call) | O(n squared) | O(n) extra per recursion level | Correct but adds unnecessary copying overhead. |
| Optimized (recurse over index ranges) | O(n squared) worst case, but avoids copying | O(n) for recursion depth | The expected answer, matching the problem's own recursive definition directly. |

---

## Key Takeaways

The core idea is that this problem is defined entirely by its own recursive construction, so directly implementing that recursion over index ranges, tracking depth as an incrementing parameter, computes the answer correctly and efficiently without needing any transformation of the problem.

### Common Mistakes

- Forgetting to handle the empty range base case, causing an infinite recursion or an out of bounds access.
- Copying array slices at every recursive call instead of working with index bounds, adding unnecessary overhead.
- Off by one errors when computing the left and right sub ranges relative to the found maximum's position.
- Forgetting to increment the depth parameter when recursing into either sub range.

### Edge Cases

| Case | Detail |
|---|---|
| n equals 1 | The single element is trivially the root, at depth 0. |
| The maximum is at the very first position | No left subtree exists, and only the right portion is recursed into. |
| The maximum is at the very last position | No right subtree exists, and only the left portion is recursed into. |
| The array is already sorted in increasing or decreasing order | The tree becomes a straight chain, with depths increasing by exactly 1 at each step. |

### Interview Tips

This problem rewards recognizing that the construction described is exactly a Cartesian tree built by maximum, and that directly translating the recursive definition into code, using index ranges rather than copied slices, is both the simplest and most efficient approach. Explaining this direct correspondence between the problem's definition and the recursive solution demonstrates clear understanding.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if n could be much larger, think about how repeatedly scanning for the maximum in each range could be replaced with a more efficient structure, such as a sparse table for range maximum queries, or building the tree using a monotonic stack in linear time.  
>   
> If they say can you also reconstruct the actual tree structure, not just depths, think about additionally tracking parent pointers or explicit left and right child references during the same recursion.  
>   
> If they say what if ties were possible instead of a strict permutation, think about how the choice of which equal maximum to root at could affect the resulting depths.

### Interview Follow up Questions

- How would you build this tree in linear time for much larger n, avoiding a quadratic worst case from repeated maximum scans?
- Can you construct the actual tree structure, with explicit parent and child pointers, rather than just computing depths?
- What is the maximum possible depth achievable for a given n, and which permutation achieves it?
- How would ties be handled if the array were not guaranteed to be a strict permutation?

### Pattern Connections

- Cartesian tree construction problems, a classic divide and conquer structure built by repeatedly rooting at the maximum or minimum of a range.
- Depth or level tracking recursion problems, where a parameter incremented at each recursive call directly computes a per element property.
- Direct recursive definition problems generally, where the most natural solution is simply implementing the problem's own stated construction faithfully.

> **Complexity Summary**
> 
> The optimized method runs in O(n squared) time in the worst case and O(n) space for the recursion, comfortably fast given the small constraints.

---

## Final Summary

- Pattern: divide and conquer recursion that repeatedly finds the maximum of the current range and recurses on both sides with an incremented depth.
- Core Idea: directly implement the problem's own recursive definition, using index ranges rather than copied slices, tracking depth as a parameter incremented at every recursive call.
- Time: O(n squared) worst case for the optimized method, similar for the brute force but with added copying overhead.
- Space: O(n) for recursion depth in the optimized method.
- Most Important Observation: this problem is exactly a Cartesian tree built by maximum, so implementing the stated recursive rule directly is both correct and natural.
- Interview Difficulty: easy, a clean introduction to divide and conquer recursion with a directly stated recursive definition.
- One line memory trick: find the max, record its depth, recurse left and right with depth plus one.

---

# Practice in the code editor

## Problem

A permutation is a sequence of n integers from 1 to n in which every number occurs exactly once. For example, [1], [3, 5, 2, 1, 4] and [1, 3, 2] are permutations, while [2, 3, 2], [4, 3, 1] and [0] are not.

Polycarp was gifted a permutation a[1 ... n] of length n. He likes trees more than permutations, so he transforms the permutation into a rooted binary tree as follows:
- the maximum element of the array becomes the root of the tree;
- all elements to the left of the maximum form the left subtree, built by the same rules applied to the left part of the array; if there are no elements to the left of the maximum, the root has no left child;
- all elements to the right of the maximum form the right subtree, built by the same rules applied to the right part of the array; if there are no elements to the right of the maximum, the root has no right child.

For example, for a = [3, 5, 2, 1, 4] the root is a_2 = 5, the left subtree is built from [3] and the right subtree from [2, 1, 4]. So 5 is the root, 3 is its left child, 4 is its right child, 2 is the left child of 4, and 1 is the right child of 2.

Let d_v be the depth of the vertex a_v, that is, the number of edges on the path from the root to a_v. The root has depth 0. For every position v, find d_v.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines: the first contains n, and the second contains the permutation a_1, a_2, ..., a_n.

Output format: For each test case print one line with n integers d_1, d_2, ..., d_n separated by spaces.

## Examples

**Example 1**

```
Input:  t = 1, a = [3,5,2,1,4]
Output: 1 0 2 3 1
```

5 is the root (depth 0). 3 and 4 are its children (depth 1). 2 is the left child of 4 (depth 2), and 1 is the right child of 2 (depth 3). Listed by position: 1 0 2 3 1.
**Example 2**

```
Input:  t = 1, a = [4,3,1,2]
Output: 0 1 3 2
```

4 is the root (depth 0) with no left part. The right part [3,1,2] has root 3 (depth 1), its right part [1,2] has root 2 (depth 2), and 1 is the left child of 2 (depth 3). By position: 0 1 3 2.
**Example 3**

```
Input:  t = 1, a = [1]
Output: 0
```

The only element is the root, so its depth is 0.

## Constraints

- `1 <= t <= 100`
- `1 <= n <= 100`
- `a is a permutation of 1 to n`

## Hints

<details><summary>Hint 1</summary>

The root of any range is always its maximum element.

</details>

<details><summary>Hint 2</summary>

Recurse into the strictly left and strictly right portions with depth increased by 1.

</details>

<details><summary>Hint 3</summary>

Use index ranges rather than copying array slices for efficiency.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        vector<int> a(n);
        for (auto &x : a) cin >> x;

        // Write your solution here.

    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        while (t-- > 0) {
            int n = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        a = list(map(int, input().split()))

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
5
3 5 2 1 4
```

Expected output:

```
1 0 2 3 1
```
**Test 2**

Input:

```
1
1
1
```

Expected output:

```
0
```
**Test 3**

Input:

```
1
4
4 3 1 2
```

Expected output:

```
0 1 3 2
```

