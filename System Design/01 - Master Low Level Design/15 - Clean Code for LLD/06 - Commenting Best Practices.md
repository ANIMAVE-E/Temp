# Commenting Best Practices

*Master Low Level Design › Clean Code for LLD*

Source: https://algorithmxlr8.io/lld/commenting-best-practices

Comments feel helpful. We are taught early that good developers comment their code. But here is the uncomfortable truth: most comments are noise, and some are actively harmful.

A comment that repeats the code adds clutter. A comment that drifts out of date becomes a lie. The goal is not more comments. It is the **right** comments.

---

## 1. The Best Comment is Often No Comment

Before you write a comment, try to make the code say it instead. A clear name or a small function usually beats a sentence of explanation.

**java**

```java
public class Main {
    public static void main(String[] args) {
        int i = 0;
        int attemptCount = 0;

        // bad: the comment only repeats the code
        i = i + 1; // increment i by one

        // better: no comment needed, the code is obvious
        attemptCount = attemptCount + 1;

        System.out.println("i: " + i);
        System.out.println("attemptCount: " + attemptCount);
    }
}
```

**python**

```python
def main():
    i = 0
    attempt_count = 0

    # bad: the comment only repeats the code
    i = i + 1  # increment i by one

    # better: no comment needed, the code is obvious
    attempt_count = attempt_count + 1

    print(f"i: {i}")
    print(f"attemptCount: {attempt_count}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>

int main() {
    int i = 0;
    int attemptCount = 0;

    // bad: the comment only repeats the code
    i = i + 1; // increment i by one

    // better: no comment needed, the code is obvious
    attemptCount = attemptCount + 1;

    std::cout << "i: " << i << std::endl;
    std::cout << "attemptCount: " << attemptCount << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        int i = 0;
        int attemptCount = 0;

        // bad: the comment only repeats the code
        i = i + 1; // increment i by one

        // better: no comment needed, the code is obvious
        attemptCount = attemptCount + 1;

        Console.WriteLine("i: " + i);
        Console.WriteLine("attemptCount: " + attemptCount);
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	i := 0
	attemptCount := 0

	// bad: the comment only repeats the code
	i = i + 1 // increment i by one

	// better: no comment needed, the code is obvious
	attemptCount = attemptCount + 1

	fmt.Println("i:", i)
	fmt.Println("attemptCount:", attemptCount)
}
```

> A comment is an apology for code that could not explain itself. First try to remove the need for the apology.

---

## 2. Comment the Why, Not the What

Good code already shows *what* it does. What it cannot show is *why*. The reasons, the history, the tradeoffs, those live only in your head until you write them down.

**java**

```java
public class Main {
    static double totalWithWhatComment(double price) {
        // what (useless): the code already says this
        // multiply the price by 1.18
        double total = price * 1.18;
        return total;
    }

    static double totalWithWhyComment(double price) {
        // why (valuable): explains a decision the code cannot
        // 18 percent GST is required on invoices issued in India
        double total = price * 1.18;
        return total;
    }

    public static void main(String[] args) {
        double price = 1000;
        System.out.println(String.format("Total with what comment: %.2f", totalWithWhatComment(price)));
        System.out.println(String.format("Total with why comment: %.2f", totalWithWhyComment(price)));
    }
}
```

**python**

```python
def total_with_what_comment(price):
    # what (useless): the code already says this
    # multiply the price by 1.18
    total = price * 1.18
    return total


def total_with_why_comment(price):
    # why (valuable): explains a decision the code cannot
    # 18 percent GST is required on invoices issued in India
    total = price * 1.18
    return total


def main():
    price = 1000.0
    print(f"Total with what comment: {total_with_what_comment(price):.2f}")
    print(f"Total with why comment: {total_with_why_comment(price):.2f}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <cstdio>

double totalWithWhatComment(double price) {
    // what (useless): the code already says this
    // multiply the price by 1.18
    double total = price * 1.18;
    return total;
}

double totalWithWhyComment(double price) {
    // why (valuable): explains a decision the code cannot
    // 18 percent GST is required on invoices issued in India
    double total = price * 1.18;
    return total;
}

int main() {
    double price = 1000;
    std::printf("Total with what comment: %.2f\n", totalWithWhatComment(price));
    std::printf("Total with why comment: %.2f\n", totalWithWhyComment(price));
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class Program
{
    static double TotalWithWhatComment(double price)
    {
        // what (useless): the code already says this
        // multiply the price by 1.18
        double total = price * 1.18;
        return total;
    }

    static double TotalWithWhyComment(double price)
    {
        // why (valuable): explains a decision the code cannot
        // 18 percent GST is required on invoices issued in India
        double total = price * 1.18;
        return total;
    }

    static void Main(string[] args)
    {
        double price = 1000;
        Console.WriteLine("Total with what comment: " + TotalWithWhatComment(price).ToString("F2", CultureInfo.InvariantCulture));
        Console.WriteLine("Total with why comment: " + TotalWithWhyComment(price).ToString("F2", CultureInfo.InvariantCulture));
    }
}
```

**go**

```go
package main

import "fmt"

func totalWithWhatComment(price float64) float64 {
	// what (useless): the code already says this
	// multiply the price by 1.18
	total := price * 1.18
	return total
}

func totalWithWhyComment(price float64) float64 {
	// why (valuable): explains a decision the code cannot
	// 18 percent GST is required on invoices issued in India
	total := price * 1.18
	return total
}

func main() {
	price := 1000.0
	fmt.Printf("Total with what comment: %.2f\n", totalWithWhatComment(price))
	fmt.Printf("Total with why comment: %.2f\n", totalWithWhyComment(price))
}
```

When you come back in six months you will not wonder what the line does. You will wonder why that strange number is there. Answer that question.

---

## 3. When a Comment Earns Its Place

Some comments are genuinely valuable. Reach for one when the code alone cannot carry the message:

- **Why** a non obvious decision was made
- A **warning** about a consequence, such as "changing this breaks the cache"
- The intent behind a tricky algorithm or a dense regular expression
- Public API documentation that explains how to use a function
- A clearly marked TODO or FIXME that includes real context

> If a comment tells the reader something the code cannot, keep it. If it just repeats the code, delete it.

---

## 4. Comments That Hurt

These are the comments to hunt down and remove. Each one quietly makes the codebase worse:

#### Redundant comments

If the comment says exactly what the next line says, it is pure noise that the reader has to skip over every time.

#### Commented out code

Do not keep dead code in comments "just in case". Your version control already remembers every old line. Delete it and trust git.

#### Misleading comments

A comment that no longer matches the code is worse than no comment, because it actively sends the reader in the wrong direction.

---

## 5. Keep Comments Honest

A comment is a promise, and code changes break promises. When you edit a line, read the comment above it and update it in the same breath.

An out of date comment is a trap. The reader trusts it, the code does something else, and the bug that follows is your fault, not theirs.

> Treat a comment like part of the code. If you change the code and leave the comment stale, you have shipped a bug.

---

## 6. Common Questions

**Should every function have a comment?** No. A well named function with clear code needs nothing. Save documentation comments for public APIs and genuinely tricky logic.

**Are comments a sign of bad code?** Sometimes. If you need a comment to explain *what* a block does, that block often wants a better name or to become its own function. Comments that explain *why* are a different and healthy thing.

**What about TODO comments?** Useful when they carry context and an owner. A bare "TODO fix this" that sits for two years is just guilt on the screen. Be specific or make a ticket.

**Is documentation the same as commenting?** Related but not identical. API documentation explains how to *use* code from the outside. Inline comments explain why the code reads the way it does on the inside. Both are useful in their place.

---

Write code that barely needs comments, then add the few that explain the things code never can. That is the whole craft of commenting.

## 7. Documentation Comments for Public APIs

A documentation comment is a different animal from an inline comment. It is written for someone who will never read the body of your function, only its signature and the comment above it. Javadoc in Java, docstrings in Python, and JSDoc in JavaScript all serve the same purpose: they let a caller understand how to use a piece of code without opening it.

#### What a good documentation comment includes

A useful doc comment answers the questions a caller actually has: what does this do, what do I pass in, what do I get back, and what can go wrong. It rarely needs to explain how the function works internally, that is what the body and its inline comments are for.

**java**

```java
public class Main {
    /**
     * Calculates the discounted price for a customer order.
     *
     * @param price the original price before any discount
     * @param discountPercent the discount to apply, between 0 and 100
     * @return the price after the discount is applied
     * @throws IllegalArgumentException if discountPercent is outside 0 to 100
     */
    static double applyDiscount(double price, double discountPercent) {
        if (discountPercent < 0 || discountPercent > 100) {
            throw new IllegalArgumentException("discountPercent must be between 0 and 100");
        }
        return price * (1 - discountPercent / 100);
    }

    public static void main(String[] args) {
        System.out.println(String.format("Price after 10 percent discount: %.2f", applyDiscount(200, 10)));
        try {
            applyDiscount(200, 150);
        } catch (IllegalArgumentException e) {
            System.out.println("Rejected a discount of 150 percent");
        }
    }
}
```

**python**

```python
def apply_discount(price, discount_percent):
    """Calculate the discounted price for a customer order.

    Args:
        price: the original price before any discount.
        discount_percent: the discount to apply, between 0 and 100.

    Returns:
        The price after the discount is applied.

    Raises:
        ValueError: if discount_percent is outside 0 to 100.
    """
    if discount_percent < 0 or discount_percent > 100:
        raise ValueError('discount_percent must be between 0 and 100')
    return price * (1 - discount_percent / 100)


def main():
    print(f"Price after 10 percent discount: {apply_discount(200, 10):.2f}")
    try:
        apply_discount(200, 150)
    except ValueError:
        print("Rejected a discount of 150 percent")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <cstdio>
#include <iostream>
#include <stdexcept>

/**
 * Calculates the discounted price for a customer order.
 *
 * @param price the original price before any discount
 * @param discountPercent the discount to apply, between 0 and 100
 * @return the price after the discount is applied
 * @throws std::invalid_argument if discountPercent is outside 0 to 100
 */
double applyDiscount(double price, double discountPercent) {
    if (discountPercent < 0 || discountPercent > 100) {
        throw std::invalid_argument("discountPercent must be between 0 and 100");
    }
    return price * (1 - discountPercent / 100);
}

int main() {
    std::printf("Price after 10 percent discount: %.2f\n", applyDiscount(200, 10));
    try {
        applyDiscount(200, 150);
    } catch (const std::invalid_argument& e) {
        std::cout << "Rejected a discount of 150 percent" << std::endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class Program
{
    /// <summary>
    /// Calculates the discounted price for a customer order.
    /// </summary>
    /// <param name="price">the original price before any discount</param>
    /// <param name="discountPercent">the discount to apply, between 0 and 100</param>
    /// <returns>the price after the discount is applied</returns>
    /// <exception cref="ArgumentException">if discountPercent is outside 0 to 100</exception>
    static double ApplyDiscount(double price, double discountPercent)
    {
        if (discountPercent < 0 || discountPercent > 100)
        {
            throw new ArgumentException("discountPercent must be between 0 and 100");
        }
        return price * (1 - discountPercent / 100);
    }

    static void Main(string[] args)
    {
        Console.WriteLine("Price after 10 percent discount: " + ApplyDiscount(200, 10).ToString("F2", CultureInfo.InvariantCulture));
        try
        {
            ApplyDiscount(200, 150);
        }
        catch (ArgumentException)
        {
            Console.WriteLine("Rejected a discount of 150 percent");
        }
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
)

// applyDiscount calculates the discounted price for a customer order.
//
// price is the original price before any discount.
// discountPercent is the discount to apply, between 0 and 100.
// It returns the price after the discount is applied, or an error
// if discountPercent is outside 0 to 100.
func applyDiscount(price float64, discountPercent float64) (float64, error) {
	if discountPercent < 0 || discountPercent > 100 {
		return 0, errors.New("discountPercent must be between 0 and 100")
	}
	return price * (1 - discountPercent/100), nil
}

func main() {
	discounted, _ := applyDiscount(200, 10)
	fmt.Printf("Price after 10 percent discount: %.2f\n", discounted)
	if _, err := applyDiscount(200, 150); err != nil {
		fmt.Println("Rejected a discount of 150 percent")
	}
}
```

Notice what this comment does not do. It does not describe the if check inside the function line by line. It describes the contract: the inputs, the output, and the one failure case a caller needs to know about. That contract is exactly what shows up in an IDE tooltip or a generated API reference page.

- State what the function does in one sentence, from the caller perspective
- Document every parameter, including the valid range or expected format
- Document the return value, including any special cases such as null or empty
- Document the exceptions or errors a caller should be ready to handle
- Skip internal implementation detail, that belongs inside the function, not above it

> A documentation comment describes a contract. An inline comment explains a decision. Keep the two jobs separate.

---

## 8. Inline Comments for Tricky Internal Logic

Not every piece of logic can be made obvious through naming alone. Some algorithms are inherently dense: bit manipulation, a clever mathematical shortcut, a regular expression, or a workaround for a quirky third party API. In these cases a short inline comment earns its keep by translating the trick into plain language.

#### Keep inline comments close to the code they explain

An inline comment should sit directly above the line or block it clarifies, not in a header far away. The reader should never have to scroll to connect a comment with the code it describes.

#### Keep inline comments short

One or two lines is usually enough. If the explanation is growing into a paragraph, that is often a sign the logic itself deserves a well named helper function, with the comment becoming the function name instead.

**java**

```java
public class Main {
    static int countSetBits(int n) {
        // n & (n - 1) clears the lowest set bit of n
        // this lets us count set bits in O(number of set bits) instead of
        // looping over every one of the 32 or 64 bits
        int count = 0;
        while (n != 0) {
            n = n & (n - 1);
            count++;
        }
        return count;
    }

    public static void main(String[] args) {
        int[] values = {0, 13, 255, 1024};
        for (int value : values) {
            System.out.println("Set bits in " + value + ": " + countSetBits(value));
        }
    }
}
```

**python**

```python
def count_set_bits(n):
    # n & (n - 1) clears the lowest set bit of n
    # this lets us count set bits in O(number of set bits) instead of
    # looping over every one of the 32 or 64 bits
    count = 0
    while n != 0:
        n = n & (n - 1)
        count += 1
    return count


def main():
    values = [0, 13, 255, 1024]
    for value in values:
        print(f"Set bits in {value}: {count_set_bits(value)}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <vector>

int countSetBits(int n) {
    // n & (n - 1) clears the lowest set bit of n
    // this lets us count set bits in O(number of set bits) instead of
    // looping over every one of the 32 or 64 bits
    int count = 0;
    while (n != 0) {
        n = n & (n - 1);
        count++;
    }
    return count;
}

int main() {
    std::vector<int> values = {0, 13, 255, 1024};
    for (int value : values) {
        std::cout << "Set bits in " << value << ": " << countSetBits(value) << std::endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static int CountSetBits(int n)
    {
        // n & (n - 1) clears the lowest set bit of n
        // this lets us count set bits in O(number of set bits) instead of
        // looping over every one of the 32 or 64 bits
        int count = 0;
        while (n != 0)
        {
            n = n & (n - 1);
            count++;
        }
        return count;
    }

    static void Main(string[] args)
    {
        int[] values = { 0, 13, 255, 1024 };
        foreach (int value in values)
        {
            Console.WriteLine("Set bits in " + value + ": " + CountSetBits(value));
        }
    }
}
```

**go**

```go
package main

import "fmt"

func countSetBits(n int) int {
	// n & (n - 1) clears the lowest set bit of n
	// this lets us count set bits in O(number of set bits) instead of
	// looping over every one of the 32 or 64 bits
	count := 0
	for n != 0 {
		n = n & (n - 1)
		count++
	}
	return count
}

func main() {
	values := []int{0, 13, 255, 1024}
	for _, value := range values {
		fmt.Printf("Set bits in %d: %d\n", value, countSetBits(value))
	}
}
```

The trick, clearing the lowest set bit with n and n minus one, is not something most readers will recognize on sight. A two line comment turns a clever line into a well understood one, without slowing down everyone who already knows the trick, since they can simply skip past it.

---

## 9. When a Comment Is a Signal to Refactor

Sometimes the urge to write a comment is really a signal that the code itself is not clear enough. Before you type the comment, run it through two quick tests.

#### The extract function test

If you are about to write a comment that summarizes a whole block, such as "validate the order before charging the card", stop. That sentence is very close to a perfect function name. Extract the block into a function called validateOrderBeforeCharging and delete the comment, the name now carries the summary permanently.

#### The rename test

If your comment explains what a variable or parameter represents, such as "n is the number of retries remaining", stop. Rename n to retriesRemaining and delete the comment. The information moves from a sentence that can drift out of date into a name that cannot.

> If you can imagine deleting a comment by renaming something or extracting a function, do that first. Only keep the comment if no name could carry the same meaning.

---

## 10. Before and After: From Comment to Clarity

Here is a small function that mixes both problems this lesson warns about: a redundant comment that only restates the code, and a missing comment where a genuine business rule is actually invisible.

#### Before: a redundant comment, and a hidden reason

The variable x hides what the value represents, the comments only repeat what the if statement already says, and the real reason for the surcharge, a regulatory requirement, is nowhere to be found.

**java**

```java
public class Main {
    static double processPayment(double x, double total) {
        // check if x is greater than the limit
        if (x > 5000) {
            // apply the surcharge
            total = total + 250;
        }
        return total;
    }

    public static void main(String[] args) {
        System.out.println(String.format("Payment of 1000: %.2f", processPayment(1000, 1000)));
        System.out.println(String.format("Payment of 8000: %.2f", processPayment(8000, 8000)));
    }
}
```

**python**

```python
def process_payment(x, total):
    # check if x is greater than the limit
    if x > 5000:
        # apply the surcharge
        total = total + 250
    return total


def main():
    print(f"Payment of 1000: {process_payment(1000.0, 1000.0):.2f}")
    print(f"Payment of 8000: {process_payment(8000.0, 8000.0):.2f}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <cstdio>

double processPayment(double x, double total) {
    // check if x is greater than the limit
    if (x > 5000) {
        // apply the surcharge
        total = total + 250;
    }
    return total;
}

int main() {
    std::printf("Payment of 1000: %.2f\n", processPayment(1000, 1000));
    std::printf("Payment of 8000: %.2f\n", processPayment(8000, 8000));
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class Program
{
    static double ProcessPayment(double x, double total)
    {
        // check if x is greater than the limit
        if (x > 5000)
        {
            // apply the surcharge
            total = total + 250;
        }
        return total;
    }

    static void Main(string[] args)
    {
        Console.WriteLine("Payment of 1000: " + ProcessPayment(1000, 1000).ToString("F2", CultureInfo.InvariantCulture));
        Console.WriteLine("Payment of 8000: " + ProcessPayment(8000, 8000).ToString("F2", CultureInfo.InvariantCulture));
    }
}
```

**go**

```go
package main

import "fmt"

func processPayment(x float64, total float64) float64 {
	// check if x is greater than the limit
	if x > 5000 {
		// apply the surcharge
		total = total + 250
	}
	return total
}

func main() {
	fmt.Printf("Payment of 1000: %.2f\n", processPayment(1000, 1000))
	fmt.Printf("Payment of 8000: %.2f\n", processPayment(8000, 8000))
}
```

#### After: a clear name, and one comment worth keeping

Renaming x to transactionAmount and pulling the magic numbers into named constants removes the need for the two "what" comments entirely. In their place is a single comment that explains why the surcharge exists at all, a fact that no amount of clever naming could express.

**java**

```java
public class Main {
    static final double LARGE_TRANSFER_THRESHOLD = 5000;
    static final double LARGE_TRANSFER_SURCHARGE = 250;

    static double processPayment(double transactionAmount, double total) {
        // RBI mandates an additional verification fee on transfers above the
        // threshold, to cover the cost of the extra fraud check
        if (transactionAmount > LARGE_TRANSFER_THRESHOLD) {
            total = total + LARGE_TRANSFER_SURCHARGE;
        }
        return total;
    }

    public static void main(String[] args) {
        System.out.println(String.format("Payment of 1000: %.2f", processPayment(1000, 1000)));
        System.out.println(String.format("Payment of 8000: %.2f", processPayment(8000, 8000)));
    }
}
```

**python**

```python
LARGE_TRANSFER_THRESHOLD = 5000
LARGE_TRANSFER_SURCHARGE = 250


def process_payment(transaction_amount, total):
    # RBI mandates an additional verification fee on transfers above the
    # threshold, to cover the cost of the extra fraud check
    if transaction_amount > LARGE_TRANSFER_THRESHOLD:
        total = total + LARGE_TRANSFER_SURCHARGE
    return total


def main():
    print(f"Payment of 1000: {process_payment(1000.0, 1000.0):.2f}")
    print(f"Payment of 8000: {process_payment(8000.0, 8000.0):.2f}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <cstdio>

const double LARGE_TRANSFER_THRESHOLD = 5000;
const double LARGE_TRANSFER_SURCHARGE = 250;

double processPayment(double transactionAmount, double total) {
    // RBI mandates an additional verification fee on transfers above the
    // threshold, to cover the cost of the extra fraud check
    if (transactionAmount > LARGE_TRANSFER_THRESHOLD) {
        total = total + LARGE_TRANSFER_SURCHARGE;
    }
    return total;
}

int main() {
    std::printf("Payment of 1000: %.2f\n", processPayment(1000, 1000));
    std::printf("Payment of 8000: %.2f\n", processPayment(8000, 8000));
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class Program
{
    const double LARGE_TRANSFER_THRESHOLD = 5000;
    const double LARGE_TRANSFER_SURCHARGE = 250;

    static double ProcessPayment(double transactionAmount, double total)
    {
        // RBI mandates an additional verification fee on transfers above the
        // threshold, to cover the cost of the extra fraud check
        if (transactionAmount > LARGE_TRANSFER_THRESHOLD)
        {
            total = total + LARGE_TRANSFER_SURCHARGE;
        }
        return total;
    }

    static void Main(string[] args)
    {
        Console.WriteLine("Payment of 1000: " + ProcessPayment(1000, 1000).ToString("F2", CultureInfo.InvariantCulture));
        Console.WriteLine("Payment of 8000: " + ProcessPayment(8000, 8000).ToString("F2", CultureInfo.InvariantCulture));
    }
}
```

**go**

```go
package main

import "fmt"

const (
	LARGE_TRANSFER_THRESHOLD = 5000.0
	LARGE_TRANSFER_SURCHARGE = 250.0
)

func processPayment(transactionAmount float64, total float64) float64 {
	// RBI mandates an additional verification fee on transfers above the
	// threshold, to cover the cost of the extra fraud check
	if transactionAmount > LARGE_TRANSFER_THRESHOLD {
		total = total + LARGE_TRANSFER_SURCHARGE
	}
	return total
}

func main() {
	fmt.Printf("Payment of 1000: %.2f\n", processPayment(1000, 1000))
	fmt.Printf("Payment of 8000: %.2f\n", processPayment(8000, 8000))
}
```

> 🧪 **What changed**
> 
> Two redundant comments were deleted because better names made them unnecessary. One new comment was added, and it earns its place because it captures a regulatory reason that the code, however well named, simply cannot express on its own.

---

## 11. Comment Guidelines Checklist

Run through this list before you commit a change that adds or edits a comment.

1. Delete any comment that only restates what the very next line already says
2. Keep any comment that explains why, a workaround, a business rule, or a non obvious tradeoff
3. Write documentation comments for every public function, class, and API endpoint
4. Write inline comments only for logic that stays dense even after good naming
5. Never leave commented out code behind, trust version control to remember it instead
6. Update or delete a comment in the same commit that changes the code beneath it
7. Give every TODO an owner and a reason, or turn it into a tracked ticket
8. Prefer renaming a variable or extracting a function over writing an explanatory comment

| Comment describes | Keep it or cut it |
|---|---|
| What the code does, and the code is already clear | Cut it, the code speaks for itself |
| Why a decision was made | Keep it, this is the valuable kind |
| How to call a public function | Keep it as a documentation comment |
| An old approach that was replaced | Cut it, let git history hold it |
| A warning about a non obvious side effect | Keep it, readers cannot guess this |

---

## 12. The Cost and Value of Comments

Comments are not free. Every comment is a second copy of an idea that now has to be kept in sync with the first copy, the code. Used well, that cost buys real clarity. Used carelessly, it buys confusion later.

**✅ Pros**

- Captures reasons, history, and tradeoffs that code cannot express on its own
- Turns a public function into something usable without reading its body
- Warns future maintainers about non obvious side effects before they get hurt

**❌ Cons**

- Can drift out of date and quietly start lying about what the code does
- Often papers over a name or structure that should have been improved instead
- Adds reading overhead when it only restates code that was already clear

> **Rule of thumb**
> 
> If you are unsure whether a comment is worth its cost, ask what happens if you delete it. If a future reader would lose real information, keep it. If they would lose nothing, cut it.

---

## 13. Closing the Clean Code for LLD Module

Naming, structure, and comments are the same idea approached from three directions. A good name removes the need for a comment. A well structured function, small and single purpose, makes its own behavior obvious at a glance. A comment is what is left over for the small handful of things that naming and structure genuinely cannot carry: the why behind a decision, the contract of a public API, and the occasional warning about a trap.

When you sit down in an interview or a real codebase and reach for a comment, pause for a moment first. Ask whether a better name would remove the need for it, whether the block wants to become its own function, and only after that, whether the comment is explaining a why that truly has nowhere else to live. That habit, built up across naming, structure, and commenting, is what separates code that reads like a story from code that reads like a puzzle.

> Clean code is not the code with the most comments. It is the code that needed the fewest, because everything else already explained itself.
