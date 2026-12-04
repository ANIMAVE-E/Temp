# Assignment Operators

*C# › Operators*

Source: https://algorithmxlr8.io/languages/csharp/module-3-operators/csharp-assignment-operators

Programs update values all day. Stock goes up and down and totals grow and labels get longer. The plain = operator stores a value. Compound operators such as `+=` read a variable and change it and store the result back in one short step.

![sarees holding 40 is read and 15 is added and the 55 is written back so sarees now holds 55](../images/csharp-assignment-operators/overview.png)

*What sarees += 15 does*

This lesson covers simple assignment and every compound assignment operator. You will learn how chained assignment works and why compound operators include a hidden cast. You will also learn a neat way to swap two values.

---

## 1. Updating Values Without Repeating Yourself

Writing the variable name twice on every update is noisy and easy to get wrong.

### 1.1 A story from Berhampur

> 💡 **Step by Step**
> 
> - Prasant runs a silk saree shop in Berhampur famous for its handloom weaves.
> - His stock tool had lines like `stockCount = stockCount + receivedCount` all over the code.
> - One line used a similar variable name on the right side by mistake and the stock went wrong for a week.
> - His daughter Sasmita rewrote the updates with += and -= so each name appears only once.

### 1.2 Shorter and safer

A compound operator names the variable once. There is no chance to type a different name on the right side. The code also reads closer to what you mean such as add 15 to stock.

> 💡 **Think of It Like This**
> 
> Think of a cash register drawer at a shop counter. When a customer pays you do not empty the drawer and count it again and put the total back. You just drop the new notes into the drawer.
> 
> **The drawer is the variable. Dropping notes in is += and taking change out is -=. Emptying and refilling the whole drawer is the long form x = x + y that compound operators save you from.**

---

## 2. Simple Assignment

The = operator evaluates the right side and stores it in the variable on the left.

- The left side must be something that can hold a value such as a variable or a property.
- An assignment is also an expression and it hands back the value it stored.
- Assignment groups from right to left. So `a = b = 7` sets b first and then a.

![The value 7 is stored in b first and that assignment hands back 7 which is then stored in a](../images/csharp-assignment-operators/chain.png)

*How chained assignment flows right to left*

---

## 3. Compound Assignment Operators

Every arithmetic and bitwise operator has a compound form.

| Operator | Same as | sarees is 40 |
|---|---|---|
| += | `x = x + y` | sarees += 15 gives 55 |
| -= | `x = x - y` | sarees -= 8 gives 32 |
| *= | `x = x * y` | sarees *= 2 gives 80 |
| /= | `x = x / y` | sarees /= 3 gives 13 |
| %= | `x = x % y` | sarees %= 6 gives 4 |
| &= and \|= and ^= | Bitwise update | flags \|= 4 turns on bit 2 |
| <<= and >>= | Shift update | flags <<= 1 doubles flags |

`+=` also works on strings and joins text onto the end. Since strings are immutable this builds a new string and stores it in the variable.

### 3.1 The hidden cast

Compound operators include a cast back to the variable type. That makes them work on small types where the long form fails.

![box += 10 with box as byte 250 expands to box equals byte cast of box plus 10 so the int 260 wraps to 4 while box = box + 10 has no hidden cast and gives CS0266](../images/csharp-assignment-operators/byte.png)

*Why compound assignment works on a byte*

Arithmetic on a byte produces an `int` result. The long form tries to put that int into a byte and the compiler refuses. The compound form casts for you and the value wraps if it does not fit.

---

## 4. A Demo at the Saree Shop

This program updates stock and flags and text with compound operators. It needs .NET 10 or newer to run as a single file.

```csharp
int sarees = 40;
sarees += 15;
Console.WriteLine(sarees);
sarees -= 8;
Console.WriteLine(sarees);
sarees *= 2;
Console.WriteLine(sarees);
sarees /= 4;
Console.WriteLine(sarees);
sarees %= 5;
Console.WriteLine(sarees);

int flags = 1;
flags |= 4;
flags <<= 1;
Console.WriteLine(flags);

string label = "Silk";
label += " sarees";
Console.WriteLine(label);

byte box = 250;
box += 10;
Console.WriteLine(box);

int a, b;
a = b = 7;
Console.WriteLine(a + b);

int left = 3, right = 9;
(left, right) = (right, left);
Console.WriteLine(left + " " + right);
```

Save it as sarees.cs and run `dotnet run sarees.cs`. The output is below.

```plaintext
55
47
94
23
3
10
Silk sarees
4
14
9 3
```

1. 40 plus 15 is 55 and minus 8 is 47.
2. Doubling gives 94 and integer division by 4 gives 23.
3. 23 % 5 leaves 3.
4. flags becomes 5 after |= 4 and then 10 after the left shift.
5. `label += " sarees"` builds the text Silk sarees.
6. `box += 10` turns 260 into 4 through the hidden byte cast.
7. `a = b = 7` sets both to 7 so their sum is 14.
8. The tuple line swaps left and right in one step so it prints 9 then 3.

Try these changes yourself.

- Replace `box += 10` with `box = box + 10` and read the error.
- Swap three variables in one line with a tuple of three.
- Use `sarees -= sarees` and predict the value.

---

## 5. Common Mistakes

These slip into real code.

- Writing `x =+ 5` which assigns plus five and never adds anything.
- Forgetting that /= on ints drops the fraction.
- Expecting `box += 10` on a byte to throw when it overflows. It wraps quietly.
- Using += on strings inside a big loop when a StringBuilder would be faster.

> **Golden Rule**
> 
> Prefer compound operators for updates because they name the variable once. Remember they hide a cast that can wrap small types.

---

## 6. Interview Questions

These test attention to detail.

| Question | Answer |
|---|---|
| What does a = b = 7 do? | Sets b to 7 then a to 7 because assignment groups right to left |
| Why does b += 1 compile for a byte but b = b + 1 does not? | The compound form includes a cast back to byte |
| What does x =+ 5 do? | Assigns positive 5 to x |
| How do you swap two variables in one line? | `(a, b) = (b, a)` using tuples |
| Does += work on strings? | Yes. It joins and stores a new string |

---

## 7. Quick Revision

Remember these points.

- = stores a value and hands that value back.
- Chained assignment runs right to left.
- Compound operators read and change and store in one step.
- They include a hidden cast to the variable type.
- Tuples swap values without a temporary variable.

The next lesson **Null Coalescing and Null Conditional Operators** covers ?? and ?. and the ??= assignment that handle missing values.

