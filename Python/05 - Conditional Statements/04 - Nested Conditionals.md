# Nested Conditionals

*Python › Conditional Statements*

Source: https://algorithmxlr8.io/languages/python/module-5-conditional-statements/python-nested-conditionals

The elif ladder handled several outcomes for one single decision. Nested conditionals cover a genuinely different situation, where a second decision only makes sense once a first, outer decision has already been made, an if statement placed directly inside another one.

You actually previewed this briefly back in Module 1's indentation topic. This topic covers it properly, including when nesting genuinely helps and when it can make code harder to follow than necessary.

![Nested Conditionals, an if statement inside another if, for a decision that depends on an earlier one](images/python-nested-conditionals/1786098181844-627935732.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A movie ticket booking system first needed to check if a customer was old enough to watch a specific film rated for mature audiences, and only if they were old enough, needed to then check whether they had a valid payment method. The second check, about payment, genuinely only makes sense once the first check, about age, has already passed, exactly the layered structure a nested if statement naturally expresses.

### 1.2 The business problem

> **The business problem**
>
> Some decisions genuinely only make sense after an earlier, different decision has already been confirmed, and checking both as one single, combined condition can hide that natural dependency and produce confusing logic.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> Nested conditionals let you place a more specific decision genuinely inside a broader one, exactly the age-then-payment check in this topic's movie booking example, reflecting a real dependency between the two checks.

---

## 2. Core Concepts

### 2.1 An if statement inside another if block

A nested conditional is simply an if, or if-else, statement written inside the indented block of another if statement, indented one further level, exactly Module 1's nested indentation preview.

### 2.2 The inner condition only runs if the outer one is true

Python only even reaches the inner if statement if the outer condition was genuinely true first, exactly the age-then-payment dependency in this topic's real-life example.

### 2.3 Nesting can go several levels deep

You can nest conditionals several levels deep if genuinely needed, though each additional level makes the code progressively harder to read, worth watching carefully.

### 2.4 When and could replace nesting

Some nested conditionals, especially simple ones, can be flattened into a single condition using and, from Module 3, often producing genuinely more readable code.

| Approach | Best Fit |
|---|---|
| Nested if | The inner decision genuinely depends on the outer one |
| Combined condition with and | Both conditions are simple and always checked together |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, writing a nested conditional**
>
> Write the outer if statement checking the first, broader condition.Indent one further level, and write the inner if statement inside it.The inner condition is only checked at all if the outer one was true.Consider whether and could flatten this into one simpler condition instead.

![The outer condition true, entering the outer block, the inner condition checked, a more specific decision made](images/python-nested-conditionals/1786098183840-674347172.png)

---

## 4. Architecture & System Design

### 4.1 Reflecting genuine real-world dependencies

Nested conditionals genuinely shine when a real business process itself has natural stages, exactly this topic's age-check-then-payment-check flow, where the code's structure mirrors the actual real-world dependency.

---

## 5. Examples

### 5.1 A simple example

A nested if checking whether a number is positive, then whether it is also even.

### 5.2 A slightly bigger example

The movie ticket booking example from this topic's real-life example, with both checks nested.

### 5.3 A real-world production example

> **Real-world production example**
>
> A loan approval system first checks whether an applicant meets a basic minimum credit score, and only for applicants who pass that first check, proceeds to a more detailed nested evaluation of their income and existing debt, exactly this topic's layered structure, avoiding wasted work evaluating applicants who would never qualify at all.

---

## 6. Code Implementation

Here is the movie ticket booking example from this topic, worked out fully in code.

```python
age = 20
movie_rating = "R"
has_valid_payment = True

if movie_rating == "R" and age < 18:
    print("Sorry, you must be 18 or older to watch this movie")
else:
    print("Age requirement met")
    if has_valid_payment:
        print("Payment confirmed, ticket booked successfully!")
    else:
        print("Please provide a valid payment method")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, nested conditionals use nothing beyond core built-in Python syntax.
- Logical operators, from Module 3, often a genuinely cleaner alternative to shallow nesting.
- Functions, covered in Module 7, which can help break deeply nested logic into smaller, clearer pieces.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Clearly reflects a genuine dependency between two decisions, exactly this topic's age-then-payment example.
- Avoids unnecessary work checking a second condition when the first one already failed.
- Structures code in a way that mirrors how a real, multi-stage process actually works.

### 8.2 Limitations

- Deep nesting, several levels down, becomes genuinely hard to read and follow.
- Some nested conditionals could be flattened with and for genuinely simpler, equally correct code.

### 8.3 Alternatives to consider

For two conditions that are always checked together with no genuine dependency between them, combining them directly with and, from Module 3, is often clearer than nesting.

---

## 9. Best Practices

- Nest conditionals only when there is a genuine dependency between the outer and inner decision.
- Avoid nesting more than two or three levels deep, restructuring or using functions, from Module 7, once it grows further.
- Consider flattening a shallow nested if into one combined condition using and where it genuinely simplifies the code.

---

## 10. Real Company Usage

Financial institutions use nested conditionals extensively for multi-stage eligibility checks, exactly this topic's loan approval example, avoiding wasted evaluation on applicants who fail an earlier, cheaper check.

E-commerce checkout flows commonly nest conditionals for address validation followed by payment validation, mirroring the real, sequential steps of an actual checkout process.

Content platforms with age-restricted material, exactly this topic's movie example, rely on nested conditionals to enforce real, layered access rules correctly.

---

## 11. Hands-on Project

Let us build a small program simulating a job application screening process, using nested conditionals to reflect a genuine multi-stage evaluation.

```python
years_experience = 4
has_relevant_degree = True
passed_technical_test = True

if years_experience >= 2:
    print("Stage 1 passed: sufficient experience")
    if has_relevant_degree:
        print("Stage 2 passed: relevant degree confirmed")
        if passed_technical_test:
            print("Stage 3 passed: technical test cleared")
            print("Final result: Candidate moves to interview round")
        else:
            print("Final result: Candidate did not pass the technical test")
    else:
        print("Final result: Candidate lacks the required degree")
else:
    print("Final result: Candidate does not meet minimum experience requirement")
```

Run this program and try changing any single variable to False or a lower value, watching how the nested structure correctly stops the evaluation at exactly the stage that fails, exactly the layered, dependency-aware decision-making this topic's nested conditionals are genuinely built for.

---

## 12. Production Tips & Debugging

- Watch nesting depth carefully, more than three levels deep is usually a genuine sign the logic should be restructured.
- Consider extracting a deeply nested block into its own function, covered in Module 7, for genuinely clearer code.
- Print which branch was reached while debugging a nested conditional that is not behaving as expected.

> **Common mistake**
>
> Nesting conditionals unnecessarily when the two checks have no real dependency between them, like nesting if is_weekday: then if is_morning:, when if is_weekday and is_morning: expresses the exact same logic in a single, genuinely simpler line.

---

## 13. Summary

Nested conditionals let you place a more specific decision genuinely inside a broader one, exactly the age-then-payment check in this topic's movie booking example, reflecting a real dependency between the two checks.

- The inner condition is only ever reached if the outer one was true first.
- Deep nesting hurts readability, consider and or a function, from Module 7, once it grows complex.
- The next topic covers the ternary conditional expression, a compact, one-line way to write a simple if-else specifically for assigning a value.
