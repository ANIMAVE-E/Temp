# Luntik and Subsequences

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: Combinatorics, Math · Category: CF combinatorics

> Count the subsequences of an array whose sum equals the total sum of the array minus 1.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1582b-luntik-and-subsequences  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1582b-luntik-and-subsequences

## 1. Problem Statement

Given an array a with total sum s, count the number of subsequences whose sum equals s minus 1. A subsequence is formed by deleting zero or more elements, keeping the relative order of what remains.

![Choosing a subsequence whose sum is just one less than the total](../images/cf-1582b-luntik-and-subsequences/1786228552325-238238323.png)

*Choosing a subsequence whose sum is just one less than the total*

| Field | Detail |
|---|---|
| Problem Summary | Count subsequences of a whose sum equals the total sum of a minus 1. |
| Input | n, the length of a, followed by n non negative integers, across multiple test cases. |
| Output | For each test case, one integer, the count of nearly full subsequences. |
| Constraints | 1 <= t <= 1000, 1 <= n <= 60, 0 <= a[i] <= 10^9. |
| Requirements | Elements are treated as distinct positions, so two subsequences that pick different positions count separately even if the values look the same. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Complement counting: instead of picking the subsequence directly, count the ways to choose the small leftover set of dropped elements. |
| Difficulty | Easy |
| Tags | Combinatorics, Math, Bitmask Thinking |
| Interview Focus | Flipping the question from what stays to what leaves, then noticing the tiny target sum restricts the dropped set enormously. |

---

## 3. Understand the Problem

A subsequence with sum s-1 is the same as choosing which elements to drop so the dropped elements sum to exactly 1. Since every element is non negative, a dropped set summing to exactly 1 can contain at most one element with value 1, and any number of elements with value 0, since zeros never add to the sum. No other values can appear in the dropped set at all, since any value 2 or greater alone would already overshoot the target of 1.

> **A Simple Way to Picture This**
> 
> Think of packing a tiny bag that must weigh exactly 1 unit. You are allowed to toss in as many weightless items as you like, the zeros, and at most one item that weighs exactly 1 unit. Any item heavier than that breaks the bag's weight limit immediately, so it can never go in.

---

## 4. Understand with Examples

### Example: a = [1, 2, 3, 4, 5]

The total sum s is 15, so the dropped set must sum to 1. The only element with value 1 is the first one, and there are no zeros to add extra choices. So there is exactly one way to build the dropped set, meaning exactly one nearly full subsequence.

![Only one element equals 1, so only one dropped set works](../images/cf-1582b-luntik-and-subsequences/1786228554838-142473856.png)

*Only one element equals 1, so only one dropped set works*

### Example: a = [3, 0, 2, 1, 1]

There are two elements with value 1 and one element with value 0. The dropped set must include exactly one of the two 1s, giving 2 choices, and the single 0 can be freely included or excluded, giving 2 more choices. Multiplying gives 2 times 2 equals 4.

![Two ones to choose from, one zero that is always optional](../images/cf-1582b-luntik-and-subsequences/1786228557003-343457200.png)

*Two ones to choose from, one zero that is always optional*

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: A subsequence's sum equals s-1 exactly when the elements left out of it sum to 1.  
>   
> Observation 2: Since every value is non negative, a set summing to exactly 1 can contain at most one element of value 1 and nothing bigger than that.  
>   
> Observation 3: Elements with value 0 never change the sum, so they can always be freely included in or excluded from the dropped set without affecting the total.  
>   
> Observation 4: The final count is the number of ways to pick which single 1 gets dropped, multiplied by the number of ways to independently choose the zeros.

![Exactly one dropped 1, zeros are always free to toggle](../images/cf-1582b-luntik-and-subsequences/1786228559297-165258585.png)

*Exactly one dropped 1, zeros are always free to toggle*

This turns the problem into pure counting: count how many elements equal 1, count how many equal 0, and combine those two counts with multiplication.

---

## 6. Brute Force Solution

The most direct way to solve this is to try every possible subset of the array, compute its sum, and check whether that sum matches the target.

### Step by step algorithm

- Compute the total sum s of the array.
- Compute the target value s minus 1.
- For every possible subset, represented as a bitmask from 0 to 2^n minus 1, compute the subset's sum.
- If the subset's sum equals the target, count it.

![Trying every subset and checking its sum](../images/cf-1582b-luntik-and-subsequences/1786228561684-94612956.png)

*Trying every subset and checking its sum*

**python**

```python
def count_nearly_full(a):
    # brute force: try every subset, count those whose sum equals s - 1
    n = len(a)
    s = sum(a)
    target = s - 1
    total = 0
    for mask in range(1 << n):
        subset_sum = 0
        for i in range(n):
            if mask & (1 << i):
                subset_sum += a[i]
        if subset_sum == target:
            total += 1
    return total


t = int(input())
for _ in range(t):
    n = int(input())
    a = list(map(int, input().split()))
    print(count_nearly_full(a))
```

**java**

```java
import java.util.*;

public class Main {
    static long countNearlyFull(int[] a) {
        // brute force: try every subset, count those whose sum equals s - 1
        int n = a.length;
        long s = 0;
        for (int x : a) s += x;
        long target = s - 1;
        long total = 0;
        for (int mask = 0; mask < (1 << n); mask++) {
            long subsetSum = 0;
            for (int i = 0; i < n; i++) {
                if ((mask & (1 << i)) != 0) subsetSum += a[i];
            }
            if (subsetSum == target) total++;
        }
        return total;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();
            sb.append(countNearlyFull(a)).append("\n");
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long countNearlyFull(vector<int>& a) {
    // brute force: try every subset, count those whose sum equals s - 1
    int n = a.size();
    long long s = 0;
    for (int x : a) s += x;
    long long target = s - 1;
    long long total = 0;
    for (int mask = 0; mask < (1 << n); mask++) {
        long long subsetSum = 0;
        for (int i = 0; i < n; i++) {
            if (mask & (1 << i)) subsetSum += a[i];
        }
        if (subsetSum == target) total++;
    }
    return total;
}

int main() {
    int t; cin >> t;
    while (t--) {
        int n; cin >> n;
        vector<int> a(n);
        for (int i = 0; i < n; i++) cin >> a[i];
        cout << countNearlyFull(a) << "\n";
    }
}
```

### Why the code is written this way

- Every subset is represented as a bitmask so all 2^n combinations are covered systematically.
- The subset sum is recomputed from scratch for each mask, which is simple but repeats a lot of addition work.
- This approach is only meant for small n, since the number of subsets doubles with every extra element.

---

## 7. Analyze the Brute Force

This solution works because it checks every possible subset directly against the target sum, so it can never miss or double count a valid subsequence.

> **Time and Space Complexity**
> 
> Time: O(n * 2^n), since there are 2^n subsets and each one takes O(n) to sum.  
> Space: O(1) extra space beyond the input, aside from the loop counters.

Limitation: with n up to 60, 2^n is astronomically large, making this approach completely impractical for the given constraints.

---

## 8. Optimize the Solution

The key insight is that the dropped set summing to exactly 1 has an extremely restricted shape: at most one element of value 1, and any combination of the value 0 elements. That means the whole problem reduces to counting ones and zeros, with no need to enumerate subsets at all.

- Count how many elements in the array equal 1, call this count ones.
- Count how many elements in the array equal 0, call this count zeros.
- The number of ways to choose which single 1 gets dropped is exactly ones.
- The number of ways to independently include or exclude each 0 is 2 to the power of zeros.
- Multiply the two counts together for the final answer.

---

## 9. Optimized Solution

### Dry run for a = [2, 1, 0, 3, 0]

Scanning the array finds one element equal to 1 and two elements equal to 0. So ones is 1 and zeros is 2. The answer is ones times 2 to the power of zeros, which is 1 times 4, giving 4, matching the expected output.

### Why This Works

Any valid dropped set must include exactly one value-1 element and can include any subset of the value-0 elements, with no other elements allowed at all. Every combination of one chosen 1 and a subset of the zeros gives a distinct dropped set, and every valid dropped set fits this exact shape, so multiplying the two independent counts gives the precise total.

![Counting ones and zeros replaces subset enumeration entirely](../images/cf-1582b-luntik-and-subsequences/1786228564148-746688273.png)

*Counting ones and zeros replaces subset enumeration entirely*

### Code walkthrough

**python**

```python
def count_nearly_full(a):
    ones = a.count(1)                 # elements that could be the single dropped 1
    zeros = a.count(0)                # elements that can freely be dropped or kept
    return ones * (2 ** zeros)


t = int(input())
for _ in range(t):
    n = int(input())
    a = list(map(int, input().split()))
    print(count_nearly_full(a))
```

**java**

```java
import java.util.*;

public class Main {
    static long countNearlyFull(int[] a) {
        long ones = 0, zeros = 0;
        for (int x : a) {
            if (x == 1) ones++;               // could be the single dropped element
            if (x == 0) zeros++;              // can freely be dropped or kept
        }
        return ones * (1L << zeros);
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();
        while (t-- > 0) {
            int n = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();
            sb.append(countNearlyFull(a)).append("\n");
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long countNearlyFull(vector<int>& a) {
    long long ones = 0, zeros = 0;
    for (int x : a) {
        if (x == 1) ones++;                   // could be the single dropped element
        if (x == 0) zeros++;                  // can freely be dropped or kept
    }
    return ones * (1LL << zeros);
}

int main() {
    int t; cin >> t;
    while (t--) {
        int n; cin >> n;
        vector<int> a(n);
        for (int i = 0; i < n; i++) cin >> a[i];
        cout << countNearlyFull(a) << "\n";
    }
}
```

---

## 10. Further Optimization (If Possible)

This solution already runs in a single linear pass over the array with constant work per element. There is nothing left to optimize algorithmically.

> **Further Optimization**
> 
> Using fast input reading matters more than the algorithm itself here, since n is small, but t can be up to 1000 test cases in a single run.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute Force | O(n * 2^n) | O(1) | Only useful to explain the problem, completely infeasible for n up to 60. |
| Optimized | O(n) | O(1) | This is the version to present as the final solution. |

---

## 12. Key Takeaways

The trick here is flipping the question around, from choosing what to keep to choosing what to drop, and then noticing the tiny target sum of 1 forces a very restricted shape on the dropped set.

### Common Mistakes

- Trying to enumerate subsets directly instead of counting ones and zeros.
- Forgetting that zeros can be freely included or excluded, undercounting the answer.
- Using a 32 bit integer type when the answer can be as large as 60 times 2^59, which needs a 64 bit type.

### Edge Cases

| Case | Behavior |
|---|---|
| No elements equal 1 | Answer is 0, since the dropped set can never sum to exactly 1. |
| All elements are 0 | Answer is 0, since there is no value-1 element to drop even though zeros are free. |
| Many zeros and one 1 | Answer grows as a power of two, since every zero doubles the number of valid dropped sets. |

### Interview Tips

Explain clearly why the dropped set can only contain a single 1 and any number of zeros. That non negative integer argument is the entire justification for the formula.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says count subsequences with a sum close to the total, think about counting the complement, the small dropped set, instead.

### Interview Follow up Questions

- How would the approach change if the target were s minus 2 instead of s minus 1?
- What if negative numbers were allowed in the array?
- How would you count subsequences summing to any small fixed target k in general?

### Pattern Connections

- Related to subset sum counting problems, but simplified by a very small target value.
- Similar complement style reasoning appears in problems about counting subarrays or subsequences by what is excluded rather than included.

> **Complexity Summary**
> 
> Brute force is O(n * 2^n) time, the optimized approach is O(n) time, both using O(1) extra space.

---

## 13. Final Summary

- Pattern: complement counting with a tightly restricted target sum.
- Core Idea: the dropped set must contain exactly one value-1 element and any subset of the value-0 elements.
- Time: O(n) per test case.
- Space: O(1) extra space.
- Most Important Observation: non negative values force the dropped set summing to 1 into a very narrow shape.
- Interview Difficulty: Easy.
- Memory Trick: pick one 1 to drop, freely toggle every 0.

---

# Practice in the code editor

## Problem

Luntik came out for a morning stroll and found an array a of length n. He calculated the sum s of the elements of the array (s = a_1 + a_2 + ... + a_n). Luntik calls a subsequence of the array a nearly full if the sum of the numbers in that subsequence is equal to s - 1.

Luntik really wants to know the number of nearly full subsequences of the array a. But he needs to come home, so he asks you to solve that problem!

A sequence x is a subsequence of a sequence y if x can be obtained from y by deleting several (possibly zero or all) elements. Subsequences are counted by the positions they use, so two subsequences that keep different sets of positions are different even if their values are the same. The empty subsequence has sum 0 and counts when s - 1 = 0.

The answer can be as large as 2^59, so use 64-bit integers.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines: the first contains n, and the second contains n integers a_1, a_2, ..., a_n.

Output format: For each test case print one integer on its own line, the number of nearly full subsequences.

## Examples

**Example 1**

```
Input:  t = 5, cases: a = [1,2,3,4,5], a = [1000,1000], a = [1,0], a = [3,0,2,1,1], a = [2,1,0,3,0]
Output: 1
0
2
4
4
```

Case 1: s = 15 and only removing the 1 gives sum 14, so 1. Case 2: s = 2000 and no subsequence sums to 1999, so 0. Case 3: s = 1 and both [] and [0] have sum 0, so 2. Case 4: s = 7; remove one of the two 1s, and keep or drop the 0, giving 2 * 2 = 4. Case 5: remove the single 1, and each of the two 0s can be kept or dropped, giving 4.
**Example 2**

```
Input:  t = 1, a = [0,0,0]
Output: 0
```

The total is s = 0, so a nearly full subsequence would need sum -1, which is impossible. The answer is 0.
**Example 3**

```
Input:  t = 1, a = [1]
Output: 1
```

s = 1, so a nearly full subsequence must have sum 0. Only the empty subsequence works, so the answer is 1.

## Constraints

- `1 <= t <= 1000`
- `1 <= n <= 60`
- `0 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

A subsequence with sum s - 1 corresponds to a dropped set summing to exactly 1.

</details>

<details><summary>Hint 2</summary>

Since all values are non negative, the dropped set can contain at most one element of value 1 and any number of value 0 elements.

</details>

<details><summary>Hint 3</summary>

Count elements equal to 1 and elements equal to 0, then multiply ones by 2 to the power of zeros.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Read t test cases. For each, read n and the array a.
    // Count subsequences whose sum equals (sum of a) - 1.
    // TODO: implement
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        // Read t test cases. For each, read n and the array a.
        // Count subsequences whose sum equals (sum of a) - 1.
        // TODO: implement
    }
}
```

**python**

```python
def solve():
    # Read t test cases. For each, read n and the array a.
    # Count subsequences whose sum equals (sum of a) - 1.
    # TODO: implement
    pass


solve()
```

**javascript**

```javascript
// Read t test cases. For each, read n and the array a.
// Count subsequences whose sum equals (sum of a) - 1.
// TODO: implement
```

## Sample test cases

**Test 1**

Input:

```
5
5
1 2 3 4 5
2
1000 1000
2
1 0
5
3 0 2 1 1
5
2 1 0 3 0
```

Expected output:

```
1
0
2
4
4
```

