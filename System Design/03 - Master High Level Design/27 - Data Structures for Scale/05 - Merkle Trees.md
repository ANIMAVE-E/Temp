# Merkle Trees

*Master High Level Design › Data Structures for Scale*

Source: https://algorithmxlr8.io/hld/merkle-trees

Say two servers are supposed to be holding the exact same 10 million row table. A sync job ran overnight. How do you check if the two copies actually match, without shipping 10 million rows across the network and comparing them field by field?

The obvious answer is to hash the whole table on both sides and compare the two hashes. That works, until they don't match. Then what? A single hash tells you something is different somewhere in those 10 million rows, but it gives you zero clues about which row. You're stuck comparing everything anyway.

This is exactly the problem Merkle trees were built to solve: compare huge amounts of data cheaply, and when something doesn't match, find out exactly what changed without touching the rest.

![Two servers comparing their full datasets byte by byte instead of using hashes](../images/merkle-trees/1785306474778-945488266.png)

A Merkle tree does this by hashing your data in small pieces, then hashing those hashes together in pairs, over and over, until you're left with one hash at the top that represents everything underneath it. Compare two of these top hashes and you instantly know if anything changed anywhere in the dataset.

> A Merkle tree is a tree of hashes. Every leaf hashes one block of data, every parent hashes the concatenation of its children's hashes, and the single hash at the root represents the entire dataset underneath it.

---

## 1. The problem: comparing data without moving all of it

Distributed systems constantly need to answer one question: do these two copies of the data match? Two database replicas after a network partition. Two git repositories that both claim to be up to date. Two peers on a blockchain network who both think they have the latest block. In every case, moving the full dataset over the network just to compare it is wasteful, and sometimes flat out impossible at scale.

---

### 1.1 Comparing everything, byte by byte, doesn't scale

The naive approach is to send one side's data to the other and diff it record by record. For a config file with 20 lines, fine. For a 500 GB replica or a blockchain with years of transaction history, this is a nonstarter. You'd end up transferring more data just to check for a difference than the original sync job transferred in the first place.

- Bandwidth: shipping a whole dataset just to compare it can cost more than the data is worth.
- Time: comparing millions of records field by field is slow even when both copies sit on the same machine.
- It doesn't scale: the comparison cost grows in a straight line with dataset size, forever.

---

### 1.2 Hashing the whole thing tells you it's different, not where

A cheaper trick is to hash the entire dataset on both sides and compare the two hashes. One round trip, one comparison, done. If the hashes match, you know with near certainty the data is identical.

But if they don't match, you've learned almost nothing useful. Something, somewhere in that dataset, is different, and a single hash gives you no way to narrow it down. You're back to comparing the whole thing just to find the one differing record.

> **The gap Merkle trees fill**
> 
> You want the cheapness of a single hash comparison when things already match, plus a fast way to localize the difference when they don't. A single flat hash gives you the first but not the second. That gap is exactly what a Merkle tree closes.

---

## 2. How a Merkle tree is actually built

A Merkle tree is built from the bottom up. You start with your raw data broken into blocks, hash each block individually, then keep combining and hashing pairs of hashes until only one is left.

---

### 2.1 Start by hashing the leaves

Split your data into blocks, whatever makes sense for the use case: rows in a table, files in a commit, transactions in a block. Hash each block on its own. These hashes become the leaf nodes of the tree.

![Four individual data blocks each hashed into a separate leaf node](../images/merkle-trees/1785306477058-533252786.png)

Each leaf only knows about its own tiny slice of data. It has no idea what's happening anywhere else in the dataset. That's on purpose. It's exactly what lets you isolate a change later without touching the rest of the tree.

---

### 2.2 Climb up: every parent hashes its children

Take the leaf hashes two at a time, concatenate each pair, and hash the result. That gives you the next level up, with half as many nodes as before. Repeat: hash pairs of parent hashes to get grandparent hashes, and keep climbing.

![Pairs of leaf hashes combined and hashed into parent hashes](../images/merkle-trees/1785306478847-984058917.png)

> **What if there's an odd number of blocks**
> 
> Most real implementations duplicate the last hash at a level when the count is odd, pairing it with itself, so every level still has something to combine. Bitcoin's Merkle tree does exactly this.

---

### 2.3 One root hash represents everything underneath it

Keep combining pairs until only a single hash remains, the root hash. This one value is a fingerprint of the entire dataset. Change a single byte in a single leaf block, anywhere in the whole tree, and that change ripples all the way up, altering every hash on the path from that leaf to the root, including the root itself.

![Two parent hashes combining into a single root hash at the top of the tree](../images/merkle-trees/1785306480498-207562122.png)

That ripple effect is the whole trick. It means the root hash is sensitive to every single bit of the underlying data, while still being a fixed, small size no matter how big the dataset behind it grows.

---

## 3. Comparing two trees

Once both sides have built a Merkle tree over their data using the same block boundaries and the same hash function, comparing them is simple: start at the top and only go deeper when you actually have to.

---

### 3.1 Same root, same data, stop right there

If both sides compute the same root hash, the datasets are identical for all practical purposes. You're done after a single hash comparison, whether the dataset behind it has 10 rows or 10 billion.

![Two matching root hashes confirming both datasets are identical](../images/merkle-trees/1785306482435-717286047.png)

This is the case that makes the whole setup worth it. In a healthy system, two replicas usually already agree. You want that common case to be nearly free, and a single hash comparison is about as cheap as it gets.

---

### 3.2 Different roots: walk down instead of starting over

If the root hashes don't match, you know something differs, but not what yet. Instead of giving up and comparing every record, you fetch the next level of hashes from both sides and compare them pair by pair.

![Two differing root hashes triggering a walk down the tree](../images/merkle-trees/1785306484604-154793816.png)

Wherever a pair of hashes at that level matches, you can skip that whole subtree, everything under it is guaranteed identical. Wherever a pair doesn't match, you recurse one level deeper into just that branch.

![Walking down the tree following the mismatched branch to isolate one differing leaf](../images/merkle-trees/1785396524936-4345952.png)

Keep repeating this at each level and you end up walking a single path down the tree, not the whole tree, straight to the one leaf, or handful of leaves, that actually changed. For a tree with a million leaves, that's roughly 20 hash comparisons instead of a million record comparisons.

> **Why this is logarithmic**
> 
> Each step down the tree cuts the number of candidate leaves in half, the same idea behind binary search. A tree over a million records is only about 20 levels deep, so pinpointing a single differing record takes on the order of 20 comparisons, not a million.

---

## 4. Worked example: anti-entropy repair between two replicas

Picture a key value store with two replicas, Replica A and Replica B, each holding the same 8 keys, k1 through k8. A network blip meant Replica B missed one update: its value for k5 is stale.

> 🧪 **Setting the scene**
> 
> Replica A has the current value for k5. Replica B still has the old one. Everything else, k1 to k4 and k6 to k8, is identical on both sides. Neither replica knows in advance which key is wrong, they just know a repair pass is due.

Both replicas build a Merkle tree over their local keys, hashing each key's value into a leaf and combining pairs of leaves up to a root, using the same key ordering and the same hash function so the two trees line up structurally.

Replica A sends its root hash to Replica B. B compares it to its own root hash. They don't match, so B asks A for the next level down: two hashes, one covering k1 through k4, one covering k5 through k8.

B compares its own two hashes at that level against A's. The k1 to k4 hash matches. The k5 to k8 hash doesn't. B can already ignore k1 through k4 entirely, the mismatch has to live somewhere in k5 to k8.

One more level down, and the same thing happens: the k5 to k6 pair mismatches, the k7 to k8 pair matches. One more step after that isolates k5 by itself as the only key that actually differs.

![Two replicas comparing their Merkle trees level by level during anti-entropy repair](../images/merkle-trees/1785306488134-265789298.png)

Total cost: a handful of small hash comparisons, maybe 3 to 4 round trips depending on tree depth, to find exactly one bad key out of eight. Now scale that up to two replicas each holding tens of millions of keys. The comparison cost barely grows, it still tracks roughly with the depth of the tree, while comparing every key directly would grow with the size of the entire dataset.

![Only the divergent branch containing the stale key being resynced between replicas](../images/merkle-trees/1785306489912-66074854.png)

Only k5 gets resynced. Replica B pulls the current value from Replica A, updates its local copy, and the two replicas are back in sync, having transferred a single key's worth of data plus a small number of hash comparisons.

---

## 5. Where Merkle trees actually show up

Merkle trees aren't a niche academic idea. They quietly run some of the most widely used systems in the industry.

---

### 5.1 Git: every commit is built on a Merkle tree

Every commit in Git is the root of a Merkle tree. A commit points to a tree object, which points to blobs holding individual file contents and to other tree objects for subdirectories, each one identified by the hash of its own contents.

![A Git commit hash pointing to a tree object containing hashed file blobs](../images/merkle-trees/1785306491595-778175423.png)

Change a single character in a single file and the blob hash changes, which changes the tree hash above it, which changes the commit hash. That's why two commits with identical content always land on identical hashes, and why Git can skip straight to the files that actually changed instead of re-reading every file in the repository.

---

### 5.2 Blockchain: proving a transaction belongs to a block

Bitcoin and most other blockchains store all the transactions in a block as leaves of a Merkle tree, then put only the resulting root hash in the block header. Anyone can prove a specific transaction is included in a block by requesting just the small set of sibling hashes on the path from that transaction up to the root, called a Merkle proof, without downloading every other transaction in the block.

![Individual transactions hashed together into a single block header root hash](../images/merkle-trees/1785306493311-877872016.png)

This is what lets a lightweight wallet on a phone verify a payment happened without storing the entire blockchain. It's the same walk down the tree used for anti-entropy repair, just aimed at proving membership instead of finding a mismatch.

---

### 5.3 Cassandra and DynamoDB: anti-entropy repair between replicas

Distributed databases like Cassandra keep multiple replicas of the same data around for availability. Replicas drift apart over time from missed writes, network partitions, or nodes going temporarily offline. Anti-entropy repair is the background process that finds and fixes that drift.

Cassandra builds a Merkle tree over each replica's data during a repair pass, exchanges root hashes with the other replicas, and walks down to find the differing ranges of keys, exactly the process worked through in the example above. DynamoDB leans on the same idea for its own replica reconciliation.

> **It's the same trick everywhere**
> 
> Git, Bitcoin, and Cassandra look nothing alike on the surface, but underneath they're all solving the same problem: confirm two things match cheaply, and if they don't, find the difference fast without comparing everything.

---

## 6. Building one yourself

The tree structure is simple enough to build in a few lines of code. Here's a small implementation that hashes a list of data blocks into a Merkle tree and keeps every level around, so you can inspect the root or walk down it later.

---

### 6.1 Hashing leaves and building the tree upward

**javascript**

```javascript
const crypto = require('crypto');

function hashBlock(data) {
  return crypto.createHash('sha256').update(data).digest('hex');
}

function buildMerkleTree(blocks) {
  let level = blocks.map(hashBlock);
  const tree = [level];

  while (level.length > 1) {
    const nextLevel = [];
    for (let i = 0; i < level.length; i += 2) {
      const left = level[i];
      const right = level[i + 1] || left; // duplicate the last hash on an odd count
      nextLevel.push(hashBlock(left + right));
    }
    level = nextLevel;
    tree.push(level);
  }

  return tree; // tree[tree.length - 1][0] is the root hash
}

const blocks = ['user:1001', 'user:1002', 'user:1003', 'user:1004'];
const tree = buildMerkleTree(blocks);
console.log('Root hash:', tree[tree.length - 1][0]);
```

buildMerkleTree returns an array of levels: level 0 is the leaf hashes, the last level is a single element array holding the root hash. Duplicating the last hash when a level has an odd count keeps every level pairable, the same trick Bitcoin uses.

---

### 6.2 Walking two trees to find the differing leaf

Given two trees built the same way over what should be identical data, finding the divergent leaf means comparing one level at a time and only descending into the half that doesn't match.

**javascript**

```javascript
function findDivergentLeaf(treeA, treeB) {
  const topA = treeA[treeA.length - 1][0];
  const topB = treeB[treeB.length - 1][0];
  if (topA === topB) return null; // roots match, nothing to repair

  let level = treeA.length - 1;
  let index = 0;

  while (level > 0) {
    const leftIndex = index * 2;
    const rightIndex = leftIndex + 1;
    const leftMatches = treeA[level - 1][leftIndex] === treeB[level - 1][leftIndex];
    index = leftMatches ? rightIndex : leftIndex;
    level -= 1;
  }

  return index; // index of the one leaf block that actually differs
}
```

This function assumes both trees have the same shape: same number of levels, same pairing at each level, which only holds if both sides used identical block boundaries and the same hash function. Mismatch either of those and every comparison looks like a false difference.

---

## 7. Things that trip people up

Merkle trees look clean on a diagram, but a few details cause real bugs if you skip past them.

- Both sides must agree on block boundaries. If Replica A hashes rows in batches of 100 and Replica B hashes them in batches of 50, their trees won't line up and every comparison will look like a mismatch, even on identical data.
- The hash function has to match too, and it needs to be collision resistant. A weak or mismatched hash function undermines the whole guarantee that matching hashes mean matching data.
- Order matters. Hashing the same two children in a different order produces a different parent hash, so both sides need a consistent, deterministic ordering.
- A Merkle tree only tells you data differs, it doesn't tell you why. Someone still has to decide which side wins, or run whatever conflict resolution the system already uses.

> **A Merkle tree isn't encryption**
> 
> A Merkle tree proves integrity, that data matches what it claims to be, not confidentiality. Anyone who can see the tree can see the hashes. If you need to hide the data itself, that's a separate problem, encryption solves that, a Merkle tree does not.

| Pros | Cons |
|---|---|
| Confirms two large datasets match with a single hash comparison | Both sides must build the tree the same way: same block boundaries, same hash function, same ordering |
| Pinpoints exactly which block changed in roughly log of n comparisons instead of comparing everything | Extra bookkeeping, you now build, store, and update the tree alongside the actual data |
| Scales from a handful of files to billions of blockchain transactions | A single differing byte still forces recomputing every hash on the path from that leaf up to the root |

---

## 8. The interview angle

Merkle trees come up in system design interviews any time the conversation turns to keeping multiple copies of data in sync, or proving data hasn't been tampered with.

If you're asked how a distributed database keeps replicas consistent without constantly shipping full datasets around, anti-entropy repair with Merkle trees is usually the answer the interviewer is fishing for. Naming Cassandra or DynamoDB, and explaining the root hash comparison followed by the walk down to the differing keys, shows you understand the mechanism, not just the buzzword.

If the question is about detecting tampering, whether that's verifying a downloaded file, checking a blockchain transaction, or confirming a config hasn't been silently edited, the answer has the same shape: hash the pieces, hash the hashes up to a root, and compare roots. The interesting follow up questions are usually about what happens when the roots don't match, and that's exactly the walk down the tree covered earlier.

- Be ready to explain why a single flat hash of the whole dataset isn't enough on its own, it can tell you something changed but not what.
- Be ready to say why the walk down the tree is roughly logarithmic in the number of leaves, not linear.
- Know at least one real system by name, Git, Bitcoin, Cassandra, or DynamoDB, that actually uses this in production.

---

## 9. Quick recap

Merkle trees turn checking whether two huge datasets match from an expensive, full comparison into a cheap hash check, and turn finding which part is different from a brute force scan into a handful of comparisons that walk straight to the answer.

![A Merkle tree summarized with its three main real world uses: Git, blockchain, and databases](../images/merkle-trees/1785306494932-628413979.png)

- Leaves hash individual data blocks.
- Every parent hashes the concatenation of its children's hashes, all the way up to one root.
- Matching roots mean the data matches, full stop.
- Differing roots mean you walk down level by level, skipping matching branches, until you land on the exact block that changed.
- Git, blockchain systems, and distributed databases like Cassandra and DynamoDB all lean on this same structure for integrity checks and anti-entropy repair.
