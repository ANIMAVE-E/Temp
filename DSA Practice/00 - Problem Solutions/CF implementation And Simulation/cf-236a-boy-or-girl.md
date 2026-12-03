# Boy or Girl

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: strings, hash-table, implementation · Category: CF implementation And Simulation

> Counting distinct letters with a set, instead of manually comparing every letter to every other letter.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-236a-boy-or-girl  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-236a-boy-or-girl

## 1. Problem Statement

We are given a nickname made only of lowercase letters. Count how many different letters appear in it, ignoring how many times each one repeats. If that count of different letters is odd, print IGNORE HIM!. If it is even, print CHAT WITH HER!.

![Count the distinct letters in the name, then check if that count is odd or even.](../images/cf-236a-boy-or-girl/1786229045703-605029138.png)

*Count the distinct letters in the name, then check if that count is odd or even.*

| Field | Detail |
|---|---|
| Problem Summary | Given a name, count its distinct letters. Print IGNORE HIM! if that count is odd, otherwise print CHAT WITH HER!. |
| Input | One line, a name made only of lowercase English letters. |
| Output | Either the text IGNORE HIM! or the text CHAT WITH HER!, exactly as written. |
| Constraints | The name has between 1 and 100 letters. |
| Requirements | Repeated letters only count once. Two names with the same set of distinct letters always give the same answer. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Counting distinct elements. |
| Difficulty | Beginner |
| Tags | Strings, Hash Table, Implementation |
| Interview Focus | Using a set to count distinct values in one pass, instead of comparing every letter to every earlier letter by hand. |

---

## 3. Understand the Problem

The name can have repeated letters, but repeats do not matter. We only care about which letters show up at all, at least once. Once we know how many different letters appear, the rest of the problem is just checking if that number is odd or even.

> **A Simple Way to Picture This**
> 
> Imagine writing every different letter of the name once on a whiteboard, crossing out any letter you have already written before you write it again. When you are done, count how many letters are left on the board. That count is what decides the final answer.

---

## 4. Understand with Examples

### Example: wjmzbmr

The letters here are w, j, m, z, b, m, r. The letter m repeats, but it only counts once. The different letters are w, j, m, z, b, r, which is 6 letters, an even number. The answer is CHAT WITH HER!.

![wjmzbmr has 6 distinct letters, an even count.](../images/cf-236a-boy-or-girl/1786229049097-136105196.png)

*wjmzbmr has 6 distinct letters, an even count.*

### Example: xiaodao

The letters here are x, i, a, o, d, a, o. The letters a and o each repeat once, but they only count once each. The different letters are x, i, a, o, d, which is 5 letters, an odd number. The answer is IGNORE HIM!.

![xiaodao has 5 distinct letters, an odd count.](../images/cf-236a-boy-or-girl/1786229052148-267719828.png)

*xiaodao has 5 distinct letters, an odd count.*

### Example: a single letter, like a

Only one distinct letter appears, which is odd. The answer is IGNORE HIM!.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: The order of the letters in the name never matters, only which letters appear at all.  
>   
> Observation 2: A letter that repeats many times should still only be counted once.  
>   
> Observation 3: This is exactly what a set data structure is built for, storing values while automatically ignoring duplicates.  
>   
> Observation 4: Once we have the distinct letters in a set, the size of that set is the count we need, and checking odd or even is a single remainder check.

![Only new letters are counted, letters already seen are skipped.](../images/cf-236a-boy-or-girl/1786229055925-431184042.png)

*Only new letters are counted, letters already seen are skipped.*

This means the whole problem is really about counting distinct letters, and the odd or even check at the end is the easy part.

---

## 6. Brute Force Solution

A direct way to count distinct letters is to go through the name one letter at a time, and for each letter, check whether it has already appeared earlier in the name.

### Step by step algorithm

- Keep a growing list of letters seen so far, starting empty.
- For each letter in the name, check every letter already in the seen list.
- If the current letter matches one already in the list, skip it.
- If it does not match any letter already in the list, add it to the list.
- At the end, the size of the list is the distinct letter count.

![The brute force method compares each letter against every letter already recorded.](../images/cf-236a-boy-or-girl/1786229058109-488389650.png)

*The brute force method compares each letter against every letter already recorded.*

**python**

```python
def main():
    name = input()
    seen = []
    for ch in name:
        # check every earlier letter one at a time
        already_seen = False
        for prev in seen:
            if prev == ch:
                already_seen = True
                break
        if not already_seen:
            seen.append(ch)
    distinct = len(seen)
    print("CHAT WITH HER!" if distinct % 2 == 0 else "IGNORE HIM!")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String name = sc.nextLine();
        List<Character> seen = new ArrayList<>();
        for (char ch : name.toCharArray()) {
            boolean alreadySeen = false;
            for (char prev : seen) {
                if (prev == ch) {
                    alreadySeen = true;
                    break;
                }
            }
            if (!alreadySeen) seen.add(ch);
        }
        int distinct = seen.size();
        System.out.println(distinct % 2 == 0 ? "CHAT WITH HER!" : "IGNORE HIM!");
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string name;
    cin >> name;
    vector<char> seen;
    for (char ch : name) {
        bool alreadySeen = false;
        for (char prev : seen) {
            if (prev == ch) {
                alreadySeen = true;
                break;
            }
        }
        if (!alreadySeen) seen.push_back(ch);
    }
    int distinct = (int)seen.size();
    cout << (distinct % 2 == 0 ? "CHAT WITH HER!" : "IGNORE HIM!") << "\n";
    return 0;
}
```

### Why the code is written this way

- The inner loop stops as soon as a match is found, since there is no need to keep checking once we know the letter is not new.
- A plain list is used to store seen letters, and membership is checked by comparing one at a time.
- The final distinct count only depends on how many letters ended up in the seen list, never on their order.

---

## 7. Analyze the Brute Force

This method is correct, since every letter is checked against every previously seen letter before being added, so no letter is ever counted twice.

> **Time and Space Complexity**
> 
> Time: O(n squared) in the worst case, since each new letter may need to be compared against every letter seen so far.  
> Space: O(n), for the list of seen letters.

Since the name has at most 100 letters, this is still fast enough here. But checking each letter against a growing list one at a time is more work than necessary, when a set can check membership directly.

---

## 8. Optimize the Solution

A set data structure stores values while automatically ignoring anything already stored. Putting every letter of the name into a set, one at a time, naturally leaves only the distinct letters behind.

- Put every letter of the name into a set.
- The set keeps only one copy of each distinct letter, duplicates never increase its size.
- The size of the set is exactly the distinct letter count.
- Check if that size is odd or even to decide the final answer.

---

## 9. Optimized Solution

### Dry run for xiaodao

Adding x, i, a, o, d, a, o to a set keeps only x, i, a, o, d, since the second a and second o are already present. The set size is 5, which is odd, giving IGNORE HIM!., matching what we found by hand.

### Why This Works

A set is built specifically to never store the same value twice. Adding every letter of the name to a set, in any order, always leaves exactly the distinct letters behind, with no extra comparison work needed from us.

![A set automatically keeps only distinct letters, its size is the answer we need.](../images/cf-236a-boy-or-girl/1786229060466-480728564.png)

*A set automatically keeps only distinct letters, its size is the answer we need.*

### Code walkthrough

**python**

```python
def main():
    name = input()
    distinct = len(set(name))
    print("CHAT WITH HER!" if distinct % 2 == 0 else "IGNORE HIM!")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String name = sc.nextLine();
        Set<Character> distinct = new HashSet<>();
        for (char ch : name.toCharArray()) {
            distinct.add(ch);
        }
        System.out.println(distinct.size() % 2 == 0 ? "CHAT WITH HER!" : "IGNORE HIM!");
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string name;
    cin >> name;
    set<char> distinct(name.begin(), name.end());
    cout << (distinct.size() % 2 == 0 ? "CHAT WITH HER!" : "IGNORE HIM!") << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since the alphabet only has 26 letters, this problem is already about as fast as it can be. A set built from a name of at most 100 letters is essentially instant, and there is no meaningful further speedup available.

> **Why There Is Only One Real Rule Here**
> 
> This problem has exactly one thing to compute, the distinct letter count, followed by one simple odd or even check. There is nothing left to combine or simplify beyond using a set instead of manual comparisons.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (manual comparison list) | O(n squared) | O(n) | Correct, and fine at this size, but shows unfamiliarity with sets. |
| Optimized (set based counting) | O(n) | O(n) | The expected answer, using the right data structure for the job. |

---

## 12. Key Takeaways

The core idea is recognizing a distinct counting problem and reaching for a set immediately, instead of writing manual duplicate checking by hand.

### Common Mistakes

- Counting the total length of the name instead of the number of distinct letters, which gives the wrong answer whenever any letter repeats.
- Forgetting that repeats should only count once, and accidentally counting every occurrence of a letter instead.
- Printing the wrong exact text, since the output must match IGNORE HIM! or CHAT WITH HER! exactly, including punctuation.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A name with only one letter | 1 distinct letter, which is odd, answer is IGNORE HIM!. |
| A name where every letter is the same, like aaaa | 1 distinct letter, still odd, answer is IGNORE HIM!. |
| A name using all 26 letters at least once | 26 distinct letters, which is even, answer is CHAT WITH HER!. |
| Shortest and longest allowed names | The same logic applies regardless of length, only the distinct letter count matters. |

### Interview Tips

This problem is a quick check for whether a set feels like a natural first tool for a distinct counting task. Reaching for a set immediately, rather than writing a manual comparison loop, is the stronger and faster answer here.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid the nested comparison loop, think about using a set to track seen letters.  
> If they say what if the name could contain uppercase letters too, think about whether uppercase and lowercase versions of the same letter should count as the same or different.  
> If they say what if we needed the actual list of distinct letters, not just the count, think about simply reading the set's contents directly.

### Interview Follow up Questions

- What would change if uppercase and lowercase letters were treated as different?
- How would you find which single letter appears the most times in the name?
- Can you solve this without any extra data structure, using only the fact that there are just 26 possible letters?
- What if the name could contain digits or symbols as well as letters?

### Pattern Connections

- Any problem asking for a count of distinct values, where a set is the natural first tool to reach for.
- Anagram and character frequency problems, which also rely on tracking which characters appear and how often.
- Problems where a fixed, small alphabet, like 26 letters, hints that a simple boolean array can replace a general set.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(n) space, where n is the length of the name, a single pass building a set.

---

## 13. Final Summary

- Pattern: distinct value counting using a set.
- Core Idea: put every letter into a set, its final size is the number of distinct letters, then check if that size is odd or even.
- Time: O(n) for the optimized method. O(n squared) for the brute force manual comparison method.
- Space: O(n) for both methods, at most 26 distinct letters are ever stored.
- Most Important Observation: repeated letters never add to the distinct count, only which letters appear at all matters.
- Interview Difficulty: easy, a clean example of using a set instead of writing manual duplicate checks.
- One line memory trick: put every letter in a set, then just check if its size is odd or even.

---

# Practice in the code editor

## Problem

Many users of online forums use photos of beautiful girls as avatars, so it is hard to tell whether the person behind a nickname is a boy or a girl. Our hero once chatted with a "girl" for a long time and later found out that it was a boy, so he came up with a simple method to tell the gender of a user from the user name alone.

The method is: count the number of distinct characters in the user name. If that number is odd, the user is a male. If that number is even, the user is a female.

You are given the user name. Determine the gender with this method. If the user is a female, print "CHAT WITH HER!". If the user is a male, print "IGNORE HIM!".

Note that only distinct letters matter. For example, the name "aa" has one distinct letter (an odd number), so the answer is "IGNORE HIM!", while "ab" has two distinct letters, so the answer is "CHAT WITH HER!".

Input format: a single line containing the user name, a non empty string of lowercase English letters.

Output format: print exactly "CHAT WITH HER!" (without the quotes) if the number of distinct letters is even, otherwise print exactly "IGNORE HIM!".

## Examples

**Example 1**

```
Input:  name = "wjmzbmr"
Output: "CHAT WITH HER!"
```

The distinct letters are w, j, m, z, b and r. That is 6 letters, an even number, so the answer is "CHAT WITH HER!".
**Example 2**

```
Input:  name = "xiaodao"
Output: "IGNORE HIM!"
```

The distinct letters are x, i, a, o and d. That is 5 letters, an odd number, so the answer is "IGNORE HIM!".
**Example 3**

```
Input:  name = "aa"
Output: "IGNORE HIM!"
```

There is only one distinct letter, a. One is odd, so the answer is "IGNORE HIM!".

## Constraints

- `1 <= length of the name <= 100`
- `the name consists of lowercase English letters only`

## Hints

<details><summary>Hint 1</summary>

Repeated letters should only be counted once.

</details>

<details><summary>Hint 2</summary>

A set data structure automatically keeps only one copy of each value added to it.

</details>

<details><summary>Hint 3</summary>

Put every letter of the name into a set, then check if the set's size is odd or even.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string name;
    cin >> name;

    // Write your solution here.
    // Print "IGNORE HIM!" if the count of distinct letters is odd,
    // otherwise print "CHAT WITH HER!".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String name = sc.nextLine();

        // Write your solution here.
        // Print "IGNORE HIM!" if the count of distinct letters is odd,
        // otherwise print "CHAT WITH HER!".
    }
}

```

**python**

```python
def main():
    name = input()

    # Write your solution here.
    # Print "IGNORE HIM!" if the count of distinct letters is odd,
    # otherwise print "CHAT WITH HER!".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const name = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Print "IGNORE HIM!" if the count of distinct letters is odd,
// otherwise print "CHAT WITH HER!".

```

## Sample test cases

**Test 1**

Input:

```
wjmzbmr
```

Expected output:

```
CHAT WITH HER!
```
**Test 2**

Input:

```
xiaodao
```

Expected output:

```
IGNORE HIM!
```

