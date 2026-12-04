# Variadic Functions

*Go › Functions*

Source: https://algorithmxlr8.io/languages/go/module-6-functions/go-variadic-functions

A variadic function accepts any number of values for its last parameter. You mark that parameter with three dots before the type such as `prices ...int`. Inside the function it behaves as an ordinary slice. fmt.Println and append are both variadic and you have used them since the first lesson.

![The call total with 450 620 and 380 is packed by Go into a new int slice named prices and the loop adds them to 1450](../images/go-variadic-functions/overview.png)

*How Go packs extra arguments into a slice*

This lesson shows how to write and call variadic functions. You will learn how to pass an existing slice with three dots after it and why changes made inside can leak back to the caller.

---

## 1. Why Accept Any Number of Values

Some operations make sense for one item or ten. Writing a separate function for each count would be silly.

### 1.1 A story from Jammu

> 💡 **Step by Step**
> 
> - Vikram sells walnuts and almonds and dried apricots from a shop near Raghunath Bazaar in Jammu.
> - His billing code had one function for two items and another for three and a third for four.
> - A customer bought seven kinds of dry fruit and the counter staff had to add the bill by hand.
> - His developer Shalini replaced all three with one variadic function that takes any number of prices.

### 1.2 A shopping bag

> 💡 **Think of It Like This**
> 
> Think of a cloth bag at the shop counter. A customer may drop in one packet or ten. The cashier does not care how many. The cashier opens the bag and counts what is inside.
> 
> **The variadic parameter is that bag. Each argument is a packet. Inside the function you open the bag as a slice and loop over whatever is there.**

---

## 2. Writing a Variadic Function

Put three dots before the type of the last parameter.

```go
func total(prices ...int) int {
	sum := 0
	for _, p := range prices {
		sum += p
	}
	return sum
}
```

- Inside the function `prices` has type `[]int`.
- Calling with no extra arguments gives an empty slice with length 0.
- Only the last parameter may be variadic. Otherwise Go reports can only use ... with final parameter.
- Other parameters come first as in `bill(customer string, prices ...int)`.

---

## 3. Calling Variadic Functions

You can pass separate values or an existing slice.

![bill with only a name gives an empty prices slice and with values gives those values and with s and three dots uses s directly while mixing values and s with dots gives a too many arguments error](../images/go-variadic-functions/rules.png)

*The four ways to call a variadic function*

| Call | What prices holds |
|---|---|
| total() | An empty slice |
| total(450) | One price |
| `total(450, 620, 380)` | Three prices in a new slice |
| total(basket...) | The basket slice itself |

You cannot mix single values with a spread slice in one call. `total(5, b...)` fails with too many arguments in call to total.

---

## 4. Spreading a Slice Shares It

When you pass `basket...` Go does not copy the elements. The parameter points at the same backing array as the caller's slice.

![Passing basket with three dots to discount shares the backing array so writing ten percent off inside changes basket to 810 1080 and 405](../images/go-variadic-functions/spread.png)

*Why changes inside can reach the caller*

Separate values always build a new slice so the caller sees no change. A spread slice is shared so writes are visible. Copy the slice first when the function must not touch the caller's data.

---

## 5. A Dry Fruit Billing Program

Shalini's program uses every calling style from this lesson. Any recent Go release can run it.

```go
package main

import "fmt"

func total(prices ...int) int {
	sum := 0
	for _, p := range prices {
		sum += p
	}
	return sum
}

func bill(customer string, prices ...int) string {
	return fmt.Sprintf("%s: %d items, Rs %d", customer, len(prices), total(prices...))
}

func discount(percent int, prices ...int) {
	for i := range prices {
		prices[i] -= prices[i] * percent / 100
	}
}

func main() {
	fmt.Println(total())
	fmt.Println(total(450))
	fmt.Println(total(450, 620, 380))

	basket := []int{900, 1200, 450}
	fmt.Println(bill("Walk in", basket...))
	fmt.Println(bill("Hotel order", 2400, 1800))

	discount(10, basket...)
	fmt.Println("After discount:", basket)

	more := append(basket, 300, 150)
	fmt.Println("Appended:", more)
}
```

Save it as dryfruits.go and run `go run dryfruits.go` to see this output.

```plaintext
0
450
1450
Walk in: 3 items, Rs 2550
Hotel order: 2 items, Rs 4200
After discount: [810 1080 405]
Appended: [810 1080 405 300 150]
```

1. `total()` gets an empty slice and returns 0.
2. One price and three prices both work with the same function.
3. `bill` takes a name first and then any number of prices and forwards them with `prices...`.
4. `discount(10, basket...)` changes basket because the slice is shared.
5. `append` is variadic too and adds two more prices.

Try these changes yourself.

- Call `discount(10, 900, 1200, 450)` and check that nothing outside changes.
- Write a `maxPrice(prices ...int)` function and test it with no arguments.
- Try `total(100, basket...)` and read the compiler message.

---

## 6. Common Mistakes

These trip up people new to variadic functions.

- Forgetting the three dots when passing a slice. Go then sees one slice value of the wrong type.
- Changing a spread slice inside the function without meaning to.
- Putting the variadic parameter before other parameters.
- Not handling the empty case such as finding a maximum of zero values.

> **Golden Rule**
> 
> Handle zero arguments safely and never change a spread slice unless the function promises to do so.

---

## 7. Interview Questions

Variadic questions often hide the sharing trap.

| Question | Short answer |
|---|---|
| What type is a variadic parameter inside the function? | A slice of the declared type |
| How do you pass an existing slice? | Add three dots after it such as s... |
| Can a variadic parameter come first? | No. Only the final parameter can be variadic |
| Does a spread slice get copied? | No. The function shares its backing array |
| Name two variadic functions in the standard library | fmt.Println and append |

---

## 8. Quick Revision

Keep these points in mind before moving on.

- Mark the last parameter with ...T to accept a flexible count of arguments.
- Inside the function it is a []T.
- Pass a slice with s... to spread it.
- A spread slice shares memory with the caller.
- Println in fmt and the built in append both take a flexible count.

The next lesson **Functions as Values** shows that functions can be stored in variables and passed around like any other value.

