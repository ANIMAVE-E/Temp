# Sequence Game

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: constructive algorithms, greedy · Category: Constructive Algorithms

> Reconstruct a sequence a from its filtered sequence b, using a single pass that appends directly on a non decreasing step and inserts a duplicate filler to correctly break the chain otherwise.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1862b-reconstruction  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1862b-reconstruction

## Problem Statement

Vika writes a sequence a of positive integers, then builds a second sequence b by first writing a1, and then writing every later element a_i, for i from 2 onward, only if the previous element a_{i-1} is less than or equal to a_i. Given b, reconstruct any valid sequence a that could have produced it, using at most twice the length of b.

![Sequence b keeps only the first element and every later element that is greater than or equal to the one immediately before it in a.](../images/cf-1862b-reconstruction/1786265324938-338398586.png)

*Sequence b keeps only the first element and every later element that is greater than or equal to the one immediately before it in a.*

| Field | Detail |
|---|---|
| Problem Summary | Given b, reconstruct any sequence a, of length between n and 2n, whose non decreasing extensions exactly reproduce b. |
| Input | Multiple test cases, each giving n and the sequence b of length n. |
| Output | For each test case, a length m between n and 2n, and a valid sequence a of that length. |
| Constraints | n is up to 200000 total across test cases, and elements are positive integers up to 1000000000. |
| Requirements | Applying the described extraction rule to the output sequence a must reproduce b exactly. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Constructive sequence building using a controlled filler element to deliberately break the non decreasing chain exactly when needed. |
| Difficulty | Intermediate |
| Tags | Constructive Algorithms, Greedy |
| Interview Focus | Recognizing that a single strategically placed duplicate value can simultaneously break an unwanted chain continuation and still guarantee the next real value gets correctly included. |

---

## Understand the Problem

Reconstructing a from b requires ensuring that every element of b after the first appears in a at a position where the previous element of a is less than or equal to it, while making sure nothing extra sneaks into b that should not be there. Whenever consecutive elements of b are already non decreasing, simply placing them adjacently in a works immediately, since the required condition is already satisfied. The real challenge appears only when b decreases from one element to the next, since placing them directly adjacent would still trivially satisfy inclusion in b as long as the values are correct, but the true subtlety lies in ensuring nothing about the construction accidentally forces extra unwanted inclusions or exclusions.

> **A Simple Way to Picture This**
> 
> Picture writing down b's values one at a time, and whenever the next value would be smaller than the one before it, first jot down a private placeholder copy of that next value, then write the real one right after. The placeholder quietly gets skipped over because it fails to continue the growing chain, but it perfectly sets up the real value right behind it to be included.

---

## Understand with Examples

### Example: b = [4, 6, 3]

Starting a with 4, the next value 6 is greater than or equal to 4, so it can be appended directly, giving a = [4, 6]. The next value 3 is smaller than 6, so a duplicate copy of 3 is inserted first, then the real 3 follows, giving a = [4, 6, 3, 3]. Applying the extraction rule to this a reproduces exactly [4, 6, 3], matching b.

![A decreasing step in b triggers inserting a duplicate filler value right before the real value, breaking the chain while still guaranteeing correct inclusion afterward.](../images/cf-1862b-reconstruction/1786265327339-15158316.png)

*A decreasing step in b triggers inserting a duplicate filler value right before the real value, breaking the chain while still guaranteeing correct inclusion afterward.*

### Example: b = [1, 2, 2, 1, 1]

Following the same process, 1 starts a. Then 2 is greater than or equal to 1, appended directly. Then 2 again is greater than or equal to the previous 2, appended directly. Then 1 is smaller than 2, so a duplicate 1 is inserted followed by the real 1. Then the final 1 is greater than or equal to the previous 1, appended directly. This produces a = [1, 2, 2, 1, 1, 1], matching the expected output length of 6.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: whenever b's current value is greater than or equal to the previous value in b, simply appending it directly to a preserves the required non decreasing relationship, guaranteeing correct inclusion without any extra work.  
>   
> Observation 2: whenever b's current value is strictly smaller than the previous value, appending it directly would still make it appear correctly in b, since the extraction rule cares about a's own consecutive relationship, not b's. But building it this simple way risks accidentally forcing unwanted inclusions elsewhere if not handled carefully with a controlled filler.  
>   
> Observation 3: inserting a duplicate copy of the current value immediately before appending it guarantees two things simultaneously, since the duplicate is strictly smaller than the actual previous value in a and gets correctly excluded, while the real value right after it satisfies equality against the duplicate and gets correctly included.  
>   
> Observation 4: since at most one extra filler element is inserted per element of b, the final length of a never exceeds twice the length of b, satisfying the required length bound automatically.

![Each element of b either gets appended directly or gets preceded by exactly one filler duplicate, guaranteeing correct inclusion while respecting the length bound.](../images/cf-1862b-reconstruction/1786265329276-480365868.png)

*Each element of b either gets appended directly or gets preceded by exactly one filler duplicate, guaranteeing correct inclusion while respecting the length bound.*

This turns the whole problem into a single linear pass over b, appending each element directly when the chain naturally continues, and inserting a controlled duplicate filler immediately beforehand whenever the chain would otherwise break.

---

## Brute Force Solution

A more roundabout way to approach this is to try many different candidate insertion strategies and explicitly simulate the extraction rule on each candidate to check whether it reproduces b correctly, rather than directly reasoning out a construction that is guaranteed correct by design.

### Step by step algorithm

- Generate a candidate sequence a by trying different ways of inserting extra filler values between elements of b.
- Simulate the extraction rule on this candidate sequence, building the resulting sequence step by step.
- Compare the resulting sequence against the original b.
- If they match, accept this candidate. Otherwise, try a different insertion strategy.

![Searching through candidate insertion strategies and simulating extraction for each one is far more work than directly constructing a sequence known to be correct.](../images/cf-1862b-reconstruction/1786265331251-822661597.png)

*Searching through candidate insertion strategies and simulating extraction for each one is far more work than directly constructing a sequence known to be correct.*

**python**

```python
def brute_force_check(a, b):
    result = [a[0]]
    for i in range(1, len(a)):
        if a[i - 1] <= a[i]:
            result.append(a[i])
    return result == b
```

**java**

```java
static boolean bruteForceCheck(int[] a, int[] b) {
    // Simulate the extraction rule on a candidate a and compare against b.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return false;
}
```

**cpp**

```cpp
bool bruteForceCheck(vector<int>& a, vector<int>& b) {
    // Simulate the extraction rule on a candidate a and compare against b.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return false;
}
```

### Why the code is written this way

- The extraction rule is simulated directly on a candidate sequence, exactly as the problem describes it.
- The simulated result is compared element by element against the target sequence b.
- This check could be reused to validate many different candidate insertion strategies, but does not itself construct one.

---

## Analyze the Brute Force

This checking approach is correct as a verification tool, but it is not itself a construction method, and searching blindly through many different insertion strategies to find one that passes this check would be extremely wasteful, especially given that n can be as large as 200000 across all test cases.

> **Time and Space Complexity**
> 
> Time: O(n) per check, but potentially many checks needed if searching blindly for a valid insertion strategy.  
> Space: O(n) for storing each candidate.

Rather than searching for a valid construction through trial and error, a direct constructive rule, following exactly the same reasoning as this verification check but applied in reverse, immediately produces a guaranteed correct sequence without any search at all.

---

## Optimize the Solution

Build a directly, in a single linear pass over b, appending each element normally when it continues the chain, and inserting one filler duplicate immediately before it whenever it would break the chain.

- Start a with the very first element of b.
- For every subsequent element of b, compare it against the previous element of b.
- If the current element is greater than or equal to the previous one, append it directly to a.
- If the current element is strictly smaller than the previous one, append a duplicate copy of the current element first, then append the current element itself.
- Report the final constructed sequence a as the answer.

---

## Optimized Solution

### Dry run for b = [1, 7, 9, 5, 7]

Starting a with 1. Comparing 7 against 1, since 7 is greater than or equal to 1, append 7 directly, giving a = [1, 7]. Comparing 9 against 7, append 9 directly, giving a = [1, 7, 9]. Comparing 5 against 9, since 5 is smaller, insert a duplicate 5 followed by the real 5, giving a = [1, 7, 9, 5, 5]. Comparing 7 against 5, since 7 is greater than or equal to 5, append 7 directly, giving a = [1, 7, 9, 5, 5, 7]. Simulating the extraction rule on this final sequence reproduces exactly [1, 7, 9, 5, 7], matching b, with a total length of 6, within the required bound of at most 10.

### Why This Works

Whenever the current value of b continues the non decreasing chain from the previous value, appending it directly correctly triggers inclusion under the extraction rule, since the required relationship already holds. Whenever the current value is strictly smaller, the inserted duplicate is guaranteed to be strictly less than the previous actual value in a, since it exactly equals a value that is itself strictly smaller than that previous value, correctly triggering exclusion for the duplicate. The real value immediately following the duplicate is then compared only against that duplicate, and since they are exactly equal, the required relationship holds and the real value is correctly included. Since at most one filler element is ever inserted per element of b, the final length never exceeds twice the length of b.

![Comparing each element of b against the previous one determines whether to append directly or insert a filler duplicate first.](../images/cf-1862b-reconstruction/1786265333061-789697753.png)

*Comparing each element of b against the previous one determines whether to append directly or insert a filler duplicate first.*

### Code walkthrough

**python**

```python
def solve(b):
    a = [b[0]]
    for i in range(1, len(b)):
        if b[i] >= b[i - 1]:
            a.append(b[i])
        else:
            a.append(b[i])
            a.append(b[i])
    return a
```

**java**

```java
static List<Integer> solve(int[] b) {
    List<Integer> a = new ArrayList<>();
    a.add(b[0]);
    for (int i = 1; i < b.length; i++) {
        if (b[i] >= b[i - 1]) {
            a.add(b[i]);
        } else {
            a.add(b[i]);
            a.add(b[i]);
        }
    }
    return a;
}
```

**cpp**

```cpp
vector<int> solve(vector<int>& b) {
    vector<int> a;
    a.push_back(b[0]);
    for (size_t i = 1; i < b.size(); i++) {
        if (b[i] >= b[i - 1]) {
            a.push_back(b[i]);
        } else {
            a.push_back(b[i]);
            a.push_back(b[i]);
        }
    }
    return a;
}
```

---

## Further Optimization (If Possible)

Since this construction already builds a in a single linear pass, appending at most 2 elements per element of b, it already achieves the tightest possible time complexity for producing an output of this size. There is no meaningful further optimization to pursue, since the output itself must be written out in full.

> **Why There Is Only One Real Rule Here**
> 
> The single comparison against the previous element of b already fully determines whether a filler is needed. There is nothing further to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (search plus simulate check) | O(n) per check, unbounded search | O(n) | Only useful as a validator, not a practical construction method. |
| Optimized (single pass with controlled filler) | O(n) | O(n) | The expected answer, directly constructive and provably correct. |

---

## Key Takeaways

The core idea is that a single strategically placed duplicate value can simultaneously break an unwanted chain continuation and still guarantee the very next real value gets correctly included, allowing a to be built directly in one linear pass without ever needing to search or simulate.

### Common Mistakes

- Inserting the filler value in the wrong position, such as after the real value instead of before it, breaking the intended exclusion and inclusion pattern.
- Using a fixed filler value like 1 instead of a duplicate of the current value, which can fail when the current value itself equals 1.
- Forgetting that the comparison for inserting a filler should be based on strict inequality, since equal consecutive values in b should be appended directly without any filler.
- Exceeding the required length bound of twice the original length by inserting more than one filler per element.

### Edge Cases

| Case | Detail |
|---|---|
| b has length 1 | No comparisons are needed, and a is simply the single element itself. |
| b is entirely non decreasing | No fillers are ever needed, and a is identical to b. |
| b is entirely strictly decreasing | A filler is needed before every element after the first, doubling the length in the worst case. |
| b contains repeated equal consecutive values | These are appended directly without any filler, since equality satisfies the non decreasing requirement. |

### Interview Tips

This problem rewards recognizing that using an exact duplicate of the upcoming value as the filler, rather than an arbitrary small value, elegantly guarantees both correct exclusion and correct inclusion at once, without needing any special casing based on the actual values involved. Explaining this dual guarantee clearly demonstrates strong constructive problem solving skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the length bound were tighter than twice the original length, think about whether a single filler per breaking point is truly unavoidable in the worst case of a strictly decreasing sequence.  
>   
> If they say can you always avoid inserting a filler entirely, think about why a strictly decreasing pair fundamentally requires some form of chain break to prevent incorrect inclusion elsewhere.  
>   
> If they say what if the extraction rule used strict inequality instead of less than or equal to, think about how the filler and real value would then need to differ instead of being exact duplicates.

### Interview Follow up Questions

- Can you prove that the length bound of twice the original length is tight in the worst case?
- What changes if the extraction rule instead kept every a_i where the previous element is strictly less, rather than less than or equal to?
- How would you construct a sequence using the fewest possible filler insertions rather than at most one per element?
- Can you verify programmatically that a candidate constructed sequence correctly reproduces the original b?

### Pattern Connections

- Constructive sequence building problems, where a simple local rule applied in a single pass guarantees a globally correct result.
- Chain breaking problems generally, where a deliberately placed value interrupts an unwanted pattern while preserving correctness immediately afterward.
- Reverse simulation problems, where understanding a forward extraction rule directly informs how to construct a valid input that produces a given output.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(n) space, both linear in the size of the input sequence.

---

## Final Summary

- Pattern: constructive sequence building using a controlled filler element to deliberately break the non decreasing chain exactly when needed.
- Core Idea: append each element of b directly when it continues the chain, and insert a duplicate filler immediately before it otherwise, guaranteeing correct exclusion and inclusion simultaneously.
- Time: O(n) for the optimized method.
- Space: O(n) for storing the constructed sequence.
- Most Important Observation: a duplicate of the upcoming value makes an ideal filler, since it is guaranteed to be excluded by the previous real value and guaranteed to permit the real value right after it.
- Interview Difficulty: medium, a clean example of designing a provably correct construction instead of searching or simulating.
- One line memory trick: continue directly when non decreasing, otherwise duplicate first then continue.

---

# Practice in the code editor

## Problem

Tema and Vika are playing the following game.

First, Vika comes up with a sequence of positive integers a of length m and writes it down on a piece of paper. Then she takes a new piece of paper and writes down the sequence b according to the following rule:
- first, she writes down a_1;
- then, she writes down only those a_i (i > 1) for which a_{i-1} <= a_i.

Let the length of this sequence b be n. For example, from the sequence a = [4, 3, 2, 6, 3, 3], Vika obtains the sequence b = [4, 6, 3].

She then gives the piece of paper with the sequence b to Tema. He, in turn, tries to guess the sequence a. Help him find at least one sequence a that could have been originally chosen by Vika. The length m of the sequence you output must satisfy n <= m <= 2n.

The original problem accepts any valid sequence a. This judge compares your output with one fixed answer, built as follows: start with b_1, then for every i from 2 to n, if b_i < b_{i-1} first write an extra copy of b_i, and then write b_i itself. The extra copy is smaller than its predecessor, so it is dropped by Vika's rule, and the following b_i is kept because it is equal to the copy.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer n, the length of b. The second line contains n integers b_1, b_2, ..., b_n.

Output format: For each test case print two lines. The first line contains m, the length of the sequence a. The second line contains the m integers a_1, a_2, ..., a_m separated by spaces.

## Examples

**Example 1**

```
Input:  t = 6, b = [4, 6, 3], [1, 2, 3], [1, 7, 9, 5, 7], [144], [1, 1], [1, 2, 2, 1, 1]
Output: 4
4 6 3 3
3
1 2 3
6
1 7 9 5 5 7
1
144
2
1 1
6
1 2 2 1 1 1
```

b = [4, 6, 3]: 3  3) and keeps the second 3 (3 <= 3), producing [4, 6, 3].
b = [1, 2, 3] is non-decreasing, so a = b.
b = [1, 7, 9, 5, 7]: 5 < 9, so a = [1, 7, 9, 5, 5, 7] with m = 6.
b = [144] and b = [1, 1] need no changes.
b = [1, 2, 2, 1, 1]: only the drop from 2 to 1 needs an extra copy, so a = [1, 2, 2, 1, 1, 1] with m = 6.
**Example 2**

```
Input:  t = 1, b = [5,4,3,2]
Output: 7
5 4 4 3 3 2 2
```

Every element after the first is smaller than the one before it, so each of 4, 3 and 2 gets an extra copy in front of it: 5 4 4 3 3 2 2. Vika keeps a_1 and every a_i with a_(i-1) <= a_i, which gives back 5 4 3 2.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 2 * 10^5`
- `1 <= b_i <= 10^9`
- `The sum of n over all test cases does not exceed 2 * 10^5.`

## Hints

<details><summary>Hint 1</summary>

If the current value of b is at least the previous one, append it directly.

</details>

<details><summary>Hint 2</summary>

Otherwise, insert a duplicate of the current value first, then the real value.

</details>

<details><summary>Hint 3</summary>

The duplicate is always excluded, and the real value right after it is always included.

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
        vector<long long> b(n);
        for (auto &x : b) cin >> x;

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
            long[] b = new long[n];
            for (int i = 0; i < n; i++) b[i] = sc.nextLong();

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
        b = list(map(int, input().split()))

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
  const b = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
6
3
4 6 3
3
1 2 3
5
1 7 9 5 7
1
144
2
1 1
5
1 2 2 1 1
```

Expected output:

```
4
4 6 3 3
3
1 2 3
6
1 7 9 5 5 7
1
144
2
1 1
6
1 2 2 1 1 1
```

