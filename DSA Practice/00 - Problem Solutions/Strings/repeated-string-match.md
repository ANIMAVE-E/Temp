# Repeated String Match

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: strings · Category: Strings

> Brute force to optimized: growing the repeated string one copy at a time versus computing the minimum needed length directly.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/repeated-string-match  
Code editor: https://algorithmxlr8.io/solve-dsa/repeated-string-match

## 1. Problem Statement

**Problem Summary:** Given two strings a and b, return the minimum number of times a must be repeated (concatenated with itself) so that b becomes a substring of the result. If no number of repetitions works, return -1.

![](../images/repeated-string-match/1784801896385-480320682.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return the minimum number of copies of a, concatenated together, needed so b appears as a substring. |
| Input | a and b, two strings of lowercase English letters. |
| Output | A single integer, the minimum repeat count, or -1 if no count works. |
| Constraints | 1 <= a.length, b.length <= 10000. |
| Requirements | The repeated string is formed by concatenating a with itself some whole number of times, never a partial copy. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Compute the minimum useful repeat count directly from lengths, then check only that count and one more. |
| Difficulty | Intermediate |
| Tags | Strings |
| Interview Focus | Recognizing that only two specific repeat counts could ever produce a match, avoiding any need to grow the string one copy at a time. |

---

## 3. Understand the Problem

Given two strings **a** and **b**, return the minimum number of times a must be repeated (concatenated with itself) so that b becomes a substring of the result. If no number of repetitions works, return -1.

> **Analogy: Printing Enough Copies of a Repeating Wallpaper Roll**
> 
> Like printing a repeating wallpaper pattern and asking how many times the base tile must be printed back to back before a specific target design is guaranteed to appear somewhere across the printed strip.

![](../images/repeated-string-match/1784708869727-103327259.png)

*Repeat a just enough times that b is guaranteed to fit somewhere inside it*

---

## 4. Understand with Examples

### Example: a = "abcd", b = "cdabcdab"

| Step | Result | Why |
|---|---|---|
| Repeating a twice gives "abcdabcd", the same length as b but not matching it | try one more repeat | a match this long would have to be an exact match, and it is not |
| Repeating a three times gives "abcdabcdabcd", which contains "cdabcdab" | found | the extra copy provides enough room for a match that starts partway through the first copy |
| Answer | 3 | no smaller repeat count could have worked, and 3 succeeds |

### Example: a = "a", b = "aa"

| Step | Result | Why |
|---|---|---|
| Repeating a once gives "a", too short to even reach the length of b | repeating twice gives "aa", which contains b | two copies is the minimum length that could possibly fit b at all |
| Answer | 2 | the minimum length repetition already succeeds |

### Edge case: a = "abc", b = "wxyz"

b contains a letter that never appears in a at all, so no number of repetitions of a could ever contain b, giving **-1**.

---

## 5. How Should We Think?

It helps to ask exactly how many repeat counts genuinely need to be tried, rather than growing the string one copy at a time and checking after every single one.

> 💡 **How Should We Think?**
> 
> Observation 1: Find the Index of the First Occurrence already showed that checking whether a target appears as a substring is itself a solved subproblem; the real question here is how many repeat counts actually need that check run against them at all.  
>   
> Observation 2: For b to have any chance of being a substring, the repeated string must first be at least as long as b, a fact captured directly by a simple ceiling division of b's length by a's length, with no incremental growth needed to discover it.  
>   
> Observation 3: Once the repeated string reaches that minimum useful length, a valid match either fits entirely within it, or starts somewhere near the end of it and needs exactly one more copy of a to finish, since a itself is the only unit ever appended.  
>   
> Observation 4: This means exactly two candidate repeat counts, the minimum length count and one more, are the only ones that could ever succeed, confirmed by tracing a equal to "abcd" and b equal to "cdabcdab" through to the correct answer, 3, without ever needing to try a fourth or fifth repeat.

Recognizing that a length argument bounds the search down to exactly two candidate repeat counts is what replaces growing the string one copy at a time with a direct, constant number of checks.

---

## 6. Brute Force Solution

Repeat a one additional time at a time, and after each repetition, check directly whether b has become a substring of the growing repeated string, stopping once it is found or once the repeated string has grown unreasonably long.

### Step by step algorithm

- Start with one copy of a.
- After each repetition, check whether b is now a substring.
- Keep repeating and checking until a match is found or a safe upper bound on repetitions is exceeded, at which point return -1.

**python**

```python
def repeated_string_match(a, b):
    repeated = a
    count = 1
    while len(repeated) < len(b):
        repeated += a                                           # grow the repeated string one copy at a time
        count += 1
    if b in repeated:
        return count
    repeated += a                                                 # one more copy, in case b spans a boundary
    count += 1
    if b in repeated:
        return count
    return -1


if __name__ == "__main__":
    a = "abcd"
    b = "cdabcdab"
    print(repeated_string_match(a, b))
```

**java**

```java
public class Main {
    int repeatedStringMatch(String a, String b) {
        StringBuilder repeated = new StringBuilder(a);
        int count = 1;
        while (repeated.length() < b.length()) {
            repeated.append(a);                                        // grow the repeated string one copy at a time
            count++;
        }
        if (repeated.toString().contains(b)) return count;
        repeated.append(a);                                             // one more copy, in case b spans a boundary
        count++;
        if (repeated.toString().contains(b)) return count;
        return -1;
    }

    public static void main(String[] args) {
        String a = "abcd";
        String b = "cdabcdab";
        Main solution = new Main();
        System.out.println(solution.repeatedStringMatch(a, b));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int repeatedStringMatch(string a, string b) {
    string repeated = a;
    int count = 1;
    while (repeated.size() < b.size()) {
        repeated += a;                                               // grow the repeated string one copy at a time
        count++;
    }
    if (repeated.find(b) != string::npos) return count;
    repeated += a;                                                     // one more copy, in case b spans a boundary
    count++;
    if (repeated.find(b) != string::npos) return count;
    return -1;
}

int main() {
    string a = "abcd";
    string b = "cdabcdab";
    cout << repeatedStringMatch(a, b) << endl;
    return 0;
}
```

### Why the code is written this way

- The repeated string first grows only until it reaches at least the length of b, since anything shorter could never contain it.
- One extra copy is appended and checked afterward specifically to catch a match that starts near the end of the minimum length string and spans into the next copy.
- Returning -1 only after both of these checks fail correctly signals that no valid repeat count exists at all.

---

## 7. Analyze the Brute Force

Growing the repeated string just long enough to reach b's length, then checking one extra copy to account for a match that might span the boundary between repeats, correctly covers every possible way b could appear.

> **Time and Space Complexity**
> 
> **Time:** O((n plus m) times m), where n is the length of a and m is the length of b, since the substring search itself can cost O(length times m) with a naive check, repeated for a couple of candidate lengths.  
> **Space:** O(n plus m), for the growing repeated string.

**Limitation:** the substring search itself, if done naively, can be slower than necessary. Using a more efficient substring search algorithm avoids the worst case quadratic cost of a naive character by character check.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: it grows the repeated string one copy at a time and reruns a substring check after every single copy, even though a simple length calculation already tells us where to start.  
>   
> What computing the minimum length directly fixes: a ceiling division of b's length by a's length gives the exact smallest repeat count worth trying, with no incremental growth needed.  
>   
> Why one more repeat still needs checking: a valid match could begin partway through the last copy at the minimum length and spill into one additional copy of a.  
>   
> The core idea: compute the minimum useful repeat count directly, then run an efficient substring search against only that count and the very next one.

Compute the exact minimum number of repeats needed just to make the repeated string at least as long as b, using a simple ceiling division of b's length by a's length. Only two candidate counts ever need checking: that minimum count, and one more than it, since a valid match could span across a repeat boundary. Use an efficient linear time substring search (such as the Knuth-Morris-Pratt algorithm, or a well optimized built in search) for each of these two checks, instead of an unbounded loop with a naive search.

---

## 9. Optimized Solution

Compute the minimum needed length directly, then check only two candidate repeat counts using an efficient substring search.

### Dry run for a = "abcd", b = "cdabcdab"

| Step | Result |
|---|---|
| Minimum repeats for length: ceiling(8 / 4) | 2 |
| Check 2 repeats: "abcdabcd" is the same length as b but does not match it | try one more |
| Check 3 repeats: "abcdabcdabcd" contains b | found |
| Answer | 3 |

![](../images/repeated-string-match/1784708871532-616312384.png)

*Optimized: compute the minimum needed length directly, then check just two candidate counts*

**python**

```python
def repeated_string_match(a, b):
    min_count = -(-len(b) // len(a))                        # ceiling division: minimum repeats to reach b's length
    for count in (min_count, min_count + 1):                    # only these two candidates can ever work
        if b in a * count:
            return count
    return -1


if __name__ == "__main__":
    a = "abcd"
    b = "cdabcdab"
    print(repeated_string_match(a, b))
```

**java**

```java
public class Main {
    int repeatedStringMatch(String a, String b) {
        int minCount = (b.length() + a.length() - 1) / a.length();   // ceiling division: minimum repeats to reach b's length
        for (int count = minCount; count <= minCount + 1; count++) {    // only these two candidates can ever work
            StringBuilder repeated = new StringBuilder();
            for (int i = 0; i < count; i++) repeated.append(a);
            if (repeated.toString().contains(b)) return count;
        }
        return -1;
    }

    public static void main(String[] args) {
        String a = "abcd";
        String b = "cdabcdab";
        Main solution = new Main();
        System.out.println(solution.repeatedStringMatch(a, b));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int repeatedStringMatch(string a, string b) {
    int minCount = (int)((b.size() + a.size() - 1) / a.size());   // ceiling division: minimum repeats to reach b's length
    for (int count = minCount; count <= minCount + 1; count++) {     // only these two candidates can ever work
        string repeated;
        for (int i = 0; i < count; i++) repeated += a;
        if (repeated.find(b) != string::npos) return count;
    }
    return -1;
}

int main() {
    string a = "abcd";
    string b = "cdabcdab";
    cout << repeatedStringMatch(a, b) << endl;
    return 0;
}
```

### Why This Works

This works because any repeat count smaller than the minimum length cannot possibly be long enough to contain b at all, and any repeat count larger than one more than the minimum length is unnecessary, since a itself never changes, so a match that does not fit within the minimum length plus one extra copy could never fit no matter how many further copies were appended.

| Case | What Happens | Result |
|---|---|---|
| b fits entirely within the minimum length repetition of a | The first candidate count succeeds immediately | The minimum count itself is the correct answer |
| b starts near the end of the minimum length repetition and spans into the next copy | Only the second candidate count, one more than the minimum, succeeds | The correct answer is exactly one more than the minimum length count |

> **Time and Space Complexity**
> 
> **Time:** O(n plus m) using an efficient substring search for each of the two fixed candidate counts.  
> **Space:** O(n plus m), for the repeated string built for each candidate.

---

## 10. Complexity Comparison

| Solution | Time | Space | Candidate Counts Tried | Interview Recommendation |
|---|---|---|---|---|
| Brute force (grow one copy at a time) | O((n plus m) times m) | O(n plus m) | Every count from 1 up to roughly the minimum, plus one | Correct, but rechecks a substring match after every single growth step. |
| Optimized (compute minimum length directly) | O(n plus m) | O(n plus m) | Exactly two, computed directly from lengths | The expected answer, bounding the search with a length argument. |

---

## 11. Key Takeaways

The core insight is bounding the search space to just two candidate repeat counts by reasoning directly about lengths, rather than growing the string one repeat at a time and checking after every single one.

### Common Mistakes

- Growing the repeated string one copy at a time and checking after every single copy, instead of jumping directly to the minimum useful length.
- Forgetting to check one extra repeat beyond the minimum length, which misses matches that span across a repeat boundary.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| b containing a character that never appears anywhere in a | Can never match no matter how many times a repeats. |
| b shorter than a | The minimum useful repeat count is still at least 1, plus the extra check for a boundary spanning match. |

### Interview Tips

Explain the reasoning for why only two candidate counts ever need to be checked: once the repeated string is at least as long as b, any valid match either fits entirely within that length, or needs exactly one more repeat to account for a match that starts near the end of the current repeated string.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid growing the string incrementally"**, think: compute the minimum useful length directly with a ceiling division, then check just that count and one more.  
> If the interviewer says **"why only two candidate counts"**, think: a match either fits within the minimum length or spills into exactly one more copy, never more.  
> If the interviewer says **"how would you speed up the substring search itself"**, think: Knuth-Morris-Pratt or a rolling hash, the same techniques from Find the Index of the First Occurrence and Repeated Substring Pattern.

### Interview Follow-up Questions

- Why can a valid match never require more than one repeat beyond the minimum useful length?
- How would you quickly rule out impossible cases before running any substring search at all?
- How would this approach change if a and b could be extremely long, making even O(n plus m) space too costly?
- How would you adapt this approach to find the minimum number of repeats needed for b to be a prefix, rather than any substring, of the repeated result?
- How would you count the total number of distinct positions where b matches, rather than just finding the minimum repeat count?

### Pattern Connections

- Find the Index of the First Occurrence in a String, whose substring search is the exact subroutine this problem calls on just two candidate lengths.
- Repeated Substring Pattern, whose self-overlap reasoning about a string and its own repetitions is a closely related structural idea.
- Any problem asking "how many repetitions are needed", where reasoning directly about lengths first, rather than growing incrementally, bounds the search to a small, fixed number of candidates.

> **Complexity Summary**
> 
> Brute force: O((n plus m) times m) time, O(n plus m) space. Optimized: O(n plus m) time using an efficient substring search, O(n plus m) space.

---

## 12. Final Summary

- **Pattern:** compute the minimum useful repeat count directly from lengths, then check only that count and one more.
- **Core Idea:** a ceiling division of lengths gives the minimum repeat count worth trying, and a valid match can never require more than one additional repeat beyond that, bounding the search to exactly two candidates.
- **Time:** O((n plus m) times m) for the brute force, O(n plus m) for the optimized approach.
- **Space:** O(n plus m) for both approaches.
- **Most Important Observation:** a length based argument can bound a search space down to a small constant number of candidates, replacing incremental growth entirely.
- **Interview Difficulty:** the ceiling division insight is the key step; forgetting the "check one more repeat" case is the most common mistake even among those who find the main idea.
- **One line memory trick:** compute the minimum length with ceiling division, then check that count and one more, nothing else.

---

# Practice in the code editor

## Problem

Given two strings a and b, return the minimum number of times you should repeat string a so that string b is a substring of it. If it is impossible for b to be a substring of a after repeating it, return -1.

Notice: string "abc" repeated 0 times is "", repeated 1 time is "abc" and repeated 2 times is "abcabc".

A substring is a contiguous block of characters. Repeating a means writing copies of a one after another. If b fits inside some repetition of a, it already fits inside the shortest repetition whose length is at least b.length, or in one more copy than that (to cover a b that starts in the middle of a copy). If it does not appear in either, it never will, and the answer is -1.

Input format: the first line contains the string a. The second line contains the string b.

Output format: print a single integer, the minimum number of repetitions of a, or -1 if b can never be a substring.

## Examples

**Example 1**

```
Input:  a = "abcd", b = "cdabcdab"
Output: 3
```

Repeating a three times gives "abcdabcdabcd", and b = "cdabcdab" appears inside it starting at index 2. Two copies "abcdabcd" do not contain b, so the answer is 3.
**Example 2**

```
Input:  a = "a", b = "aa"
Output: 2
```

One copy "a" is too short. Two copies give "aa", which equals b.
**Example 3**

```
Input:  a = "abc", b = "wxyz"
Output: -1
```

b contains letters that never occur in a, so no number of repetitions can contain b.

## Constraints

- `1 <= a.length, b.length <= 10^4`
- `a and b consist of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

b can only ever be found inside a small, bounded number of repetitions of a; there's no need to consider repeating a arbitrarily many times.

</details>

<details><summary>Hint 2</summary>

A reasonable starting point is repeating a just enough times so that the repeated string is at least as long as b, since anything shorter could never contain b.

</details>

<details><summary>Hint 3</summary>

Check whether b is a substring at that repetition count; if not, try adding exactly one more copy of a. If it still isn't found, no number of repetitions will ever work.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string a, b;
    cin >> a >> b;

    // Write your solution here.
    // Print the minimum number of times a must be repeated so that b becomes
    // a substring of the repeated string, or -1 if it's impossible.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String a = sc.next();
        String b = sc.next();

        // Write your solution here.
        // Print the minimum number of times a must be repeated so that b becomes
        // a substring of the repeated string, or -1 if it's impossible.
    }
}

```

**python**

```python
def main():
    a = input().strip()
    b = input().strip()

    # Write your solution here.
    # Print the minimum number of times a must be repeated so that b becomes
    # a substring of the repeated string, or -1 if it's impossible.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const a = data[0];
const b = data[1];

// Write your solution here.
// Print the minimum number of times a must be repeated so that b becomes
// a substring of the repeated string, or -1 if it's impossible.

```

## Sample test cases

**Test 1**

Input:

```
abcd
cdabcdab
```

Expected output:

```
3
```
**Test 2**

Input:

```
a
aa
```

Expected output:

```
2
```

