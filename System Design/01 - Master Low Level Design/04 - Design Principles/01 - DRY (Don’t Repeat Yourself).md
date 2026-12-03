# DRY (Don’t Repeat Yourself)

*Master Low Level Design › Design Principles*

Source: https://algorithmxlr8.io/lld/dry

**Ever copied and pasted code from one file to another?**

It feels like a shortcut. But the moment that logic needs to change, you have to find every single copy and update them all. Miss one, and you have a bug.

That is the problem the **DRY Principle** solves.

DRY means **"Don't Repeat Yourself."** Every piece of logic should exist in one place only. Not two, not three, just one.

When code lives in one place, you fix it once, update it once, and test it once. That is what makes code easy to maintain.

The rest of this chapter shows you how.

---

## 1. What Is the DRY Principle?

*"Every piece of knowledge must have a single, unambiguous, authoritative representation within a system."* The Pragmatic Programmer

The DRY principle says that each piece of knowledge should live in exactly one place. When you need it somewhere else, you reference that single source instead of creating another copy.

Notice the quote says **"knowledge"**, not "code." This is an important distinction. DRY is not just about avoiding duplicate lines. It applies to:

- **Business rules:** If "orders above $100 get free shipping" is a rule, it should be defined once, not checked in the checkout, the cart, and the invoice with slightly different conditions.
- **Configuration:** Database URLs, API keys, and timeout values should live in one config file, not scattered across multiple classes.
- **Data models:** If a `Product` has a `price` and `stock`, that structure should be defined once, not redefined in every module that uses it.
- **Documentation:** If your API describes a field as "Unix timestamp format," that definition should come from one source, not be manually repeated across three different doc pages.
- **Tests:** Shared setup logic like creating a test order or seeding a database should be extracted into helpers, not copy-pasted across every test file.

Whenever the same concept appears in more than one place, you create redundancy. And redundancy makes your system harder to change and easier to break.

---

## 2. The Rule of Three

Before you rush to extract every repeated piece of code into a shared utility, there is an important guideline to keep in mind: the **Rule of Three.**

The idea is simple. Wait until you see the same pattern **three times** before extracting it. Two occurrences might just be a coincidence. Those two pieces of code may look similar today but could evolve in completely different directions tomorrow as their features grow apart. Three occurrences, though, that is a pattern.

At that point, you have strong evidence that the duplication represents **genuine shared knowledge**, and pulling it into a single location is the right call.

Think of it like this. The first time you write something, you just write it. The second time you see something similar, you notice it but hold off. The third time, you stop and extract it. That rhythm keeps you from over-engineering early while still protecting you from the long-term pain of true repetition.

- **Once:** Just write it. No action needed.
- **Twice:** Take note. It might be a coincidence.
- **Three times:** Extract it. You have found real shared knowledge.

The Rule of Three is not about being lazy or sloppy. It is about being **deliberate.** Premature abstraction can be just as painful as duplication. Wait for the pattern to prove itself before you act on it.

---

Imagine you are building a library management system with three modules:**registration, borrowing, and fines.**Each module checks whether a member is old enough to register, which is 16 or above.

**javascript**

```javascript
// In RegistrationService.java
public boolean isEligible(int age) {
    return age >= 16;
}

// In BorrowingService.java
public boolean isEligible(int age) {
    return age >= 16;
}

// In FineService.java
public boolean isEligible(int age) {
    return age >= 16;
}
```

**python**

```python
# In registration_service.py
class RegistrationService:
    def is_eligible(self, age):
        return age >= 16


# In borrowing_service.py
class BorrowingService:
    def is_eligible(self, age):
        return age >= 16


# In fine_service.py
class FineService:
    def is_eligible(self, age):
        return age >= 16


if __name__ == "__main__":
    registration = RegistrationService()
    borrowing = BorrowingService()
    fine = FineService()

    age = 17
    print(str(registration.is_eligible(age)).lower())  # true
    print(str(borrowing.is_eligible(age)).lower())     # true
    print(str(fine.is_eligible(age)).lower())          # true
    # Same rule duplicated three times: change one, forget the others, and they silently disagree.
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        RegistrationService registration = new RegistrationService();
        BorrowingService borrowing = new BorrowingService();
        FineService fine = new FineService();

        int age = 17;
        System.out.println(registration.isEligible(age)); // true
        System.out.println(borrowing.isEligible(age));     // true
        System.out.println(fine.isEligible(age));           // true
        // Same rule duplicated three times: change one, forget the others, and they silently disagree.
    }
}

// In RegistrationService.java
class RegistrationService {
    public boolean isEligible(int age) {
        return age >= 16;
    }
}

// In BorrowingService.java
class BorrowingService {
    public boolean isEligible(int age) {
        return age >= 16;
    }
}

// In FineService.java
class FineService {
    public boolean isEligible(int age) {
        return age >= 16;
    }
}
```

**cpp**

```cpp
#include <iostream>

// In registration_service.h
class RegistrationService {
public:
    bool is_eligible(int age) const {
        return age >= 16;
    }
};

// In borrowing_service.h
class BorrowingService {
public:
    bool is_eligible(int age) const {
        return age >= 16;
    }
};

// In fine_service.h
class FineService {
public:
    bool is_eligible(int age) const {
        return age >= 16;
    }
};

int main() {
    RegistrationService registration;
    BorrowingService borrowing;
    FineService fine;

    int age = 17;
    std::cout << std::boolalpha << registration.is_eligible(age) << std::endl; // true
    std::cout << std::boolalpha << borrowing.is_eligible(age) << std::endl;     // true
    std::cout << std::boolalpha << fine.is_eligible(age) << std::endl;         // true
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        RegistrationService registration = new RegistrationService();
        BorrowingService borrowing = new BorrowingService();
        FineService fine = new FineService();

        int age = 17;
        Console.WriteLine(registration.IsEligible(age).ToString().ToLower());
        Console.WriteLine(borrowing.IsEligible(age).ToString().ToLower());
        Console.WriteLine(fine.IsEligible(age).ToString().ToLower());
    }
}

class RegistrationService
{
    public bool IsEligible(int age)
    {
        return age >= 16;
    }
}

class BorrowingService
{
    public bool IsEligible(int age)
    {
        return age >= 16;
    }
}

class FineService
{
    public bool IsEligible(int age)
    {
        return age >= 16;
    }
}
```

**go**

```go
package main

import "fmt"

type RegistrationService struct{}

func (s RegistrationService) IsEligible(age int) bool {
	return age >= 16
}

type BorrowingService struct{}

func (s BorrowingService) IsEligible(age int) bool {
	return age >= 16
}

type FineService struct{}

func (s FineService) IsEligible(age int) bool {
	return age >= 16
}

func main() {
	registration := RegistrationService{}
	borrowing := BorrowingService{}
	fine := FineService{}

	age := 17
	fmt.Println(registration.IsEligible(age))
	fmt.Println(borrowing.IsEligible(age))
	fmt.Println(fine.IsEligible(age))
}
```

Now the library changes its policy. The minimum age is now **18.** You have to go into every single module and update the number. Miss one, and a 17 year old can still borrow books but cannot register. Or they can register but cannot be charged a fine.

Three modules. Three copies. Three chances to make a mistake.

This is the real danger of duplication. It is not just extra typing. It is a system that can **silently contradict itself.** One part says yes, another says no, and nobody knows which one is right.

The fix is simple. Write the rule once, and let every module refer to that one place. Change it once, and the whole system stays consistent.

---

## 3. Why Repetition Is a Problem

Copying code feels harmless in the moment. But as your project grows, that decision quietly becomes a liability. Here is why.

##### 1. One Change Becomes Many

When logic lives in multiple places, a single update turns into a treasure hunt. You have to track down every copy, remember where you pasted it, and hope you do not miss one. In a large codebase with many contributors, you will miss one. And that missed copy will cause a bug at the worst possible time.

##### 2. Copies Drift Apart

Two pieces of code that look identical today will not stay that way. One developer improves one copy but forgets the other. Now you have two versions of the same rule behaving differently. Your system starts contradicting itself, and nobody knows which version is correct.

##### 3. Reading Code Becomes Harder

When the same logic is scattered across dozens of files, it is difficult to tell what is unique and what is repeated. New developers waste time reading the same block over and over trying to figure out if there is a difference. There usually is not. It is just noise.

##### 4. Testing the Same Thing Twice

Duplicated logic needs duplicated tests. Every copy needs its own test cases covering the same behavior. When the rule changes, every test file needs updating too. In reality, developers update one or two and move on. The rest quietly become outdated and give you false confidence.

Repetition does not just make code messy. It makes it **untrustworthy.**

## 4. Copy-Paste Is a Red Flag

The moment you paste code you already wrote somewhere else, stop and ask yourself one question:

***If this logic changes, how many places will I have to update?***

If the answer is more than one, you are not saving time. You are borrowing it. And you will pay it back later, with interest, in the form of bugs, confusion, and late night debugging sessions.

Copy-paste is not always wrong. But it is always a warning sign worth paying attention to.

---

## 5. Applying DRY

Let us go back to the library example and fix it properly.

##### Step 1: Create a Utility Class

Instead of repeating the age check everywhere, we pull it into one dedicated class.

**javascript**

```javascript
public class MemberEligibility {
    public static boolean isEligible(int age) {
        return age >= 18;
    }
}
```

**python**

```python
class MemberEligibility:
    @staticmethod
    def is_eligible(age):
        return age >= 18


if __name__ == "__main__":
    print(str(MemberEligibility.is_eligible(20)).lower())  # true
    print(str(MemberEligibility.is_eligible(15)).lower())  # false
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println(MemberEligibility.isEligible(20)); // true
        System.out.println(MemberEligibility.isEligible(15)); // false
    }
}

class MemberEligibility {
    public static boolean isEligible(int age) {
        return age >= 18;
    }
}
```

**cpp**

```cpp
#include <iostream>

class MemberEligibility {
public:
    static bool is_eligible(int age) {
        return age >= 18;
    }
};

int main() {
    std::cout << std::boolalpha << MemberEligibility::is_eligible(20) << std::endl; // true
    std::cout << std::boolalpha << MemberEligibility::is_eligible(15) << std::endl; // false
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Console.WriteLine(MemberEligibility.IsEligible(20).ToString().ToLower());
        Console.WriteLine(MemberEligibility.IsEligible(15).ToString().ToLower());
    }
}

static class MemberEligibility
{
    public static bool IsEligible(int age)
    {
        return age >= 18;
    }
}
```

**go**

```go
package main

import "fmt"

type MemberEligibility struct{}

func (MemberEligibility) IsEligible(age int) bool {
	return age >= 18
}

func main() {
	fmt.Println(MemberEligibility{}.IsEligible(20))
	fmt.Println(MemberEligibility{}.IsEligible(15))
}
```

##### Step 2: Use It Across Modules

Every module now calls this one class instead of checking the age on its own.

**javascript**

```javascript
// In RegistrationService.java
if (MemberEligibility.isEligible(member.getAge())) {
    // Proceed with registration
}

// In BorrowingService.java
if (MemberEligibility.isEligible(member.getAge())) {
    // Proceed with borrowing
}

// In FineService.java
if (MemberEligibility.isEligible(member.getAge())) {
    // Proceed with applying fine
}
```

**python**

```python
class MemberEligibility:
    @staticmethod
    def is_eligible(age):
        return age >= 18


class Member:
    def __init__(self, age):
        self.age = age

    def get_age(self):
        return self.age


class RegistrationService:
    def register(self, member):
        # In registration_service.py
        if MemberEligibility.is_eligible(member.get_age()):
            print("Proceed with registration")


class BorrowingService:
    def borrow(self, member):
        # In borrowing_service.py
        if MemberEligibility.is_eligible(member.get_age()):
            print("Proceed with borrowing")


class FineService:
    def apply_fine(self, member):
        # In fine_service.py
        if MemberEligibility.is_eligible(member.get_age()):
            print("Proceed with applying fine")


if __name__ == "__main__":
    member = Member(20)

    RegistrationService().register(member)
    BorrowingService().borrow(member)
    FineService().apply_fine(member)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Member member = new Member(20);

        new RegistrationService().register(member);
        new BorrowingService().borrow(member);
        new FineService().applyFine(member);
    }
}

class MemberEligibility {
    public static boolean isEligible(int age) {
        return age >= 18;
    }
}

class Member {
    private int age;

    public Member(int age) {
        this.age = age;
    }

    public int getAge() {
        return age;
    }
}

class RegistrationService {
    public void register(Member member) {
        // In RegistrationService.java
        if (MemberEligibility.isEligible(member.getAge())) {
            System.out.println("Proceed with registration");
        }
    }
}

class BorrowingService {
    public void borrow(Member member) {
        // In BorrowingService.java
        if (MemberEligibility.isEligible(member.getAge())) {
            System.out.println("Proceed with borrowing");
        }
    }
}

class FineService {
    public void applyFine(Member member) {
        // In FineService.java
        if (MemberEligibility.isEligible(member.getAge())) {
            System.out.println("Proceed with applying fine");
        }
    }
}
```

**cpp**

```cpp
#include <iostream>

class MemberEligibility {
public:
    static bool is_eligible(int age) {
        return age >= 18;
    }
};

class Member {
private:
    int age;

public:
    explicit Member(int age) : age(age) {}

    int get_age() const {
        return age;
    }
};

class RegistrationService {
public:
    void register_member(const Member& member) {
        // In registration_service.h
        if (MemberEligibility::is_eligible(member.get_age())) {
            std::cout << "Proceed with registration" << std::endl;
        }
    }
};

class BorrowingService {
public:
    void borrow(const Member& member) {
        // In borrowing_service.h
        if (MemberEligibility::is_eligible(member.get_age())) {
            std::cout << "Proceed with borrowing" << std::endl;
        }
    }
};

class FineService {
public:
    void apply_fine(const Member& member) {
        // In fine_service.h
        if (MemberEligibility::is_eligible(member.get_age())) {
            std::cout << "Proceed with applying fine" << std::endl;
        }
    }
};

int main() {
    Member member(20);

    RegistrationService().register_member(member);
    BorrowingService().borrow(member);
    FineService().apply_fine(member);
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Member member = new Member(20);

        new RegistrationService().Register(member);
        new BorrowingService().Borrow(member);
        new FineService().ApplyFine(member);
    }
}

static class MemberEligibility
{
    public static bool IsEligible(int age)
    {
        return age >= 18;
    }
}

class Member
{
    private int age;

    public Member(int age)
    {
        this.age = age;
    }

    public int GetAge()
    {
        return age;
    }
}

class RegistrationService
{
    public void Register(Member member)
    {
        if (MemberEligibility.IsEligible(member.GetAge()))
        {
            Console.WriteLine("Proceed with registration");
        }
    }
}

class BorrowingService
{
    public void Borrow(Member member)
    {
        if (MemberEligibility.IsEligible(member.GetAge()))
        {
            Console.WriteLine("Proceed with borrowing");
        }
    }
}

class FineService
{
    public void ApplyFine(Member member)
    {
        if (MemberEligibility.IsEligible(member.GetAge()))
        {
            Console.WriteLine("Proceed with applying fine");
        }
    }
}
```

**go**

```go
package main

import "fmt"

type MemberEligibility struct{}

func (MemberEligibility) IsEligible(age int) bool {
	return age >= 18
}

type Member struct {
	age int
}

func NewMember(age int) *Member {
	return &Member{age: age}
}

func (m *Member) GetAge() int {
	return m.age
}

type RegistrationService struct{}

func (s RegistrationService) Register(member *Member) {
	if (MemberEligibility{}).IsEligible(member.GetAge()) {
		fmt.Println("Proceed with registration")
	}
}

type BorrowingService struct{}

func (s BorrowingService) Borrow(member *Member) {
	if (MemberEligibility{}).IsEligible(member.GetAge()) {
		fmt.Println("Proceed with borrowing")
	}
}

type FineService struct{}

func (s FineService) ApplyFine(member *Member) {
	if (MemberEligibility{}).IsEligible(member.GetAge()) {
		fmt.Println("Proceed with applying fine")
	}
}

func main() {
	member := NewMember(20)

	RegistrationService{}.Register(member)
	BorrowingService{}.Borrow(member)
	FineService{}.ApplyFine(member)
}
```

The age rule now lives in exactly one place. Tomorrow if the library decides to change the minimum age to 21, you update a single number in `MemberEligibility` and every module in the system reflects that change instantly.

One class. One rule. Zero confusion.

---

## 6. When It Is Okay to Repeat

DRY is powerful, but blindly following it can actually make your code worse. Sometimes repetition is the right choice.

---

##### Premature Abstractions Do More Harm Than Good

Imagine you see the same phone check written twice and immediately extract it into a shared class. Two weeks later, one module needs to validate landlines differently from mobile numbers. Now your abstraction is wrong for both, and untangling it is harder than if you had just left the duplication alone.

Wait for the pattern to prove itself. Write it twice, observe it, then decide.

*"Duplication is far cheaper than the wrong abstraction."* Sandi Metz

---

##### Similar Code Is Not Always the Same Knowledge

Two modules both check if a phone number is 10 digits. They look identical today. But one is checking member registration numbers and the other is checking emergency contact numbers. Same logic, completely different reasons.

**javascript**

```javascript
// In RegistrationService.java
if (phone.length() == 10) {
    // Register the member
}

// In EmergencyContactService.java
if (phone.length() == 10) {
    // Save emergency contact
}
```

**python**

```python
class RegistrationService:
    def register(self, phone):
        # In registration_service.py
        if len(phone) == 10:
            print("Register the member")


class EmergencyContactService:
    def save(self, phone):
        # In emergency_contact_service.py
        if len(phone) == 10:
            print("Save emergency contact")


if __name__ == "__main__":
    phone = "9876543210"

    RegistrationService().register(phone)
    EmergencyContactService().save(phone)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        String phone = "9876543210";

        new RegistrationService().register(phone);
        new EmergencyContactService().save(phone);
    }
}

class RegistrationService {
    public void register(String phone) {
        // In RegistrationService.java
        if (phone.length() == 10) {
            System.out.println("Register the member");
        }
    }
}

class EmergencyContactService {
    public void save(String phone) {
        // In EmergencyContactService.java
        if (phone.length() == 10) {
            System.out.println("Save emergency contact");
        }
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

class RegistrationService {
public:
    void register_member(const std::string& phone) {
        // In registration_service.h
        if (phone.length() == 10) {
            std::cout << "Register the member" << std::endl;
        }
    }
};

class EmergencyContactService {
public:
    void save(const std::string& phone) {
        // In emergency_contact_service.h
        if (phone.length() == 10) {
            std::cout << "Save emergency contact" << std::endl;
        }
    }
};

int main() {
    std::string phone = "9876543210";

    RegistrationService().register_member(phone);
    EmergencyContactService().save(phone);
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        string phone = "9876543210";

        new RegistrationService().Register(phone);
        new EmergencyContactService().Save(phone);
    }
}

class RegistrationService
{
    public void Register(string phone)
    {
        if (phone.Length == 10)
        {
            Console.WriteLine("Register the member");
        }
    }
}

class EmergencyContactService
{
    public void Save(string phone)
    {
        if (phone.Length == 10)
        {
            Console.WriteLine("Save emergency contact");
        }
    }
}
```

**go**

```go
package main

import "fmt"

type RegistrationService struct{}

func (s RegistrationService) Register(phone string) {
	if len(phone) == 10 {
		fmt.Println("Register the member")
	}
}

type EmergencyContactService struct{}

func (s EmergencyContactService) Save(phone string) {
	if len(phone) == 10 {
		fmt.Println("Save emergency contact")
	}
}

func main() {
	phone := "9876543210"

	RegistrationService{}.Register(phone)
	EmergencyContactService{}.Save(phone)
}
```

If you merge these and the registration rule changes to 11 digits, you accidentally break emergency contacts too. Here repetition is not a problem. It is protection.

---

##### Some Things Are Too Simple to Abstract

Not every repeated line deserves its own method. If two modules both write `age >= 18`, creating a whole utility class around it is not DRY. It is overengineering.

**javascript**

```javascript
// This is overengineering
if (EligibilityUtils.isAdult(member.getAge())) { }

// This is perfectly fine
if (member.getAge() >= 18) { }
```

**python**

```python
class EligibilityUtils:
    @staticmethod
    def is_adult(age):
        return age >= 18


class Member:
    def __init__(self, age):
        self.age = age

    def get_age(self):
        return self.age


if __name__ == "__main__":
    member = Member(20)

    # This is overengineering
    if EligibilityUtils.is_adult(member.get_age()):
        print("Adult (via utility class): true")

    # This is perfectly fine
    if member.get_age() >= 18:
        print("Adult (direct check): true")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Member member = new Member(20);

        // This is overengineering
        if (EligibilityUtils.isAdult(member.getAge())) {
            System.out.println("Adult (via utility class): true");
        }

        // This is perfectly fine
        if (member.getAge() >= 18) {
            System.out.println("Adult (direct check): true");
        }
    }
}

class EligibilityUtils {
    public static boolean isAdult(int age) {
        return age >= 18;
    }
}

class Member {
    private int age;

    public Member(int age) {
        this.age = age;
    }

    public int getAge() {
        return age;
    }
}
```

**cpp**

```cpp
#include <iostream>

class EligibilityUtils {
public:
    static bool is_adult(int age) {
        return age >= 18;
    }
};

class Member {
private:
    int age;

public:
    explicit Member(int age) : age(age) {}

    int get_age() const {
        return age;
    }
};

int main() {
    Member member(20);

    // This is overengineering
    if (EligibilityUtils::is_adult(member.get_age())) {
        std::cout << "Adult (via utility class): true" << std::endl;
    }

    // This is perfectly fine
    if (member.get_age() >= 18) {
        std::cout << "Adult (direct check): true" << std::endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Member member = new Member(20);

        if (EligibilityUtils.IsAdult(member.GetAge()))
        {
            Console.WriteLine("Adult (via utility class): true");
        }

        if (member.GetAge() >= 18)
        {
            Console.WriteLine("Adult (direct check): true");
        }
    }
}

static class EligibilityUtils
{
    public static bool IsAdult(int age)
    {
        return age >= 18;
    }
}

class Member
{
    private int age;

    public Member(int age)
    {
        this.age = age;
    }

    public int GetAge()
    {
        return age;
    }
}
```

**go**

```go
package main

import "fmt"

type EligibilityUtils struct{}

func (EligibilityUtils) IsAdult(age int) bool {
	return age >= 18
}

type Member struct {
	age int
}

func NewMember(age int) *Member {
	return &Member{age: age}
}

func (m *Member) GetAge() int {
	return m.age
}

func main() {
	member := NewMember(20)

	if (EligibilityUtils{}).IsAdult(member.GetAge()) {
		fmt.Println("Adult (via utility class): true")
	}

	if member.GetAge() >= 18 {
		fmt.Println("Adult (direct check): true")
	}
}
```

Extract logic that **changes and matters.**Leave alone logic that is **simple and obvious.**

## 7. Practical Example: Booking System

Let us look at a real scenario. You have three services, **HotelService, FlightService, and CarService,** that all send booking confirmations to users. Each service duplicates the same two things: building the message and delivering it.

#### The Problem: Before DRY

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245770131-df3b75c0.png

**javascript**

```javascript
public class HotelService {
    public void confirmBooking(String userId, String hotelId) {
        // Duplicated: building message
        String message = "[Hotel] Dear " + userId + ", your hotel " 
            + hotelId + " is confirmed.";
        String formatted = message.substring(0, 1).toUpperCase() 
            + message.substring(1);

        // Duplicated: delivering message
        System.out.println("Connecting to delivery API...");
        System.out.println("Sending to " + userId + ": " + formatted);
        System.out.println("Message delivered.");
    }
}

public class FlightService {
    public void confirmBooking(String userId, String flightId) {
        // Duplicated: building message
        String message = "[Flight] Dear " + userId + ", your flight " 
            + flightId + " is confirmed.";
        String formatted = message.substring(0, 1).toUpperCase() 
            + message.substring(1);

        // Duplicated: delivering message
        System.out.println("Connecting to delivery API...");
        System.out.println("Sending to " + userId + ": " + formatted);
        System.out.println("Message delivered.");
    }
}

public class CarService {
    public void confirmBooking(String userId, String carId) {
        // Duplicated: building message
        String message = "[Car] Dear " + userId + ", your car " 
            + carId + " is confirmed.";
        String formatted = message.substring(0, 1).toUpperCase() 
            + message.substring(1);

        // Duplicated: delivering message
        System.out.println("Connecting to delivery API...");
        System.out.println("Sending to " + userId + ": " + formatted);
        System.out.println("Message delivered.");
    }
}
```

**python**

```python
class HotelService:
    def confirm_booking(self, user_id, hotel_id):
        # Duplicated: building message
        message = f"[Hotel] Dear {user_id}, your hotel {hotel_id} is confirmed."
        formatted = message[0].upper() + message[1:]

        # Duplicated: delivering message
        print("Connecting to delivery API...")
        print(f"Sending to {user_id}: {formatted}")
        print("Message delivered.")


class FlightService:
    def confirm_booking(self, user_id, flight_id):
        # Duplicated: building message
        message = f"[Flight] Dear {user_id}, your flight {flight_id} is confirmed."
        formatted = message[0].upper() + message[1:]

        # Duplicated: delivering message
        print("Connecting to delivery API...")
        print(f"Sending to {user_id}: {formatted}")
        print("Message delivered.")


class CarService:
    def confirm_booking(self, user_id, car_id):
        # Duplicated: building message
        message = f"[Car] Dear {user_id}, your car {car_id} is confirmed."
        formatted = message[0].upper() + message[1:]

        # Duplicated: delivering message
        print("Connecting to delivery API...")
        print(f"Sending to {user_id}: {formatted}")
        print("Message delivered.")


if __name__ == "__main__":
    HotelService().confirm_booking("Alice", "H-101")
    FlightService().confirm_booking("Alice", "F-202")
    CarService().confirm_booking("Alice", "C-303")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        new HotelService().confirmBooking("Alice", "H-101");
        new FlightService().confirmBooking("Alice", "F-202");
        new CarService().confirmBooking("Alice", "C-303");
    }
}

class HotelService {
    public void confirmBooking(String userId, String hotelId) {
        // Duplicated: building message
        String message = "[Hotel] Dear " + userId + ", your hotel "
            + hotelId + " is confirmed.";
        String formatted = message.substring(0, 1).toUpperCase()
            + message.substring(1);

        // Duplicated: delivering message
        System.out.println("Connecting to delivery API...");
        System.out.println("Sending to " + userId + ": " + formatted);
        System.out.println("Message delivered.");
    }
}

class FlightService {
    public void confirmBooking(String userId, String flightId) {
        // Duplicated: building message
        String message = "[Flight] Dear " + userId + ", your flight "
            + flightId + " is confirmed.";
        String formatted = message.substring(0, 1).toUpperCase()
            + message.substring(1);

        // Duplicated: delivering message
        System.out.println("Connecting to delivery API...");
        System.out.println("Sending to " + userId + ": " + formatted);
        System.out.println("Message delivered.");
    }
}

class CarService {
    public void confirmBooking(String userId, String carId) {
        // Duplicated: building message
        String message = "[Car] Dear " + userId + ", your car "
            + carId + " is confirmed.";
        String formatted = message.substring(0, 1).toUpperCase()
            + message.substring(1);

        // Duplicated: delivering message
        System.out.println("Connecting to delivery API...");
        System.out.println("Sending to " + userId + ": " + formatted);
        System.out.println("Message delivered.");
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <cctype>

class HotelService {
public:
    void confirm_booking(const std::string& user_id, const std::string& hotel_id) {
        // Duplicated: building message
        std::string message = "[Hotel] Dear " + user_id + ", your hotel " + hotel_id + " is confirmed.";
        std::string formatted = message;
        formatted[0] = static_cast<char>(std::toupper(formatted[0]));

        // Duplicated: delivering message
        std::cout << "Connecting to delivery API..." << std::endl;
        std::cout << "Sending to " << user_id << ": " << formatted << std::endl;
        std::cout << "Message delivered." << std::endl;
    }
};

class FlightService {
public:
    void confirm_booking(const std::string& user_id, const std::string& flight_id) {
        std::string message = "[Flight] Dear " + user_id + ", your flight " + flight_id + " is confirmed.";
        std::string formatted = message;
        formatted[0] = static_cast<char>(std::toupper(formatted[0]));

        std::cout << "Connecting to delivery API..." << std::endl;
        std::cout << "Sending to " << user_id << ": " << formatted << std::endl;
        std::cout << "Message delivered." << std::endl;
    }
};

class CarService {
public:
    void confirm_booking(const std::string& user_id, const std::string& car_id) {
        std::string message = "[Car] Dear " + user_id + ", your car " + car_id + " is confirmed.";
        std::string formatted = message;
        formatted[0] = static_cast<char>(std::toupper(formatted[0]));

        std::cout << "Connecting to delivery API..." << std::endl;
        std::cout << "Sending to " << user_id << ": " << formatted << std::endl;
        std::cout << "Message delivered." << std::endl;
    }
};

int main() {
    HotelService().confirm_booking("Alice", "H-101");
    FlightService().confirm_booking("Alice", "F-202");
    CarService().confirm_booking("Alice", "C-303");
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        new HotelService().ConfirmBooking("Alice", "H-101");
        new FlightService().ConfirmBooking("Alice", "F-202");
        new CarService().ConfirmBooking("Alice", "C-303");
    }
}

class HotelService
{
    public void ConfirmBooking(string userId, string hotelId)
    {
        string message = "[Hotel] Dear " + userId + ", your hotel "
            + hotelId + " is confirmed.";
        string formatted = message.Substring(0, 1).ToUpper()
            + message.Substring(1);

        Console.WriteLine("Connecting to delivery API...");
        Console.WriteLine("Sending to " + userId + ": " + formatted);
        Console.WriteLine("Message delivered.");
    }
}

class FlightService
{
    public void ConfirmBooking(string userId, string flightId)
    {
        string message = "[Flight] Dear " + userId + ", your flight "
            + flightId + " is confirmed.";
        string formatted = message.Substring(0, 1).ToUpper()
            + message.Substring(1);

        Console.WriteLine("Connecting to delivery API...");
        Console.WriteLine("Sending to " + userId + ": " + formatted);
        Console.WriteLine("Message delivered.");
    }
}

class CarService
{
    public void ConfirmBooking(string userId, string carId)
    {
        string message = "[Car] Dear " + userId + ", your car "
            + carId + " is confirmed.";
        string formatted = message.Substring(0, 1).ToUpper()
            + message.Substring(1);

        Console.WriteLine("Connecting to delivery API...");
        Console.WriteLine("Sending to " + userId + ": " + formatted);
        Console.WriteLine("Message delivered.");
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

type HotelService struct{}

func (s HotelService) ConfirmBooking(userID, hotelID string) {
	message := "[Hotel] Dear " + userID + ", your hotel " + hotelID + " is confirmed."
	formatted := strings.ToUpper(message[:1]) + message[1:]

	fmt.Println("Connecting to delivery API...")
	fmt.Println("Sending to " + userID + ": " + formatted)
	fmt.Println("Message delivered.")
}

type FlightService struct{}

func (s FlightService) ConfirmBooking(userID, flightID string) {
	message := "[Flight] Dear " + userID + ", your flight " + flightID + " is confirmed."
	formatted := strings.ToUpper(message[:1]) + message[1:]

	fmt.Println("Connecting to delivery API...")
	fmt.Println("Sending to " + userID + ": " + formatted)
	fmt.Println("Message delivered.")
}

type CarService struct{}

func (s CarService) ConfirmBooking(userID, carID string) {
	message := "[Car] Dear " + userID + ", your car " + carID + " is confirmed."
	formatted := strings.ToUpper(message[:1]) + message[1:]

	fmt.Println("Connecting to delivery API...")
	fmt.Println("Sending to " + userID + ": " + formatted)
	fmt.Println("Message delivered.")
}

func main() {
	HotelService{}.ConfirmBooking("Alice", "H-101")
	FlightService{}.ConfirmBooking("Alice", "F-202")
	CarService{}.ConfirmBooking("Alice", "C-303")
}
```

Three services. Same formatting block. Same delivery block. Repeated three times each.

#### Applying DRY Step by Step

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245770300-a6f7802d.png

**javascript**

```javascript
public class BookingMessageBuilder {
    public static String build(String type, String userId, String bookingId) {
        String message = "[" + type + "] Dear " + userId 
            + ", your " + type + " " + bookingId + " is confirmed.";
        return message.substring(0, 1).toUpperCase() + message.substring(1);
    }
}
```

**python**

```python
class BookingMessageBuilder:
    @staticmethod
    def build(booking_type, user_id, booking_id):
        message = f"[{booking_type}] Dear {user_id}, your {booking_type} {booking_id} is confirmed."
        return message[0].upper() + message[1:]


if __name__ == "__main__":
    message = BookingMessageBuilder.build("Hotel", "Alice", "H-101")
    print(message)  # [Hotel] Dear Alice, your Hotel H-101 is confirmed.
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        String message = BookingMessageBuilder.build("Hotel", "Alice", "H-101");
        System.out.println(message); // [Hotel] Dear Alice, your Hotel H-101 is confirmed.
    }
}

class BookingMessageBuilder {
    public static String build(String type, String userId, String bookingId) {
        String message = "[" + type + "] Dear " + userId
            + ", your " + type + " " + bookingId + " is confirmed.";
        return message.substring(0, 1).toUpperCase() + message.substring(1);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <cctype>

class BookingMessageBuilder {
public:
    static std::string build(const std::string& type, const std::string& user_id, const std::string& booking_id) {
        std::string message = "[" + type + "] Dear " + user_id + ", your " + type + " " + booking_id + " is confirmed.";
        message[0] = static_cast<char>(std::toupper(message[0]));
        return message;
    }
};

int main() {
    std::string message = BookingMessageBuilder::build("Hotel", "Alice", "H-101");
    std::cout << message << std::endl; // [Hotel] Dear Alice, your Hotel H-101 is confirmed.
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        string message = BookingMessageBuilder.Build("Hotel", "Alice", "H-101");
        Console.WriteLine(message);
    }
}

static class BookingMessageBuilder
{
    public static string Build(string type, string userId, string bookingId)
    {
        string message = "[" + type + "] Dear " + userId
            + ", your " + type + " " + bookingId + " is confirmed.";
        return message.Substring(0, 1).ToUpper() + message.Substring(1);
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

type BookingMessageBuilder struct{}

func (BookingMessageBuilder) Build(bookingType, userID, bookingID string) string {
	message := "[" + bookingType + "] Dear " + userID + ", your " + bookingType + " " + bookingID + " is confirmed."
	return strings.ToUpper(message[:1]) + message[1:]
}

func main() {
	message := BookingMessageBuilder{}.Build("Hotel", "Alice", "H-101")
	fmt.Println(message)
}
```

##### Step 2: Extract the delivery logic into its own class

**javascript**

```javascript
public class BookingNotifier {
    public static void deliver(String userId, String message) {
        System.out.println("Connecting to delivery API...");
        System.out.println("Sending to " + userId + ": " + message);
        System.out.println("Message delivered.");
    }
}
```

**python**

```python
class BookingNotifier:
    @staticmethod
    def deliver(user_id, message):
        print("Connecting to delivery API...")
        print(f"Sending to {user_id}: {message}")
        print("Message delivered.")


if __name__ == "__main__":
    BookingNotifier.deliver("Alice", "Your booking is confirmed.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        BookingNotifier.deliver("Alice", "Your booking is confirmed.");
    }
}

class BookingNotifier {
    public static void deliver(String userId, String message) {
        System.out.println("Connecting to delivery API...");
        System.out.println("Sending to " + userId + ": " + message);
        System.out.println("Message delivered.");
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

class BookingNotifier {
public:
    static void deliver(const std::string& user_id, const std::string& message) {
        std::cout << "Connecting to delivery API..." << std::endl;
        std::cout << "Sending to " << user_id << ": " << message << std::endl;
        std::cout << "Message delivered." << std::endl;
    }
};

int main() {
    BookingNotifier::deliver("Alice", "Your booking is confirmed.");
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        BookingNotifier.Deliver("Alice", "Your booking is confirmed.");
    }
}

static class BookingNotifier
{
    public static void Deliver(string userId, string message)
    {
        Console.WriteLine("Connecting to delivery API...");
        Console.WriteLine("Sending to " + userId + ": " + message);
        Console.WriteLine("Message delivered.");
    }
}
```

**go**

```go
package main

import "fmt"

type BookingNotifier struct{}

func (BookingNotifier) Deliver(userID, message string) {
	fmt.Println("Connecting to delivery API...")
	fmt.Println("Sending to " + userID + ": " + message)
	fmt.Println("Message delivered.")
}

func main() {
	BookingNotifier{}.Deliver("Alice", "Your booking is confirmed.")
}
```

##### Step 3: Update every service to use these two classes

**javascript**

```javascript
public class HotelService {
    public void confirmBooking(String userId, String hotelId) {
        String message = BookingMessageBuilder.build("Hotel", userId, hotelId);
        BookingNotifier.deliver(userId, message);
    }
}

public class FlightService {
    public void confirmBooking(String userId, String flightId) {
        String message = BookingMessageBuilder.build("Flight", userId, flightId);
        BookingNotifier.deliver(userId, message);
    }
}

public class CarService {
    public void confirmBooking(String userId, String carId) {
        String message = BookingMessageBuilder.build("Car", userId, carId);
        BookingNotifier.deliver(userId, message);
    }
}
```

**python**

```python
class BookingMessageBuilder:
    @staticmethod
    def build(booking_type, user_id, booking_id):
        message = f"[{booking_type}] Dear {user_id}, your {booking_type} {booking_id} is confirmed."
        return message[0].upper() + message[1:]


class BookingNotifier:
    @staticmethod
    def deliver(user_id, message):
        print("Connecting to delivery API...")
        print(f"Sending to {user_id}: {message}")
        print("Message delivered.")


class HotelService:
    def confirm_booking(self, user_id, hotel_id):
        message = BookingMessageBuilder.build("Hotel", user_id, hotel_id)
        BookingNotifier.deliver(user_id, message)


class FlightService:
    def confirm_booking(self, user_id, flight_id):
        message = BookingMessageBuilder.build("Flight", user_id, flight_id)
        BookingNotifier.deliver(user_id, message)


class CarService:
    def confirm_booking(self, user_id, car_id):
        message = BookingMessageBuilder.build("Car", user_id, car_id)
        BookingNotifier.deliver(user_id, message)


if __name__ == "__main__":
    HotelService().confirm_booking("Alice", "H-101")
    FlightService().confirm_booking("Alice", "F-202")
    CarService().confirm_booking("Alice", "C-303")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        new HotelService().confirmBooking("Alice", "H-101");
        new FlightService().confirmBooking("Alice", "F-202");
        new CarService().confirmBooking("Alice", "C-303");
    }
}

class BookingMessageBuilder {
    public static String build(String type, String userId, String bookingId) {
        String message = "[" + type + "] Dear " + userId
            + ", your " + type + " " + bookingId + " is confirmed.";
        return message.substring(0, 1).toUpperCase() + message.substring(1);
    }
}

class BookingNotifier {
    public static void deliver(String userId, String message) {
        System.out.println("Connecting to delivery API...");
        System.out.println("Sending to " + userId + ": " + message);
        System.out.println("Message delivered.");
    }
}

class HotelService {
    public void confirmBooking(String userId, String hotelId) {
        String message = BookingMessageBuilder.build("Hotel", userId, hotelId);
        BookingNotifier.deliver(userId, message);
    }
}

class FlightService {
    public void confirmBooking(String userId, String flightId) {
        String message = BookingMessageBuilder.build("Flight", userId, flightId);
        BookingNotifier.deliver(userId, message);
    }
}

class CarService {
    public void confirmBooking(String userId, String carId) {
        String message = BookingMessageBuilder.build("Car", userId, carId);
        BookingNotifier.deliver(userId, message);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <cctype>

class BookingMessageBuilder {
public:
    static std::string build(const std::string& type, const std::string& user_id, const std::string& booking_id) {
        std::string message = "[" + type + "] Dear " + user_id + ", your " + type + " " + booking_id + " is confirmed.";
        message[0] = static_cast<char>(std::toupper(message[0]));
        return message;
    }
};

class BookingNotifier {
public:
    static void deliver(const std::string& user_id, const std::string& message) {
        std::cout << "Connecting to delivery API..." << std::endl;
        std::cout << "Sending to " << user_id << ": " << message << std::endl;
        std::cout << "Message delivered." << std::endl;
    }
};

class HotelService {
public:
    void confirm_booking(const std::string& user_id, const std::string& hotel_id) {
        std::string message = BookingMessageBuilder::build("Hotel", user_id, hotel_id);
        BookingNotifier::deliver(user_id, message);
    }
};

class FlightService {
public:
    void confirm_booking(const std::string& user_id, const std::string& flight_id) {
        std::string message = BookingMessageBuilder::build("Flight", user_id, flight_id);
        BookingNotifier::deliver(user_id, message);
    }
};

class CarService {
public:
    void confirm_booking(const std::string& user_id, const std::string& car_id) {
        std::string message = BookingMessageBuilder::build("Car", user_id, car_id);
        BookingNotifier::deliver(user_id, message);
    }
};

int main() {
    HotelService().confirm_booking("Alice", "H-101");
    FlightService().confirm_booking("Alice", "F-202");
    CarService().confirm_booking("Alice", "C-303");
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        new HotelService().ConfirmBooking("Alice", "H-101");
        new FlightService().ConfirmBooking("Alice", "F-202");
        new CarService().ConfirmBooking("Alice", "C-303");
    }
}

static class BookingMessageBuilder
{
    public static string Build(string type, string userId, string bookingId)
    {
        string message = "[" + type + "] Dear " + userId
            + ", your " + type + " " + bookingId + " is confirmed.";
        return message.Substring(0, 1).ToUpper() + message.Substring(1);
    }
}

static class BookingNotifier
{
    public static void Deliver(string userId, string message)
    {
        Console.WriteLine("Connecting to delivery API...");
        Console.WriteLine("Sending to " + userId + ": " + message);
        Console.WriteLine("Message delivered.");
    }
}

class HotelService
{
    public void ConfirmBooking(string userId, string hotelId)
    {
        string message = BookingMessageBuilder.Build("Hotel", userId, hotelId);
        BookingNotifier.Deliver(userId, message);
    }
}

class FlightService
{
    public void ConfirmBooking(string userId, string flightId)
    {
        string message = BookingMessageBuilder.Build("Flight", userId, flightId);
        BookingNotifier.Deliver(userId, message);
    }
}

class CarService
{
    public void ConfirmBooking(string userId, string carId)
    {
        string message = BookingMessageBuilder.Build("Car", userId, carId);
        BookingNotifier.Deliver(userId, message);
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

type BookingMessageBuilder struct{}

func (BookingMessageBuilder) Build(bookingType, userID, bookingID string) string {
	message := "[" + bookingType + "] Dear " + userID + ", your " + bookingType + " " + bookingID + " is confirmed."
	return strings.ToUpper(message[:1]) + message[1:]
}

type BookingNotifier struct{}

func (BookingNotifier) Deliver(userID, message string) {
	fmt.Println("Connecting to delivery API...")
	fmt.Println("Sending to " + userID + ": " + message)
	fmt.Println("Message delivered.")
}

type HotelService struct{}

func (s HotelService) ConfirmBooking(userID, hotelID string) {
	message := BookingMessageBuilder{}.Build("Hotel", userID, hotelID)
	BookingNotifier{}.Deliver(userID, message)
}

type FlightService struct{}

func (s FlightService) ConfirmBooking(userID, flightID string) {
	message := BookingMessageBuilder{}.Build("Flight", userID, flightID)
	BookingNotifier{}.Deliver(userID, message)
}

type CarService struct{}

func (s CarService) ConfirmBooking(userID, carID string) {
	message := BookingMessageBuilder{}.Build("Car", userID, carID)
	BookingNotifier{}.Deliver(userID, message)
}

func main() {
	HotelService{}.ConfirmBooking("Alice", "H-101")
	FlightService{}.ConfirmBooking("Alice", "F-202")
	CarService{}.ConfirmBooking("Alice", "C-303")
}
```

## 8. Why This Works

**One place for messages.** Need to change the greeting from "Dear" to "Hello"? Update `BookingMessageBuilder` once and every service reflects it instantly.

**One place for delivery.** If the API changes or you need to add retry logic, you touch `BookingNotifier` only. Nothing else breaks.

**Each service stays focused.** `HotelService` only knows about hotels. It does not care how messages are built or delivered. That is not its job.

**Easy to grow.** Adding a `TrainService` tomorrow requires zero changes to existing code. Just call the same two classes and you are done.
