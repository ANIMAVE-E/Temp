# Introduction to Suffix Array

*Strings › Suffix Array*

> Learn how a suffix array sorts every suffix of a string to unlock fast pattern matching and repeated substring detection

Source: https://algorithmxlr8.io/dsa-topic/strings-suffix-array

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/strings-suffix-array-cc87affef7747eeb5ec7.mp4)

[![Video lesson](images/strings-suffix-array/video-poster.webp)](https://media.algorithmxlr8.io/dsa/strings-suffix-array-cc87affef7747eeb5ec7.mp4)

## Introduction

A **suffix array** is a list of the starting positions of every suffix of a string, arranged so that the suffixes they point to are in sorted order.

Think of the index at the back of a textbook. It does not copy the chapters. It lists words in alphabetical order with a page number next to each one, so you can find any word quickly.

Once the suffixes of a string are sorted, hard string questions turn into simple array work. Searching for a pattern becomes a binary search. The longest repeated piece of text comes out of one scan.

By the end you will be able to build the suffix array and its LCP array for any string, by hand and in code.

![The string banana gives 6 suffixes. Sorting them and keeping only their start indices gives SA = 5, 3, 1, 0, 4, 2](images/strings-suffix-array/01-overview-817af3d3.png)

*Sort the suffixes of banana and keep only where each one starts.*

## 1. The Problem It Solves

Here is the string we will use through the whole doc: `s = "banana"`. A **suffix** is the part of a string that starts at some index and runs to the end. A string of length n has exactly n suffixes.

| Index | Suffix |
|---|---|
| 0 | banana |
| 1 | anana |
| 2 | nana |
| 3 | ana |
| 4 | na |
| 5 | a |

Now suppose many questions come in about this one string. Does `"ana"` appear in it? What is the longest piece that appears twice? Scanning the whole string again for every question is slow when there are thousands of them.

### The Naive Way

The first idea is to sort the suffixes themselves. Treat each suffix as a real string and give them all to a normal sort.

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <numeric>
#include <string>
#include <vector>
using namespace std;

vector<int> naiveSuffixArray(const string& s) {
    int n = s.size();
    vector<int> sa(n);
    iota(sa.begin(), sa.end(), 0);
    sort(sa.begin(), sa.end(), [&](int i, int j) {
        return s.substr(i) < s.substr(j);
    });
    return sa;
}

int main() {
    vector<int> sa = naiveSuffixArray("banana");
    for (int x : sa) cout << x << " ";
    cout << endl;
    return 0;
}
```

**java**

```java
import java.util.Arrays;

public class Main {
    static int[] naiveSuffixArray(String s) {
        int n = s.length();
        Integer[] sa = new Integer[n];
        for (int i = 0; i < n; i++) sa[i] = i;
        Arrays.sort(sa, (i, j) -> s.substring(i).compareTo(s.substring(j)));
        int[] result = new int[n];
        for (int i = 0; i < n; i++) result[i] = sa[i];
        return result;
    }

    public static void main(String[] args) {
        System.out.println(Arrays.toString(naiveSuffixArray("banana")));
    }
}
```

**python**

```python
def naive_suffix_array(s):
    n = len(s)
    sa = list(range(n))
    sa.sort(key=lambda i: s[i:])
    return sa


if __name__ == "__main__":
    print(naive_suffix_array("banana"))
```

**csharp**

```csharp
using System;

public class Program
{
    static int[] NaiveSuffixArray(string s)
    {
        int n = s.Length;
        int[] sa = new int[n];
        for (int i = 0; i < n; i++) sa[i] = i;
        Array.Sort(sa, (a, b) => string.CompareOrdinal(s.Substring(a), s.Substring(b)));
        return sa;
    }

    public static void Main()
    {
        Console.WriteLine("[" + string.Join(", ", NaiveSuffixArray("banana")) + "]");
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"sort"
)

func naiveSuffixArray(s string) []int {
	n := len(s)
	sa := make([]int, n)
	for i := range sa {
		sa[i] = i
	}
	sort.Slice(sa, func(x, y int) bool {
		return s[sa[x]:] < s[sa[y]:]
	})
	return sa
}

func main() {
	fmt.Println(naiveSuffixArray("banana"))
}
```

For `"banana"` this returns [5, 3, 1, 0, 4, 2]. It is correct, and for tiny strings it is fine.

### Why the Naive Way Is Slow

The suffixes have lengths n, n − 1 and so on down to 1. Together that is about n²/2 characters. If you keep them all as strings, that alone costs O(n²) memory.

A sort makes O(n log n) comparisons. Comparing two suffixes walks character by character until they differ. When they share a long start this takes up to n steps, so the total is **O(n² log n)**.

![Copying all n suffixes costs O(n squared) memory and sorting them with string comparisons costs O(n squared log n) time](images/strings-suffix-array/02-naive-9867d0bb.png)

*The naive sort pays for long string comparisons again and again.*

For a string of 100,000 characters that is far too slow. A string like `"aaaa...a"` is the worst case, because every comparison walks almost to the end.

## 2. The Core Idea

Two changes fix this. First, never store the suffixes. Store only their starting indices, which are n small numbers. Second, never compare suffixes character by character. Compare them with ranks instead.

A **rank** is a small number that says where a piece of text sits in sorted order. Equal pieces get equal ranks and a smaller piece gets a smaller rank.

Here is the key fact. The first 4 characters of a suffix are its own first 2 characters followed by the first 2 characters of the suffix that starts 2 places later. So if every suffix already has a rank for its first 2 characters, a pair of two ranks sorts the suffixes by 4 characters.

![The first 4 characters of suffix 0, b a n a, split into ba with rank 2 and na from suffix 2 with rank 3, giving the pair 2, 3](images/strings-suffix-array/03-core-idea-67b23cd7.png)

*Four characters become one pair of two known ranks.*

For suffix 0 the first 4 characters are `bana`. The first half `ba` has rank 2. The second half `na` is the start of suffix 2 and has rank 3. So suffix 0 gets the pair (2, 3), and comparing two pairs takes O(1) time however long the halves are.

> 💡 **Sorting by 2k characters = sorting by the pair (rank of the first k, rank of the next k).** Each round doubles the sorted length, so about log n rounds are enough.

Why is this always correct? Two strings of length 2k compare exactly like their first halves. Only when the first halves are equal does the second half decide. The ranks already hold the order of every k character piece, so the pair gives the right answer.

This trick is called **prefix doubling**. The compared length grows 1, 2, 4, 8 and so on until it covers the whole string.

## 3. The Suffix Array

The **suffix array**, written `SA`, holds the starting indices of all suffixes in sorted order. `SA[0]` is where the smallest suffix starts and `SA[n − 1]` is where the biggest one starts.

### Dictionary Order

Suffixes are sorted in **lexicographic order**, which is the order words have in a dictionary. Compare the first characters. If they are equal, compare the second characters and keep going.

If one string runs out first and everything so far matched, the shorter string is smaller. That is why `"ana"` comes before `"anana"`.

| Sorted position | Suffix | Starting index |
|---|---|---|
| 0 | a | 5 |
| 1 | ana | 3 |
| 2 | anana | 1 |
| 3 | banana | 0 |
| 4 | na | 4 |
| 5 | nana | 2 |

![Six cells SA0 to SA5 hold 5, 3, 1, 0, 4, 2. Each cell points to its suffix in sorted order from a to nana](images/strings-suffix-array/04-suffix-array-4c5af54f.png)

*Each cell of SA stores only where its suffix starts.*

So `SA = [5, 3, 1, 0, 4, 2]`. The array stores only 6 numbers, yet it gives the full sorted order of all 6 suffixes.

> **Note:** A suffix array never stores the suffix strings. To read the suffix at sorted position p, start at index `SA[p]` in the original string and read to the end.

## 4. Building It by Doubling

The construction runs in rounds. It keeps two arrays. `sa` holds the indices in their current order. `rnk[i]` holds the rank of suffix i for the length sorted so far.

### The Starting Ranks

Before the first round the rank of suffix i is simply its first character. The code uses the character code. So `a` is 97, `b` is 98 and `n` is 110. Only the order of these numbers matters.

### One Round

A round with step `k` turns ranks for k characters into ranks for 2k characters.

- Give every suffix i the pair (`rnk[i]`, `rnk[i + k]`). If `i + k` is past the end of the string, use −1 as the second part.
- Sort `sa` by these pairs.
- Walk the sorted list from the top. The first suffix gets rank 0. Each next suffix keeps the rank of the one above it if the pairs are equal. It gets one more if its pair is bigger.
- If the last suffix now has rank n − 1, every rank is different and we stop. Otherwise double k and run the next round.

### Suffixes That Run Out

Suffix 5 of banana is just `a`. It has no characters after it. A string that ends early is smaller than a longer string with the same start, so its missing half must sort before every real rank. Real ranks are never negative, so −1 does the job.

Ties are fine during the rounds. Two suffixes keep the same rank until a longer comparison tells them apart. Inside a tie the order does not matter, because tied suffixes get the same new rank.

> 💡 **The loop stops when `rnk[sa[n − 1]] == n − 1`.** The biggest rank reaches n − 1 only when all n ranks are different, and then the order is final.

## 5. Step by Step Example

Let us build the suffix array of `s = "banana"` by hand. The indices run from 0 to 5.

### Starting Ranks

| i | Character | rnk[i] |
|---|---|---|
| 0 | b | 98 |
| 1 | a | 97 |
| 2 | n | 110 |
| 3 | a | 97 |
| 4 | n | 110 |
| 5 | a | 97 |

### Round With k = 1

Each suffix gets the pair (`rnk[i]`, `rnk[i + 1]`). This pair stands for its first 2 characters. The table lists the suffixes after sorting by the pairs.

| i | First 2 chars | Pair | New rank |
|---|---|---|---|
| 5 | a | (97, −1) | 0 |
| 1 | an | (97, 110) | 1 |
| 3 | an | (97, 110) | 1 |
| 0 | ba | (98, 97) | 2 |
| 2 | na | (110, 97) | 3 |
| 4 | na | (110, 97) | 3 |

![After round k = 1 the suffixes in order are 5, 1, 3, 0, 2, 4 with ranks 0, 1, 1, 2, 3, 3; suffixes 1 and 3 tie on an and suffixes 2 and 4 tie on na](images/strings-suffix-array/05-round-1-c0dfe0b5.png)

*Round k = 1 sorts by 2 characters and leaves two ties.*

Suffixes 1 and 3 tie because both start with `an`. Suffixes 2 and 4 tie because both start with `na`. The biggest rank is 3 and not 5, so we need another round.

Written by index, the new ranks are `rnk = [2, 1, 3, 1, 3, 0]`.

### Round With k = 2

Now each suffix gets the pair (`rnk[i]`, `rnk[i + 2]`), using the ranks from the last round. This pair stands for its first 4 characters.

| i | First 4 chars | Pair | New rank |
|---|---|---|---|
| 5 | a | (0, −1) | 0 |
| 3 | ana | (1, 0) | 1 |
| 1 | anan | (1, 1) | 2 |
| 0 | bana | (2, 3) | 3 |
| 4 | na | (3, −1) | 4 |
| 2 | nana | (3, 3) | 5 |

Look at suffixes 3 and 1. Both had rank 1, so the second parts decide. Suffix 3 gets `rnk[5] = 0` and suffix 1 gets `rnk[3] = 1`. 0 is smaller, so `ana` comes first.

Suffixes 4 and 2 are split the same way. Index 4 + 2 = 6 is past the end, so suffix 4 gets −1 and comes before suffix 2.

![After round k = 2 the order is 5, 3, 1, 0, 4, 2 with ranks 0 to 5, all distinct, so SA = 5, 3, 1, 0, 4, 2](images/strings-suffix-array/06-round-2-d2bbe929.png)

*Round k = 2 sorts by 4 characters and every rank is now different.*

All six ranks are different, so the loop stops. The answer is **SA = [5, 3, 1, 0, 4, 2]**. It matches the naive sort, and it took only 2 rounds.

| Round | Sorted by | sa after sorting | All ranks different |
|---|---|---|---|
| k = 1 | 2 characters | 5, 1, 3, 0, 2, 4 | no, biggest rank 3 |
| k = 2 | 4 characters | 5, 3, 1, 0, 4, 2 | yes, stop |

## 6. The LCP Array

The suffix array gives the order of the suffixes. It does not say how much two neighbours have in common. The **LCP array** adds exactly that.

LCP stands for **longest common prefix**. A prefix is the start of a string. `lcp[i]` is the length of the longest common prefix of the suffixes at sorted positions i − 1 and i. By convention `lcp[0] = 0`, because position 0 has no neighbour above it.

| Position i | Neighbours compared | Shared start | lcp[i] |
|---|---|---|---|
| 0 | none | none | 0 |
| 1 | a and ana | a | 1 |
| 2 | ana and anana | ana | 3 |
| 3 | anana and banana | none | 0 |
| 4 | banana and na | none | 0 |
| 5 | na and nana | na | 2 |

![The six sorted suffixes with lcp values 0, 1, 3, 0, 0, 2. The pair ana and anana has the biggest value 3](images/strings-suffix-array/07-lcp-893cc582.png)

*The biggest lcp value 3 sits between ana and anana.*

So `LCP = [0, 1, 3, 0, 0, 2]`.

> 💡 **The biggest value in the LCP array is the length of the longest repeated substring.** For banana it is 3, between `ana` and `anana`, so the answer is `ana`.

Why do only neighbours matter? The common prefix of any two sorted suffixes equals the smallest lcp value between them. So the longest common prefix of any pair always shows up between two neighbours.

And `ana` really does appear twice in banana. It starts at index 1 and at index 3.

## 7. Kasai's Algorithm

Comparing each neighbour pair from scratch costs up to O(n) per pair and O(n²) in total. **Kasai's algorithm** builds the whole LCP array in O(n) once the suffix array is ready.

### The Key Observation

Say suffix i and the suffix just above it in sorted order, suffix j, share h > 0 characters. Remove the first character from both. Suffix i + 1 and suffix j + 1 now share h − 1 characters, and suffix j + 1 is still smaller than suffix i + 1.

So the suffix just above i + 1 in sorted order shares at least h − 1 characters with it. We can skip those h − 1 characters and start comparing after them.

![Suffix 1 anana and its neighbour ana share 3 characters; after dropping the first character suffix 2 nana and its neighbour na start with h = 2](images/strings-suffix-array/08-kasai-idea-9ebb61a3.png)

*Dropping one character keeps all but one of the matched characters.*

That is why Kasai's algorithm visits suffixes in **string order** i = 0, 1, 2 and so on, not in sorted order. Each step starts from the h of the step before, minus 1.

### The rankOf Array

To find the neighbour above suffix i we must know where suffix i sits in `SA`. The array `rankOf` is the inverse of `SA`, with `rankOf[SA[p]] = p`. The neighbour above suffix i is then `SA[rankOf[i] − 1]`.

### Kasai on Banana

`SA = [5, 3, 1, 0, 4, 2]` gives `rankOf = [3, 2, 5, 1, 4, 0]`. We start with h = 0.

| i | rankOf[i] | Neighbour j | Start h | What happens | Written | h after |
|---|---|---|---|---|---|---|
| 0 | 3 | SA[2] = 1 | 0 | banana vs anana, b ≠ a | lcp[3] = 0 | 0 |
| 1 | 2 | SA[1] = 3 | 0 | anana vs ana, 3 matches, ana ends | lcp[2] = 3 | 2 |
| 2 | 5 | SA[4] = 4 | 2 | nana vs na, skip na, na ends | lcp[5] = 2 | 1 |
| 3 | 1 | SA[0] = 5 | 1 | ana vs a, skip a, a ends | lcp[1] = 1 | 0 |
| 4 | 4 | SA[3] = 0 | 0 | na vs banana, n ≠ b | lcp[4] = 0 | 0 |
| 5 | 0 | none | none | first in sorted order | lcp[0] stays 0 | 0 |

![From i = 1 to i = 4 the lcp found goes 3, 2, 1, 0, each step keeping h minus 1 from the step before](images/strings-suffix-array/09-kasai-trace-f58de273.png)

*Each step starts from the last h minus 1 instead of 0.*

The result is `LCP = [0, 1, 3, 0, 0, 2]`, the same as the table in the last section. Steps i = 2 and i = 3 matched no new characters at all. They only reused the h carried over.

Why is the total O(n)? h goes down by at most 1 per step, so it goes down at most n times overall. h can never be bigger than n. So it goes up at most 2n times, and each increase is one character match.

## 8. Code Implementation

`buildSuffixArray` returns the suffix array by prefix doubling. `buildLCPArray` takes the string and its suffix array and returns the LCP array with Kasai's algorithm. `longestRepeatedSubstring` uses both to return the longest piece that appears at least twice.

C# uses PascalCase names and Python uses snake_case names. Python has no comparator and simply sorts by the pair as the key. The C++ version casts each character to `unsigned char` so that every starting rank is 0 or more and −1 stays the smallest value.

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

vector<int> buildSuffixArray(const string& s) {
    int n = s.size();
    vector<int> sa(n), rnk(n), tmp(n);
    for (int i = 0; i < n; i++) {
        sa[i] = i;
        rnk[i] = (unsigned char)s[i];
    }
    for (int k = 1; k < n; k <<= 1) {
        auto cmp = [&](int a, int b) {
            if (rnk[a] != rnk[b]) return rnk[a] < rnk[b];
            int ra = (a + k < n) ? rnk[a + k] : -1;
            int rb = (b + k < n) ? rnk[b + k] : -1;
            return ra < rb;
        };
        sort(sa.begin(), sa.end(), cmp);
        tmp[sa[0]] = 0;
        for (int i = 1; i < n; i++) {
            tmp[sa[i]] = tmp[sa[i - 1]] + (cmp(sa[i - 1], sa[i]) ? 1 : 0);
        }
        rnk = tmp;
        if (rnk[sa[n - 1]] == n - 1) break;
    }
    return sa;
}

vector<int> buildLCPArray(const string& s, const vector<int>& sa) {
    int n = s.size();
    vector<int> rankOf(n), lcp(n, 0);
    for (int i = 0; i < n; i++) rankOf[sa[i]] = i;
    int h = 0;
    for (int i = 0; i < n; i++) {
        if (rankOf[i] > 0) {
            int j = sa[rankOf[i] - 1];
            while (i + h < n && j + h < n && s[i + h] == s[j + h]) h++;
            lcp[rankOf[i]] = h;
            if (h > 0) h--;
        } else {
            h = 0;
        }
    }
    return lcp;
}

string longestRepeatedSubstring(const string& s) {
    vector<int> sa = buildSuffixArray(s);
    vector<int> lcp = buildLCPArray(s, sa);
    int best = 0, pos = 0;
    for (int i = 1; i < (int)s.size(); i++) {
        if (lcp[i] > best) {
            best = lcp[i];
            pos = sa[i];
        }
    }
    return s.substr(pos, best);
}

int main() {
    string s = "banana";
    vector<int> sa = buildSuffixArray(s);
    vector<int> lcp = buildLCPArray(s, sa);
    for (int x : sa) cout << x << " ";
    cout << endl;
    for (int x : lcp) cout << x << " ";
    cout << endl;
    cout << longestRepeatedSubstring(s) << endl;
    return 0;
}
```

**java**

```java
import java.util.Arrays;
import java.util.Comparator;

public class Main {
    static int[] buildSuffixArray(String s) {
        int n = s.length();
        Integer[] sa = new Integer[n];
        int[] rnk = new int[n];
        int[] tmp = new int[n];
        for (int i = 0; i < n; i++) {
            sa[i] = i;
            rnk[i] = s.charAt(i);
        }
        for (int k = 1; k < n; k <<= 1) {
            final int step = k;
            Comparator<Integer> cmp = (a, b) -> {
                if (rnk[a] != rnk[b]) return Integer.compare(rnk[a], rnk[b]);
                int ra = (a + step < n) ? rnk[a + step] : -1;
                int rb = (b + step < n) ? rnk[b + step] : -1;
                return Integer.compare(ra, rb);
            };
            Arrays.sort(sa, cmp);
            tmp[sa[0]] = 0;
            for (int i = 1; i < n; i++) {
                tmp[sa[i]] = tmp[sa[i - 1]] + (cmp.compare(sa[i - 1], sa[i]) < 0 ? 1 : 0);
            }
            System.arraycopy(tmp, 0, rnk, 0, n);
            if (rnk[sa[n - 1]] == n - 1) break;
        }
        int[] result = new int[n];
        for (int i = 0; i < n; i++) result[i] = sa[i];
        return result;
    }

    static int[] buildLCPArray(String s, int[] sa) {
        int n = s.length();
        int[] rankOf = new int[n];
        int[] lcp = new int[n];
        for (int i = 0; i < n; i++) rankOf[sa[i]] = i;
        int h = 0;
        for (int i = 0; i < n; i++) {
            if (rankOf[i] > 0) {
                int j = sa[rankOf[i] - 1];
                while (i + h < n && j + h < n && s.charAt(i + h) == s.charAt(j + h)) h++;
                lcp[rankOf[i]] = h;
                if (h > 0) h--;
            } else {
                h = 0;
            }
        }
        return lcp;
    }

    static String longestRepeatedSubstring(String s) {
        int[] sa = buildSuffixArray(s);
        int[] lcp = buildLCPArray(s, sa);
        int best = 0, pos = 0;
        for (int i = 1; i < s.length(); i++) {
            if (lcp[i] > best) {
                best = lcp[i];
                pos = sa[i];
            }
        }
        return s.substring(pos, pos + best);
    }

    public static void main(String[] args) {
        String s = "banana";
        int[] sa = buildSuffixArray(s);
        int[] lcp = buildLCPArray(s, sa);
        System.out.println(Arrays.toString(sa));
        System.out.println(Arrays.toString(lcp));
        System.out.println(longestRepeatedSubstring(s));
    }
}
```

**python**

```python
def build_suffix_array(s):
    n = len(s)
    sa = list(range(n))
    rnk = [ord(c) for c in s]
    k = 1
    while k < n:
        key = [(rnk[i], rnk[i + k] if i + k < n else -1) for i in range(n)]
        sa.sort(key=lambda i: key[i])
        tmp = [0] * n
        for i in range(1, n):
            tmp[sa[i]] = tmp[sa[i - 1]] + (1 if key[sa[i - 1]] < key[sa[i]] else 0)
        rnk = tmp
        if rnk[sa[n - 1]] == n - 1:
            break
        k <<= 1
    return sa


def build_lcp_array(s, sa):
    n = len(s)
    rank_of = [0] * n
    lcp = [0] * n
    for i in range(n):
        rank_of[sa[i]] = i
    h = 0
    for i in range(n):
        if rank_of[i] > 0:
            j = sa[rank_of[i] - 1]
            while i + h < n and j + h < n and s[i + h] == s[j + h]:
                h += 1
            lcp[rank_of[i]] = h
            if h > 0:
                h -= 1
        else:
            h = 0
    return lcp


def longest_repeated_substring(s):
    sa = build_suffix_array(s)
    lcp = build_lcp_array(s, sa)
    best, pos = 0, 0
    for i in range(1, len(s)):
        if lcp[i] > best:
            best = lcp[i]
            pos = sa[i]
    return s[pos:pos + best]


if __name__ == "__main__":
    s = "banana"
    sa = build_suffix_array(s)
    lcp = build_lcp_array(s, sa)
    print(sa)
    print(lcp)
    print(longest_repeated_substring(s))
```

**csharp**

```csharp
using System;

public class Program
{
    static int[] BuildSuffixArray(string s)
    {
        int n = s.Length;
        int[] sa = new int[n];
        int[] rnk = new int[n];
        int[] tmp = new int[n];
        for (int i = 0; i < n; i++)
        {
            sa[i] = i;
            rnk[i] = s[i];
        }
        for (int k = 1; k < n; k <<= 1)
        {
            int step = k;
            Comparison<int> cmp = (a, b) =>
            {
                if (rnk[a] != rnk[b]) return rnk[a].CompareTo(rnk[b]);
                int ra = a + step < n ? rnk[a + step] : -1;
                int rb = b + step < n ? rnk[b + step] : -1;
                return ra.CompareTo(rb);
            };
            Array.Sort(sa, cmp);
            tmp[sa[0]] = 0;
            for (int i = 1; i < n; i++)
            {
                tmp[sa[i]] = tmp[sa[i - 1]] + (cmp(sa[i - 1], sa[i]) < 0 ? 1 : 0);
            }
            Array.Copy(tmp, rnk, n);
            if (rnk[sa[n - 1]] == n - 1) break;
        }
        return sa;
    }

    static int[] BuildLCPArray(string s, int[] sa)
    {
        int n = s.Length;
        int[] rankOf = new int[n];
        int[] lcp = new int[n];
        for (int i = 0; i < n; i++) rankOf[sa[i]] = i;
        int h = 0;
        for (int i = 0; i < n; i++)
        {
            if (rankOf[i] > 0)
            {
                int j = sa[rankOf[i] - 1];
                while (i + h < n && j + h < n && s[i + h] == s[j + h]) h++;
                lcp[rankOf[i]] = h;
                if (h > 0) h--;
            }
            else
            {
                h = 0;
            }
        }
        return lcp;
    }

    static string LongestRepeatedSubstring(string s)
    {
        int[] sa = BuildSuffixArray(s);
        int[] lcp = BuildLCPArray(s, sa);
        int best = 0, pos = 0;
        for (int i = 1; i < s.Length; i++)
        {
            if (lcp[i] > best)
            {
                best = lcp[i];
                pos = sa[i];
            }
        }
        return s.Substring(pos, best);
    }

    public static void Main()
    {
        string s = "banana";
        int[] sa = BuildSuffixArray(s);
        int[] lcp = BuildLCPArray(s, sa);
        Console.WriteLine("[" + string.Join(", ", sa) + "]");
        Console.WriteLine("[" + string.Join(", ", lcp) + "]");
        Console.WriteLine(LongestRepeatedSubstring(s));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"sort"
)

func buildSuffixArray(s string) []int {
	n := len(s)
	sa := make([]int, n)
	rnk := make([]int, n)
	tmp := make([]int, n)
	for i := 0; i < n; i++ {
		sa[i] = i
		rnk[i] = int(s[i])
	}
	for k := 1; k < n; k <<= 1 {
		less := func(a, b int) bool {
			if rnk[a] != rnk[b] {
				return rnk[a] < rnk[b]
			}
			ra, rb := -1, -1
			if a+k < n {
				ra = rnk[a+k]
			}
			if b+k < n {
				rb = rnk[b+k]
			}
			return ra < rb
		}
		sort.Slice(sa, func(x, y int) bool {
			return less(sa[x], sa[y])
		})
		tmp[sa[0]] = 0
		for i := 1; i < n; i++ {
			tmp[sa[i]] = tmp[sa[i-1]]
			if less(sa[i-1], sa[i]) {
				tmp[sa[i]]++
			}
		}
		copy(rnk, tmp)
		if rnk[sa[n-1]] == n-1 {
			break
		}
	}
	return sa
}

func buildLCPArray(s string, sa []int) []int {
	n := len(s)
	rankOf := make([]int, n)
	lcp := make([]int, n)
	for i := 0; i < n; i++ {
		rankOf[sa[i]] = i
	}
	h := 0
	for i := 0; i < n; i++ {
		if rankOf[i] > 0 {
			j := sa[rankOf[i]-1]
			for i+h < n && j+h < n && s[i+h] == s[j+h] {
				h++
			}
			lcp[rankOf[i]] = h
			if h > 0 {
				h--
			}
		} else {
			h = 0
		}
	}
	return lcp
}

func longestRepeatedSubstring(s string) string {
	sa := buildSuffixArray(s)
	lcp := buildLCPArray(s, sa)
	best, pos := 0, 0
	for i := 1; i < len(s); i++ {
		if lcp[i] > best {
			best = lcp[i]
			pos = sa[i]
		}
	}
	return s[pos : pos+best]
}

func main() {
	s := "banana"
	sa := buildSuffixArray(s)
	lcp := buildLCPArray(s, sa)
	fmt.Println(sa)
	fmt.Println(lcp)
	fmt.Println(longestRepeatedSubstring(s))
}
```

- The first loop sets `sa[i] = i` and gives each suffix its first character as the starting rank.
- `cmp` first compares `rnk[a]` with `rnk[b]`. Only on a tie does it compare `rnk[a + k]` with `rnk[b + k]`, using −1 for an index past the end.
- After sorting, `tmp` gets the new ranks. A suffix gets one more than the one above it only when its pair is strictly bigger. Tied pairs keep equal ranks.
- `rnk[sa[n − 1]] == n − 1` means the biggest rank reached n − 1. All ranks are then different and the order is final.
- In `buildLCPArray` the `while` loop extends `h` from where the last step left it. `h--` carries h − 1 into the next suffix.
- When `rankOf[i]` is 0 the suffix has no neighbour above it, so `h` goes back to 0.
- For `"banana"` the functions return [5, 3, 1, 0, 4, 2] and [0, 1, 3, 0, 0, 2], and `longestRepeatedSubstring` returns `"ana"`. These match the dry runs.

## 9. Using the Suffix Array

Once SA and LCP are built, many string questions become short array work. These four uses come up most often.

### Pattern Search

Every suffix that starts with a pattern P sits in one **contiguous block** of the suffix array, because sorting puts equal starts together. Two binary searches find the first and the last suffix of that block.

For P = `ana` in banana the block is sorted positions 1 to 2. Those suffixes start at index 3 and index 1. So `ana` appears twice.

![Sorted suffixes of banana with positions 1 and 2, ana and anana, marked as the block that starts with ana, found at indices 3 and 1](images/strings-suffix-array/10-pattern-search-14bfeefa.png)

*All suffixes that start with ana sit next to each other.*

Each binary search step compares P with one suffix in O(m) time, where m is the length of P. So one search costs O(m log n).

### Longest Repeated Substring

Take the biggest value in the LCP array. For banana it is 3 at sorted position 2, so the answer is the first 3 characters of the suffix at index 1, which is `ana`.

### Counting Distinct Substrings

Every substring is a prefix of some suffix. The suffix at sorted position i has `n − SA[i]` prefixes. The first `lcp[i]` of them were already counted with the suffix above it. So the count is the sum of `n − SA[i] − lcp[i]` over all positions.

For banana the suffix lengths add up to 21 and the LCP values add up to 6. So banana has 21 − 6 = 15 distinct substrings.

### Longest Common Substring of Two Strings

Join the two strings with a separator that appears in neither, such as `s1 + "#" + s2`. Build one suffix array and one LCP array on the joined string. The answer is the biggest `lcp[i]` where one neighbour starts before the separator and the other starts after it.

| Use | How | Cost after building |
|---|---|---|
| Pattern search | Binary search for the block | O(m log n) per pattern |
| Longest repeated substring | Biggest LCP value | O(n) |
| Distinct substrings | Sum of n − SA[i] − lcp[i] | O(n) |
| Longest common substring | Join with #, then scan LCP | O(n) |

## 10. Time and Space Complexity

Here n is the length of the string and m is the length of a pattern.

| Operation | Time | Space | Why |
|---|---|---|---|
| Naive sort of suffixes | O(n² log n) | O(n²) if suffixes are stored | O(n log n) comparisons of up to n characters |
| Doubling with a normal sort | O(n log² n) | O(n) | About log n rounds, each an O(n log n) sort |
| Doubling with radix sort | O(n log n) | O(n) | About log n rounds, each an O(n) sort |
| Kasai's LCP | O(n) | O(n) | h goes up at most 2n times in total |
| Pattern search | O(m log n) | O(1) | log n steps, each compares up to m characters |

The code above uses the built in sort, so it runs in O(n log² n). That is fast enough for strings of a few hundred thousand characters.

The rank pairs are small numbers below n. A **radix sort** can sort them in O(n) per round, which brings the total down to O(n log n). The rounds themselves stay the same.

Space is O(n) for `sa`, `rnk`, `tmp`, `rankOf` and `lcp`. No suffix string is ever copied.

> **Note:** Special methods such as SA-IS build a suffix array in O(n). Interviews almost never need them.

## 11. Common Mistakes

These are the bugs beginners hit most often with suffix arrays.

- **Comparing raw characters in every round.** That brings back the slow naive sort. Fix: after the starting ranks, compare only the rank pairs.
- **A wrong value for a missing half.** A suffix that runs out must sort before longer suffixes with the same start. Fix: use −1 for `rnk[i + k]` when `i + k ≥ n`, and keep every real rank 0 or more.
- **Flipping the re-rank test.** The new rank goes up only when the current pair is strictly bigger than the one above it. Fix: check that the previous pair is less than the current pair. A flipped test leaves every suffix with rank 0 and gives a wrong order.
- **Mixing up positions and indices.** `lcp[i]` belongs to sorted position i and compares `SA[i − 1]` with `SA[i]`. It is not about the suffix that starts at index i. Fix: use `rankOf` to move between the two.
- **Resetting h to 0 on every step of Kasai's algorithm.** That makes it O(n²) again. Fix: keep h and only subtract 1 after writing `lcp[rankOf[i]]`.
- **Joining two strings without a unique separator.** A common prefix can then run across the join and give a match that is not real. Fix: put a character that appears in neither string between them.

## 12. When To Use It

Look for these signals in the problem statement.

- One fixed text gets many questions about its substrings, or many patterns must be searched in it.
- The question uses words like **repeated**, **longest common**, **distinct substrings** or the **k-th smallest substring**.
- Many suffixes of the same string must be compared with each other.
- The string is long, about 10⁵ characters or more. O(n²) work is then too slow.

![Decision chart. Many substring questions on one fixed string lead to a suffix array. Repeats need the LCP array too and plain search needs binary search. Otherwise try KMP, Z or hashing](images/strings-suffix-array/11-when-to-use-af437a5a.png)

*Check for one fixed string first, then whether repeats matter.*

### Classic Problems

- Longest Duplicate Substring, LeetCode 1044 (biggest LCP value, or binary search with a rolling hash)
- Longest repeated substring of a string (the banana example above)
- Number of distinct substrings (sum of n − SA[i] − lcp[i])
- Longest common substring of two strings (join with a separator and scan LCP)
- Many pattern queries on one large text (binary search on SA)

## 13. Key Takeaways

- A suffix array stores the starting indices of all suffixes in sorted order. For banana it is [5, 3, 1, 0, 4, 2].
- Sorting suffixes as strings costs O(n² log n). Prefix doubling sorts by 1, 2, 4 and more characters using rank pairs and runs in O(n log² n) with a normal sort.
- The pair (`rnk[i]`, `rnk[i + k]`) sorts suffixes by 2k characters. A missing half counts as −1.
- `lcp[i]` is the common prefix length of the neighbours `SA[i − 1]` and `SA[i]`. Kasai's algorithm builds it in O(n) by carrying h − 1 to the next suffix.
- The biggest LCP value gives the longest repeated substring. A pattern search is a binary search on SA in O(m log n).
- Reach for a suffix array when one fixed string gets many substring questions.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Longest Duplicate Substring](https://leetcode.com/problems/longest-duplicate-substring/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Advanced%20Topics/longest-duplicate-substring.md) |
