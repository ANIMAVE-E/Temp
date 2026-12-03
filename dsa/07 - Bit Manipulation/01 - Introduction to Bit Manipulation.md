# Introduction to Bit Manipulation

> Understand bits, binary numbers, and basic bitwise operations like AND, OR, XOR, and shifts

Source: https://algorithmxlr8.io/dsa-topic/bit-manipulation-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/bit-manipulation-introduction-cda000b6114767662a09.mp4)

[![Video lesson](images/bit-manipulation-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/bit-manipulation-introduction-cda000b6114767662a09.mp4)

## Introduction

**Bit manipulation** means working directly on the **bits** of a number. A bit is a single binary digit, 0 or 1. Every integer in a computer is stored as a row of bits.

Think of a row of light switches on a wall. Each switch is either off or on. Bit manipulation lets you read one switch, flip one switch or compare two whole rows of switches in a single step.

Many interview questions have a short answer once you think in bits. Finding the one number without a pair, checking for a power of 2 and listing every subset all become tiny loops or single lines with O(1) extra space.

By the end you will be able to work out any common bit trick by hand and then write it in code.

![The number 13 is stored as the bits 1 1 0 1 and an operator turns it into a new number in one step](images/bit-manipulation-introduction/01-overview-90cbf51f.png)

*A number is a row of bits and bit operators work on that row directly.*

## 1. The Problem It Solves

Here is the problem we will use through the whole doc. Given `arr = [3, 7, 3, 9, 7, 5, 9]`, every number appears twice except one. Find the number that appears only once.

![Array 3, 7, 3, 9, 7, 5, 9 where 3, 7 and 9 appear twice and 5 appears once](images/bit-manipulation-introduction/02-single-number-6efe59fc.png)

*Every value has a pair except 5.*

### The Naive Way

The first idea is to count how many times each value appears. A **hash map** stores each value with its count. At the end we return the value whose count is 1.

| Value | Count |
|---|---|
| 3 | 2 |
| 7 | 2 |
| 9 | 2 |
| 5 | **1** |

This works in O(n) time. But the map holds about n / 2 entries, so it needs O(n) extra space.

Another idea is to compare every number with every other number. That needs no extra memory, but it takes O(n²) time.

### Why the Naive Way Is Awkward

For 1 million numbers the map holds about half a million entries. Interviewers often ask for O(n) time and O(1) extra space together. Neither idea gives both.

Bit manipulation gives both. The same way of thinking also helps with flags, powers of 2 and subsets. You will meet all of them later in this doc.

## 2. The Core Idea

Every integer is a row of bits. Each position in the row is worth a power of 2. For example 13 is stored as `1101` because 8 + 4 + 1 = 13.

A **bitwise operator** takes rows of bits and works on each column on its own. Column 0 of the answer depends only on column 0 of the inputs. The CPU handles all the columns at once, so one operation costs O(1).

Our problem needs one operator called **XOR**, written `^`. In each column it gives 1 when the two bits are different and 0 when they are the same. That gives two simple rules: `x ^ x = 0` and `x ^ 0 = x`.

XOR also does not care about order. So we can group the array in pairs as (3 ^ 3) ^ (7 ^ 7) ^ (9 ^ 9) ^ 5. Every pair becomes 0 and only 5 is left.

![3 ^ 3 and 7 ^ 7 and 9 ^ 9 each give 0. Then 0 ^ 0 ^ 0 ^ 5 gives 5](images/bit-manipulation-introduction/03-pairs-cancel-7f7fd7b9.png)

*Pairs cancel to 0 so only the single value survives.*

> 💡 **Treat a number as a row of switches.** A bitwise operator works on every column at once, and XOR cancels any value that appears twice.

Why is this always correct? Look at one column. A value that appears twice puts the same bit into that column twice, and two equal bits XOR to 0. So in every column only the bit of the single value is left.

We keep one variable and touch each element once. That is O(n) time and O(1) extra space.

## 3. Binary Representation

A **binary** number uses only the digits 0 and 1. It is also called **base 2** because each position is worth twice the position to its right.

Positions are counted from the right and start at 0. Bit 0 is worth 1, bit 1 is worth 2, bit 2 is worth 4 and bit k is worth 2ᵏ.

![13 written as 1101 with bits 3, 2 and 0 on and bit 1 off](images/bit-manipulation-introduction/04-place-values-fdd40b80.png)

*Only the bits that are on add their value: 8 + 4 + 1 = 13.*

To read a binary number, add the values of the positions that hold a 1. For `1101` that is 8 + 4 + 1 = 13.

In 8 bits, 13 is written `00001101`. The extra zeros on the left do not change the value.

| Bit | Worth | 13 has |
|---|---|---|
| 7 | 128 | 0 |
| 6 | 64 | 0 |
| 5 | 32 | 0 |
| 4 | 16 | 0 |
| 3 | 8 | 1 |
| 2 | 4 | 1 |
| 1 | 2 | 0 |
| 0 | 1 | 1 |

So 13 = 0×128 + 0×64 + 0×32 + 0×16 + 1×8 + 1×4 + 0×2 + 1×1 = 8 + 4 + 1.

### How Many Bits a Number Has

C++, Java and C# store an `int` in 32 bits and a `long` in 64 bits. Go's `int` is 64 bits on modern machines. Python integers have no fixed size and grow as large as needed.

> **Note:** When a problem says the k-th bit it almost always means bit k counted from the right starting at 0. That is the bit worth 2ᵏ.

## 4. Two's Complement

A computer has no place to write a minus sign. So it needs a rule for storing negative numbers in the same row of bits.

That rule is called **two's complement**. To get −x from x, flip every bit and then add 1. To **flip** a bit means to turn 0 into 1 and 1 into 0.

![5 is 00000101. Flipping every bit gives 11111010. Adding 1 gives 11111011 which is −5](images/bit-manipulation-introduction/05-twos-complement-8a7cf801.png)

*Flip all bits and then add 1: −5 is 11111011 in 8 bits.*

Let us check it on 5. In 8 bits 5 is `00000101`. Flipping gives `11111010`. Adding 1 gives `11111011`, and that pattern is −5.

Why this rule? Add 5 and −5 in binary: 00000101 + 11111011 = 100000000. The ninth bit does not fit in 8 bits and falls off, so the result is 0. The CPU can now add and subtract with the same circuit.

| Value | 8 bit pattern |
|---|---|
| 5 | 00000101 |
| −5 | 11111011 |
| −1 | 11111111 |
| 127 | 01111111 |
| −128 | 10000000 |

### Two Useful Facts

- The leftmost bit is the **sign bit**. It is 0 for zero and positive numbers and 1 for negative numbers. So 8 bits hold values from −128 to 127.
- **−1** is all ones. In 8 bits it is `11111111`.
- Flipping alone gives `~n`, and adding 1 to it gives −n. So `~n = -n - 1 = -(n + 1)`. For example `~5 = -6`.

> 💡 **To negate a number, flip all its bits and add 1.** That is why `~n = -(n + 1)` holds in every language here.

## 5. The Six Bitwise Operators

There are six bitwise operators. Four of them work column by column and two of them move bits sideways.

| A | B | A & B | A \| B | A ^ B |
|---|---|---|---|---|
| 0 | 0 | 0 | 0 | 0 |
| 0 | 1 | 0 | 1 | 1 |
| 1 | 0 | 0 | 1 | 1 |
| 1 | 1 | 1 | 1 | 0 |

Read the table one row at a time. AND gives 1 only when both bits are 1. OR gives 1 when at least one bit is 1. XOR gives 1 when the bits are different.

### AND

**AND**, written `&`, keeps a 1 only where both numbers have a 1. Its main use is **masking**, which means keeping some bits and forcing the rest to 0.

Take 9 and 6. In binary 9 is `1001` and 6 is `0110`. Compare them column by column.

![Column by column AND of 1001 and 0110. No column has two 1s so every result bit is 0](images/bit-manipulation-introduction/06-and-cae45680.png)

*9 AND 6 is 0 because 9 and 6 share no 1 bit.*

No column has a 1 in both numbers. So every result bit is 0 and **9 & 6 = 0**.

### OR

**OR**, written `|`, gives 1 where at least one number has a 1. Its main use is **setting** a bit, which means forcing it to 1 without touching the others.

![Column by column OR of 1001 and 0110. Every column has a 1 so the result is 1111](images/bit-manipulation-introduction/07-or-b8971ec1.png)

*9 OR 6 is 1111 which is 15.*

Every column has a 1 in either 9 or 6. So the result is `1111` and **9 | 6 = 15**.

### XOR

**XOR** means exclusive or and is written `^`. It gives 1 where the bits are different and 0 where they are the same. Its main uses are flipping a single bit and cancelling pairs, as in our problem.

For 9 and 6 every column is different, so **9 ^ 6 = 15**. That is the same answer as OR. It happens only because 9 and 6 have no 1 in the same place.

To see the difference, try 5 and 3. In binary they are `101` and `011`. Bit 0 is 1 in both.

![XOR of 101 and 011. Bits 2 and 1 differ and give 1. Bit 0 is the same in both and gives 0. The answer is 110 which is 6](images/bit-manipulation-introduction/08-xor-fc13db93.png)

*5 XOR 3 is 6 while 5 OR 3 is 7.*

XOR turns that shared 1 into 0, so **5 ^ 3 = 6**. OR keeps it, so 5 | 3 = 7.

### NOT

**NOT**, written `~`, takes one number and flips every bit. Go has no `~` and writes NOT as `^x` instead.

Take 9 in 8 bits: `00001001`. Flipping every bit gives `11110110`. The leading zeros flip too, so the sign bit becomes 1 and the number is negative.

![9 is 00001001 and flipping every bit gives 11110110 which is −10](images/bit-manipulation-introduction/09-not-d767f15e.png)

*NOT 9 is −10 which matches the rule −(n + 1).*

By the rule from section 4, **~9 = −(9 + 1) = −10**. The answer is not 6 because the four zeros on the left also became ones.

### Left Shift

**Left shift**, written `n << k`, moves every bit k places to the left. Zeros fill the empty places on the right.

Each place to the left doubles the value of a bit. So `n << k` equals n × 2ᵏ as long as no 1 falls off the left end.

For example 6 is `110`. Shifting left by 2 gives `11000`, which is 24. So **6 << 2 = 6 × 4 = 24**.

![6 is 110. Shifting left by 2 gives 11000 which is 24. Shifting right by 2 gives back 110 which is 6](images/bit-manipulation-introduction/10-shifts-2a743f36.png)

*A left shift by 2 multiplies by 4 and a right shift by 2 divides by 4.*

### Right Shift

**Right shift**, written `n >> k`, moves every bit k places to the right. The k bits on the right fall off.

Each place to the right halves the value and drops the remainder. So for n ≥ 0 the result is n ÷ 2ᵏ rounded down. For example **24 >> 2 = 24 ÷ 4 = 6**.

For a negative number the empty places on the left are filled with copies of the sign bit. This is called an **arithmetic shift** and it keeps the number negative. Java and C# also have `>>>`, which always fills with zeros.

> **Note:** In C++, Java and C# the comparison `==` runs before `&`, `|` and `^`. Always put brackets around the bitwise part, as in `(n & 1) == 1`.

> 💡 **AND keeps the common 1s, OR collects all the 1s and XOR keeps only the differences.** Shifts multiply or divide by powers of 2.

## 6. Working With a Single Bit

Most bit problems need to read or change one bit and leave the rest alone. The tool for that is a **mask**. A mask is a number that has 1s only at the positions you care about.

`1 << k` is the mask with a single 1 at bit k. For example `1 << 2` is `0100`, which is 4.

### Check One Bit

Shift the number right by k so that bit k lands at position 0. Then `& 1` keeps only that last bit. If the result is 1 the bit is **set**, which means it is 1.

Check bit 2 of 13. 13 is `1101`. Shifting right by 2 gives `0011`, and its last bit is 1. So bit 2 of 13 is set.

![13 is 1101. Shifting right by 2 gives 0011 and AND with 1 gives 1 so bit 2 is set](images/bit-manipulation-introduction/11-check-bit-7cef0710.png)

*Move bit k to the end and then look at the last bit.*

### Set One Bit

OR the number with the mask. The 1 in the mask forces bit k to 1. The 0s in the mask leave every other bit as it was.

Set bit 1 of 9: `1001 | 0010 = 1011`, which is 11. If bit k is already 1, nothing changes.

### Clear One Bit

To **clear** a bit means to force it to 0. Flip the mask with `~(1 << k)` so it has a 0 at bit k and 1s everywhere else. Then AND it with the number.

Clear bit 2 of 15: `1111 & 1011 = 1011`, which is 11.

![AND of 1111 with the mask 1011 keeps bits 3, 1 and 0 and clears bit 2. The result is 1011 which is 11](images/bit-manipulation-introduction/12-clear-bit-423914fb.png)

*The single 0 in the mask clears bit 2 and the 1s keep the rest.*

### Toggle One Bit

To **toggle** a bit means to flip it. XOR the number with the mask. Bit k flips because x ^ 1 flips x, and the other bits stay because x ^ 0 = x.

Toggle bit 1 of 9: `1001 ^ 0010 = 1011`, which is 11. Toggle it again and you get back 9.

### Odd or Even

Bit 0 is the only bit worth an odd amount. So a number is odd exactly when its last bit is 1, and `(n & 1) == 1` checks that.

7 is `111`. Its last bit is 1, so 7 is odd.

| Task | Expression | Example | Result |
|---|---|---|---|
| Check bit k | `(n >> k) & 1` | 13, k = 2 | 1, set |
| Set bit k | `n \| (1 << k)` | 9, k = 1 | 11 |
| Clear bit k | `n & ~(1 << k)` | 15, k = 2 | 11 |
| Toggle bit k | `n ^ (1 << k)` | 9, k = 1 | 11 |
| Odd check | `n & 1` | 7 | 1, odd |

> 💡 **Build the mask with `1 << k`.** Then AND reads or clears, OR sets and XOR toggles.

> **Note:** Do not test for odd numbers with `n % 2 == 1` in C++, Java, C# or Go. There −3 % 2 is −1, so −3 looks even. Use `(n & 1) == 1` or `n % 2 != 0` instead.

## 7. Classic Bit Tricks

These four tricks come up again and again in interviews. Each one rests on a single fact about how bits behave.

### Power of Two Check

A **power of 2** such as 1, 2, 4, 8 or 16 has exactly one 1 in binary. For 8 that is `1000`.

Subtracting 1 turns that single 1 into 0 and every 0 to its right into 1. So 8 − 1 = 7 is `0111`, and the two numbers share no 1 bit.

![8 is 1000 and 7 is 0111. AND of the two gives 0000 so 8 is a power of 2](images/bit-manipulation-introduction/13-power-of-two-09206bbf.png)

*A power of 2 and the number just below it never share a 1 bit.*

So `n & (n - 1)` is 0 for every power of 2. For 6 it is not: `110 & 101 = 100`, which is 4. So 6 is not a power of 2.

Zero needs care. `0 & -1` is also 0, yet 0 is not a power of 2. That is why the check also needs `n > 0`.

### Count Set Bits

The number of 1s in a number is called its **popcount** or **Hamming weight**. The fast way uses the fact from above: `n & (n - 1)` removes the lowest 1 bit of n.

This is known as **Brian Kernighan's trick**. Keep removing the lowest 1 until n becomes 0 and count the steps. Take n = 180, which is `10110100`.

| Step | n | n − 1 | n & (n − 1) | count |
|---|---|---|---|---|
| 1 | 10110100 = 180 | 10110011 = 179 | 10110000 = 176 | 1 |
| 2 | 10110000 = 176 | 10101111 = 175 | 10100000 = 160 | 2 |
| 3 | 10100000 = 160 | 10011111 = 159 | 10000000 = 128 | 3 |
| 4 | 10000000 = 128 | 01111111 = 127 | 00000000 = 0 | **4** |

The loop ran 4 times, so 180 has **4 set bits**. It runs once per 1 bit and not once per bit position.

### Lowest Set Bit

`n & (-n)` keeps only the lowest 1 bit of n and clears every other bit. Fenwick trees use this trick on every step.

Here is why it works. By two's complement −n is ~n + 1. Flipping turns the zeros at the end of n into ones and the lowest 1 into 0. Adding 1 carries through those ones and puts a 1 back at exactly that position.

Above that position −n has the opposite bits of n, so AND clears them all.

For 180 the lowest 8 bits of −180 are `01001100`. So `10110100 & 01001100 = 00000100`, which is **4**.

### XOR Swap

XOR can swap two variables without a third one. Start with a = 5 and b = 10.

| Line | a | b |
|---|---|---|
| start | 5 = 0101 | 10 = 1010 |
| `a ^= b` | 15 = 1111 | 10 = 1010 |
| `b ^= a` | 15 = 1111 | 5 = 0101 |
| `a ^= b` | 10 = 1010 | 5 = 0101 |

After line 1, a holds a ^ b. Line 2 computes b ^ (a ^ b), the two b values cancel and b becomes the old a. Line 3 computes (a ^ b) ^ a, which leaves the old b.

> **Note:** If a and b are the same variable, XOR swap sets it to 0. A normal swap with a temporary variable is clearer and just as fast, so prefer it in real code.

## 8. Step by Step Example

Let us solve the problem from section 1 on `arr = [3, 7, 3, 9, 7, 5, 9]`. We keep one variable `result`, start it at 0 and XOR every element into it.

Work out each step column by column in 4 bit binary. Equal bits give 0 and different bits give 1.

| Step | Element | result before | Bits | result after |
|---|---|---|---|---|
| 1 | 3 | 0 | 0000 ^ 0011 = 0011 | 3 |
| 2 | 7 | 3 | 0011 ^ 0111 = 0100 | 4 |
| 3 | 3 | 4 | 0100 ^ 0011 = 0111 | 7 |
| 4 | 9 | 7 | 0111 ^ 1001 = 1110 | 14 |
| 5 | 7 | 14 | 1110 ^ 0111 = 1001 | 9 |
| 6 | 5 | 9 | 1001 ^ 0101 = 1100 | 12 |
| 7 | 9 | 12 | 1100 ^ 1001 = 0101 | **5** |

![result starts at 0 and becomes 3, 4, 7, 14, 9, 12 and finally 5 as each element is XORed in](images/bit-manipulation-introduction/14-xor-chain-33b476ee.png)

*The middle values look random but the pairs cancel and 5 is left.*

### Why the Middle Values Look Random

After step 3 the result is 7, which is 3 ^ 7 ^ 3. The two 3s have already cancelled and only 7 is left.

After step 5 the result is 9. Both 3s and both 7s have cancelled, and the first 9 is still waiting for its pair.

Step 7 brings in the second 9. Now every pair has cancelled and `result = 5`, the number that appears once.

We touched each of the 7 elements once and used one extra variable. That is O(n) time and O(1) space, which beats the hash map.

## 9. Bitmask as a Set

A **bitmask** is an integer used as a set of small numbers. Bit i is 1 when element i is in the set and 0 when it is not.

For a set built from elements 0 to 3, the mask `1001` means elements 0 and 3 are in. Elements 1 and 2 are out.

![Mask 1001 where elements 3 and 0 are in the set and elements 2 and 1 are not](images/bit-manipulation-introduction/15-mask-set-be195945.png)

*The mask 1001 stands for the set { 0, 3 }.*

An `int` has 32 bits, so one int can describe any subset of up to 32 elements. Every set operation then becomes a single bitwise operation.

| Operation | Expression | Example | Result |
|---|---|---|---|
| Add element i | `mask \| (1 << i)` | 1001, add 1 | 1011 |
| Remove element i | `mask & ~(1 << i)` | 1111, remove 2 | 1011 |
| Is i in the set | `(mask >> i) & 1` | 1010, check 1 | 1, yes |
| Size of the set | popcount of mask | 101101 | 4 |
| Union A ∪ B | `A \| B` | 1001 and 0110 | 1111 |
| Intersection A ∩ B | `A & B` | 1101 and 0111 | 0101 |
| Difference A − B | `A & ~B` | 1111 and 0101 | 1010 |

Every row is a single bit trick from section 6 or an operator from section 5, used on a whole set at once.

### List Every Subset of a Mask

A **submask** of `mask` uses only bits that are 1 in `mask`. The update `sub = (sub - 1) & mask` walks through all of them from the largest to the smallest.

Subtracting 1 lowers the value by one. The `& mask` then removes any bit that is not in `mask`, which jumps straight to the next smaller submask.

| Step | sub | next = (sub − 1) & 111 |
|---|---|---|
| 1 | 111 = 7 | 110 |
| 2 | 110 = 6 | 101 |
| 3 | 101 = 5 | 100 |
| 4 | 100 = 4 | 011 |
| 5 | 011 = 3 | 010 |
| 6 | 010 = 2 | 001 |
| 7 | 001 = 1 | 000, stop |

The loop visits 7 subsets. A mask with k ones has 2ᵏ subsets in total, and this loop visits the 2ᵏ − 1 that are not empty. The empty set 0 stops the loop, so handle it on its own if you need it.

For a mask with gaps such as `1010` the loop gives 1010, 1000 and 0010. These are the 2² − 1 = 3 non-empty subsets of { 1, 3 }.

### Bitmask DP

**Bitmask DP** is dynamic programming where the state includes a mask of the items already used. The Travelling Salesman problem is the classic example. There `dp[mask][i]` is the shortest path that visits exactly the cities in `mask` and ends at city i.

There are 2ⁿ masks. With n = 20 that is 1,048,576 masks, which is about one million. Each extra item doubles the work, so bitmask DP fits when n is about 20 or less.

> 💡 **Bit i of the mask answers one question: is element i in the set?** Union, intersection and difference become OR, AND and AND NOT.

## 10. Code Implementation

The program below puts the tricks from this doc into code. `singleNumber` solves the problem from section 1 and `subsetsOf` lists the non-empty submasks of a mask. The `main` function runs every example from this doc and prints the results.

C# uses PascalCase names and Python uses snake_case names. Go writes clear bit as `n &^ (1 << k)`, where `&^` is its AND NOT operator.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

bool isBitSet(int n, int k) {
    return ((n >> k) & 1) == 1;
}

int setBit(int n, int k) {
    return n | (1 << k);
}

int clearBit(int n, int k) {
    return n & ~(1 << k);
}

int toggleBit(int n, int k) {
    return n ^ (1 << k);
}

bool isOdd(int n) {
    return (n & 1) == 1;
}

bool isPowerOfTwo(int n) {
    return n > 0 && (n & (n - 1)) == 0;
}

int countSetBits(int n) {
    int count = 0;
    while (n != 0) {
        n = n & (n - 1);
        count++;
    }
    return count;
}

int lowestSetBit(int n) {
    return n & (-n);
}

int singleNumber(const vector<int>& arr) {
    int result = 0;
    for (int x : arr) {
        result ^= x;
    }
    return result;
}

vector<int> subsetsOf(int mask) {
    vector<int> subsets;
    for (int sub = mask; sub > 0; sub = (sub - 1) & mask) {
        subsets.push_back(sub);
    }
    return subsets;
}

int main() {
    cout << boolalpha;
    cout << "bit 2 of 13 set: " << isBitSet(13, 2) << endl;
    cout << "set bit 1 of 9: " << setBit(9, 1) << endl;
    cout << "clear bit 2 of 15: " << clearBit(15, 2) << endl;
    cout << "toggle bit 1 of 9: " << toggleBit(9, 1) << endl;
    cout << "7 is odd: " << isOdd(7) << endl;
    cout << "8 is a power of 2: " << isPowerOfTwo(8) << endl;
    cout << "6 is a power of 2: " << isPowerOfTwo(6) << endl;
    cout << "set bits in 180: " << countSetBits(180) << endl;
    cout << "lowest set bit of 180: " << lowestSetBit(180) << endl;
    vector<int> arr = {3, 7, 3, 9, 7, 5, 9};
    cout << "single number: " << singleNumber(arr) << endl;
    cout << "subsets of 7:";
    for (int sub : subsetsOf(7)) {
        cout << " " << sub;
    }
    cout << endl;
    return 0;
}
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static boolean isBitSet(int n, int k) {
        return ((n >> k) & 1) == 1;
    }

    public static int setBit(int n, int k) {
        return n | (1 << k);
    }

    public static int clearBit(int n, int k) {
        return n & ~(1 << k);
    }

    public static int toggleBit(int n, int k) {
        return n ^ (1 << k);
    }

    public static boolean isOdd(int n) {
        return (n & 1) == 1;
    }

    public static boolean isPowerOfTwo(int n) {
        return n > 0 && (n & (n - 1)) == 0;
    }

    public static int countSetBits(int n) {
        int count = 0;
        while (n != 0) {
            n = n & (n - 1);
            count++;
        }
        return count;
    }

    public static int lowestSetBit(int n) {
        return n & (-n);
    }

    public static int singleNumber(int[] arr) {
        int result = 0;
        for (int x : arr) {
            result ^= x;
        }
        return result;
    }

    public static List<Integer> subsetsOf(int mask) {
        List<Integer> subsets = new ArrayList<>();
        for (int sub = mask; sub > 0; sub = (sub - 1) & mask) {
            subsets.add(sub);
        }
        return subsets;
    }

    public static void main(String[] args) {
        System.out.println("bit 2 of 13 set: " + isBitSet(13, 2));
        System.out.println("set bit 1 of 9: " + setBit(9, 1));
        System.out.println("clear bit 2 of 15: " + clearBit(15, 2));
        System.out.println("toggle bit 1 of 9: " + toggleBit(9, 1));
        System.out.println("7 is odd: " + isOdd(7));
        System.out.println("8 is a power of 2: " + isPowerOfTwo(8));
        System.out.println("6 is a power of 2: " + isPowerOfTwo(6));
        System.out.println("set bits in 180: " + countSetBits(180));
        System.out.println("lowest set bit of 180: " + lowestSetBit(180));
        int[] arr = {3, 7, 3, 9, 7, 5, 9};
        System.out.println("single number: " + singleNumber(arr));
        StringBuilder sb = new StringBuilder("subsets of 7:");
        for (int sub : subsetsOf(7)) {
            sb.append(" ").append(sub);
        }
        System.out.println(sb);
    }
}
```

**python**

```python
def is_bit_set(n, k):
    return ((n >> k) & 1) == 1


def set_bit(n, k):
    return n | (1 << k)


def clear_bit(n, k):
    return n & ~(1 << k)


def toggle_bit(n, k):
    return n ^ (1 << k)


def is_odd(n):
    return (n & 1) == 1


def is_power_of_two(n):
    return n > 0 and (n & (n - 1)) == 0


def count_set_bits(n):
    count = 0
    while n != 0:
        n = n & (n - 1)
        count += 1
    return count


def lowest_set_bit(n):
    return n & (-n)


def single_number(arr):
    result = 0
    for x in arr:
        result ^= x
    return result


def subsets_of(mask):
    subsets = []
    sub = mask
    while sub > 0:
        subsets.append(sub)
        sub = (sub - 1) & mask
    return subsets


if __name__ == "__main__":
    print("bit 2 of 13 set:", str(is_bit_set(13, 2)).lower())
    print("set bit 1 of 9:", set_bit(9, 1))
    print("clear bit 2 of 15:", clear_bit(15, 2))
    print("toggle bit 1 of 9:", toggle_bit(9, 1))
    print("7 is odd:", str(is_odd(7)).lower())
    print("8 is a power of 2:", str(is_power_of_two(8)).lower())
    print("6 is a power of 2:", str(is_power_of_two(6)).lower())
    print("set bits in 180:", count_set_bits(180))
    print("lowest set bit of 180:", lowest_set_bit(180))
    arr = [3, 7, 3, 9, 7, 5, 9]
    print("single number:", single_number(arr))
    print("subsets of 7:", " ".join(str(sub) for sub in subsets_of(7)))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    public static bool IsBitSet(int n, int k)
    {
        return ((n >> k) & 1) == 1;
    }

    public static int SetBit(int n, int k)
    {
        return n | (1 << k);
    }

    public static int ClearBit(int n, int k)
    {
        return n & ~(1 << k);
    }

    public static int ToggleBit(int n, int k)
    {
        return n ^ (1 << k);
    }

    public static bool IsOdd(int n)
    {
        return (n & 1) == 1;
    }

    public static bool IsPowerOfTwo(int n)
    {
        return n > 0 && (n & (n - 1)) == 0;
    }

    public static int CountSetBits(int n)
    {
        int count = 0;
        while (n != 0)
        {
            n = n & (n - 1);
            count++;
        }
        return count;
    }

    public static int LowestSetBit(int n)
    {
        return n & (-n);
    }

    public static int SingleNumber(int[] arr)
    {
        int result = 0;
        foreach (int x in arr)
        {
            result ^= x;
        }
        return result;
    }

    public static List<int> SubsetsOf(int mask)
    {
        List<int> subsets = new List<int>();
        for (int sub = mask; sub > 0; sub = (sub - 1) & mask)
        {
            subsets.Add(sub);
        }
        return subsets;
    }

    public static void Main()
    {
        Console.WriteLine("bit 2 of 13 set: " + IsBitSet(13, 2).ToString().ToLower());
        Console.WriteLine("set bit 1 of 9: " + SetBit(9, 1));
        Console.WriteLine("clear bit 2 of 15: " + ClearBit(15, 2));
        Console.WriteLine("toggle bit 1 of 9: " + ToggleBit(9, 1));
        Console.WriteLine("7 is odd: " + IsOdd(7).ToString().ToLower());
        Console.WriteLine("8 is a power of 2: " + IsPowerOfTwo(8).ToString().ToLower());
        Console.WriteLine("6 is a power of 2: " + IsPowerOfTwo(6).ToString().ToLower());
        Console.WriteLine("set bits in 180: " + CountSetBits(180));
        Console.WriteLine("lowest set bit of 180: " + LowestSetBit(180));
        int[] arr = { 3, 7, 3, 9, 7, 5, 9 };
        Console.WriteLine("single number: " + SingleNumber(arr));
        Console.WriteLine("subsets of 7: " + string.Join(" ", SubsetsOf(7)));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func isBitSet(n, k int) bool {
	return (n>>k)&1 == 1
}

func setBit(n, k int) int {
	return n | (1 << k)
}

func clearBit(n, k int) int {
	return n &^ (1 << k)
}

func toggleBit(n, k int) int {
	return n ^ (1 << k)
}

func isOdd(n int) bool {
	return n&1 == 1
}

func isPowerOfTwo(n int) bool {
	return n > 0 && n&(n-1) == 0
}

func countSetBits(n int) int {
	count := 0
	for n != 0 {
		n = n & (n - 1)
		count++
	}
	return count
}

func lowestSetBit(n int) int {
	return n & (-n)
}

func singleNumber(arr []int) int {
	result := 0
	for _, x := range arr {
		result ^= x
	}
	return result
}

func subsetsOf(mask int) []int {
	subsets := []int{}
	for sub := mask; sub > 0; sub = (sub - 1) & mask {
		subsets = append(subsets, sub)
	}
	return subsets
}

func main() {
	fmt.Println("bit 2 of 13 set:", isBitSet(13, 2))
	fmt.Println("set bit 1 of 9:", setBit(9, 1))
	fmt.Println("clear bit 2 of 15:", clearBit(15, 2))
	fmt.Println("toggle bit 1 of 9:", toggleBit(9, 1))
	fmt.Println("7 is odd:", isOdd(7))
	fmt.Println("8 is a power of 2:", isPowerOfTwo(8))
	fmt.Println("6 is a power of 2:", isPowerOfTwo(6))
	fmt.Println("set bits in 180:", countSetBits(180))
	fmt.Println("lowest set bit of 180:", lowestSetBit(180))
	arr := []int{3, 7, 3, 9, 7, 5, 9}
	fmt.Println("single number:", singleNumber(arr))
	parts := []string{}
	for _, sub := range subsetsOf(7) {
		parts = append(parts, strconv.Itoa(sub))
	}
	fmt.Println("subsets of 7:", strings.Join(parts, " "))
}
```

- `isBitSet` shifts bit k to position 0 and keeps only that bit with `& 1`.
- `setBit`, `clearBit` and `toggleBit` all build the mask `1 << k`. They then use OR, AND with the flipped mask and XOR.
- `isPowerOfTwo` checks `n > 0` first, so 0 and negative numbers return false.
- `countSetBits` removes the lowest 1 on each pass, so the loop runs once per set bit. Call it with n ≥ 0 because in Python a negative n never reaches 0.
- `singleNumber` starts `result` at 0 because `x ^ 0 = x`. Then it XORs every element into it.
- `subsetsOf` stops when `sub` reaches 0, so the empty subset is not in the list.
- The output matches the hand work above. Bit 2 of 13 is set, the set, clear and toggle examples all give 11, 180 has 4 set bits with lowest set bit 4 and the single number is 5.

Every language also has a built-in popcount that is faster than the loop.

| Language | Count set bits |
|---|---|
| C++ | `__builtin_popcount(n)` or `std::popcount((unsigned)n)` from C++20 |
| Java | `Integer.bitCount(n)` |
| Python | `bin(n).count("1")` or `n.bit_count()` from 3.10 |
| C# | `BitOperations.PopCount((uint)n)` |
| Go | `bits.OnesCount(uint(n))` |

## 11. Time and Space Complexity

Each bitwise operation on a fixed size integer is a single CPU instruction. So the single bit tricks cost O(1) and only loops add more.

| Operation | Time | Space | Why |
|---|---|---|---|
| Check, set, clear or toggle a bit | O(1) | O(1) | One shift and one bitwise operation |
| Odd check, power of 2, lowest set bit | O(1) | O(1) | A fixed number of operations |
| countSetBits | O(number of set bits) | O(1) | One pass per 1 bit, at most 32 for an int |
| singleNumber with XOR | O(n) | O(1) | One pass and one variable |
| singleNumber with a hash map | O(n) | O(n) | Stores a count per distinct value |
| subsetsOf(mask) | O(2ᵏ) | O(2ᵏ) | k = number of 1s in mask, one step per subset |
| Bitmask DP such as TSP | O(2ⁿ × n²) | O(2ⁿ × n) | 2ⁿ × n states with n choices each |

`countSetBits` is never slower than looping over all 32 bits. It is faster when the number has only a few 1s because it skips the zeros.

`subsetsOf` stores its answer, so its space grows with the number of subsets. If you handle each subset inside the loop instead, the extra space is O(1).

Bitmask DP is exponential in n. That is why it only fits small inputs of about 20 items.

## 12. Common Mistakes

These are the bugs beginners hit most often with bits.

- **Missing brackets.** In C++, Java and C# the `==` runs before `&`. So `n & 1 == 1` means `n & (1 == 1)`. Fix: write `(n & 1) == 1`.
- **Comparing a masked bit with 1.** `(n & (1 << k)) == 1` is true only when k = 0 because the kept bit is worth 2ᵏ. Fix: compare with `!= 0` or shift first with `((n >> k) & 1) == 1`.
- **Shifting past the width.** In Java and C# `1 << 31` is negative and `1 << 32` wraps back to 1. In C++ a shift by 32 or more is undefined behaviour. Fix: use `1L << k` or `1LL << k` when k can reach 31.
- **Using right shift to divide negative numbers.** `-7 >> 1` is −4 but `-7 / 2` is −3 in C++, Java, C# and Go. A shift rounds down while division rounds towards zero. Fix: use `/` for negative numbers.
- **Forgetting zero in the power of 2 check.** `0 & (0 - 1)` is 0, so `n & (n - 1)` alone calls 0 a power of 2. Fix: also check `n > 0`.
- **Negative numbers in Python.** Python integers have no fixed width, so −1 behaves like endless 1s and `count_set_bits(-1)` never stops. Fix: take a 32 bit view first with `n & 0xFFFFFFFF`.

## 13. When To Use It

Look for these signals in the problem statement.

- Every element appears twice except one, or one value is missing from a range.
- The question talks about **bits**, binary, powers of 2 or the number of 1s.
- You must track many on or off flags, or pick subsets of a small group of about 20 items or fewer.
- The constraints ask for O(1) extra space where a hash map or set would be the easy answer.

![Decision chart. Pairs with one single value point to XOR. At most 20 items that are in or out point to a bitmask. Single bit work points to a mask. Anything else needs another pattern](images/bit-manipulation-introduction/16-when-to-use-7ba616f5.png)

*Ask about pairs first, then about set size and then about single bits.*

### Classic Problems

- Single Number, LeetCode 136 (XOR of all values, the example above)
- Number of 1 Bits, LeetCode 191 (count set bits)
- Power of Two, LeetCode 231 (`n & (n - 1)`)
- Missing Number, LeetCode 268 (XOR of all indices and values)
- Subsets, LeetCode 78 (every mask from 0 to 2ⁿ − 1)

## 14. Key Takeaways

- Every integer is a row of bits, and bit k is worth 2ᵏ.
- Negative numbers use two's complement: flip all bits and add 1. That is why `~n = -(n + 1)`.
- AND keeps the common 1s, OR collects the 1s, XOR keeps the differences and shifts multiply or divide by powers of 2.
- The mask `1 << k` lets you check, set, clear or toggle one bit in O(1).
- `x ^ x = 0` and `x ^ 0 = x`, so XOR of all values finds the one without a pair in O(n) time and O(1) space.
- `n & (n - 1)` removes the lowest 1 bit. It powers the power of 2 check and fast popcount.
- A bitmask stores a subset of a small set, and bitmask DP works for about 20 items or fewer.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Single Number](https://leetcode.com/problems/single-number/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bit%20Manipulation/single-number.md) |
| 2 | [Number of 1 Bits](https://leetcode.com/problems/number-of-1-bits/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bit%20Manipulation/number-of-1-bits.md) |
| 3 | [Counting Bits](https://leetcode.com/problems/counting-bits/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bit%20Manipulation/counting-bits.md) |
| 4 | [Reverse Bits](https://leetcode.com/problems/reverse-bits/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bit%20Manipulation/reverse-bits.md) |
| 5 | [Bitwise AND of Numbers Range](https://leetcode.com/problems/bitwise-and-of-numbers-range/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bit%20Manipulation/bitwise-and-of-numbers-range.md) |
| 6 | [Single Number III](https://leetcode.com/problems/single-number-iii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bit%20Manipulation/single-number-iii.md) |
| 7 | [Sum of Two Integers](https://leetcode.com/problems/sum-of-two-integers/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bit%20Manipulation/sum-of-two-integers.md) |
