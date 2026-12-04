# Bitwise Operators

*Go › Operators*

Source: https://algorithmxlr8.io/languages/go/module-3-operators/go-bitwise-operators

Bitwise operators work on the individual bits inside an integer. Each bit can act as a tiny on or off toggle. Go uses this idea in file permissions and network flags and in many interview puzzles. One uint8 can hold eight separate yes or no answers.

![A uint8 access card holds four bits for Canteen Hostel Lab and Library and masking with Hostel gives 0 which means no hostel access](../images/go-bitwise-operators/overview.png)

*Four permissions packed into one byte*

This lesson covers the six bitwise operators and how to set and clear and test single bits. You will also see how shifts multiply and divide by powers of two.

---

## 1. Why Bits Are Useful

Storing many true or false facts as separate fields wastes memory and makes checks slow. Packing them into one number is compact and fast.

### 1.1 A story from Darbhanga

> 💡 **Step by Step**
> 
> - Rajiv runs a coaching centre in Darbhanga with a library and a lab and a hostel and a canteen.
> - Each student card stored four separate yes or no columns in the database.
> - Adding a fifth facility meant changing the table and every query that read it.
> - His developer Nandini packed the permissions into one small number and a new facility now needs only one new constant.

### 1.2 A row of light switches

> 💡 **Think of It Like This**
> 
> Think of the switch board in a classroom with one switch for each fan and light. Looking at the board you can read every fan and light in one glance. Flipping one switch does not touch the others.
> 
> **An integer is that switch board. Each bit is one of its switches. Bitwise operators read and flip switches without disturbing the rest of the board.**

---

## 2. The Six Operators

Each operator works bit by bit on integer values.

| Operator | Name | 12 and 10 as 1100 and 1010 | Result |
|---|---|---|---|
| & | AND | 1 only where both are 1 | 1000 which is 8 |
| \| | OR | 1 where either is 1 | 1110 which is 14 |
| ^ | XOR | 1 where they differ | 0110 which is 6 |
| &^ | AND NOT | clears bits of the right side from the left | 0100 which is 4 |
| << | Left shift | moves bits left | 5 << 1 is 10 |
| >> | Right shift | moves bits right | 40 >> 2 is 10 |

Placed before a single value `^` flips every bit. That is bitwise NOT in Go and there is no `~` operator.

---

## 3. Flags with iota

The usual Go pattern gives each flag its own bit using a shift and iota.

```go
const (
	Library uint8 = 1 << iota
	Lab
	Hostel
	Canteen
)
```

Library is 1 and Lab is 2 and Hostel is 4 and Canteen is 8. Each value has exactly one bit turned on.

### 3.1 Set and clear and test

![Starting with card 1001 OR with Lab sets a bit to give 1011 then AND NOT Canteen clears to 0011 then XOR Hostel toggles to 0111](../images/go-bitwise-operators/ops.png)

*Setting and clearing and toggling one bit*

| Task | Code |
|---|---|
| Turn a flag on | card = card \| Lab |
| Turn a flag off | card = card &^ Canteen |
| Flip a flag | card = card ^ Hostel |
| Test a flag | card&Hostel != 0 |

---

## 4. Shifts Multiply and Divide

Shifting left by n multiplies by two to the power n. Shifting right by n divides by two to the power n and drops the remainder.

![5 shifted left by 1 becomes 10 and 40 shifted right by 2 becomes 10](../images/go-bitwise-operators/shift.png)

*Left shift doubles and right shift halves*

- `n & 1` is 1 for odd numbers and 0 for even numbers.
- Shifting a value past its width gives 0 for unsigned types.
- The compiler already turns multiplication by a power of two into a shift so write the clear version in business code.

---

## 5. A Student Card Program

Nandini's program builds a card and changes its permissions. Any recent Go release can run it.

```go
package main

import "fmt"

const (
	Library uint8 = 1 << iota
	Lab
	Hostel
	Canteen
)

func main() {
	fmt.Printf("Library %04b Lab %04b Hostel %04b Canteen %04b\n", Library, Lab, Hostel, Canteen)

	var card uint8 = Library | Canteen
	fmt.Printf("New card:        %04b\n", card)

	card = card | Lab
	fmt.Printf("Lab added:       %04b\n", card)

	fmt.Println("Has hostel:", card&Hostel != 0)
	fmt.Println("Has lab:", card&Lab != 0)

	card = card &^ Canteen
	fmt.Printf("Canteen removed: %04b\n", card)

	card = card ^ Hostel
	fmt.Printf("Hostel toggled:  %04b\n", card)

	a, b := uint8(12), uint8(10)
	fmt.Printf("%04b & %04b = %04b\n", a, b, a&b)
	fmt.Printf("%04b | %04b = %04b\n", a, b, a|b)
	fmt.Printf("%04b ^ %04b = %04b\n", a, b, a^b)
	fmt.Printf("^%08b = %08b\n", a, ^a)

	seats := 5
	fmt.Println("5 << 1 =", seats<<1, "and 5 << 3 =", seats<<3, "and 40 >> 2 =", 40>>2)
	fmt.Println("7 is odd:", 7&1 == 1)
}
```

Save it as access.go and run `go run access.go` to see this output.

```plaintext
Library 0001 Lab 0010 Hostel 0100 Canteen 1000
New card:        1001
Lab added:       1011
Has hostel: false
Has lab: true
Canteen removed: 0011
Hostel toggled:  0111
1100 & 1010 = 1000
1100 | 1010 = 1110
1100 ^ 1010 = 0110
^00001100 = 11110011
5 << 1 = 10 and 5 << 3 = 40 and 40 >> 2 = 10
7 is odd: true
```

1. `%04b` prints a number in binary padded to four digits.
2. `Library | Canteen` turns on bits 0 and 3 to give 1001.
3. Adding Lab sets bit 1 and the hostel test gives false because bit 2 is off.
4. `&^ Canteen` clears bit 3 and `^ Hostel` flips bit 2 on.
5. The unary `^` flips all eight bits of 12.
6. 7 & 1 is 1 so 7 is odd.

Try these changes yourself.

- Add a Gym flag after Canteen and give a card all five permissions.
- Toggle Hostel twice and check that the card returns to its old value.
- Print `1 << 10` and compare it with KB from the constants lesson.

---

## 6. Common Mistakes

Bit code is short and easy to get wrong.

- Writing `card & Hostel == 1` instead of `!= 0`. Only bit 0 equals 1 when masked.
- Using `~` for NOT as in C. Go uses unary `^`.
- Copying C habits about precedence. In Go `&` binds tighter than `!=` so `card&Hostel != 0` needs no brackets.
- Using signed integers for flags and getting surprises with the top bit.

> **Golden Rule**
> 
> Use unsigned types for flags and build every flag as 1 shifted by iota.

---

## 7. Interview Questions

Bit tricks appear in many coding rounds.

| Question | Short answer |
|---|---|
| How do you check if n is odd? | n&1 == 1 |
| What does &^ do? | It clears the bits that are set in the right side |
| How do you flip all bits in Go? | Use unary ^ such as ^x |
| What is x << 3? | x multiplied by 8 |
| How do you test one flag? | flags&Flag != 0 |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- & and | and ^ and &^ work bit by bit.
- Unary ^ flips every bit and Go has no ~ operator.
- 1 << iota gives each flag its own bit.
- | sets a flag and &^ clears it and ^ toggles it.
- > divides.

The next lesson **Assignment Operators** shows the short forms such as += and |= that update a variable in place.

