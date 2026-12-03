# Way Too Long Words

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: strings, implementation, simulation · Category: CF implementation And Simulation

> Replacing a counting loop with simple length arithmetic to shorten long words.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-71a-way-too-long-words  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-71a-way-too-long-words

## 1. Problem Statement

We are given a list of words. Some words are very long. For every word that has more than 10 letters we must shorten it. The short form keeps the first letter and the last letter. In between we write the count of the letters we removed. Words with 10 letters or fewer are printed exactly as they are.

![Every word is checked against the length 10 rule before deciding what to print.](../images/cf-71a-way-too-long-words/1786228669456-461315471.png)

*Every word is checked against the length 10 rule before deciding what to print.*

| Field | Detail |
|---|---|
| Problem Summary | Given n words. For each word with more than 10 letters print the first letter, the count of middle letters, and the last letter joined together. Print all other words unchanged. |
| Input | First an integer n. Then n words, one on each line. |
| Output | n lines. Each line is either the original word or its short form. |
| Constraints | 1 to 100 words. Each word has 1 to 100 lowercase letters. |
| Requirements | Only words with more than 10 letters get shortened. Words with exactly 10 letters stay unchanged. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | String length check with a simple rebuild of the word. |
| Difficulty | Beginner |
| Tags | Strings, Implementation, Simulation |
| Interview Focus | Handling string indices correctly, and using length arithmetic instead of a manual counting loop. |

---

## 3. Understand the Problem

A word like localization has 12 letters. That is more than 10. So we shorten it. We keep the first letter, l. We keep the last letter, n. In between the original word had 10 more letters. So the short form is l10n. A word like word has only 4 letters. That is not more than 10. So we print it exactly as it is.

> **A Simple Way to Picture This**
> 
> Think of a long word as a train. The first letter is the engine. The last letter is the caboose. Everything in between is just a count of how many carriages the train has. We do not need to know what each carriage looks like. We only need to know how many there are.

---

## 4. Understand with Examples

### Example: localization

localization has 12 letters. 12 is more than 10. The first letter is l. The last letter is n. The middle letters number 12 minus 2, which is 10. The short form is l10n.

![localization becomes l10n by keeping the first and last letter and counting what is left.](../images/cf-71a-way-too-long-words/1786228671419-186089061.png)

*localization becomes l10n by keeping the first and last letter and counting what is left.*

### Example: word

word has 4 letters. 4 is not more than 10. So the word is printed exactly as it is, with no shortening at all.

![Short words like word are printed unchanged because their length is not more than 10.](../images/cf-71a-way-too-long-words/1786228673900-106426609.png)

*Short words like word are printed unchanged because their length is not more than 10.*

### Example: internationalization

This word has 20 letters. The first letter is i. The last letter is n. The middle count is 20 minus 2, which is 18. The short form is i18n.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: The rule only cares about the total length of the word, not what the letters actually are.  
>   
> Observation 2: If the length is 10 or less we do nothing at all.  
>   
> Observation 3: If the length is more than 10 we need exactly three pieces. The first letter. The last letter. The count of everything in between.  
>   
> Observation 4: The count of the middle letters is always the total length minus 2, because we remove the first letter and the last letter from that count.

This means we never need to look at the middle letters at all. We only need to know how many of them there are. The brute force method below still loops through them one by one, just to build confidence. The optimized method skips the loop completely.

![A word of length exactly 10 stays unchanged. A word of length 11 already needs shortening.](../images/cf-71a-way-too-long-words/1786228677107-809182935.png)

*A word of length exactly 10 stays unchanged. A word of length 11 already needs shortening.*

---

## 6. Brute Force Solution

The direct way to solve this is to count the middle letters by walking through them one at a time.

### Step by step algorithm

- Read the word.
- If its length is 10 or less print it unchanged and stop here.
- Otherwise start a counter at 0.
- Walk through every letter except the first and the last, adding 1 to the counter each time.
- Print the first letter, then the counter, then the last letter, all joined together.

![The brute force method counts the middle letters one at a time using a loop.](../images/cf-71a-way-too-long-words/1786228681580-174562796.png)

*The brute force method counts the middle letters one at a time using a loop.*

**python**

```python
def abbreviate(word):
    if len(word) <= 10:
        return word
    # count the middle letters one by one
    count = 0
    for i in range(1, len(word) - 1):
        count += 1
    return word[0] + str(count) + word[-1]


def main():
    n = int(input())
    for _ in range(n):
        word = input()
        print(abbreviate(word))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static String abbreviate(String word) {
        if (word.length() <= 10) {
            return word;
        }
        // count the middle letters one by one
        int count = 0;
        for (int i = 1; i < word.length() - 1; i++) {
            count++;
        }
        return word.charAt(0) + String.valueOf(count) + word.charAt(word.length() - 1);
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = Integer.parseInt(sc.nextLine().trim());
        for (int i = 0; i < n; i++) {
            String word = sc.nextLine();
            System.out.println(abbreviate(word));
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string abbreviate(const string& word) {
    if ((int)word.size() <= 10) {
        return word;
    }
    // count the middle letters one by one
    int count = 0;
    for (int i = 1; i < (int)word.size() - 1; i++) {
        count++;
    }
    return word[0] + to_string(count) + word[word.size() - 1];
}

int main() {
    int n;
    cin >> n;
    cin.ignore();
    for (int i = 0; i < n; i++) {
        string word;
        getline(cin, word);
        cout << abbreviate(word) << "\n";
    }
    return 0;
}
```

### Why the code is written this way

- The loop runs from index 1 to the second last index, which skips the first and last letters exactly once each.
- The counter only ever counts, it never stores the actual letters, because we do not need them.
- The length check happens first, so short words never enter the counting loop at all.

---

## 7. Analyze the Brute Force

This method works because it counts precisely the letters that sit between the first and the last letter, one by one, so the count can never be wrong.

> **Time and Space Complexity**
> 
> Time: O(length of the word) for each word, since the loop visits every middle letter once.  
> Space: O(1) beyond the word itself, since only a counter is used.

This is already fast, since words here are at most 100 letters long. But the loop is doing work we do not actually need, because the count of middle letters can be worked out directly from the length.

---

## 8. Optimize the Solution

We already know the total length of the word. The first letter and the last letter are always exactly 2 letters. So the middle letter count is simply the length minus 2. There is no need to loop at all.

- Take the word and find its length.
- If the length is 10 or less print the word unchanged.
- Otherwise the middle count is the length minus 2.
- Print the first letter, the middle count, and the last letter together.

---

## 9. Optimized Solution

### Dry run for localization

localization has 12 letters. 12 is more than 10. The middle count is 12 minus 2, which is 10. The result is l10n, the same answer we found by hand.

### Why This Works

Counting how many letters sit between two positions is the same as subtracting those two positions from the total length. We do not need to visit the letters to know how many there are.

![The optimized method finds the middle letter count directly from the word length, with no loop needed.](../images/cf-71a-way-too-long-words/1786228688057-639673610.png)

*The optimized method finds the middle letter count directly from the word length, with no loop needed.*

### Code walkthrough

**python**

```python
def abbreviate(word):
    if len(word) <= 10:
        return word
    # the middle letter count is just the length minus the first and last letter
    return word[0] + str(len(word) - 2) + word[-1]


def main():
    n = int(input())
    for _ in range(n):
        print(abbreviate(input()))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static String abbreviate(String word) {
        if (word.length() <= 10) {
            return word;
        }
        // the middle letter count is just the length minus the first and last letter
        return word.charAt(0) + String.valueOf(word.length() - 2) + word.charAt(word.length() - 1);
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = Integer.parseInt(sc.nextLine().trim());
        for (int i = 0; i < n; i++) {
            System.out.println(abbreviate(sc.nextLine()));
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string abbreviate(const string& word) {
    if ((int)word.size() <= 10) {
        return word;
    }
    // the middle letter count is just the length minus the first and last letter
    return word[0] + to_string((int)word.size() - 2) + word[word.size() - 1];
}

int main() {
    int n;
    cin >> n;
    cin.ignore();
    for (int i = 0; i < n; i++) {
        string word;
        getline(cin, word);
        cout << abbreviate(word) << "\n";
    }
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already runs in constant time for each word, aside from reading the word itself. There is no algorithm work left to remove. The only thing left is to make sure very long input is read efficiently, which most standard input methods already handle well at this input size.

> **Why There Is Only One Real Rule Here**
> 
> This problem has exactly one condition, the length check, and one formula, length minus 2. There is nothing left to combine or simplify further. Further optimization here would only be about code style, not about doing less work.

---

## 11. Complexity Comparison

| Solution | Time per word | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (count middle letters with a loop) | O(length of word) | O(1) | Correct, but shows you have not spotted that the count can be found directly from the length. |
| Optimized (length minus 2) | O(1) | O(1) | The expected answer. It shows the count never needed a loop at all. |

---

## 12. Key Takeaways

The core idea is that we do not always need to inspect data to know a property of it. Here we needed a count, and a count can often come from simple arithmetic instead of a loop.

### Common Mistakes

![Using the full word length instead of length minus 2 gives the wrong count.](../images/cf-71a-way-too-long-words/1786228695009-758479305.png)

*Using the full word length instead of length minus 2 gives the wrong count.*

- Forgetting to subtract 2 from the length, which counts the first and last letters as if they were also middle letters.
- Using less than 10 instead of less than or equal to 10 for the unchanged case, which wrongly shortens a word that is exactly 10 letters long.
- Mixing up the first and last letter when building the short form, especially in languages where string indexing starts differently.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Word of length 1 | Printed unchanged, since 1 is not more than 10. |
| Word of length 10 | Printed unchanged. This is the key edge case for this problem. |
| Word of length 11 | Shortened. The middle count is 9. |
| Very long word, for example 100 letters | Shortened normally. The middle count is 98. |

### Interview Tips

This problem rewards noticing that a count can be computed instead of collected. Interviewers often ask a quick follow up question here, such as what happens with unicode characters, to see if you think about how length is measured in different languages.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid the loop entirely, think about using the word length directly.  
> If they say what if the rule used a different letter count than 10, think about replacing the fixed number with a variable threshold.  
> If they say what about very long input, think about reading all lines at once instead of one at a time.

### Interview Follow up Questions

- What would change if the threshold was a value other than 10?
- How would you handle a word with uppercase letters mixed in?
- Could you solve this without ever computing the word length directly, using pointers from both ends instead?
- What is the time complexity if you had to process a million words?

### Pattern Connections

- Any problem where a count between two positions can be computed from a length instead of a loop.
- String compression problems, where a run of repeated characters is replaced by the character and a count.
- Two pointer problems, where the first and last positions of a sequence are treated specially and everything in between is summarized.

> **Complexity Summary**
> 
> The optimized method runs in O(1) extra time per word, beyond reading the word itself. This is as fast as this problem can be solved, since every letter of the input word must be read at least once.

---

## 13. Final Summary

- Pattern: replace a count you would normally collect with a loop by simple length arithmetic.
- Core Idea: the number of middle letters in a word is always its length minus 2, since the first and last letters are fixed.
- Time: O(1) extra work for the optimized method. O(length of word) for the brute force count.
- Space: O(1) for both methods.
- Most Important Observation: words with exactly 10 letters are not shortened. Only words with more than 10 letters are shortened.
- Interview Difficulty: easy, but a great small example of replacing a loop with arithmetic.
- One line memory trick: keep the ends, count what is left, and skip the loop.

---

# Practice in the code editor

## Problem

Sometimes some words like "localization" or "internationalization" are so long that writing them many times in one text is quite tiresome.

Let's consider a word too long if its length is strictly more than 10 characters. All too long words should be replaced with a special abbreviation.

This abbreviation is made like this: we write down the first and the last letter of the word, and between them we write the number of letters between the first and the last letters. That number is written in the decimal system and does not contain any leading zeroes.

Thus, "localization" will be spelt as "l10n", and "internationalization" will be spelt as "i18n".

You are asked to automate the process of changing the words with abbreviations. All too long words should be replaced by the abbreviation, and the words that are not too long should not undergo any changes.

Notes:
- A word with exactly 10 letters is not too long, so it is printed unchanged.

Input format:
The first line contains an integer n. Each of the following n lines contains one word.

Output format:
Print n lines. The i-th line must contain the result of replacing the i-th word from the input.

## Examples

**Example 1**

```
Input:  words = ["word","localization","internationalization","pneumonoultramicroscopicsilicovolcanoconiosis"]
Output: word
l10n
i18n
p43s
```

word has 4 letters, so it stays as it is. localization has 12 letters: first letter l, last letter n and 10 letters between them, giving l10n. internationalization has 20 letters, giving i18n. The last word has 45 letters, so 43 letters lie between p and s, giving p43s.
**Example 2**

```
Input:  words = ["abcdefghijk"]
Output: a9k
```

The word has 11 letters, which is more than 10. The first letter is a, the last is k and there are 9 letters between them.
**Example 3**

```
Input:  words = ["abcdefghij"]
Output: abcdefghij
```

The word has exactly 10 letters, so it is not too long and is printed unchanged.

## Constraints

- `1 <= n <= 100`
- `1 <= length of each word <= 100`
- `Each word consists of lowercase Latin letters`

## Hints

<details><summary>Hint 1</summary>

If a word has 10 letters or fewer, print it exactly as it is.

</details>

<details><summary>Hint 2</summary>

For a longer word, you need the first letter, the last letter, and a count of everything in between.

</details>

<details><summary>Hint 3</summary>

The count of the middle letters is always the word length minus 2. You do not need to loop through them.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    cin.ignore();
    for (int i = 0; i < n; i++) {
        string word;
        getline(cin, word);

        // Write your solution here.
        // If word length is more than 10, print the first letter, the count
        // of the middle letters, and the last letter, joined together.
        // Otherwise print the word unchanged.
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
        int n = Integer.parseInt(sc.nextLine().trim());
        for (int i = 0; i < n; i++) {
            String word = sc.nextLine();

            // Write your solution here.
            // If word length is more than 10, print the first letter, the count
            // of the middle letters, and the last letter, joined together.
            // Otherwise print the word unchanged.
        }
    }
}

```

**python**

```python
def main():
    n = int(input())
    for _ in range(n):
        word = input()

        # Write your solution here.
        # If word length is more than 10, print the first letter, the count
        # of the middle letters, and the last letter, joined together.
        # Otherwise print the word unchanged.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
for (let i = 1; i <= n; i++) {
    const word = lines[i];

    // Write your solution here.
    // If word length is more than 10, print the first letter, the count
    // of the middle letters, and the last letter, joined together.
    // Otherwise print the word unchanged.
}

```

## Sample test cases

**Test 1**

Input:

```
1
word
```

Expected output:

```
word
```
**Test 2**

Input:

```
1
localization
```

Expected output:

```
l10n
```
**Test 3**

Input:

```
4
word
localization
internationalization
pneumonoultramicroscopicsilicovolcanoconiosis
```

Expected output:

```
word
l10n
i18n
p43s
```

