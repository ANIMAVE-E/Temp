# 3Sum With Multiplicity

Difficulty: **Advanced** · Level 3 · 13 min read · Tags: two-pointers, sorting, combinatorics · Category: Two Pointers

> Brute force to optimized: checking every index triple directly versus sorting, fixing the first index, and two-pointer sweeping the rest with combinatorial counting for duplicate values.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/3sum-with-multiplicity  
Code editor: https://algorithmxlr8.io/solve-dsa/3sum-with-multiplicity

## 1. Problem Statement

**Problem Summary:** Given an integer array arr and an integer target, count the number of index triples i, j, k with i less than j less than k such that arr[i] plus arr[j] plus arr[k] equals target. Return the count modulo 1,000,000,007.

![](../images/3sum-with-multiplicity/1785399649008-479245633.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | arr, target |
| Output | The number of index triples i < j < k summing to target, modulo 1,000,000,007 |
| Goal | Count efficiently, correctly handling repeated values, which can produce many valid triples from just a few distinct numbers |
| Constraints | 3 <= arr.length <= 3000; 0 <= arr[i] <= 100; 0 <= target <= 300 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| This is 3Sum, but counting every index triple instead of returning distinct value triples | Sort, fix the first element, then two pointers on the remainder, exactly like classic 3Sum |
| Heavy duplicate values can multiply the number of valid triples | Counting equal-value runs combinatorially instead of pointer-stepping through every duplicate one at a time |
| Index triples, not value triples, are being counted | Multiplicities must be counted explicitly, using how many indices share each qualifying value |

---

## 3. Understand the Problem

Given arr and target, count how many ways three DIFFERENT index positions i, j, k, in increasing order, can be chosen so their values sum to target. If the same value repeats at several indices, each distinct index combination counts separately.

> **Analogy: Counting Every Valid Team of Three From a Roster With Repeated Scores**
> 
> Picture a roster of player scores, some players sharing the exact same score, and needing to count every possible team of exactly three DISTINCT players whose scores add up to a target total, treating two players with the same score as still different people.

![](../images/3sum-with-multiplicity/1785399650782-62980388.png)

*Fix the first index, then two-pointer the remaining pair*

---

## 4. Understand with Examples

### Example: arr = [1, 1, 2, 2, 3, 3, 4, 4, 5, 5], target = 8

With values 1,1,2,2,3,3,4,4,5,5 and target 8: triples like (1,3,4), (1,2,5), (2,2,4), (2,3,3), and others, counted by distinct index combinations, total 20.

### Example: arr = [1, 1, 2, 2, 2, 2], target = 5

With values 1,1,2,2,2,2 and target 5: every triple uses one of the two 1s and two of the four 2s, giving 2 times (4 choose 2) = 12 index triples.

### Edge case: all three chosen values must be identical

When target is exactly 3 times a repeated value, every triple of distinct indices holding that value counts, computed directly as "count choose 3" rather than by any pointer movement.

---

## 5. How Should We Think?

Before trying to count triples directly, notice this is exactly the shape of 3Sum, fix the first element, then find pairs in the rest, except now every qualifying index combination must be counted, not just distinct value combinations.

> 💡 **Building the Intuition**
> 
> Observation 1: Sorting first and fixing the first index i turns the problem into "how many pairs j, k (both after i) sum to target minus arr[i]," the same reduction used in classic 3Sum.  
>   
> Observation 2: A two-pointer sweep, j from just after i and k from the end, finds qualifying pairs by moving inward based on whether the current pair sum is too small or too large.  
>   
> Observation 3: When arr[j] plus arr[k] matches exactly but the two values differ, every index holding arr[j]'s value can pair with every index holding arr[k]'s value, a multiplication of their counts, not a single match.  
>   
> Observation 4: When arr[j] equals arr[k] exactly (the whole remaining window is one repeated value), every pair of distinct indices within that run is valid, counted directly with "count choose 2" instead of stepping through each one.

This leads to: sort, fix the first index, then run a two-pointer sweep on the rest that, on a match, counts entire runs of equal values combinatorially instead of moving one index at a time.

---

## 6. Brute Force Solution

Directly check every index triple i less than j less than k, and count the ones whose values sum to target.

### Step by step algorithm

- Loop i from 0 to n minus 1.
- Loop j from i plus 1 to n minus 1.
- Loop k from j plus 1 to n minus 1.
- If arr[i] plus arr[j] plus arr[k] equals target, increment the count (modulo 1,000,000,007).

![](../images/3sum-with-multiplicity/1785399652196-240783136.png)

*Brute force flow: every index triple, checked directly*

**python**

```python
def three_sum_multi(arr, target):
    MOD = 1_000_000_007
    n = len(arr)
    count = 0
    for i in range(n):
        for j in range(i + 1, n):
            for k in range(j + 1, n):
                if arr[i] + arr[j] + arr[k] == target:
                    count = (count + 1) % MOD
    return count
```

**java**

```java
public class Main {
    static int threeSumMulti(int[] arr, int target) {
        int MOD = 1_000_000_007;
        int n = arr.length;
        long count = 0;
        for (int i = 0; i < n; i++)
            for (int j = i + 1; j < n; j++)
                for (int k = j + 1; k < n; k++)
                    if (arr[i] + arr[j] + arr[k] == target) count = (count + 1) % MOD;
        return (int) count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int threeSumMulti(vector<int>& arr, int target) {
    const long long MOD = 1000000007;
    int n = arr.size();
    long long count = 0;
    for (int i = 0; i < n; i++)
        for (int j = i + 1; j < n; j++)
            for (int k = j + 1; k < n; k++)
                if (arr[i] + arr[j] + arr[k] == target) count = (count + 1) % MOD;
    return (int)count;
}
```

### Why the code is written this way

- Every index triple with i less than j less than k is generated exactly once, matching the problem's own definition directly.
- The modulo is applied on every increment, though with n up to 3000 the raw count could still exceed a 32-bit range before wrapping, so accumulating in a wider type matters.
- No sorting or grouping is needed, at the cost of examining far more triples than necessary.

---

## 7. Analyze the Brute Force

### Dry run for a small array

| Triple checked | Sum | Counted? |
|---|---|---|
| indices (0,1,2) | arr[0]+arr[1]+arr[2] | only if it equals target |
| indices (0,1,3) | arr[0]+arr[1]+arr[3] | only if it equals target |

> **Time and Space Complexity**
> 
> **Time:** O(n cubed), every triple of indices is generated and checked individually.  
> **Space:** O(1) extra beyond the running count.

**Limitation:** most of the n cubed triples are wasted work, once the first index is fixed and the array is sorted, the remaining search for a valid pair can be done with two pointers, and repeated values can be counted in bulk instead of one triple at a time.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every triple is wasteful: once the first index is fixed, finding a pair that sums to a specific remaining value is exactly the 2Sum-on-a-sorted-array problem, solvable with two pointers in linear time.  
>   
> What is different from a standard 2Sum here: repeated values must be counted for every distinct pair of indices, not just once per distinct value pair.  
>   
> How to count a matching pair of distinct values: if arr[j] and arr[k] are different but their sum matches, every index sharing arr[j]'s value pairs with every index sharing arr[k]'s value, a multiplication of how many indices hold each value.  
>   
> How to count a matching run of one repeated value: if arr[j] equals arr[k] across the whole remaining window, every pair of distinct indices in that run is valid, computed directly as "count choose 2."  
>   
> The core idea: sort, fix the first index, then two-pointer the rest, counting entire equal-value runs combinatorially the moment a match is found, instead of stepping through every duplicate one index at a time.

Sort the array, then for each first index i, run two pointers j and k across the remainder. Move j forward when the pair sum is too small, move k backward when too large, and on an exact match, count either leftCount times rightCount (different values) or count choose 2 (one repeated value) in a single step, then continue past the entire matched run.

---

## 9. Optimized Solution

### Dry run for arr = [1, 1, 2, 2, 2, 2] (sorted), target = 5

| Fixed i (value) | Remaining target for j, k | What the two-pointer sweep finds |
|---|---|---|
| 0 (value 1) | 4 | j and k both land in the run of four 2s, matched exactly: count choose 2 = 6 pairs |
| 1 (value 1) | 4 | the same run of four 2s again: another 6 pairs |

![](../images/3sum-with-multiplicity/1785399653712-652211254.png)

*Optimized flow: two pointers close inward, counting whole equal-value runs at once on a match*

**python**

```python
def three_sum_multi(arr, target):
    MOD = 1_000_000_007
    arr = sorted(arr)
    n = len(arr)
    ans = 0
    for i in range(n):
        j, k = i + 1, n - 1
        need = target - arr[i]
        while j < k:
            s = arr[j] + arr[k]
            if s < need:
                j += 1
            elif s > need:
                k -= 1
            elif arr[j] != arr[k]:
                left_val, right_val = arr[j], arr[k]
                left_count = 1
                while j + 1 < k and arr[j + 1] == left_val:
                    left_count += 1
                    j += 1
                right_count = 1
                while k - 1 > j and arr[k - 1] == right_val:
                    right_count += 1
                    k -= 1
                ans = (ans + left_count * right_count) % MOD    # every left-value index with every right-value index
                j += 1
                k -= 1
            else:
                count = k - j + 1
                ans = (ans + count * (count - 1) // 2) % MOD    # one repeated value, count choose 2
                break
    return ans
```

**java**

```java
public class Main {
    static int threeSumMulti(int[] arr, int target) {
        int MOD = 1_000_000_007;
        java.util.Arrays.sort(arr);
        int n = arr.length;
        long ans = 0;
        for (int i = 0; i < n; i++) {
            int j = i + 1, k = n - 1;
            int need = target - arr[i];
            while (j < k) {
                int s = arr[j] + arr[k];
                if (s < need) j++;
                else if (s > need) k--;
                else if (arr[j] != arr[k]) {
                    int leftVal = arr[j], rightVal = arr[k];
                    long leftCount = 1;
                    while (j + 1 < k && arr[j + 1] == leftVal) { leftCount++; j++; }
                    long rightCount = 1;
                    while (k - 1 > j && arr[k - 1] == rightVal) { rightCount++; k--; }
                    ans = (ans + leftCount * rightCount) % MOD;   // every left-value index with every right-value index
                    j++; k--;
                } else {
                    long count = k - j + 1;
                    ans = (ans + count * (count - 1) / 2) % MOD;  // one repeated value, count choose 2
                    break;
                }
            }
        }
        return (int) ans;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int threeSumMulti(vector<int>& arr, int target) {
    const long long MOD = 1000000007;
    sort(arr.begin(), arr.end());
    int n = arr.size();
    long long ans = 0;
    for (int i = 0; i < n; i++) {
        int j = i + 1, k = n - 1;
        int need = target - arr[i];
        while (j < k) {
            int s = arr[j] + arr[k];
            if (s < need) j++;
            else if (s > need) k--;
            else if (arr[j] != arr[k]) {
                int leftVal = arr[j], rightVal = arr[k];
                long long leftCount = 1;
                while (j + 1 < k && arr[j + 1] == leftVal) { leftCount++; j++; }
                long long rightCount = 1;
                while (k - 1 > j && arr[k - 1] == rightVal) { rightCount++; k--; }
                ans = (ans + leftCount * rightCount) % MOD;       // every left-value index with every right-value index
                j++; k--;
            } else {
                long long count = k - j + 1;
                ans = (ans + count * (count - 1) / 2) % MOD;      // one repeated value, count choose 2
                break;
            }
        }
    }
    return (int)ans;
}
```

### Why This Works

Fixing the first index and sorting reduces the remaining search to finding pairs summing to a target, exactly 2Sum on a sorted array. The two extra cases at an exact match, different values contributing leftCount times rightCount, and one repeated value contributing count choose 2, correctly account for every distinct index combination in that matched region in one step, instead of visiting each one individually, and then the sweep continues past the entire matched run.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), an outer loop over the fixed first index combined with a linear two-pointer sweep for each.  
> **Space:** O(1) extra beyond the sorted array (O(n log n) if the sort itself is not in place).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every index triple) | O(n cubed) | O(1) extra | Correct, but far too slow once n approaches its upper constraint. |
| Optimized (sort, fix first index, two-pointer with combinatorial counting) | O(n squared) | O(1) extra beyond sorting | The expected answer, a genuine complexity class improvement over the brute force. |

---

## 11. Key Takeaways

This problem is 3Sum with one added twist: repeated values must be counted by every distinct index combination, not collapsed to one answer per distinct value triple. Recognizing that an exact two-pointer match can represent many valid index pairs at once, and counting them combinatorially, is what turns a correct O(n squared) two-pointer sweep into one that handles heavy duplication correctly and efficiently.

### Common Mistakes

- Treating this like classic 3Sum and only counting distinct value combinations instead of every distinct index combination.
- Stepping j and k one index at a time through a long run of equal values instead of jumping past the whole run with a combinatorial count.
- Forgetting the modulo, since the true count can be very large with n up to 3000 and heavy duplication.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All three chosen values are identical | Counted directly as "count of that value choose 3," not through pointer movement. |
| No triple sums to target | The result is 0. |

### Interview Tips

Explicitly naming the two match cases, different values (a product of counts) versus one repeated value (a combination count), before writing code shows the duplicate-handling insight has been fully worked out, not just the two-pointer mechanics.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"this looks like 3Sum, what is different"**, think: every index combination counts, so repeated values must be counted combinatorially, not collapsed to one answer per value triple.  
> If the interviewer says **"how do you avoid overcounting or undercounting duplicates"**, think: count whole equal-value runs at the moment of a match, using leftCount times rightCount, or count choose 2 when the values coincide.

### Interview Follow-up Questions

- How would you adapt this to count 4-index tuples summing to a target, with the same duplicate-handling care?
- Why does the two-pointer sweep still run in linear time per fixed first index, even with the extra combinatorial counting steps?
- How would the solution change if the problem asked for distinct VALUE triples instead of distinct index triples?

### Pattern Connections

- Classic 3Sum and 2Sum on a sorted array, the same fix-one-index-then-two-pointer reduction.
- Any counting problem where a matched range of duplicate values needs "n choose 2" or a product of counts instead of one-at-a-time enumeration.

> **Complexity Summary**
> 
> The brute force runs in O(n cubed) time and O(1) extra space. The optimized sort-plus-two-pointer approach runs in O(n squared) time and O(1) extra space beyond the sort.

---

## 12. Final Summary

- **Pattern:** 3Sum's fix-one-index-then-two-pointer reduction, extended with combinatorial counting for repeated values.
- **Core Idea:** sort, fix the first index, then two-pointer the rest, counting an entire matched run of duplicate values in one step rather than one index at a time.
- **Time:** O(n cubed) for the brute force, O(n squared) for the optimized two-pointer approach.
- **Space:** O(1) extra beyond the sorted array in both versions.
- **Most Important Observation:** an exact two-pointer match can represent many distinct index combinations at once, and they must be counted combinatorially, not one at a time.
- **Interview Difficulty:** the 3Sum reduction itself is standard; correctly handling duplicate counting is the detail that separates a working solution from a fully correct one.
- **One line memory trick:** 3Sum's two-pointer sweep, but jump past whole duplicate runs with a combination count instead of stepping through them.

---

# Practice in the code editor

## Problem

Given an integer array arr, and an integer target, return the number of tuples i, j, k such that i < j < k and arr[i] + arr[j] + arr[k] == target.

As the answer can be very large, return it modulo 10^9 + 7.

Tuples are counted by their indices, not by their values. If the same three values can be picked from different positions of the array, every different choice of positions is a separate tuple. Because i, j and k must be three different indices in increasing order, a single element can never be used twice in one tuple, but equal values stored at different indices can all be used.

Since the values are small (0 to 100), it helps to count how often each value occurs and combine the counts, instead of trying every triple of indices.

Input format: the first line contains two integers n and target, where n is the length of arr. The second line contains n space separated integers, the elements of arr.

Output format: print a single integer, the number of valid tuples modulo 10^9 + 7.

## Examples

**Example 1**

```
Input:  arr = [1,1,2,2,3,3,4,4,5,5], target = 8
Output: 20
```

Enumerating by the values (arr[i], arr[j], arr[k]): (1, 2, 5) occurs 8 times; (1, 3, 4) occurs 8 times; (2, 2, 4) occurs 2 times; (2, 3, 3) occurs 2 times. In total 8 + 8 + 2 + 2 = 20.
**Example 2**

```
Input:  arr = [1,1,2,2,2,2], target = 5
Output: 12
```

arr[i] = 1, arr[j] = arr[k] = 2 occurs 12 times: we choose one 1 from [1,1] in 2 ways, and two 2s from [2,2,2,2] in 6 ways, so 2 * 6 = 12.
**Example 3**

```
Input:  arr = [0,0,0], target = 0
Output: 1
```

The only tuple is (0, 1, 2), and 0 + 0 + 0 = 0.

## Constraints

- `3 <= arr.length <= 3000`
- `0 <= arr[i] <= 100`
- `0 <= target <= 300`

## Hints

<details><summary>Hint 1</summary>

Sort the array, then fix the first index and search the remainder for pairs summing to target minus that value, exactly like 3Sum.

</details>

<details><summary>Hint 2</summary>

When the two-pointer search finds a match between two different values, every index sharing the left value pairs with every index sharing the right value.

</details>

<details><summary>Hint 3</summary>

When the match is a single repeated value across the whole remaining window, count every pair of distinct indices in that run directly with a combination count.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, target;
    cin >> n >> target;
    vector<int> arr(n);
    for (int i = 0; i < n; i++) cin >> arr[i];

    // Write your solution here.
    // Print the number of index triples i < j < k with arr[i]+arr[j]+arr[k] == target, modulo 1000000007.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), target = sc.nextInt();
        int[] arr = new int[n];
        for (int i = 0; i < n; i++) arr[i] = sc.nextInt();

        // Write your solution here.
        // Print the number of index triples i < j < k with arr[i]+arr[j]+arr[k] == target, modulo 1000000007.
    }
}

```

**python**

```python
def main():
    n, target = map(int, input().split())
    arr = list(map(int, input().split()))

    # Write your solution here.
    # Print the number of index triples i < j < k with arr[i]+arr[j]+arr[k] == target, modulo 1000000007.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, target] = data[0].split(/\s+/).map(Number);
const arr = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the number of index triples i < j < k with arr[i]+arr[j]+arr[k] === target, modulo 1000000007.

```

## Sample test cases

**Test 1**

Input:

```
10 8
1 1 2 2 3 3 4 4 5 5
```

Expected output:

```
20
```
**Test 2**

Input:

```
6 5
1 1 2 2 2 2
```

Expected output:

```
12
```

