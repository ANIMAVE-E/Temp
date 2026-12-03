# Night at the Museum

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: math, number-theory, greedy · Category: Math And Number Theory

> Find the minimum total seconds to rotate a wrap around 26 letter dial, starting at a, through every letter of a word in order, using the cyclic minimum distance between consecutive letters.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-731a-night-at-the-museum  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-731a-night-at-the-museum

## Problem Statement

A device has a dial that starts pointing at the letter a, and can be rotated 1 letter clockwise or 1 letter counterclockwise per second, wrapping around the 26 letter alphabet in a cycle. To type a given word, the dial must be rotated to point at each letter of the word in order, one after another, always continuing from wherever it currently points. Find the minimum total number of seconds needed to type the entire word.

![The dial wraps around the alphabet in a cycle, and can rotate 1 letter per second in either direction.](../images/cf-731a-night-at-the-museum/1786376368461-592098103.png)

*The dial wraps around the alphabet in a cycle, and can rotate 1 letter per second in either direction.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum total seconds to rotate a wrap around 26 letter dial, starting at a, through every letter of a given word in order. |
| Input | The word to type. |
| Output | The minimum total number of seconds needed. |
| Constraints | The word length stays large enough that simulating every single rotation step by step is unnecessarily slow. |
| Requirements | The dial must visit every letter of the word in order, always continuing from its current position, and each rotation covers exactly 1 letter. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Cyclic minimum distance, recognizing that moving between 2 points on a fixed size cycle always has exactly 2 possible directions, and the shorter of the 2 is always the better choice independently at each step. |
| Difficulty | Beginner |
| Tags | Math, Number Theory, Greedy |
| Interview Focus | Recognizing that a circular arrangement, unlike a straight line, always offers exactly 2 routes between any 2 points, and that the total cost only ever depends on consecutive letter pairs, never on the letters further away. |

---

## Understand the Problem

Since the dial always continues from wherever it currently is, the total time only depends on the sequence of consecutive letter pairs, starting with a and the first letter of the word, then each letter and the one right after it. For any single pair of letters, the dial can either rotate forward, clockwise, or backward, counterclockwise, and since the alphabet wraps around after 26 letters, these 2 routes always add up to exactly 26 seconds combined, meaning the shorter of the 2 is always the better choice.

> **A Simple Way to Picture This**
> 
> Picture the alphabet arranged as a clock face with 26 positions instead of 12. Moving between any 2 positions on that clock face always has a short way around and a long way around, and the short way is always the better choice, one pair of letters at a time.

---

## Understand with Examples

### Example: word zeus

Starting at a, the first needed letter is z. The plain alphabet gap between a and z is 25, but going the other direction around the cycle only takes 1 second, so 1 second is spent. From z, the next needed letter is e. The plain gap is 21, but the other direction takes 5 seconds, so 5 seconds is spent. From e, the next needed letter is u. The plain gap is 16, and the other direction takes 10 seconds, so 10 seconds is spent. From u, the last needed letter is s. The plain gap is 2, which is already shorter than the other direction's 24 seconds, so 2 seconds is spent. The total is 1 plus 5 plus 10 plus 2, giving 18 seconds.

![Following the word zeus letter by letter, always taking the shorter of the 2 possible directions, gives a total of 18 seconds.](../images/cf-731a-night-at-the-museum/1786376370507-812177705.png)

*Following the word zeus letter by letter, always taking the shorter of the 2 possible directions, gives a total of 18 seconds.*

### Example: word ab

Starting at a, the first needed letter is a itself, requiring 0 seconds since the dial is already there. From a, the next needed letter is b, a plain gap of 1 second in the forward direction, already shorter than going the other way around, so 1 second is spent, giving a total of 1 second.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the dial always continues from wherever it currently is, so only consecutive letter pairs matter, starting with a and the first letter of the word.  
>   
> Observation 2: between any 2 letters on a 26 letter cycle, the 2 possible directions always add up to exactly 26 seconds combined.  
>   
> Observation 3: since the 2 directions always sum to a fixed total, taking the smaller of the 2 independently at each step is always optimal, with no need to consider how earlier or later choices interact.  
>   
> Observation 4: the plain alphabet gap between 2 letters, and 26 minus that gap, are exactly the 2 direction costs to compare.  
>   
> Observation 5: summing the smaller of those 2 values across every consecutive pair gives the total minimum time.

![Every consecutive letter pair contributes independently, since the 2 possible directions between any 2 letters always sum to a fixed 26 seconds.](../images/cf-731a-night-at-the-museum/1786376372285-257279928.png)

*Every consecutive letter pair contributes independently, since the 2 possible directions between any 2 letters always sum to a fixed 26 seconds.*

This turns the problem into a single pass over the word, computing 1 simple comparison per consecutive letter pair.

---

## Brute Force Solution

A brute force approach might directly simulate the dial rotating 1 step at a time, trying both directions from the current letter and counting how many steps each direction takes to reach the needed letter, then taking the smaller of the 2 counts.

### Step by step algorithm

- Start with the dial at letter a.
- For each letter needed next, simulate rotating clockwise 1 step at a time, counting steps until the dial matches that letter.
- Separately simulate rotating counterclockwise 1 step at a time, counting steps until the dial matches that letter.
- Add the smaller of the 2 counts to a running total, then move the dial to the newly reached letter.
- Repeat for every letter in the word, and report the final running total.

![Simulating the rotation 1 step at a time in both directions repeats work that a direct distance formula would avoid.](../images/cf-731a-night-at-the-museum/1786376374085-156773905.png)

*Simulating the rotation 1 step at a time in both directions repeats work that a direct distance formula would avoid.*

**python**

```python
def brute_force(word):
    total = 0
    cur = ord('a')

    for ch in word:
        target = ord(ch)
        forward = 0
        pos = cur
        while pos != target:
            pos = (pos - ord('a') + 1) % 26 + ord('a')
            forward += 1
        backward = 0
        pos = cur
        while pos != target:
            pos = (pos - ord('a') - 1) % 26 + ord('a')
            backward += 1
        total += min(forward, backward)
        cur = target

    return total
```

**java**

```java
static int bruteForce(String word) {
    // Simulate rotating 1 step at a time in both directions for every
    // letter, counting steps until the target letter is reached.
    // Omitted here for brevity, mirrors the direct simulation shown in Python.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(string word) {
    // Simulate rotating 1 step at a time in both directions for every
    // letter, counting steps until the target letter is reached.
    // Omitted here for brevity, mirrors the direct simulation shown in Python.
    return 0;
}
```

### Why the code is written this way

- Both rotation directions are simulated directly, guaranteeing the correct minimum by construction.
- The dial position wraps using modular arithmetic, matching the cyclic alphabet exactly.
- This approach works correctly, but rotating step by step for every letter repeats work that a direct formula makes unnecessary.

---

## Analyze the Brute Force

Simulating every rotation step individually means the work for each letter can take up to 26 steps in the worst case, which, while not enormous on its own, is entirely unnecessary once a direct distance formula is available.

> **Time and Space Complexity**
> 
> Time: O(word length times 26), from simulating up to 26 rotation steps for every letter.  
> Space: O(1) additional space beyond the running total.

This motivates replacing the step by step simulation with a direct formula comparing the plain alphabet gap against 26 minus that gap.

---

## Optimize the Solution

For each consecutive pair of letters, compute the plain alphabet position difference directly, then compare it against 26 minus that difference, adding the smaller of the 2 to a running total.

- Start with the current letter set to a and a running total of 0.
- For each letter in the word, compute the plain alphabet position difference between the current letter and this letter.
- Compare that difference against 26 minus itself, and add the smaller of the 2 to the running total.
- Update the current letter to this letter, then move to the next letter in the word.
- Report the final running total once every letter has been processed.

---

## Optimized Solution

### Dry run for word ab

The current letter starts at a. The first needed letter is a itself, a plain difference of 0, so 0 seconds is added, and the current letter stays a. The next needed letter is b, a plain difference of 1, already smaller than 26 minus 1, so 1 second is added, giving a final total of 1 second.

### Why This Works

Since the dial always continues from wherever it currently is, the total cost only depends on consecutive letter pairs, and for any single pair, the 2 possible directions around the 26 letter cycle always sum to exactly 26 seconds combined. Taking the smaller of the plain difference and 26 minus that difference at every single pair, independently, therefore always produces the minimum possible total, since no earlier or later choice can ever make a locally worse direction become globally better.

![Comparing the plain alphabet gap against 26 minus itself, for every consecutive letter pair, directly gives the minimum total rotation time.](../images/cf-731a-night-at-the-museum/1786376375734-701677857.png)

*Comparing the plain alphabet gap against 26 minus itself, for every consecutive letter pair, directly gives the minimum total rotation time.*

### Code walkthrough

**python**

```python
def solve(word):
    total = 0
    cur = ord('a')

    for ch in word:
        diff = abs(ord(ch) - cur)
        total += min(diff, 26 - diff)
        cur = ord(ch)

    return total
```

**java**

```java
static int solve(String word) {
    int total = 0;
    int cur = 'a';

    for (char ch : word.toCharArray()) {
        int diff = Math.abs(ch - cur);
        total += Math.min(diff, 26 - diff);
        cur = ch;
    }
    return total;
}
```

**cpp**

```cpp
int solve(string word) {
    int total = 0;
    int cur = 'a';

    for (char ch : word) {
        int diff = abs(ch - cur);
        total += min(diff, 26 - diff);
        cur = ch;
    }
    return total;
}
```

---

## Further Optimization (If Possible)

Since every letter of the word is examined exactly once, with a constant amount of work per letter, this approach is already optimal, and no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> Every letter must be examined at least once to know the full word, which is already achieved in a single pass, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate rotation step by step) | O(word length times 26) | O(1) additional space | Correct but does unnecessary repeated work compared to a direct formula. |
| Cyclic minimum distance formula | O(word length) | O(1) additional space | The expected and correct approach, directly comparing the 2 possible directions at every step. |

---

## Key Takeaways

The core idea is that a wrap around alphabet always offers exactly 2 directions between any 2 letters that sum to a fixed total, so taking the smaller of the plain difference and 26 minus that difference, independently at every consecutive letter pair, always produces the minimum total rotation time.

### Common Mistakes

- Forgetting that the dial wraps around, and only ever considering 1 direction of rotation.
- Recomputing the difference from the start of the word each time instead of from the current position.
- Forgetting that the starting letter of the dial is a, not the first letter of the word itself.
- Mixing up which value represents the plain difference and which represents the wrap around alternative.

### Edge Cases

| Case | Detail |
|---|---|
| A word that starts with a | Correctly contributes 0 seconds for that first letter, since the dial already points there. |
| A word with repeated identical letters in a row | Correctly contributes 0 seconds for each repeated letter, since no rotation is needed. |
| A single letter word | Correctly handled, reducing directly to the distance from a to that 1 letter. |
| A letter exactly halfway around the cycle, such as n from a | Correctly treated as equally costly in either direction, both totaling 13. |

### Interview Tips

This problem rewards recognizing that a circular structure changes the notion of distance compared to a straight line, and that a fixed total between the 2 possible directions makes each step's choice independent of every other step. Clearly explaining why the 2 directions always sum to the cycle length demonstrates clean structural reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the dial could jump directly to any letter for a fixed cost instead of just rotating, think about how that would change whether the cyclic distance formula is still the best choice at every step.  
>   
> If they say what if the alphabet size were different from 26, think about how the same formula generalizes by simply replacing 26 with the new cycle length.  
>   
> If they say can you also report which direction was taken at each step, think about how comparing the 2 direction costs directly already tells you that.

### Interview Follow up Questions

- How would this approach generalize to a dial with a different number of positions instead of 26?
- How would you modify this approach to also report the exact sequence of rotation directions taken?
- What would change if rotating in 1 particular direction cost more per step than the other direction?
- Can you prove why choosing the shorter direction independently at each step never leads to a worse overall total?

### Pattern Connections

- Cyclic minimum distance, a pattern that appears whenever positions wrap around instead of lying on a straight line.
- Greedy independent choices, valid whenever a fixed total splits cleanly across steps that do not interact with each other.
- Reducing a simulation into a direct arithmetic comparison, a widely useful skill for avoiding unnecessary repeated work.

> **Complexity Summary**
> 
> The cyclic minimum distance formula runs in O(word length) time, from a single pass comparing 2 direction costs per consecutive letter pair, using O(1) additional space.

---

## Final Summary

- Pattern: cyclic minimum distance between consecutive letters.
- Core Idea: the 2 possible directions around a 26 letter cycle always sum to 26, so taking the smaller at every step is always optimal.
- Time: O(word length), from a single pass over the word.
- Space: O(1) additional space beyond the running total.
- Most Important Observation: only consecutive letter pairs matter, since the dial always continues from its current position.
- Interview Difficulty: beginner, a clean introduction to reasoning about distances on a cycle.
- One line memory trick: on a 26 letter cycle, the short way and the long way always add up to 26, so just take the shorter one.

---

# Practice in the code editor

## Problem

Grigoriy, like the hero of one famous comedy film, found a job as a night security guard at the museum. On the first night he received an embosser and was to take stock of the whole exposition.

An embosser is a special device that allows to print text on a plastic tape. Text is printed sequentially, character by character. The device consists of a wheel with the lowercase English letters written in a circle, a static pointer to the current letter, and a button that prints the chosen letter. In one move it is allowed to rotate the alphabetic wheel one step clockwise or counterclockwise. Initially, the static pointer points to the letter a. The letters a to z go around the circle in order, so the letter after z is a again, and the letter before a is z.

After Grigoriy adds a new item to the base he has to print its name on the plastic tape and attach it to the corresponding exhibit. It is not required to return the wheel to its initial position with the pointer on the letter a.

Our hero is afraid that some exhibits may become alive and start to attack him, so he wants to print the names as fast as possible. Help him find, for the given string, the minimum number of rotations of the wheel required to print it.

Notes:
- Pressing the print button costs nothing. Only rotations are counted.
- Printing the same letter twice in a row needs no rotation.

Input format:
The only line contains the name of the exhibit: a non-empty string of lowercase English letters.

Output format:
Print a single integer, the minimum number of rotations of the wheel needed to print the name.

## Examples

**Example 1**

```
Input:  name = "zeus"
Output: 18
```

From a to z: 1 rotation counterclockwise. From z to e: 5 rotations clockwise (z, a, b, c, d, e). From e to u: 10 rotations counterclockwise. From u to s: 2 rotations counterclockwise. The total is 1 + 5 + 10 + 2 = 18.
**Example 2**

```
Input:  name = "aaaaaaaaaaaaz"
Output: 1
```

The pointer already points at a, so the twelve letters a need no rotation. Moving from a to z takes 1 rotation counterclockwise.
**Example 3**

```
Input:  name = "a"
Output: 0
```

The pointer starts at a, so the letter can be printed without any rotation.

## Constraints

- `1 <= name.length <= 100`
- `The name consists only of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

Only consecutive letter pairs matter, since the dial always continues from where it is.

</details>

<details><summary>Hint 2</summary>

Between any 2 letters, the 2 possible directions always sum to 26.

</details>

<details><summary>Hint 3</summary>

Take the smaller of the plain difference and 26 minus that difference, at every step.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string word;
    cin >> word;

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
        String word = sc.next();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    word = input().strip()

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const word = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
zeus
```

Expected output:

```
18
```

