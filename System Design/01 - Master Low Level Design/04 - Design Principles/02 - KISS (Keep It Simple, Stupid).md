# KISS (Keep It Simple, Stupid)

*Master Low Level Design › Design Principles*

Source: https://algorithmxlr8.io/lld/kiss

**Have you ever read code and thought what is even happening here?**

Too many layers. Too many clever tricks. Too much going on for no reason. You spend more time figuring out what the code does than actually fixing it.

This is the problem the **KISS Principle** was born to solve.

KISS stands for **"Keep It Simple, Stupid."**

The idea is straightforward. Simple code is better code. Not because it is easy to write, but because it is easy to read, easy to fix, and easy to trust. Complexity does not make you a better developer. It just makes everyone's life harder, including your own.

The chapters ahead will show you how complexity sneaks in and how to stop it.

---

## 1. What Is the KISS Principle?

The KISS principle did not start in software. It came from the **U.S. Navy in the 1960s.** Engineers noticed one thing: the more complicated a system was, the harder it was to fix when something went wrong. So they made a rule. Keep it simple.

Software engineers took that same idea and applied it to code.

It comes down to three things:

**Easy to read.** Someone else opens your code and understands it immediately. No confusion. No hunting around.

**Easy to understand.** The logic is clear and straight. No hidden tricks. No surprises hiding in the middle of a function.

**Easy to change.** When something needs updating, you change it confidently without worrying about breaking everything else.

Simple code has fewer bugs. Fewer bugs means less time fixing and more time building.

Complexity is not intelligence. **Clarity is.**

****

---

## 2. The Snowball Effect of Complexity

Complexity is never planned. Nobody sits down and thinks *"let me make this as confusing as possible."* It happens slowly, quietly, one small shortcut at a time.

Here is how it always goes:

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245770623-ac6114f5.png

Until one day someone opens that file, stares at it in silence, and says the four words every engineering team dreads:

**"We need to rewrite this."**

That rewrite takes weeks. The team falls behind. Deadlines get missed. All because of small shortcuts that felt harmless at the time.

The KISS principle is not just a coding tip. It is your defense against this cycle ever starting in the first place. **Simple code stays simple. Complex code only gets worse.**

****

---

## 3. Example: The Age Checker

Let's say you are building a simple feature for a mobile app. It checks if a user is old enough to create an account. Minimum age is 18. That is it.

A junior developer decides to make it "scalable" by designing a full policy-based framework. They create an interface, implement a separate class for the age rule, and wire it all together through a validator that accepts a policy object.

Here is what that over-engineered solution looks like:

#### Without KISS

**javascript**

```javascript
interface AgePolicy {
    boolean isAllowed(int age);
}

class MinimumAgePolicy implements AgePolicy {
    private int minimumAge;

    public MinimumAgePolicy(int minimumAge) {
        this.minimumAge = minimumAge;
    }

    public boolean isAllowed(int age) {
        return age >= minimumAge;
    }
}

class AgeValidator {
    private AgePolicy policy;

    public AgeValidator(AgePolicy policy) {
        this.policy = policy;
    }

    public boolean validate(int age) {
        return policy.isAllowed(age);
    }
}
```

**python**

```python
class AgePolicy:
    # Interface: every age policy must implement is_allowed
    def is_allowed(self, age):
        raise NotImplementedError


class MinimumAgePolicy(AgePolicy):
    def __init__(self, minimum_age):
        self.minimum_age = minimum_age

    def is_allowed(self, age):
        return age >= self.minimum_age


class AgeValidator:
    def __init__(self, policy):
        self.policy = policy

    def validate(self, age):
        return self.policy.is_allowed(age)


if __name__ == "__main__":
    validator = AgeValidator(MinimumAgePolicy(18))
    print(str(validator.validate(20)).lower())  # True
    print(str(validator.validate(15)).lower())  # False
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        AgeValidator validator = new AgeValidator(new MinimumAgePolicy(18));
        System.out.println(validator.validate(20)); // true
        System.out.println(validator.validate(15)); // false
    }
}

interface AgePolicy {
    boolean isAllowed(int age);
}

class MinimumAgePolicy implements AgePolicy {
    private int minimumAge;

    public MinimumAgePolicy(int minimumAge) {
        this.minimumAge = minimumAge;
    }

    public boolean isAllowed(int age) {
        return age >= minimumAge;
    }
}

class AgeValidator {
    private AgePolicy policy;

    public AgeValidator(AgePolicy policy) {
        this.policy = policy;
    }

    public boolean validate(int age) {
        return policy.isAllowed(age);
    }
}
```

**cpp**

```cpp
#include <iostream>

class AgePolicy {
public:
    virtual bool is_allowed(int age) const = 0;
    virtual ~AgePolicy() = default;
};

class MinimumAgePolicy : public AgePolicy {
private:
    int minimum_age;

public:
    explicit MinimumAgePolicy(int minimum_age) : minimum_age(minimum_age) {}

    bool is_allowed(int age) const override {
        return age >= minimum_age;
    }
};

class AgeValidator {
private:
    AgePolicy* policy;

public:
    explicit AgeValidator(AgePolicy* policy) : policy(policy) {}

    bool validate(int age) const {
        return policy->is_allowed(age);
    }
};

int main() {
    MinimumAgePolicy minimumAgePolicy(18);
    AgeValidator validator(&minimumAgePolicy);
    std::cout << std::boolalpha << validator.validate(20) << std::endl; // true
    std::cout << std::boolalpha << validator.validate(15) << std::endl; // false
    return 0;
}
```

**csharp**

```csharp
using System;

interface IAgePolicy
{
    bool IsAllowed(int age);
}

class MinimumAgePolicy : IAgePolicy
{
    private int minimumAge;

    public MinimumAgePolicy(int minimumAge)
    {
        this.minimumAge = minimumAge;
    }

    public bool IsAllowed(int age)
    {
        return age >= minimumAge;
    }
}

class AgeValidator
{
    private IAgePolicy policy;

    public AgeValidator(IAgePolicy policy)
    {
        this.policy = policy;
    }

    public bool Validate(int age)
    {
        return policy.IsAllowed(age);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        AgeValidator validator = new AgeValidator(new MinimumAgePolicy(18));
        Console.WriteLine(validator.Validate(20) ? "true" : "false");
        Console.WriteLine(validator.Validate(15) ? "true" : "false");
    }
}
```

**go**

```go
package main

import "fmt"

type AgePolicy interface {
	IsAllowed(age int) bool
}

type MinimumAgePolicy struct {
	minimumAge int
}

func NewMinimumAgePolicy(minimumAge int) *MinimumAgePolicy {
	return &MinimumAgePolicy{minimumAge: minimumAge}
}

func (p *MinimumAgePolicy) IsAllowed(age int) bool {
	return age >= p.minimumAge
}

type AgeValidator struct {
	policy AgePolicy
}

func NewAgeValidator(policy AgePolicy) *AgeValidator {
	return &AgeValidator{policy: policy}
}

func (v *AgeValidator) Validate(age int) bool {
	return v.policy.IsAllowed(age)
}

func main() {
	validator := NewAgeValidator(NewMinimumAgePolicy(18))
	fmt.Println(validator.Validate(20))
	fmt.Println(validator.Validate(15))
}

```

##### To use it:

**javascript**

```javascript
AgeValidator validator = new AgeValidator(new MinimumAgePolicy(18));
System.out.println(validator.validate(20)); // true
```

**python**

```python
class MinimumAgePolicy:
    def __init__(self, minimum_age):
        self.minimum_age = minimum_age

    def is_allowed(self, age):
        return age >= self.minimum_age


class AgeValidator:
    def __init__(self, policy):
        self.policy = policy

    def validate(self, age):
        return self.policy.is_allowed(age)


if __name__ == "__main__":
    validator = AgeValidator(MinimumAgePolicy(18))
    print(str(validator.validate(20)).lower())  # True
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        AgeValidator validator = new AgeValidator(new MinimumAgePolicy(18));
        System.out.println(validator.validate(20)); // true
    }
}

class MinimumAgePolicy {
    private int minimumAge;

    public MinimumAgePolicy(int minimumAge) {
        this.minimumAge = minimumAge;
    }

    public boolean isAllowed(int age) {
        return age >= minimumAge;
    }
}

class AgeValidator {
    private MinimumAgePolicy policy;

    public AgeValidator(MinimumAgePolicy policy) {
        this.policy = policy;
    }

    public boolean validate(int age) {
        return policy.isAllowed(age);
    }
}
```

**cpp**

```cpp
#include <iostream>

class MinimumAgePolicy {
private:
    int minimum_age;

public:
    explicit MinimumAgePolicy(int minimum_age) : minimum_age(minimum_age) {}

    bool is_allowed(int age) const {
        return age >= minimum_age;
    }
};

class AgeValidator {
private:
    MinimumAgePolicy policy;

public:
    explicit AgeValidator(MinimumAgePolicy policy) : policy(policy) {}

    bool validate(int age) const {
        return policy.is_allowed(age);
    }
};

int main() {
    AgeValidator validator(MinimumAgePolicy(18));
    std::cout << std::boolalpha << validator.validate(20) << std::endl; // true
    return 0;
}
```

**csharp**

```csharp
using System;

class MinimumAgePolicy
{
    private int minimumAge;

    public MinimumAgePolicy(int minimumAge)
    {
        this.minimumAge = minimumAge;
    }

    public bool IsAllowed(int age)
    {
        return age >= minimumAge;
    }
}

class AgeValidator
{
    private MinimumAgePolicy policy;

    public AgeValidator(MinimumAgePolicy policy)
    {
        this.policy = policy;
    }

    public bool Validate(int age)
    {
        return policy.IsAllowed(age);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        AgeValidator validator = new AgeValidator(new MinimumAgePolicy(18));
        Console.WriteLine(validator.Validate(20) ? "true" : "false");
    }
}
```

**go**

```go
package main

import "fmt"

type MinimumAgePolicy struct {
	minimumAge int
}

func NewMinimumAgePolicy(minimumAge int) *MinimumAgePolicy {
	return &MinimumAgePolicy{minimumAge: minimumAge}
}

func (p *MinimumAgePolicy) IsAllowed(age int) bool {
	return age >= p.minimumAge
}

type AgeValidator struct {
	policy *MinimumAgePolicy
}

func NewAgeValidator(policy *MinimumAgePolicy) *AgeValidator {
	return &AgeValidator{policy: policy}
}

func (v *AgeValidator) Validate(age int) bool {
	return v.policy.IsAllowed(age)
}

func main() {
	validator := NewAgeValidator(NewMinimumAgePolicy(18))
	fmt.Println(validator.Validate(20))
}

```

One interface. Two classes. Three methods. Just to check if a number is greater than 18. This is a classic violation of the **KISS principle.**

#### With KISS

**javascript**

```javascript
public boolean isEligible(int age) {
    return age >= 18;
}
```

**python**

```python
def is_eligible(age):
    return age >= 18


if __name__ == "__main__":
    print(str(is_eligible(20)).lower())  # True
    print(str(is_eligible(15)).lower())  # False
```

**java**

```java
public class Main {
    static boolean isEligible(int age) {
        return age >= 18;
    }

    public static void main(String[] args) {
        System.out.println(isEligible(20)); // true
        System.out.println(isEligible(15)); // false
    }
}
```

**cpp**

```cpp
#include <iostream>

bool is_eligible(int age) {
    return age >= 18;
}

int main() {
    std::cout << std::boolalpha << is_eligible(20) << std::endl; // true
    std::cout << std::boolalpha << is_eligible(15) << std::endl; // false
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    static bool IsEligible(int age)
    {
        return age >= 18;
    }

    public static void Main(string[] args)
    {
        Console.WriteLine(IsEligible(20) ? "true" : "false");
        Console.WriteLine(IsEligible(15) ? "true" : "false");
    }
}
```

**go**

```go
package main

import "fmt"

func isEligible(age int) bool {
	return age >= 18
}

func main() {
	fmt.Println(isEligible(20))
	fmt.Println(isEligible(15))
}

```

##### To use it:

**javascript**

```javascript
System.out.println(isEligible(20)); // true
```

**python**

```python
def is_eligible(age):
    return age >= 18


if __name__ == "__main__":
    print(str(is_eligible(20)).lower())  # True
```

**java**

```java
public class Main {
    static boolean isEligible(int age) {
        return age >= 18;
    }

    public static void main(String[] args) {
        System.out.println(isEligible(20)); // true
    }
}
```

**cpp**

```cpp
#include <iostream>

bool is_eligible(int age) {
    return age >= 18;
}

int main() {
    std::cout << std::boolalpha << is_eligible(20) << std::endl; // true
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    static bool IsEligible(int age)
    {
        return age >= 18;
    }

    public static void Main(string[] args)
    {
        Console.WriteLine(IsEligible(20) ? "true" : "false");
    }
}
```

**go**

```go
package main

import "fmt"

func isEligible(age int) bool {
	return age >= 18
}

func main() {
	fmt.Println(isEligible(20))
}

```

One function. One line. Any developer can read this in two seconds and move on.

---

The over-engineered version is not more professional. It is just harder to read, harder to maintain, and harder to explain. **Solve the problem. Keep it simple. Stop there.**

****

---

## 4. Why Complexity Is Your Worst Enemy

Unnecessary complexity does not just make code ugly. It makes everything harder.

**1. Nobody Can Read It**

When a developer has to trace through four classes just to understand one simple feature, that is a problem. Every extra layer you add is extra time wasted by everyone who comes after you.

**2. Bugs Have More Places to Hide**

A one line function has one place for a bug. A six class framework has hundreds. Less code means fewer hiding spots.

**3. New Developers Struggle**

Complex code turns onboarding into an archaeology project. Simple code lets new people contribute from day one.

**4. Debugging Takes Forever**

In simple code you find the bug and fix it. In complex code you chase it through layer after layer wondering where it even came from.

---

## 5. Making It Harder Than It Is

Stop and rethink your code if you notice any of these:

1. You created an interface but only have one class using it
2. You added a layer of code "just in case" it is needed someday
3. A new developer needs to open five files just to understand one feature
4. Your function does so many things it is impossible to name it properly
5. You used a complex pattern where a simple if statement would have worked

If any of these sound familiar, ask yourself one question: *"Is there a simpler way?"* There usually is.

---

## 6. How to Keep It Simple

**1. Write for the Next Developer** You will not always be around to explain your code. Write it so clearly that a stranger can understand it without asking a single question.

**2. Do Not Abstract Too Early** Build what you need today. Do not build what you might need someday. Abstractions should come from real problems, not imaginary ones.

**3. One Function, One Job** If you cannot describe your function in one sentence without using the word "and", it is doing too much. Split it up.

**4. Use Simple Tools** A basic loop, a simple list, a straightforward condition. Reach for the simplest tool that solves the problem. Clever is not always better.

**5. Flat Is Better Than Deep** Deep inheritance chains are hard to follow and even harder to change. Keep your structure shallow and your dependencies obvious.

---

## 7. When Not to Simplify

KISS is not a excuse to cut corners. Sometimes complexity exists for a good reason, and removing it causes more harm than good.

---

**Safety Comes First**

A banking app needs validation, error handling, and transaction logs. A medical system needs checks upon checks. Stripping these out in the name of simplicity is not clean code. It is dangerous code.

Do not ask *"how do I make this simpler?"* Ask *"how simple can this be without breaking something important?"*

---

**Duplication Is Not Simplicity**

Copying the same logic into five different places feels simple in the moment. But when that rule changes, you have five places to fix. A small shared helper function is far simpler in the long run than scattered copies of the same code.

KISS and DRY work together. Simple code should also be non-repetitive.

---

**Know Your Team**

Simple is not the same for everyone. A design pattern that confuses a junior developer might be second nature to a senior one. If your entire team knows and uses a framework, using it is the simple choice, even if it adds a layer.

Simplicity is always relative to the people reading the code.
