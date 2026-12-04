# Data Structures and Algorithms

*skill roadmap* · about 300 hours · Computer Science, Absolute Beginners

> Step by step guide to learning data structures and algorithms for interviews

Source: https://roadmap.algorithmxlr8.io/datastructures-and-algorithms

Data structures and algorithms are the toolkit for solving problems efficiently. A data structure organizes information, and an algorithm is a clear set of steps that works on it.
This roadmap takes you from complexity analysis through arrays, trees, graphs and dynamic programming, with a plan for practicing and for coding interviews. Pick one language and stick with it while you learn.

## 1. Complexity Analysis

### Overview *(rec)*

Before writing algorithms, learn how to compare them. Complexity tells you how cost grows as input grows.

Lesson: https://algorithmxlr8.io/dsa-topic/big-o-introduction

- *article*: [Analysis of algorithms](https://en.wikipedia.org/wiki/Analysis_of_algorithms)
- *article*: [Big O notation](https://en.wikipedia.org/wiki/Big_O_notation)

### Time complexity

Count how many steps an algorithm takes in terms of input size n.

Lesson: https://algorithmxlr8.io/dsa-topic/how-to-figure-out-time-complexity

### Space complexity

Measure the extra memory an algorithm needs.

Lesson: https://algorithmxlr8.io/dsa-topic/how-to-figure-out-space-complexity

### Big O, Omega and Theta

Upper, lower and tight bounds on growth.

Lesson: https://algorithmxlr8.io/dsa-topic/big-o-introduction

### Recurrence relations

Write the cost of a recursive algorithm as an equation and solve it.

Lesson: https://algorithmxlr8.io/dsa-topic/recurrence-relations

### Common growth rates

Constant, log, linear, n log n, quadratic and exponential.

### Best, average and worst case

Understand why quicksort and hash tables have different cases.

Lesson: https://algorithmxlr8.io/dsa-topic/best-worst-average-complexity

### Amortized analysis

Spread the cost of rare expensive operations over many cheap ones.

Lesson: https://algorithmxlr8.io/dsa-topic/amortized-analysis

- *article*: [Amortized analysis](https://en.wikipedia.org/wiki/Amortized_analysis)

### Master theorem

A shortcut for solving divide and conquer recurrences.

Lesson: https://algorithmxlr8.io/dsa-topic/master-theorem

## 2. Programming Basics

### Overview *(rec)*

A short refresher on the language skills needed to implement structures yourself.

Lesson: https://algorithmxlr8.io/dsa-topic/programming-variables-data-types

### Loops and conditionals

Control flow written without bugs and off by one errors.

Lesson: https://algorithmxlr8.io/dsa-topic/programming-loops

### Functions and recursion

Break problems down and understand the call stack.

Lesson: https://algorithmxlr8.io/dsa-topic/programming-functions

### Pointers and references

How values are shared or copied in your language.

### Choosing a language

Pick one language for DSA and stick with it.

Lesson: https://algorithmxlr8.io/dsa-topic/which-language-for-dsa

### Standard library

Know the built in list, map, set, heap and sort of your language.

### Input and output

Read test input fast and print results in the expected format.

Lesson: https://algorithmxlr8.io/dsa-topic/programming-input-output

### Testing your code

Write small cases, including empty and single element inputs.

### Operators

Arithmetic, comparison, logical and bitwise operators.

Lesson: https://algorithmxlr8.io/dsa-topic/programming-operators

### Conditionals

Make decisions with if, else and switch.

Lesson: https://algorithmxlr8.io/dsa-topic/programming-conditionals

### Pattern problems

Print shapes with nested loops to build loop intuition.

Lesson: https://algorithmxlr8.io/dsa-topic/programming-pattern-problems

### Number problems

Digits, primes and reversals as warm up exercises.

Lesson: https://algorithmxlr8.io/dsa-topic/programming-number-problems

## 3. Arrays and Strings

### Overview *(rec)*

The most common structures in practice and in interviews.

Lesson: https://algorithmxlr8.io/dsa-topic/arrays-introduction

- *article*: [Array data structure](https://en.wikipedia.org/wiki/Array_(data_structure))

### Arrays

Contiguous memory, constant time indexing and costly inserts in the middle.

Lesson: https://algorithmxlr8.io/dsa-topic/arrays-introduction

### Dynamic arrays

Resizing strategies and amortized append.

- *article*: [Dynamic array](https://en.wikipedia.org/wiki/Dynamic_array)

### Strings

Immutability, character handling and common operations.

Lesson: https://algorithmxlr8.io/dsa-topic/strings-introduction

### Kadane's algorithm

Find the largest sum of a contiguous subarray in one pass.

Lesson: https://algorithmxlr8.io/dsa-topic/kadanes-algorithm-introduction

### Two pointers

Walk from both ends or at different speeds to solve problems in one pass.

Lesson: https://algorithmxlr8.io/dsa-topic/two-pointers-introduction

### Sliding window

Maintain a moving range for subarray and substring questions.

Lesson: https://algorithmxlr8.io/dsa-topic/sliding-window-introduction

### Prefix sums

Precompute totals for fast range queries.

Lesson: https://algorithmxlr8.io/dsa-topic/prefix-sum-introduction

### Matrix problems

Traverse, rotate and search two dimensional grids.

Lesson: https://algorithmxlr8.io/dsa-topic/matrix-introduction

### Fixed size window

Slide a window of length k across the array.

Lesson: https://algorithmxlr8.io/dsa-topic/fixed-size-window

### Dynamic size window

Grow and shrink the window to meet a condition.

Lesson: https://algorithmxlr8.io/dsa-topic/dynamic-size-window

## 4. Hashing

### Overview *(rec)*

Hash tables give near constant time lookups and are the most useful trick in interviews.

Lesson: https://algorithmxlr8.io/dsa-topic/hash-table-introduction

- *article*: [Hash table](https://en.wikipedia.org/wiki/Hash_table)

### Hash maps and sets

Count, group and deduplicate with fast lookups.

Lesson: https://algorithmxlr8.io/dsa-topic/hash-table-introduction

### Hash functions

How keys turn into buckets and why good distribution matters.

### Collision handling

Chaining and open addressing.

### Frequency counting

Anagrams, top k items and majority element.

### Hashing for patterns

Rolling hash and complement lookups like two sum.

Lesson: https://algorithmxlr8.io/dsa-topic/strings-rolling-hash

### Bloom filters

Probabilistic membership with tiny memory.

- *article*: [Bloom filter](https://en.wikipedia.org/wiki/Bloom_filter)

### More

#### checkpoint

Checkpoint: Linear Toolkit. You can analyze complexity and solve array, string and hashing problems in one or two passes.

## 5. Linked Lists

### Overview *(rec)*

Nodes connected by pointers. Great for learning reference handling.

Lesson: https://algorithmxlr8.io/dsa-topic/linked-list-introduction

- *article*: [Linked list](https://en.wikipedia.org/wiki/Linked_list)

### Singly linked list

Insert, delete and traverse with a single next pointer.

Lesson: https://algorithmxlr8.io/dsa-topic/linked-list-basic-operations

### Doubly linked list

Pointers both ways, used in caches and deques.

Lesson: https://algorithmxlr8.io/dsa-topic/linked-list-advanced

### Fast and slow pointers

Detect cycles and find middle nodes.

Lesson: https://algorithmxlr8.io/dsa-topic/linked-list-fast-slow-pointers

### Reversal

Reverse a list fully or in part.

Lesson: https://algorithmxlr8.io/dsa-topic/linked-list-reversal-patterns

### Merging and sorting

Combine sorted lists and sort with merge sort.

### Dummy nodes

A simple trick that removes many edge cases.

Lesson: https://algorithmxlr8.io/dsa-topic/linked-list-insertion-removal

## 6. Stacks and Queues

### Overview *(rec)*

Restricted access structures that model order of processing.

Lesson: https://algorithmxlr8.io/dsa-topic/stack-introduction

- *article*: [Stack (abstract data type)](https://en.wikipedia.org/wiki/Stack_(abstract_data_type))

### Stack

Last in, first out. Used for parsing and undo.

Lesson: https://algorithmxlr8.io/dsa-topic/stacks-basic-usage

### Queue

First in, first out. Used for scheduling and BFS.

Lesson: https://algorithmxlr8.io/dsa-topic/queue-introduction

- *article*: [Queue (abstract data type)](https://en.wikipedia.org/wiki/Queue_(abstract_data_type))

### Deque

Add and remove at both ends.

Lesson: https://algorithmxlr8.io/dsa-topic/deque-introduction

### Monotonic stack

Find next greater or smaller values in linear time.

Lesson: https://algorithmxlr8.io/dsa-topic/monotonic-stack-introduction

### Monotonic queue

Keep the max or min of a moving window ready in a deque.

Lesson: https://algorithmxlr8.io/dsa-topic/monotonic-queue-introduction

### Expression evaluation

Balanced brackets and postfix calculation.

### Priority queue

Always take the most important item first.

Lesson: https://algorithmxlr8.io/dsa-topic/heaps-introduction

### Queue usage

Typical queue problems and BFS style processing.

Lesson: https://algorithmxlr8.io/dsa-topic/queues-basic-usage

### Deque operations

Push and pop at both ends in constant time.

Lesson: https://algorithmxlr8.io/dsa-topic/deque-deque-operations

### Deque applications

Sliding window maximum and other deque tricks.

Lesson: https://algorithmxlr8.io/dsa-topic/deque-deque-applications

## 7. Searching and Sorting

### Overview *(rec)*

Core algorithms you should be able to write from memory.

Lesson: https://algorithmxlr8.io/dsa-topic/sorting-introduction

- *article*: [Sorting algorithm](https://en.wikipedia.org/wiki/Sorting_algorithm)

### Binary search

Halve the search space on sorted data, and on answers that are monotonic.

Lesson: https://algorithmxlr8.io/dsa-topic/binary-search-introduction

- *article*: [Binary search algorithm](https://en.wikipedia.org/wiki/Binary_search_algorithm)

### Simple sorts

Bubble, selection and insertion sort teach the basics.

Lesson: https://algorithmxlr8.io/dsa-topic/sorting-introduction

### Merge sort

Divide and conquer with guaranteed n log n time.

Lesson: https://algorithmxlr8.io/dsa-topic/sorting-comparison-based

- *article*: [Merge sort](https://en.wikipedia.org/wiki/Merge_sort)

### Quick sort

Partition around a pivot. Fast in practice.

Lesson: https://algorithmxlr8.io/dsa-topic/sorting-selection-based

- *article*: [Quicksort](https://en.wikipedia.org/wiki/Quicksort)

### Heap sort

In place sorting using a heap.

### Counting and radix sort

Linear time sorts for limited key ranges.

Lesson: https://algorithmxlr8.io/dsa-topic/sorting-non-comparison

### Custom comparators

Sort by your own rules and know stability.

### Quickselect

Find the kth element without a full sort.

Lesson: https://algorithmxlr8.io/dsa-topic/sorting-selection-based

### Binary search on answer

Search over possible answers when the check is monotonic.

Lesson: https://algorithmxlr8.io/dsa-topic/binary-search-binary-search-on-answer

### Ternary search

Find the peak of a unimodal function.

Lesson: https://algorithmxlr8.io/dsa-topic/binary-search-ternary-search

## 8. Recursion and Backtracking

### Overview *(rec)*

Explore all possibilities and prune the bad ones.

Lesson: https://algorithmxlr8.io/dsa-topic/recursion-introduction

- *article*: [Backtracking](https://en.wikipedia.org/wiki/Backtracking)

### Recursion patterns

Base case, recursive case and state passed down.

Lesson: https://algorithmxlr8.io/dsa-topic/backtracking-introduction

### Subsets and permutations

Generate all combinations carefully.

Lesson: https://algorithmxlr8.io/dsa-topic/recursion-backtracking-permutations

### Combination sum

Choose, explore and undo.

Lesson: https://algorithmxlr8.io/dsa-topic/recursion-backtracking-combinations

### N Queens and Sudoku

Classic constraint problems.

Lesson: https://algorithmxlr8.io/dsa-topic/recursion-backtracking-n-queens

### Word search

Backtracking on grids.

### Pruning

Cut branches early to save time.

### Sudoku solver

Fill the grid with constraint checks and backtracking.

Lesson: https://algorithmxlr8.io/dsa-topic/recursion-backtracking-sudoku-solver

## 9. Trees

### Overview *(rec)*

Hierarchical data that appears in file systems, databases and interviews.

Lesson: https://algorithmxlr8.io/dsa-topic/binary-tree-introduction

- *article*: [Tree (data structure)](https://en.wikipedia.org/wiki/Tree_(data_structure))

### Binary trees

Nodes with up to two children, plus height, depth and diameter.

Lesson: https://algorithmxlr8.io/dsa-topic/binary-tree-introduction

### Traversals

Inorder, preorder, postorder and level order.

Lesson: https://algorithmxlr8.io/dsa-topic/binary-tree-preorder

- *article*: [Tree traversal](https://en.wikipedia.org/wiki/Tree_traversal)

### Binary search trees

Ordered trees with fast search, insert and delete.

Lesson: https://algorithmxlr8.io/dsa-topic/binary-tree-inorder-bst

- *article*: [Binary search tree](https://en.wikipedia.org/wiki/Binary_search_tree)

### Balanced trees

AVL and red black trees keep operations logarithmic.

Lesson: https://algorithmxlr8.io/dsa-topic/bst-ordered-set-avl-tree

- *article*: [AVL tree](https://en.wikipedia.org/wiki/AVL_tree)

### Lowest common ancestor

A frequent interview question.

Lesson: https://algorithmxlr8.io/dsa-topic/binary-tree-advanced

### Tree construction

Rebuild a tree from two traversals.

### Segment and Fenwick trees

Range queries with updates.

Lesson: https://algorithmxlr8.io/dsa-topic/segment-tree-introduction

- *article*: [Segment tree](https://en.wikipedia.org/wiki/Segment_tree)

### Level order traversal

Visit a tree level by level with a queue.

Lesson: https://algorithmxlr8.io/dsa-topic/binary-tree-level-order

### Postorder traversal

Process children before the parent.

Lesson: https://algorithmxlr8.io/dsa-topic/binary-tree-postorder

### Ordered sets

Sorted containers with floor, ceiling and rank queries.

Lesson: https://algorithmxlr8.io/dsa-topic/bst-ordered-set-introduction

### Red black trees

The balanced tree behind most ordered maps.

Lesson: https://algorithmxlr8.io/dsa-topic/bst-ordered-set-red-black-tree

## 10. Heaps and Tries

### Overview *(rec)*

Specialized trees for priority and prefix problems.

Lesson: https://algorithmxlr8.io/dsa-topic/heaps-introduction

- *article*: [Heap (data structure)](https://en.wikipedia.org/wiki/Heap_(data_structure))

### Binary heap

Min and max heaps with push and pop in log time.

Lesson: https://algorithmxlr8.io/dsa-topic/heaps-basic-usage

### Top k problems

Use a heap of size k to keep the best items.

Lesson: https://algorithmxlr8.io/dsa-topic/heaps-top-k-elements

### Merge k sorted lists

A classic heap application.

Lesson: https://algorithmxlr8.io/dsa-topic/heaps-kway-merge

### Trie

A prefix tree for autocomplete and word lookup.

Lesson: https://algorithmxlr8.io/dsa-topic/tries-introduction

- *article*: [Trie](https://en.wikipedia.org/wiki/Trie)

### Median of a stream

Two heaps balanced together.

Lesson: https://algorithmxlr8.io/dsa-topic/heaps-two-heaps

### Priority queue design

Build your own heap based priority queue.

Lesson: https://algorithmxlr8.io/dsa-topic/heaps-priority-queue-design

### Indexed heap

A heap that supports updating priorities in place.

Lesson: https://algorithmxlr8.io/dsa-topic/heaps-indexed-heap

### More

#### checkpoint

Checkpoint: Core Structures. You can pick and implement the right structure for most medium problems.

## 11. Range Queries

### Overview *(rec)*

Answer sum, min and max queries over ranges while values change.

Lesson: https://algorithmxlr8.io/dsa-topic/segment-tree-introduction

### Range sum query

Build a segment tree for range sums.

Lesson: https://algorithmxlr8.io/dsa-topic/segment-tree-range-sum-query

### Range min and max

Segment trees for range minimum and maximum.

Lesson: https://algorithmxlr8.io/dsa-topic/segment-tree-range-min-max-query

### Lazy propagation

Apply range updates without touching every node.

Lesson: https://algorithmxlr8.io/dsa-topic/segment-tree-lazy-propagation

### Sparse table

Answer static range queries in constant time.

Lesson: https://algorithmxlr8.io/dsa-topic/sparse-table-introduction

### Range minimum query

The classic RMQ problem with a sparse table.

Lesson: https://algorithmxlr8.io/dsa-topic/sparse-table-range-minimum-query-rmq

### Fenwick tree

A compact tree for prefix sums.

Lesson: https://algorithmxlr8.io/dsa-topic/fenwick-tree-introduction

### Fenwick point update

Update one value and keep prefix sums correct.

Lesson: https://algorithmxlr8.io/dsa-topic/fenwick-tree-point-update

### Fenwick prefix query

Read a prefix sum in log time.

Lesson: https://algorithmxlr8.io/dsa-topic/fenwick-tree-prefix-sum-query

### Fenwick range updates

Variations for range updates and range queries.

Lesson: https://algorithmxlr8.io/dsa-topic/fenwick-tree-range-update-variations

## 12. Data Structure Design

### Overview *(rec)*

Combine basic structures to build fast custom ones.

Lesson: https://algorithmxlr8.io/dsa-topic/data-structure-design-introduction

### LRU cache

Evict the least recently used entry in constant time.

Lesson: https://algorithmxlr8.io/dsa-topic/data-structure-design-lru-cache

### LFU cache

Evict the least frequently used entry.

Lesson: https://algorithmxlr8.io/dsa-topic/data-structure-design-lfu-cache

### Time based key value store

Store values by timestamp and read the latest before a time.

Lesson: https://algorithmxlr8.io/dsa-topic/data-structure-design-time-based-key-value-store

### Skip list

Layered linked lists with logarithmic search.

Lesson: https://algorithmxlr8.io/dsa-topic/data-structure-design-skip-list

### Randomized set

Insert, delete and get random all in constant time.

Lesson: https://algorithmxlr8.io/dsa-topic/data-structure-design-randomized-set

## 13. Graphs

### Overview *(rec)*

Model networks, maps and dependencies. Graphs are the most general structure you will meet.

Lesson: https://algorithmxlr8.io/dsa-topic/graphs-introduction

- *article*: [Graph theory](https://en.wikipedia.org/wiki/Graph_theory)

### Representation

Adjacency list versus adjacency matrix.

Lesson: https://algorithmxlr8.io/dsa-topic/graphs-introduction

### BFS

Level by level search and shortest paths in unweighted graphs.

Lesson: https://algorithmxlr8.io/dsa-topic/graphs-bfs

- *article*: [Breadth first search](https://en.wikipedia.org/wiki/Breadth-first_search)

### DFS

Go deep first for connectivity, cycles and components.

Lesson: https://algorithmxlr8.io/dsa-topic/graphs-dfs

- *article*: [Depth first search](https://en.wikipedia.org/wiki/Depth-first_search)

### Topological sort

Order tasks with dependencies.

Lesson: https://algorithmxlr8.io/dsa-topic/graphs-topological-sort

- *article*: [Topological sorting](https://en.wikipedia.org/wiki/Topological_sorting)

### Union find

Track connected groups with near constant time operations.

Lesson: https://algorithmxlr8.io/dsa-topic/graphs-union-find

- *article*: [Disjoint set data structure](https://en.wikipedia.org/wiki/Disjoint-set_data_structure)

### Dijkstra

Shortest paths with non negative weights.

Lesson: https://algorithmxlr8.io/dsa-topic/graphs-shortest-path

- *article*: [Dijkstra's algorithm](https://en.wikipedia.org/wiki/Dijkstra%27s_algorithm)

### Bellman Ford and Floyd Warshall

Handle negative edges and all pairs paths.

Lesson: https://algorithmxlr8.io/dsa-topic/graphs-shortest-path

### Minimum spanning tree

Kruskal and Prim connect nodes cheaply.

Lesson: https://algorithmxlr8.io/dsa-topic/graphs-minimum-spanning-tree-kruskal

- *article*: [Minimum spanning tree](https://en.wikipedia.org/wiki/Minimum_spanning_tree)

### Prim's algorithm

Grow a minimum spanning tree one edge at a time.

Lesson: https://algorithmxlr8.io/dsa-topic/graphs-minimum-spanning-tree-prim

## 14. Advanced Graphs

### Overview *(opt)*

Deeper graph algorithms for hard interviews and contests.

Lesson: https://algorithmxlr8.io/dsa-topic/graphs-strongly-connected-components

### Bipartite graphs

Split nodes into two groups with no edge inside a group.

Lesson: https://algorithmxlr8.io/dsa-topic/graphs-bipartite-graph

### Bridges and articulation points

Edges and nodes whose removal disconnects the graph.

Lesson: https://algorithmxlr8.io/dsa-topic/graphs-bridges-and-articulation-points

### Strongly connected components

Groups where every node reaches every other.

Lesson: https://algorithmxlr8.io/dsa-topic/graphs-strongly-connected-components

### Network flow

Push flow through a network with capacities.

Lesson: https://algorithmxlr8.io/dsa-topic/graphs-network-flow

### Max flow and min cut

The largest flow equals the smallest cut.

Lesson: https://algorithmxlr8.io/dsa-topic/graphs-max-flow-min-cut

## 15. Greedy Algorithms

### Overview *(rec)*

Make the best local choice and prove it leads to the best overall answer.

Lesson: https://algorithmxlr8.io/dsa-topic/greedy-introduction

- *article*: [Greedy algorithm](https://en.wikipedia.org/wiki/Greedy_algorithm)

### Interval problems

Scheduling, merging and meeting rooms.

Lesson: https://algorithmxlr8.io/dsa-topic/intervals-introduction

### Activity selection

Sort by end time and take what fits.

### Greedy proofs

Exchange arguments show a greedy choice is safe.

### Huffman coding

Build an optimal prefix code.

- *article*: [Huffman coding](https://en.wikipedia.org/wiki/Huffman_coding)

### Jump game and gas station

Typical array greedy patterns.

### Line sweep

Sort events and sweep across them to handle overlaps.

Lesson: https://algorithmxlr8.io/dsa-topic/intervals-line-sweep

## 16. Dynamic Programming

### Overview *(rec)*

Solve big problems by combining answers to overlapping smaller ones. It looks hard at first and becomes pattern based with practice.

Lesson: https://algorithmxlr8.io/dsa-topic/dynamic-programming-introduction

- *article*: [Dynamic programming](https://en.wikipedia.org/wiki/Dynamic_programming)

### Memoization

Cache results of recursive calls.

Lesson: https://algorithmxlr8.io/dsa-topic/dp-memoization

### Tabulation

Fill a table bottom up.

Lesson: https://algorithmxlr8.io/dsa-topic/dp-tabulation

### Define state and transition

The key skill. Ask what changes between subproblems.

Lesson: https://algorithmxlr8.io/dsa-topic/dp-recursion-to-space-optimization

### One dimensional DP

Climbing stairs, house robber and coin change.

Lesson: https://algorithmxlr8.io/dsa-topic/dp-1d-introduction

### Two dimensional DP

Grid paths, edit distance and longest common subsequence.

Lesson: https://algorithmxlr8.io/dsa-topic/dp-2d-grid

- *article*: [Longest common subsequence](https://en.wikipedia.org/wiki/Longest_common_subsequence)

### Knapsack patterns

Pick or skip decisions with a capacity.

Lesson: https://algorithmxlr8.io/dsa-topic/dynamic-programming-knapsack-pattern

- *article*: [Knapsack problem](https://en.wikipedia.org/wiki/Knapsack_problem)

### Bitmask and tree DP

Advanced state compression.

Lesson: https://algorithmxlr8.io/dsa-topic/dp-bitmask

### Space optimization

Keep only the rows of the table you still need.

Lesson: https://algorithmxlr8.io/dsa-topic/dp-space-optimization

## 17. Advanced DP

### Overview *(opt)*

Patterns for the hardest dynamic programming problems.

Lesson: https://algorithmxlr8.io/dsa-topic/dynamic-programming-dp-optimization-techniques

### Tree and graph DP

Compute answers bottom up over a tree.

Lesson: https://algorithmxlr8.io/dsa-topic/dp-tree-graph

### String DP

Edit distance, subsequences and palindromes.

Lesson: https://algorithmxlr8.io/dsa-topic/dp-string

### Longest increasing subsequence

The classic LIS in n log n time.

Lesson: https://algorithmxlr8.io/dsa-topic/dynamic-programming-longest-increasing-subsequence-lis

### Interval DP

Solve problems over every subarray range.

Lesson: https://algorithmxlr8.io/dsa-topic/dynamic-programming-interval-dp

### Matrix chain multiplication

Choose the cheapest order to multiply matrices.

Lesson: https://algorithmxlr8.io/dsa-topic/dynamic-programming-matrix-chain-multiplication

### Digit DP

Count numbers in a range with digit constraints.

Lesson: https://algorithmxlr8.io/dsa-topic/dp-digit

### State machine DP

Model problems such as stock trading as states.

Lesson: https://algorithmxlr8.io/dsa-topic/dp-state-machine

## 18. Math and Geometry

### Overview *(opt)*

Number theory and geometry that show up in contests and interviews.

Lesson: https://algorithmxlr8.io/dsa-topic/maths-geometry-introduction

### GCD and LCM

Euclid's algorithm and its uses.

Lesson: https://algorithmxlr8.io/dsa-topic/maths-geometry-gcd-lcm

### Primes and sieve

Generate primes fast with the sieve of Eratosthenes.

Lesson: https://algorithmxlr8.io/dsa-topic/maths-geometry-primes-sieve

### Prime factorization

Break numbers into prime factors.

Lesson: https://algorithmxlr8.io/dsa-topic/maths-geometry-prime-factorization

### Modular arithmetic

Keep huge numbers small with mod.

Lesson: https://algorithmxlr8.io/dsa-topic/maths-geometry-modular-arithmetic

### Fast exponentiation

Compute powers in log time.

Lesson: https://algorithmxlr8.io/dsa-topic/maths-geometry-fast-exponentiation

### Permutations and combinations

Count arrangements and selections.

Lesson: https://algorithmxlr8.io/dsa-topic/maths-geometry-permutations-combinations

### Pigeonhole principle

Prove that a collision must exist.

Lesson: https://algorithmxlr8.io/dsa-topic/maths-geometry-pigeonhole-principle

### Distance and slope

Basic formulas for points and lines.

Lesson: https://algorithmxlr8.io/dsa-topic/maths-geometry-distance-slope

### Lines and intersection

Check whether segments cross.

Lesson: https://algorithmxlr8.io/dsa-topic/maths-geometry-lines-intersection

### Orientation test

Clockwise, counterclockwise or collinear.

Lesson: https://algorithmxlr8.io/dsa-topic/maths-geometry-orientation-test

### Polygon area

The shoelace formula.

Lesson: https://algorithmxlr8.io/dsa-topic/maths-geometry-area-of-polygon

### Convex hull

The smallest convex polygon around a set of points.

Lesson: https://algorithmxlr8.io/dsa-topic/maths-geometry-convex-hull

### Closest pair of points

Divide and conquer in n log n time.

Lesson: https://algorithmxlr8.io/dsa-topic/maths-geometry-closest-pair-of-points

## 19. Advanced Topics

### Overview *(rec)*

Useful for contests and harder interviews. Learn these after the core is solid.

Lesson: https://algorithmxlr8.io/dsa-topic/advanced-topics-introduction

### Bit manipulation

Use bitwise operators for compact and fast solutions.

Lesson: https://algorithmxlr8.io/dsa-topic/bit-manipulation-introduction

- *article*: [Bit manipulation](https://en.wikipedia.org/wiki/Bit_manipulation)

### String matching *(opt)*

KMP, Z function and Rabin Karp.

Lesson: https://algorithmxlr8.io/dsa-topic/strings-kmp-knuth-morris-pratt

- *article*: [Knuth Morris Pratt algorithm](https://en.wikipedia.org/wiki/Knuth%E2%80%93Morris%E2%80%93Pratt_algorithm)

### Number theory *(opt)*

GCD, primes, sieve and modular arithmetic.

Lesson: https://algorithmxlr8.io/dsa-topic/maths-geometry-number-theory-basics

### Divide and conquer *(opt)*

Split, solve and combine beyond sorting.

Lesson: https://algorithmxlr8.io/dsa-topic/divide-and-conquer-introduction

### Computational geometry *(opt)*

Points, lines and convex hulls.

Lesson: https://algorithmxlr8.io/dsa-topic/maths-geometry-points-vectors

### NP completeness *(opt)*

Know which problems have no known fast solution.

- *article*: [NP-completeness](https://en.wikipedia.org/wiki/NP-completeness)

### Z algorithm

Match patterns in linear time with the Z array.

Lesson: https://algorithmxlr8.io/dsa-topic/strings-z-algorithm

### Rabin Karp

Find patterns with rolling hashes.

Lesson: https://algorithmxlr8.io/dsa-topic/strings-rabin-karp

### Manacher's algorithm

Find the longest palindrome in linear time.

Lesson: https://algorithmxlr8.io/dsa-topic/strings-manacher-s-algorithm

### Suffix array

Sorted suffixes for fast substring queries.

Lesson: https://algorithmxlr8.io/dsa-topic/strings-suffix-array

### Treap

A randomized balanced tree that mixes a BST and a heap.

Lesson: https://algorithmxlr8.io/dsa-topic/advanced-topics-treap

### B tree

Wide balanced trees used by databases and file systems.

Lesson: https://algorithmxlr8.io/dsa-topic/advanced-topics-b-tree

### B+ tree

The B tree variant behind most database indexes.

Lesson: https://algorithmxlr8.io/dsa-topic/advanced-topics-b-plus-tree

### Consistent hashing

Spread keys across servers with little movement.

Lesson: https://algorithmxlr8.io/dsa-topic/advanced-topics-consistent-hashing-basics

### Meet in the middle

Split the search in half to beat brute force.

Lesson: https://algorithmxlr8.io/dsa-topic/advanced-topics-meet-in-the-middle

## 20. Practice and Interviews

### Overview *(rec)*

Knowledge sticks through deliberate practice and clear communication.

Lesson: https://algorithmxlr8.io/dsa-topic/how-to-solve-dsa-problems

### Pattern recognition

Group problems by technique, not by title.

Lesson: https://algorithmxlr8.io/dsa-patterns

### Practice platforms

Solve problems on LeetCode, Codeforces or HackerRank.

Lesson: https://algorithmxlr8.io/algorithmxlr8/dsa-sheet

- *official*: [LeetCode](https://leetcode.com/)
- *official*: [HackerRank](https://www.hackerrank.com/)

### Spaced repetition

Revisit problems after days and weeks.

Lesson: https://algorithmxlr8.io/dsa-quick-revision

### Thinking out loud

Clarify, plan, code and test while talking.

### Mock interviews

Practice under time pressure with a friend or a platform.

### Complexity wrap up

End every answer by stating time and space cost.

### What is DSA

What data structures and algorithms are and how patterns help.

Lesson: https://algorithmxlr8.io/dsa-topic/what-is-dsa-and-patterns

### More

#### checkpoint

Checkpoint: Interview Ready. You can recognize the pattern in a new problem, code a clean solution and explain its complexity.

## FAQ

**Which language should I use?**

Use the one you know best. Python is short to write, C++ and Java are common in contests and interviews. The ideas are the same in all of them.

**How many problems should I solve?**

Quality matters more than count. Many people do well after 150 to 300 well understood problems spread across the main patterns. Always review what you got wrong.

**Do I need this if I am not interviewing?**

It still helps. Knowing complexity and the right structure lets you avoid slow code and pick the correct collection or index in everyday work.

**What if I get stuck on a problem?**

Struggle for 20 to 30 minutes, then read a hint or solution and make sure you can rewrite it from scratch the next day. Revisit it a week later.

## Related roadmaps

- [system-design](system-design.md)
- [computer-science](computer-science.md)
- [python](python.md)

