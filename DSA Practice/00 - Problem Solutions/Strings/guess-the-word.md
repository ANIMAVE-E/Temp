# Guess the Word

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: interactive, strings, game theory, math · Category: Strings

> Brute force to optimized: guessing words one by one versus eliminating candidates by match count with a minimax choice.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/guess-the-word  
Code editor: https://algorithmxlr8.io/solve-dsa/guess-the-word

## 1. Problem Statement

**Problem Summary:** A secret six letter word was chosen from a list. Each guess tells you how many positions match the secret. Find the secret within the allowed number of guesses.

| Aspect | Detail |
|---|---|
| Input | A list of unique six letter words and a Master object |
| Feedback | guess(word) returns the number of positions where word equals the secret |
| Key Insight | The secret must match every guessed word in exactly the reported number of positions, so each answer removes many candidates |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Interactive feedback after every guess | Keep a shrinking candidate set |
| A small fixed guess budget | Each guess must split the candidates well |
| Worst case over hidden answers | Minimax: pick the guess with the smallest largest group |

---

## 3. Understand the Problem

When guess(w) returns k, the secret is some word that agrees with w in exactly k positions. Any candidate that does not agree with w in exactly k positions cannot be the secret and can be discarded. Repeating this with each new guess shrinks the candidate list quickly. Which word to guess decides how quickly: a good guess splits the candidates into many small groups by match count, so whatever the answer is, few candidates remain.

> **Analogy: Mastermind**
> 
> In the board game Mastermind you place a guess and get feedback about how many pegs are right. A good player keeps only the codes that would have produced exactly that feedback, and picks the next guess that rules out the most codes in the worst case.

---

## 4. Understand with Examples

### Example: words = [ccbazz, eiowzz, abcczz, acckzz], secret acckzz

guess(ccbazz) = 3. eiowzz and abcczz match ccbazz in 2 positions, so they are removed. Only acckzz is left and the next guess wins.

### Example: A family like aaaaab, aaaaac, aaaaad, ...

Every pair matches in 5 positions, so a guess only removes itself. Guessing in order needs one guess per word, which shows why the choice of guess matters.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: If the secret matched w in k positions, it must match w in exactly k positions, by definition.  
>   
> Observation 2: Words that match the guess in a different number of positions can be removed safely.  
>   
> Observation 3: Guessing a word that splits the candidates evenly by match count removes the most words in the worst case.

This turns blind guessing into a focused search that shrinks the candidate set after every call.

---

## 6. Brute Force Solution

Guess every word in order until the secret is found. It ignores the feedback, so it can need as many guesses as there are words.

**python**

```python
class Solution:
    def findSecretWord(self, words, master):
        for w in words:
            if master.guess(w) == 6:
                return
```

**java**

```java
class Solution {
    public void findSecretWord(String[] words, Master master) {
        for (String w : words) {
            if (master.guess(w) == 6) return;
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    void findSecretWord(vector<string>& words, Master& master) {
        for (string& w : words) {
            if (master.guess(w) == 6) return;
        }
    }
};
```

### Why the code is written this way

- Each word is tried exactly once.
- A return value of 6 means every position matched, so it is the secret.
- The match counts for wrong guesses are thrown away.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** Up to n guesses, n <= 100, but only 10 to 30 are allowed.  
> **Space:** O(1).

**Limitation:** it can use up to 100 guesses while only 10 to 30 are allowed. The feedback from every wrong guess carries information that we are wasting.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Keep the list of candidates. Before each guess, choose the candidate w that minimises the size of the largest group when all candidates are grouped by match(w, candidate). Call guess(w). If it returns 6, stop. Otherwise keep only the candidates whose match with w equals the returned value. In the worst case this minimax rule shrinks the list far faster than guessing in order, so 10 guesses are enough for 100 words on the official tests.

Filter by match count after every guess, and choose guesses by minimax over the match count groups.

---

## 9. Optimized Solution

### Dry run for words = [ccbazz, eiowzz, abcczz, acckzz], secret = acckzz (guessing the first candidate)

| Guess | Result | Candidates kept | Why |
|---|---|---|---|
| ccbazz | 3 | [acckzz] | eiowzz and abcczz match ccbazz in 2 positions |
| acckzz | 6 | done | secret found in 2 guesses |

**python**

```python
class Solution:
    def findSecretWord(self, words, master):
        def match(a, b):
            return sum(x == y for x, y in zip(a, b))

        cand = list(words)
        while cand:
            best, best_worst = cand[0], len(cand) + 1
            for w in cand:
                groups = [0] * 7
                for v in cand:
                    groups[match(w, v)] += 1
                worst = max(groups[:6])
                if worst < best_worst:
                    best, best_worst = w, worst
            k = master.guess(best)
            if k == 6:
                return
            cand = [v for v in cand if v != best and match(best, v) == k]
```

**java**

```java
import java.util.*;

class Solution {
    private int match(String a, String b) {
        int k = 0;
        for (int i = 0; i < 6; i++) if (a.charAt(i) == b.charAt(i)) k++;
        return k;
    }

    public void findSecretWord(String[] words, Master master) {
        List<String> cand = new ArrayList<>(Arrays.asList(words));
        while (!cand.isEmpty()) {
            String best = cand.get(0);
            int bestWorst = Integer.MAX_VALUE;
            for (String w : cand) {
                int[] groups = new int[7];
                for (String v : cand) groups[match(w, v)]++;
                int worst = 0;
                for (int i = 0; i < 6; i++) worst = Math.max(worst, groups[i]);
                if (worst < bestWorst) {
                    bestWorst = worst;
                    best = w;
                }
            }
            int k = master.guess(best);
            if (k == 6) return;
            List<String> next = new ArrayList<>();
            for (String v : cand) if (!v.equals(best) && match(best, v) == k) next.add(v);
            cand = next;
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    int match(const string& a, const string& b) {
        int k = 0;
        for (int i = 0; i < 6; i++) if (a[i] == b[i]) k++;
        return k;
    }
public:
    void findSecretWord(vector<string>& words, Master& master) {
        vector<string> cand = words;
        while (!cand.empty()) {
            string best = cand[0];
            int bestWorst = INT_MAX;
            for (auto& w : cand) {
                int groups[7] = {0};
                for (auto& v : cand) groups[match(w, v)]++;
                int worst = *max_element(groups, groups + 6);
                if (worst < bestWorst) {
                    bestWorst = worst;
                    best = w;
                }
            }
            int k = master.guess(best);
            if (k == 6) return;
            vector<string> next;
            for (auto& v : cand) if (v != best && match(best, v) == k) next.push_back(v);
            cand = next;
        }
    }
};
```

### Why This Works

The secret always matches the guessed word in exactly the returned number of positions, so it is never filtered out and the loop must eventually guess it. Choosing the guess whose largest match group is smallest guarantees the biggest worst case reduction for the next round, which is what keeps the number of guesses within the budget.

> **Time and Space Complexity**
> 
> **Time:** O(n^2) per round to evaluate all guesses, with at most allowedGuesses rounds.  
> **Space:** O(n) for the candidate list.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Guess every word in order | Up to n guesses | O(1) | Fails the guess budget. |
| Filter by match count, guess first candidate | Usually few guesses, bad worst case | O(n) | Good idea, still beatable by adversarial lists. |
| Filter + minimax guess | O(n^2) per round | O(n) | Recommended. |

---

## 11. Key Takeaways

Interactive search problems reward using every piece of feedback: keep only what is consistent with all answers so far, and pick the next query to minimise the worst case that can remain.

### Common Mistakes

- Ignoring the result of a wrong guess.
- Keeping the guessed word itself in the candidate list.
- Counting the 6 match group when computing the worst case, which is the winning outcome, not a remaining group.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Only one word | Guess it immediately. |
| All words differ in every position | Every wrong guess returns 0 and removes only words that match it somewhere. |
| Words that pairwise match in 5 positions | Each guess removes only itself; the minimax choice cannot do better, and this is why the budget is at least 10. |

### Interview Tips

Explain the invariant first: the secret is always among the candidates. Then explain how you pick the guess. The invariant is what makes the solution clearly correct.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you do it without the O(n^2) scan"**, think: guess a random candidate, or the one with the most common letters per position; both work well in practice.

### Interview Follow-up Questions

- Why does guessing a random candidate usually work?
- How would you prove an upper bound on the number of guesses for minimax?
- How does Mastermind's Knuth algorithm relate to this?

### Pattern Connections

- Mastermind style minimax search.
- Bulls and Cows (match feedback between two strings).
- Guess Number Higher or Lower (interactive search with feedback).

> **Complexity Summary**
> 
> Blind guessing uses up to n guesses; filtering with a minimax choice costs O(n^2) per round and fits the guess budget.

---

## 12. Final Summary

- **Pattern:** interactive elimination search.
- **Filter:** keep words with match(guess, word) == answer.
- **Choose:** the guess with the smallest worst case group.
- **Invariant:** the secret is always a candidate.

---

# Practice in the code editor

## Problem

You are given an array of unique strings words where words[i] is six letters long. One word of words was chosen as a secret word.

You are also given the helper object Master. You may call Master.guess(word) where word is a six-letter-long string, and it must be from words. Master.guess(word) returns:
- -1 if word is not from words, or
- an integer representing the number of exact matches (value and position) of your guess to the secret word.

There is a parameter allowedGuesses for each test case where allowedGuesses is the maximum number of times you can call Master.guess(word).

For each test case, you should call Master.guess with the secret word without exceeding the maximum number of allowed guesses. You will get:
- "Either you took too many guesses, or you did not find the secret word." if you called Master.guess more than allowedGuesses times or if you did not call Master.guess with the secret word, or
- "You guessed the secret word correctly." if you called Master.guess with the secret word with the number of calls to Master.guess less than or equal to allowedGuesses.

The test cases are generated such that you can guess the secret word with a reasonable strategy (other than using the bruteforce method).

On LeetCode this problem is interactive. On this website it is made deterministic: your program receives the words, the secret and allowedGuesses, and must simulate this elimination strategy. Keep a list of candidates, starting with all words in input order. Repeatedly guess the first candidate. If it matches all 6 letters, stop. Otherwise, if it matched k letters, keep only the candidates (other than the guessed word) that match the guessed word in exactly k positions. Print every guessed word, then the result message.

Input format: the first line is n. The second line has the n words separated by spaces. The third line is the secret. The fourth line is allowedGuesses.

Output format: every guessed word on its own line, in order, followed by one line with the result message: "You guessed the secret word correctly." if the secret was guessed within allowedGuesses guesses, otherwise "Either you took too many guesses, or you did not find the secret word."

## Examples

**Example 1**

```
Input:  secret = "acckzz", words = ["acckzz","ccbazz","eiowzz","abcczz"], allowedGuesses = 10
Output: "acckzz"
"You guessed the secret word correctly."
```

The first candidate is "acckzz", which is the secret, so one guess is enough.
**Example 2**

```
Input:  secret = "hamada", words = ["hamada","khaled"], allowedGuesses = 10
Output: "hamada"
"You guessed the secret word correctly."
```

The first candidate "hamada" is the secret.
**Example 3**

```
Input:  secret = "acckzz", words = ["ccbazz","eiowzz","abcczz","acckzz"], allowedGuesses = 10
Output: "ccbazz"
"acckzz"
"You guessed the secret word correctly."
```

Guessing "ccbazz" gives 3 matches with the secret. "eiowzz" and "abcczz" match "ccbazz" in only 2 positions, so they cannot be the secret and are removed. "acckzz" matches "ccbazz" in 3 positions and stays, and it is the next guess.

## Constraints

- `1 <= words.length <= 100`
- `words[i].length == 6`
- `words[i] consist of lowercase English letters.`
- `All the strings of words are unique.`
- `secret exists in words.`
- `10 <= allowedGuesses <= 30`

## Hints

<details><summary>Hint 1</summary>

After a guess with k matches, the secret must match that guess in exactly k positions.

</details>

<details><summary>Hint 2</summary>

Use that fact to throw away every candidate that does not, which can shrink the list a lot.

</details>

<details><summary>Hint 3</summary>

To shrink it fastest, guess the word whose worst case remaining group is smallest (minimax).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4
acckzz ccbazz eiowzz abcczz
acckzz
10
```

Expected output:

```
acckzz
You guessed the secret word correctly.
```
**Test 2**

Input:

```
2
hamada khaled
hamada
10
```

Expected output:

```
hamada
You guessed the secret word correctly.
```
**Test 3**

Input:

```
4
ccbazz eiowzz abcczz acckzz
acckzz
10
```

Expected output:

```
ccbazz
acckzz
You guessed the secret word correctly.
```

