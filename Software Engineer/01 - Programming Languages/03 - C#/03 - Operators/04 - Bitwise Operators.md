# Bitwise Operators

*C# › Operators*

Source: https://algorithmxlr8.io/languages/csharp/module-3-operators/csharp-bitwise-operators

Every int is stored as 32 bits of ones and zeros. Bitwise operators work on those bits directly. They let you pack many yes or no flags into one number and test them very fast. You will meet them in permission systems and file formats and network code and many coding interview puzzles.

![Read is 001 and Write is 010 and Share is 100 and Read OR Write gives perms 011 which is 3 stored as one int in the user record](../images/csharp-bitwise-operators/overview.png)

*Packing three flags into one number*

This lesson covers the six bitwise operators and how to set and clear and toggle and check a single bit. You will also see how shifts multiply and divide by powers of two.

---

## 1. Many Flags in One Number

Storing each permission as a separate bool gets heavy when there are many users.

### 1.1 A story from Beed

> 💡 **Step by Step**
> 
> - Dnyaneshwar runs a cotton ginning mill in Beed with a shared folder of daily weighbridge slips.
> - Each worker can read slips and some can also edit them or share them with buyers.
> - His engineer Rohini stored each permission as one bit inside a single int per worker.
> - Checking a permission became one quick operation and the user table stayed small.

### 1.2 Bits as switches

Give each flag a value that is a power of two such as 1 and 2 and 4 and 8. Each value has exactly one bit turned on. Combining flags never mixes them up because every flag owns its own bit.

> 💡 **Think of It Like This**
> 
> Think of the switch board in a hostel room. One board has separate switches for the fan and the tube light and the night lamp and the charger point. You can see at a glance which ones are on.
> 
> **The switch board is one `int`. Each switch is one bit. Turning on a switch is the OR operation. Turning one off is AND with NOT. Looking at a single switch is AND with a mask.**

---

## 2. The Six Operators

Each operator works on matching bit positions.

| Operator | Name | 12 and 10 in binary | Result |
|---|---|---|---|
| & | AND | 1100 AND 1010 | 1000 which is 8 |
| \| | OR | 1100 OR 1010 | 1110 which is 14 |
| ^ | XOR | 1100 XOR 1010 | 0110 which is 6 |
| ~ | NOT | Flips every bit of 0 | -1 |
| << | Left shift | 5 << 3 | 40 |
| >> | Right shift | 100 >> 2 | 25 |

NOT of 0 is -1 because flipping all 32 zero bits gives all ones. In two's complement form all ones means minus one.

---

## 3. Working with One Bit

Four patterns cover almost every use of flags.

![Given perms and a flag mask the OR operator sets the bit while AND NOT clears it plus XOR toggles it plus a plain AND checks whether it is on](../images/csharp-bitwise-operators/masks.png)

*Set and clear and toggle and check a bit*

- Set a flag with `perms | Share`.
- Clear a flag with `perms & ~Write`.
- Flip a flag with `perms ^ Read`.
- Test a flag with `(perms & Write) != 0`.

C# also has a Flags attribute for enums that does the same job with readable names. You will meet it in the enums module.

---

## 4. Shifts

Shifting moves every bit left or right by a number of places.

![5 is 101 and shifting left by 3 gives 101000 which is 40 or 5 times 8 while 100 is 1100100 and shifting right by 2 gives 11001 which is 25](../images/csharp-bitwise-operators/shift.png)

*Shifts multiply and divide by powers of two*

A left shift by n multiplies by 2 to the power n. A right shift by n divides by 2 to the power n and drops any remainder. The test `(n & 1) == 1` checks if a number is odd because odd numbers always have the lowest bit turned on.

---

## 5. A Demo with Folder Permissions

This program builds a permission value and changes it bit by bit. It needs .NET 10 or newer to run as a single file.

```csharp
const int Read = 1;
const int Write = 2;
const int Share = 4;

int perms = Read | Write;
Console.WriteLine(perms);
Console.WriteLine(Convert.ToString(perms, 2));
Console.WriteLine((perms & Write) != 0);
Console.WriteLine((perms & Share) != 0);

perms = perms | Share;
Console.WriteLine(perms);
perms = perms & ~Write;
Console.WriteLine(perms);
perms = perms ^ Read;
Console.WriteLine(perms);

Console.WriteLine(5 << 3);
Console.WriteLine(100 >> 2);
Console.WriteLine(12 & 10);
Console.WriteLine(12 | 10);
Console.WriteLine(12 ^ 10);
Console.WriteLine(~0);
Console.WriteLine((7 & 1) == 1);
```

Save it as perms.cs and run `dotnet run perms.cs`. The output is below.

```plaintext
3
11
True
False
7
5
4
40
25
8
14
6
-1
True
```

1. Read OR Write is 3 and `Convert.ToString(perms, 2)` prints it in binary as 11.
2. The Write check is True and the Share check is False.
3. OR with Share gives 7 which is 111.
4. AND with NOT Write clears bit 1 and leaves 5 which is 101.
5. XOR with Read flips bit 0 off and leaves 4.
6. The shifts give 40 and 25 and the last three operator lines give 8 and 14 and 6.
7. NOT 0 is -1 and the odd test on 7 is True.

Try these changes yourself.

- Add a flag Print with value 8 and set it on the user.
- Print every perms value in binary with `Convert.ToString`.
- Check if 1024 is a power of two with `(n & (n - 1)) == 0`.

---

## 6. Common Mistakes

Bit bugs are hard to see by eye.

- Giving flags values like 1 and 2 and 3. The value 3 overlaps the first two flags.
- Writing `perms & Write == 0` without brackets which does not compile because == binds tighter.
- Confusing && for conditions with & for bits.
- Shifting by 32 or more on an int and expecting zero. C# uses only the low five bits of the shift count.

> **Golden Rule**
> 
> Give every flag its own power of two and always wrap a bit test in brackets before comparing it.

---

## 7. Interview Questions

Bit questions appear in many coding rounds.

| Question | Answer |
|---|---|
| How do you check if n is odd with bits? | (n & 1) == 1 |
| What does x << 1 do? | Multiplies x by 2 |
| How do you clear a flag? | AND the value with NOT of the flag |
| What is ~0 for an int? | -1 |
| How do you test if n is a power of two? | n > 0 and (n & (n minus 1)) == 0 |

---

## 8. Quick Revision

Keep these patterns ready.

- & and | and ^ work bit by bit on two numbers.
- ~ flips every bit of one number.
- Shifts multiply or divide by powers of two.
- Flags use powers of two so each owns one bit.
- Set with OR and clear with AND NOT and check with AND.

The next lesson **Assignment Operators** shows shorter ways to write updates such as perms equals perms OR Share.

