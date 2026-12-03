# Introduction to Tries

> Understand how tries store characters level by level and why they are fast for prefix searches

Source: https://algorithmxlr8.io/dsa-topic/tries-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/tries-introduction-d258d830a7ca01cec495.mp4)

[![Video lesson](images/tries-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/tries-introduction-d258d830a7ca01cec495.mp4)

## Introduction

A **trie** is a tree that stores words one letter at a time. Each node holds one letter. A word is the path from the top node down to the node of its last letter.

Think of the contact search on your phone. You type "ra" and the list shrinks to the names that start with ra. Type one more letter and it shrinks again. The phone does not read every contact from scratch on each key press. It just goes one step deeper with each new letter.

Tries power the autocomplete in search boxes and the word checks in spell checkers. In interviews they show up whenever a question is about **prefixes**, the starting letters of a word. The name comes from re**trie**val, and most people say it like "try".

By the end of this doc you will be able to build a trie by hand and code its insert, search and prefix search in O(L) time.

![Five words stored in one trie. The four words that start with ca share the path c then a. A double ring marks each node where a word ends](images/tries-introduction/01-overview-4c9268d6.png)

*Five words in one trie. Words that start the same way share one path.*

## 1. The Problem It Solves

Say you keep a small dictionary: `["cat", "car", "card", "care", "bat"]`. You need three things from it.

- Check if a whole word exists, like `car`.
- Check if any word starts with a prefix, like `ca`.
- **Autocomplete**: list every word that starts with the letters typed so far.

### The Naive Way

The usual first idea is a **hash set**. It stores whole words and tells you in about O(L) time whether one word is present. Here L is the length of the word.

Exact lookup is fast. Prefixes are the problem. A hash set only knows whole words. To find the words that start with `ca` it has to look at every word one by one.

| Word | First 2 letters | Starts with ca? |
|---|---|---|
| cat | ca | yes |
| car | ca | yes |
| card | ca | yes |
| care | ca | yes |
| bat | ba | no |

![The prefix ca is checked against all 5 words. cat, car, card and care match and bat does not](images/tries-introduction/02-hash-scan-db2d1af9.png)

*A hash set must look at every word to answer one prefix question.*

### Why the Naive Way Is Slow

With n words and a prefix of length L, one prefix query compares the prefix with all n words. That is **O(n × L)** work for every single query.

Autocomplete runs a query on every key press. With 1 lakh words, one key press can mean 1 lakh comparisons. Most of them are wasted on words that do not even start with the same letter.

## 2. The Core Idea

Look at the words again. `cat`, `car`, `card` and `care` all start with c and then a. A hash set stores those two letters four times.

A trie stores a shared start only once. All four words pass through the same c node and the same a node. Only after that do their paths split.

![To answer the prefix ca the walk goes root to c to a. The 4 words cat, car, card and care sit below a. The b branch is never visited](images/tries-introduction/03-core-idea-e31c0556.png)

*The prefix ca is a walk of 2 steps. Every word below a starts with ca.*

> 💡 **A word is a path from the root, and words with the same start share the same path.** To check a word or a prefix of length L, walk L steps down from the root.

Why does this always work? Every word that starts with ca must pass through the c node and then the a node. So just reaching that a node answers "does any word start with ca?". The words that start with b live in another branch and we never touch them.

The walk takes one step per letter of the prefix. That is **O(L)** and it does not depend on how many words are stored.

## 3. Structure of a Trie Node

Each node in a trie holds two things.

- **`children`**: links to the nodes of the next letters. With only lowercase letters a to z this is an array of 26 **slots**. A slot is `null` when no stored word continues with that letter.
- **`isEnd`**: a true or false flag. It is true when a complete word ends at this node.

The top node is called the **root**. It holds no letter. Its children are the first letters of all the words.

### From Letter to Slot

Letter `ch` goes to slot `ch - 'a'`. A computer stores characters as numbers and a to z are numbered in order. So `'a' - 'a'` is 0 and `'c' - 'a'` is 2.

| Letter | Slot | Used in this doc |
|---|---|---|
| a | 0 | cat, car |
| c | 2 | cat, car |
| d | 3 | dog |
| g | 6 | dog |
| o | 14 | dog |
| p | 15 | search for cap |
| r | 17 | car |
| t | 19 | cat |
| x | 23 | prefix dx |

### Inside the Node for a

Here is the a node after we insert `cat` and `car`. Slot 17 for r and slot 19 for t hold links. The other 24 slots are `null`.

![The children array of node a. Slot 17 links to r and slot 19 links to t. Every other slot is null and isEnd is false](images/tries-introduction/04-node-slots-598eb51f.png)

*Only 2 of the 26 slots are used. No word ends at a, so isEnd is false.*

### Why We Need isEnd

The word `car` sits inside `card`. Both walk through the same r node. Without a flag we cannot tell if car was inserted as a word or is only the start of card.

So we set `isEnd = true` on the last node of every inserted word. In the diagrams a node with a double ring has `isEnd = true`.

> **Note:** A word ends where its last letter is, not only at a leaf. In the first picture r has children d and e, and it still ends the word car.

## 4. How It Works

All three operations do the same walk. Start at the root and follow the slot for each letter in turn. They differ only in what they do when a slot is missing and what they return at the end.

![insert creates missing children and sets isEnd on the last node. search returns false on a missing child and isEnd at the end. startsWith returns false on a missing child and true at the end](images/tries-introduction/05-three-ops-2818f40c.png)

*One walk from the root with three different endings.*

### Insert

- Start with `curr` at the root.
- For each letter find its slot. If the child there is `null`, create a new node in it.
- Move `curr` down to that child.
- After the last letter set `curr.isEnd = true`.

### Search

- Walk the letters in the same way.
- If a child is missing, the word was never inserted. Return false.
- If the walk finishes, return `curr.isEnd`. The path may exist only because a longer word starts with it.

### Starts With

This is the same walk as search. A missing child means no word has this prefix, so return false. If the walk finishes, return true without looking at `isEnd`. A path that exists always belongs to at least one inserted word.

> 💡 **search** asks "does a word end here?" and checks `isEnd`. **startsWith** asks "does this path exist?" and returns true as soon as the walk finishes.

## 5. Step by Step Example

We start with an empty trie. It has only the root, so the node count is 1. Then we insert `cat`, `car` and `dog` and run six queries on the result.

In the insert pictures blue nodes are new and grey nodes are reused. White nodes are not touched. The edge labels show which slot each link sits in.

### Insert cat

Slot 2 for c is empty in the root. We create a node there. Slot 0 for a and slot 19 for t are empty too, so we create both. That is 3 new nodes. We mark t with `isEnd = true` and the trie now has 4 nodes.

![Path root to c to a to t through slots 2, 0 and 19. All three nodes are new and t is marked as a word end](images/tries-introduction/06-insert-cat-11657dac.png)

*Inserting cat creates 3 nodes. The trie has 4 nodes now.*

### Insert car

Slot 2 of the root already holds c. We move to it without creating anything. Slot 0 of c already holds a, so we move again. Slot 17 of a is empty. We create r there and mark it as a word end.

![c and a are reused. A new node r is added at slot 17 of a and marked as a word end next to t](images/tries-introduction/07-insert-car-d0de6160.png)

*car reuses c and a and adds only r. The trie has 5 nodes.*

### Insert dog

Slot 3 for d in the root is empty. So a new branch starts right at the root. We create d, then o at slot 14 and g at slot 6. Then we mark g as a word end.

![The root now has two children c and d. The new branch d to o to g uses slots 3, 14 and 6 and g is a word end](images/tries-introduction/08-insert-dog-1b284b28.png)

*dog shares nothing with the other words. It adds 3 nodes for a total of 8.*

| Word | Letter | Slot | Child exists? | Action | Nodes |
|---|---|---|---|---|---|
| cat | c | 2 | no | create | 2 |
| cat | a | 0 | no | create | 3 |
| cat | t | 19 | no | create, mark end | 4 |
| car | c | 2 | yes | move | 4 |
| car | a | 0 | yes | move | 4 |
| car | r | 17 | no | create, mark end | 5 |
| dog | d | 3 | no | create | 6 |
| dog | o | 14 | no | create | 7 |
| dog | g | 6 | no | create, mark end | 8 |

Three words with 9 letters in total gave only 7 nodes below the root. The 2 letters c and a of car were shared with cat.

### Search car

Blue nodes now show the walk. We go to c, then a, then r. All three exist and the walk ends at r. Node r has `isEnd = true`, so `search("car")` returns true.

![The walk root to c to a to r is shown in blue. r is a word end so the search returns true](images/tries-introduction/09-search-car-9973a744.png)

*Every letter of car exists and r is a word end.*

### Search ca and cap

For `ca` the walk reaches a and the letters run out. Node a has `isEnd = false` because nobody inserted ca as a word. So `search("ca")` returns false.

For `cap` the walk reaches a and then looks at slot 15 for p. That slot is `null`. The walk stops early and `search("cap")` returns false.

![The walk for ca stops at a, which has isEnd false. For cap the slot 15 for p under a is null](images/tries-introduction/10-search-ca-cap-4ed695ab.png)

*ca ends on a node that is not a word end. cap breaks at the missing p.*

### Prefix Checks

`startsWith("ca")` walks c and a. Both exist, so it returns true. It does not care that a is not a word end. `startsWith("do")` walks d and o and returns true in the same way.

`startsWith("dx")` finds d at slot 3 of the root. Then slot 23 for x under d is `null`, so it returns false.

![The walk for do goes root to d to o and returns true. Under d the slot 23 for x is null, so dx returns false](images/tries-introduction/11-prefix-do-dx-b0fbc903.png)

*do is a real path. dx breaks at the missing x.*

| Call | Walk | Stops at | Result |
|---|---|---|---|
| search("car") | c → a → r | r, isEnd true | true |
| search("ca") | c → a | a, isEnd false | false |
| search("cap") | c → a → p | p is null | false |
| startsWith("ca") | c → a | a | true |
| startsWith("do") | d → o | o | true |
| startsWith("dx") | d → x | x is null | false |

These six answers and the count of 8 nodes are exactly what the code below prints.

## 6. Code Implementation

`Trie` keeps the `root` and a counter `nodeCount` that starts at 1 for the root. `insert` adds a word, `search` checks for a whole word and `startsWith` checks for a prefix. The `main` function runs the dry run above and prints each answer.

C# uses PascalCase names such as `Insert` and `IsEnd`. Python uses snake_case names such as `starts_with` and `is_end`.

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

struct TrieNode {
    TrieNode* children[26];
    bool isEnd;

    TrieNode() {
        for (int i = 0; i < 26; i++) children[i] = nullptr;
        isEnd = false;
    }
};

class Trie {
public:
    TrieNode* root;
    int nodeCount;

    Trie() {
        root = new TrieNode();
        nodeCount = 1;
    }

    void insert(const string& word) {
        TrieNode* curr = root;
        for (char ch : word) {
            int idx = ch - 'a';
            if (curr->children[idx] == nullptr) {
                curr->children[idx] = new TrieNode();
                nodeCount++;
            }
            curr = curr->children[idx];
        }
        curr->isEnd = true;
    }

    bool search(const string& word) {
        TrieNode* curr = root;
        for (char ch : word) {
            int idx = ch - 'a';
            if (curr->children[idx] == nullptr) return false;
            curr = curr->children[idx];
        }
        return curr->isEnd;
    }

    bool startsWith(const string& prefix) {
        TrieNode* curr = root;
        for (char ch : prefix) {
            int idx = ch - 'a';
            if (curr->children[idx] == nullptr) return false;
            curr = curr->children[idx];
        }
        return true;
    }
};

int main() {
    Trie trie;
    trie.insert("cat");
    trie.insert("car");
    trie.insert("dog");
    cout << boolalpha;
    cout << "nodes = " << trie.nodeCount << endl;
    cout << "search(car) = " << trie.search("car") << endl;
    cout << "search(ca) = " << trie.search("ca") << endl;
    cout << "search(cap) = " << trie.search("cap") << endl;
    cout << "startsWith(ca) = " << trie.startsWith("ca") << endl;
    cout << "startsWith(do) = " << trie.startsWith("do") << endl;
    cout << "startsWith(dx) = " << trie.startsWith("dx") << endl;
    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Trie trie = new Trie();
        trie.insert("cat");
        trie.insert("car");
        trie.insert("dog");
        System.out.println("nodes = " + trie.nodeCount);
        System.out.println("search(car) = " + trie.search("car"));
        System.out.println("search(ca) = " + trie.search("ca"));
        System.out.println("search(cap) = " + trie.search("cap"));
        System.out.println("startsWith(ca) = " + trie.startsWith("ca"));
        System.out.println("startsWith(do) = " + trie.startsWith("do"));
        System.out.println("startsWith(dx) = " + trie.startsWith("dx"));
    }
}

class TrieNode {
    TrieNode[] children = new TrieNode[26];
    boolean isEnd = false;
}

class Trie {
    TrieNode root = new TrieNode();
    int nodeCount = 1;

    void insert(String word) {
        TrieNode curr = root;
        for (char ch : word.toCharArray()) {
            int idx = ch - 'a';
            if (curr.children[idx] == null) {
                curr.children[idx] = new TrieNode();
                nodeCount++;
            }
            curr = curr.children[idx];
        }
        curr.isEnd = true;
    }

    boolean search(String word) {
        TrieNode curr = root;
        for (char ch : word.toCharArray()) {
            int idx = ch - 'a';
            if (curr.children[idx] == null) return false;
            curr = curr.children[idx];
        }
        return curr.isEnd;
    }

    boolean startsWith(String prefix) {
        TrieNode curr = root;
        for (char ch : prefix.toCharArray()) {
            int idx = ch - 'a';
            if (curr.children[idx] == null) return false;
            curr = curr.children[idx];
        }
        return true;
    }
}

```

**python**

```python
class TrieNode:
    def __init__(self):
        self.children = [None] * 26
        self.is_end = False


class Trie:
    def __init__(self):
        self.root = TrieNode()
        self.node_count = 1

    def insert(self, word):
        curr = self.root
        for ch in word:
            idx = ord(ch) - ord('a')
            if curr.children[idx] is None:
                curr.children[idx] = TrieNode()
                self.node_count += 1
            curr = curr.children[idx]
        curr.is_end = True

    def search(self, word):
        curr = self.root
        for ch in word:
            idx = ord(ch) - ord('a')
            if curr.children[idx] is None:
                return False
            curr = curr.children[idx]
        return curr.is_end

    def starts_with(self, prefix):
        curr = self.root
        for ch in prefix:
            idx = ord(ch) - ord('a')
            if curr.children[idx] is None:
                return False
            curr = curr.children[idx]
        return True


if __name__ == "__main__":
    trie = Trie()
    trie.insert("cat")
    trie.insert("car")
    trie.insert("dog")
    print("nodes =", trie.node_count)
    print("search(car) =", str(trie.search("car")).lower())
    print("search(ca) =", str(trie.search("ca")).lower())
    print("search(cap) =", str(trie.search("cap")).lower())
    print("startsWith(ca) =", str(trie.starts_with("ca")).lower())
    print("startsWith(do) =", str(trie.starts_with("do")).lower())
    print("startsWith(dx) =", str(trie.starts_with("dx")).lower())

```

**csharp**

```csharp
using System;

class TrieNode
{
    public TrieNode[] Children = new TrieNode[26];
    public bool IsEnd = false;
}

class Trie
{
    public TrieNode Root = new TrieNode();
    public int NodeCount = 1;

    public void Insert(string word)
    {
        TrieNode curr = Root;
        foreach (char ch in word)
        {
            int idx = ch - 'a';
            if (curr.Children[idx] == null)
            {
                curr.Children[idx] = new TrieNode();
                NodeCount++;
            }
            curr = curr.Children[idx];
        }
        curr.IsEnd = true;
    }

    public bool Search(string word)
    {
        TrieNode curr = Root;
        foreach (char ch in word)
        {
            int idx = ch - 'a';
            if (curr.Children[idx] == null) return false;
            curr = curr.Children[idx];
        }
        return curr.IsEnd;
    }

    public bool StartsWith(string prefix)
    {
        TrieNode curr = Root;
        foreach (char ch in prefix)
        {
            int idx = ch - 'a';
            if (curr.Children[idx] == null) return false;
            curr = curr.Children[idx];
        }
        return true;
    }
}

class Program
{
    static string Show(bool value)
    {
        return value ? "true" : "false";
    }

    static void Main()
    {
        Trie trie = new Trie();
        trie.Insert("cat");
        trie.Insert("car");
        trie.Insert("dog");
        Console.WriteLine("nodes = " + trie.NodeCount);
        Console.WriteLine("search(car) = " + Show(trie.Search("car")));
        Console.WriteLine("search(ca) = " + Show(trie.Search("ca")));
        Console.WriteLine("search(cap) = " + Show(trie.Search("cap")));
        Console.WriteLine("startsWith(ca) = " + Show(trie.StartsWith("ca")));
        Console.WriteLine("startsWith(do) = " + Show(trie.StartsWith("do")));
        Console.WriteLine("startsWith(dx) = " + Show(trie.StartsWith("dx")));
    }
}

```

**go**

```go
package main

import "fmt"

type TrieNode struct {
	children [26]*TrieNode
	isEnd    bool
}

type Trie struct {
	root      *TrieNode
	nodeCount int
}

func newTrie() *Trie {
	return &Trie{root: &TrieNode{}, nodeCount: 1}
}

func (t *Trie) insert(word string) {
	curr := t.root
	for _, ch := range word {
		idx := ch - 'a'
		if curr.children[idx] == nil {
			curr.children[idx] = &TrieNode{}
			t.nodeCount++
		}
		curr = curr.children[idx]
	}
	curr.isEnd = true
}

func (t *Trie) search(word string) bool {
	curr := t.root
	for _, ch := range word {
		idx := ch - 'a'
		if curr.children[idx] == nil {
			return false
		}
		curr = curr.children[idx]
	}
	return curr.isEnd
}

func (t *Trie) startsWith(prefix string) bool {
	curr := t.root
	for _, ch := range prefix {
		idx := ch - 'a'
		if curr.children[idx] == nil {
			return false
		}
		curr = curr.children[idx]
	}
	return true
}

func main() {
	trie := newTrie()
	trie.insert("cat")
	trie.insert("car")
	trie.insert("dog")
	fmt.Println("nodes =", trie.nodeCount)
	fmt.Println("search(car) =", trie.search("car"))
	fmt.Println("search(ca) =", trie.search("ca"))
	fmt.Println("search(cap) =", trie.search("cap"))
	fmt.Println("startsWith(ca) =", trie.startsWith("ca"))
	fmt.Println("startsWith(do) =", trie.startsWith("do"))
	fmt.Println("startsWith(dx) =", trie.startsWith("dx"))
}

```

- `idx = ch - 'a'` turns a letter into its slot. For c it gives 2 and for t it gives 19. Python writes it as `ord(ch) - ord('a')`.
- In `insert` a `null` slot means no stored word continues with this letter yet. We create a node there and add 1 to `nodeCount`.
- `curr = curr.children[idx]` moves one level down. Each letter costs exactly one step.
- `search` returns false as soon as a slot is missing. If the loop finishes it returns `curr.isEnd`. That is why ca gives false even though its path exists.
- `startsWith` is the same loop. The only change is `return true` at the end.
- The program prints `nodes = 8`. The three searches print `true`, `false` and `false`. The three prefix checks print `true`, `true` and `false`. This matches the dry run.

> **Note:** This code assumes every word uses only lowercase letters a to z. A capital letter or a digit would give a slot outside 0 to 25. Convert the input to lowercase first or use the map version below.

## 7. Memory Use and the Map Version

Tries are fast, but the array version uses a lot of memory. Every node keeps 26 slots even when it uses only one or two of them.

Here is a rough count. Store 1,000 words with an average length of 5 letters. If no prefixes are shared, that makes up to 5,000 nodes.

On a 64 bit machine one link takes 8 bytes. So the slots of one node need 26 × 8 = 208 bytes. Then 5,000 × 208 = 1,040,000 bytes, which is about 1 MB for just 1,000 words.

Our dry run shows the waste clearly. Its 8 nodes hold 8 × 26 = 208 slots, but only 7 of them hold a link.

### Store Only the Letters That Exist

The fix is to use a **hash map** for `children`. A hash map stores key and value pairs, here a letter and its child node. It keeps one entry only for each letter that really appears. In the dry run the root would hold just 2 entries, c and d.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_map>
using namespace std;

struct TrieNode {
    unordered_map<char, TrieNode*> children;
    bool isEnd = false;
};

class Trie {
public:
    TrieNode* root = new TrieNode();

    void insert(const string& word) {
        TrieNode* curr = root;
        for (char ch : word) {
            if (curr->children.count(ch) == 0) {
                curr->children[ch] = new TrieNode();
            }
            curr = curr->children[ch];
        }
        curr->isEnd = true;
    }

    bool search(const string& word) {
        TrieNode* curr = root;
        for (char ch : word) {
            if (curr->children.count(ch) == 0) return false;
            curr = curr->children[ch];
        }
        return curr->isEnd;
    }
};

int main() {
    Trie trie;
    trie.insert("cat");
    trie.insert("car");
    trie.insert("dog");
    cout << boolalpha;
    cout << "root children = " << trie.root->children.size() << endl;
    cout << "search(car) = " << trie.search("car") << endl;
    cout << "search(card) = " << trie.search("card") << endl;
    return 0;
}

```

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        Trie trie = new Trie();
        trie.insert("cat");
        trie.insert("car");
        trie.insert("dog");
        System.out.println("root children = " + trie.root.children.size());
        System.out.println("search(car) = " + trie.search("car"));
        System.out.println("search(card) = " + trie.search("card"));
    }
}

class TrieNode {
    Map<Character, TrieNode> children = new HashMap<>();
    boolean isEnd = false;
}

class Trie {
    TrieNode root = new TrieNode();

    void insert(String word) {
        TrieNode curr = root;
        for (char ch : word.toCharArray()) {
            if (!curr.children.containsKey(ch)) {
                curr.children.put(ch, new TrieNode());
            }
            curr = curr.children.get(ch);
        }
        curr.isEnd = true;
    }

    boolean search(String word) {
        TrieNode curr = root;
        for (char ch : word.toCharArray()) {
            if (!curr.children.containsKey(ch)) return false;
            curr = curr.children.get(ch);
        }
        return curr.isEnd;
    }
}

```

**python**

```python
class TrieNode:
    def __init__(self):
        self.children = {}
        self.is_end = False


class Trie:
    def __init__(self):
        self.root = TrieNode()

    def insert(self, word):
        curr = self.root
        for ch in word:
            if ch not in curr.children:
                curr.children[ch] = TrieNode()
            curr = curr.children[ch]
        curr.is_end = True

    def search(self, word):
        curr = self.root
        for ch in word:
            if ch not in curr.children:
                return False
            curr = curr.children[ch]
        return curr.is_end


if __name__ == "__main__":
    trie = Trie()
    trie.insert("cat")
    trie.insert("car")
    trie.insert("dog")
    print("root children =", len(trie.root.children))
    print("search(car) =", str(trie.search("car")).lower())
    print("search(card) =", str(trie.search("card")).lower())

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class TrieNode
{
    public Dictionary<char, TrieNode> Children = new Dictionary<char, TrieNode>();
    public bool IsEnd = false;
}

class Trie
{
    public TrieNode Root = new TrieNode();

    public void Insert(string word)
    {
        TrieNode curr = Root;
        foreach (char ch in word)
        {
            if (!curr.Children.ContainsKey(ch))
            {
                curr.Children[ch] = new TrieNode();
            }
            curr = curr.Children[ch];
        }
        curr.IsEnd = true;
    }

    public bool Search(string word)
    {
        TrieNode curr = Root;
        foreach (char ch in word)
        {
            if (!curr.Children.ContainsKey(ch)) return false;
            curr = curr.Children[ch];
        }
        return curr.IsEnd;
    }
}

class Program
{
    static string Show(bool value)
    {
        return value ? "true" : "false";
    }

    static void Main()
    {
        Trie trie = new Trie();
        trie.Insert("cat");
        trie.Insert("car");
        trie.Insert("dog");
        Console.WriteLine("root children = " + trie.Root.Children.Count);
        Console.WriteLine("search(car) = " + Show(trie.Search("car")));
        Console.WriteLine("search(card) = " + Show(trie.Search("card")));
    }
}

```

**go**

```go
package main

import "fmt"

type TrieNode struct {
	children map[rune]*TrieNode
	isEnd    bool
}

func newTrieNode() *TrieNode {
	return &TrieNode{children: map[rune]*TrieNode{}}
}

type Trie struct {
	root *TrieNode
}

func (t *Trie) insert(word string) {
	curr := t.root
	for _, ch := range word {
		if _, ok := curr.children[ch]; !ok {
			curr.children[ch] = newTrieNode()
		}
		curr = curr.children[ch]
	}
	curr.isEnd = true
}

func (t *Trie) search(word string) bool {
	curr := t.root
	for _, ch := range word {
		next, ok := curr.children[ch]
		if !ok {
			return false
		}
		curr = next
	}
	return curr.isEnd
}

func main() {
	trie := &Trie{root: newTrieNode()}
	trie.insert("cat")
	trie.insert("car")
	trie.insert("dog")
	fmt.Println("root children =", len(trie.root.children))
	fmt.Println("search(car) =", trie.search("car"))
	fmt.Println("search(card) =", trie.search("card"))
}

```

- `children` now maps a letter straight to a node. We no longer need `ch - 'a'`.
- A missing letter is simply a missing key. We check it with `count` in C++, `containsKey` in Java, `in` in Python, `ContainsKey` in C# and the two value lookup in Go.
- The program prints `root children = 2`. Then `search("car")` gives true and `search("card")` gives false because card was never inserted.

| Children as | Memory per node | Cost per step | Best for |
|---|---|---|---|
| Array of 26 | 26 slots always | direct index, fastest | only a to z |
| Hash map | one entry per child | hashing, a little slower | big or unknown alphabets |

> 💡 **Array children trade memory for speed. Map children trade a little speed for much less memory.**

## 8. Trie vs Hash Set

Both can answer "is this word stored?". The difference shows up as soon as prefixes come in.

| Operation | Hash set | Trie |
|---|---|---|
| Insert a word | O(L) average | O(L) |
| Exact search | O(L) average | O(L) |
| Does any word start with a prefix? | O(n × L) | O(L) |
| List all words with a prefix | O(n × L) | O(L + K) |
| Memory | all letters of all words | one node per letter, shared starts stored once |

Here n is the number of words and L is the length of the word or prefix. K is the number of nodes below the prefix node that we visit to list the matching words.

A hash set also needs O(L) for one word because it must read every letter to compute the hash. So for exact lookups both are about equally fast. Pick a hash set when you only need exact lookups and a trie when prefixes matter.

## 9. Time and Space Complexity

Every operation moves one level per letter. So the time depends on the length of the word and not on how many words are stored.

| Operation | Time | Space | Why |
|---|---|---|---|
| insert(word) | O(L) | O(L) extra | one step per letter, at most L new nodes |
| search(word) | O(L) | O(1) | one step per letter, no new nodes |
| startsWith(prefix) | O(L) | O(1) | same walk as search |
| Whole trie | O(N) to build | O(N × 26) array, O(N) map | N = total letters in all words |

L is the length of the word or prefix. N is the total number of letters across all inserted words. Each letter creates at most one node, so the trie has at most N + 1 nodes with the root.

With the array version each node costs 26 slots. That gives O(N × 26) space. In Big O it is still O(N) because 26 is a constant, but in real memory it is much bigger than the map version.

Shared prefixes make the real count smaller. Our 3 words have 9 letters in total, yet the trie has only 7 nodes below the root.

## 10. Common Mistakes

These are the bugs beginners hit most often with tries.

- **Forgetting to set isEnd.** Then `search("car")` returns false even after you insert car. Fix: set `curr.isEnd = true` after the loop in insert.
- **Returning true at the end of search.** Then search for ca says yes only because cat exists. Fix: search returns `curr.isEnd`. Only startsWith returns true.
- **Setting isEnd inside the loop.** That marks every prefix as a word, so c and ca become words too. Fix: set it once after the last letter.
- **Wrong slot index.** Using `ch` directly, or `ch - 'A'` on lowercase input, gives slots outside 0 to 25. Fix: use `ch - 'a'` and make sure the input is lowercase a to z.
- **Creating nodes in search.** Copying the insert loop into search with its create line adds junk nodes on every failed lookup. Fix: search and startsWith only read the trie and return false on a missing child.
- **Using the 26 slot array for a big alphabet.** Capital letters, digits or Unicode break the index or waste huge memory. Fix: use a hash map for children.

## 11. When To Use It

Look for these signals in the problem statement.

- It talks about **prefixes**, such as "words that start with" or autocomplete.
- Many words are inserted once and then queried many times.
- It asks for the **longest common prefix** of a group of strings.
- It searches for many words at once in a grid or a long text.
- It works with the bits of numbers, such as the maximum XOR of two numbers. Each bit is a letter with only 2 choices.

![Decision chart. With many strings and prefix questions use a trie. Use array children for a small fixed alphabet and map children otherwise](images/tries-introduction/12-when-to-use-6d9c51ae.png)

*First check for prefix questions. Then pick array or map children.*

### Classic Problems

- Implement Trie (Prefix Tree), LeetCode 208 (the code above)
- Design Add and Search Words Data Structure, LeetCode 211 (search with a dot wildcard)
- Word Search II, LeetCode 212 (many words in one grid)
- Longest Common Prefix, LeetCode 14
- Maximum XOR of Two Numbers in an Array, LeetCode 421 (a trie of bits)

## 12. Key Takeaways

- A trie stores words letter by letter. Each word is a path from the root, and words with the same start share the same nodes.
- Each node has `children` for the next letters and an `isEnd` flag that marks where a word ends.
- Insert, search and startsWith all walk one step per letter. Each costs O(L) no matter how many words are stored.
- search checks `isEnd` at the end. startsWith only checks that the path exists.
- The 26 slot array is fast but heavy on memory. A hash map of children saves memory and handles any character.
- Reach for a trie when a problem is about prefixes, autocomplete or many words searched together.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Implement Trie (Prefix Tree)](https://leetcode.com/problems/implement-trie-prefix-tree/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Tries/implement-trie-prefix-tree.md) |
| 2 | [Design Add and Search Words Data Structure](https://leetcode.com/problems/design-add-and-search-words-data-structure/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Tries/design-add-and-search-words-data-structure.md) |
| 3 | [Search Suggestions System](https://leetcode.com/problems/search-suggestions-system/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Tries/search-suggestions-system.md) |
| 4 | [Longest Word in Dictionary](https://leetcode.com/problems/longest-word-in-dictionary/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Tries/longest-word-in-dictionary.md) |
| 5 | [Maximum XOR of Two Numbers in an Array](https://leetcode.com/problems/maximum-xor-of-two-numbers-in-an-array/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bit%20Manipulation/maximum-xor-of-two-numbers-in-an-array.md) |
| 6 | [Word Search II](https://leetcode.com/problems/word-search-ii/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Recursion%20And%20Backtracking/word-search-ii.md) |
