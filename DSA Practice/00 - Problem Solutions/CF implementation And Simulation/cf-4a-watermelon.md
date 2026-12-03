# Watermelon

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: math, brute-force, implementation · Category: CF implementation And Simulation

> Brute force search versus a one check parity and boundary rule. Learn to spot when a loop is not needed at all.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-4a-watermelon  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-4a-watermelon

## 1. Problem Statement

Pete and Billy have a watermelon. It weighs w kilograms. They want to cut it into two parts. Each part must weigh an even number of kilograms. Each part must also weigh more than zero kilograms. We need to find out if this kind of cut is possible.

![The watermelon is split into two parts. Both parts must be even and both must be positive.](../images/cf-4a-watermelon/1786228554157-559345289.png)

*The watermelon is split into two parts. Both parts must be even and both must be positive.*

| Field | Detail |
|---|---|
| Problem Summary | Given a number w. Check if w can be written as a plus b. Both a and b must be positive numbers. Both a and b must be even numbers. |
| Input | One integer w. This is the total weight of the watermelon. |
| Output | Print YES if such a split exists. Print NO if it does not exist. |
| Constraints | w is between 1 and 100. |
| Requirements | The two parts do not need to be equal in size. They only need to both be even and both be positive. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Parity check. One simple rule replaces the need for any search. |
| Difficulty | Beginner |
| Tags | Math, Brute Force, Implementation, Number Theory |
| Interview Focus | Spotting when a loop is not needed at all. The answer depends only on a simple property of the number. |

---

## 3. Understand the Problem

We are given w. We need two numbers a and b. Together they must add up to w. Both a and b must be even numbers. Both a and b must be greater than zero. The two parts do not have to be equal. For example 2 and 6 is a valid split of 8. So is 4 and 4.

> **A Simple Way to Picture This**
> 
> Think of the watermelon as many small pieces. Two friends want to share it. Each friend wants an even number of pieces. Each friend also wants at least some pieces. Neither friend will accept zero pieces. We just need to check if this kind of sharing is possible.

---

## 4. Understand with Examples

### Example: w = 8

8 is an even number. Try the smallest even part first. That part is 2. The other part becomes 6. 6 is also even and it is greater than zero. So the answer is YES. One valid split is 2 and 6. Another valid split is 4 and 4.

![For w = 8, taking Part A = 2 leaves Part B = 6, which is even and positive.](../images/cf-4a-watermelon/1786228556939-506413835.png)

*For w = 8, taking Part A = 2 leaves Part B = 6, which is even and positive.*

### Example: w = 3

3 is an odd number. Two even numbers always add up to an even number. They can never add up to an odd number. So the answer is NO right away. There is no need to check anything else.

### Example: w = 2

2 is an even number. But there is only one way to split 2 into two positive whole numbers. That way is 1 and 1. Neither part is even. So the answer is NO. This is a small case. It is easy to miss if we only check for even numbers.

![For w = 2, the only split is 1 + 1, and neither part is even. The answer is NO.](../images/cf-4a-watermelon/1786228559154-433622988.png)

*For w = 2, the only split is 1 + 1, and neither part is even. The answer is NO.*

### Example: w = 100

100 is even. It is also much bigger than 2. A valid split is 2 and 98. So the answer is YES.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Two even numbers always add up to an even number. So if w is odd the answer is NO straight away.  
>   
> Observation 2: If w is even we can try the smallest even part. That part is 2. The other part becomes w minus 2. This other part is always even too, because even minus even is even.  
>   
> Observation 3: The other part must also be greater than zero. So w minus 2 must be greater than zero. This means w must be greater than 2.  
>   
> Observation 4: Putting this together we get one simple rule. The answer is YES only when w is even and w is greater than 2.

This one rule is the full solution. We do not need to search for a split at all. The brute force method below tries many splits one by one. It helps us build trust in this simple rule before we use it directly.

![The full decision only needs two checks: is w odd, and is w greater than 2.](../images/cf-4a-watermelon/1786228561924-210904297.png)

*The full decision only needs two checks: is w odd, and is w greater than 2.*

---

## 6. Brute Force Solution

The simplest way to solve this is to try every possible even first part. For each first part we check if what remains is also a positive even number.

### Step by step algorithm

- Let first start at 2.
- Check every even value of first up to w minus 2.
- For each value compute second as w minus first.
- If second is greater than zero and second is even then a valid split exists. Print YES.
- If no value of first works then print NO.

![The brute force method walks through every possible even first part until one works.](../images/cf-4a-watermelon/1786228564494-468591703.png)

*The brute force method walks through every possible even first part until one works.*

**python**

```python
def can_split(w):
    # try every even first part, from 2 up to w minus 2
    for first in range(2, w - 1, 2):
        second = w - first
        # the second part must also be even and still positive
        if second > 0 and second % 2 == 0:
            return True
    return False


def main():
    w = int(input())
    print("YES" if can_split(w) else "NO")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static boolean canSplit(int w) {
        // try every even first part, from 2 up to w minus 2
        for (int first = 2; first <= w - 2; first += 2) {
            int second = w - first;
            // the second part must also be even and still positive
            if (second > 0 && second % 2 == 0) {
                return true;
            }
        }
        return false;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int w = sc.nextInt();
        System.out.println(canSplit(w) ? "YES" : "NO");
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool canSplit(int w) {
    // try every even first part, from 2 up to w minus 2
    for (int first = 2; first <= w - 2; first += 2) {
        int second = w - first;
        // the second part must also be even and still positive
        if (second > 0 && second % 2 == 0) {
            return true;
        }
    }
    return false;
}

int main() {
    int w;
    cin >> w;
    cout << (canSplit(w) ? "YES" : "NO") << "\n";
    return 0;
}
```

### Why the code is written this way

- The loop starts at 2 and only checks even numbers, because the smallest positive even number is 2.
- The loop stops before w minus 1. Any first part bigger than w minus 2 would leave zero or a negative number for the second part.
- The code checks the parity of second directly. This makes the method correct even without knowing the parity of w in advance.

---

## 7. Analyze the Brute Force

This method works because it tries every possible even first part. If any valid split exists this method will find it.

> **Time and Space Complexity**
> 
> Time: O(w). The loop can run up to w divided by 2 times.  
> Space: O(1). Only a few variables are used.

This method is already fast enough here because w is small. But it is still doing search work for a question that has a much simpler answer. Section 5 already showed us this simpler answer.

---

## 8. Optimize the Solution

We do not need to search for a split. We only need to check one specific split. That split uses 2 as the first part.

- If w is odd then print NO right away.
- If w is even then check w minus 2.
- w minus 2 is always even when w is even.
- w minus 2 is positive only when w is greater than 2.
- So the full answer depends on just two checks.

---

## 9. Optimized Solution

### Dry run for w = 8

w is 8. Is 8 even? Yes. Is 8 greater than 2? Yes. So the answer is YES. This matches what we found by hand in section 4.

### Why This Works

Every even number greater than 2 can always be split using 2 and that number minus 2. The second part is always even and always positive in this case. There is nothing left to search for.

![The optimized method needs just one check: is w even and greater than 2.](../images/cf-4a-watermelon/1786228566956-452002910.png)

*The optimized method needs just one check: is w even and greater than 2.*

### Code walkthrough

**python**

```python
def main():
    w = int(input())
    # a positive even split exists exactly when w is even and bigger than 2
    print("YES" if w % 2 == 0 and w > 2 else "NO")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int w = sc.nextInt();
        // a positive even split exists exactly when w is even and bigger than 2
        System.out.println((w % 2 == 0 && w > 2) ? "YES" : "NO");
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int w;
    cin >> w;
    // a positive even split exists exactly when w is even and bigger than 2
    cout << ((w % 2 == 0 && w > 2) ? "YES" : "NO") << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method above already runs in constant time. There is no more algorithm work to remove. The only thing left is a small style change. We can check even numbers using a bitwise AND instead of the modulo operator.

### Bitwise parity check

w % 2 == 0 and (w & 1) == 0 mean the same thing for a number that is zero or more. The last bit of any even number is always 0. This does not change the speed of the method. But some interviewers like to see this trick.

> **Why There Is Only One Real Rule Here**
> 
> Some problems like FizzBuzz have many rules that can overlap. This problem only has one rule, and that rule is about even numbers. There is also one boundary check, and that check is w greater than 2. So further optimization here is mostly about writing style. It is not about reducing more algorithm work.

---

## 11. Complexity Comparison

![Both methods reach the same answer, but the optimized method does it in constant time.](../images/cf-4a-watermelon/1786228569688-797588288.png)

*Both methods reach the same answer, but the optimized method does it in constant time.*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (search every split) | O(w) | O(1) | Correct and fast enough here since w is at most 100, but it shows you have not spotted the underlying rule yet. |
| Optimized (parity plus bound check) | O(1) | O(1) | The expected answer. It shows the problem needs no search at all. |

---

## 12. Key Takeaways

The main idea here is turning a search into a simple check. Instead of trying every split we think about what any valid split must look like. This includes the parity of the sum and a minimum size. This turns the whole problem into just two checks.

### Common Mistakes

![Checking only for evenness misses w = 2. The correct check also needs w greater than 2.](../images/cf-4a-watermelon/1786228571917-652801886.png)

*Checking only for evenness misses w = 2. The correct check also needs w greater than 2.*

- Checking only if w is even. This misses the case w equals 2. For w equals 2 the only split is 1 and 1, and neither part is even.
- Assuming the two parts must be equal. The problem never asks for equal parts. 2 and 6 is just as valid as 4 and 4 for w equals 8.
- Using greater than or equal to zero for the second part. This would wrongly accept a part with zero weight.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| w = 1 | Odd and too small. Answer is NO. |
| w = 2 | Even, but the only split is 1 and 1, and neither part is even. Answer is NO. This is the key edge case for this problem. |
| w = 4 | Smallest w that actually works. Split is 2 and 2. Answer is YES. |
| Any odd w, for example 99 | Always NO, no matter how big w is. Two even numbers can never add up to an odd number. |
| w = 100 (upper limit) | Even and well above 2. Answer is YES. |

### Interview Tips

This problem is often used as a warm up question. Interviewers want to see if you think about parity first. They do not want to see you jump straight into a loop. Saying the rule out loud before writing any code is a strong signal. You can say something like this. Two even numbers always add up to an even number. So we only need one leftover part to be a positive even number.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you do this without a loop, think about the parity check plus the lower bound check.  
> If they say what if the parts had to be equal, think about a different rule. In that case you would just check if w is divisible by 4.  
> If they say what if there were three parts instead of two, think about how the same style of reasoning still applies, but the boundary case changes.

### Interview Follow up Questions

- What would change if the two parts had to be exactly equal in weight?
- How would you count the number of different valid splits, instead of just answering yes or no?
- What if the problem allowed any number of parts, not just two, each still required to be even and positive?
- Can you solve this using only bitwise operators, with no modulo or division at all?

### Pattern Connections

- Any question that asks if a number can be written as a sum with a given property. Reasoning about the property, here parity, replaces an explicit search.
- Parity based case splits in general. Many simple math problems become easy once you look for a pattern like odd versus even.
- Boundary reasoning, like the w greater than 2 check. The same kind of care applies whenever a value must stay positive after subtracting a fixed amount.

> **Complexity Summary**
> 
> The optimized method runs in O(1) time and O(1) space. This is as fast as this problem can possibly be solved, because the answer only depends on two simple properties of a single number.

---

## 13. Final Summary

- Pattern: parity check with a boundary condition. No search is needed.
- Core Idea: if w is even and greater than 2, splitting off 2 always leaves a valid positive even second part. If w is odd or equal to 2, no split can work.
- Time: O(1) for the optimized method. O(w) for the brute force search.
- Space: O(1) for both methods.
- Most Important Observation: w equals 2 is the one even value that still fails, because its only split, 1 and 1, is not even. Do not let the parity check alone fool you.
- Interview Difficulty: easy on the surface, but the w equals 2 edge case is exactly the kind of detail that separates a careful answer from a rushed one.
- One line memory trick: even and more than two means yes.

---

# Practice in the code editor

## Problem

One hot summer day Pete and his friend Billy decided to buy a watermelon. They chose the biggest and ripest one, and the scales showed w kilos.

Pete and Billy are great fans of even numbers, so they want to divide the watermelon into two parts so that each part weighs an even number of kilos. The two parts do not have to be equal. Each of them must get a part of positive weight, and the two parts together must weigh exactly w kilos.

Help them find out whether they can divide the watermelon the way they want.

Notes:
- If w is odd, two even parts can never add up to it.
- If w = 2, the only split into two positive parts is 1 + 1, and 1 is odd.
- Every even w of at least 4 works, for example as 2 + (w - 2).

Input format: a single line with one integer w, the weight of the watermelon.

Output format: print "YES" if the watermelon can be divided into two parts, each of positive even weight, otherwise print "NO".

## Examples

**Example 1**

```
Input:  w = 8
Output: YES
```

The watermelon can be split into 2 and 6 kilos, or into 4 and 4 kilos. Both parts are even and positive.
**Example 2**

```
Input:  w = 3
Output: NO
```

3 is odd, and two even numbers always add up to an even number.
**Example 3**

```
Input:  w = 2
Output: NO
```

The only split into two positive parts is 1 and 1, and 1 is not even.

## Constraints

- `1 <= w <= 100`

## Hints

<details><summary>Hint 1</summary>

Think about what makes a number equal to the sum of two positive even numbers.

</details>

<details><summary>Hint 2</summary>

If w is odd it is impossible right away. Two even numbers always add up to an even number.

</details>

<details><summary>Hint 3</summary>

If w is even try the smallest even part first. That part is 2. Then check if the rest of the weight, w minus 2, is still positive.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int w;
    cin >> w;

    // Write your solution here.
    // Print "YES" if w can be split into two positive even parts, otherwise "NO".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int w = sc.nextInt();

        // Write your solution here.
        // Print "YES" if w can be split into two positive even parts, otherwise "NO".
    }
}

```

**python**

```python
def main():
    w = int(input())

    # Write your solution here.
    # Print "YES" if w can be split into two positive even parts, otherwise "NO".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const w = parseInt(data[0]);

// Write your solution here.
// Print "YES" if w can be split into two positive even parts, otherwise "NO".

```

## Sample test cases

**Test 1**

Input:

```
8
```

Expected output:

```
YES
```
**Test 2**

Input:

```
4
```

Expected output:

```
YES
```
**Test 3**

Input:

```
3
```

Expected output:

```
NO
```

