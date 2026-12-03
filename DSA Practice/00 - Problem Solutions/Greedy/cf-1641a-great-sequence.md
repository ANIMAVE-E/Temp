# Great Sequence

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: greedy, sorting, hashing · Category: Greedy

> Find the minimum number of integers to add to a sequence so every element can be paired with another exactly the given multiplier times larger, using greedy frequency matching processed in ascending order.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1641a-great-sequence  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1641a-great-sequence

## Problem Statement

A sequence of positive integers is called great for a given multiplier if it can be split entirely into pairs, where in every pair, the smaller number multiplied by the given multiplier exactly equals the larger number. Given a sequence and a specific multiplier, determine the minimum number of positive integers that need to be added to the sequence to make it great for that multiplier.

![Adding as few extra numbers as possible so every element in the sequence can be paired with another element that is exactly the multiplier times larger.](../images/cf-1641a-great-sequence/1786359166461-266426735.png)

*Adding as few extra numbers as possible so every element in the sequence can be paired with another element that is exactly the multiplier times larger.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of integers to add to a sequence so every element can be paired with another element exactly the given multiplier times larger. |
| Input | The sequence length, the multiplier, and the sequence of positive integers itself. |
| Output | The minimum number of integers that need to be added to make the sequence great for the given multiplier. |
| Constraints | The sequence length and value range stay large enough to require an efficient sorting and counting based approach. |
| Requirements | Every element in the final sequence must belong to exactly 1 pair, where the smaller value multiplied by the given multiplier exactly equals the larger value. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy frequency matching processed in ascending order, always pairing off the smallest currently unmatched values with their required multiplied partner first, since smaller values can only ever be matched upward. |
| Difficulty | Beginner |
| Tags | Greedy, Sorting, Hashing |
| Interview Focus | Recognizing that processing distinct values from smallest to largest, and greedily matching each value's remaining unmatched count against the count of its exact multiplied partner, correctly determines the minimum number of additions needed. |

---

## Understand the Problem

Every element in the sequence must ultimately belong to a pair where it is either the smaller half, requiring a specific larger partner equal to itself multiplied by the given multiplier, or the larger half, having already been matched by some smaller element. Counting how many times each distinct value appears, and processing these distinct values from smallest to largest, allows each value's occurrences to be matched against the already known count of its required larger partner, since any unmatched occurrences of a smaller value can never be satisfied by an even smaller value appearing later in the processing order.

> **A Simple Way to Picture This**
> 
> Picture grouping identical numbers together and counting them, then processing every distinct group from smallest to largest, matching as many of the current group as possible with the group representing its multiplied partner, and adding new partners for whatever remains unmatched.

---

## Understand with Examples

### Example: sequence 1, 2, 2, 2, 4, 7 with multiplier 2

Counting occurrences gives 1 appearing once, 2 appearing 3 times, 4 appearing once, and 7 appearing once. Processing value 1 first, its required partner is 2, which has 3 available occurrences, so 1 occurrence of value 2 is consumed, leaving 2 occurrences of value 2 still needing partners. Processing value 2 next, its required partner is 4, which has only 1 available occurrence, consuming it and leaving 1 occurrence of value 2 unmatched, requiring 1 new addition. Processing value 7, its required partner is 14, which does not exist at all, requiring another new addition. This gives a total of 2 required additions, exactly matching the expected result.

![Processing distinct values from smallest to largest and greedily matching each against its required multiplied partner correctly determines the minimum number of additions needed.](../images/cf-1641a-great-sequence/1786359168915-920928885.png)

*Processing distinct values from smallest to largest and greedily matching each against its required multiplied partner correctly determines the minimum number of additions needed.*

### Example: sequence 5, 2, 3, 5, 15 with multiplier 3

Counting occurrences gives 2 appearing once, 3 appearing once, 5 appearing twice, and 15 appearing once. Processing value 2 first, its required partner 6 does not exist, requiring 1 addition. Processing value 3, its required partner 9 does not exist, requiring another addition. Processing value 5, its required partner 15 has exactly 1 available occurrence, consuming it and leaving 1 occurrence of value 5 unmatched, requiring a 3rd addition. This gives a total of 3 required additions, exactly matching the expected result.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every value in the sequence can only ever serve as the smaller half of a pair by being matched with a larger value equal to itself multiplied by the given multiplier.  
>   
> Observation 2: counting how many times each distinct value appears reveals exactly how many potential smaller halves and larger halves are available for each specific value.  
>   
> Observation 3: processing distinct values from smallest to largest ensures that by the time a given value is processed, every smaller value has already been fully resolved, either matched or accounted for as an addition.  
>   
> Observation 4: for each value processed, matching as many of its remaining occurrences as possible against the available count of its required multiplied partner minimizes the number of new additions needed at that step.  
>   
> Observation 5: any occurrences that remain unmatched after this greedy matching step can never be satisfied by processing order alone, and must each require exactly 1 new addition.

![Greedily matching each value against its required multiplied partner, processed from smallest to largest, correctly minimizes the total number of additions needed.](../images/cf-1641a-great-sequence/1786359170696-935811983.png)

*Greedily matching each value against its required multiplied partner, processed from smallest to largest, correctly minimizes the total number of additions needed.*

This turns the problem into counting occurrences of every distinct value, then processing these values from smallest to largest, greedily matching each against its required multiplied partner.

---

## Brute Force Solution

A brute force approach might try every possible way of pairing up the existing elements, along with every possible number and choice of additional elements, checking whether the resulting combined sequence can be fully split into valid pairs, searching for the arrangement requiring the fewest additions.

### Step by step algorithm

- Try every possible number of additional elements to introduce into the sequence, starting from 0 and increasing.
- For each candidate number of additions, try every possible choice of which specific values to add.
- Check whether the resulting combined sequence can be fully split into valid pairs under the given multiplier rule.
- Report the smallest number of additions for which a valid full pairing exists.

![Trying every possible number and choice of additional elements becomes impractically slow well before reaching the actual problem's constraints.](../images/cf-1641a-great-sequence/1786359172395-944315928.png)

*Trying every possible number and choice of additional elements becomes impractically slow well before reaching the actual problem's constraints.*

**python**

```python
from collections import Counter

def brute_force(a, x):
    for additions in range(len(a) + 1):
        # try every combination of additional values up to a small search bound
        # this grows far too slow for anything beyond tiny inputs
        if can_pair_with_additions(a, x, additions):
            return additions
    return len(a)

def can_pair_with_additions(a, x, additions):
    # exhaustively search whether some choice of 'additions' extra
    # values allows a full valid pairing, omitted here for brevity
    pass
```

**java**

```java
static int bruteForce(int[] a, int x) {
    // Try every possible number and choice of additional elements,
    // checking full pairing feasibility for each combination.
    // Omitted here for brevity, grows explosively for larger inputs.
    return a.length;
}
```

**cpp**

```cpp
int bruteForce(vector<int>& a, int x) {
    // Try every possible number and choice of additional elements,
    // checking full pairing feasibility for each combination.
    // Omitted here for brevity, grows explosively for larger inputs.
    return a.size();
}
```

### Why the code is written this way

- Every possible number of additions is tried directly, starting from the smallest, guaranteeing the correct minimum is eventually found.
- Checking full pairing feasibility for each candidate confirms whether that specific number of additions is sufficient.
- This approach only works correctly on very small inputs, growing far too slow well before reaching the actual problem's scale.

---

## Analyze the Brute Force

Searching over every possible number and choice of additional elements requires exploring a combinatorially enormous space of possibilities, making this brute force approach completely impractical at the actual problem's guaranteed scale of up to 200000 elements.

> **Time and Space Complexity**
> 
> Time: grows explosively, far worse than exponentially, with the sequence length.  
> Space: proportional to the size of the combined sequence being evaluated at each step.

This motivates the greedy frequency matching approach, which directly determines the minimum number of additions using a single sorted pass rather than searching over every possible combination.

---

## Optimize the Solution

Count the occurrences of every distinct value in the sequence, then process these distinct values from smallest to largest, greedily matching each value's remaining unmatched occurrences against the available count of its required multiplied partner, and counting any leftover unmatched occurrences as required additions.

- Build a frequency count of every distinct value present in the sequence.
- Sort the distinct values in ascending order.
- For each distinct value in this sorted order, determine how many occurrences currently remain unmatched.
- Match as many of these remaining occurrences as possible against the available count of the value multiplied by the given multiplier, reducing that partner's available count accordingly.
- Add whatever occurrences remain unmatched after this step to the running total of required additions, and mark this value's occurrences as fully processed.

---

## Optimized Solution

### Dry run for sequence 10, 10, 10, 20, 1, 100, 200, 2000, 3 with multiplier 10

The frequency counts are 1 appearing once, 3 appearing once, 10 appearing 3 times, 20 appearing once, 100 appearing once, 200 appearing once, and 2000 appearing once. Processing value 1 first, its partner 10 has 3 available occurrences, consuming 1 and leaving 2 occurrences of value 10. Processing value 3, its partner 30 does not exist, requiring 1 addition. Processing value 10, its partner 100 has 1 available occurrence, consuming it and leaving 1 occurrence of value 10 unmatched, requiring another addition. Processing value 20, its partner 200 has 1 available occurrence, consuming it fully with no remainder. Processing value 2000, its partner 20000 does not exist, requiring a 3rd addition. This gives a total of 3 required additions, exactly matching the expected result.

### Why This Works

Since a smaller value can only ever be matched with a larger, specific multiplied partner, and never with an even smaller value, processing distinct values from smallest to largest guarantees that every decision made for a given value is final and correct, since no future, even smaller value could ever have needed to match with it. Greedily matching each value's remaining occurrences against its required partner's currently available count, before that partner's own occurrences get consumed by anything else, correctly minimizes the number of new additions needed at every single step.

![Processing values from smallest to largest and greedily matching each against its required partner correctly minimizes the total number of additions across the entire sequence.](../images/cf-1641a-great-sequence/1786359174100-388626365.png)

*Processing values from smallest to largest and greedily matching each against its required partner correctly minimizes the total number of additions across the entire sequence.*

### Code walkthrough

**python**

```python
from collections import Counter

def solve(a, x):
    cnt = Counter(a)
    additions = 0

    for v in sorted(cnt.keys()):
        need = cnt[v]
        if need <= 0:
            continue
        target = v * x
        take = min(need, cnt.get(target, 0))
        cnt[target] = cnt.get(target, 0) - take
        additions += need - take
        cnt[v] = 0

    return additions
```

**java**

```java
static long solve(int[] a, long x) {
    Map<Long, Long> cnt = new TreeMap<>();
    for (int v : a) cnt.merge((long) v, 1L, Long::sum);

    long additions = 0;
    for (long v : new ArrayList<>(cnt.keySet())) {
        long need = cnt.getOrDefault(v, 0L);
        if (need <= 0) continue;
        long target = v * x;
        long available = cnt.getOrDefault(target, 0L);
        long take = Math.min(need, available);
        cnt.put(target, available - take);
        additions += need - take;
        cnt.put(v, 0L);
    }

    return additions;
}
```

**cpp**

```cpp
long long solve(vector<int>& a, long long x) {
    map<long long, long long> cnt;
    for (int v : a) cnt[v]++;

    long long additions = 0;
    vector<long long> keys;
    for (auto& [k, v] : cnt) keys.push_back(k);

    for (long long v : keys) {
        long long need = cnt[v];
        if (need <= 0) continue;
        long long target = v * x;
        long long take = min(need, cnt[target]);
        cnt[target] -= take;
        additions += need - take;
        cnt[v] = 0;
    }

    return additions;
}
```

---

## Further Optimization (If Possible)

Since sorting the distinct values dominates the overall running time, and each subsequent lookup and update against the frequency structure runs in close to constant time, this approach is already close to the best possible given the need to process values in a specific ascending order.

> **Why There Is Only One Real Rule Here**
> 
> Since sorting is already required to correctly process values from smallest to largest, and no additional passes are needed afterward, this approach is already close to optimal.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (search every combination of additions) | Grows explosively with sequence length | Proportional to combined sequence size | Only useful for understanding the problem on tiny inputs, never acceptable in an interview at real problem scale. |
| Greedy sorted frequency matching | O(distinct value count log of distinct value count) | O(distinct value count) for the frequency structure | The expected and correct approach, directly exploiting that matching decisions can be finalized in ascending value order. |

---

## Key Takeaways

The core idea is that processing distinct values from smallest to largest allows every matching decision to be made correctly and finally, since a value can only ever be matched with a specific larger partner, letting a single greedy pass minimize the total number of required additions.

### Common Mistakes

- Processing values in an arbitrary or descending order instead of strictly ascending order, breaking the correctness of the greedy matching.
- Forgetting to reduce the partner value's available count after matching, potentially double counting the same elements.
- Forgetting to mark a value's occurrences as fully processed after handling it, potentially reconsidering it incorrectly later.
- Using the wrong direction for the multiplication when computing a value's required partner.

### Edge Cases

| Case | Detail |
|---|---|
| A sequence already perfectly pairable with no additions needed | Correctly results in 0 required additions. |
| A sequence where no 2 elements can ever be paired together | Correctly results in every single element requiring its own addition. |
| A sequence containing long chains of values each multiplied by the multiplier | Correctly handled by the ascending order processing, matching consecutive values along the chain. |
| A sequence with many duplicate values | Correctly handled through frequency counts rather than treating each occurrence individually. |

### Interview Tips

This problem rewards recognizing that a seemingly complex pairing problem reduces to a simple greedy frequency matching process once processed in the correct ascending order. Clearly explaining why ascending order guarantees every matching decision is final demonstrates strong greedy reasoning about processing order.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if elements could be removed instead of only added, think about how the greedy matching process would need to additionally consider discarding excess unmatched occurrences rather than always adding new partners.  
>   
> If they say what if the multiplier could differ for different pairs instead of being fixed, think about how the frequency matching approach would need to consider multiple possible target partners per value instead of just 1.  
>   
> If they say can you prove why ascending order processing is correct, think through why a smaller value can never be matched with an even smaller value, only with a specific larger multiplied partner.

### Interview Follow up Questions

- How would this approach need to change if elements could also be removed instead of only added?
- How would the approach change if the multiplier could differ across different pairs instead of being fixed?
- Can you prove why processing distinct values in strictly ascending order guarantees a correct final answer?
- How would you adapt this approach to also output which specific values should be added?

### Pattern Connections

- Greedy frequency matching processed in sorted order, a widely applicable technique whenever pairing decisions depend on a directional relationship between values.
- Counting and hashing based approaches, a foundational technique for efficiently tracking how many times each distinct value appears.
- Processing order as a correctness guarantee, a recurring theme across many greedy problems where a specific traversal order ensures every decision is final.

> **Complexity Summary**
> 
> The greedy sorted frequency matching approach runs in O(distinct value count log of distinct value count) time, dominated by sorting, using O(distinct value count) additional space for the frequency structure.

---

## Final Summary

- Pattern: greedy frequency matching processed in ascending value order.
- Core Idea: processing distinct values from smallest to largest allows every matching decision against a required multiplied partner to be made correctly and finally.
- Time: O(distinct value count log of distinct value count), dominated by sorting the distinct values.
- Space: O(distinct value count) for the frequency structure.
- Most Important Observation: a value can only ever be matched with a specific larger partner, never with a smaller one, justifying the ascending processing order.
- Interview Difficulty: beginner, a clean introduction to greedy frequency matching with a correctness guaranteeing processing order.
- One line memory trick: count occurrences, sort the distinct values, and match each against its multiplied partner from smallest to largest.

---

# Practice in the code editor

## Problem

A sequence of positive integers is called great for a positive integer x if it can be split into pairs such that in each pair the first number multiplied by x equals the second number. More formally, a sequence a of size n is great for x if n is even and there exists a permutation p of size n such that for each i (1 <= i <= n / 2), a_{p_{2i-1}} * x = a_{p_{2i}}.

Sam has a sequence a and a positive integer x. Help him make the sequence great: find the minimum possible number of positive integers that must be added to the sequence a to make it great for the number x.

Each element can be used in only one pair, the sequence may contain equal elements, and the added numbers can be any positive integers.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines: the first contains n and x, and the second contains n integers a_1, a_2, ..., a_n.

Output format: For each test case print one integer on its own line, the minimum number of integers to add.

## Examples

**Example 1**

```
Input:  t = 4, cases: (x = 4, a = [1,16,4,4]), (x = 2, a = [1,2,2,2,4,7]), (x = 3, a = [5,2,3,5,15]), (x = 10, a = [10,10,10,20,1,100,200,2000,3])
Output: 0
2
3
3
```

Case 1: pair (1,4) and (4,16), nothing to add, so 0. Case 2: pair (1,2) and (2,4); the leftover 2 and 7 need partners 4 and 14, so 2. Case 3: pair (5,15); the leftover 2, 3 and 5 need partners 6, 9 and 15, so 3. Case 4: pair (1,10), (10,100) and (20,200); the leftover 3, 10 and 2000 each need a new partner, so 3.

## Constraints

- `1 <= t <= 20000`
- `1 <= n <= 2 * 10^5`
- `2 <= x <= 10^6`
- `1 <= a_i <= 10^9`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Count the frequency of each distinct value.

</details>

<details><summary>Hint 2</summary>

Process distinct values in ascending order.

</details>

<details><summary>Hint 3</summary>

Match each value's remaining count against the available count of value times x.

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
        long long x;
        cin >> n >> x;
        vector<int> a(n);
        for (auto &v : a) cin >> v;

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
            long x = sc.nextLong();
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
        n, x = map(int, input().split())
        a = list(map(int, input().split()))

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(lines[0]);
let idx = 1;
for (let i = 0; i < t; i++) {
  const [n, x] = lines[idx++].split(' ').map(Number);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
4
4 4
1 16 4 4
6 2
1 2 2 2 4 7
5 3
5 2 3 5 15
9 10
10 10 10 20 1 100 200 2000 3
```

Expected output:

```
0
2
3
3
```

