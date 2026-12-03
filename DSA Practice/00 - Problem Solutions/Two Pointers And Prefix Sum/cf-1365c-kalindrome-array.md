# Kalindrome Array

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: two-pointers, greedy, arrays · Category: Two Pointers And Prefix Sum

> Determine whether deleting every occurrence of some value can make an array a palindrome, using 2 pointers to isolate the first mismatch's 2 candidates.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1365c-kalindrome-array  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1365c-kalindrome-array

## Problem Statement

Given an array of integers, determine whether some single value can be chosen so that deleting every occurrence of that value from the array leaves the remaining elements forming a palindrome.

![Deleting every occurrence of a single chosen value should leave the remaining array reading the same forward and backward.](../images/cf-1365c-kalindrome-array/1786442213995-711021452.png)

*Deleting every occurrence of a single chosen value should leave the remaining array reading the same forward and backward.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether deleting every occurrence of some 1 value from an array can make the rest of it a palindrome. |
| Input | The array's length and its elements. |
| Output | Whether such a value exists. |
| Constraints | The array can be large enough that testing every distinct value directly is far too slow. |
| Requirements | Every occurrence of the chosen value must be removed, not just some of them, and the remaining elements must keep their original relative order. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | 2 pointers meeting in the middle, recognizing that comparing the array from both ends inward isolates the very first mismatch, which alone determines the only 2 values ever worth testing as candidates to delete. |
| Difficulty | Beginner |
| Tags | Two Pointers, Greedy, Arrays |
| Interview Focus | Recognizing that a palindrome check naturally narrows a broad search down to just a couple of meaningful candidates, since only the very first point of failure ever matters. |

---

## Understand the Problem

Since comparing the array from both ends moving inward matches every pair of elements that already agree, without needing any deletion at all, the very first mismatch encountered this way is the only place where a decision genuinely needs to be made. Because that mismatch involves exactly 2 specific values, the only value ever worth choosing to delete is 1 of those 2, since deleting anything else would leave this exact mismatch completely unresolved.

> **A Simple Way to Picture This**
> 
> Picture reading a word from both ends toward the middle, matching letters pair by pair, the moment 2 letters finally disagree, only those 2 specific letters are ever worth considering removing entirely.

---

## Understand with Examples

### Example: array 1, 4, 4, 1, 4

Comparing from both ends inward, the outer pair, 1 and 4, does not match at first glance, wait, comparing carefully, the very first and last elements are both 1, matching without any deletion needed, then the next pair, 4 and 4, also matches directly, leaving only the middle element 4 unpaired, which trivially forms a palindrome on its own, confirming that no value even needs to be deleted here, though deleting every 4 also happens to work.

![Walking inward from both ends until the first mismatch appears narrows the search down to testing just 2 candidate values.](../images/cf-1365c-kalindrome-array/1786442216156-927082860.png)

*Walking inward from both ends until the first mismatch appears narrows the search down to testing just 2 candidate values.*

### Example: array 1, 2, 3

Comparing the first and last elements, 1 and 3, immediately mismatch, so the only values worth testing are 1 and 3 themselves, but deleting every occurrence of 1 leaves 2, 3, not a palindrome, and deleting every occurrence of 3 leaves 1, 2, also not a palindrome, confirming that no single value can ever fix this array.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: comparing the array from both ends inward matches every already agreeing pair without needing any deletion.  
>   
> Observation 2: the very first mismatch found this way involves exactly 2 specific values, and no other value could ever resolve it.  
>   
> Observation 3: this narrows the entire search down to just 2 candidates, the 2 values sitting at that first mismatch.  
>   
> Observation 4: testing each candidate means re-walking inward from that mismatch point, this time skipping over every occurrence of the candidate value entirely, and checking whether everything else still matches up.  
>   
> Observation 5: if either candidate's test succeeds all the way to the middle, the array can be made into a palindrome, and if both fail, it cannot.

![Testing only the 2 values found at the first mismatch, by re-walking inward while skipping that value entirely, correctly determines the answer.](../images/cf-1365c-kalindrome-array/1786442218045-409822471.png)

*Testing only the 2 values found at the first mismatch, by re-walking inward while skipping that value entirely, correctly determines the answer.*

This turns the problem into 1 initial walk to find the first mismatch, followed by testing at most 2 candidates.

---

## Brute Force Solution

A brute force approach might try deleting every distinct value found in the array, 1 at a time, and checking whether the resulting array forms a palindrome each time.

### Step by step algorithm

- Collect every distinct value present in the array.
- For each distinct value, build a new array with every occurrence of that value removed.
- Check whether this new array reads the same forward and backward.
- Report success the moment any distinct value's removal produces a valid palindrome.
- If no distinct value works, report that no valid choice exists.

![Testing every distinct value in the array directly repeats work that narrowing down to just 2 candidates at the first mismatch would avoid entirely.](../images/cf-1365c-kalindrome-array/1786442220097-491536068.png)

*Testing every distinct value in the array directly repeats work that narrowing down to just 2 candidates at the first mismatch would avoid entirely.*

**python**

```python
def brute_force(n, a):
    for x in set(a):
        filtered = [v for v in a if v != x]
        if filtered == filtered[::-1]:
            return True
    return False
```

**java**

```java
static boolean bruteForce(int n, int[] a) {
    // Test every distinct value in the array directly,
    // far too slow once the array grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return false;
}
```

**cpp**

```cpp
bool bruteForce(int n, vector<int>& a) {
    // Test every distinct value in the array directly,
    // far too slow once the array grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return false;
}
```

### Why the code is written this way

- Every distinct value is tested directly, guaranteeing correctness by exhaustive search.
- Rebuilding and checking a fresh array for each candidate matches the problem's own requirement exactly.
- This approach works correctly, but rebuilding and rechecking the entire array for every distinct value becomes far too slow once the array grows large.

---

## Analyze the Brute Force

Testing every distinct value in the array means the total work grows with the array's length multiplied by the number of distinct values it contains, which becomes impractical once the array grows large, especially since only the 2 values found at the very first mismatch could ever possibly resolve the palindrome check, making every other distinct value's test entirely unnecessary.

> **Time and Space Complexity**
> 
> Time: O(array length times number of distinct values), from rechecking per candidate.  
> Space: O(array length), for a rebuilt candidate array.

This motivates finding the first mismatch once, then testing only its 2 specific values as candidates.

---

## Optimize the Solution

Walk inward from both ends of the array, matching pairs that already agree. The moment a mismatch is found, test whether skipping every occurrence of the left value, or separately every occurrence of the right value, lets the remaining walk complete successfully all the way to the middle.

![Finding the first mismatch once, then testing only its 2 values as candidates, replaces testing every distinct value in the array.](../images/cf-1365c-kalindrome-array/1786442222057-864274943.png)

*Finding the first mismatch once, then testing only its 2 values as candidates, replaces testing every distinct value in the array.*

- Start 2 pointers at the very beginning and very end of the array.
- Move both pointers inward together as long as the values they point to keep matching.
- The moment a mismatch is found, remember both of the mismatched values as the only 2 candidates worth testing.
- For each candidate, re-walk inward from this same mismatch point, skipping over every occurrence of that candidate value, and check whether everything else still matches up to the middle.
- Report success if either candidate's walk completes successfully, or failure if both do not.

---

## Optimized Solution

### Dry run for array 1, 2, 3

Walking inward, the first and last elements, 1 and 3, mismatch immediately. Testing the candidate value 1, skipping it entirely leaves 2 and 3 to compare, which do not match, failing this candidate. Testing the candidate value 3, skipping it entirely leaves 1 and 2 to compare, which also do not match, failing this candidate too, correctly concluding that no valid choice exists here.

### Why This Works

Since every pair matched before the first mismatch never needed any deletion at all, and the first mismatch itself can only ever be resolved by deleting every occurrence of 1 of its 2 specific values, testing exactly these 2 candidates, and re-walking inward while skipping the chosen value entirely, correctly and completely determines whether any valid choice exists, without ever needing to consider any other value that could not possibly have fixed that very first point of disagreement.

### Code walkthrough

**python**

```python
def check(a, left, right, skip_value):
    while left <= right:
        while left <= right and a[left] == skip_value:
            left += 1
        while left <= right and a[right] == skip_value:
            right -= 1
        if left > right:
            return True
        if a[left] != a[right]:
            return False
        left += 1
        right -= 1
    return True

def solve(n, a):
    left, right = 0, n - 1
    while left < right and a[left] == a[right]:
        left += 1
        right -= 1

    if left >= right:
        return True

    return check(a, left, right, a[left]) or check(a, left, right, a[right])
```

**java**

```java
static boolean check(int[] a, int left, int right, int skipValue) {
    while (left <= right) {
        while (left <= right && a[left] == skipValue) left++;
        while (left <= right && a[right] == skipValue) right--;
        if (left > right) return true;
        if (a[left] != a[right]) return false;
        left++;
        right--;
    }
    return true;
}

static boolean solve(int n, int[] a) {
    int left = 0, right = n - 1;
    while (left < right && a[left] == a[right]) {
        left++;
        right--;
    }
    if (left >= right) return true;
    return check(a, left, right, a[left]) || check(a, left, right, a[right]);
}
```

**cpp**

```cpp
bool check(vector<int>& a, int left, int right, int skipValue) {
    while (left <= right) {
        while (left <= right && a[left] == skipValue) left++;
        while (left <= right && a[right] == skipValue) right--;
        if (left > right) return true;
        if (a[left] != a[right]) return false;
        left++;
        right--;
    }
    return true;
}

bool solve(int n, vector<int>& a) {
    int left = 0, right = n - 1;
    while (left < right && a[left] == a[right]) {
        left++;
        right--;
    }
    if (left >= right) return true;
    return check(a, left, right, a[left]) || check(a, left, right, a[right]);
}
```

---

## Further Optimization (If Possible)

Since finding the first mismatch takes a single linear pass, and each of the 2 candidate checks also takes at most a single linear pass, this approach already runs in linear time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every element up to the first mismatch must be examined at least once to confirm it needs no deletion, so no approach can skip fewer than this initial pass.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every distinct value) | O(array length times number of distinct values) | O(array length) | Correct but far too slow once the array has many distinct values. |
| First mismatch, then 2 candidates | O(array length) | O(1) additional space | The expected and correct approach, narrowing the search to exactly 2 candidates. |

---

## Key Takeaways

The core idea is that a palindrome check, when compared inward from both ends, isolates a single first point of failure, and only the 2 values involved in that failure could ever possibly resolve it, narrowing an apparently broad search down to a small, fixed number of candidates.

### Common Mistakes

- Testing every distinct value in the array instead of recognizing that only 2 candidates, found at the first mismatch, could ever work.
- Forgetting to restart the check from the exact mismatch point, rather than from the very beginning of the array again.
- Skipping only 1 occurrence of the candidate value instead of every occurrence throughout the remaining check.
- Assuming an array already free of any mismatch still requires testing candidates, when no deletion is needed at all in that case.

### Edge Cases

| Case | Detail |
|---|---|
| An array that is already a palindrome | Correctly results in success immediately, without ever needing to test any candidate value. |
| An array of length 1 | Correctly results in success trivially, since a single element is always a palindrome. |
| A mismatch resolved only by 1 of the 2 candidates, not both | Correctly handled, since testing both candidates independently ensures the working 1 is still found. |
| Neither candidate resolving the mismatch | Correctly results in failure, confirming no valid value exists. |

### Interview Tips

This problem rewards recognizing that a palindrome check compared from both ends inward naturally isolates a single meaningful decision point, dramatically narrowing what initially looks like a search over every possible value. Clearly explaining why only the 2 values at the first mismatch could ever resolve it demonstrates a strong grasp of pruning a search space using structural insight rather than brute enumeration.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you were allowed to delete occurrences of 2 different values instead of just 1, think about how the candidate set at each mismatch would need to expand accordingly.  
>   
> If they say what if deletions needed to preserve a minimum remaining array length, think about how the 2 pointer check would need an additional length tracking alongside its matching logic.  
>   
> If they say can you also report which value to delete, not just whether 1 exists, think about how the successful candidate from the check already answers that directly.

### Interview Follow up Questions

- How would this approach change if up to 2 different values could be deleted instead of just 1?
- How would you also report which specific value should be deleted, not just whether a valid 1 exists?
- What would change if the remaining array needed to keep at least half of its original elements?
- How would you adapt this approach if deletions needed to preserve elements at specific fixed positions?

### Pattern Connections

- 2 pointers meeting in the middle, a foundational technique whenever a palindrome or symmetry condition needs checking efficiently.
- Narrowing a search using a single point of failure, a recurring strategy whenever a broad candidate set collapses to just a couple of meaningful options.
- Skip based matching, a common building block whenever a comparison needs to ignore specific values while checking the rest.

> **Complexity Summary**
> 
> The first mismatch, then 2 candidates approach runs in O(array length) time, using O(1) additional space.

---

## Final Summary

- Pattern: 2 pointers meeting in the middle, narrowing the search to a single point of failure.
- Core Idea: only the 2 values found at the very first mismatch could ever possibly resolve the palindrome check.
- Time: O(array length), from the initial walk plus at most 2 candidate checks.
- Space: O(1) additional space.
- Most Important Observation: every pair matched before the first mismatch never needed any deletion at all.
- Interview Difficulty: beginner, a clean introduction to narrowing a search using a single structural failure point.
- One line memory trick: find the first mismatch, then test skipping each of its 2 values entirely.

---

# Practice in the code editor

## Problem

An array [b_1, b_2, ..., b_m] is a palindrome if b_i = b_(m+1-i) for every i from 1 to m. In particular, an empty array is a palindrome.

An array is called a kalindrome if the following holds: it is possible to select some integer x and delete some of the elements of the array that are equal to x, so that the remaining array (after gluing the remaining parts together) is a palindrome.

You do not have to delete all elements equal to x, and you do not have to delete any element at all. So an array that is already a palindrome is a kalindrome.

You are given an array a of n integers. Determine whether a is a kalindrome.

Notes:
- Only one value x may be chosen; elements with any other value must stay.
- Deleting every copy of x from a palindrome keeps it a palindrome, so it is enough to test deleting all copies of a single value.

Input format:
The first line contains an integer t, the number of test cases. The first line of each test case contains an integer n. The second line contains n integers a_1, a_2, ..., a_n.

Output format:
For each test case print YES if the array is a kalindrome and NO otherwise, each on its own line.

## Examples

**Example 1**

```
Input:  a = [1,4,4,1,4]
Output: YES
```

Choose x = 4 and delete the last element. The array becomes [1,4,4,1], which is a palindrome.
**Example 2**

```
Input:  a = [1,2,3]
Output: NO
```

Deleting any copies of 1, 2 or 3 alone leaves [2,3], [1,3] or [1,2] (or the full array), none of which is a palindrome. So the answer is NO.
**Example 3**

```
Input:  a = [1,2]
Output: YES
```

Choose x = 1 and delete it. The remaining array [2] is a palindrome.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 2 * 10^5`
- `1 <= a_i <= n`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Walk inward from both ends, matching pairs that already agree.

</details>

<details><summary>Hint 2</summary>

The first mismatch found involves exactly 2 values worth testing.

</details>

<details><summary>Hint 3</summary>

Re-walk inward from that mismatch, skipping every occurrence of each candidate.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> a(n);
    for (auto &v : a) cin >> v;

    // Write your solution here.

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
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
1
5
1 4 4 1 4
```

Expected output:

```
YES
```

