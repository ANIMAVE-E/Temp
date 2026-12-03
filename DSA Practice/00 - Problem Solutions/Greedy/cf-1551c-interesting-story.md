# Interesting Story

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: greedy, sorting, strings · Category: Greedy

> Select the maximum number of words such that some single letter occurs strictly more often across them combined than every other letter, using greedy scoring tried independently over each of the 5 possible candidate letters.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1551c-interesting-story  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1551c-interesting-story

## Problem Statement

A collection of words, each consisting only of the first 5 lowercase letters of the alphabet, is given. A story is formed by selecting some of these words, and it is called interesting if there exists 1 specific letter that occurs, across every selected word combined, strictly more times than every other letter combined. Determine the maximum number of words that can be selected to form an interesting story, or report 0 if no non empty interesting story can be formed.

![Selecting the maximum number of words such that 1 specific letter appears strictly more often across all of them combined than every other letter put together.](../images/cf-1551c-interesting-story/1786360094514-673765703.png)

*Selecting the maximum number of words such that 1 specific letter appears strictly more often across all of them combined than every other letter put together.*

| Field | Detail |
|---|---|
| Problem Summary | Select the maximum number of words such that some single letter occurs strictly more often across them combined than every other letter combined. |
| Input | The number of words and the words themselves, each consisting only of the first 5 lowercase letters. |
| Output | The maximum number of words that can be selected to form an interesting story, or 0 if impossible. |
| Constraints | Up to 200000 words per test case, with a bounded total combined word length, requiring an efficient sorting based approach. |
| Requirements | The chosen letter must occur strictly more often across every selected word combined than the total of every other letter combined. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy scoring and sorting, trying every 1 of the small fixed set of candidate letters independently, transforming each word into a score based on that letter, and greedily selecting as many words as possible while keeping the total score positive. |
| Difficulty | Beginner |
| Tags | Greedy, Sorting, Strings |
| Interview Focus | Recognizing that since only 5 possible letters exist, every candidate letter can be tried independently, and for each candidate, transforming every word into a simple score allows a straightforward greedy selection to maximize the count of words while keeping the total score strictly positive. |

---

## Understand the Problem

Since only 5 possible letters exist, every one of them can be tried independently as the candidate dominant letter. For a specific candidate letter, every word can be assigned a score equal to twice the count of that letter within the word minus the word's total length, since this exactly captures how much that word contributes toward or against the chosen letter dominating the combined selection. Selecting words to maximize their count while keeping the combined score strictly positive becomes a direct greedy exercise once every word's score for that candidate letter is known.

> **A Simple Way to Picture This**
> 
> Picture trying each of the 5 possible letters 1 at a time. For each one, score every word by how much it helps or hurts that letter's dominance, then greedily grab as many helpful and neutral words as possible, followed by only the least harmful words needed to stay strictly positive.

---

## Understand with Examples

### Example: words ab, ab, c, and bc, considering letter c

Scoring each word for letter c gives negative 2 for the 1st ab, negative 2 for the 2nd ab, positive 1 for c, and 0 for bc. Including the positive scoring word c and the neutral scoring word bc keeps the running total at 1, already strictly positive, using 2 words. Attempting to also include either ab word would drop the running total to negative 1, which is no longer positive, so neither is included, giving a final count of 2 words for this candidate letter, exactly matching the expected result.

![Trying each candidate letter independently and greedily selecting words while keeping the total score positive determines the best achievable count for that letter.](../images/cf-1551c-interesting-story/1786360096560-531864013.png)

*Trying each candidate letter independently and greedily selecting words while keeping the total score positive determines the best achievable count for that letter.*

### Example: words bac, aaada, and e, considering letter a

Scoring each word for letter a gives negative 1 for bac, positive 3 for aaada, and negative 1 for e. Including the positive scoring word aaada gives a running total of 3. Both remaining words score negative 1 each, and including both still keeps the running total at 3 minus 1 minus 1, equal to 1, which remains strictly positive, allowing all 3 words to be included, exactly matching the expected result.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since only 5 possible letters exist, every candidate letter can be evaluated completely independently, and the best result across all 5 candidates is the final answer.  
>   
> Observation 2: for a specific candidate letter, every word's contribution can be captured by a single score, twice the count of that letter minus the word's length.  
>   
> Observation 3: words with a positive score always help, and should always be included, since they simultaneously increase both the total score and the total count.  
>   
> Observation 4: words with a score of 0 never hurt, and should always be included as well, since they increase the count without affecting the total score.  
>   
> Observation 5: words with a negative score should be included, starting from the least harmful, for as long as the running total score remains strictly positive after including them, maximizing the total count achievable.

![Including every positive and zero scoring word, then greedily adding the least harmful negative scoring words while the total stays positive, maximizes the achievable count for each candidate letter.](../images/cf-1551c-interesting-story/1786360098398-775278732.png)

*Including every positive and zero scoring word, then greedily adding the least harmful negative scoring words while the total stays positive, maximizes the achievable count for each candidate letter.*

This turns the problem into trying each of the 5 possible letters independently, scoring every word accordingly, and applying a simple greedy selection to maximize the count while keeping the total score strictly positive.

---

## Brute Force Solution

A brute force approach might try every possible subset of the given words, checking for each subset whether any of the 5 letters dominates the combined selection, and keeping track of the largest subset size for which this holds true.

### Step by step algorithm

- Generate every possible subset of the given words.
- For each generated subset, compute the total count of every letter across all words in that subset.
- Check whether any single letter's total count strictly exceeds the combined total of every other letter.
- Keep track of the largest subset size for which this condition holds, reporting 0 if no subset ever satisfies it.

![Trying every possible subset of words becomes impractically slow well before reaching the actual problem's constraints.](../images/cf-1551c-interesting-story/1786360100135-703992707.png)

*Trying every possible subset of words becomes impractically slow well before reaching the actual problem's constraints.*

**python**

```python
def brute_force(words):
    n = len(words)
    best = 0

    for mask in range(1, 1 << n):
        subset = [words[i] for i in range(n) if (mask >> i) & 1]
        counts = {c: sum(w.count(c) for w in subset) for c in "abcde"}
        total = sum(counts.values())
        for c in "abcde":
            if counts[c] * 2 > total:
                best = max(best, len(subset))

    return best
```

**java**

```java
static int bruteForce(String[] words) {
    // Try every possible subset of words, checking whether any
    // single letter dominates the combined selection.
    // Omitted here for brevity, grows explosively for larger inputs.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(vector<string>& words) {
    // Try every possible subset of words, checking whether any
    // single letter dominates the combined selection.
    // Omitted here for brevity, grows explosively for larger inputs.
    return 0;
}
```

### Why the code is written this way

- Every possible subset of words is tried directly, guaranteeing the correct answer is eventually checked.
- Checking every letter's dominance condition for each subset confirms whether that subset qualifies as an interesting story.
- This approach only works correctly on very small numbers of words, growing far too slow well before reaching the actual problem's scale.

---

## Analyze the Brute Force

The number of possible subsets of words grows exponentially with the total number of words, making this brute force approach completely impractical at the actual problem's guaranteed scale of up to 200000 words.

> **Time and Space Complexity**
> 
> Time: O(2 to the power of word count), from trying every possible subset.  
> Space: proportional to the size of the subset currently being evaluated.

This motivates the greedy scoring approach, which determines the best achievable count for each candidate letter using a single sort and sweep, rather than exploring every possible subset.

---

## Optimize the Solution

For each of the 5 possible letters, compute every word's score for that letter, include every positive and 0 scoring word automatically, then greedily add negative scoring words, starting from the least harmful, for as long as the running total remains strictly positive, tracking the best achievable count across all 5 letters.

- For each candidate letter among the 5 possible letters, compute every word's score, twice the count of that letter minus the word's length.
- Sum the scores and count of every word with a positive score, and separately count every word with a score of exactly 0.
- If no word has a positive score for this candidate letter, this letter cannot produce a valid interesting story, so move to the next candidate.
- Otherwise, sort the negative scoring words from least harmful to most harmful, and greedily add them 1 at a time while the running total score remains strictly positive after each addition.
- Track the best achievable count found across every candidate letter, reporting 0 if no candidate letter ever succeeds.

---

## Optimized Solution

### Dry run for words cbdca, d, a, d, and e, considering letter d

Scoring each word for letter d gives negative 3 for cbdca, positive 1 for the 1st d, negative 1 for a, positive 1 for the 2nd d, and negative 1 for e. Including both positive scoring words gives a running total of 2 using 2 words. Sorting the negative scoring words from least harmful, the 2 words scoring negative 1 are tried first, each reducing the running total by 1, reaching 1 and then 0, but 0 is not strictly positive, so only 1 of them can safely be added, keeping the running total at 1 using 3 words. The most harmful word, scoring negative 3, would immediately drop the total below 0 if considered at all, so it is never included, giving a candidate result of 3 words for letter d, matching part of the expected best result across all letters.

### Why This Works

Since only 5 possible letters exist, evaluating each independently and taking the best result correctly covers every possible way an interesting story could be formed. For a fixed candidate letter, every positive or 0 scoring word can always be safely included, since doing so never risks the total score dropping to 0 or below, while genuinely maximizing the count. Among the negative scoring words, always adding the least harmful one first, for as long as the running total remains strictly positive, correctly maximizes how many of them can be included without ever risking a word that could have been safely added being excluded in favor of a more harmful one that could not.

![Trying every candidate letter and greedily selecting words while keeping the total score positive for each one correctly finds the true maximum achievable count.](../images/cf-1551c-interesting-story/1786360101883-720650545.png)

*Trying every candidate letter and greedily selecting words while keeping the total score positive for each one correctly finds the true maximum achievable count.*

### Code walkthrough

**python**

```python
def solve(words):
    best = 0

    for c in "abcde":
        pos_sum = 0
        pos_count = 0
        zero_count = 0
        neg_scores = []

        for w in words:
            score = 2 * w.count(c) - len(w)
            if score > 0:
                pos_sum += score
                pos_count += 1
            elif score == 0:
                zero_count += 1
            else:
                neg_scores.append(score)

        if pos_count == 0:
            continue

        running_sum = pos_sum
        running_count = pos_count + zero_count
        neg_scores.sort(reverse=True)

        for s in neg_scores:
            if running_sum + s > 0:
                running_sum += s
                running_count += 1
            else:
                break

        best = max(best, running_count)

    return best
```

**java**

```java
static int solve(String[] words) {
    int best = 0;

    for (char c : "abcde".toCharArray()) {
        int posSum = 0, posCount = 0, zeroCount = 0;
        List<Integer> negScores = new ArrayList<>();

        for (String w : words) {
            int cnt = 0;
            for (char ch : w.toCharArray()) if (ch == c) cnt++;
            int score = 2 * cnt - w.length();
            if (score > 0) { posSum += score; posCount++; }
            else if (score == 0) zeroCount++;
            else negScores.add(score);
        }

        if (posCount == 0) continue;

        int runningSum = posSum;
        int runningCount = posCount + zeroCount;
        negScores.sort(Collections.reverseOrder());

        for (int s : negScores) {
            if (runningSum + s > 0) { runningSum += s; runningCount++; }
            else break;
        }

        best = Math.max(best, runningCount);
    }

    return best;
}
```

**cpp**

```cpp
int solve(vector<string>& words) {
    int best = 0;

    for (char c : string("abcde")) {
        int posSum = 0, posCount = 0, zeroCount = 0;
        vector<int> negScores;

        for (auto& w : words) {
            int cnt = count(w.begin(), w.end(), c);
            int score = 2 * cnt - (int)w.size();
            if (score > 0) { posSum += score; posCount++; }
            else if (score == 0) zeroCount++;
            else negScores.push_back(score);
        }

        if (posCount == 0) continue;

        int runningSum = posSum;
        int runningCount = posCount + zeroCount;
        sort(negScores.rbegin(), negScores.rend());

        for (int s : negScores) {
            if (runningSum + s > 0) { runningSum += s; runningCount++; }
            else break;
        }

        best = max(best, runningCount);
    }

    return best;
}
```

---

## Further Optimization (If Possible)

Since only 5 candidate letters are ever tried, and each candidate requires only a single pass to score every word plus a sort of the negative scoring words, this approach already runs efficiently, with the sorting step dominating the overall running time per candidate letter.

> **Why There Is Only One Real Rule Here**
> 
> Since only a small, fixed number of candidate letters ever need to be tried, and each one requires only a single scoring pass plus a sort, this approach is already close to optimal.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every subset of words) | O(2 to the power of word count) | Proportional to subset size | Only useful for understanding the problem on tiny inputs, never acceptable in an interview at real problem scale. |
| Greedy scoring per candidate letter | O(total word length times 5, plus word count log of word count times 5) | O(word count) for storing scores per candidate letter | The expected and correct approach, directly exploiting the small fixed number of candidate letters. |

---

## Key Takeaways

The core idea is that since only 5 possible dominant letters exist, each can be evaluated independently by scoring every word, then greedily including every helpful and neutral word plus the least harmful negative words while the total score stays strictly positive.

### Common Mistakes

- Forgetting to try all 5 possible candidate letters independently, potentially missing the true optimal letter.
- Using a non strict comparison instead of strictly greater than 0 when checking whether the running total remains valid.
- Forgetting that a candidate letter with no positive scoring word at all can never produce a valid interesting story.
- Sorting the negative scoring words in the wrong order, adding the most harmful ones before the least harmful ones.

### Edge Cases

| Case | Detail |
|---|---|
| No candidate letter ever produces a positive scoring word | Correctly results in an overall answer of 0. |
| A single word already strictly dominated by 1 letter | Correctly results in an answer of at least 1 for that candidate letter. |
| Every word scoring exactly 0 for every candidate letter | Correctly results in an answer of 0, since 0 never satisfies the strict positivity requirement. |
| A very large number of words all scoring positively for the same letter | Correctly results in all of them being included for that candidate letter. |

### Interview Tips

This problem rewards recognizing that a small, fixed alphabet size allows trying every candidate independently, transforming an otherwise complex selection problem into a straightforward greedy scoring exercise per candidate. Clearly explaining why positive and 0 scoring words are always safe to include, while negative scoring words require careful greedy ordering, demonstrates precise greedy reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the alphabet were much larger instead of just 5 letters, think about how trying every letter independently would become far less efficient, requiring a smarter approach to avoid redundant work.  
>   
> If they say what if the dominance condition required at least as many occurrences instead of strictly more, think about how the strict positivity check would need to become a non strict one instead.  
>   
> If they say can you also output which specific words were selected, think about how the same greedy scoring and sorting process already determines this directly as it runs.

### Interview Follow up Questions

- How would this approach need to change if the alphabet were significantly larger than just 5 letters?
- How would the approach change if the dominance condition allowed equality instead of requiring strict inequality?
- How would you adapt this approach to also output which specific words were selected for the optimal story?
- Why is it always safe to include every positive and 0 scoring word before considering any negative scoring word?

### Pattern Connections

- Greedy scoring and sorting, a widely applicable technique whenever a selection problem can be transformed into maximizing count subject to a sum based constraint.
- Trying every candidate independently over a small fixed set, a useful technique whenever a problem's structure allows decomposing it into a handful of independent subproblems.
- Maximizing count subject to a positivity constraint, a recurring pattern across many greedy selection problems involving weighted items.

> **Complexity Summary**
> 
> The greedy scoring approach runs in time proportional to the total word length plus sorting costs, multiplied by the 5 candidate letters, using space proportional to the word count for each candidate's scores.

---

## Final Summary

- Pattern: greedy scoring and sorting, tried independently across a small fixed set of candidate letters.
- Core Idea: for each candidate letter, include every helpful and neutral word, then greedily add the least harmful negative scoring words while the total stays strictly positive.
- Time: O(total word length times 5, plus word count log of word count times 5), from scoring and sorting per candidate letter.
- Space: O(word count) for storing scores during each candidate letter's evaluation.
- Most Important Observation: positive and 0 scoring words are always safe to include, and negative scoring words should be added from least to most harmful.
- Interview Difficulty: beginner, a clean introduction to greedy scoring combined with trying a small fixed set of independent candidates.
- One line memory trick: score every word per letter, always keep the helpful ones, then add the least harmful hurtful ones while staying positive.

---

# Practice in the code editor

## Problem

Stephen Queen wants to write a story. He is a very unusual writer: he uses only the letters 'a', 'b', 'c', 'd' and 'e'!

To compose a story, Stephen wrote out n words consisting of the first 5 lowercase letters of the Latin alphabet. He wants to select the maximum number of words to make an interesting story.

A story is a sequence of words that are not necessarily different. A story is called interesting if there exists a letter which occurs among all words of the story more times than all other letters together.

For example, the story consisting of the three words "bac", "aaada", "e" is interesting: the letter 'a' occurs 5 times and all other letters occur 4 times in total. But the story consisting of the two words "aba", "abcde" is not: no letter occurs more often than all the others combined.

You are given a sequence of n words. Choose the maximum number of them that form an interesting story. Each given word can be used at most once, and the order does not matter. If no non-empty interesting story can be made, output 0.

Input format: The first line contains an integer t, the number of test cases. Each test case starts with a line containing n, followed by n lines, each containing one non-empty word.

Output format: For each test case print one integer on its own line, the maximum number of words in an interesting story, or 0 if there is none.

## Examples

**Example 1**

```
Input:  t = 6, cases: ["bac","aaada","e"], ["aba","abcde","aba"], ["baba","baba"], ["ab","ab","c","bc"], ["cbdca","d","a","d","e"], ["b","c","ca"]
Output: 3
2
0
2
3
2
```

Case 1: all three words, with 5 a against 4 other letters, so 3. Case 2: the two "aba" words give 4 a against 2 b, so 2; adding "abcde" would make it 5 against 6. Case 3: each word has two a and two b, so no story works and the answer is 0. Case 4: "c" and "bc" give 2 c against 1 b, so 2. Case 5: "d", "d" and "a" give 2 d against 1 a, so 3. Case 6: "c" and "ca" give 2 c against 1 a, so 2.

## Constraints

- `1 <= t <= 5000`
- `1 <= n <= 2 * 10^5`
- `Each word is non-empty and uses only the letters a to e`
- `The sum of n over all test cases does not exceed 2 * 10^5`
- `The total length of all words over all test cases does not exceed 4 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Only 5 possible dominant letters exist; try each independently.

</details>

<details><summary>Hint 2</summary>

Score each word as 2*(count of candidate letter) - length.

</details>

<details><summary>Hint 3</summary>

Include all positive and zero scores, then greedily add least-harmful negative scores while staying positive.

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
        vector<string> words(n);
        for (auto &w : words) cin >> w;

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
            String[] words = new String[n];
            for (int i = 0; i < n; i++) words[i] = sc.next();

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
        words = [input().strip() for _ in range(n)]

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
  const words = lines.slice(idx, idx + n);
  idx += n;

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
6
3
bac
aaada
e
3
aba
abcde
aba
2
baba
baba
4
ab
ab
c
bc
5
cbdca
d
a
d
e
3
b
c
ca
```

Expected output:

```
3
2
0
2
3
2
```

