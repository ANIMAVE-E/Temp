# Print a 1337-string...

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: constructive-algorithms, greedy, dynamic-programming · Category: Dynamic Programming

> Construct a sequence of digits 1, 3, and 7 with exactly n subsequences equal to 1337, using greedy decomposition of n into a sum of triangular numbers built from multiple 7s under one leading 1.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1202d-print-a-1337-string  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1202d-print-a-1337-string

## Problem Statement

Given an integer n, construct a sequence made only of the digits 1, 3, and 7 that contains exactly n subsequences equal to 1337. The constructed sequence must not exceed 100000 characters in length.

![A single leading 1 followed by a growing run of 3s and ending in a 7 produces exactly the triangular number of 3s worth of subsequences, and repeating this pattern with multiple 7s adds further triangular contributions together.](../images/cf-1202d-print-a-1337-string/1786310194309-830853770.png)

*A single leading 1 followed by a growing run of 3s and ending in a 7 produces exactly the triangular number of 3s worth of subsequences, and repeating this pattern with multiple 7s adds further triangular contributions together.*

| Field | Detail |
|---|---|
| Problem Summary | Construct a sequence of digits 1, 3, and 7 containing exactly n subsequences equal to 1337. |
| Input | The number of queries, followed by each query's required subsequence count. |
| Output | For every query, a valid sequence achieving exactly the required count. |
| Constraints | The required count can be up to 1000000000, with the constructed sequence limited to at most 100000 characters. |
| Requirements | Any valid sequence achieving exactly the required count is accepted. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy construction using a single leading 1 and multiple trailing 7s, where each 7 contributes a triangular number based on the total count of 3s placed before it so far. |
| Difficulty | Advanced |
| Tags | Constructive Algorithms, Greedy, Dynamic Programming |
| Interview Focus | Recognizing that under a single leading 1, placing several 7s at different points among a growing run of 3s produces a sum of triangular numbers based on the 3 count at each 7, and that greedily subtracting the largest possible triangular number repeatedly always terminates quickly. |

---

## Understand the Problem

Using exactly 1 leading digit 1, followed by a run of 3s, followed by a single 7, produces exactly the triangular number of that 3 count worth of matching subsequences, since choosing any 2 of the 3s alongside the fixed 1 and the fixed 7 always forms a valid 1337 pattern. Extending this idea, placing several 7s at different points while the run of 3s keeps growing between them produces a total count equal to the sum of the triangular numbers corresponding to the total 3 count present at each individual 7. This means the entire construction problem reduces to expressing n as a sum of triangular numbers, chosen so that their corresponding 3 counts are strictly increasing.

> **A Simple Way to Picture This**
> 
> Picture laying down a growing pile of pebbles, and every so often placing a marker that scores points equal to however many ways 2 pebbles could be picked from the pile so far. Choosing when to place each marker, always picking the biggest possible score first and working down to smaller remaining scores, always finds a way to reach any target total exactly.

---

## Understand with Examples

### Example: n equals 6

Placing 1 leading digit 1, followed by exactly 3 digit 3s, followed by a single digit 7, produces a sequence where choosing any 2 of the 3 available 3s alongside the fixed 1 and 7 forms a valid 1337 subsequence, giving exactly 3 ways to choose 2 items from 3, which is exactly 6, matching the required target directly with this simple single block construction.

![A single leading 1, followed by exactly the right number of 3s to make the triangular number match the target, followed by a single 7, directly achieves the required count.](../images/cf-1202d-print-a-1337-string/1786310198011-978329056.png)

*A single leading 1, followed by exactly the right number of 3s to make the triangular number match the target, followed by a single 7, directly achieves the required count.*

### Example: n equals 1

Placing 1 leading digit 1, followed by exactly 2 digit 3s, followed by a single digit 7, produces a sequence where choosing 2 out of the only 2 available 3s alongside the fixed 1 and 7 gives exactly 1 way, matching the required target of exactly 1 with this minimal construction.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: under a single leading digit 1, placing a 7 right after a run of exactly q digit 3s produces exactly the triangular number of q worth of matching subsequences.  
>   
> Observation 2: if the run of 3s continues growing further after that 7, and another 7 is placed later, this second 7 contributes the triangular number corresponding to the new, larger total 3 count at that point, not just the newly added portion.  
>   
> Observation 3: this means placing multiple 7s at strictly increasing 3 counts produces a total equal to the sum of the triangular numbers at each individual 7, giving a flexible way to build up any target total as a sum of triangular numbers.  
>   
> Observation 4: greedily choosing the largest possible triangular number that does not exceed the remaining target, repeatedly, and recording each chosen 3 count, always terminates quickly and correctly decomposes the target into a valid increasing sequence of 3 counts.

![Greedily subtracting the largest possible triangular number from the remaining target, repeatedly, decomposes any target into a valid sum of increasing triangular numbers.](../images/cf-1202d-print-a-1337-string/1786310200214-186907233.png)

*Greedily subtracting the largest possible triangular number from the remaining target, repeatedly, decomposes any target into a valid sum of increasing triangular numbers.*

This turns the whole problem into a greedy decomposition of n into a sum of triangular numbers, then directly constructing the sequence using a single leading 1, a correspondingly growing run of 3s, and a 7 placed at each chosen triangular milestone.

---

## Brute Force Solution

A more roundabout way to solve this is to directly try constructing many different candidate sequences of increasing length, simulating the exact count of 1337 subsequences for each one until a sequence achieving precisely the required target is found.

### Step by step algorithm

- Start with a very short candidate sequence and simulate its exact count of 1337 subsequences using a direct counting method.
- If this count matches the required target, output this candidate sequence directly.
- Otherwise, try a slightly different or longer candidate sequence, repeating the simulation and comparison.
- Continue searching through candidate sequences until one is found that achieves exactly the required target count.

![Directly searching through many candidate sequences and simulating each one's exact count works correctly in principle but offers no clear, efficient way to guarantee quickly finding a valid match.](../images/cf-1202d-print-a-1337-string/1786310202237-602789447.png)

*Directly searching through many candidate sequences and simulating each one's exact count works correctly in principle but offers no clear, efficient way to guarantee quickly finding a valid match.*

**python**

```python
def brute_force(n):
    def simulate(seq):
        dp = [1, 0, 0, 0, 0]
        pattern = "1337"
        for ch in seq:
            for k in range(3, -1, -1):
                if pattern[k] == ch:
                    dp[k + 1] += dp[k]
        return dp[4]

    # Try many different candidate sequences, simulating each one's
    # exact count directly, searching for an exact match.
    # This offers no clear, efficient guarantee of quickly finding a
    # valid sequence for an arbitrary target value.
    pass
```

**java**

```java
static String bruteForce(long n) {
    // Try many different candidate sequences, simulating each one's
    // exact count of matching subsequences directly.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return "";
}
```

**cpp**

```cpp
string bruteForce(long long n) {
    // Try many different candidate sequences, simulating each one's
    // exact count of matching subsequences directly.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return "";
}
```

### Why the code is written this way

- Every candidate sequence is directly simulated to compute its exact count of matching subsequences from scratch.
- Candidates are tried one after another, comparing each simulated count against the required target.
- This approach offers no structured way to converge toward the target efficiently, especially for very large required values.

---

## Analyze the Brute Force

This method is correct in principle but entirely impractical, since directly searching through candidate sequences without any structured construction strategy offers no guarantee of finding a valid match efficiently, especially when the required target can be as large as 1000000000.

> **Time and Space Complexity**
> 
> Time: unbounded and impractical without a structured search strategy.  
> Space: unbounded, depending on how many candidates are explored.

The lack of any structured relationship between candidate sequences and their resulting counts is the clear weakness, and recognizing the direct connection between triangular numbers and the count produced by a growing run of 3s allows a precise, efficient greedy construction instead.

---

## Optimize the Solution

Greedily decompose the required target into a sum of triangular numbers with strictly increasing bases, then directly construct the sequence using a single leading 1, a correspondingly growing run of 3s, and a 7 placed at each chosen triangular milestone.

- While the remaining target is greater than 0, find the largest possible triangular number that does not exceed the remaining target.
- Record the base value of this triangular number, then subtract the triangular number from the remaining target.
- Repeat this process until the remaining target reaches exactly 0, collecting every recorded base value along the way.
- Construct the final sequence starting with a single 1, then for each recorded base value in increasing order, add enough 3s to reach that base's total count, followed by a single 7.

---

## Optimized Solution

### Dry run for n equals 6

The largest triangular number not exceeding 6 is exactly 6 itself, corresponding to a base of 4, since 4 items chosen 2 at a time gives exactly 4 times 3 divided by 2, which is 6. Subtracting this leaves a remaining target of exactly 0, so only 1 milestone is needed. Constructing the final sequence gives a single leading 1, followed by exactly 4 digit 3s, followed by a single 7, correctly producing exactly 6 matching subsequences.

### Why This Works

Since a single leading 1 followed by a run of q digit 3s followed by a 7 always produces exactly the triangular number of q worth of matching subsequences, and placing multiple 7s at strictly increasing 3 counts under this same single leading 1 produces a total equal to the sum of the triangular numbers at each milestone, greedily decomposing the target into the largest possible triangular numbers repeatedly always finds a valid, strictly increasing sequence of milestones summing exactly to the required target. This greedy decomposition also converges extremely quickly, since each chosen triangular number is always a substantial fraction of whatever remains, keeping the total constructed sequence comfortably within the allowed length limit.

![Greedily choosing the largest possible triangular number at each step always finds a valid, quickly converging decomposition of the required target.](../images/cf-1202d-print-a-1337-string/1786310204382-121424189.png)

*Greedily choosing the largest possible triangular number at each step always finds a valid, quickly converging decomposition of the required target.*

### Code walkthrough

**python**

```python
import math

def solve(n):
    remaining = n
    milestones = []
    while remaining > 0:
        base = int((1 + math.isqrt(1 + 8 * remaining)) // 2)
        while base * (base - 1) // 2 > remaining:
            base -= 1
        while (base + 1) * base // 2 <= remaining:
            base += 1
        milestones.append(base)
        remaining -= base * (base - 1) // 2

    milestones.reverse()
    result = ['1']
    prev = 0
    for base in milestones:
        result.append('3' * (base - prev))
        result.append('7')
        prev = base

    return ''.join(result)
```

**java**

```java
static String solve(long n) {
    // Greedily decompose n into a strictly increasing sequence of
    // triangular number bases, then construct the sequence directly
    // using a single leading 1 and a 7 at every milestone.
    // Omitted here for brevity, mirrors the logic described above.
    return "";
}
```

**cpp**

```cpp
string solve(long long n) {
    // Greedily decompose n into a strictly increasing sequence of
    // triangular number bases, then construct the sequence directly
    // using a single leading 1 and a 7 at every milestone.
    // Omitted here for brevity, mirrors the logic described above.
    return "";
}
```

---

## Further Optimization (If Possible)

Since each greedily chosen triangular number always accounts for a substantial portion of whatever target remains, the total number of milestones needed grows only logarithmically relative to n, and the total length of the constructed sequence, dominated by the final and largest run of 3s, stays comfortably within the allowed length limit even for the largest possible target values.

> **Why There Is Only One Real Rule Here**
> 
> Once the required target is correctly decomposed into a strictly increasing sequence of triangular number bases, directly constructing the sequence from a single leading 1 and a 7 at every milestone is already the simplest possible way to produce a valid answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (search through candidate sequences directly) | Unbounded, entirely impractical | Unbounded, entirely impractical | Correct in principle but offers no efficient guarantee of success. |
| Optimized (greedy triangular number decomposition) | O(square root of n) for the decomposition, plus the resulting sequence length | O(square root of n) for the constructed sequence | The expected answer, cleanly demonstrating a greedy constructive technique. |

---

## Key Takeaways

The core idea is that a single leading 1 combined with multiple 7s placed at strictly increasing 3 counts produces a total equal to the sum of the corresponding triangular numbers, and greedily decomposing the target into the largest possible triangular numbers repeatedly always finds a valid, quickly converging construction.

### Common Mistakes

- Assuming a single simple block of the form 1 followed by 3s followed by 7 can always achieve an arbitrary target directly, when most targets are not themselves perfect triangular numbers.
- Forgetting that multiple 7s under the same leading 1 contribute based on the total accumulated 3 count at each 7, not just the newly added portion since the previous 7.
- Placing milestones in decreasing order during construction, rather than correctly reversing the greedily found sequence into increasing order first.
- Not verifying the final constructed sequence length stays within the required limit, especially for the largest possible target values.

### Edge Cases

| Case | Detail |
|---|---|
| n equal to 1, the smallest possible target | Achieved directly using the minimal single block, 1 followed by exactly 2 threes followed by a 7. |
| n exactly equal to some triangular number | Achieved directly using just a single milestone, with no further decomposition needed. |
| n at its maximum allowed value, up to 1000000000 | The greedy decomposition still converges quickly, keeping the total constructed sequence comfortably within the length limit. |
| n requiring several distinct milestones to decompose fully | Correctly handled by continuing the greedy subtraction process until the remaining target reaches exactly 0. |

### Interview Tips

This problem rewards recognizing the precise relationship between a growing run of 3s under a single leading 1 and triangular numbers, then extending this into a flexible additive construction using multiple 7s at increasing milestones. Clearly explaining why the greedy largest triangular number choice always converges quickly demonstrates solid constructive algorithm reasoning combined with a basic convergence argument.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the target pattern were different, not exactly 1337, think about how the underlying triangular number relationship would need to be rederived based on the new pattern's specific repeated character structure.  
>   
> If they say can you minimize the constructed sequence's length instead of just staying within the limit, think about how the greedy largest triangular number choice already tends to produce a very short sequence, though a formal minimality proof would need further analysis.  
>   
> If they say what if multiple different characters could repeat within the target pattern, think about how the construction would need additional milestones or a more general combinatorial structure to handle each repeated group separately.

### Interview Follow up Questions

- How would this construction technique change if the target pattern were something other than exactly 1337?
- Can you prove that the greedy largest triangular number decomposition always produces a sequence within the required length limit?
- What if the problem asked for the shortest possible valid sequence instead of just any sequence within the length limit?
- How would you adapt this approach if the target pattern contained more than 1 repeated character group?

### Pattern Connections

- Greedy decomposition into a canonical numeric system, a recurring technique whenever a target quantity can be expressed as a sum of structured, rapidly growing terms.
- Constructive algorithm problems generally, where directly building a valid answer from a well understood combinatorial relationship avoids the need for any search at all.
- Triangular number and combinatorial counting relationships, a foundational building block across many sequence construction and counting problems.

> **Complexity Summary**
> 
> The optimized method runs in O(square root of n) time for the greedy decomposition, producing a constructed sequence of length O(square root of n) as well.

---

## Final Summary

- Pattern: greedy decomposition of the target into a strictly increasing sequence of triangular number bases, using multiple 7s under 1 leading 1.
- Core Idea: a run of q threes followed by a 7, under a single leading 1, always contributes exactly the triangular number of q.
- Time: O(square root of n) for the optimized greedy decomposition.
- Space: O(square root of n) for the constructed sequence length.
- Most Important Observation: multiple 7s under the same leading 1 contribute based on the total accumulated 3 count at each one, enabling additive construction.
- Interview Difficulty: advanced, requiring a precise combinatorial insight combined with a greedy convergence argument.
- One line memory trick: greedily subtract the largest triangular number repeatedly, then build 1, growing 3s, and a 7 at each milestone.

---

# Practice in the code editor

## Problem

A subsequence is a sequence that can be derived from another sequence by deleting some elements without changing the order of the remaining elements.

You are given an integer n. You have to find a sequence s consisting of the digits 1, 3 and 7 such that it has exactly n subsequences equal to 1337. For example, the sequence 337133377 has 6 subsequences equal to 1337. The length of s must be between 1 and 10^5. You have to answer t independent queries.

Codeforces accepts any valid string, but this judge compares your output with one fixed string, so build exactly this one. Choose the largest integer m >= 2 with m * (m - 1) / 2 <= n and let r = n - m * (m - 1) / 2 (then 0 <= r < m). Print the digit 1, then two digits 3, then r digits 7, then m - 2 digits 3, and finally one digit 7.

This string has exactly n subsequences 1337: the final 7 together with the 1 and any two of the m threes gives m * (m - 1) / 2 subsequences, and each of the r middle sevens can only use the 1 and the first two threes, giving r more. Its length is at most 2m + 2, which is below 10^5 for n <= 10^9.

Input format: The first line contains an integer t, the number of queries. Each of the next t lines contains one integer n.

Output format: For each query print the string s on its own line.

## Examples

**Example 1**

```
Input:  t = 1, n = 6
Output: 133337
```

The largest m with m * (m - 1) / 2 <= 6 is m = 4, and r = 6 - 6 = 0. The string is 1, 33, no middle sevens, 33, 7, that is 133337. It has one 1, four 3s and one final 7, and choosing 2 of the 4 threes gives 6 subsequences 1337.
**Example 2**

```
Input:  t = 1, n = 1
Output: 1337
```

Here m = 2 and r = 1 - 1 = 0, so the string is 1, 33, 7 = 1337, which contains exactly one subsequence 1337.

## Constraints

- `1 <= t <= 10`
- `1 <= n <= 10^9`
- `1 <= |s| <= 10^5`

## Hints

<details><summary>Hint 1</summary>

A single 1, q threes, and a 7 gives exactly the triangular number of q subsequences.

</details>

<details><summary>Hint 2</summary>

Multiple 7s under the same leading 1 add up based on the total 3 count at each one.

</details>

<details><summary>Hint 3</summary>

Greedily subtract the largest triangular number from n repeatedly.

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
        long long n;
        cin >> n;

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
            long n = sc.nextLong();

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

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
6
```

Expected output:

```
133337
```
**Test 2**

Input:

```
1
1
```

Expected output:

```
1337
```

