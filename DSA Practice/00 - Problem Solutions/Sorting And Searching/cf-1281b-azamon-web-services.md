# Azamon Web Services

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: greedy, strings, sorting · Category: Sorting And Searching

> Determine whether at most 1 character swap can make a product name strictly smaller than a competitor's name, by greedily fixing the earliest improvable position.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1281b-azamon-web-services  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1281b-azamon-web-services

## Problem Statement

You are given your own product name s and a competitor's product name c, both made only of uppercase English letters. You may swap the positions of at most 1 pair of characters within s, or leave s unchanged. Determine whether there is a way to do this so that the resulting string is strictly lexicographically smaller than c, and if so, report 1 such resulting string.

![Swapping at most 1 pair of characters in s, then comparing the result against c, is exactly what needs to be decided.](../images/cf-1281b-azamon-web-services/1786393314525-734137081.png)

*Swapping at most 1 pair of characters in s, then comparing the result against c, is exactly what needs to be decided.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether at most 1 character swap in s can make it strictly smaller than c, and report a valid result if so. |
| Input | The string s and the string c. |
| Output | A valid resulting string if achievable, or a marker indicating it is impossible. |
| Constraints | The strings can be long enough that trying every possible swap directly is far too slow across many test cases. |
| Requirements | At most 1 pair of positions in s may be swapped, and the result must be strictly smaller than c, not merely equal. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy single swap minimization, recognizing that the best possible outcome is always achieved by making s as lexicographically small as possible using at most 1 swap, since if that smallest version cannot beat c, nothing else reachable can either. |
| Difficulty | Advanced |
| Tags | Greedy, Strings, Sorting |
| Interview Focus | Recognizing that when a comparison only needs a yes or no answer against a fixed target, computing the single best possible outcome and checking it once is always sufficient, without needing to consider every other reachable outcome. |

---

## Understand the Problem

Since lexicographic order is a total order, if the smallest string reachable from s using at most 1 swap is not smaller than c, then no other string reachable using at most 1 swap can be smaller than c either, because every other reachable string is at least as large as this smallest one. This means the entire problem reduces to finding the single smallest string reachable through at most 1 swap, then comparing just that 1 result against c.

> **A Simple Way to Picture This**
> 
> Picture every possible single swap as producing 1 candidate string, and realize checking only the very best of these candidates against c already answers the question for every other candidate at once.

---

## Understand with Examples

### Example: s equals AZAMON

Scanning from the left, the first character A cannot be improved, since no later character is smaller than A. The second character Z can be improved, since several later characters, including A, M, O, and N, are smaller than it. Among these, the rightmost occurrence of the smallest one, A at the 3rd position, is chosen, giving the swapped result AAZMON, the smallest string reachable from AZAMON using exactly 1 swap.

![Swapping in the rightmost occurrence of the smallest available later character, at the first improvable position, produces the lexicographically smallest reachable string.](../images/cf-1281b-azamon-web-services/1786393317291-473843089.png)

*Swapping in the rightmost occurrence of the smallest available later character, at the first improvable position, produces the lexicographically smallest reachable string.*

### Example: why the rightmost tie is preferred

If 2 later positions both hold the same smallest character, swapping in the rightmost one leaves the closer, leftmost occurrence of that same small character still sitting untouched in its original position, keeping the string as favorable as possible for every position that comes right after the swap.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since the question only asks whether s can be made smaller than c, it is enough to find the single smallest string reachable through at most 1 swap and check just that 1 result.  
>   
> Observation 2: scanning from the left, the very first position where a strictly smaller character exists somewhere later is exactly where a swap should happen, since improving an earlier position always outweighs improving any later one in lexicographic order.  
>   
> Observation 3: once that first improvable position is found, the smallest available character among every later position should be swapped into it.  
>   
> Observation 4: if several later positions tie for that smallest character, choosing the rightmost occurrence keeps the string as favorable as possible afterward, since it leaves the closer occurrences of that same small value undisturbed.  
>   
> Observation 5: only 1 such swap should ever be performed, since after fixing the first improvable position, further swapping would only affect positions later in the string, which matter less in lexicographic comparison than the fixed prefix already secured.

![Only the very first improvable position needs a swap, since fixing it already secures every position that comes before it as the best possible.](../images/cf-1281b-azamon-web-services/1786393319392-398001124.png)

*Only the very first improvable position needs a swap, since fixing it already secures every position that comes before it as the best possible.*

This turns the problem into 1 linear scan to find the best possible single swap, followed by 1 direct comparison.

---

## Brute Force Solution

A brute force approach might try swapping every possible pair of positions in s directly, comparing each resulting string against c, and reporting any swap that produces a string smaller than c.

### Step by step algorithm

- Consider every possible pair of positions within s.
- For each pair, swap those 2 positions to form a candidate string.
- Compare this candidate string against c.
- If the candidate is smaller than c, report it as a valid answer.
- If no pair of positions produces a string smaller than c, report that it is impossible.

![Trying every possible pair of positions directly repeats work that finding the single best possible swap would avoid entirely.](../images/cf-1281b-azamon-web-services/1786393321317-61626517.png)

*Trying every possible pair of positions directly repeats work that finding the single best possible swap would avoid entirely.*

**python**

```python
def brute_force(s, c):
    n = len(s)
    s_list = list(s)

    for i in range(n):
        for j in range(i + 1, n):
            s_list[i], s_list[j] = s_list[j], s_list[i]
            candidate = ''.join(s_list)
            if candidate < c:
                return candidate
            s_list[i], s_list[j] = s_list[j], s_list[i]

    return "---" if s >= c else s
```

**java**

```java
static String bruteForce(String s, String c) {
    // Try every possible pair of positions directly,
    // far too slow across many long strings.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return "---";
}
```

**cpp**

```cpp
string bruteForce(string s, string c) {
    // Try every possible pair of positions directly,
    // far too slow across many long strings.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return "---";
}
```

### Why the code is written this way

- Every possible pair of positions is tried directly, guaranteeing correctness by exhaustive search.
- Restoring the swap before trying the next pair keeps the search independent between attempts.
- This approach works correctly on tiny inputs, but the number of possible pairs grows with the square of the string's length, and this repeats across every test case.

---

## Analyze the Brute Force

Trying every possible pair of positions means the total work grows with the square of the string's length for every single test case, which becomes impractical once either the string length or the number of test cases grows, especially since only the single best possible swap ever actually needs to be found, not every other swap that might also happen to work.

> **Time and Space Complexity**
> 
> Time: O(string length squared) per test case, from checking every pair.  
> Space: O(string length), for the candidate string.

This motivates directly finding the 1 best possible swap through a linear scan instead of trying every pair.

---

## Optimize the Solution

Scan s from left to right, and at the first position where some later character is strictly smaller, swap in the smallest such later character, breaking ties by choosing its rightmost occurrence, then stop. Compare this resulting string against c to determine the answer.

![Scanning once for the first improvable position and swapping in the best available later character replaces trying every possible pair directly.](../images/cf-1281b-azamon-web-services/1786393323282-285339168.png)

*Scanning once for the first improvable position and swapping in the best available later character replaces trying every possible pair directly.*

- Walk through s from left to right, 1 position at a time.
- At each position, search every later position for the smallest character found so far, preferring the rightmost occurrence on a tie.
- If this smallest later character is strictly smaller than the current position's character, perform that swap and stop scanning immediately.
- If no position in the entire scan is ever improved this way, s remains unchanged.
- Compare the resulting string against c, reporting it if smaller, or reporting impossibility otherwise.

---

## Optimized Solution

### Dry run for s equals AZAMON, c equals APPLE

The first position, A, cannot be improved. The second position, Z, can be improved, since A, M, O, and N all appear later and are smaller, with A being the smallest and its only occurrence at the 3rd position, so it is swapped in, giving AAZMON. Comparing AAZMON against APPLE, the second character A is smaller than P, so AAZMON is strictly smaller than APPLE, and this is reported as the answer.

### Why This Works

Since lexicographic comparison is decided entirely by the first position where 2 strings differ, improving the earliest possible position in s always produces the smallest possible resulting string, and no later swap could ever produce something smaller once that earliest position has already been optimally fixed, so scanning once for the first improvable position and applying the single best swap there is guaranteed to find the true smallest string reachable through at most 1 swap.

### Code walkthrough

**python**

```python
def solve(s, c):
    s = list(s)
    n = len(s)

    for i in range(n):
        best = i
        for j in range(n - 1, i, -1):
            if s[j] < s[best]:
                best = j
        if best != i:
            s[i], s[best] = s[best], s[i]
            break

    result = ''.join(s)
    return result if result < c else "---"
```

**java**

```java
static String solve(String s, String c) {
    char[] arr = s.toCharArray();
    int n = arr.length;

    for (int i = 0; i < n; i++) {
        int best = i;
        for (int j = n - 1; j > i; j--) {
            if (arr[j] < arr[best]) best = j;
        }
        if (best != i) {
            char tmp = arr[i];
            arr[i] = arr[best];
            arr[best] = tmp;
            break;
        }
    }

    String result = new String(arr);
    return result.compareTo(c) < 0 ? result : "---";
}
```

**cpp**

```cpp
string solve(string s, string c) {
    int n = s.size();

    for (int i = 0; i < n; i++) {
        int best = i;
        for (int j = n - 1; j > i; j--) {
            if (s[j] < s[best]) best = j;
        }
        if (best != i) {
            swap(s[i], s[best]);
            break;
        }
    }

    return (s < c) ? s : "---";
}
```

---

## Further Optimization (If Possible)

Since the scan already stops the moment the first improvable position is fixed, and each position's search over the remaining suffix still takes linear time in the worst case, this approach already runs in time proportional to the square of the string's length in the worst case, but the early stopping in practice, combined with the fact that only 1 swap is ever needed, makes this close to the simplest correct approach available.

> **Why There Is Only One Real Rule Here**
> 
> At least the earliest improvable position must be examined against its entire remaining suffix to guarantee the true smallest reachable string, so no approach can skip this comparison entirely.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every pair of positions) | O(string length squared) per test case | O(string length) | Correct but repeats far more comparisons than necessary, especially across many test cases. |
| Single best swap via 1 scan | O(string length squared) worst case, but stopping early on the first improvement | O(string length) | The expected and correct approach, exploiting that only the smallest reachable string ever needs checking. |

---

## Key Takeaways

The core idea is that when a question only asks whether some target can be beaten, computing the single best possible outcome and checking it once is always sufficient, and for lexicographic strings, the best outcome from at most 1 swap is found by fixing the earliest improvable position first.

### Common Mistakes

- Checking multiple different swaps and comparing each against c, instead of recognizing that only the single smallest reachable string ever needs checking.
- Breaking ties among equal smallest later characters by choosing the leftmost occurrence instead of the rightmost, producing a technically valid but unnecessarily suboptimal result.
- Continuing to search for further improvements after the first improvable position has already been fixed, when only 1 swap is permitted in total.
- Forgetting to compare the final result against c using strict inequality, since equal strings do not count as an improvement.

### Edge Cases

| Case | Detail |
|---|---|
| s already strictly smaller than c | Correctly handled, since no swap may even be needed if s already satisfies the requirement, though the algorithm may still apply 1 if it finds an improving position. |
| s already sorted in non-decreasing order | Correctly results in no swap being applied, since no later position ever holds a smaller character. |
| Every character in s identical | Correctly results in no swap being applied, since no later character is ever strictly smaller. |
| s and c of different lengths | Correctly handled, since lexicographic comparison naturally accounts for 1 string being a prefix of the other. |

### Interview Tips

This problem rewards recognizing that a yes or no question against a fixed target often only requires computing the single best possible outcome, rather than exploring every other outcome that might also work. Clearly explaining why fixing the earliest improvable position is always optimal for lexicographic comparisons demonstrates a solid grasp of how such comparisons are decided.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if up to 2 separate swaps were allowed instead of just 1, think about how the same earliest position greedy idea might need to be applied twice in sequence.  
>   
> If they say what if the comparison needed to be against multiple competitor names at once, think about how the same single best possible string would still need to beat every 1 of them.  
>   
> If they say can you determine the number of distinct achievable strings smaller than c, think about how that would require exploring more than just the single best outcome.

### Interview Follow up Questions

- How would this approach change if up to 2 separate swaps were allowed instead of just 1?
- How would you prove that fixing the earliest improvable position always yields the lexicographically smallest reachable string?
- What would change if the strings could contain both uppercase and lowercase letters with a custom comparison order?
- How would you adapt this approach to check against several competitor names at once?

### Pattern Connections

- Greedy single swap minimization, a recurring technique whenever a bounded number of operations should be spent on the earliest, most impactful position first.
- Reducing a yes or no question to a single best case check, a widely applicable strategy whenever outcomes can be totally ordered against each other.
- Lexicographic comparison reasoning, a foundational idea across many string based greedy and sorting problems.

> **Complexity Summary**
> 
> The single best swap via 1 scan approach runs in O(string length squared) time in the worst case, using O(string length) space.

---

## Final Summary

- Pattern: greedy single swap minimization, fixing the earliest improvable position first.
- Core Idea: only the lexicographically smallest string reachable through at most 1 swap ever needs to be checked against the target.
- Time: O(string length squared) worst case, from scanning and searching the remaining suffix.
- Space: O(string length), for the modified string.
- Most Important Observation: fixing the earliest improvable position always produces the best possible lexicographic result.
- Interview Difficulty: advanced, a rewarding exercise in reducing a comparison question to a single best case check.
- One line memory trick: swap in the rightmost smallest later character at the first improvable position, then stop.

---

# Practice in the code editor

## Problem

Jeff runs an online store called Azamon and wants his product names to appear before his competitors' names in alphabetical listings.

For each product he has its name s and the name c of a competitor's product. He may swap at most one pair of characters in s (choose two different positions and exchange their characters, or do nothing). He wants the resulting name to be strictly lexicographically smaller than c.

A string a is strictly lexicographically smaller than a string b if either a is a proper prefix of b, or at the first position where a and b differ, the character of a comes earlier in the alphabet. For example, "AB" < "ABC" and "ABD" < "AC".

On Codeforces any valid name is accepted; here one specific name is expected: the lexicographically smallest string that can be obtained from s with at most one swap. If that string is strictly smaller than c, print it; otherwise no valid swap exists, so print "---". The smallest string is found by taking the first position where s differs from its sorted order and swapping it with the last occurrence of the smallest character that appears after it.

You have to answer t independent test cases.

Input format: the first line contains an integer t, the number of test cases. Each of the next t lines contains two strings s and c separated by a space, both made of uppercase English letters.

Output format: for each test case print one line: the new product name as described above, or "---" if it is impossible to make it strictly smaller than c.

## Examples

**Example 1**

```
Input:  s = "AZAMON", c = "APPLE"
Output: AAZMON
```

The sorted version of AZAMON is AAMNOZ, and the first difference is at position 2 (Z instead of A). Swapping it with the A at position 3 gives AAZMON, the smallest string reachable with one swap. AAZMON < APPLE because 'A' < 'P' at position 2.
**Example 2**

```
Input:  s = "AAAAAA", c = "AAAAAA"
Output: ---
```

Every swap leaves AAAAAA unchanged, and AAAAAA is not strictly smaller than itself.
**Example 3**

```
Input:  s = "APPLE", c = "BANANA"
Output: AEPLP
```

The first position that is not in sorted order is position 2 (P, while the sorted string has E there). Swapping it with E gives AEPLP, which is smaller than BANANA.

## Constraints

- `1 <= t <= 1500`
- `2 <= |s| <= 5000`
- `1 <= |c| <= 5000`
- `s and c consist of uppercase English letters`
- `The sum of |s| over all test cases does not exceed 5000`
- `The sum of |c| over all test cases does not exceed 5000`

## Hints

<details><summary>Hint 1</summary>

Only the lexicographically smallest string reachable through at most 1 swap ever needs to be checked.

</details>

<details><summary>Hint 2</summary>

Scan left to right and fix the first position where a strictly smaller character exists later.

</details>

<details><summary>Hint 3</summary>

Among tied smallest later characters, swap in the rightmost occurrence.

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
        string s, c;
        cin >> s >> c;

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
            String s = sc.next();
            String c = sc.next();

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
        s, c = input().split()

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(lines[0]);
for (let i = 1; i <= t; i++) {
  const [s, c] = lines[i].split(' ');

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
AZAMON APPLE
```

Expected output:

```
AAZMON
```

