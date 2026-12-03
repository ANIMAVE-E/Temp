# Anton and Letters

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: constructive algorithms, implementation · Category: Constructive Algorithms

> Parse a set of lowercase letters written with curly braces and comma separators, then count how many distinct letters it actually contains using a set data structure.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-443a-anton-and-letters  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-443a-anton-and-letters

## Problem Statement

A single line represents a set of lowercase English letters, written with an opening curly brace, then the letters separated by a comma and a space, then a closing curly brace. Some letters may have been written more than once by mistake. Count how many distinct letters actually appear in the set.

![Letters inside the braces may repeat, but only the distinct ones should be counted.](../images/cf-443a-anton-and-letters/1786264225647-115059937.png)

*Letters inside the braces may repeat, but only the distinct ones should be counted.*

| Field | Detail |
|---|---|
| Problem Summary | Parse a set written with curly braces and comma separated letters, then count how many distinct letters it contains. |
| Input | A single line, at most 1000 characters, starting with an opening brace and ending with a closing brace. |
| Output | A single number, the count of distinct letters. |
| Constraints | Only lowercase English letters appear between the braces, each pair separated by a comma and a space. |
| Requirements | Duplicate letters must be counted only once. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Parsing a fixed format string and counting distinct elements using a set. |
| Difficulty | Beginner |
| Tags | Constructive Algorithms, Implementation |
| Interview Focus | Recognizing that the fixed, predictable separator format makes parsing trivial, and that a set data structure directly captures the notion of distinctness. |

---

## Understand the Problem

The input format is completely fixed and predictable, an opening brace, then letters separated by a comma and a space, then a closing brace. Stripping away the braces and splitting on the separator directly extracts every letter that was written, including any repeats. Counting how many of these are distinct is exactly what a set data structure is built for.

> **A Simple Way to Picture This**
> 
> Picture Anton reading letters out loud one at a time from his messy list, and someone else keeping a running tally of every letter they have heard for the first time, ignoring any repeats they have already tallied.

---

## Understand with Examples

### Example: {a, b, c}

Stripping the braces leaves a, b, c, and splitting on the separator gives the three letters a, b, and c, all distinct from each other, giving a count of 3, matching the expected output.

![Splitting the inner text on the comma and space separator directly extracts every letter that was written.](../images/cf-443a-anton-and-letters/1786264229019-409008838.png)

*Splitting the inner text on the comma and space separator directly extracts every letter that was written.*

### Example: {b, a, b, a}

Stripping the braces leaves b, a, b, a, and splitting gives four letters total, but only b and a are actually distinct, since each appears twice, giving a count of 2, matching the expected output.

### Example: {}

Stripping the braces leaves nothing at all between them, meaning the set is empty and there are no letters to count, giving 0, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the input format is entirely fixed, so the only real work is stripping the surrounding braces and splitting the remaining text on its exact separator.  
>   
> Observation 2: an empty set is written as just two braces with nothing between them, which must be handled as a special case producing zero letters.  
>   
> Observation 3: counting distinct letters is exactly what inserting every letter into a set data structure achieves, since a set automatically discards duplicate insertions.  
>   
> Observation 4: the final answer is simply the number of elements remaining in that set after every letter has been inserted.

![Inserting every parsed letter into a set automatically discards duplicates, leaving only the distinct ones behind.](../images/cf-443a-anton-and-letters/1786264231390-24484267.png)

*Inserting every parsed letter into a set automatically discards duplicates, leaving only the distinct ones behind.*

This turns the whole problem into parsing a fixed format string and counting the size of the resulting set of letters, with a special case for when the set is empty.

---

## Brute Force Solution

A more roundabout way to solve this is to extract every letter into a list first, then check each one against every previously seen letter manually, without directly relying on a set data structure.

### Step by step algorithm

- Strip the opening and closing braces from the input line.
- If nothing remains, the answer is immediately 0.
- Otherwise split the remaining text on the comma and space separator to get a list of letters, possibly with repeats.
- For each letter in the list, check manually whether it has already appeared earlier in the list.
- Count how many letters are the first occurrence of their kind.

![Manually checking each letter against every previously seen letter works, but repeats effort a set would avoid automatically.](../images/cf-443a-anton-and-letters/1786264233178-69443785.png)

*Manually checking each letter against every previously seen letter works, but repeats effort a set would avoid automatically.*

**python**

```python
def brute_force(s):
    inner = s[1:-1]
    if not inner:
        return 0
    letters = inner.split(", ")
    seen = []
    count = 0
    for c in letters:
        already = False
        for prev in seen:
            if prev == c:
                already = True
                break
        if not already:
            seen.append(c)
            count += 1
    return count
```

**java**

```java
static int bruteForce(String s) {
    String inner = s.substring(1, s.length() - 1);
    if (inner.isEmpty()) return 0;
    String[] letters = inner.split(", ");
    List<String> seen = new ArrayList<>();
    int count = 0;
    for (String c : letters) {
        boolean already = false;
        for (String prev : seen) {
            if (prev.equals(c)) { already = true; break; }
        }
        if (!already) { seen.add(c); count++; }
    }
    return count;
}
```

**cpp**

```cpp
int bruteForce(string s) {
    string inner = s.substr(1, s.size() - 2);
    if (inner.empty()) return 0;
    vector<char> seen;
    int count = 0;
    for (size_t i = 0; i < inner.size(); i += 3) {
        char c = inner[i];
        bool already = false;
        for (char prev : seen) {
            if (prev == c) { already = true; break; }
        }
        if (!already) { seen.push_back(c); count++; }
    }
    return count;
}
```

### Why the code is written this way

- The braces are stripped first, exposing only the letters and separators in between.
- An empty inner string is handled explicitly, since splitting it would otherwise produce a single meaningless empty entry.
- Every letter is checked manually against every previously confirmed distinct letter before being counted.

---

## Analyze the Brute Force

This method is correct, but checking each letter against every previously seen letter manually is unnecessary extra work, since there are only 26 possible lowercase letters in total and a set data structure already tracks distinctness directly and efficiently.

> **Time and Space Complexity**
> 
> Time: O(n squared) in the worst case, where n is the number of letters listed, due to the manual comparison against every previously seen letter.  
> Space: O(n) for storing the seen list.

Since there are at most 26 distinct lowercase letters possible, this brute force is never actually slow in practice, but it is still more code and more conceptual overhead than directly relying on a set.

---

## Optimize the Solution

Replace the manual seen list with a direct set data structure, letting the language's own set implementation handle distinctness automatically.

- Strip the opening and closing braces from the input line.
- If nothing remains between them, the answer is immediately 0.
- Otherwise split the remaining text on the comma and space separator to get every letter listed.
- Insert every letter into a set, which automatically discards any duplicates.
- Report the final size of the set as the answer.

---

## Optimized Solution

### Dry run for {b, a, b, a}

Stripping the braces leaves b, a, b, a, and splitting on the separator gives the four letters b, a, b, a in order. Inserting each into a set one at a time, the first b is added, then a is added, then the second b is attempted but already exists in the set so nothing changes, then the second a is attempted but also already exists. The final set contains exactly b and a, giving a size of 2, matching the expected output.

### Why This Works

A set data structure guarantees that inserting an already present element has no effect, which is precisely the definition of counting distinct elements. Since the input format is completely fixed, splitting on the exact separator correctly extracts every letter listed, including repeats, and letting the set discard those repeats directly produces the correct distinct count.

![A set naturally discards duplicate insertions, directly producing the count of distinct letters.](../images/cf-443a-anton-and-letters/1786264236301-351378793.png)

*A set naturally discards duplicate insertions, directly producing the count of distinct letters.*

### Code walkthrough

**python**

```python
def solve(s):
    inner = s[1:-1]
    if not inner:
        return 0
    letters = inner.split(", ")
    return len(set(letters))
```

**java**

```java
static int solve(String s) {
    String inner = s.substring(1, s.length() - 1);
    if (inner.isEmpty()) return 0;
    String[] letters = inner.split(", ");
    Set<String> distinct = new HashSet<>(Arrays.asList(letters));
    return distinct.size();
}
```

**cpp**

```cpp
int solve(string s) {
    string inner = s.substr(1, s.size() - 2);
    if (inner.empty()) return 0;
    set<char> distinct;
    for (size_t i = 0; i < inner.size(); i += 3) {
        distinct.insert(inner[i]);
    }
    return (int)distinct.size();
}
```

---

## Further Optimization (If Possible)

Since there are only 26 possible lowercase letters in total, a fixed size boolean array of 26 slots can replace the general purpose set, marking a slot true whenever its corresponding letter is seen, and summing the marked slots at the end. This avoids any hashing overhead entirely, though given the input length cap of 1000 characters, the difference is not meaningful in practice.

> **Why There Is Only One Real Rule Here**
> 
> Once every letter is inserted into any structure that tracks distinctness, whether a general set or a fixed size array indexed by letter, the final count is simply the number of distinct entries recorded.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (manual comparison) | O(n squared) | O(n) | Correct but unnecessarily verbose given the tiny alphabet size. |
| Optimized (set based) | O(n) | O(1), bounded by 26 possible letters | The expected answer, simple and direct. |

---

## Key Takeaways

The core idea is that a completely fixed input format reduces to a simple split operation, and a set data structure directly and efficiently captures the notion of counting only distinct elements.

### Common Mistakes

- Forgetting to handle the empty set case, where splitting an empty string can produce a single meaningless empty entry instead of zero letters.
- Splitting on the wrong separator, such as just a comma without the following space, producing letters with a stray leading space.
- Not stripping both the opening and closing braces correctly, leaving stray characters in the parsed letters.

### Edge Cases

| Case | Detail |
|---|---|
| Empty set, just braces | Must be detected explicitly and reported as 0 distinct letters. |
| A single letter | The answer is simply 1, regardless of the specific letter. |
| Every letter repeated the same number of times | The distinct count depends only on which letters appear, not how many times each appears. |
| All 26 letters present | The answer caps at 26, since that is the entire lowercase English alphabet. |

### Interview Tips

This problem is a good opportunity to demonstrate clean, direct parsing of a fixed format string, and to explain clearly why a set data structure is the natural tool whenever a problem asks for a count of distinct elements. Explicitly calling out the empty set edge case shows attention to detail.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the separator format were less predictable, think about how much more parsing logic would be required compared to this fixed format case.  
>   
> If they say can you do this without using a built in set, think about the fixed size boolean array approach exploiting the small alphabet.  
>   
> If they say what if uppercase letters were also allowed, think about how the fixed size array would need to double in size to cover both cases.

### Interview Follow up Questions

- How would you solve this without using any built in set or hash based structure?
- What changes if the set could also contain uppercase letters or digits?
- How would you extend this to report which specific letters are missing from the full alphabet?
- Can you parse this format correctly if extra or inconsistent whitespace were allowed?

### Pattern Connections

- Fixed format string parsing problems, where the separator and structure are entirely predictable.
- Distinct element counting problems, where a set or a fixed size presence array is the natural tool.
- Small alphabet counting problems, where a fixed size array can replace a general purpose hash based structure.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(1) space, since at most 26 distinct letters are ever possible.

---

## Final Summary

- Pattern: parsing a fixed format string and counting distinct elements using a set.
- Core Idea: strip the braces, split on the separator, and let a set automatically discard duplicate letters.
- Time: O(n) for the optimized method, where n is the length of the input line.
- Space: O(1), bounded by the 26 possible lowercase letters.
- Most Important Observation: a set data structure directly captures the notion of counting only distinct elements.
- Interview Difficulty: easy, a good warm up problem for string parsing and set usage.
- One line memory trick: strip, split, and let the set do the counting for you.

---

# Practice in the code editor

## Problem

Anton has found a set of small English letters. He carefully wrote out all the letters of the set in one line, separated by a comma and a space. He also added an opening curly bracket at the beginning of the line and a closing curly bracket at the end.

Unfortunately, from time to time Anton forgot that he had already written some letter and wrote it again. So the same letter can appear in the line several times.

Count the total number of distinct letters in his set.

Notes:
- Only lowercase letters count. The brackets, commas and spaces are just separators.
- The set can be empty, in which case the line is "{}" and the answer is 0.

Input format: a single line that starts with "{" and ends with "}". Between the brackets there are small English letters separated by a comma, and every comma is followed by a space.

Output format: print one integer, the number of distinct letters in Anton's set.

## Examples

**Example 1**

```
Input:  line = "{a, b, c}"
Output: 3
```

The letters a, b and c are all different, so the answer is 3.
**Example 2**

```
Input:  line = "{b, a, b, a}"
Output: 2
```

Only the letters a and b appear, each written twice, so there are 2 distinct letters.
**Example 3**

```
Input:  line = "{}"
Output: 0
```

The set is empty, so there are no letters.

## Constraints

- `the length of the line does not exceed 1000`
- `the line starts with { and ends with }`
- `between the brackets lowercase English letters are separated by a comma and a space`

## Hints

<details><summary>Hint 1</summary>

Strip the surrounding braces first.

</details>

<details><summary>Hint 2</summary>

Handle the empty set case separately, since splitting an empty string can be misleading.

</details>

<details><summary>Hint 3</summary>

Insert every letter into a set and report its final size.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    getline(cin, s);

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
        String s = sc.nextLine();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
{a, b, c}
```

Expected output:

```
3
```
**Test 2**

Input:

```
{b, a, b, a}
```

Expected output:

```
2
```
**Test 3**

Input:

```
{}
```

Expected output:

```
0
```

