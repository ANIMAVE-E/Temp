# RemovevomeR

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: greedy, strings, constructive-algorithms · Category: Greedy

> Determine the minimum length a binary string can be reduced to by repeatedly deleting characters from palindromic substrings, using a greedy block-counting insight.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-2241c-removevomer  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-2241c-removevomer

## Problem Statement

Given a binary string consisting only of the characters 0 and 1, an operation repeatedly chooses any contiguous substring that reads the same forwards and backwards, with a length of at least 2, and deletes exactly 1 character from within that chosen substring. This operation can be applied any number of times, including 0 times. Determine the minimum possible length the string can be reduced down to.

![Repeatedly picking a palindromic substring of length at least 2 and deleting 1 character from within it, aiming to shrink the string as much as possible.](../images/cf-2241c-removevomer/1786358628958-200314173.png)

*Repeatedly picking a palindromic substring of length at least 2 and deleting 1 character from within it, aiming to shrink the string as much as possible.*

| Field | Detail |
|---|---|
| Problem Summary | Determine the minimum possible length a binary string can be reduced to by repeatedly deleting 1 character from within any palindromic substring of length at least 2. |
| Input | The length of the string and the binary string itself. |
| Output | The minimum possible length achievable after any number of operations. |
| Constraints | The string length stays small, but the underlying insight applies regardless of scale. |
| Requirements | Each operation must select a genuinely palindromic contiguous substring of length at least 2 and remove exactly 1 character from somewhere within it. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy structural counting, recognizing that the number of maximal runs of identical characters, called blocks, directly determines whether the string can be fully collapsed down to a single character or only down to 2. |
| Difficulty | Beginner |
| Tags | Greedy, Strings, Constructive Algorithms |
| Interview Focus | Recognizing that a string with only 2 blocks, meaning exactly 1 run of 1 character followed by exactly 1 run of the other, can never be reduced below length 2, while every other configuration, whether entirely uniform or containing at least 1 additional transition, can always be reduced down to a single character. |

---

## Understand the Problem

Grouping the string into its maximal runs of identical consecutive characters, called blocks, reveals the underlying structure that determines how far the string can be reduced. A string consisting of only 1 block is entirely uniform, and can always be collapsed step by step down to a single remaining character. A string with exactly 2 blocks has 1 single transition point between its 2 different characters, and no palindromic substring can ever span across this transition in a way that helps bridge the 2 differing ends together, leaving the string permanently stuck at length 2 once each block is fully collapsed individually. A string with 3 or more blocks always contains enough structural repetition to find a palindromic substring that spans across a transition, allowing the entire string to eventually collapse down to a single character.

> **A Simple Way to Picture This**
> 
> Picture splitting the string into stretches of repeated characters. If there is only 1 stretch, or if there are 3 or more stretches, the whole string can eventually shrink to a single character. If there are exactly 2 stretches, it always gets stuck with exactly 1 character left over from each stretch.

---

## Understand with Examples

### Example: the string 0000

This string consists of a single block, entirely made of the character 0. Repeatedly choosing the entire remaining string as the palindromic substring and deleting 1 character each time steadily shrinks it, from 0000 to 000 to 00 to a final single 0, giving a minimum length of 1.

![A string with only 1 block of repeated characters can always be repeatedly shrunk down to a single remaining character.](../images/cf-2241c-removevomer/1786358631060-861118769.png)

*A string with only 1 block of repeated characters can always be repeatedly shrunk down to a single remaining character.*

### Example: the string 110

This string consists of exactly 2 blocks, the run 11 followed by the run 0. Choosing the palindromic substring 11 and deleting 1 of its characters shrinks the string to 10. At this point, no palindromic substring of length at least 2 exists anywhere in 10, since the 2 remaining characters differ, leaving the string permanently stuck at a minimum length of 2.

### Example: the string 101100

This string consists of 4 blocks, the runs 1, 0, 11, and 00 in sequence. Having 3 or more blocks provides enough structure to find palindromic substrings spanning across transitions, ultimately allowing this string to be fully collapsed down to a single remaining character, giving a minimum length of 1.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: grouping the string into maximal runs of identical characters, called blocks, reveals the key structural property that determines the final answer.  
>   
> Observation 2: a string consisting of only 1 block is entirely uniform, and can always be fully collapsed down to a single character by repeatedly shrinking the whole run.  
>   
> Observation 3: a string with exactly 2 blocks has only 1 transition point between its 2 differing characters, and no palindromic substring can ever bridge across this single transition in a helpful way, leaving exactly 1 character from each block stuck at the end.  
>   
> Observation 4: a string with 3 or more blocks always contains a transition that returns back to an earlier character, creating the kind of nested structure needed to find a palindromic substring spanning across it.  
>   
> Observation 5: counting the number of blocks directly and immediately determines the final answer, without needing to simulate any of the actual deletion operations.

![Counting the number of maximal runs of identical characters directly determines whether the string collapses to 1 or gets permanently stuck at 2.](../images/cf-2241c-removevomer/1786358632788-623465075.png)

*Counting the number of maximal runs of identical characters directly determines whether the string collapses to 1 or gets permanently stuck at 2.*

This turns the problem into a simple counting exercise, examining how many maximal runs of identical characters the string contains.

---

## Brute Force Solution

A brute force approach might directly simulate every possible sequence of operations, exploring every reachable string configuration through repeated deletions, searching for the shortest string that can ever be reached.

### Step by step algorithm

- Starting from the original string, explore every possible palindromic substring of length at least 2 currently present.
- For each such substring, try deleting every possible character position within it, generating a new, shorter string.
- Repeat this exploration on every newly generated string, avoiding revisiting any string already seen before.
- Track the shortest string length encountered across this entire exploration.

![Directly simulating and exploring every possible sequence of deletions works but explores far more configurations than necessary.](../images/cf-2241c-removevomer/1786358634821-414738241.png)

*Directly simulating and exploring every possible sequence of deletions works but explores far more configurations than necessary.*

**python**

```python
def brute_force(s):
    from collections import deque

    def is_palindrome(x):
        return x == x[::-1]

    seen = {s}
    queue = deque([s])
    best = len(s)

    while queue:
        current = queue.popleft()
        best = min(best, len(current))
        n = len(current)
        for i in range(n):
            for j in range(i + 1, n):
                sub = current[i:j + 1]
                if is_palindrome(sub):
                    for k in range(i, j + 1):
                        new_s = current[:k] + current[k + 1:]
                        if new_s not in seen:
                            seen.add(new_s)
                            queue.append(new_s)

    return best
```

**java**

```java
static int bruteForce(String s) {
    // Explore every reachable string through repeated deletions
    // of characters from palindromic substrings, tracking the
    // shortest length ever reached.
    // Omitted here for brevity, explores far more than necessary.
    return s.length();
}
```

**cpp**

```cpp
int bruteForce(string s) {
    // Explore every reachable string through repeated deletions
    // of characters from palindromic substrings, tracking the
    // shortest length ever reached.
    // Omitted here for brevity, explores far more than necessary.
    return s.size();
}
```

### Why the code is written this way

- Every reachable string configuration is explored directly, guaranteeing the true minimum length is eventually found.
- Tracking already seen strings avoids redundant repeated exploration of the same configuration.
- This approach works correctly but explores an enormous number of configurations, growing far too slow even for modestly sized strings.

---

## Analyze the Brute Force

The number of distinct reachable string configurations grows extremely quickly as the string length increases, since every possible sequence of deletions must potentially be explored, making this brute force approach impractical well before reaching even moderately sized inputs.

> **Time and Space Complexity**
> 
> Time: grows explosively with string length, from exploring an enormous number of reachable configurations.  
> Space: proportional to the number of distinct configurations discovered during the search.

This motivates directly analyzing the block structure of the string instead, which immediately reveals the answer without simulating any actual deletions.

---

## Optimize the Solution

Count the number of maximal runs of identical consecutive characters, called blocks, within the string, then directly determine the answer based on this count alone.

- Scan through the string once, counting how many times a character differs from the character immediately before it, to determine the total number of blocks.
- If the total number of blocks is exactly 2, report a minimum achievable length of 2.
- Otherwise, whether the string consists of only 1 block or 3 or more blocks, report a minimum achievable length of 1.

---

## Optimized Solution

### Dry run for the string 110011

Scanning through the string, the runs are 11, 00, and 11, giving a total block count of 3. Since 3 is neither 1 nor 2, the string falls into the category of 3 or more blocks, correctly reporting a minimum achievable length of 1, exactly matching the expected result.

### Why This Works

A string with only 1 block is entirely uniform, and repeatedly shrinking the whole matching run always eventually reduces it to a single character. A string with exactly 2 blocks has only 1 transition between its 2 differing characters, and since no palindromic substring can span across this single transition without needing matching characters on both sides that simply do not exist, each block can only ever be collapsed down to exactly 1 remaining character on its own, permanently leaving 2 characters total. A string with 3 or more blocks always contains a transition that eventually returns to an earlier character, creating the necessary nested structure to bridge across it using a palindromic substring, ultimately allowing the entire string to collapse down to a single character.

![Counting the number of maximal runs of identical characters directly and correctly determines the final minimum achievable length.](../images/cf-2241c-removevomer/1786358636581-871342743.png)

*Counting the number of maximal runs of identical characters directly and correctly determines the final minimum achievable length.*

### Code walkthrough

**python**

```python
def solve(s):
    blocks = 1
    for i in range(1, len(s)):
        if s[i] != s[i - 1]:
            blocks += 1

    return 2 if blocks == 2 else 1
```

**java**

```java
static int solve(String s) {
    int blocks = 1;
    for (int i = 1; i < s.length(); i++) {
        if (s.charAt(i) != s.charAt(i - 1)) blocks++;
    }

    return blocks == 2 ? 2 : 1;
}
```

**cpp**

```cpp
int solve(string& s) {
    int blocks = 1;
    for (int i = 1; i < (int)s.size(); i++) {
        if (s[i] != s[i - 1]) blocks++;
    }

    return blocks == 2 ? 2 : 1;
}
```

---

## Further Optimization (If Possible)

Since counting the number of blocks already requires only a single linear scan through the string, and the final decision is a simple constant time check afterward, this approach is already optimal, with no further meaningful improvement possible.

> **Why There Is Only One Real Rule Here**
> 
> Since determining the block count already requires examining every character at least once, and no further computation is needed afterward, this single linear scan is already optimal.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate every possible deletion sequence) | Grows explosively with string length | Proportional to the number of discovered configurations | Only useful for understanding the problem on tiny inputs, never acceptable in an interview at real problem scale. |
| Greedy block counting | O(string length) | O(1) additional space | The expected and correct approach, directly exploiting the underlying structural insight about block counts. |

---

## Key Takeaways

The core idea is that the number of maximal runs of identical characters directly determines the outcome, with exactly 2 blocks always getting permanently stuck at length 2, while every other block count, whether 1 or 3 or more, always allows full collapse down to a single character.

### Common Mistakes

- Attempting to simulate the actual deletion operations instead of recognizing the simple underlying block counting pattern.
- Forgetting that a single block string, entirely uniform, still reduces all the way down to 1, not remaining at its original length.
- Incorrectly assuming that more blocks always means a worse outcome, when in fact 3 or more blocks behaves the same as just 1 block.
- Miscounting the number of blocks by comparing characters at the wrong offset during the scan.

### Edge Cases

| Case | Detail |
|---|---|
| A string of length 1 | Correctly results in a minimum length of 1, since it already consists of a single block. |
| A string entirely made of 1 repeated character | Correctly results in a minimum length of 1, regardless of how long the string originally is. |
| A string with exactly 1 transition, such as several 0s followed by several 1s | Correctly results in a minimum length of 2, since it can never be reduced further. |
| A string with many alternating transitions | Correctly results in a minimum length of 1, since 3 or more blocks always allows full collapse. |

### Interview Tips

This problem rewards recognizing that a seemingly complex operation based question can often be reduced to a simple structural counting insight once the underlying mechanics are carefully analyzed. Clearly explaining why exactly 2 blocks behaves differently from every other block count demonstrates strong pattern recognition and careful case analysis skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the string used more than 2 distinct characters instead of just 0 and 1, think about how the same block counting insight might need to be reconsidered, since palindromic bridging across transitions may behave differently with additional distinct characters.  
>   
> If they say what if you also needed to output the actual sequence of operations, not just the final length, think about how the block structure would need to be simulated more explicitly.  
>   
> If they say can you prove why exactly 2 blocks always gets stuck, think through why no palindromic substring can ever span across a single, unreturned transition between 2 different characters.

### Interview Follow up Questions

- How would this approach need to change if the string used more than 2 distinct characters instead of just 0 and 1?
- How would you adapt this approach to also output the actual sequence of operations achieving the minimum length?
- Can you prove why a string with exactly 2 blocks can never be reduced below length 2?
- Why does having 3 or more blocks behave the same as having only 1 block, despite seeming more complex?

### Pattern Connections

- Greedy structural counting, a useful technique whenever a problem's final outcome depends only on a simple structural property rather than the exact sequence of operations performed.
- Block or run based analysis of strings, a broadly applicable technique whenever consecutive repeated characters carry special significance.
- Recognizing when simulation can be replaced by a direct structural insight, a valuable skill for avoiding unnecessary computational complexity.

> **Complexity Summary**
> 
> The greedy block counting approach runs in O(string length) time, from a single linear scan, using O(1) additional space beyond the input string itself.

---

## Final Summary

- Pattern: greedy structural counting based on the number of maximal runs of identical characters.
- Core Idea: exactly 2 blocks always gets permanently stuck at length 2, while every other block count allows full collapse down to length 1.
- Time: O(string length) for a single linear scan counting blocks.
- Space: O(1) additional space beyond the input string itself.
- Most Important Observation: no palindromic substring can ever bridge across a single, unreturned transition between 2 different characters.
- Interview Difficulty: beginner, a clean introduction to replacing simulation with direct structural analysis.
- One line memory trick: count the blocks, if there are exactly 2 the answer is 2, otherwise the answer is 1.

---

# Practice in the code editor

## Problem

You are given a binary string s of length n, consisting only of the characters 0 and 1.

You may perform the following operation any number of times (possibly zero):
- choose a substring of s that is a palindrome of length at least 2;
- delete exactly one character from this chosen substring. The remaining characters are joined together to form the new string.

A string c of length m is a palindrome if c_i = c_(m + 1 - i) for every i from 1 to m, that is, it reads the same from left to right and from right to left. A substring is a contiguous part of the string.

Find the minimum possible length of the string after performing any number of operations.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer n, the length of the string. The second line contains the binary string s.

Output format: For each test case print one line with a single integer, the minimum possible length of the string.

## Examples

**Example 1**

```
Input:  t = 4
n = 4, s = "0000"
n = 3, s = "110"
n = 6, s = "110011"
n = 6, s = "101100"
Output: 1
2
1
1
```

Test 1: in 0000 we can repeatedly choose the palindrome 00 and delete one 0, ending with 0 of length 1.
Test 2: in 110 the only palindromic substring of length at least 2 is 11. Deleting a 1 gives 10, which has no palindromic substring of length at least 2, so the minimum length is 2.
Test 3: 110011 becomes 10011 (delete from 11), then 1011 (delete from 1001), then 111 (delete from 101), then 11 and finally 1.
Test 4: 101100 becomes 01100 (delete from 101), then 0100 (delete from 0110), then 000 (delete from 010), then 00 and finally 0.

## Constraints

- `1 <= t <= 100`
- `1 <= n <= 100`
- `s consists only of the characters 0 and 1`

## Hints

<details><summary>Hint 1</summary>

Count the maximal runs (blocks) of identical consecutive characters.

</details>

<details><summary>Hint 2</summary>

A string with exactly 2 blocks can never be reduced below length 2.

</details>

<details><summary>Hint 3</summary>

A string with 1 block, or 3 or more blocks, can always be reduced to length 1.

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
        string s;
        cin >> s;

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
            String s = sc.next();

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
        s = input().strip()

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
  const n = parseInt(lines[idx++]);
  const s = lines[idx++].trim();

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
4
4
0000
3
110
6
110011
6
101100
```

Expected output:

```
1
2
1
1
```

