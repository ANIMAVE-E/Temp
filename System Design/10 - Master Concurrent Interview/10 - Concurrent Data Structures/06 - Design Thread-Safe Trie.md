# Design Thread-Safe Trie

*Master Concurrent Interview › Concurrent Data Structures*

Source: https://algorithmxlr8.io/concurrency/design-thread-safe-trie

*A trie's tree shape gives it a genuinely local access pattern unlike the classic heap covered in the previous topic since inserting or searching for a word only ever touches the specific path of nodes spelling out that word rather than scattering across the entire structure. That locality is exactly what makes a trie a strong candidate for the fine grained per node locking technique covered earlier in this course.*

---

## 1. Why A Trie's Access Pattern Favors Fine Grained Locking

Inserting or looking up a word only ever walks one specific path from the root down through however many characters that word contains. It never needs to touch nodes belonging to a completely unrelated branch of the trie at all.

![Inserting a word only touching the specific path of nodes spelling out that exact word and never touching nodes on a completely unrelated branch of the trie unlike the scattered access pattern the classic heap has](../images/design-thread-safe-trie/1788729327114-789086297.png)

> 💡 **Definition**
> 
> This design problem asks for a trie data structure that supports safe concurrent insertion and lookup of strings. A trie's naturally local per word access pattern makes fine grained per node locking a strong fit unlike structures with a more scattered access pattern.

---

## 2. Locking At The Individual Node Level

Giving each individual node its own lock follows the exact fine grained locking technique covered earlier in this course. It lets two threads inserting words that diverge early such as cat and dog proceed almost entirely in parallel since they touch almost entirely different sets of nodes.

![A root node with its own lock branching to separate child nodes for different starting letters each with their own independent lock. This lets insertions down different branches proceed with minimal contention between them](../images/design-thread-safe-trie/1788729328005-95233236.png)

**java**

```java
class TrieNode {
    final Map<Character, TrieNode> children = new ConcurrentHashMap<>();
    volatile boolean isEndOfWord = false;
}

class ConcurrentTrie {
    private final TrieNode root = new TrieNode();

    void insert(String word) {
        TrieNode current = root;
        for (char c : word.toCharArray()) {
            current = current.children.computeIfAbsent(c, ch -> new TrieNode());
        }
        current.isEndOfWord = true;
    }
}
```

*Each node using its own ConcurrentHashMap for its children which lets computeIfAbsent atomically create or find the correct child node without needing an explicit lock object at all*

---

## 3. The Race Condition A Naive Version Would Hit

Two threads simultaneously inserting words that share a common prefix such as cat and car both walk down to the shared node for the letter c at nearly the same moment. A naive check then create sequence for the next character risks both threads seeing that character missing and both creating a separate duplicate node.

![Two threads simultaneously inserting cat and car both checking whether a child node for the letter c already exists and both seeing it missing. This causes both threads to create a duplicate node for the exact same character](../images/design-thread-safe-trie/1788729328739-492287597.png)

> **Interview Tip**
> 
> Using computeIfAbsent on a ConcurrentHashMap per node rather than a manual check then create sequence is exactly the kind of atomic operation insight that avoids this race entirely without needing an explicit lock object per node.

---

## 4. Why ConcurrentHashMap Per Node Elegantly Avoids Explicit Locks

Rather than manually managing a lock object for every single trie node using a ConcurrentHashMap for each node's children delegates the actual fine grained locking work to the exact same internal segmented locking covered in the concurrent hash map topic earlier in this section.

---

## 5. Handling Concurrent Reads During An Active Insert

A lookup traversing a path that another thread is simultaneously extending with a new child node either sees that new child already present or does not depending purely on timing. It never observes a partially constructed node since ConcurrentHashMap's own atomic operations guarantee a node is either fully visible or not visible at all.

---

## 6. Handling Concurrent Deletion Safely

Deleting a word requires clearing the isEndOfWord flag on its final node and potentially pruning now unused nodes back up the path. This must be done carefully to avoid removing a node another word still depends on for its own path.

**java**

```java
// unsetting the flag alone is safe and simple, avoids risky concurrent pruning entirely
boolean delete(String word) {
    TrieNode current = root;
    for (char c : word.toCharArray()) {
        current = current.children.get(c);
        if (current == null) return false;
    }
    current.isEndOfWord = false;
    return true;
}
```

*A simplified deletion that only clears the end of word flag and deliberately skips pruning unused nodes. This trades a small amount of unused memory for significantly simpler and safer concurrent deletion logic*

---

## 7. Common Mistakes Engineers Make On This Problem

- Using a manual check then create sequence for child nodes instead of an atomic computeIfAbsent call
- Applying one single lock for the entire trie despite its naturally local access pattern favoring fine grained locking
- Attempting aggressive concurrent node pruning during deletion without carefully verifying no other word depends on that node
- Forgetting that the end of word flag itself needs to be visible correctly across threads which volatile addresses

---

## 8. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate can recognize a structure whose access pattern genuinely favors fine grained locking and apply an elegant atomic solution like computeIfAbsent rather than defaulting to a coarse lock out of habit.

---

## 9. How To Explain Your Design Cleanly In An Interview

1. Explain why a trie's per word access pattern is naturally local and favors fine grained locking
2. Propose using a ConcurrentHashMap per node for children with computeIfAbsent for atomic child creation
3. Walk through why this avoids the duplicate node race a naive check then create sequence would hit
4. Mention why deletion is handled more carefully often by only clearing the end flag rather than pruning

---

## 10. Common Misconceptions

- A trie is not automatically slower under concurrency just because it is a tree structure with many small nodes
- Using ConcurrentHashMap per node is not overkill since it elegantly delegates the actual locking work needed
- This structure does not need a single coarse lock the way the classic array backed heap genuinely benefits from one
- Skipping node pruning during deletion is not a bug since it is a deliberate simplification trading memory for safety

---

## 11. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does a trie's access pattern favor fine grained locking more than a classic array backed heap does
2. How does computeIfAbsent on a ConcurrentHashMap avoid the duplicate node creation race
3. Why can a lookup never observe a partially constructed node during a concurrent insert
4. Why does deletion in this design often skip pruning unused nodes rather than removing them

> 💡 **Self Check**
> 
> If you can explain exactly why computeIfAbsent avoids the check then create race you have genuinely internalized this design problem.

---

## 12. Key Takeaway

1. A trie's naturally local per word access pattern makes it a strong fit for fine grained per node locking
2. A ConcurrentHashMap per node with computeIfAbsent elegantly avoids the duplicate child node race
3. Concurrent lookups never observe a partially constructed node thanks to the underlying map's atomic guarantees
4. The next topic applies the techniques from this entire section together in hands on concurrent data structure exercises
