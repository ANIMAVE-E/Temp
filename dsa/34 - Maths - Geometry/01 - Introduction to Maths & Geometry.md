# Introduction to Maths & Geometry

Source: https://algorithmxlr8.io/dsa-topic/maths-geometry-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/maths-geometry-introduction-357b949a52656fa65104.mp4)

[![Video lesson](images/maths-geometry-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/maths-geometry-introduction-357b949a52656fa65104.mp4)

## Introduction

**Maths for DSA** is a small set of number facts and formulas that let a program skip slow loops. It covers four areas: number theory, modular arithmetic, combinatorics and geometry.

Think of a shopkeeper who sells 20 packets at ₹5 each. He does not add 5 twenty times. He knows 20 × 5 = 100 and answers at once. A formula does the same job for your program.

Many interview questions hide a maths fact. Is this number prime? What is the answer modulo 10⁹ + 7? How many ways can we pick a team? Does a path turn left or right? The right fact turns an O(n) or O(n²) loop into a few lines that run in O(1) or O(log n).

By the end of this doc you will be able to spot these questions and pick the right maths tool for each one.

![Maths for DSA splits into four areas: number theory, modular arithmetic, combinatorics and geometry](images/maths-geometry-introduction/01-overview-cbcc7b58.png)

*The four areas of maths that show up in coding interviews.*

## 1. The Problem It Solves

Start with a simple question. Given `n = 100`, find the sum 1 + 2 + 3 + … + 100.

### The Naive Way

The first idea is a loop. Start `total` at 0 and add every number from 1 to n. Here is the loop for n = 5.

| i | total before | total after |
|---|---|---|
| 1 | 0 | 0 + 1 = 1 |
| 2 | 1 | 1 + 2 = 3 |
| 3 | 3 | 3 + 3 = 6 |
| 4 | 6 | 6 + 4 = 10 |
| 5 | 10 | 10 + 5 = **15** |

For n = 5 the loop runs 5 times and gives 15. For n = 100 it runs 100 times and gives 5050.

### Why the Naive Way Is Slow

The loop does one addition per number. So it costs **O(n)**. For n = 10⁹ that is a billion additions, about a second of work. If a question asks this for many values of n, the program is far too slow.

The formula **n × (n + 1) / 2** gives the same answer in O(1). For n = 100 it is 100 × 101 / 2 = 5050 with one multiply and one divide.

## 2. The Core Idea

The core idea is simple. Find a fact that is always true and use it instead of doing the work step by step.

Let us see why the sum formula is always true. Write 1 to 5 forward. Under it write 5 to 1 backward. Now add each column.

![Columns 1 + 5, 2 + 4, 3 + 3, 4 + 2 and 5 + 1 each add to 6. Five columns give 30 and half of 30 is 15](images/maths-geometry-introduction/02-pairing-aa7f12fc.png)

*Every column adds to n + 1, so twice the sum is n × (n + 1).*

Every column adds to 6, which is n + 1. There are 5 columns. So both rows together add to 5 × 6 = 30.

Each row is the sum we want, and we counted it twice. So the sum is 30 / 2 = **15**.

The same trick works for any n. There are n columns and each one adds to n + 1. So the sum is n × (n + 1) / 2.

> 💡 **Do not repeat work that a formula already knows.** Prove the fact once and then use it in O(1).

Every tool in this doc follows this idea. The √n prime check skips divisors that cannot matter. The sieve crosses out many numbers in one pass. Euclid's method shrinks two numbers very fast. Fast power halves the exponent at every step.

## 3. Divisibility and Primes

A number `a` is **divisible** by `b` when `a` divided by `b` leaves no remainder. In code we test it with the **modulo** operator `%`. It gives the remainder of a division.

So `a % b == 0` means b divides a. For example 12 % 4 = 0, so 4 divides 12. But 12 % 5 = 2, so 5 does not divide 12.

### Factors and Multiples

A **factor** of a number divides it exactly. A **multiple** of a number is that number times 1, 2, 3 and so on.

| Term | Meaning | Example |
|---|---|---|
| Factors of 12 | divide 12 exactly | 1, 2, 3, 4, 6, 12 |
| Multiples of 4 | 4 × 1, 4 × 2, 4 × 3 … | 4, 8, 12, 16, 20 … |

### Quick Divisibility Rules

You can often tell divisibility from the digits alone, without dividing.

| Divisor | Rule | Example |
|---|---|---|
| 2 | last digit is even | 348: 8 is even |
| 3 | digit sum divides by 3 | 123: 1 + 2 + 3 = 6 |
| 5 | last digit is 0 or 5 | 145 |
| 9 | digit sum divides by 9 | 729: 7 + 2 + 9 = 18 |
| 10 | last digit is 0 | 370 |

### Prime Numbers

A **prime** is a number greater than 1 whose only factors are 1 and itself. The first primes are 2, 3, 5, 7, 11 and 13. A number above 1 that is not prime is **composite**, like 12.

Every whole number above 1 can be written as a product of primes in exactly one way. For example 12 = 2 × 2 × 3. That is why primes are the building blocks of number theory.

### Why Checking Up to √n Is Enough

The naive prime check tries every divisor from 2 to n − 1. That costs O(n). We can stop much earlier.

Factors come in pairs. For 12 the pairs are 1 × 12, 2 × 6 and 3 × 4. In each pair one factor is small and the other is big.

![Factor pairs of 12 are 1 × 12, 2 × 6 and 3 × 4. Each pair has one factor at most √12 ≈ 3.46](images/maths-geometry-introduction/03-factor-pairs-f06ac0fc.png)

*Each factor pair of 12 has its smaller factor at or below √12.*

Both factors of a pair cannot be bigger than √n. Their product would then be bigger than n. So if n has any factor other than 1 and n, it has one that is at most √n.

In code we write the condition as `i * i <= n`. This avoids a slow square root that may not be exact.

### Check 37 by Hand

√37 is about 6.08. So we test d = 2, 3, 4, 5 and 6. We stop before 7 because 7 × 7 = 49 is already bigger than 37.

| d | d × d ≤ 37? | 37 % d | Divides? |
|---|---|---|---|
| 2 | 4, yes | 1 | no |
| 3 | 9, yes | 1 | no |
| 4 | 16, yes | 1 | no |
| 5 | 25, yes | 2 | no |
| 6 | 36, yes | 1 | no |
| 7 | 49, no | stop | stop |

![Divisors 2 to 6 leave remainders 1, 1, 1, 2 and 1 for 37, so no remainder is 0 and 37 is prime](images/maths-geometry-introduction/04-prime-37-0e2597c9.png)

*No divisor from 2 to 6 divides 37, so 37 is prime.*

No remainder was 0. So 37 has no factor other than 1 and itself. **37 is prime.** We did 5 checks instead of the 35 checks from 2 to 36.

> 💡 To test one number, try divisors only while `i * i <= n`. That is O(√n) instead of O(n).

## 4. Sieve of Eratosthenes

Now a bigger question. Find **all primes up to N**. Running the √n check on every number costs O(N √N). The **Sieve of Eratosthenes** is faster. It crosses numbers out instead of testing them one by one.

Picture the numbers written on a board. Each time you find a prime, you strike out all its multiples. Whatever is never struck out is prime.

### The Rules

- Mark every number from 2 to N as prime at the start.
- Take the next number `i` that is still marked. It is prime because no smaller prime divides it.
- Cross out the multiples of `i` starting from `i × i`. Smaller multiples like 2 × i were already crossed out by a smaller prime.
- Stop when `i × i` is bigger than N. Every number still marked is prime.

### Cross Out Multiples of 2

Take N = 20. The first marked number is 2, so 2 is prime. Start at 2 × 2 = 4 and cross out 4, 6, 8, 10, 12, 14, 16, 18 and 20.

![Numbers 2 to 20 with 2 in blue and its multiples 4, 6, 8, 10, 12, 14, 16, 18 and 20 crossed out in red](images/maths-geometry-introduction/05-sieve-after-2-3a79f339.png)

*Blue is the prime 2. Red cells are its multiples, now crossed out.*

### Cross Out Multiples of 3

The next marked number is 3. Start at 3 × 3 = 9 and cross out 9, 12, 15 and 18. 12 and 18 were already crossed out by 2. So only 9 and 15 are new.

![Numbers 2 to 20 after the sieve. Primes 2, 3, 5, 7, 11, 13, 17 and 19 are blue, 9 and 15 are red and the rest are grey](images/maths-geometry-introduction/06-sieve-after-3-d981cbf7.png)

*Blue cells are primes. Red cells were newly crossed by 3 and grey cells were crossed by 2.*

### Know When to Stop

The next number is 4. It is already crossed out, so we skip it. The next is 5, but 5 × 5 = 25 is bigger than 20. So the loop stops.

Why is it safe to stop? Every composite number up to 20 has a prime factor of at most √20 ≈ 4.47. The only such primes are 2 and 3, and we have used both.

| i | Starts at | Crossed out | New |
|---|---|---|---|
| 2 | 4 | 4, 6, 8, 10, 12, 14, 16, 18, 20 | all 9 |
| 3 | 9 | 9, 12, 15, 18 | 9 and 15 |
| 4 | skipped | none | none |
| 5 | 25 > 20 | loop stops | none |

The numbers left are **2, 3, 5, 7, 11, 13, 17 and 19**. There are 8 primes up to 20.

> **Note:** Starting at `i × i` is safe. Any smaller multiple k × i with k < i has a prime factor smaller than i. So it was crossed out earlier.

> 💡 Each prime crosses out its multiples from `i × i`. Stop as soon as `i × i > N`.

## 5. GCD and LCM

The **GCD** (greatest common divisor) of two numbers is the largest number that divides both. The factors of 12 are 1, 2, 3, 4, 6 and 12. The factors of 8 are 1, 2, 4 and 8. The biggest common one is 4.

Prime factors show the same thing. 12 = 2 × 2 × 3 and 8 = 2 × 2 × 2. They share 2 × 2, so GCD(12, 8) = 4.

### Euclid's Method

Listing factors is slow for big numbers. The **Euclidean algorithm** uses one rule again and again: GCD(a, b) = GCD(b, a % b). When b becomes 0 the answer is a.

Why is the rule true? Any number that divides both a and b also divides a − b. Taking away b again and again leaves a % b. So the pair a and b has exactly the same common divisors as the pair b and a % b. Their largest one is the same too.

![gcd(48, 18) becomes gcd(18, 12), then gcd(12, 6), then gcd(6, 0) which is 6](images/maths-geometry-introduction/07-euclid-f512e520.png)

*Each step replaces the pair with b and a % b until b is 0.*

| Step | a | b | a % b |
|---|---|---|---|
| 1 | 48 | 18 | 12 |
| 2 | 18 | 12 | 6 |
| 3 | 12 | 6 | 0 |
| 4 | 6 | 0 | b is 0, answer 6 |

So **GCD(48, 18) = 6**. Check it: 48 = 6 × 8 and 18 = 6 × 3. The numbers 8 and 3 share no factor, so 6 is the biggest.

### Least Common Multiple

The **LCM** (least common multiple) of two numbers is the smallest number that both of them divide. Multiples of 4 are 4, 8, 12 and 16. Multiples of 6 are 6, 12 and 18. The first common one is 12.

![Multiples of 4 are 4, 8, 12 and multiples of 6 are 6, 12. The first common multiple is 12](images/maths-geometry-introduction/08-lcm-b70d9dc9.png)

*The first number in both lists is the LCM.*

Listing multiples is slow, so we use the GCD: LCM(a, b) = a × b / GCD(a, b). For 4 and 6 it is 4 × 6 / 2 = 24 / 2 = 12.

Why does it work? The product a × b holds the shared part twice, once from each number. Dividing by the GCD removes the extra copy.

> **Note:** In code write `a / gcd(a, b) * b`. Dividing first keeps the middle value small and avoids overflow when a and b are large.

> 💡 **GCD(a, b) = GCD(b, a % b)** until b is 0. Then LCM(a, b) = a / GCD(a, b) × b.

## 6. Modular Arithmetic

**Modular arithmetic** means working only with remainders. `a % m` is the remainder when a is divided by m. For a positive a it is always between 0 and m − 1.

A clock is the everyday example. 10 o'clock plus 5 hours is 3 o'clock. That is (10 + 5) % 12 = 3.

### Why Problems Ask for a Modulo

Counting answers grow very fast. The number of ways to line up 20 items is 20!, about 2.4 × 10¹⁸. That nearly fills a 64 bit integer. So problems say "return the answer modulo 10⁹ + 7" and you keep only the remainder.

Why 10⁹ + 7 = 1000000007? It is a prime, and that makes division with a modular inverse possible. Two remainders added together still fit in a 32 bit int. Two remainders multiplied together fit in a 64 bit integer.

### The Three Rules

- Addition: (a + b) % m = ((a % m) + (b % m)) % m
- Multiplication: (a × b) % m = ((a % m) × (b % m)) % m
- Subtraction: (a − b) % m = ((a % m) − (b % m) + m) % m. The + m keeps the result from going below 0.

Let us check them with a = 10, b = 12 and m = 7. First 10 % 7 = 3 and 12 % 7 = 5.

![10 % 7 = 3 and 12 % 7 = 5. Then 3 + 5 = 8 and 8 % 7 = 1, the same as 22 % 7 = 1](images/maths-geometry-introduction/09-mod-rules-b5686573.png)

*Reducing first and reducing at the end give the same remainder.*

| Rule | Direct way | With remainders |
|---|---|---|
| Add | 22 % 7 = 1 | (3 + 5) % 7 = 1 |
| Multiply | 120 % 7 = 1 | (3 × 5) % 7 = 15 % 7 = 1 |
| Subtract | −2 is 5 under mod 7 | (3 − 5 + 7) % 7 = 5 |

Each rule gives the same answer as the direct way. So we can take `% m` after every single step and never hold a big number.

There is no simple rule like these for division. Dividing under a modulo needs a **modular inverse**, which is a topic of its own.

> **Note:** Be careful with negative numbers. C++ and Java give `-2 % 7 = -2`. C# and Go do the same. Only Python gives 5. That is why the subtraction rule adds m before the last `% m`.

> 💡 Take `% m` after every add and every multiply. When you subtract, add m before the last `% m`.

## 7. Fast Power

Often we need **aⁿ % m** for a huge n such as 10¹⁸. Multiplying a by itself n times is O(n). That is far too slow.

**Fast power**, also called **binary exponentiation**, needs only O(log n) multiplications.

### Square Instead of Multiply

Squaring doubles the exponent in one step. a² = a × a, then a⁴ = (a²)² and a⁸ = (a⁴)². Three multiplications reach a⁸ instead of seven.

Exponents that are not a power of 2 use binary. 13 in binary is 1101, which means 13 = 8 + 4 + 1. So 3¹³ = 3⁸ × 3⁴ × 3¹.

![Powers 3¹ = 3, 3² = 9, 3⁴ = 81 and 3⁸ = 6561. Bits of 13 pick 3, 81 and 6561, whose product is 1594323](images/maths-geometry-introduction/10-fast-power-bf4765a1.png)

*The 1 bits of 13 pick 3¹, 3⁴ and 3⁸. The 0 bit skips 3².*

Multiply the picked powers: 3 × 81 × 6561 = 1594323. That is exactly 3¹³. We skipped 9 because the bit for 3² is 0.

### Dry Run of 3¹³ % 100

The code reads the bits of `exp` from right to left. When `exp` is odd the lowest bit is 1, so it multiplies `result` by `base`. Then it squares `base` and halves `exp`. Every product is taken `% 100`.

| Step | exp | Odd? | result | base after squaring |
|---|---|---|---|---|
| start | 13 | not yet | 1 | 3 |
| 1 | 13 | yes | 1 × 3 = 3 | 3 × 3 = 9 |
| 2 | 6 | no | 3 | 9 × 9 = 81 |
| 3 | 3 | yes | 3 × 81 = 243 → 43 | 81 × 81 = 6561 → 61 |
| 4 | 1 | yes | 43 × 61 = 2623 → 23 | 61 × 61 = 3721 → 21 |

After step 4 `exp` becomes 0 and the loop stops. The answer is **23**. Check: 3¹³ = 1594323 and its last two digits are 23.

`exp` halves every step, so the loop runs about log₂ n times. For n = 10¹⁸ that is only about 60 steps.

> 💡 If the exponent is odd, multiply the answer by the base. Then square the base and halve the exponent.

## 8. Permutations and Combinations

**Combinatorics** is the maths of counting. It tells you how many ways there are to arrange or choose items without listing them all.

First a building block. **n!** (n factorial) is 1 × 2 × … × n. So 5! = 120. By definition 0! = 1. It counts the ways to line up n different items.

### Permutations When Order Matters

A **permutation** is an arrangement where order matters. Choose 3 of 5 people for 1st, 2nd and 3rd place. First place has 5 choices. Second has 4 and third has 3.

P(n, r) = n! / (n − r)!. So P(5, 3) = 5 × 4 × 3 = **60**.

### Combinations When Order Does Not Matter

A **combination** is a selection where order does not matter. Choose 3 of 5 people for a team. Asha, Ben and Chetan form the same team in any order.

Each team of 3 can be ordered in 3! = 6 ways. So each team appears 6 times among the 60 permutations. That gives C(5, 3) = 60 / 6 = **10**.

C(n, r) = n! / (r! × (n − r)!). Check: 5! / (3! × 2!) = 120 / 12 = 10.

![Pick 3 of 5 people. If order matters it is a permutation with 60 ways. If not it is a combination with 60 / 6 = 10 ways](images/maths-geometry-introduction/11-perm-comb-1fc0f677.png)

*The only question is whether order matters.*

### Pascal's Triangle

Factorials overflow fast. 21! is already too big for a 64 bit integer. **Pascal's triangle** builds C(n, r) with only additions.

Each value is the sum of the two values just above it: C(n, r) = C(n − 1, r − 1) + C(n − 1, r). Both edges of every row are 1.

Why is the rule true? Fix one person out of n. A team of r either has that person or does not. If it does, we choose the other r − 1 from n − 1 people. If not, we choose all r from the other n − 1 people. Adding both cases counts every team once.

![Pascal's triangle rows 0 to 4. The 6 in row 4 is the sum of the two 3s in row 3](images/maths-geometry-introduction/12-pascal-589b3229.png)

*The 6 in row 4 is 3 + 3 from the row above.*

| Row | Values | Meaning |
|---|---|---|
| 0 | 1 | C(0, 0) |
| 1 | 1 1 | C(1, 0) to C(1, 1) |
| 2 | 1 2 1 | C(2, 0) to C(2, 2) |
| 3 | 1 3 3 1 | C(3, 0) to C(3, 3) |
| 4 | 1 4 6 4 1 | C(4, 0) to C(4, 4) |

Rows and columns are counted from 0. Row 4 is 1, 4, 6, 4, 1. So C(4, 2) = 6. It comes from 3 + 3 in row 3.

> 💡 Order matters: use P(n, r). Order does not matter: use C(n, r) = P(n, r) / r!.

## 9. Geometry Basics

Geometry questions give points as (x, y) on a grid. Three formulas cover most of them.

### Distance Between Two Points

The distance between (x₁, y₁) and (x₂, y₂) is √((x₂ − x₁)² + (y₂ − y₁)²). This is Pythagoras' theorem. The horizontal gap and the vertical gap are the two short sides of a right triangle.

For (1, 2) and (4, 6) the gaps are dx = 4 − 1 = 3 and dy = 6 − 2 = 4. The distance is √(9 + 16) = √25 = **5**.

![From A (1, 2) go right 3 to (4, 2) and up 4 to B (4, 6). The straight distance is √(9 + 16) = 5](images/maths-geometry-introduction/13-distance-605978c1.png)

*The gaps 3 and 4 are the short sides. The distance 5 is the long side.*

### Slope of a Line

The **slope** tells how steep a line is: slope = (y₂ − y₁) / (x₂ − x₁). For (1, 2) and (3, 6) it is (6 − 2) / (3 − 1) = 4 / 2 = **2**.

Two lines are **parallel** when their slopes are equal. They are **perpendicular** when m₁ × m₂ = −1. This test needs both slopes to exist. A vertical line has x₂ = x₁ and its slope would divide by 0.

To avoid division and float errors, compare slopes by cross multiplying. dy₁ / dx₁ = dy₂ / dx₂ is the same test as dy₁ × dx₂ = dy₂ × dx₁. This version also works for vertical lines.

### Area of a Triangle

For three points the area is |x₁(y₂ − y₃) + x₂(y₃ − y₁) + x₃(y₁ − y₂)| / 2. This is called the **shoelace formula**.

Take (0, 0), (4, 0) and (0, 3). The sum is 0 × (0 − 3) + 4 × (3 − 0) + 0 × (0 − 0) = 12. The area is 12 / 2 = **6**. That matches ½ × base 4 × height 3 = 6.

If the area is 0, the three points lie on one straight line. Such points are called **collinear**.

> **Note:** When you only compare distances, compare the squared distance dx² + dy². It skips the square root and keeps everything in exact integers.

> 💡 Keep geometry in integers as long as you can. Compare squared distances and cross multiply slopes.

## 10. Cross Product and Orientation

Many geometry problems ask which way a path turns. You walk from P to Q and then on to R. Do you turn left, turn right or go straight? This is the **orientation** of three points.

The **cross product** answers it with one formula: cross = (Q.x − P.x) × (R.y − P.y) − (Q.y − P.y) × (R.x − P.x).

- cross > 0 means a **left turn** (counterclockwise).
- cross < 0 means a **right turn** (clockwise).
- cross = 0 means the points are **collinear**.

### Three Cases by Hand

Take P = (0, 0) and Q = (4, 0). We walk right along the x axis. Here Q.x − P.x = 4 and Q.y − P.y = 0. So the formula becomes cross = 4 × R.y − 0 × R.x = 4 × R.y.

| R | cross | Meaning |
|---|---|---|
| (0, 3) | 4 × 3 = 12 | left turn |
| (6, −2) | 4 × (−2) = −8 | right turn |
| (8, 0) | 4 × 0 = 0 | straight line |

![With P = (0, 0) and Q = (4, 0): R = (0, 3) gives 12 for a left turn, R = (6, −2) gives −8 for a right turn and R = (8, 0) gives 0 for a straight line](images/maths-geometry-introduction/14-orientation-1110e1b5.png)

*The sign of the cross product gives the direction of the turn.*

This matches what you would see. Walking right and then going up to (0, 3) is a left turn. Going down to (6, −2) is a right turn.

The cross product is also twice the signed area of triangle PQR. For R = (0, 3) it is 12, and the shoelace example gave area 6. The sign tells the direction and the size tells the area.

This one formula is the core step of convex hull algorithms. It also decides whether two line segments cross.

> 💡 The sign of the cross product tells the turn. Positive is left, negative is right and zero is straight.

## 11. Formulas Worth Remembering

These formulas come up again and again. The table checks each one with a small example.

| Formula | Value | Example |
|---|---|---|
| Sum 1 to n | n(n + 1) / 2 | n = 3: 1 + 2 + 3 = 6 |
| Sum of squares | n(n + 1)(2n + 1) / 6 | n = 3: 1 + 4 + 9 = 14 |
| Sum of cubes | (n(n + 1) / 2)² | n = 3: 1 + 8 + 27 = 36 |
| Geometric series, n terms | a(rⁿ − 1) / (r − 1), r ≠ 1 | a = 1, r = 2, n = 4: 1 + 2 + 4 + 8 = 15 |
| Pythagoras | a² + b² = c² | 3² + 4² = 9 + 16 = 25 = 5² |
| Circle area | π × r² | r = 3: about 28.27 |
| Circle circumference | 2 × π × r | r = 3: about 18.85 |

In code, multiply first and divide last. n × (n + 1) is always even and n(n + 1)(2n + 1) always divides by 6. So the integer division is exact.

> **Note:** For n up to 10⁹ the value n × (n + 1) is about 10¹⁸. Use a 64 bit integer such as `long long` in C++ or `long` in Java.

## 12. Code Implementation

The program below puts every tool from this doc in one place. Each function matches a section above. The `main` function runs the same examples we did by hand and prints the results.

C# uses PascalCase names such as `IsPrime`. Python uses snake_case names such as `is_prime` and `triangle_area`. In C# the first parameter of `Power` is called `baseValue` because `base` is a keyword there.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <cmath>
#include <cstdio>
using namespace std;

long long sumLoop(int n) {
    long long total = 0;
    for (int i = 1; i <= n; i++) {
        total += i;
    }
    return total;
}

long long sumToN(long long n) {
    return n * (n + 1) / 2;
}

bool isPrime(int n) {
    if (n < 2) return false;
    for (long long i = 2; i * i <= n; i++) {
        if (n % i == 0) return false;
    }
    return true;
}

vector<bool> sieve(int n) {
    vector<bool> isPrime(n + 1, true);
    isPrime[0] = false;
    if (n >= 1) isPrime[1] = false;
    for (long long i = 2; i * i <= n; i++) {
        if (isPrime[i]) {
            for (long long j = i * i; j <= n; j += i) {
                isPrime[j] = false;
            }
        }
    }
    return isPrime;
}

long long gcd(long long a, long long b) {
    return b == 0 ? a : gcd(b, a % b);
}

long long lcm(long long a, long long b) {
    return a / gcd(a, b) * b;
}

long long modMul(long long a, long long b, long long m) {
    return (a % m) * (b % m) % m;
}

long long modSub(long long a, long long b, long long m) {
    return ((a % m - b % m) % m + m) % m;
}

long long power(long long base, long long exp, long long mod) {
    long long result = 1;
    base %= mod;
    while (exp > 0) {
        if (exp % 2 == 1) {
            result = result * base % mod;
        }
        base = base * base % mod;
        exp /= 2;
    }
    return result;
}

long long countPermutations(int n, int r) {
    long long result = 1;
    for (int i = 0; i < r; i++) {
        result *= n - i;
    }
    return result;
}

vector<vector<long long>> pascal(int n) {
    vector<vector<long long>> C(n + 1, vector<long long>(n + 1, 0));
    for (int i = 0; i <= n; i++) {
        C[i][0] = 1;
        for (int j = 1; j <= i; j++) {
            C[i][j] = C[i - 1][j - 1] + C[i - 1][j];
        }
    }
    return C;
}

double distance(long long x1, long long y1, long long x2, long long y2) {
    long long dx = x2 - x1;
    long long dy = y2 - y1;
    return sqrt((double)(dx * dx + dy * dy));
}

double triangleArea(long long x1, long long y1, long long x2, long long y2, long long x3, long long y3) {
    long long twice = x1 * (y2 - y3) + x2 * (y3 - y1) + x3 * (y1 - y2);
    return llabs(twice) / 2.0;
}

long long cross(long long px, long long py, long long qx, long long qy, long long rx, long long ry) {
    return (qx - px) * (ry - py) - (qy - py) * (rx - px);
}

int main() {
    cout << "sum loop 100 = " << sumLoop(100) << endl;
    cout << "sum formula 100 = " << sumToN(100) << endl;
    cout << "is 37 prime = " << (isPrime(37) ? "true" : "false") << endl;
    cout << "is 12 prime = " << (isPrime(12) ? "true" : "false") << endl;
    vector<bool> marks = sieve(20);
    cout << "primes up to 20 =";
    for (int i = 2; i <= 20; i++) {
        if (marks[i]) cout << " " << i;
    }
    cout << endl;
    cout << "gcd(48, 18) = " << gcd(48, 18) << endl;
    cout << "gcd(12, 8) = " << gcd(12, 8) << endl;
    cout << "lcm(4, 6) = " << lcm(4, 6) << endl;
    cout << "(10 * 12) % 7 = " << modMul(10, 12, 7) << endl;
    cout << "(10 - 12) mod 7 = " << modSub(10, 12, 7) << endl;
    cout << "3^13 % 100 = " << power(3, 13, 100) << endl;
    cout << "P(5, 3) = " << countPermutations(5, 3) << endl;
    vector<vector<long long>> C = pascal(5);
    cout << "C(5, 3) = " << C[5][3] << endl;
    cout << "C(4, 2) = " << C[4][2] << endl;
    printf("distance = %.2f\n", distance(1, 2, 4, 6));
    printf("area = %.2f\n", triangleArea(0, 0, 4, 0, 0, 3));
    cout << "cross left = " << cross(0, 0, 4, 0, 0, 3) << endl;
    cout << "cross right = " << cross(0, 0, 4, 0, 6, -2) << endl;
    cout << "cross straight = " << cross(0, 0, 4, 0, 8, 0) << endl;
    return 0;
}

```

**java**

```java
public class Main {
    static long sumLoop(int n) {
        long total = 0;
        for (int i = 1; i <= n; i++) {
            total += i;
        }
        return total;
    }

    static long sumToN(long n) {
        return n * (n + 1) / 2;
    }

    static boolean isPrime(int n) {
        if (n < 2) return false;
        for (long i = 2; i * i <= n; i++) {
            if (n % i == 0) return false;
        }
        return true;
    }

    static boolean[] sieve(int n) {
        boolean[] isPrime = new boolean[n + 1];
        java.util.Arrays.fill(isPrime, true);
        isPrime[0] = false;
        if (n >= 1) isPrime[1] = false;
        for (long i = 2; i * i <= n; i++) {
            if (isPrime[(int) i]) {
                for (long j = i * i; j <= n; j += i) {
                    isPrime[(int) j] = false;
                }
            }
        }
        return isPrime;
    }

    static long gcd(long a, long b) {
        return b == 0 ? a : gcd(b, a % b);
    }

    static long lcm(long a, long b) {
        return a / gcd(a, b) * b;
    }

    static long modMul(long a, long b, long m) {
        return (a % m) * (b % m) % m;
    }

    static long modSub(long a, long b, long m) {
        return ((a % m - b % m) % m + m) % m;
    }

    static long power(long base, long exp, long mod) {
        long result = 1;
        base %= mod;
        while (exp > 0) {
            if (exp % 2 == 1) {
                result = result * base % mod;
            }
            base = base * base % mod;
            exp /= 2;
        }
        return result;
    }

    static long countPermutations(int n, int r) {
        long result = 1;
        for (int i = 0; i < r; i++) {
            result *= n - i;
        }
        return result;
    }

    static long[][] pascal(int n) {
        long[][] C = new long[n + 1][n + 1];
        for (int i = 0; i <= n; i++) {
            C[i][0] = 1;
            for (int j = 1; j <= i; j++) {
                C[i][j] = C[i - 1][j - 1] + C[i - 1][j];
            }
        }
        return C;
    }

    static double distance(long x1, long y1, long x2, long y2) {
        long dx = x2 - x1;
        long dy = y2 - y1;
        return Math.sqrt((double) (dx * dx + dy * dy));
    }

    static double triangleArea(long x1, long y1, long x2, long y2, long x3, long y3) {
        long twice = x1 * (y2 - y3) + x2 * (y3 - y1) + x3 * (y1 - y2);
        return Math.abs(twice) / 2.0;
    }

    static long cross(long px, long py, long qx, long qy, long rx, long ry) {
        return (qx - px) * (ry - py) - (qy - py) * (rx - px);
    }

    public static void main(String[] args) {
        System.out.println("sum loop 100 = " + sumLoop(100));
        System.out.println("sum formula 100 = " + sumToN(100));
        System.out.println("is 37 prime = " + (isPrime(37) ? "true" : "false"));
        System.out.println("is 12 prime = " + (isPrime(12) ? "true" : "false"));
        boolean[] marks = sieve(20);
        StringBuilder primes = new StringBuilder("primes up to 20 =");
        for (int i = 2; i <= 20; i++) {
            if (marks[i]) primes.append(" ").append(i);
        }
        System.out.println(primes);
        System.out.println("gcd(48, 18) = " + gcd(48, 18));
        System.out.println("gcd(12, 8) = " + gcd(12, 8));
        System.out.println("lcm(4, 6) = " + lcm(4, 6));
        System.out.println("(10 * 12) % 7 = " + modMul(10, 12, 7));
        System.out.println("(10 - 12) mod 7 = " + modSub(10, 12, 7));
        System.out.println("3^13 % 100 = " + power(3, 13, 100));
        System.out.println("P(5, 3) = " + countPermutations(5, 3));
        long[][] C = pascal(5);
        System.out.println("C(5, 3) = " + C[5][3]);
        System.out.println("C(4, 2) = " + C[4][2]);
        System.out.println(String.format("distance = %.2f", distance(1, 2, 4, 6)));
        System.out.println(String.format("area = %.2f", triangleArea(0, 0, 4, 0, 0, 3)));
        System.out.println("cross left = " + cross(0, 0, 4, 0, 0, 3));
        System.out.println("cross right = " + cross(0, 0, 4, 0, 6, -2));
        System.out.println("cross straight = " + cross(0, 0, 4, 0, 8, 0));
    }
}

```

**python**

```python
import math


def sum_loop(n):
    total = 0
    for i in range(1, n + 1):
        total += i
    return total


def sum_to_n(n):
    return n * (n + 1) // 2


def is_prime(n):
    if n < 2:
        return False
    i = 2
    while i * i <= n:
        if n % i == 0:
            return False
        i += 1
    return True


def sieve(n):
    is_prime = [True] * (n + 1)
    is_prime[0] = False
    if n >= 1:
        is_prime[1] = False
    i = 2
    while i * i <= n:
        if is_prime[i]:
            for j in range(i * i, n + 1, i):
                is_prime[j] = False
        i += 1
    return is_prime


def gcd(a, b):
    return a if b == 0 else gcd(b, a % b)


def lcm(a, b):
    return a // gcd(a, b) * b


def mod_mul(a, b, m):
    return (a % m) * (b % m) % m


def mod_sub(a, b, m):
    return ((a % m - b % m) % m + m) % m


def power(base, exp, mod):
    result = 1
    base %= mod
    while exp > 0:
        if exp % 2 == 1:
            result = result * base % mod
        base = base * base % mod
        exp //= 2
    return result


def count_permutations(n, r):
    result = 1
    for i in range(r):
        result *= n - i
    return result


def pascal(n):
    c = [[0] * (n + 1) for _ in range(n + 1)]
    for i in range(n + 1):
        c[i][0] = 1
        for j in range(1, i + 1):
            c[i][j] = c[i - 1][j - 1] + c[i - 1][j]
    return c


def distance(x1, y1, x2, y2):
    dx = x2 - x1
    dy = y2 - y1
    return math.sqrt(dx * dx + dy * dy)


def triangle_area(x1, y1, x2, y2, x3, y3):
    twice = x1 * (y2 - y3) + x2 * (y3 - y1) + x3 * (y1 - y2)
    return abs(twice) / 2.0


def cross(px, py, qx, qy, rx, ry):
    return (qx - px) * (ry - py) - (qy - py) * (rx - px)


if __name__ == "__main__":
    print("sum loop 100 =", sum_loop(100))
    print("sum formula 100 =", sum_to_n(100))
    print("is 37 prime =", "true" if is_prime(37) else "false")
    print("is 12 prime =", "true" if is_prime(12) else "false")
    marks = sieve(20)
    print("primes up to 20 =", " ".join(str(i) for i in range(2, 21) if marks[i]))
    print("gcd(48, 18) =", gcd(48, 18))
    print("gcd(12, 8) =", gcd(12, 8))
    print("lcm(4, 6) =", lcm(4, 6))
    print("(10 * 12) % 7 =", mod_mul(10, 12, 7))
    print("(10 - 12) mod 7 =", mod_sub(10, 12, 7))
    print("3^13 % 100 =", power(3, 13, 100))
    print("P(5, 3) =", count_permutations(5, 3))
    c = pascal(5)
    print("C(5, 3) =", c[5][3])
    print("C(4, 2) =", c[4][2])
    print(f"distance = {distance(1, 2, 4, 6):.2f}")
    print(f"area = {triangle_area(0, 0, 4, 0, 0, 3):.2f}")
    print("cross left =", cross(0, 0, 4, 0, 0, 3))
    print("cross right =", cross(0, 0, 4, 0, 6, -2))
    print("cross straight =", cross(0, 0, 4, 0, 8, 0))

```

**csharp**

```csharp
using System;
using System.Text;

public class Program
{
    static long SumLoop(int n)
    {
        long total = 0;
        for (int i = 1; i <= n; i++)
        {
            total += i;
        }
        return total;
    }

    static long SumToN(long n)
    {
        return n * (n + 1) / 2;
    }

    static bool IsPrime(int n)
    {
        if (n < 2) return false;
        for (long i = 2; i * i <= n; i++)
        {
            if (n % i == 0) return false;
        }
        return true;
    }

    static bool[] Sieve(int n)
    {
        bool[] isPrime = new bool[n + 1];
        Array.Fill(isPrime, true);
        isPrime[0] = false;
        if (n >= 1) isPrime[1] = false;
        for (long i = 2; i * i <= n; i++)
        {
            if (isPrime[i])
            {
                for (long j = i * i; j <= n; j += i)
                {
                    isPrime[j] = false;
                }
            }
        }
        return isPrime;
    }

    static long Gcd(long a, long b)
    {
        return b == 0 ? a : Gcd(b, a % b);
    }

    static long Lcm(long a, long b)
    {
        return a / Gcd(a, b) * b;
    }

    static long ModMul(long a, long b, long m)
    {
        return (a % m) * (b % m) % m;
    }

    static long ModSub(long a, long b, long m)
    {
        return ((a % m - b % m) % m + m) % m;
    }

    static long Power(long baseValue, long exp, long mod)
    {
        long result = 1;
        baseValue %= mod;
        while (exp > 0)
        {
            if (exp % 2 == 1)
            {
                result = result * baseValue % mod;
            }
            baseValue = baseValue * baseValue % mod;
            exp /= 2;
        }
        return result;
    }

    static long CountPermutations(int n, int r)
    {
        long result = 1;
        for (int i = 0; i < r; i++)
        {
            result *= n - i;
        }
        return result;
    }

    static long[,] Pascal(int n)
    {
        long[,] c = new long[n + 1, n + 1];
        for (int i = 0; i <= n; i++)
        {
            c[i, 0] = 1;
            for (int j = 1; j <= i; j++)
            {
                c[i, j] = c[i - 1, j - 1] + c[i - 1, j];
            }
        }
        return c;
    }

    static double Distance(long x1, long y1, long x2, long y2)
    {
        long dx = x2 - x1;
        long dy = y2 - y1;
        return Math.Sqrt((double)(dx * dx + dy * dy));
    }

    static double TriangleArea(long x1, long y1, long x2, long y2, long x3, long y3)
    {
        long twice = x1 * (y2 - y3) + x2 * (y3 - y1) + x3 * (y1 - y2);
        return Math.Abs(twice) / 2.0;
    }

    static long Cross(long px, long py, long qx, long qy, long rx, long ry)
    {
        return (qx - px) * (ry - py) - (qy - py) * (rx - px);
    }

    static void Main()
    {
        Console.WriteLine("sum loop 100 = " + SumLoop(100));
        Console.WriteLine("sum formula 100 = " + SumToN(100));
        Console.WriteLine("is 37 prime = " + (IsPrime(37) ? "true" : "false"));
        Console.WriteLine("is 12 prime = " + (IsPrime(12) ? "true" : "false"));
        bool[] marks = Sieve(20);
        StringBuilder primes = new StringBuilder("primes up to 20 =");
        for (int i = 2; i <= 20; i++)
        {
            if (marks[i]) primes.Append(" ").Append(i);
        }
        Console.WriteLine(primes.ToString());
        Console.WriteLine("gcd(48, 18) = " + Gcd(48, 18));
        Console.WriteLine("gcd(12, 8) = " + Gcd(12, 8));
        Console.WriteLine("lcm(4, 6) = " + Lcm(4, 6));
        Console.WriteLine("(10 * 12) % 7 = " + ModMul(10, 12, 7));
        Console.WriteLine("(10 - 12) mod 7 = " + ModSub(10, 12, 7));
        Console.WriteLine("3^13 % 100 = " + Power(3, 13, 100));
        Console.WriteLine("P(5, 3) = " + CountPermutations(5, 3));
        long[,] c = Pascal(5);
        Console.WriteLine("C(5, 3) = " + c[5, 3]);
        Console.WriteLine("C(4, 2) = " + c[4, 2]);
        Console.WriteLine("distance = " + Distance(1, 2, 4, 6).ToString("F2", System.Globalization.CultureInfo.InvariantCulture));
        Console.WriteLine("area = " + TriangleArea(0, 0, 4, 0, 0, 3).ToString("F2", System.Globalization.CultureInfo.InvariantCulture));
        Console.WriteLine("cross left = " + Cross(0, 0, 4, 0, 0, 3));
        Console.WriteLine("cross right = " + Cross(0, 0, 4, 0, 6, -2));
        Console.WriteLine("cross straight = " + Cross(0, 0, 4, 0, 8, 0));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
)

func sumLoop(n int) int64 {
	var total int64 = 0
	for i := 1; i <= n; i++ {
		total += int64(i)
	}
	return total
}

func sumToN(n int64) int64 {
	return n * (n + 1) / 2
}

func isPrime(n int) bool {
	if n < 2 {
		return false
	}
	for i := 2; i*i <= n; i++ {
		if n%i == 0 {
			return false
		}
	}
	return true
}

func sieve(n int) []bool {
	isPrime := make([]bool, n+1)
	for i := range isPrime {
		isPrime[i] = true
	}
	isPrime[0] = false
	if n >= 1 {
		isPrime[1] = false
	}
	for i := 2; i*i <= n; i++ {
		if isPrime[i] {
			for j := i * i; j <= n; j += i {
				isPrime[j] = false
			}
		}
	}
	return isPrime
}

func gcd(a, b int64) int64 {
	if b == 0 {
		return a
	}
	return gcd(b, a%b)
}

func lcm(a, b int64) int64 {
	return a / gcd(a, b) * b
}

func modMul(a, b, m int64) int64 {
	return (a % m) * (b % m) % m
}

func modSub(a, b, m int64) int64 {
	return ((a%m-b%m)%m + m) % m
}

func power(base, exp, mod int64) int64 {
	var result int64 = 1
	base %= mod
	for exp > 0 {
		if exp%2 == 1 {
			result = result * base % mod
		}
		base = base * base % mod
		exp /= 2
	}
	return result
}

func countPermutations(n, r int) int64 {
	var result int64 = 1
	for i := 0; i < r; i++ {
		result *= int64(n - i)
	}
	return result
}

func pascal(n int) [][]int64 {
	c := make([][]int64, n+1)
	for i := range c {
		c[i] = make([]int64, n+1)
	}
	for i := 0; i <= n; i++ {
		c[i][0] = 1
		for j := 1; j <= i; j++ {
			c[i][j] = c[i-1][j-1] + c[i-1][j]
		}
	}
	return c
}

func distance(x1, y1, x2, y2 int64) float64 {
	dx := x2 - x1
	dy := y2 - y1
	return math.Sqrt(float64(dx*dx + dy*dy))
}

func triangleArea(x1, y1, x2, y2, x3, y3 int64) float64 {
	twice := x1*(y2-y3) + x2*(y3-y1) + x3*(y1-y2)
	if twice < 0 {
		twice = -twice
	}
	return float64(twice) / 2.0
}

func cross(px, py, qx, qy, rx, ry int64) int64 {
	return (qx-px)*(ry-py) - (qy-py)*(rx-px)
}

func boolText(b bool) string {
	if b {
		return "true"
	}
	return "false"
}

func main() {
	fmt.Println("sum loop 100 =", sumLoop(100))
	fmt.Println("sum formula 100 =", sumToN(100))
	fmt.Println("is 37 prime =", boolText(isPrime(37)))
	fmt.Println("is 12 prime =", boolText(isPrime(12)))
	marks := sieve(20)
	fmt.Print("primes up to 20 =")
	for i := 2; i <= 20; i++ {
		if marks[i] {
			fmt.Print(" ", i)
		}
	}
	fmt.Println()
	fmt.Println("gcd(48, 18) =", gcd(48, 18))
	fmt.Println("gcd(12, 8) =", gcd(12, 8))
	fmt.Println("lcm(4, 6) =", lcm(4, 6))
	fmt.Println("(10 * 12) % 7 =", modMul(10, 12, 7))
	fmt.Println("(10 - 12) mod 7 =", modSub(10, 12, 7))
	fmt.Println("3^13 % 100 =", power(3, 13, 100))
	fmt.Println("P(5, 3) =", countPermutations(5, 3))
	c := pascal(5)
	fmt.Println("C(5, 3) =", c[5][3])
	fmt.Println("C(4, 2) =", c[4][2])
	fmt.Printf("distance = %.2f\n", distance(1, 2, 4, 6))
	fmt.Printf("area = %.2f\n", triangleArea(0, 0, 4, 0, 0, 3))
	fmt.Println("cross left =", cross(0, 0, 4, 0, 0, 3))
	fmt.Println("cross right =", cross(0, 0, 4, 0, 6, -2))
	fmt.Println("cross straight =", cross(0, 0, 4, 0, 8, 0))
}

```

- `sumLoop` is the O(n) loop and `sumToN` is the O(1) formula. Both give 5050 for n = 100.
- `isPrime` loops while `i * i <= n`. The loop variable is 64 bit, so `i * i` cannot overflow for a large n.
- `sieve` returns one true or false mark per number. The inner loop starts at `i * i` and steps by `i`.
- `gcd` is Euclid's rule written as recursion. `lcm` divides before it multiplies.
- `modMul` reduces both numbers before it multiplies. `modSub` adds m so the result is never negative.
- `power` multiplies `result` by `base` when `exp` is odd. Then it squares `base` and halves `exp`.
- `countPermutations` multiplies r terms n × (n − 1) × …. `pascal` fills the triangle row by row with the addition rule.
- `distance` squares the gaps in integers and takes one square root at the end. `triangleArea` and `cross` use only integer maths.
- The program prints 5050 twice and then true and false. Next come the primes 2 3 5 7 11 13 17 19 and the values 6, 4, 12, 1, 5, 23, 60, 10 and 6. Last are 5.00, 6.00, 12, −8 and 0. Every value matches the examples above.

## 13. Time and Space Complexity

Each tool has its own cost. Here n is the input number and N is the limit of the sieve.

| Operation | Time | Space | Why |
|---|---|---|---|
| Sum 1 to n with a loop | O(n) | O(1) | one addition per number |
| Sum 1 to n with the formula | O(1) | O(1) | one multiply and one divide |
| Prime check | O(√n) | O(1) | divisors only up to √n |
| Sieve up to N | O(N log log N) | O(N) | one mark per number |
| GCD and LCM | O(log(min(a, b))) | O(log(min(a, b))) | numbers halve every two steps; recursion stack |
| Modular add or multiply | O(1) | O(1) | one operation and one % |
| Fast power | O(log n) | O(1) | exponent halves every step |
| P(n, r) | O(r) | O(1) | r multiplications |
| Pascal's triangle up to row n | O(n²) | O(n²) | one addition per cell |
| Distance, area, cross product | O(1) | O(1) | a fixed number of steps |

Why is the sieve O(N log log N)? The prime p crosses out about N / p numbers. The total is N × (1/2 + 1/3 + 1/5 + 1/7 + …) over the primes up to N. That sum grows like log log N, which is almost a constant. For N = 10⁶ it is only about 2.6.

Why is Euclid so fast? After every two steps the first number drops below half of what it was. So the number of steps is at most about 2 × log₂(min(a, b)). The recursive version keeps one stack frame per step. A loop version needs only O(1) space.

Most tools keep only a few variables, so their space is O(1). The sieve needs one mark per number, which is O(N). Pascal's table needs (n + 1) × (n + 1) cells.

## 14. Common Mistakes

These are the bugs beginners hit most often with maths problems.

- **Overflow in products.** With a 32 bit int, `i * i` or `a * b` can pass about 2.1 billion and wrap around. Fix: use 64 bit types and take `% m` after each multiply.
- **Missing brackets in a modular multiply.** `a % MOD * b % MOD` is read as `((a % MOD) * b) % MOD`. So b is never reduced and the product can overflow. Fix: write `(a % MOD) * (b % MOD) % MOD` with 64 bit numbers.
- **Negative results from %.** In C++, Java, C# and Go a negative number % m stays negative. Fix: add m before the last % m as in `((a % m - b % m) % m + m) % m`.
- **Checking primes all the way to n.** The loop does far more work than needed. Fix: loop while `i * i <= n`. Also remember that 0 and 1 are not prime but 2 is.
- **Counting Pascal's rows from 1.** Then C(4, 2) looks like it should be 3. Fix: count rows and columns from 0. Row 4 is 1 4 6 4 1, so C(4, 2) = 6.
- **Comparing floats with ==.** 0.1 + 0.2 is not exactly 0.3 in a computer. Fix: compare squared distances and cross multiply slopes so everything stays in integers.

## 15. When To Use It

Look for these signals in the problem statement.

- It talks about **primes** or **divisors**. GCD, LCM and multiples are signs too. Think number theory and the sieve.
- It says **return the answer modulo 10⁹ + 7**. Reduce with % m at every step.
- It needs a **huge power** such as aⁿ with n up to 10¹⁸. Use fast power.
- It asks **how many ways** there are to choose or arrange items. Use permutations, combinations or Pascal's triangle.
- It gives **points on a grid** and asks about distance, area or turns. Use the formulas and the cross product.
- A loop adds up a simple series up to a huge n. Look for a closed formula such as n(n + 1) / 2.

![Divisors and primes point to number theory. Answer mod 10⁹ + 7 points to modular arithmetic. Ways to choose points to combinatorics. Points and lines point to geometry](images/maths-geometry-introduction/15-when-to-use-4c07c7d8.png)

*Match the words in the problem to the right maths tool.*

### Classic Problems

- Count Primes, LeetCode 204 (sieve)
- Pow(x, n), LeetCode 50 (fast power)
- Pascal's Triangle, LeetCode 118 (combinations)
- Max Points on a Line, LeetCode 149 (slopes with GCD)
- Valid Square, LeetCode 593 (squared distances)

## 16. Key Takeaways

- Maths in DSA means using a fact that is always true instead of a slow loop. The sum 1 to n = n(n + 1) / 2 turns O(n) into O(1).
- To test one number for being prime, try divisors only while i × i ≤ n. To find all primes up to N, use the sieve in O(N log log N).
- GCD(a, b) = GCD(b, a % b) takes O(log) steps. LCM(a, b) = a / GCD(a, b) × b.
- Under a modulo, reduce after every add and multiply. Add m when you subtract and use 64 bit numbers for products.
- Fast power squares the base and halves the exponent. It finds aⁿ % m in O(log n).
- Permutations count ordered picks and combinations count unordered ones. Pascal's triangle builds C(n, r) with additions only.
- In geometry stay in integers. The sign of the cross product tells a left turn, a right turn or a straight line.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Palindrome Number](https://leetcode.com/problems/palindrome-number/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/palindrome-number.md) |
| 2 | [Reverse Integer](https://leetcode.com/problems/reverse-integer/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dsa%20Foundation/reverse-integer.md) |
| 3 | [Factorial Trailing Zeroes](https://leetcode.com/problems/factorial-trailing-zeroes/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/factorial-trailing-zeroes.md) |
| 4 | [Valid Square](https://leetcode.com/problems/valid-square/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/valid-square.md) |
| 5 | [Minimum Area Rectangle II](https://leetcode.com/problems/minimum-area-rectangle-ii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/minimum-area-rectangle-ii.md) |
| 6 | [Max Points on a Line](https://leetcode.com/problems/max-points-on-a-line/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/max-points-on-a-line.md) |
