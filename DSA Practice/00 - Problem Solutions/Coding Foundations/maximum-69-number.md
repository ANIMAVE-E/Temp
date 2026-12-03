# Maximum 69 Number

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: math, greedy · Category: Coding Foundations

> Brute force to optimized: trying every flip versus a single greedy left to right pass, then a pure arithmetic version with no extra space.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-69-number  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-69-number

## 1. Problem Statement

**Problem Summary:** Given a positive number whose digits are only 6s and 9s, change at most one digit, and only from 6 to 9, to make the number as large as possible.

![](../images/maximum-69-number/1784750539838-260344282.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given num, a positive integer whose digits are only 6s and 9s, change at most one digit from 6 to 9 (never the other way) to produce the largest possible number. |
| Input | num, a positive integer whose digits are all 6s and 9s. |
| Output | An integer: the largest value obtainable after at most one 6-to-9 flip. |
| Constraints | 1 <= num <= 10^4, and every digit of num is either 6 or 9. |
| Requirements | There is no array or list to mutate in place, num is a single integer, and there is no sequence of outputs whose order needs to stay stable, the answer is one number. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy choice driven by place value: the most significant digit that can be improved should always be the one that gets changed. |
| Difficulty | Beginner |
| Tags | Math, Greedy |
| Interview Focus | Recognizing that only the leftmost 6 ever matters, then dropping the extra O(d) space used by a digit array in favor of pure place value arithmetic. |

---

## 3. Understand the Problem

You are given a positive number **num** whose digits are only 6s and 9s. You may change **at most one digit**, and only a 6 can become a 9 (never the other way around). Return the largest number you can produce.

> **Analogy: The Scoreboard With Two Flip Panels**
> 
> Picture an old mechanical scoreboard where every digit is a flip panel that can only show a 6 or a 9. You are allowed exactly one flip, from 6 to 9. The panel furthest to the left is worth the most, the same way the thousands digit matters more than the ones digit. So the single best move is always to flip the **leftmost panel that currently shows a 6**, since that gives the biggest possible jump in value.

![](../images/maximum-69-number/1784622625988-298161875.png)

*The one rule that solves this problem*

---

## 4. Understand with Examples

### Example: num = 9669

| Position (left to right) | Digit | Leftmost 6? | Why |
|---|---|---|---|
| 1 | 9 | No | Not a 6, so it can never be flipped regardless of position. |
| 2 | 6 | Yes, this is the one to flip | This is the first, most significant, 6 encountered, flipping it produces the biggest possible increase. |
| 3 | 6 | No, comes after the leftmost 6 | Flipping this one instead would only affect a smaller place value, producing a smaller final number. |
| 4 | 9 | No | Not a 6, so it can never be flipped regardless of position. |

Flipping position 2 gives **9969**. Flipping position 3 instead would only give 9699, a smaller number, which is exactly why only the leftmost 6 matters.

### Example: num = 9996

| Position (left to right) | Digit | Leftmost 6? | Why |
|---|---|---|---|
| 1 | 9 | No | Not a 6. |
| 2 | 9 | No | Not a 6. |
| 3 | 9 | No | Not a 6. |
| 4 | 6 | Yes, the only 6 present | Being the only 6 in the number, it is automatically also the leftmost one. |

There is only one 6 to flip, giving **9999**.

### Example: num = 9999

There is no 6 anywhere in this number, so nothing can be changed. The answer is simply the number itself: **9999**. This is the edge case worth checking directly, since the change is optional, not required.

---

## 5. How Should We Think?

Before writing any code, it helps to reason about what actually decides the best move here.

> 💡 **How Should We Think?**
> 
> Observation 1: Every digit position has a fixed place value, and a digit further to the left always represents a bigger place value than one to its right.  
>   
> Observation 2: Only one flip is allowed, from 6 to 9, so the real question is which single 6, if any, gives the biggest possible increase.  
>   
> Observation 3: Flipping any 6 always adds the exact same amount, 3 times that digit's place value, since 9 minus 6 is always 3.  
>   
> Observation 4: Since place value only depends on position, the flip with the biggest place value, the leftmost 6, always wins or ties. There is never a reason to consider any other 6.

That reasoning alone already rules out trying every 6, only the leftmost one is ever worth touching.

---

## 6. Brute Force Solution

The most literal way to solve this is to try flipping **every single 6** one at a time, build the resulting number for each attempt, and keep whichever one turned out largest.

### Step by step algorithm

- Break num into its individual digits.
- For every digit that is a 6, build a full candidate number with just that one 6 flipped to a 9.
- Convert each candidate back into a number and compare it against the best one seen so far.
- Return the largest candidate found (or num itself, if it had no 6 at all).

![](../images/maximum-69-number/1784622629417-142933889.png)

*Brute force flow: try flipping every 6, keep the best result*

**python**

```python
def maximum69_number(num):
    digits = list(str(num))          # break the number into individual characters
    best = num                       # start with no change as a valid candidate
    for i in range(len(digits)):
        if digits[i] == '6':          # try flipping this particular 6
            candidate = digits.copy()  # work on a fresh copy so other 6s stay untouched
            candidate[i] = '9'
            best = max(best, int(''.join(candidate)))  # rebuild the number and compare
    return best                       # the largest candidate seen, or num itself if no 6 existed


if __name__ == "__main__":
    num = 9669
    print(maximum69_number(num))
```

**java**

```java
import java.util.*;

public class Main {
    int maximum69Number(int num) {
        char[] digits = Integer.toString(num).toCharArray();  // break the number into individual characters
        int best = num;                                       // start with no change as a valid candidate
        for (int i = 0; i < digits.length; i++) {
            if (digits[i] == '6') {                            // try flipping this particular 6
                char[] candidate = digits.clone();             // work on a fresh copy so other 6s stay untouched
                candidate[i] = '9';
                best = Math.max(best, Integer.parseInt(new String(candidate))); // rebuild and compare
            }
        }
        return best;                                            // the largest candidate seen, or num itself
    }

    public static void main(String[] args) {
        int num = 9669;
        Main solution = new Main();
        System.out.println(solution.maximum69Number(num));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maximum69Number(int num) {
    string digits = to_string(num);   // break the number into individual characters
    int best = num;                    // start with no change as a valid candidate
    for (int i = 0; i < (int)digits.size(); i++) {
        if (digits[i] == '6') {         // try flipping this particular 6
            string candidate = digits;   // work on a fresh copy so other 6s stay untouched
            candidate[i] = '9';
            best = max(best, stoi(candidate)); // rebuild the number and compare
        }
    }
    return best;                        // the largest candidate seen, or num itself
}

int main() {
    int num = 9669;
    cout << maximum69Number(num) << endl;
    return 0;
}
```

### Why the code is written this way

- A fresh copy of the digit list is made for every candidate flip, specifically so flipping one 6 never accidentally affects any other 6 still being considered.
- best starts at num itself, not 0, since the problem explicitly allows leaving the number completely unchanged when it contains no 6.
- Candidates are compared as integers, not as text, avoiding subtle bugs from comparing numbers of different lengths as strings.

---

## 7. Analyze the Brute Force

This works because it never guesses, it tries every legal single-flip move and directly compares the results, so the true maximum is always found.

> **Time and Space Complexity**
> 
> **Time:** O(d squared), where d is the number of digits. Up to d different 6s can be flipped, and rebuilding a candidate number costs O(d) each time.  
> **Space:** O(d) for the digit list and whichever candidate is currently being built.

**Limitation:** trying every 6 is unnecessary work. Because a digit further to the left always represents a bigger place value, flipping the leftmost 6 always produces a result at least as large as flipping any 6 to its right. There is no case where checking the other 6s changes the answer.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every 6 is unnecessary: a digit further left always has a bigger place value than one further right, so no 6 to the right of the leftmost one can ever produce a bigger result.  
>   
> What it wastes: the brute force rebuilds and compares up to d full candidate numbers, when d minus 1 of those comparisons can never actually win.  
>   
> Can the search stop early: yes, the very first 6 encountered while scanning left to right is guaranteed to be the best possible flip.  
>   
> Do we still need to try every digit after that: no, once the leftmost 6 is flipped, nothing left to the right can beat it, so the scan can stop immediately.  
>   
> The core idea: scan left to right, flip the first 6 found, stop immediately.

Since the leftmost 6 always gives the best (or tied for best) result, the search does not need to consider every 6 at all. The optimization is to scan digits from left to right and stop the very first time a 6 is found.

This turns a problem that was trying **d different candidates** into a problem that only ever builds **one** candidate.

---

## 9. Optimized Solution

Scan the digits from left to right. The moment a 6 shows up, flip it to a 9 and stop scanning immediately, there is nothing left to gain by continuing.

### Dry run for num = 9669

| Step | Digit checked | Action | Why |
|---|---|---|---|
| 1 | Position 1 is 9 | Not a 6, keep scanning | Only a 6 can ever be flipped, so a 9 is simply skipped. |
| 2 | Position 2 is 6 | Flip to 9 and stop | This is the leftmost 6, so it is guaranteed to be the best possible flip, continuing further could not improve it. |

![](../images/maximum-69-number/1784622631439-275257132.png)

*Optimized flow: stop at the first 6 found*

**python**

```python
def maximum69_number(num):
    digits = list(str(num))       # break the number into individual characters
    for i in range(len(digits)):
        if digits[i] == '6':       # the leftmost 6 carries the most place value, flip it
            digits[i] = '9'
            break                  # no need to look any further, this is already optimal
    return int(''.join(digits))    # rebuild the number from the possibly changed digits


if __name__ == "__main__":
    num = 9669
    print(maximum69_number(num))
```

**java**

```java
import java.util.*;

public class Main {
    int maximum69Number(int num) {
        char[] digits = Integer.toString(num).toCharArray();  // break the number into individual characters
        for (int i = 0; i < digits.length; i++) {
            if (digits[i] == '6') {                            // the leftmost 6 carries the most place value, flip it
                digits[i] = '9';
                break;                                          // no need to look any further, this is already optimal
            }
        }
        return Integer.parseInt(new String(digits));           // rebuild the number from the possibly changed digits
    }

    public static void main(String[] args) {
        int num = 9669;
        Main solution = new Main();
        System.out.println(solution.maximum69Number(num));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maximum69Number(int num) {
    string digits = to_string(num);   // break the number into individual characters
    for (int i = 0; i < (int)digits.size(); i++) {
        if (digits[i] == '6') {        // the leftmost 6 carries the most place value, flip it
            digits[i] = '9';
            break;                      // no need to look any further, this is already optimal
        }
    }
    return stoi(digits);               // rebuild the number from the possibly changed digits
}

int main() {
    int num = 9669;
    cout << maximum69Number(num) << endl;
    return 0;
}
```

### Why This Works

This works because place value strictly decreases moving right, so the leftmost 6 always represents the largest possible gain available. Once it is flipped, every remaining digit, 6 or 9, is guaranteed to represent a smaller place value, so continuing the scan could never improve the result, only waste time confirming what is already known.

| Case | What Happens | Result |
|---|---|---|
| No 6 anywhere in num | The loop finishes without ever flipping anything | num is returned unchanged |
| At least one 6 present | The loop flips the first 6 it encounters, the leftmost and most significant one, then stops | The largest possible single-flip result |

### Code walkthrough

- The scan explicitly moves left to right, index 0 upward, matching the order digits are stored in the string, which is also most significant to least significant.
- break is used the instant a 6 is flipped, specifically because continuing the scan cannot possibly improve the answer, only waste time.
- Rebuilding the number from the digit array at the end works correctly whether or not any flip actually happened.

> **Time and Space Complexity**
> 
> **Time:** O(d), one left to right pass over the digits at most.  
> **Space:** O(d) for the digit array built from the number.

---

## 10. Further Optimization (If Possible)

The optimized solution still allocates a digit array (or string) of length d just to scan it once. That allocation can be skipped entirely by working with **place values directly on the integer**, using only division and multiplication by powers of 10.

**Intuition:** the place value of the leading digit can be found by repeatedly dividing by 10 until nothing is left. From there, checking each digit from the most significant place down to the ones place just needs one division and one modulo, no array required. The moment a 6 is found, adding 3 times that place value (since 9 minus 6 is 3) produces the flipped number directly.

### Dry run for num = 9669

| Step | Place value | Digit at this place | Action | Why |
|---|---|---|---|---|
| 1 | 1000 | 9 | Not a 6, move to the next place value | Only a 6 can be flipped, so a 9 is simply skipped and the next smaller place value is checked. |
| 2 | 100 | 6 | Found it, return 9669 plus 3 times 100 | Adding 3 times this place value is mathematically identical to changing this one digit from 6 to 9. |

![](../images/maximum-69-number/1784622633241-847505060.png)

*Further optimization: pure place value arithmetic, no array*

**python**

```python
def maximum69_number(num):
    place_value = 1
    temp = num
    while temp > 0:                 # find the largest place value present, no string built at all
        place_value *= 10
        temp //= 10
    place_value //= 10               # step back one, now it matches the leading digit's place
    while place_value > 0:
        digit = (num // place_value) % 10   # extract just this one digit, most significant first
        if digit == 6:
            return num + 3 * place_value     # 9 minus 6 is 3, this jumps straight to the flipped value
        place_value //= 10
    return num                                # no 6 found, the number is already maximal


if __name__ == "__main__":
    num = 9669
    print(maximum69_number(num))
```

**java**

```java
import java.util.*;

public class Main {
    int maximum69Number(int num) {
        int placeValue = 1;
        int temp = num;
        while (temp > 0) {                  // find the largest place value present, no string built at all
            placeValue *= 10;
            temp /= 10;
        }
        placeValue /= 10;                    // step back one, now it matches the leading digit's place
        while (placeValue > 0) {
            int digit = (num / placeValue) % 10;   // extract just this one digit, most significant first
            if (digit == 6) {
                return num + 3 * placeValue;         // 9 minus 6 is 3, this jumps straight to the flipped value
            }
            placeValue /= 10;
        }
        return num;                                  // no 6 found, the number is already maximal
    }

    public static void main(String[] args) {
        int num = 9669;
        Main solution = new Main();
        System.out.println(solution.maximum69Number(num));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maximum69Number(int num) {
    int placeValue = 1;
    int temp = num;
    while (temp > 0) {                  // find the largest place value present, no string built at all
        placeValue *= 10;
        temp /= 10;
    }
    placeValue /= 10;                    // step back one, now it matches the leading digit's place
    while (placeValue > 0) {
        int digit = (num / placeValue) % 10;   // extract just this one digit, most significant first
        if (digit == 6) {
            return num + 3 * placeValue;         // 9 minus 6 is 3, this jumps straight to the flipped value
        }
        placeValue /= 10;
    }
    return num;                                  // no 6 found, the number is already maximal
}

int main() {
    int num = 9669;
    cout << maximum69Number(num) << endl;
    return 0;
}
```

### Code walkthrough

- The first while loop exists purely to discover how many digits num has, expressed as its largest place value, without ever converting the number to a string.
- Extracting a digit via (num / placeValue) % 10 pulls out exactly one digit at a time, most significant first, using only integer division and modulo.
- Returning num + 3 * placeValue instead of rebuilding the whole number works because adding 3 times a 6's place value is mathematically identical to changing that one digit from 6 to 9, since 9 minus 6 equals 3.

> **Time and Space Complexity**
> 
> **Time:** O(d), still a linear scan over the digit places.  
> **Space:** O(1) extra, since no digit array or string is ever built, a genuine improvement over the O(d) space used by the earlier two solutions.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (try every 6) | O(d squared) | O(d) | Not applicable, single integer output | Correct but wasteful; mainly useful to demonstrate understanding before optimizing. |
| Optimized (stop at leftmost 6) | O(d) | O(d) | Not applicable, single integer output | Good default answer, shows the place value greedy insight directly. |
| Further optimized (place value arithmetic, no array) | O(d) | O(1) | Not applicable, single integer output | Best answer if the interviewer specifically asks for O(1) extra space. |

---

## 12. Key Takeaways

The core pattern here is recognizing that **place value ordering decides greediness**: whenever digits differ in significance, acting on the most significant one first is always at least as good as any other choice, so there is never a reason to explore further once that first opportunity is found. This same reasoning shows up constantly in digit and place value problems.

### Common Mistakes

- Flipping every 6 instead of just the leftmost one, which can produce a smaller number than necessary.
- Forgetting that the change is optional, a number with no 6 at all should be returned unchanged.
- Rebuilding the number incorrectly after editing a digit array, for example forgetting to convert characters back to integers.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A number made entirely of 9s | Nothing can be flipped, so the number is returned completely unchanged. |
| A number with only one digit (a single 6 or a single 9) | Either that one digit flips (the 6 case) or nothing changes (the 9 case); the general logic handles both without any special casing. |
| The 6 is already in the leftmost position | Only that one digit changes, since it is both the first and only 6 encountered while scanning. |

### Interview Tips

This problem is a good test of whether you reach for brute force first or spot the greedy shortcut immediately. Explaining **why** the leftmost digit dominates, rather than just stating it, is what separates a memorized answer from real understanding, and it is exactly the kind of reasoning interviewers want to hear out loud.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid trying every 6"**, think: scan left to right and stop at the first one, since place value ordering makes it always optimal.  
> If the interviewer says **"can you do this with O(1) extra space"**, think: work directly with place value arithmetic, division and modulo, instead of a digit array or string.  
> If the interviewer says **"what if more than one flip were allowed"**, think: the same place value ordering still applies, just flip the leftmost k sixes instead of only one.

### Interview Follow-up Questions

- Can you solve this without ever converting the number to a string or digit array?
- What would change if up to k flips were allowed instead of just one?
- What if the allowed flip were 9 to 6 instead of 6 to 9, minimizing instead of maximizing?
- Can you prove why the leftmost 6 is always at least as good as any other choice, not just state it?
- How would the approach change if the digits were not guaranteed to only be 6s and 9s?

### Pattern Connections

- Any problem where a single bounded edit, one swap, one flip, one increment, should be applied at the most significant position available, since place value ordering makes that always optimal.
- Greedy digit manipulation problems in general, where trying every option is a safe brute force fallback but the leftmost, most significant choice usually dominates.
- Place value arithmetic tricks, extracting digits with division and modulo, editing a digit via addition instead of rebuilding a string, that reappear in many math heavy interview problems.
- Early termination, stopping the moment the provably optimal move is found, as a broader pattern for greedy algorithms in general.

> **Complexity Summary**
> 
> The brute force runs in O(d squared) time. Both optimizations bring that down to O(d) time. The further optimization additionally drops space from O(d) down to O(1), by working directly with place value arithmetic instead of ever building a digit array.

---

## 13. Final Summary

- **Pattern:** greedy choice driven by place value, the most significant available option always wins.
- **Core Idea:** only the leftmost 6 ever needs to be flipped, since place value strictly decreases moving right and a flip always adds the same 3 times its place value.
- **Time:** O(d squared) for the brute force, O(d) for both optimized versions.
- **Space:** O(d) for the first two versions, O(1) for the further optimized place value arithmetic version.
- **Most Important Observation:** this problem only looks like it needs trying every option; in reality exactly one digit, the leftmost 6, ever needs to be touched.
- **Interview Difficulty:** easy on the surface, the real test is explaining why the leftmost digit dominates rather than just asserting it.
- **One line memory trick:** leftmost 6 wins, always, stop the moment you find it.

---

# Practice in the code editor

## Problem

You are given a positive integer num consisting only of digits 6 and 9.

Return the maximum number you can get by changing at most one digit (6 becomes 9, and 9 becomes 6).

Changing a 9 into a 6 can only make the number smaller, and changing a 6 into a 9 makes it larger, more so the further left the digit is. You are also allowed to change nothing at all, which is the best choice when every digit is already 9.

Input format: A single line containing the integer num.

Output format: Print a single integer, the maximum number you can get.

## Examples

**Example 1**

```
Input:  num = 9669
Output: 9969
```

Changing the first digit results in 6669. Changing the second digit results in 9969. Changing the third digit results in 9699. Changing the fourth digit results in 9666. The maximum number is 9969.
**Example 2**

```
Input:  num = 9996
Output: 9999
```

Changing the last digit 6 to 9 results in the maximum number.
**Example 3**

```
Input:  num = 9999
Output: 9999
```

It is better not to apply any change.

## Constraints

- `1 <= num <= 10^4`
- `num consists of only 6 and 9 digits`

## Hints

<details><summary>Hint 1</summary>

Only the leftmost 6 is worth changing — it sits in the highest place value, so flipping it gives the biggest possible increase.

</details>

<details><summary>Hint 2</summary>

Reading the number as a string (rather than doing arithmetic) makes it easy to find and replace that one digit.

</details>

<details><summary>Hint 3</summary>

If there's no 6 at all, the number is already the maximum — print it unchanged.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string num;
    cin >> num;

    // Write your solution here.
    // Print the maximum number after changing at most one digit 6 to 9.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String num = sc.next();

        // Write your solution here.
        // Print the maximum number after changing at most one digit 6 to 9.
    }
}

```

**python**

```python
def main():
    num = input().strip()

    # Write your solution here.
    # Print the maximum number after changing at most one digit 6 to 9.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const num = data[0].trim();

// Write your solution here.
// Print the maximum number after changing at most one digit 6 to 9.

```

## Sample test cases

**Test 1**

Input:

```
9669
```

Expected output:

```
9969
```
**Test 2**

Input:

```
9996
```

Expected output:

```
9999
```
**Test 3**

Input:

```
9999
```

Expected output:

```
9999
```

