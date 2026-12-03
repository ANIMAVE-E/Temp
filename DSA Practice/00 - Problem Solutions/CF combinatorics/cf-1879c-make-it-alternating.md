# Make It Alternating

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: combinatorics, strings, math · Category: CF combinatorics

> Finding the minimum deletions to make a binary string alternating, and counting shortest deletion sequences, using run length grouping.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1879c-make-it-alternating  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1879c-make-it-alternating

## 1. Problem Statement

We are given a binary string s. We may repeatedly delete any single character, any number of times, and we want to make the string alternating, meaning every two adjacent characters differ. We need to find the minimum number of deletions required, and separately, the number of different shortest deletion sequences that achieve this, since deleting characters in a different order counts as a different sequence, even if the final result is the same.

![We want the fewest deletions to make the string alternating, and also how many distinct shortest deletion orders exist.](../images/cf-1879c-make-it-alternating/1786228600603-560854297.png)

*We want the fewest deletions to make the string alternating, and also how many distinct shortest deletion orders exist.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum deletions to make a binary string alternating, and count the number of distinct shortest deletion sequences, modulo 998244353. |
| Input | An integer t for the number of test cases, then t lines each containing one binary string. |
| Output | For each test case, print the minimum number of deletions and the count of shortest sequences. |
| Constraints | The total length of all strings across test cases is at most 200000. |
| Requirements | Two deletion sequences are different if they differ in at least one chosen index, meaning the order of deletions matters. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Run length grouping combined with counting via multiplication and factorials. |
| Difficulty | Intermediate |
| Tags | Combinatorics, Strings, Math |
| Interview Focus | Recognizing that the longest alternating subsequence is exactly one character per maximal run of identical characters, then counting both the choices and their orderings. |

---

## 3. Understand the Problem

Group the string into maximal runs of identical consecutive characters. Since two characters from the same run are always equal, an alternating subsequence can never keep more than one character from any single run. Keeping exactly one character from every run, on the other hand, always produces a valid alternating sequence, since consecutive runs are guaranteed to differ. This means the longest possible alternating subsequence has a length equal to the number of runs, and the minimum number of deletions is the string's length minus this run count. Counting the number of ways to achieve this involves two separate choices, which character to keep within each run, and in what order to perform the deletions.

> **A Simple Way to Picture This**
> 
> Picture grouping the string into colored blocks, where each block is a run of matching characters. To make the string alternating with the fewest cuts, keep exactly one character from every block, since blocks next to each other are guaranteed to differ already. Choosing which character survives in each block, and in what order the rest get removed, together determine how many distinct ways there are to do this.

---

## 4. Understand with Examples

### Example: 10010

This string splits into the runs 1, 00, 1, and 0, four runs in total. Since the string has 5 characters and there are 4 runs, exactly 1 deletion is needed. The only run with more than one character is 00, offering 2 choices for which of its two zeros survives, giving 2 possible kept subsequences. Since only 1 deletion happens, there is only 1 possible order for it, giving a total of 2 times 1, which is 2, matching the expected output.

![Splitting the string into runs directly reveals both the minimum deletions and the choices available within each run.](../images/cf-1879c-make-it-alternating/1786228604307-304774349.png)

*Splitting the string into runs directly reveals both the minimum deletions and the choices available within each run.*

### Example: 111

This string is a single run of length 3. The minimum deletions needed is 3 minus 1, which is 2. There are 3 choices for which single character survives from this run. Since 2 deletions happen, there are 2 factorial, which is 2, possible orders to perform them in. Multiplying gives 3 times 2, which is 6, matching the expected output.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Since two characters from the same run are always identical, at most one character can survive from each run in any alternating subsequence.  
>   
> Observation 2: Keeping exactly one character from every run always works, since neighboring runs are guaranteed to differ, giving the longest possible alternating subsequence.  
>   
> Observation 3: The number of ways to choose which specific character survives in each run is that run's length, and multiplying these across every run gives the total number of distinct valid kept subsequences.  
>   
> Observation 4: For a fixed set of deleted characters, every possible order of deleting them counts as a separate sequence of operations, contributing a factor of the deletion count factorial.

![Grouping into runs reveals both the minimum deletion count and the number of ways to choose which characters survive.](../images/cf-1879c-make-it-alternating/1786228612501-934725209.png)

*Grouping into runs reveals both the minimum deletion count and the number of ways to choose which characters survive.*

This means the whole problem reduces to a single pass to find the runs, followed by a small multiplication and a factorial computation.

---

## 6. Brute Force Solution

A much slower way to think about this is to try every possible subset of characters to keep, check which of those subsets are alternating, and find the longest ones directly.

### Step by step algorithm

- Try every possible subset of the string's characters, keeping some and discarding the rest.
- Check whether each kept subset, in its original order, forms an alternating string.
- Track the longest alternating subset found, and count how many subsets achieve that length.
- Convert the number of longest subsets into the number of ordered deletion sequences by multiplying by the deletion count factorial.

![Checking every possible subset of characters directly grows exponentially and is far too slow.](../images/cf-1879c-make-it-alternating/1786228617386-43151123.png)

*Checking every possible subset of characters directly grows exponentially and is far too slow.*

**python**

```python
import itertools

MOD = 998244353


def is_alternating(t):
    return all(t[i] != t[i + 1] for i in range(len(t) - 1))


def solve_small(s):
    n = len(s)
    best_len = -1
    best_subsets = 0

    for mask in range(1 << n):
        kept = [s[i] for i in range(n) if (mask >> i) & 1]
        if is_alternating(kept):
            if len(kept) > best_len:
                best_len = len(kept)
                best_subsets = 1
            elif len(kept) == best_len:
                best_subsets += 1

    min_deletions = n - best_len
    fact = 1
    for x in range(1, min_deletions + 1):
        fact = (fact * x) % MOD
    return min_deletions, (best_subsets * fact) % MOD


def main():
    t = int(input())
    out = []
    for _ in range(t):
        s = input().strip()
        d, w = solve_small(s)
        out.append(f"{d} {w}")
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every possible subset of kept characters is only shown
// conceptually here, since it does not scale to strings of length 200000.
public class Main {
    public static void main(String[] args) {
        // A real brute force would try every subset of characters to
        // keep, check which subsets are alternating, and find the
        // longest ones. See the optimized solution for the actual
        // working approach.
    }
}
```

**cpp**

```cpp
// Trying every possible subset of kept characters is only shown
// conceptually here, since it does not scale to strings of length 200000.
int main() {
    // A real brute force would try every subset of characters to
    // keep, check which subsets are alternating, and find the
    // longest ones. See the optimized solution for the actual
    // working approach.
    return 0;
}
```

### Why the code is written this way

- Trying every subset directly matches the problem's definition, making correctness easy to verify on tiny inputs.
- The number of subsets doubles with every additional character, making this approach infeasible very quickly.
- This cannot handle strings anywhere close to length 200000, since the number of subsets would be astronomically large.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely examines every possible subset and identifies the longest alternating ones directly.

> **Time and Space Complexity**
> 
> Time: O(2 to the power n times n), since every subset requires checking alternation across its length.  
> Space: O(n), for building each candidate subset.

With string lengths up to 200000, this exponential approach is completely impractical, since the number of subsets vastly exceeds any feasible computation.

---

## 8. Optimize the Solution

Instead of examining subsets, we directly group the string into runs, use the run count to compute the minimum deletions, and use the run lengths and a factorial to compute the number of shortest deletion sequences.

- Scan the string once to identify every maximal run of identical consecutive characters.
- Compute the minimum deletions as the string length minus the number of runs.
- Multiply together the lengths of every run to get the number of distinct valid kept subsequences.
- Multiply this by the factorial of the minimum deletions to account for every possible order of performing them, giving the final answer.

---

## 9. Optimized Solution

### Dry run for 10010

Scanning the string gives runs of lengths 1, 2, 1, and 1, for a total of 4 runs. The minimum deletions is 5 minus 4, which is 1. Multiplying the run lengths gives 1 times 2 times 1 times 1, which is 2. The factorial of 1 deletion is 1. Multiplying 2 by 1 gives 2, matching the expected output.

### Why This Works

Since keeping exactly one character per run always gives the longest possible alternating subsequence, and every combination of choices within each run gives a genuinely distinct kept subsequence, multiplying the run lengths together correctly counts every valid way to choose what to keep. Multiplying by the deletion count factorial correctly accounts for the fact that every order of deleting the same fixed set of characters counts as its own distinct sequence of operations.

![Multiplying run lengths counts the valid kept subsequences, and the deletion factorial accounts for every possible removal order.](../images/cf-1879c-make-it-alternating/1786228621879-509489185.png)

*Multiplying run lengths counts the valid kept subsequences, and the deletion factorial accounts for every possible removal order.*

### Code walkthrough

**python**

```python
MOD = 998244353


def solve_one(s):
    n = len(s)
    runs = []
    i = 0
    while i < n:
        j = i
        while j < n and s[j] == s[i]:
            j += 1
        runs.append(j - i)
        i = j

    min_deletions = n - len(runs)

    ways = 1
    for r in runs:
        ways = (ways * r) % MOD

    fact = 1
    for x in range(1, min_deletions + 1):
        fact = (fact * x) % MOD

    return min_deletions, (ways * fact) % MOD


def main():
    t = int(input())
    out = []
    for _ in range(t):
        s = input().strip()
        d, w = solve_one(s)
        out.append(f"{d} {w}")
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        final long MOD = 998244353L;
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();

        while (t-- > 0) {
            String s = sc.next();
            int n = s.length();

            List<Integer> runs = new ArrayList<>();
            int i = 0;
            while (i < n) {
                int j = i;
                while (j < n && s.charAt(j) == s.charAt(i)) j++;
                runs.add(j - i);
                i = j;
            }

            int minDeletions = n - runs.size();

            long ways = 1;
            for (int r : runs) ways = (ways * r) % MOD;

            long fact = 1;
            for (int x = 1; x <= minDeletions; x++) fact = (fact * x) % MOD;

            sb.append(minDeletions).append(' ').append((ways * fact) % MOD).append('\n');
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;
const long long MOD = 998244353LL;

int main() {
    int t;
    cin >> t;
    string out;

    while (t--) {
        string s;
        cin >> s;
        int n = s.size();

        vector<int> runs;
        int i = 0;
        while (i < n) {
            int j = i;
            while (j < n && s[j] == s[i]) j++;
            runs.push_back(j - i);
            i = j;
        }

        int minDeletions = n - (int)runs.size();

        long long ways = 1;
        for (int r : runs) ways = (ways * r) % MOD;

        long long fact = 1;
        for (int x = 1; x <= minDeletions; x++) fact = (fact * x) % MOD;

        out += to_string(minDeletions) + " " + to_string((ways * fact) % MOD) + "\n";
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already computes the answer using a single linear pass to find the runs, followed by a small constant amount of multiplication work, which is already close to the minimum possible, since every character must be examined at least once to determine the run structure. There is no meaningful algorithmic work left to remove.

> **Why There Is Nothing Left to Improve**
> 
> Every character of the string must be looked at at least once to correctly determine the runs, and the optimized method already achieves this with a single linear scan and a small amount of follow up arithmetic.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every subset of characters) | O(2 to the power n times n) | O(n) | Completely infeasible beyond the tiniest strings. |
| Optimized (run grouping with multiplication and factorial) | O(n) | O(1) extra beyond the run list | The expected answer, using a single pass and simple arithmetic. |

---

## 12. Key Takeaways

The core idea is recognizing that the longest alternating subsequence keeps exactly one character per run, which turns both the minimum deletion count and the sequence counting into simple, direct calculations.

### Common Mistakes

- Forgetting to multiply by the factorial of the deletion count, which accounts for the fact that different orders of the same deletions count as different sequences.
- Miscounting runs by not correctly grouping consecutive identical characters together.
- Applying the modulo inconsistently, forgetting to reduce intermediate products during the run length multiplication or the factorial computation.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The string is already alternating | Zero deletions are needed, and there is exactly 1 shortest sequence, the empty one. |
| The entire string is a single repeated character | Only 1 run exists, requiring the maximum possible number of deletions among strings of that length. |
| A single character string | Already trivially alternating, requiring zero deletions and exactly 1 sequence. |
| Every run has length exactly 1 | The string is already alternating, so the run length product is always 1 and no deletions are needed. |

### Interview Tips

This problem tests whether a candidate can recognize the run based structure underlying an alternating subsequence question, and whether they remember to separately account for both which characters are kept and in what order the rest are removed. Explicitly mentioning the factorial multiplier for deletion order shows careful reading of exactly what counts as a distinct sequence of operations.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid checking every subset, think about which characters can ever coexist in a valid alternating subsequence, given they come from the same run.  
> If they say why does the order of deletions matter here, think about how the problem specifically defines two sequences as different based on the chosen indices, not just the final result.  
> If they say what if the alphabet had more than two characters, think about how alternating would need to be redefined, and whether the run based reasoning would still directly apply.

### Interview Follow up Questions

- How would the solution change if the alphabet had three or more distinct characters instead of just two?
- How would you count the number of distinct final alternating strings, rather than the number of deletion sequences?
- Can you adapt this approach to handle queries that ask for the answer on a specific substring of the original string?

### Pattern Connections

- Any problem where grouping consecutive identical elements into runs reveals the true underlying structure of an optimization question.
- Counting problems that separate into an independent choice component and an independent ordering component, multiplied together.
- Alternating sequence and subsequence problems in general, where consecutive equal elements are the primary obstacle to overcome.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(1) extra space beyond storing the run lengths, using a single linear scan.

---

## 13. Final Summary

- Pattern: run length grouping combined with combinatorial counting via multiplication and factorials.
- Core Idea: the longest alternating subsequence keeps exactly one character per run, and the number of shortest deletion sequences is the product of run lengths times the deletion count factorial.
- Time: O(n) for the optimized method. O(2 to the power n times n) for the brute force method.
- Space: O(1) extra for the optimized method, O(n) for the brute force method.
- Most Important Observation: the number of ways to choose what to keep, and the number of ways to order the deletions, are two separate multiplicative factors that must both be included.
- Interview Difficulty: intermediate, a clean example of combining structural counting with an ordering factor.
- One line memory trick: one survivor per run, multiply the run lengths, then multiply by deletions factorial.

---

# Practice in the code editor

## Problem

You are given a binary string s. A binary string is a string consisting of the characters 0 and/or 1.

You can perform the following operation on s any number of times, even zero: choose an integer i such that 1 <= i <= |s|, then erase the character s_i. The index i refers to the current string at the moment of the operation, so later indices shift after every erasure.

You need to make s alternating, that is, after you perform the operations, every two adjacent characters in s should be different.

Your goal is to calculate two values:
- the minimum number of operations required to make s alternating;
- the number of different shortest sequences of operations that make s alternating, modulo 998244353.

Two sequences of operations are different if in at least one operation the chosen integer i is different in these two sequences. In particular, the order of operations matters. If s is already alternating, the minimum is 0 and there is exactly 1 shortest sequence, the empty one.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains one test case: the binary string s.

Output format: For each test case print one line with two integers separated by a space: the minimum number of operations, and the number of shortest sequences of operations modulo 998244353.

## Examples

**Example 1**

```
Input:  t = 3, s = ["10010", "111", "0101"]
Output: 1 2
2 6
0 1
```

s = 10010: erasing one of the two middle zeros (index 2 or index 3) gives 1010, so the minimum is 1 and there are 2 shortest sequences.
s = 111: two characters must be erased. The first operation can pick any of the 3 indices and the second any of the 2 remaining ones, so there are 3 * 2 = 6 sequences.
s = 0101 is already alternating: 0 operations and 1 sequence.
**Example 2**

```
Input:  t = 1, s = ["0000"]
Output: 3 24
```

Three of the four zeros must be erased. The operations can choose among 4, then 3, then 2 positions, giving 4 * 3 * 2 = 24 different sequences.

## Constraints

- `1 <= t <= 10^4`
- `1 <= |s| <= 2 * 10^5`
- `s consists only of the characters 0 and 1`
- `The total length of all strings does not exceed 2 * 10^5.`

## Hints

<details><summary>Hint 1</summary>

Group the string into maximal runs of identical characters. Keeping exactly one character per run gives the longest alternating subsequence.

</details>

<details><summary>Hint 2</summary>

Minimum deletions = string length minus the number of runs.

</details>

<details><summary>Hint 3</summary>

Number of ways = (product of every run's length) * (minimum deletions)!, since order of deletion also matters.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;
const long long MOD = 998244353LL;

int main() {
    int t;
    cin >> t;

    // Write your solution here.
    // Group into runs, deletions = n - runs, ways = product(run lengths) * deletions! mod MOD.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        final long MOD = 998244353L;
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();

        // Write your solution here.
        // Group into runs, deletions = n - runs, ways = product(run lengths) * deletions! mod MOD.
    }
}

```

**python**

```python
MOD = 998244353


def main():
    t = int(input())

    # Write your solution here.
    # Group into runs, deletions = n - runs, ways = product(run lengths) * deletions! mod MOD.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const MOD = 998244353n;
const lines = require('fs').readFileSync(0, 'utf-8').split('\n');
const t = parseInt(lines[0], 10);

// Write your solution here.
// Group into runs, deletions = n - runs, ways = product(run lengths) * deletions! mod MOD.

```

## Sample test cases

**Test 1**

Input:

```
3
10010
111
0101
```

Expected output:

```
1 2
2 6
0 1
```

