# Maximum Subarray Sum with One Deletion

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: arrays, dynamic-programming, kadane · Category: Kadane S Algorithm

> Trying every single deletion separately versus tracking two Kadane's style running states together.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-subarray-sum-with-one-deletion  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-subarray-sum-with-one-deletion

## 1. Problem Statement

**Problem Summary:** Given an array of integers, return the maximum sum of a non empty subarray, where at most one element from that subarray may be deleted.

![](../images/maximum-subarray-sum-with-one-deletion/1786174060337-583519906.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | An array of integers, which may include negative numbers. |
| Output | An integer, the largest achievable subarray sum after optionally deleting one element from it. |
| Constraint | The resulting subarray, after the optional deletion, must still be non empty. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Kadane's algorithm extended with an extra state, tracking two running best sums together, one that has not used its deletion yet and one that has. |
| Difficulty | Intermediate |
| Tags | Arrays, Dynamic Programming, Kadane's Algorithm |
| Interview Focus | Recognising this as ordinary Kadane's algorithm with one additional dimension of state, rather than a completely new technique. |

---

## 3. Understand the Problem

Normally the best subarray sum is found using Kadane's algorithm, which tracks the best sum ending at each position. Here, an extra option is allowed, skipping over exactly one bad value to connect two otherwise separated good stretches.

> **Imagine driving along a road collecting coins at every marker, where some markers actually cost money instead of giving coins. Being allowed to skip exactly one marker, as if it were never there, can sometimes connect two profitable stretches of road that a single bad marker was keeping apart.**
> 
> Analogy: One Free Pothole Skip On A Road Trip

![](../images/maximum-subarray-sum-with-one-deletion/1786174061319-600648758.png)

*Deleting one bad value can join two good stretches into a bigger sum*

---

## 4. Understand with Examples

### Example: array equal to 1, minus 2, 0, 3

| Step | Result |
|---|---|
| Without any deletion, best subarray is just 3 | sum is 3 |
| Deleting the minus 2 connects 1, 0, 3 | sum is 4 |
| Answer | 4 |

### Example: array equal to minus 1, minus 1, minus 1

| Step | Result |
|---|---|
| Every value is negative, deleting the smallest one still leaves negative values | best is to take a single value |
| Answer | -1 |

### Edge case: a single element array

With only one value in the array, deleting it would leave nothing, which is not allowed, so the answer is simply that one value itself, whether it is positive or negative.

---

## 5. How Should We Think?

The core of this problem is still Kadane's algorithm, extended to remember whether the one allowed deletion has already been used.

> 💡 **How Should We Think?**
> 
> Observation 1: Without any deletion allowed, Kadane's algorithm already tracks the best subarray sum ending at each position, by choosing to either extend the previous best sum or restart from the current value.  
>   
> Observation 2: With one deletion allowed, a second running value is needed, tracking the best sum ending here that has already used its one deletion.  
>   
> Observation 3: This second value can come from two places, either the previous no deletion value with the current element deleted, meaning it is simply skipped, or the previous one deletion value extended normally by adding the current element.  
>   
> Observation 4: At every position, both the no deletion value and the one deletion value are updated together in a single pass, and the overall answer is the best value seen across both of them at any position.

![](../images/maximum-subarray-sum-with-one-deletion/1786174062578-123488197.png)

*Two running best values are tracked together, one with no deletion used yet, one with exactly one used*

Seeing the deletion as simply an extra dimension of state on top of ordinary Kadane's algorithm is what makes the optimized solution feel like a natural extension rather than a brand new idea.

---

## 6. Brute Force Solution

Try deleting each index one at a time, including the option of deleting nothing at all, and for each choice run ordinary Kadane's algorithm on what remains.

### Step by step algorithm

- First, run ordinary Kadane's algorithm on the whole array with no deletion, and remember that result.
- For every index, build a version of the array with that single index removed, and run Kadane's algorithm on it.
- Keep the best result found across the original array and every single deletion tried.

![](../images/maximum-subarray-sum-with-one-deletion/1786174063856-11328997.png)

*Brute force, try every possible single deletion separately*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int kadane(vector<int>& arr) {
    if (arr.empty()) return INT_MIN;
    int best = arr[0], current = arr[0];
    for (int i = 1; i < (int)arr.size(); i++) {
        current = max(arr[i], current + arr[i]);
        best = max(best, current);
    }
    return best;
}

int maximumSum(vector<int>& arr) {
    int best = kadane(arr);                          // no deletion at all
    for (int skip = 0; skip < (int)arr.size(); skip++) {
        vector<int> withoutOne;
        for (int i = 0; i < (int)arr.size(); i++) {
            if (i != skip) withoutOne.push_back(arr[i]);
        }
        if (!withoutOne.empty()) {
            best = max(best, kadane(withoutOne));
        }
    }
    return best;
}

int main() {
    vector<int> arr = {1, -2, 0, 3};
    cout << maximumSum(arr) << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    int kadane(List<Integer> arr) {
        if (arr.isEmpty()) return Integer.MIN_VALUE;
        int best = arr.get(0), current = arr.get(0);
        for (int i = 1; i < arr.size(); i++) {
            current = Math.max(arr.get(i), current + arr.get(i));
            best = Math.max(best, current);
        }
        return best;
    }

    int maximumSum(int[] arr) {
        List<Integer> full = new ArrayList<>();
        for (int v : arr) full.add(v);
        int best = kadane(full);                          // no deletion at all
        for (int skip = 0; skip < arr.length; skip++) {
            List<Integer> withoutOne = new ArrayList<>();
            for (int i = 0; i < arr.length; i++) {
                if (i != skip) withoutOne.add(arr[i]);
            }
            if (!withoutOne.isEmpty()) {
                best = Math.max(best, kadane(withoutOne));
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maximumSum(new int[]{1, -2, 0, 3}));
    }
}
```

**python**

```python
def kadane(arr):
    best = arr[0]
    current = arr[0]
    for i in range(1, len(arr)):
        current = max(arr[i], current + arr[i])
        best = max(best, current)
    return best


def maximum_sum(arr):
    best = kadane(arr)                                # no deletion at all
    for skip in range(len(arr)):
        without_one = arr[:skip] + arr[skip + 1:]
        if without_one:
            best = max(best, kadane(without_one))
    return best


if __name__ == "__main__":
    print(maximum_sum([1, -2, 0, 3]))
```

### Why the code is written this way

- Kadane's algorithm is reused as a helper, since it already solves the no deletion version of this problem correctly.
- Every possible single deletion is tried explicitly, guaranteeing that the true best answer with one deletion allowed is found.

---

## 7. Analyze the Brute Force

This tries every possible single deletion, including no deletion at all, so the best value found is always correct.

> **Note**
> 
> **Time:** O(n squared), since building a new array and running Kadane's algorithm for every possible deleted index costs O(n) work, repeated n times.  
> **Space:** O(n), for the temporary array built for each deletion attempt.

**Limitation:** almost all of the work done for one deletion attempt is repeated again for the next, since the arrays being scanned only differ by a single missing value.

---

## 8. Optimize the Solution

> 💡 **Why Two Running States Replace Many Full Scans**
> 
> Why trying every deletion separately is wasteful: each attempt reruns Kadane's algorithm on an array that is almost identical to the previous attempt, missing only one different value.  
>   
> What changes: track two running values together in a single pass, one representing the best sum ending here with no deletion used, and one representing the best sum ending here with exactly one deletion already used.

Start both running values at the first element. At each following position, update the no deletion value the usual Kadane's way, either extend or restart. Update the one deletion value by taking the better of either the previous no deletion value, which effectively deletes the current element, or the previous one deletion value extended by adding the current element normally. Track the best value seen across both running values at every position.

---

## 9. Optimized Solution

Both running values are updated together at each step, letting a single pass cover every possible deletion choice at once.

### Dry run for array equal to 1, minus 2, 0, 3

| Value | No Deletion State | One Deletion State | Best So Far |
|---|---|---|---|
| 1 | 1 | negative infinity | 1 |
| -2 | -2 | 1 | 1 |
| 0 | 0 | 1 | 1 |
| 3 | 3 | 4 | 4 |

![](../images/maximum-subarray-sum-with-one-deletion/1786174065466-312328496.png)

*Dry run, tracking both states together in a single pass*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maximumSum(vector<int>& arr) {
    int n = (int)arr.size();
    long long noDeleteEndingHere = arr[0];
    long long oneDeleteEndingHere = LLONG_MIN;
    long long best = arr[0];
    for (int i = 1; i < n; i++) {
        oneDeleteEndingHere = max(noDeleteEndingHere, oneDeleteEndingHere + arr[i]);   // delete arr[i], or already used the deletion earlier
        noDeleteEndingHere = max((long long)arr[i], noDeleteEndingHere + arr[i]);       // ordinary Kadane's step
        best = max({best, noDeleteEndingHere, oneDeleteEndingHere});
    }
    return (int)best;
}

int main() {
    vector<int> arr = {1, -2, 0, 3};
    cout << maximumSum(arr) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    int maximumSum(int[] arr) {
        int n = arr.length;
        long noDeleteEndingHere = arr[0];
        long oneDeleteEndingHere = Long.MIN_VALUE;
        long best = arr[0];
        for (int i = 1; i < n; i++) {
            oneDeleteEndingHere = Math.max(noDeleteEndingHere, oneDeleteEndingHere + arr[i]);   // delete arr[i], or already used the deletion earlier
            noDeleteEndingHere = Math.max((long) arr[i], noDeleteEndingHere + arr[i]);          // ordinary Kadane's step
            best = Math.max(best, Math.max(noDeleteEndingHere, oneDeleteEndingHere));
        }
        return (int) best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maximumSum(new int[]{1, -2, 0, 3}));
    }
}
```

**python**

```python
def maximum_sum(arr):
    no_delete_ending_here = arr[0]
    one_delete_ending_here = float("-inf")
    best = arr[0]
    for i in range(1, len(arr)):
        one_delete_ending_here = max(no_delete_ending_here, one_delete_ending_here + arr[i])   # delete arr[i], or already used the deletion earlier
        no_delete_ending_here = max(arr[i], no_delete_ending_here + arr[i])                     # ordinary Kadane's step
        best = max(best, no_delete_ending_here, one_delete_ending_here)
    return best


if __name__ == "__main__":
    print(maximum_sum([1, -2, 0, 3]))
```

### Why This Works

The no deletion state always matches ordinary Kadane's algorithm, so it is correct by itself. The one deletion state has exactly two ways to be built at each position, either the current value is the one being deleted, in which case it inherits the previous no deletion value unchanged, or the deletion already happened earlier, in which case the current value simply extends the previous one deletion value. Taking the better of these two options at every step guarantees every possible single deletion is considered somewhere in the pass.

> **Note**
> 
> **Time:** O(n), a single pass updating both running values together.  
> **Space:** O(1), only a few running values are stored.

---

## 10. Complexity Comparison

![](../images/maximum-subarray-sum-with-one-deletion/1786174067227-269902591.png)

*One combined pass replaces many repeated full array scans*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every single deletion separately | O(n squared) | O(n) | Correct but slow for larger arrays. |
| Two running states in one pass | O(n) | O(1) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is an excellent example of extending a known technique, Kadane's algorithm, with one extra dimension of state rather than inventing something completely new.

### Common Mistakes

- Forgetting to initialise the one deletion state to a very small value, since no deletion has happened yet at the very start.
- Updating the no deletion state before using its old value to compute the new one deletion state, which would use the wrong previous value.
- Not considering the case of deleting the very first or very last element of the chosen subarray.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All values negative | The best answer is simply the largest single value, since deleting cannot create a positive sum from all negative numbers. |
| Single element array | No deletion is possible since the subarray must stay non empty, the answer is that element itself. |
| Array with exactly one negative value in the middle of positives | Deleting that one negative value usually gives the best answer. |

### Interview Tips

Explicitly connect this back to ordinary Kadane's algorithm early on, since interviewers want to see that the extra deletion state is understood as a natural extension, not a completely separate idea.

> **Note**
> 
> If the interviewer asks **"how would this change with at most two deletions allowed"**, think: add one more running state for two deletions used, following the exact same pattern of either deleting the current value or extending the previous state.

### Interview Follow-up Questions

- How would you extend this to allow at most two deletions instead of one?
- How would you also return which single element, if any, should be deleted?
- What changes if deletions had to be contiguous, deleting a whole subarray instead of just one element?

### Pattern Connections

- Maximum Subarray, the plain Kadane's algorithm problem that this one directly extends.
- House Robber and other dynamic programming problems that track more than one running state together at each position.

> **Note**
> 
> Brute force: O(n squared) time, O(n) space. Optimized: O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Kadane's algorithm extended with an extra state for whether the one allowed deletion has been used yet.
- **Core Idea:** track two running best sums together, one with no deletion used, one with exactly one deletion used, updating them from each other at every step.
- **Time:** O(n squared) for the brute force, O(n) for the optimized version.
- **Space:** O(n) for the brute force, O(1) for the optimized version.
- **Most Important Observation:** the one deletion state at each position comes from either deleting the current value or extending an earlier already used deletion.
- **Interview Difficulty:** medium, the extra state is simple once the connection to ordinary Kadane's algorithm is clear.
- **One line memory trick:** track two Kadane's runs together, one that has used its free deletion, one that has not.

---

# Practice in the code editor

## Problem

Given an array of integers arr, return the maximum sum for a non-empty subarray (contiguous elements) with at most one element deletion.

In other words, you want to choose a subarray and optionally delete one element from it so that there is still at least one element left and the sum of the remaining elements is maximum possible.

Note that the subarray needs to be non-empty after deleting one element. You may also choose not to delete anything at all.

Input format: the first line contains an integer n, the length of arr. The second line contains the n integers of arr separated by spaces.

Output format: print a single integer, the maximum possible sum.

## Examples

**Example 1**

```
Input:  arr = [1,-2,0,3]
Output: 4
```

Choose the whole array [1,-2,0,3] and delete -2. The remaining elements [1,0,3] sum to 4, which is the maximum.
**Example 2**

```
Input:  arr = [1,-2,-2,3]
Output: 3
```

Choose the subarray [3] and delete nothing. Any subarray that reaches the 1 on the left must keep at least one -2, so it cannot beat 3.
**Example 3**

```
Input:  arr = [-1,-1,-1,-1]
Output: -1
```

The final subarray must be non-empty. Choosing [-1,-1] and deleting one -1 leaves [-1], and choosing [-1] alone with no deletion also gives -1. You cannot delete the only element, so the best sum is -1.

## Constraints

- `1 <= arr.length <= 10^5`
- `-10^4 <= arr[i] <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Run Kadane's algorithm but keep two states per index.

</details>

<details><summary>Hint 2</summary>

keep = best sum ending here with no deletion; del = best sum ending here with one deletion.

</details>

<details><summary>Hint 3</summary>

del can come from deleting the current element (keep of the previous) or extending a previous del.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4
1 -2 0 3
```

Expected output:

```
4
```

