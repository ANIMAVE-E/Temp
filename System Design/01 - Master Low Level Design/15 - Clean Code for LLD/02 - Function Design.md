# Function Design

*Master Low Level Design › Clean Code for LLD*

Source: https://algorithmxlr8.io/lld/function-design

A function is the smallest unit of design in any codebase. It is even smaller than a class or module, but the quality of a codebase is often decided by the quality of its functions.

Good functions are easy to read, easy to understand, and easy to change. **They do one thing**, have names that clearly express their purpose, accept only the parameters they truly need, and either perform an action or return information never both at the same time.

### 

## 1. Do One Thing Rule

**The most important rule of function design is simple:** a function should do one thing.

The challenge is that almost any function can be described as doing one thing if the description is vague enough. For example, saying *"this function handles an order"* sounds like a single responsibility, but inside it may validate data, calculate taxes, save records, and send emails. Those are multiple responsibilities hidden behind a broad description.

A practical way to identify this problem is the **one-sentence test**. Try describing the function in a single sentence without using the word **"and"**.

**Good: Four functions, one job each**

- Calculate the total price of an order.
- Validate a user's login credentials.
- Send a password reset email.

---

**Bad: One function, four jobs**

- Validate the order **and** calculate tax.
- Save the order **and** send a confirmation email.
- Fetch user data **and** update the dashboard.

If the description naturally requires **"and"**, the function is likely doing more than one thing and should be split into smaller functions.

Smaller functions are easier to understand, easier to test, and safer to modify. When a bug appears or a requirement changes, there is only one place to look and one responsibility to update. That's what makes code remain maintainable as the system grows.

---

## 2. The Parameter Problem

Every parameter a function accepts is something the caller must provide correctly. The more parameters a function has, the easier it becomes to make mistakes.

With one or two parameters, mistakes are rare. But as the list grows, callers must remember what each parameter means and the exact order in which they should appear.

Consider this function:

**java**

```java
createUser(name, email, city, country, isAdmin, sendWelcome)
```

A caller might write:

**java**

```java
public class Main {
    static void createUser(String name, String email, String city, String country,
                           boolean isAdmin, boolean sendWelcome) {
        System.out.println("Creating user " + name + " (" + email + ")");
        System.out.println("City = " + city);
        System.out.println("Country = " + country);
        System.out.println("Admin = " + isAdmin + ", Send welcome = " + sendWelcome);
    }

    public static void main(String[] args) {
        createUser(
            "Ana",
            "a@x.com",
            "Canada",
            "Toronto",
            false,
            true
        );
    }
}
```

**python**

```python
def create_user(name, email, city, country, is_admin, send_welcome):
    print(f"Creating user {name} ({email})")
    print(f"City = {city}")
    print(f"Country = {country}")
    print(f"Admin = {str(is_admin).lower()}, Send welcome = {str(send_welcome).lower()}")


def main():
    create_user(
        "Ana",
        "a@x.com",
        "Canada",
        "Toronto",
        False,
        True,
    )


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>

void createUser(const std::string& name, const std::string& email, const std::string& city,
                const std::string& country, bool isAdmin, bool sendWelcome) {
    std::cout << "Creating user " << name << " (" << email << ")" << std::endl;
    std::cout << "City = " << city << std::endl;
    std::cout << "Country = " << country << std::endl;
    std::cout << std::boolalpha << "Admin = " << isAdmin << ", Send welcome = " << sendWelcome << std::endl;
}

int main() {
    createUser(
        "Ana",
        "a@x.com",
        "Canada",
        "Toronto",
        false,
        true
    );
    return 0;
}
```

**javascript**

```javascript
createUser(
    "Ana",
    "a@x.com",
    "Canada",
    "Toronto",
    false,
    true
);
```

**csharp**

```csharp
using System;

class Program
{
    static void CreateUser(string name, string email, string city, string country,
                           bool isAdmin, bool sendWelcome)
    {
        Console.WriteLine("Creating user " + name + " (" + email + ")");
        Console.WriteLine("City = " + city);
        Console.WriteLine("Country = " + country);
        Console.WriteLine("Admin = " + (isAdmin ? "true" : "false") + ", Send welcome = " + (sendWelcome ? "true" : "false"));
    }

    static void Main(string[] args)
    {
        CreateUser(
            "Ana",
            "a@x.com",
            "Canada",
            "Toronto",
            false,
            true
        );
    }
}
```

**go**

```go
package main

import "fmt"

func createUser(name string, email string, city string, country string, isAdmin bool, sendWelcome bool) {
	fmt.Println("Creating user " + name + " (" + email + ")")
	fmt.Println("City = " + city)
	fmt.Println("Country = " + country)
	fmt.Printf("Admin = %t, Send welcome = %t\n", isAdmin, sendWelcome)
}

func main() {
	createUser(
		"Ana",
		"a@x.com",
		"Canada",
		"Toronto",
		false,
		true,
	)
}
```

The code compiles. The program runs. No error is reported. But there is a bug. The `city` and `country` values were swapped. The system now stores:

- City = Canada
- Country = Toronto

> This is the most dangerous kind of bug because nothing crashes. Everything appears to work, but the data is wrong.

Long parameter lists also make function calls difficult to read. When someone sees six or seven values in a row, they often need to jump to the function definition to understand what each value represents.

A good function minimizes this burden. If a function needs many parameters, it's often a sign that related values should be grouped into an object instead. Shorter parameter lists make functions easier to call, easier to read, and much harder to misuse.

---

### Fixing It with a Parameter Object

A common solution to long parameter lists is to group related values into a single object, often called a **parameter object**.

Instead of passing many values separately, the caller creates one object that contains all the required information. This makes the function signature shorter and the code easier to understand.

**java**

```java
public class Main {
    static void createUser(String name, String email, String city, String country,
                           boolean isAdmin, boolean sendWelcome) {
        System.out.println("Creating user " + name + " (" + email + ")");
        System.out.println("City = " + city);
        System.out.println("Country = " + country);
        System.out.println("Admin = " + isAdmin + ", Send welcome = " + sendWelcome);
    }

    public static void main(String[] args) {
        String name = "Ana";
        String email = "a@x.com";
        String city = "Toronto";
        String country = "Canada";
        boolean isAdmin = false;
        boolean sendWelcome = true;

        createUser(name, email, city, country, isAdmin, sendWelcome);
    }
}
```

**python**

```python
def create_user(name, email, city, country, is_admin, send_welcome):
    print(f"Creating user {name} ({email})")
    print(f"City = {city}")
    print(f"Country = {country}")
    print(f"Admin = {str(is_admin).lower()}, Send welcome = {str(send_welcome).lower()}")


def main():
    name = "Ana"
    email = "a@x.com"
    city = "Toronto"
    country = "Canada"
    is_admin = False
    send_welcome = True

    create_user(name, email, city, country, is_admin, send_welcome)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>

void createUser(const std::string& name, const std::string& email, const std::string& city,
                const std::string& country, bool isAdmin, bool sendWelcome) {
    std::cout << "Creating user " << name << " (" << email << ")" << std::endl;
    std::cout << "City = " << city << std::endl;
    std::cout << "Country = " << country << std::endl;
    std::cout << std::boolalpha << "Admin = " << isAdmin << ", Send welcome = " << sendWelcome << std::endl;
}

int main() {
    std::string name = "Ana";
    std::string email = "a@x.com";
    std::string city = "Toronto";
    std::string country = "Canada";
    bool isAdmin = false;
    bool sendWelcome = true;

    createUser(name, email, city, country, isAdmin, sendWelcome);
    return 0;
}
```

**javascript**

```javascript
createUser(name, email, city, country, isAdmin, sendWelcome);
```

**csharp**

```csharp
using System;

class Program
{
    static void CreateUser(string name, string email, string city, string country,
                           bool isAdmin, bool sendWelcome)
    {
        Console.WriteLine("Creating user " + name + " (" + email + ")");
        Console.WriteLine("City = " + city);
        Console.WriteLine("Country = " + country);
        Console.WriteLine("Admin = " + (isAdmin ? "true" : "false") + ", Send welcome = " + (sendWelcome ? "true" : "false"));
    }

    static void Main(string[] args)
    {
        string name = "Ana";
        string email = "a@x.com";
        string city = "Toronto";
        string country = "Canada";
        bool isAdmin = false;
        bool sendWelcome = true;

        CreateUser(name, email, city, country, isAdmin, sendWelcome);
    }
}
```

**go**

```go
package main

import "fmt"

func createUser(name string, email string, city string, country string, isAdmin bool, sendWelcome bool) {
	fmt.Println("Creating user " + name + " (" + email + ")")
	fmt.Println("City = " + city)
	fmt.Println("Country = " + country)
	fmt.Printf("Admin = %t, Send welcome = %t\n", isAdmin, sendWelcome)
}

func main() {
	name := "Ana"
	email := "a@x.com"
	city := "Toronto"
	country := "Canada"
	isAdmin := false
	sendWelcome := true

	createUser(name, email, city, country, isAdmin, sendWelcome)
}
```

A caller can easily make a mistake:

**java**

```java
public class Main {
    static void createUser(String name, String email, String city, String country,
                           boolean isAdmin, boolean sendWelcome) {
        System.out.println("Creating user " + name + " (" + email + ")");
        System.out.println("City = " + city);
        System.out.println("Country = " + country);
        System.out.println("Admin = " + isAdmin + ", Send welcome = " + sendWelcome);
    }

    public static void main(String[] args) {
        createUser(
            "Ana",
            "a@x.com",
            "Canada",
            "Toronto",
            false,
            true
        );
    }
}
```

**python**

```python
def create_user(name, email, city, country, is_admin, send_welcome):
    print(f"Creating user {name} ({email})")
    print(f"City = {city}")
    print(f"Country = {country}")
    print(f"Admin = {str(is_admin).lower()}, Send welcome = {str(send_welcome).lower()}")


def main():
    create_user(
        "Ana",
        "a@x.com",
        "Canada",
        "Toronto",
        False,
        True,
    )


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>

void createUser(const std::string& name, const std::string& email, const std::string& city,
                const std::string& country, bool isAdmin, bool sendWelcome) {
    std::cout << "Creating user " << name << " (" << email << ")" << std::endl;
    std::cout << "City = " << city << std::endl;
    std::cout << "Country = " << country << std::endl;
    std::cout << std::boolalpha << "Admin = " << isAdmin << ", Send welcome = " << sendWelcome << std::endl;
}

int main() {
    createUser(
        "Ana",
        "a@x.com",
        "Canada",
        "Toronto",
        false,
        true
    );
    return 0;
}
```

**javascript**

```javascript
createUser(
    "Ana",
    "a@x.com",
    "Canada",
    "Toronto",
    false,
    true
);
```

**csharp**

```csharp
using System;

class Program
{
    static void CreateUser(string name, string email, string city, string country,
                           bool isAdmin, bool sendWelcome)
    {
        Console.WriteLine("Creating user " + name + " (" + email + ")");
        Console.WriteLine("City = " + city);
        Console.WriteLine("Country = " + country);
        Console.WriteLine("Admin = " + (isAdmin ? "true" : "false") + ", Send welcome = " + (sendWelcome ? "true" : "false"));
    }

    static void Main(string[] args)
    {
        CreateUser(
            "Ana",
            "a@x.com",
            "Canada",
            "Toronto",
            false,
            true
        );
    }
}
```

**go**

```go
package main

import "fmt"

func createUser(name string, email string, city string, country string, isAdmin bool, sendWelcome bool) {
	fmt.Println("Creating user " + name + " (" + email + ")")
	fmt.Println("City = " + city)
	fmt.Println("Country = " + country)
	fmt.Printf("Admin = %t, Send welcome = %t\n", isAdmin, sendWelcome)
}

func main() {
	createUser(
		"Ana",
		"a@x.com",
		"Canada",
		"Toronto",
		false,
		true,
	)
}
```

The code compiles, but `city` and `country` are swapped. After introducing a parameter object:

**javascript**

```javascript
record UserRegistration(
    String name,
    String email,
    String city,
    String country,
    boolean isAdmin,
    boolean sendWelcome
) {}

void createUser(UserRegistration registration) {}
```

**python**

```python
from dataclasses import dataclass


@dataclass(frozen=True)
class UserRegistration:
    name: str
    email: str
    city: str
    country: str
    is_admin: bool
    send_welcome: bool


class UserService:
    def create_user(self, registration: UserRegistration) -> None:
        print(f"Creating user: {registration.name}, {registration.email}, "
              f"city={registration.city}, country={registration.country}")


if __name__ == "__main__":
    registration = UserRegistration(
        name="Ana",
        email="a@x.com",
        city="Toronto",
        country="Canada",
        is_admin=False,
        send_welcome=True,
    )

    UserService().create_user(registration)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        UserRegistration registration = new UserRegistration(
            "Ana", "a@x.com", "Toronto", "Canada", false, true
        );

        new UserService().createUser(registration);
    }
}

final class UserRegistration {
    private final String name;
    private final String email;
    private final String city;
    private final String country;
    private final boolean isAdmin;
    private final boolean sendWelcome;

    UserRegistration(
        String name,
        String email,
        String city,
        String country,
        boolean isAdmin,
        boolean sendWelcome
    ) {
        this.name = name;
        this.email = email;
        this.city = city;
        this.country = country;
        this.isAdmin = isAdmin;
        this.sendWelcome = sendWelcome;
    }

    String name() { return name; }
    String email() { return email; }
    String city() { return city; }
    String country() { return country; }
    boolean isAdmin() { return isAdmin; }
    boolean sendWelcome() { return sendWelcome; }
}

class UserService {
    void createUser(UserRegistration registration) {
        System.out.println("Creating user: " + registration.name() + ", " + registration.email()
            + ", city=" + registration.city() + ", country=" + registration.country());
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

class UserRegistration {
public:
    std::string name;
    std::string email;
    std::string city;
    std::string country;
    bool isAdmin;
    bool sendWelcome;

    UserRegistration(std::string name, std::string email, std::string city,
                      std::string country, bool isAdmin, bool sendWelcome)
        : name(std::move(name)), email(std::move(email)), city(std::move(city)),
          country(std::move(country)), isAdmin(isAdmin), sendWelcome(sendWelcome) {}
};

class UserService {
public:
    void createUser(const UserRegistration& registration) {
        std::cout << "Creating user: " << registration.name << ", " << registration.email
                  << ", city=" << registration.city << ", country=" << registration.country << std::endl;
    }
};

int main() {
    UserRegistration registration("Ana", "a@x.com", "Toronto", "Canada", false, true);
    UserService service;
    service.createUser(registration);
    return 0;
}
```

**csharp**

```csharp
using System;

class UserRegistration
{
    public string Name { get; private set; }
    public string Email { get; private set; }
    public string City { get; private set; }
    public string Country { get; private set; }
    public bool IsAdmin { get; private set; }
    public bool SendWelcome { get; private set; }

    public UserRegistration(string name, string email, string city, string country,
                            bool isAdmin, bool sendWelcome)
    {
        Name = name;
        Email = email;
        City = city;
        Country = country;
        IsAdmin = isAdmin;
        SendWelcome = sendWelcome;
    }
}

class UserService
{
    public void CreateUser(UserRegistration registration)
    {
        Console.WriteLine("Creating user: " + registration.Name + ", " + registration.Email
            + ", city=" + registration.City + ", country=" + registration.Country);
    }
}

class Program
{
    static void Main(string[] args)
    {
        UserRegistration registration = new UserRegistration(
            "Ana", "a@x.com", "Toronto", "Canada", false, true
        );

        new UserService().CreateUser(registration);
    }
}
```

**go**

```go
package main

import "fmt"

type UserRegistration struct {
	Name        string
	Email       string
	City        string
	Country     string
	IsAdmin     bool
	SendWelcome bool
}

type UserService struct{}

func (s UserService) createUser(registration UserRegistration) {
	fmt.Println("Creating user: " + registration.Name + ", " + registration.Email +
		", city=" + registration.City + ", country=" + registration.Country)
}

func main() {
	registration := UserRegistration{
		Name:        "Ana",
		Email:       "a@x.com",
		City:        "Toronto",
		Country:     "Canada",
		IsAdmin:     false,
		SendWelcome: true,
	}

	UserService{}.createUser(registration)
}
```

Now the function accepts a single object instead of six separate values.

**javascript**

```javascript
UserRegistration registration =
    new UserRegistration(
        "Ana",
        "a@x.com",
        "Toronto",
        "Canada",
        false,
        true
    );

createUser(registration);
```

**python**

```python
class UserRegistration:
    def __init__(self, name, email, city, country, is_admin, send_welcome):
        self.name = name
        self.email = email
        self.city = city
        self.country = country
        self.is_admin = is_admin
        self.send_welcome = send_welcome

    def create_user(self):
        print(f"Registered {self.name} in {self.city}, {self.country}")


if __name__ == "__main__":
    registration = UserRegistration(
        name="Ana",
        email="a@x.com",
        city="Toronto",
        country="Canada",
        is_admin=False,
        send_welcome=True,
    )

    registration.create_user()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        UserRegistration registration =
            new UserRegistration(
                "Ana",
                "a@x.com",
                "Toronto",
                "Canada",
                false,
                true
            );

        registration.createUser();
    }
}

class UserRegistration {
    private final String name;
    private final String email;
    private final String city;
    private final String country;
    private final boolean isAdmin;
    private final boolean sendWelcome;

    UserRegistration(String name, String email, String city, String country,
                      boolean isAdmin, boolean sendWelcome) {
        this.name = name;
        this.email = email;
        this.city = city;
        this.country = country;
        this.isAdmin = isAdmin;
        this.sendWelcome = sendWelcome;
    }

    void createUser() {
        System.out.println("Registered " + name + " in " + city + ", " + country);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

class UserRegistration {
public:
    UserRegistration(std::string name, std::string email, std::string city,
                      std::string country, bool isAdmin, bool sendWelcome)
        : name(std::move(name)), email(std::move(email)), city(std::move(city)),
          country(std::move(country)), isAdmin(isAdmin), sendWelcome(sendWelcome) {}

    void createUser() const {
        std::cout << "Registered " << name << " in " << city << ", " << country << std::endl;
    }

private:
    std::string name;
    std::string email;
    std::string city;
    std::string country;
    bool isAdmin;
    bool sendWelcome;
};

int main() {
    UserRegistration registration("Ana", "a@x.com", "Toronto", "Canada", false, true);
    registration.createUser();
    return 0;
}
```

**csharp**

```csharp
using System;

class UserRegistration
{
    private readonly string name;
    private readonly string email;
    private readonly string city;
    private readonly string country;
    private readonly bool isAdmin;
    private readonly bool sendWelcome;

    public UserRegistration(string name, string email, string city, string country,
                            bool isAdmin, bool sendWelcome)
    {
        this.name = name;
        this.email = email;
        this.city = city;
        this.country = country;
        this.isAdmin = isAdmin;
        this.sendWelcome = sendWelcome;
    }

    public void CreateUser()
    {
        Console.WriteLine("Registered " + name + " in " + city + ", " + country);
    }
}

class Program
{
    static void Main(string[] args)
    {
        UserRegistration registration =
            new UserRegistration(
                "Ana",
                "a@x.com",
                "Toronto",
                "Canada",
                false,
                true
            );

        registration.CreateUser();
    }
}
```

**go**

```go
package main

import "fmt"

type UserRegistration struct {
	name        string
	email       string
	city        string
	country     string
	isAdmin     bool
	sendWelcome bool
}

func NewUserRegistration(name string, email string, city string, country string, isAdmin bool, sendWelcome bool) *UserRegistration {
	return &UserRegistration{
		name:        name,
		email:       email,
		city:        city,
		country:     country,
		isAdmin:     isAdmin,
		sendWelcome: sendWelcome,
	}
}

func (r *UserRegistration) createUser() {
	fmt.Println("Registered " + r.name + " in " + r.city + ", " + r.country)
}

func main() {
	registration :=
		NewUserRegistration(
			"Ana",
			"a@x.com",
			"Toronto",
			"Canada",
			false,
			true,
		)

	registration.createUser()
}
```

This approach provides two major benefits.

- First**, the function signature becomes cleaner and easier to read.
- Second**, all user-related information is grouped together in one place, making the code easier to maintain as the application grows.

**As a general rule**, when a function starts accumulating many related parameters, consider creating a parameter object. It reduces complexity for callers and makes the intent of the code much clearer.

---

## 3. Commands vs Queries

Functions generally fall into two categories: **commands** and **queries**.

1. A query** answers a question without changing anything. Calling it multiple times is safe because it only reads data.
2. A command** performs an action and changes state. Its purpose is to do something, not answer questions.

Problems begin when a single function does both. A function that changes state while also returning information creates hidden side effects. The caller may think it's simply asking a question, while the function is quietly modifying data underneath.

A good rule is simple:

- **Commands should change state and return nothing.**
- **Queries should return information and change nothing.**

Keeping these responsibilities separate makes code easier to understand, easier to test, and far more predictable. When reading a function call, developers should immediately know whether it is performing an action or simply providing information.

![image.png](../images/function-design/1781979771287-64491540.png)

- Step 1:** The queue contains two items.
- Step 2:** The caller invokes `popAndCheck()`.
- Step 3:** The function removes the first item from the queue.
- Step 4:** The function checks whether the queue is empty.
- Step 5:** The function returns the answer.
- Step 6:** The caller invokes `popAndCheck()` again expecting similar behavior.
- Step 7:** The function removes another item from the queue.
- Step 8:** The function checks whether the queue is empty again.
- Step 9:** The answer is different because the first call already changed the queue.
- Step 10:** The caller gets different results from the same function because it both changed state and answered a question.

This is the problem with mixing a **command** (remove an item) and a **query** (check if empty) in the same function.

**MIXED: **a single method both mutates AND returns information about the result

**javascript**

```javascript
class TaskQueue {

    boolean popAndCheck() {

        tasks.removeFirst();          // command — mutates state
        return tasks.isEmpty();        // query — answers a question
    }
}

```

**python**

```python
from collections import deque


class TaskQueue:
    def __init__(self):
        self.tasks = deque()

    def add_task(self, task):
        self.tasks.append(task)

    def pop_and_check(self):
        self.tasks.popleft()          # command - mutates state
        return len(self.tasks) == 0   # query - answers a question


if __name__ == "__main__":
    queue = TaskQueue()
    queue.add_task("task-1")
    queue.add_task("task-2")

    empty_after_first_pop = queue.pop_and_check()
    print(f"Empty after first pop: {str(empty_after_first_pop).lower()}")

    empty_after_second_pop = queue.pop_and_check()
    print(f"Empty after second pop: {str(empty_after_second_pop).lower()}")
```

**java**

```java
import java.util.LinkedList;

public class Main {
    public static void main(String[] args) {
        TaskQueue queue = new TaskQueue();
        queue.addTask("task-1");
        queue.addTask("task-2");

        boolean emptyAfterFirstPop = queue.popAndCheck();
        System.out.println("Empty after first pop: " + emptyAfterFirstPop);

        boolean emptyAfterSecondPop = queue.popAndCheck();
        System.out.println("Empty after second pop: " + emptyAfterSecondPop);
    }
}

class TaskQueue {
    private final LinkedList<String> tasks = new LinkedList<>();

    void addTask(String task) {
        tasks.addLast(task);
    }

    boolean popAndCheck() {
        tasks.removeFirst();          // command - mutates state
        return tasks.isEmpty();       // query - answers a question
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <deque>
#include <string>

class TaskQueue {
public:
    void addTask(const std::string& task) {
        tasks.push_back(task);
    }

    bool popAndCheck() {
        tasks.pop_front();            // command - mutates state
        return tasks.empty();         // query - answers a question
    }

private:
    std::deque<std::string> tasks;
};

int main() {
    TaskQueue queue;
    queue.addTask("task-1");
    queue.addTask("task-2");

    bool emptyAfterFirstPop = queue.popAndCheck();
    std::cout << "Empty after first pop: " << std::boolalpha << emptyAfterFirstPop << std::endl;

    bool emptyAfterSecondPop = queue.popAndCheck();
    std::cout << "Empty after second pop: " << std::boolalpha << emptyAfterSecondPop << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class TaskQueue
{
    private readonly LinkedList<string> tasks = new LinkedList<string>();

    public void AddTask(string task)
    {
        tasks.AddLast(task);
    }

    public bool PopAndCheck()
    {
        tasks.RemoveFirst();
        return tasks.Count == 0;
    }
}

class Program
{
    static void Main(string[] args)
    {
        TaskQueue queue = new TaskQueue();
        queue.AddTask("task-1");
        queue.AddTask("task-2");

        bool emptyAfterFirstPop = queue.PopAndCheck();
        Console.WriteLine("Empty after first pop: " + (emptyAfterFirstPop ? "true" : "false"));

        bool emptyAfterSecondPop = queue.PopAndCheck();
        Console.WriteLine("Empty after second pop: " + (emptyAfterSecondPop ? "true" : "false"));
    }
}
```

**go**

```go
package main

import "fmt"

type TaskQueue struct {
	tasks []string
}

func (q *TaskQueue) addTask(task string) {
	q.tasks = append(q.tasks, task)
}

func (q *TaskQueue) popAndCheck() bool {
	q.tasks = q.tasks[1:]
	return len(q.tasks) == 0
}

func main() {
	queue := &TaskQueue{}
	queue.addTask("task-1")
	queue.addTask("task-2")

	emptyAfterFirstPop := queue.popAndCheck()
	fmt.Printf("Empty after first pop: %t\n", emptyAfterFirstPop)

	emptyAfterSecondPop := queue.popAndCheck()
	fmt.Printf("Empty after second pop: %t\n", emptyAfterSecondPop)
}
```

**SEPARATED:** two small functions, each doing exactly one of the two jobs

**javascript**

```javascript
class TaskQueue {

    void pop() { tasks.removeFirst(); }              // command — no return value

    boolean isEmpty() { return tasks.isEmpty(); }    // query — no mutation
}
```

**python**

```python
from collections import deque


class TaskQueue:
    def __init__(self):
        self.tasks = deque()

    def add_task(self, task):
        self.tasks.append(task)

    def pop(self):
        self.tasks.popleft()          # command - no return value

    def is_empty(self):
        return len(self.tasks) == 0   # query - no mutation


if __name__ == "__main__":
    queue = TaskQueue()
    queue.add_task("task-1")
    queue.add_task("task-2")

    queue.pop()
    print(f"Empty after first pop: {str(queue.is_empty()).lower()}")

    queue.pop()
    print(f"Empty after second pop: {str(queue.is_empty()).lower()}")
```

**java**

```java
import java.util.LinkedList;

public class Main {
    public static void main(String[] args) {
        TaskQueue queue = new TaskQueue();
        queue.addTask("task-1");
        queue.addTask("task-2");

        queue.pop();
        System.out.println("Empty after first pop: " + queue.isEmpty());

        queue.pop();
        System.out.println("Empty after second pop: " + queue.isEmpty());
    }
}

class TaskQueue {
    private final LinkedList<String> tasks = new LinkedList<>();

    void addTask(String task) {
        tasks.addLast(task);
    }

    void pop() { tasks.removeFirst(); }              // command - no return value

    boolean isEmpty() { return tasks.isEmpty(); }     // query - no mutation
}
```

**cpp**

```cpp
#include <iostream>
#include <deque>
#include <string>

class TaskQueue {
public:
    void addTask(const std::string& task) {
        tasks.push_back(task);
    }

    void pop() { tasks.pop_front(); }             // command - no return value

    bool isEmpty() const { return tasks.empty(); } // query - no mutation

private:
    std::deque<std::string> tasks;
};

int main() {
    TaskQueue queue;
    queue.addTask("task-1");
    queue.addTask("task-2");

    queue.pop();
    std::cout << "Empty after first pop: " << std::boolalpha << queue.isEmpty() << std::endl;

    queue.pop();
    std::cout << "Empty after second pop: " << std::boolalpha << queue.isEmpty() << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class TaskQueue
{
    private readonly LinkedList<string> tasks = new LinkedList<string>();

    public void AddTask(string task)
    {
        tasks.AddLast(task);
    }

    public void Pop() { tasks.RemoveFirst(); }

    public bool IsEmpty() { return tasks.Count == 0; }
}

class Program
{
    static void Main(string[] args)
    {
        TaskQueue queue = new TaskQueue();
        queue.AddTask("task-1");
        queue.AddTask("task-2");

        queue.Pop();
        Console.WriteLine("Empty after first pop: " + (queue.IsEmpty() ? "true" : "false"));

        queue.Pop();
        Console.WriteLine("Empty after second pop: " + (queue.IsEmpty() ? "true" : "false"));
    }
}
```

**go**

```go
package main

import "fmt"

type TaskQueue struct {
	tasks []string
}

func (q *TaskQueue) addTask(task string) {
	q.tasks = append(q.tasks, task)
}

func (q *TaskQueue) pop() { q.tasks = q.tasks[1:] }

func (q *TaskQueue) isEmpty() bool { return len(q.tasks) == 0 }

func main() {
	queue := &TaskQueue{}
	queue.addTask("task-1")
	queue.addTask("task-2")

	queue.pop()
	fmt.Printf("Empty after first pop: %t\n", queue.isEmpty())

	queue.pop()
	fmt.Printf("Empty after second pop: %t\n", queue.isEmpty())
}
```

**CALLER**: explicit about which is happening at each step

**javascript**

```javascript
queue.pop();
if (queue.isEmpty()) { /* react to empty state */ }
```

**python**

```python
from collections import deque


class TaskQueue:
    def __init__(self):
        self.tasks = deque()

    def add_task(self, task):
        self.tasks.append(task)

    def pop(self):
        self.tasks.popleft()

    def is_empty(self):
        return len(self.tasks) == 0


if __name__ == "__main__":
    queue = TaskQueue()
    queue.add_task("task-1")

    queue.pop()
    if queue.is_empty():
        print("Queue is empty, nothing left to process")
```

**java**

```java
import java.util.LinkedList;

public class Main {
    public static void main(String[] args) {
        TaskQueue queue = new TaskQueue();
        queue.addTask("task-1");

        queue.pop();
        if (queue.isEmpty()) {
            System.out.println("Queue is empty, nothing left to process");
        }
    }
}

class TaskQueue {
    private final LinkedList<String> tasks = new LinkedList<>();

    void addTask(String task) {
        tasks.addLast(task);
    }

    void pop() {
        tasks.removeFirst();
    }

    boolean isEmpty() {
        return tasks.isEmpty();
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <deque>
#include <string>

class TaskQueue {
public:
    void addTask(const std::string& task) {
        tasks.push_back(task);
    }

    void pop() {
        tasks.pop_front();
    }

    bool isEmpty() const {
        return tasks.empty();
    }

private:
    std::deque<std::string> tasks;
};

int main() {
    TaskQueue queue;
    queue.addTask("task-1");

    queue.pop();
    if (queue.isEmpty()) {
        std::cout << "Queue is empty, nothing left to process" << std::endl;
    }

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class TaskQueue
{
    private readonly LinkedList<string> tasks = new LinkedList<string>();

    public void AddTask(string task)
    {
        tasks.AddLast(task);
    }

    public void Pop()
    {
        tasks.RemoveFirst();
    }

    public bool IsEmpty()
    {
        return tasks.Count == 0;
    }
}

class Program
{
    static void Main(string[] args)
    {
        TaskQueue queue = new TaskQueue();
        queue.AddTask("task-1");

        queue.Pop();
        if (queue.IsEmpty())
        {
            Console.WriteLine("Queue is empty, nothing left to process");
        }
    }
}
```

**go**

```go
package main

import "fmt"

type TaskQueue struct {
	tasks []string
}

func (q *TaskQueue) addTask(task string) {
	q.tasks = append(q.tasks, task)
}

func (q *TaskQueue) pop() {
	q.tasks = q.tasks[1:]
}

func (q *TaskQueue) isEmpty() bool {
	return len(q.tasks) == 0
}

func main() {
	queue := &TaskQueue{}
	queue.addTask("task-1")

	queue.pop()
	if queue.isEmpty() {
		fmt.Println("Queue is empty, nothing left to process")
	}
}
```

Python's `list.pop()` is a common exception to this rule. It both removes an item from the list and returns that item.

This is generally accepted because the name **pop** clearly tells developers that the list will be modified and a value will be returned.

The lesson is not that mixed functions are always bad. The lesson is that if a function both changes state and returns a value, its name should make that behavior completely obvious. Such functions should be rare exceptions, not the normal way of writing code.

---

## 4. Function Length and the Extract Method Habit

There is no fixed rule for how long a function should be. A function is probably too long when it starts doing multiple things or needs comments to explain different sections.

**A comment is often a function waiting to be created: **If you write a comment like:

**java**

```java
// Validate input
```

it usually means that block can become a function called `validateInput()`.

#### **The main function should read like a list of steps: **A good function should be easy to scan and understand. Reading it should feel like reading the steps of a process, not the implementation details.

**java**

```java
Validate Input
Calculate Discount
Save Order
Send Confirmation
```

#### **Keep parameter counts small: **Functions with 2–3 parameters are easy to understand. When a function starts taking 5–6 parameters, consider grouping related values into a parameter object to make the function easier to use.

The goal is simple: **short, focused functions that are easy to read and understand.**

---

## 5. Common Mistakes

**Mistake 1: Generic Function Names**

Functions like `processOrder()`, `handleRequest()`, or `doStuff()` are often too vague.

A vague name is usually a sign that the function is doing multiple things. If a function cannot be described with a clear, specific name, consider splitting it into smaller functions.

---

**Mistake 2: Boolean Flag Parameters**

A function like `save(order, sendEmail)` changes its behavior based on a boolean value.

This often means two separate responsibilities are hiding inside one function. Separate functions usually make the code clearer and easier to understand.

#### **Mistake 3: Hidden Side Effects**

A function named `getBalance()` should only return the balance.

If it also updates a cache, reconnects to a database, or modifies state, callers get unexpected behavior because the name suggests a simple query.

#### **Mistake 4: Too Many Same-Type Parameters**

When a function accepts several strings or numbers in a row, it's easy to pass them in the wrong order.

The code still runs, but the result may be incorrect. Grouping related values into an object helps prevent these mistakes.

---

## 6. Quick Reference

- Do One Thing: **A function should have one responsibility. If you need the word "and"** to describe it, it's probably doing more than one thing.
- Keep Parameters Small: **Two or three parameters are easy to understand. If the list becomes long, use a parameter object.
- Avoid Same-Type Parameters: **Multiple strings or numbers can be swapped accidentally. Use named fields or parameter objects to make mistakes harder.
- Separate Commands and Queries: **A function should either change state or answer a question. Avoid functions that do both.
- Comments Often Reveal Missing Functions: **If a code block needs a comment to explain it, that block may deserve its own function.
- Generic Names Are a Warning Sign: **If you can't give a function a clear and specific name, it's often because the function is trying to do too much.
