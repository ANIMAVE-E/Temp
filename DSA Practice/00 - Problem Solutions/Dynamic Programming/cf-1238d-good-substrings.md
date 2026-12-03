# AB-string

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: strings, dynamic-programming, run-length-encoding · Category: Dynamic Programming

> Count how many substrings of a binary string are good, where every letter belongs to an internal palindrome of length greater than 1, using run length encoding to count the narrow family of bad substrings.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1238d-good-substrings  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1238d-good-substrings

## Problem Statement

A string is called good if every single letter in it belongs to at least 1 palindrome substring of length greater than 1 contained within it. Given a string made only of the letters A and B, count how many of its substrings are good.

![A substring fails to be good exactly when it takes the specific shape of a long run of 1 repeated letter followed or preceded by a single different letter.](../images/cf-1238d-good-substrings/1786306983624-382960048.png)

*A substring fails to be good exactly when it takes the specific shape of a long run of 1 repeated letter followed or preceded by a single different letter.*

| Field | Detail |
|---|---|
| Problem Summary | Count how many substrings of a binary string have every letter belonging to some internal palindrome of length greater than 1. |
| Input | The string length, followed by the string itself, made only of A and B. |
| Output | A single integer, the count of good substrings. |
| Constraints | String length up to 300000. |
| Requirements | A palindrome must have length strictly greater than 1 to count, and every letter of the substring must belong to at least 1 such palindrome. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Run length encoding combined with counting the small, specific family of substrings that fail to be good, then subtracting this count from the total number of substrings. |
| Difficulty | Advanced |
| Tags | Strings, Dynamic Programming, Run Length Encoding |
| Interview Focus | Recognizing that with only 2 possible letters, the substrings that fail to be good follow an extremely specific, narrow shape, a long run of 1 repeated letter with exactly 1 different letter stuck at either end, allowing the count of bad substrings to be computed directly from the string's run length structure. |

---

## Understand the Problem

With only 2 possible letters available, a substring fails to be good exactly when it consists of a run of 1 repeated letter together with exactly 1 single occurrence of the other letter stuck at either the very beginning or the very end, and nowhere else. Every other possible substring shape, using only 2 letters, always manages to have every letter covered by some internal palindrome. This means counting bad substrings reduces to examining the boundaries between consecutive runs of identical letters in the string, since every bad substring is built from a chunk of 1 run combined with a controlled amount of the very next run.

> **A Simple Way to Picture This**
> 
> Picture a string as a sequence of solid colored blocks, where each block is a run of the same repeated letter. A substring fails to qualify only when it grabs some amount from 1 block plus exactly a single stray brick from the very next block, and nothing more complicated than that ever causes a failure with just 2 available colors.

---

## Understand with Examples

### Example: string AABBB

This string breaks into 2 runs, a run of 2 A characters followed by a run of 3 B characters. Every bad substring here is built from some suffix of the A run combined with exactly the first character of the B run, giving exactly 2 plus 3 minus 1, which is 4 bad substrings. Since the total number of substrings of length at least 2 is 10, subtracting the 4 bad ones leaves exactly 6 good substrings, matching the expected output.

![The boundary between the run of A characters and the run of B characters is the only place bad substrings can form in this example.](../images/cf-1238d-good-substrings/1786306985629-635144097.png)

*The boundary between the run of A characters and the run of B characters is the only place bad substrings can form in this example.*

### Example: string AAA

This string forms a single run of 3 identical A characters, with no boundary between different letters anywhere at all. Since bad substrings can only ever form right at a boundary between 2 different runs, and no such boundary exists here, there are 0 bad substrings. With a total of 3 substrings of length at least 2, all 3 turn out to be good, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: with only 2 possible letters, a substring fails to be good exactly when it takes the very specific shape of a repeated run of 1 letter with exactly 1 stray occurrence of the other letter stuck at 1 end.  
>   
> Observation 2: breaking the original string into its maximal runs of identical letters reveals every place a bad substring could possibly form, since bad substrings always straddle exactly 1 boundary between 2 consecutive runs.  
>   
> Observation 3: for any 2 consecutive runs of lengths L and R, the number of bad substrings straddling that specific boundary is exactly L plus R minus 1, accounting carefully for the shortest possible bad substring being counted only once.  
>   
> Observation 4: summing this count across every boundary between consecutive runs, then subtracting the total from the overall count of substrings with length at least 2, directly gives the final count of good substrings.

![Summing the bad substring count across every boundary between consecutive runs, then subtracting from the total substring count, directly gives the answer.](../images/cf-1238d-good-substrings/1786306987253-482033505.png)

*Summing the bad substring count across every boundary between consecutive runs, then subtracting from the total substring count, directly gives the answer.*

This turns the whole problem into a run length encoding pass over the string, followed by a simple summation across consecutive run boundaries and a final subtraction from the total substring count.

---

## Brute Force Solution

A more roundabout way to solve this is to directly check every single possible substring of the original string, testing whether every letter within it belongs to some internal palindrome of length greater than 1, by examining every possible smaller substring within it for the palindrome property.

### Step by step algorithm

- For every possible substring of the original string, initialize every one of its letters as not yet covered by any palindrome.
- For every possible smaller substring within this substring, check whether it is a palindrome of length greater than 1.
- Whenever such a palindrome is found, mark every letter within it as covered.
- After checking every possible smaller substring, count this larger substring as good only if every single one of its letters ended up covered.

![Directly checking every possible substring for full palindrome coverage works correctly but examines an enormous number of nested substring combinations.](../images/cf-1238d-good-substrings/1786306988816-615295187.png)

*Directly checking every possible substring for full palindrome coverage works correctly but examines an enormous number of nested substring combinations.*

**python**

```python
def brute_force(n, s):
    def is_palindrome(t):
        return t == t[::-1]

    def is_good(t):
        m = len(t)
        covered = [False] * m
        for i in range(m):
            for j in range(i + 1, m):
                if is_palindrome(t[i:j + 1]):
                    for k in range(i, j + 1):
                        covered[k] = True
        return all(covered)

    count = 0
    for i in range(n):
        for j in range(i + 1, n):
            if is_good(s[i:j + 1]):
                count += 1
    return count
```

**java**

```java
static long bruteForce(int n, String s) {
    // Directly check every substring for full palindrome coverage
    // by testing every possible nested palindrome within it.
    // Omitted here for brevity, mirrors the exhaustive check above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(int n, string s) {
    // Directly check every substring for full palindrome coverage
    // by testing every possible nested palindrome within it.
    // Omitted here for brevity, mirrors the exhaustive check above.
    return 0;
}
```

### Why the code is written this way

- Every possible substring of the original string is directly considered as a candidate to check.
- Within each candidate, every possible nested smaller substring is checked for the palindrome property, marking covered letters as found.
- A candidate is only counted as good once every single one of its letters has been marked covered by some internal palindrome.

---

## Analyze the Brute Force

This method is correct but extremely slow, since checking every possible substring, and within each one examining every possible nested smaller substring for the palindrome property, costs time that grows with roughly the 4th power of the string length, completely infeasible for strings approaching this problem's largest allowed length.

> **Time and Space Complexity**
> 
> Time: O(n to the 4th power) in the worst case, entirely impractical at this problem's scale.  
> Space: O(n) for tracking coverage within each candidate substring.

The repeated nested checking across every possible substring combination is the clear bottleneck, and recognizing the extremely narrow, specific shape of the bad substrings allows the entire problem to reduce to a simple run length based counting formula instead.

---

## Optimize the Solution

Break the string into its maximal runs of identical letters, sum the bad substring count across every boundary between consecutive runs using a simple formula, then subtract this total from the overall count of substrings with length at least 2.

- Scan through the string once, recording the length of every maximal run of identical consecutive letters.
- For every pair of consecutive runs, add their combined lengths minus 1 to a running total of bad substrings.
- Compute the total number of substrings with length at least 2 using the standard formula for the given string length.
- Subtract the total bad substring count from this overall total to get the final count of good substrings.

---

## Optimized Solution

### Dry run for string AAABABB

Breaking this string into runs gives lengths 3, 1, 1, and 2, corresponding to the letters A, B, A, and B in sequence. Summing the bad substring count across each consecutive boundary gives 3 plus 1 minus 1 for the first boundary, 1 plus 1 minus 1 for the second boundary, and 1 plus 2 minus 1 for the third boundary, totaling 3 plus 1 plus 2, which is 6 bad substrings. With a total of 21 substrings of length at least 2 for this string, subtracting the 6 bad ones leaves exactly 15 good substrings, matching the expected output.

### Why This Works

Since a substring using only 2 letters fails to be good exclusively when it takes the shape of a single run combined with exactly 1 stray character from an adjacent run, every bad substring corresponds to a specific choice of how much of 1 run to include, paired with the single boundary character from the very next run. Counting these combinations directly at each run boundary, while carefully avoiding double counting the shortest possible bad substring shared between adjacent counting directions, correctly and completely accounts for every bad substring in the entire string, making the final subtraction from the total substring count exactly correct.

![Every bad substring corresponds to a specific run boundary, making a direct run length based counting formula both correct and efficient.](../images/cf-1238d-good-substrings/1786306990397-103078051.png)

*Every bad substring corresponds to a specific run boundary, making a direct run length based counting formula both correct and efficient.*

### Code walkthrough

**python**

```python
def solve(n, s):
    runs = []
    i = 0
    while i < n:
        j = i
        while j < n and s[j] == s[i]:
            j += 1
        runs.append(j - i)
        i = j

    bad = 0
    for t in range(len(runs) - 1):
        bad += runs[t] + runs[t + 1] - 1

    total = n * (n - 1) // 2
    return total - bad
```

**java**

```java
static long solve(int n, String s) {
    // Break the string into runs, sum bad substrings across every
    // consecutive boundary, then subtract from the total count.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
long long solve(int n, string s) {
    // Break the string into runs, sum bad substrings across every
    // consecutive boundary, then subtract from the total count.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since computing the run length encoding only requires a single linear pass through the string, and summing the bad substring count across every boundary only requires another linear pass through the resulting run lengths, this approach already runs in time directly proportional to the string length, matching the theoretical lower bound since every character must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the run length encoding is correctly computed, summing the bad substring count across every boundary and subtracting from the total is already the simplest possible way to arrive at the final answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every substring for full palindrome coverage) | O(n to the 4th power) | O(n) | Correct but entirely infeasible at this problem's scale. |
| Optimized (run length encoding with boundary counting) | O(n) | O(n) | The expected answer, cleanly demonstrating a run length based counting reduction. |

---

## Key Takeaways

The core idea is that with only 2 possible letters, bad substrings take an extremely narrow, specific shape tied directly to the boundaries between consecutive runs of identical letters, allowing the entire problem to reduce to a simple run length based counting formula instead of any direct palindrome checking.

### Common Mistakes

- Attempting to directly check palindrome coverage for every substring, which becomes far too slow at this problem's scale.
- Forgetting to subtract 1 when combining consecutive run lengths, leading to double counting the shortest possible bad substring at each boundary.
- Not correctly excluding single character substrings from the total count, since these can never be good regardless of the string's content.
- Missing that bad substrings can only ever form at a boundary between exactly 2 different consecutive runs, never spanning across more than 1 boundary at once.

### Edge Cases

| Case | Detail |
|---|---|
| A string made entirely of 1 single repeated letter | No boundaries exist at all, giving 0 bad substrings, and every substring of length at least 2 is automatically good. |
| A string that alternates strictly between the 2 letters throughout | Every consecutive pair forms a boundary, contributing significantly to the bad substring count. |
| A string of length exactly 2 | Correctly handled by the same boundary formula, since a 2 character string with differing letters is itself exactly 1 bad substring. |
| A string with many short runs of length 1 throughout | Each boundary still contributes correctly according to the same simple formula, even with minimal run lengths. |

### Interview Tips

This problem rewards recognizing that a seemingly complex palindrome coverage condition collapses into an extremely narrow, specific bad substring shape once the alphabet is restricted to just 2 letters, a valuable simplification technique. Clearly explaining why bad substrings can only ever straddle exactly 1 run boundary, and why the shortest bad substring must be carefully avoided from double counting, demonstrates careful and precise combinatorial reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the alphabet had more than 2 possible letters, think about how the narrow bad substring characterization would likely no longer hold, requiring a fundamentally different approach.  
>   
> If they say can you also list the actual bad substrings found, not just count them, think about directly enumerating the valid suffix and prefix combinations at each run boundary.  
>   
> If they say what if the definition of good required covering with palindromes of some specific minimum length instead of just greater than 1, think about how the entire bad substring characterization would need to be rederived from scratch for that new definition.

### Interview Follow up Questions

- How would this problem change if the alphabet contained more than 2 possible letters instead of just A and B?
- Can you also enumerate the actual bad substrings found, not just report their total count?
- What if the definition of a good string required palindromes of some specific minimum length greater than 2, how would the approach change?
- How would you verify the correctness of the run boundary counting formula through independent reasoning or testing?

### Pattern Connections

- Run length encoding techniques generally, a powerful simplification whenever a string's structure reduces to counting consecutive identical blocks.
- Complementary counting, where counting the rare, narrowly defined failing cases and subtracting from a simple total is easier than directly counting successes.
- Palindrome substring properties in restricted alphabets, where a small alphabet size often unlocks much simpler structural characterizations.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time for both the run length encoding pass and the boundary summation pass, using O(n) space to store the run lengths.

---

## Final Summary

- Pattern: run length encoding combined with counting bad substrings at every boundary between consecutive runs.
- Core Idea: with only 2 letters, bad substrings take an extremely narrow shape tied directly to run boundaries.
- Time: O(n) for the optimized method, compared to O(n to the 4th power) for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: the shortest bad substring at each boundary must be counted exactly once, not twice.
- Interview Difficulty: advanced, requiring the specific narrow bad substring characterization for a binary alphabet.
- One line memory trick: sum consecutive run lengths minus 1 at every boundary, subtract from the total substring count.

---

# Practice in the code editor

## Problem

A string t_1 t_2 ... t_k is called good if each letter of the string belongs to at least one palindrome of length greater than 1 that is a substring of t. A palindrome is a string that reads the same backward as forward. For example A, BAB, ABBA and BAABBBAAB are palindromes, while AB, ABBBAA and BBBA are not.

Examples of good strings:
- AABBB: letters t_1, t_2 belong to the palindrome t_1..t_2 and letters t_3, t_4, t_5 belong to the palindrome t_3..t_5.
- ABAA: letters t_1, t_2, t_3 belong to the palindrome t_1..t_3 and letter t_4 belongs to the palindrome t_3..t_4.
- AAAAA: all letters belong to the palindrome t_1..t_5.

You are given a string s of length n consisting only of the letters A and B. Calculate the number of good substrings of s. Substrings at different positions are counted separately.

Input format: The first line contains an integer n. The second line contains the string s.

Output format: Print a single integer, the number of good substrings of s.

## Examples

**Example 1**

```
Input:  n = 5, s = "AABBB"
Output: 6
```

The good substrings are s_1..s_2 (AA), s_1..s_4 (AABB), s_1..s_5 (AABBB), s_3..s_4 (BB), s_3..s_5 (BBB) and s_4..s_5 (BB). For example ABBB is not good, because its A is not inside any palindrome of length at least 2.
**Example 2**

```
Input:  n = 3, s = "AAA"
Output: 3
```

The good substrings are s_1..s_2, s_2..s_3 and s_1..s_3. Single letters are never good, because a palindrome of length greater than 1 does not fit.

## Constraints

- `1 <= n <= 3 * 10^5`
- `s consists only of the letters A and B`

## Hints

<details><summary>Hint 1</summary>

With only 2 letters, bad substrings have a very narrow shape: one run plus a single stray character at either end.

</details>

<details><summary>Hint 2</summary>

Break the string into run lengths.

</details>

<details><summary>Hint 3</summary>

Sum runs[t] + runs[t+1] - 1 across every consecutive boundary for the bad count.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    string s;
    cin >> s;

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
        String s = sc.next();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    s = input().strip()

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const s = lines[1];

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5
AABBB
```

Expected output:

```
6
```
**Test 2**

Input:

```
3
AAA
```

Expected output:

```
3
```

