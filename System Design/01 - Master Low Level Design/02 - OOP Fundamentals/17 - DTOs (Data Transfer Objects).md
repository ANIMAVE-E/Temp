# DTOs (Data Transfer Objects)

*Master Low Level Design › OOP Fundamentals*

Source: https://algorithmxlr8.io/lld/dtos

## 1. What is DTO?

A **Data Transfer Object (DTO)** is an object that carries data between layers or systems. It has no business logic no methods that do anything meaningful just fields representing the data being passed around.

The term was coined by Martin Fowler in *Patterns of Enterprise Application Architecture*. The original purpose was to reduce the number of remote calls by batching data into one object. Today it's used more broadly to decouple internal domain models from external API contracts.

> **Note**
> 
> **ANALOGY: A DELIVERY BOX**
> 
> When a courier delivers a package, the box itself doesn't know what's inside or what to do with it. It just carries the items safely from sender to receiver. A DTO is that box a simple container that moves data from one layer to another without understanding or processing it.

![mermaid-diagram-55.png](../images/dtos/1780651751667-236827095.png)

DTO (Data Transfer Object)

This diagram shows a **DTO (Data Transfer Object)** being used to transfer data from the **User Service** to the **User Controller**. The `UserDTO` contains only user-related data such as `id`, `name`, `email`, and `createdAt`. Its purpose is simply to carry data between different layers of the application.

The important point highlighted in the diagram is that a DTO contains **data only and no business logic**. It does not perform validations, calculations, or business operations. It acts as a lightweight container that helps exchange data cleanly and safely between components.

> A DTO is a **dumb data container**. It knows nothing about the business. It just carries fields from A to B.

---

## 2. The Problem DTOs Solve

Without DTOs, you might expose your **domain model** (the internal entities) directly to the outside world the API, the database, other services. This creates three serious problems.

### Problem 1: Leaking sensitive data

Your `User` entity has a `passwordHash` field, a `createdAt` timestamp, internal flags like `isDeleted`, and a `role` enum. If you return the raw entity in an API response, all of that leaks out to the client even the fields they were never meant to see.

**RETURNING THE DOMAIN ENTITY DIRECTLY: LEAKS EVERYTHING**

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        UserController controller = new UserController(new UserRepository());
        User user = controller.getUser(101);
        System.out.println("API response: " + user);
        System.out.println("Leaked to the client: passwordHash, role, isDeleted");
    }
}

class User {
    private final long id;
    private final String name;
    private final String email;
    private final String passwordHash;
    private final String role;
    private final boolean isDeleted;

    User(long id, String name, String email, String passwordHash, String role, boolean isDeleted) {
        this.id = id;
        this.name = name;
        this.email = email;
        this.passwordHash = passwordHash;
        this.role = role;
        this.isDeleted = isDeleted;
    }

    @Override
    public String toString() {
        return "{id=" + id + ", name=" + name + ", email=" + email + ", passwordHash=" + passwordHash
                + ", role=" + role + ", isDeleted=" + isDeleted + "}";
    }
}

class UserRepository {
    private final Map<Long, User> users = new HashMap<>();

    UserRepository() {
        users.put(101L, new User(101, "John", "john@example.com", "x7a9b3f1", "USER", false));
    }

    User findById(long id) {
        return users.get(id);
    }
}

class UserController {
    private final UserRepository userRepository;

    UserController(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    // API endpoint returns raw User entity
    public User getUser(long id) {

        return userRepository.findById(id); // sends passwordHash, internalFlags, etc.
    }
}
```

**python**

```python
class User:
    def __init__(self, id, name, email, password_hash, role, is_deleted):
        self.id = id
        self.name = name
        self.email = email
        self.password_hash = password_hash
        self.role = role
        self.is_deleted = is_deleted

    def __str__(self):
        return (
            f"{{id={self.id}, name={self.name}, email={self.email}, "
            f"passwordHash={self.password_hash}, role={self.role}, "
            f"isDeleted={str(self.is_deleted).lower()}}}"
        )


class UserRepository:
    def __init__(self):
        self.users = {101: User(101, "John", "john@example.com", "x7a9b3f1", "USER", False)}

    def find_by_id(self, id):
        return self.users.get(id)


class UserController:
    def __init__(self, user_repository):
        self.user_repository = user_repository

    # API endpoint returns raw User entity
    def get_user(self, id):

        return self.user_repository.find_by_id(id)  # sends passwordHash, internalFlags, etc.


def main():
    controller = UserController(UserRepository())
    user = controller.get_user(101)
    print(f"API response: {user}")
    print("Leaked to the client: passwordHash, role, isDeleted")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <string>

class User {
public:
    long id;
    std::string name;
    std::string email;
    std::string passwordHash;
    std::string role;
    bool isDeleted;

    User(long id, std::string name, std::string email, std::string passwordHash, std::string role, bool isDeleted)
        : id(id), name(std::move(name)), email(std::move(email)),
          passwordHash(std::move(passwordHash)), role(std::move(role)), isDeleted(isDeleted) {}

    std::string toString() const {
        return "{id=" + std::to_string(id) + ", name=" + name + ", email=" + email +
               ", passwordHash=" + passwordHash + ", role=" + role +
               ", isDeleted=" + (isDeleted ? "true" : "false") + "}";
    }
};

class UserRepository {
    std::map<long, User> users;

public:
    UserRepository() {
        users.emplace(101, User(101, "John", "john@example.com", "x7a9b3f1", "USER", false));
    }

    User findById(long id) const {
        return users.at(id);
    }
};

class UserController {
    const UserRepository& userRepository;

public:
    explicit UserController(const UserRepository& repo) : userRepository(repo) {}

    // API endpoint returns raw User entity
    User getUser(long id) {

        return userRepository.findById(id); // sends passwordHash, internalFlags, etc.
    }
};

int main() {
    UserRepository repo;
    UserController controller(repo);
    User user = controller.getUser(101);
    std::cout << "API response: " << user.toString() << "\n";
    std::cout << "Leaked to the client: passwordHash, role, isDeleted\n";
    return 0;
}
```

**javascript**

```javascript
// API endpoint returns raw User entity
public User getUser(long id) {

    return userRepository.findById(id); // sends passwordHash, internalFlags, etc.
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class User
{
    private readonly long id;
    private readonly string name;
    private readonly string email;
    private readonly string passwordHash;
    private readonly string role;
    private readonly bool isDeleted;

    public User(long id, string name, string email, string passwordHash, string role, bool isDeleted)
    {
        this.id = id;
        this.name = name;
        this.email = email;
        this.passwordHash = passwordHash;
        this.role = role;
        this.isDeleted = isDeleted;
    }

    public override string ToString()
    {
        return "{id=" + id + ", name=" + name + ", email=" + email + ", passwordHash=" + passwordHash
            + ", role=" + role + ", isDeleted=" + (isDeleted ? "true" : "false") + "}";
    }
}

class UserRepository
{
    private readonly Dictionary<long, User> users = new Dictionary<long, User>();

    public UserRepository()
    {
        users[101] = new User(101, "John", "john@example.com", "x7a9b3f1", "USER", false);
    }

    public User FindById(long id)
    {
        return users[id];
    }
}

class UserController
{
    private readonly UserRepository userRepository;

    public UserController(UserRepository userRepository)
    {
        this.userRepository = userRepository;
    }

    // API endpoint returns raw User entity
    public User GetUser(long id)
    {

        return userRepository.FindById(id); // sends passwordHash, internalFlags, etc.
    }
}

class Program
{
    static void Main(string[] args)
    {
        UserController controller = new UserController(new UserRepository());
        User user = controller.GetUser(101);
        Console.WriteLine("API response: " + user);
        Console.WriteLine("Leaked to the client: passwordHash, role, isDeleted");
    }
}
```

**go**

```go
package main

import "fmt"

type User struct {
	ID           int64
	Name         string
	Email        string
	PasswordHash string
	Role         string
	IsDeleted    bool
}

func (u User) String() string {
	return fmt.Sprintf("{id=%d, name=%s, email=%s, passwordHash=%s, role=%s, isDeleted=%t}",
		u.ID, u.Name, u.Email, u.PasswordHash, u.Role, u.IsDeleted)
}

type UserRepository struct {
	users map[int64]User
}

func NewUserRepository() *UserRepository {
	return &UserRepository{users: map[int64]User{
		101: {ID: 101, Name: "John", Email: "john@example.com", PasswordHash: "x7a9b3f1", Role: "USER"},
	}}
}

func (r *UserRepository) FindByID(id int64) User {
	return r.users[id]
}

type UserController struct {
	userRepository *UserRepository
}

// API endpoint returns raw User entity
func (c *UserController) GetUser(id int64) User {

	return c.userRepository.FindByID(id) // sends passwordHash, internalFlags, etc.
}

func main() {
	controller := &UserController{userRepository: NewUserRepository()}
	user := controller.GetUser(101)
	fmt.Println("API response: " + user.String())
	fmt.Println("Leaked to the client: passwordHash, role, isDeleted")
}
```

---

### Problem 2: Tight coupling between API and database

If your API response mirrors your database table exactly, changing the database schema (renaming a column, splitting a table) breaks the API contract immediately. Clients are now tightly coupled to your internals.

---

### Problem 3: Accepting too much from clients

If you use the same object for both input and output, a malicious client could send fields they shouldn't be able to set like `id`, `role`, or `createdAt`.

**CLIENT SENDS A USER OBJECT AND SETS THEIR OWN ROLE**

**java**

```java
import java.util.LinkedHashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        Map<String, String> body = new LinkedHashMap<>();
        body.put("name", "Alice");
        body.put("email", "alice@x.com");
        body.put("role", "ADMIN");

        System.out.println("POST /api/users");
        System.out.println(toJson(body));

        User user = bindUser(body);
        System.out.println("Saved user: " + user);
        System.out.println("Role chosen by the client: " + user.getRole());
    }

    static User bindUser(Map<String, String> body) {
        User user = new User();
        if (body.containsKey("name")) user.setName(body.get("name"));
        if (body.containsKey("email")) user.setEmail(body.get("email"));
        if (body.containsKey("role")) user.setRole(body.get("role"));
        return user;
    }

    static String toJson(Map<String, String> body) {
        StringBuilder sb = new StringBuilder("{\n");
        int i = 0;
        for (Map.Entry<String, String> e : body.entrySet()) {
            sb.append("  \"").append(e.getKey()).append("\": \"").append(e.getValue()).append("\"");
            if (++i < body.size()) sb.append(",");
            sb.append("\n");
        }
        return sb.append("}").toString();
    }
}

class User {
    private String name;
    private String email;
    private String role = "USER";

    public void setName(String name) { this.name = name; }
    public void setEmail(String email) { this.email = email; }
    public void setRole(String role) { this.role = role; }
    public String getRole() { return role; }

    @Override
    public String toString() {
        return "name=" + name + ", email=" + email + ", role=" + role;
    }
}
```

**python**

```python
class User:
    def __init__(self):
        self.name = None
        self.email = None
        self.role = "USER"

    def __str__(self):
        return f"name={self.name}, email={self.email}, role={self.role}"


def bindUser(body):
    user = User()
    if "name" in body:
        user.name = body["name"]
    if "email" in body:
        user.email = body["email"]
    if "role" in body:
        user.role = body["role"]
    return user


def to_json(body):
    lines = [f'  "{k}": "{v}"' for k, v in body.items()]
    return "{\n" + ",\n".join(lines) + "\n}"


def main():
    body = {"name": "Alice", "email": "alice@x.com", "role": "ADMIN"}

    print("POST /api/users")
    print(to_json(body))

    user = bindUser(body)
    print(f"Saved user: {user}")
    print(f"Role chosen by the client: {user.role}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <utility>
#include <vector>

using Body = std::vector<std::pair<std::string, std::string>>;

class User {
    std::string name;
    std::string email;
    std::string role = "USER";

public:
    void setName(const std::string& n) { name = n; }
    void setEmail(const std::string& e) { email = e; }
    void setRole(const std::string& r) { role = r; }
    const std::string& getRole() const { return role; }

    std::string toString() const {
        return "name=" + name + ", email=" + email + ", role=" + role;
    }
};

User bindUser(const Body& body) {
    User user;
    for (const auto& kv : body) {
        if (kv.first == "name") user.setName(kv.second);
        if (kv.first == "email") user.setEmail(kv.second);
        if (kv.first == "role") user.setRole(kv.second);
    }
    return user;
}

std::string toJson(const Body& body) {
    std::string out = "{\n";
    for (size_t i = 0; i < body.size(); i++) {
        out += "  \"" + body[i].first + "\": \"" + body[i].second + "\"";
        if (i + 1 < body.size()) out += ",";
        out += "\n";
    }
    return out + "}";
}

int main() {
    Body body = {{"name", "Alice"}, {"email", "alice@x.com"}, {"role", "ADMIN"}};

    std::cout << "POST /api/users\n";
    std::cout << toJson(body) << "\n";

    User user = bindUser(body);
    std::cout << "Saved user: " << user.toString() << "\n";
    std::cout << "Role chosen by the client: " << user.getRole() << "\n";
    return 0;
}
```

**javascript**

```javascript
POST /api/users
{
  "name": "Alice",
  "email": "alice@x.com",
  "role": "ADMIN"    ← client sets their own role — dangerous
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Text;

class User
{
    public string Name { get; set; }
    public string Email { get; set; }
    public string Role { get; set; }

    public User()
    {
        Role = "USER";
    }

    public override string ToString()
    {
        return "name=" + Name + ", email=" + Email + ", role=" + Role;
    }
}

class Program
{
    static User BindUser(List<KeyValuePair<string, string>> body)
    {
        User user = new User();
        foreach (KeyValuePair<string, string> kv in body)
        {
            if (kv.Key == "name") user.Name = kv.Value;
            if (kv.Key == "email") user.Email = kv.Value;
            if (kv.Key == "role") user.Role = kv.Value;
        }
        return user;
    }

    static string ToJson(List<KeyValuePair<string, string>> body)
    {
        StringBuilder sb = new StringBuilder("{\n");
        for (int i = 0; i < body.Count; i++)
        {
            sb.Append("  \"").Append(body[i].Key).Append("\": \"").Append(body[i].Value).Append("\"");
            if (i + 1 < body.Count) sb.Append(",");
            sb.Append("\n");
        }
        return sb.Append("}").ToString();
    }

    static void Main(string[] args)
    {
        List<KeyValuePair<string, string>> body = new List<KeyValuePair<string, string>>
        {
            new KeyValuePair<string, string>("name", "Alice"),
            new KeyValuePair<string, string>("email", "alice@x.com"),
            new KeyValuePair<string, string>("role", "ADMIN")
        };

        Console.WriteLine("POST /api/users");
        Console.WriteLine(ToJson(body));

        User user = BindUser(body);
        Console.WriteLine("Saved user: " + user);
        Console.WriteLine("Role chosen by the client: " + user.Role);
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

type Field struct {
	Key   string
	Value string
}

type User struct {
	Name  string
	Email string
	Role  string
}

func (u User) String() string {
	return "name=" + u.Name + ", email=" + u.Email + ", role=" + u.Role
}

func bindUser(body []Field) User {
	user := User{Role: "USER"}
	for _, f := range body {
		switch f.Key {
		case "name":
			user.Name = f.Value
		case "email":
			user.Email = f.Value
		case "role":
			user.Role = f.Value
		}
	}
	return user
}

func toJSON(body []Field) string {
	var sb strings.Builder
	sb.WriteString("{\n")
	for i, f := range body {
		sb.WriteString("  \"" + f.Key + "\": \"" + f.Value + "\"")
		if i+1 < len(body) {
			sb.WriteString(",")
		}
		sb.WriteString("\n")
	}
	sb.WriteString("}")
	return sb.String()
}

func main() {
	body := []Field{{"name", "Alice"}, {"email", "alice@x.com"}, {"role", "ADMIN"}}

	fmt.Println("POST /api/users")
	fmt.Println(toJSON(body))

	user := bindUser(body)
	fmt.Println("Saved user: " + user.String())
	fmt.Println("Role chosen by the client: " + user.Role)
}
```

**DTO ONLY EXPOSES WHAT YOU WANT TO ACCEPT**

**java**

```java
import java.util.LinkedHashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        Map<String, String> body = new LinkedHashMap<>();
        body.put("name", "Alice");
        body.put("email", "alice@x.com");

        System.out.println("POST /api/users");
        System.out.println(toJson(body));

        CreateUserRequestDTO dto = new CreateUserRequestDTO(body.get("name"), body.get("email"));
        User user = new UserService().create(dto);
        System.out.println("Saved user: " + user);
        System.out.println("Role set by the server: " + user.getRole());
    }

    static String toJson(Map<String, String> body) {
        StringBuilder sb = new StringBuilder("{\n");
        int i = 0;
        for (Map.Entry<String, String> e : body.entrySet()) {
            sb.append("  \"").append(e.getKey()).append("\": \"").append(e.getValue()).append("\"");
            if (++i < body.size()) sb.append(",");
            sb.append("\n");
        }
        return sb.append("}").toString();
    }
}

class CreateUserRequestDTO {
    private final String name;
    private final String email;

    CreateUserRequestDTO(String name, String email) {
        this.name = name;
        this.email = email;
    }

    public String name() { return name; }
    public String email() { return email; }
}

class User {
    private final String name;
    private final String email;
    private final String role;

    User(String name, String email, String role) {
        this.name = name;
        this.email = email;
        this.role = role;
    }

    public String getRole() { return role; }

    @Override
    public String toString() {
        return "name=" + name + ", email=" + email + ", role=" + role;
    }
}

class UserService {
    public User create(CreateUserRequestDTO dto) {
        return new User(dto.name(), dto.email(), "USER");
    }
}
```

**python**

```python
from dataclasses import dataclass


@dataclass(frozen=True)
class CreateUserRequestDTO:
    name: str
    email: str


class User:
    def __init__(self, name, email, role):
        self.name = name
        self.email = email
        self.role = role

    def __str__(self):
        return f"name={self.name}, email={self.email}, role={self.role}"


class UserService:
    def create(self, dto):
        return User(dto.name, dto.email, "USER")


def to_json(body):
    lines = [f'  "{k}": "{v}"' for k, v in body.items()]
    return "{\n" + ",\n".join(lines) + "\n}"


def main():
    body = {"name": "Alice", "email": "alice@x.com"}

    print("POST /api/users")
    print(to_json(body))

    dto = CreateUserRequestDTO(body["name"], body["email"])
    user = UserService().create(dto)
    print(f"Saved user: {user}")
    print(f"Role set by the server: {user.role}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <utility>
#include <vector>

using Body = std::vector<std::pair<std::string, std::string>>;

struct CreateUserRequestDTO {
    std::string name;
    std::string email;
};

class User {
    std::string name;
    std::string email;
    std::string role;

public:
    User(std::string name, std::string email, std::string role)
        : name(std::move(name)), email(std::move(email)), role(std::move(role)) {}

    const std::string& getRole() const { return role; }

    std::string toString() const {
        return "name=" + name + ", email=" + email + ", role=" + role;
    }
};

class UserService {
public:
    User create(const CreateUserRequestDTO& dto) {
        return User(dto.name, dto.email, "USER");
    }
};

std::string toJson(const Body& body) {
    std::string out = "{\n";
    for (size_t i = 0; i < body.size(); i++) {
        out += "  \"" + body[i].first + "\": \"" + body[i].second + "\"";
        if (i + 1 < body.size()) out += ",";
        out += "\n";
    }
    return out + "}";
}

int main() {
    Body body = {{"name", "Alice"}, {"email", "alice@x.com"}};

    std::cout << "POST /api/users\n";
    std::cout << toJson(body) << "\n";

    CreateUserRequestDTO dto{body[0].second, body[1].second};
    User user = UserService().create(dto);
    std::cout << "Saved user: " << user.toString() << "\n";
    std::cout << "Role set by the server: " << user.getRole() << "\n";
    return 0;
}
```

**javascript**

```javascript
POST /api/users
{
  "name": "Alice",
  "email": "alice@x.com"   ← role is set server-side, never accepted from client
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Text;

class CreateUserRequestDTO
{
    public string Name { get; private set; }
    public string Email { get; private set; }

    public CreateUserRequestDTO(string name, string email)
    {
        Name = name;
        Email = email;
    }
}

class User
{
    public string Name { get; private set; }
    public string Email { get; private set; }
    public string Role { get; private set; }

    public User(string name, string email, string role)
    {
        Name = name;
        Email = email;
        Role = role;
    }

    public override string ToString()
    {
        return "name=" + Name + ", email=" + Email + ", role=" + Role;
    }
}

class UserService
{
    public User Create(CreateUserRequestDTO dto)
    {
        return new User(dto.Name, dto.Email, "USER");
    }
}

class Program
{
    static string ToJson(List<KeyValuePair<string, string>> body)
    {
        StringBuilder sb = new StringBuilder("{\n");
        for (int i = 0; i < body.Count; i++)
        {
            sb.Append("  \"").Append(body[i].Key).Append("\": \"").Append(body[i].Value).Append("\"");
            if (i + 1 < body.Count) sb.Append(",");
            sb.Append("\n");
        }
        return sb.Append("}").ToString();
    }

    static void Main(string[] args)
    {
        List<KeyValuePair<string, string>> body = new List<KeyValuePair<string, string>>
        {
            new KeyValuePair<string, string>("name", "Alice"),
            new KeyValuePair<string, string>("email", "alice@x.com")
        };

        Console.WriteLine("POST /api/users");
        Console.WriteLine(ToJson(body));

        CreateUserRequestDTO dto = new CreateUserRequestDTO(body[0].Value, body[1].Value);
        User user = new UserService().Create(dto);
        Console.WriteLine("Saved user: " + user);
        Console.WriteLine("Role set by the server: " + user.Role);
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

type Field struct {
	Key   string
	Value string
}

type CreateUserRequestDTO struct {
	Name  string
	Email string
}

type User struct {
	Name  string
	Email string
	Role  string
}

func (u User) String() string {
	return "name=" + u.Name + ", email=" + u.Email + ", role=" + u.Role
}

type UserService struct{}

func (s UserService) Create(dto CreateUserRequestDTO) User {
	return User{Name: dto.Name, Email: dto.Email, Role: "USER"}
}

func toJSON(body []Field) string {
	var sb strings.Builder
	sb.WriteString("{\n")
	for i, f := range body {
		sb.WriteString("  \"" + f.Key + "\": \"" + f.Value + "\"")
		if i+1 < len(body) {
			sb.WriteString(",")
		}
		sb.WriteString("\n")
	}
	sb.WriteString("}")
	return sb.String()
}

func main() {
	body := []Field{{"name", "Alice"}, {"email", "alice@x.com"}}

	fmt.Println("POST /api/users")
	fmt.Println(toJSON(body))

	dto := CreateUserRequestDTO{Name: body[0].Value, Email: body[1].Value}
	user := UserService{}.Create(dto)
	fmt.Println("Saved user: " + user.String())
	fmt.Println("Role set by the server: " + user.Role)
}
```

---

**ANALOGY: THE RESTAURANT MENU**

A restaurant has a full inventory list in the kitchen every ingredient, cost price, supplier, expiry date. The menu the customer sees is a curated subset: dish name, description, price. The menu is a DTO. The inventory is the domain model. Customers never see the kitchen's internal list only what the restaurant chooses to expose.

---

## 3. DTO vs Domain Model

| ASPECT | DOMAIN MODEL (ENTITY) | DTO |
|---|---|---|
| Purpose | Represents business concepts and rules | Carries data between layers |
| Has business logic | Yes, validation, calculations, state | No, just fields |
| Has identity (ID)? | Yes, unique ID | Sometimes (if exposing ID to client) |
| Mutable? | Yes, state changes over lifecycle | Often immutable (especially responses) |
| Where it lives | Service/domain layer | Controller/API boundary |
| Exposed to outside? | Never directly | Yes, this is its whole purpose |
| Coupled to DB schema? | Often yes | Never, decoupled by design |

---

## 4. DTO Mapping

This diagram shows the process of converting an Entity into a DTO before sending data to the client**.

The **User Entity** retrieved from the database contains everything related to the user, including public data, internal fields, sensitive information, and business logic. However, clients do not need access to all of this information.

Before sending the data in an API response, the application performs **DTO Mapping**, where only the required fields are copied from the Entity into a **UserResponseDTO**. In this example, the DTO contains only `id`, `name`, `email`, and `createdAt`.

The API then returns the DTO instead of the Entity. This ensures that internal details, sensitive data, and business logic remain hidden from clients while exposing only the information that should be publicly available.

**In short:**

> **Database → Entity (all data) → DTO Mapping → Response DTO (required data only) → API Response**.

---

## 5. DTO in the Request-Response Flow

DTOs sit at the boundary of your system they're the first thing that receives incoming data and the last thing that goes out. Everything in the middle works with domain models.

![image.png](../images/dtos/1780651753071-591990019.png)

**Request DTOs and Response DTOs are used in a typical API request lifecycle.**

When a client sends a request, it does not directly send data to the database or service layer. Instead, the request data is first captured in a **Request DTO**, which contains only the information needed from the client, such as `name`, `email`, and `password`.

The **Controller** receives this Request DTO and passes it to the **Service** layer. The service contains the business logic and interacts with the database to create, update, or retrieve data.

After the operation is completed, the service does not return the database entity directly. Instead, it creates a **Response DTO** containing only the fields that should be exposed to the client, such as `id`, `name`, `email`, and `createdAt`.

**Finally**, the controller converts the Response DTO into JSON and sends it back to the client.

The main idea is that:

- **Request DTO** defines what data the client can send.
- **Response DTO** defines what data the client can receive.
- **Service** contains the business logic.
- **Database entities stay hidden from the outside world.**

****

****Flow: **Client → Request DTO → Controller → Service → Database → Response DTO → Client.**

> The key insight: **domain models never cross the boundary**. They stay inside the service layer. DTOs are created at the boundary converted from domain models on the way out, and converted to domain models on the way in.

---

## 6. Writing a DTO in Java

A DTO should be simple. Fields, constructor, getters. No business logic. Here's how to write them three different ways from verbose to modern.

**Traditional class (Java 8+)**

**java**

```java
public class Main {
    public static void main(String[] args) {
        UserResponseDTO dto = new UserResponseDTO("101", "John", "john@example.com", "2025-01-01");
        System.out.println("id: " + dto.getId());
        System.out.println("name: " + dto.getName());
        System.out.println("email: " + dto.getEmail());
        System.out.println("createdAt: " + dto.getCreatedAt());
    }
}

class UserResponseDTO {
    private final String id;
    private final String name;
    private final String email;
    private final String createdAt;

    public UserResponseDTO(String id, String name, String email, String createdAt) {
        this.id        = id;
        this.name      = name;
        this.email     = email;
        this.createdAt = createdAt;
    }

    public String getId()        { return id; }
    public String getName()      { return name; }
    public String getEmail()     { return email; }
    public String getCreatedAt() { return createdAt; }
    // No setters — response DTOs are immutable
    // No business logic — no validate(), no calculate()
}
```

**python**

```python
class UserResponseDTO:
    __slots__ = ("_id", "_name", "_email", "_created_at")

    def __init__(self, id, name, email, created_at):
        self._id = id
        self._name = name
        self._email = email
        self._created_at = created_at

    @property
    def id(self):
        return self._id

    @property
    def name(self):
        return self._name

    @property
    def email(self):
        return self._email

    @property
    def created_at(self):
        return self._created_at
    # No setters, response DTOs are immutable
    # No business logic, no validate(), no calculate()


def main():
    dto = UserResponseDTO("101", "John", "john@example.com", "2025-01-01")
    print(f"id: {dto.id}")
    print(f"name: {dto.name}")
    print(f"email: {dto.email}")
    print(f"createdAt: {dto.created_at}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <utility>

class UserResponseDTO {
    const std::string id_;
    const std::string name_;
    const std::string email_;
    const std::string createdAt_;

public:
    UserResponseDTO(std::string id, std::string name,
                    std::string email, std::string createdAt)
        : id_(std::move(id)),
          name_(std::move(name)),
          email_(std::move(email)),
          createdAt_(std::move(createdAt)) {}

    const std::string& id() const        { return id_; }
    const std::string& name() const      { return name_; }
    const std::string& email() const     { return email_; }
    const std::string& createdAt() const { return createdAt_; }
    // No setters, response DTOs are immutable
    // No business logic, no validate(), no calculate()
};

int main() {
    UserResponseDTO dto("101", "John", "john@example.com", "2025-01-01");
    std::cout << "id: " << dto.id() << "\n";
    std::cout << "name: " << dto.name() << "\n";
    std::cout << "email: " << dto.email() << "\n";
    std::cout << "createdAt: " << dto.createdAt() << "\n";
    return 0;
}
```

**javascript**

```javascript
public class UserResponseDTO {
    private final String id;
    private final String name;
    private final String email;
    private final String createdAt;

    public UserResponseDTO(String id, String name, String email, String createdAt) {
        this.id        = id;
        this.name      = name;
        this.email     = email;
        this.createdAt = createdAt;
    }

    public String getId()        { return id; }
    public String getName()      { return name; }
    public String getEmail()     { return email; }
    public String getCreatedAt() { return createdAt; }
    // No setters — response DTOs are immutable
    // No business logic — no validate(), no calculate()
}
```

**csharp**

```csharp
using System;

class UserResponseDTO
{
    private readonly string id;
    private readonly string name;
    private readonly string email;
    private readonly string createdAt;

    public UserResponseDTO(string id, string name, string email, string createdAt)
    {
        this.id        = id;
        this.name      = name;
        this.email     = email;
        this.createdAt = createdAt;
    }

    public string Id        { get { return id; } }
    public string Name      { get { return name; } }
    public string Email     { get { return email; } }
    public string CreatedAt { get { return createdAt; } }
    // No setters, response DTOs are immutable
    // No business logic, no validate(), no calculate()
}

class Program
{
    static void Main(string[] args)
    {
        UserResponseDTO dto = new UserResponseDTO("101", "John", "john@example.com", "2025-01-01");
        Console.WriteLine("id: " + dto.Id);
        Console.WriteLine("name: " + dto.Name);
        Console.WriteLine("email: " + dto.Email);
        Console.WriteLine("createdAt: " + dto.CreatedAt);
    }
}
```

**go**

```go
package main

import "fmt"

type UserResponseDTO struct {
	id        string
	name      string
	email     string
	createdAt string
}

func NewUserResponseDTO(id, name, email, createdAt string) UserResponseDTO {
	return UserResponseDTO{id: id, name: name, email: email, createdAt: createdAt}
}

func (d UserResponseDTO) ID() string        { return d.id }
func (d UserResponseDTO) Name() string      { return d.name }
func (d UserResponseDTO) Email() string     { return d.email }
func (d UserResponseDTO) CreatedAt() string { return d.createdAt }

// No setters, response DTOs are immutable
// No business logic, no validate(), no calculate()

func main() {
	dto := NewUserResponseDTO("101", "John", "john@example.com", "2025-01-01")
	fmt.Println("id: " + dto.ID())
	fmt.Println("name: " + dto.Name())
	fmt.Println("email: " + dto.Email())
	fmt.Println("createdAt: " + dto.CreatedAt())
}
```

we'll use **Java** to implement DTOs because it is widely used in enterprise applications. However, the underlying concept is not specific to Java.

Whether you use C#, Go, Python, TypeScript, Kotlin, Rust, or any other language, the purpose and structure of a DTO remain the same. Only the syntax changes.

A DTO is simply a lightweight object used to transfer data between different layers of an application without containing business logic.

This means that while the examples below are written in Java, the same principles apply to DTOs in every programming language.

---

## 7. Mapping Between DTO and Domain Model

DTOs don't map themselves something has to do the conversion. There are three approaches: manual mapping, a mapper class, or a library like MapStruct.

**1. Manual mapping simple and explicit**

**java**

```java
import java.time.LocalDate;
import java.util.UUID;

public class Main {
    public static void main(String[] args) {
        User saved = new User(UUID.fromString("00000000-0000-0000-0000-000000000101"), "John",
                "john@example.com", hashPassword("password123"), Role.USER, LocalDate.of(2025, 1, 1));
        UserResponseDTO response = toDTO(saved);
        System.out.println("Response DTO: id=" + response.getId() + ", name=" + response.getName()
                + ", email=" + response.getEmail() + ", createdAt=" + response.getCreatedAt());

        CreateUserRequestDTO request = new CreateUserRequestDTO("Alice", "alice@x.com", "secret123");
        User created = toDomain(request);
        System.out.println("Domain user: name=" + created.getName() + ", email=" + created.getEmail()
                + ", passwordHash=" + created.getPasswordHash() + ", role=" + created.getRole());
    }

    // In the controller or a mapper class
    public static UserResponseDTO toDTO(User user) {
        return new UserResponseDTO(
            user.getId().toString(),
            user.getName(),
            user.getEmail(),
            user.getCreatedAt().toString()
            // passwordHash, role, isDeleted → omitted on purpose
        );
    }

    public static User toDomain(CreateUserRequestDTO dto) {
        return new User(
            UUID.randomUUID(),
            dto.name(),
            dto.email(),
            hashPassword(dto.password()),  // transform on the way in
            Role.USER                       // always set server-side
        );
    }

    static String hashPassword(String password) {
        return "hash_" + Integer.toHexString(password.hashCode());
    }
}

enum Role { USER, ADMIN }

class User {
    private final UUID id;
    private final String name;
    private final String email;
    private final String passwordHash;
    private final Role role;
    private final LocalDate createdAt;
    private boolean isDeleted;

    User(UUID id, String name, String email, String passwordHash, Role role) {
        this(id, name, email, passwordHash, role, LocalDate.now());
    }

    User(UUID id, String name, String email, String passwordHash, Role role, LocalDate createdAt) {
        this.id = id;
        this.name = name;
        this.email = email;
        this.passwordHash = passwordHash;
        this.role = role;
        this.createdAt = createdAt;
        this.isDeleted = false;
    }

    public UUID getId() { return id; }
    public String getName() { return name; }
    public String getEmail() { return email; }
    public String getPasswordHash() { return passwordHash; }
    public Role getRole() { return role; }
    public LocalDate getCreatedAt() { return createdAt; }
    public boolean isDeleted() { return isDeleted; }
}

class CreateUserRequestDTO {
    private final String name;
    private final String email;
    private final String password;

    CreateUserRequestDTO(String name, String email, String password) {
        this.name = name;
        this.email = email;
        this.password = password;
    }

    public String name() { return name; }
    public String email() { return email; }
    public String password() { return password; }
}

class UserResponseDTO {
    private final String id;
    private final String name;
    private final String email;
    private final String createdAt;

    UserResponseDTO(String id, String name, String email, String createdAt) {
        this.id = id;
        this.name = name;
        this.email = email;
        this.createdAt = createdAt;
    }

    public String getId() { return id; }
    public String getName() { return name; }
    public String getEmail() { return email; }
    public String getCreatedAt() { return createdAt; }
}
```

**python**

```python
import uuid
from dataclasses import dataclass
from datetime import date
from enum import Enum


class Role(Enum):
    USER = "USER"
    ADMIN = "ADMIN"


class User:
    def __init__(self, id, name, email, password_hash, role, created_at=None):
        self.id = id
        self.name = name
        self.email = email
        self.password_hash = password_hash
        self.role = role
        self.created_at = created_at or date.today()
        self.is_deleted = False


@dataclass(frozen=True)
class CreateUserRequestDTO:
    name: str
    email: str
    password: str


@dataclass(frozen=True)
class UserResponseDTO:
    id: str
    name: str
    email: str
    created_at: str


def hash_password(password):
    h = 0
    for c in password:
        h = (31 * h + ord(c)) & 0xFFFFFFFF
    return f"hash_{h:x}"


# In the controller or a mapper module
def to_dto(user):
    return UserResponseDTO(
        str(user.id),
        user.name,
        user.email,
        str(user.created_at),
        # passwordHash, role, isDeleted are omitted on purpose
    )


def to_domain(dto):
    return User(
        uuid.uuid4(),
        dto.name,
        dto.email,
        hash_password(dto.password),  # transform on the way in
        Role.USER,                    # always set server side
    )


def main():
    saved = User(uuid.UUID("00000000-0000-0000-0000-000000000101"), "John",
                 "john@example.com", hash_password("password123"), Role.USER, date(2025, 1, 1))
    response = to_dto(saved)
    print(f"Response DTO: id={response.id}, name={response.name}, "
          f"email={response.email}, createdAt={response.created_at}")

    request = CreateUserRequestDTO("Alice", "alice@x.com", "secret123")
    created = to_domain(request)
    print(f"Domain user: name={created.name}, email={created.email}, "
          f"passwordHash={created.password_hash}, role={created.role.value}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <cstdint>
#include <cstdio>
#include <ctime>
#include <iostream>
#include <random>
#include <sstream>
#include <string>
#include <utility>

enum class Role { USER, ADMIN };

std::string roleName(Role r) {
    return r == Role::USER ? "USER" : "ADMIN";
}

class Uuid {
    std::string value;

    explicit Uuid(std::string v) : value(std::move(v)) {}

public:
    static Uuid fromString(const std::string& s) { return Uuid(s); }

    static Uuid random() {
        std::random_device rd;
        std::mt19937 gen(rd());
        std::uniform_int_distribution<int> dist(0, 15);
        const char* hex = "0123456789abcdef";
        std::string s;
        for (int i = 0; i < 32; i++) {
            if (i == 8 || i == 12 || i == 16 || i == 20) s += '-';
            s += hex[dist(gen)];
        }
        return Uuid(s);
    }

    const std::string& toString() const { return value; }
};

struct Date {
    int year;
    int month;
    int day;

    static Date today() {
        std::time_t t = std::time(nullptr);
        std::tm* tm = std::localtime(&t);
        return Date{tm->tm_year + 1900, tm->tm_mon + 1, tm->tm_mday};
    }
};

std::string formatTimestamp(const Date& d) {
    char buf[16];
    std::snprintf(buf, sizeof(buf), "%04d-%02d-%02d", d.year, d.month, d.day);
    return buf;
}

class User {
    Uuid id_;
    std::string name_;
    std::string email_;
    std::string passwordHash_;
    Role role_;
    Date createdAt_;
    bool isDeleted_ = false;

public:
    User(Uuid id, std::string name, std::string email, std::string passwordHash, Role role)
        : User(std::move(id), std::move(name), std::move(email), std::move(passwordHash), role, Date::today()) {}

    User(Uuid id, std::string name, std::string email, std::string passwordHash, Role role, Date createdAt)
        : id_(std::move(id)), name_(std::move(name)), email_(std::move(email)),
          passwordHash_(std::move(passwordHash)), role_(role), createdAt_(createdAt) {}

    const Uuid& id() const { return id_; }
    const std::string& name() const { return name_; }
    const std::string& email() const { return email_; }
    const std::string& passwordHash() const { return passwordHash_; }
    Role role() const { return role_; }
    const Date& createdAt() const { return createdAt_; }
    bool isDeleted() const { return isDeleted_; }
};

struct CreateUserRequestDTO {
    std::string name;
    std::string email;
    std::string password;
};

class UserResponseDTO {
    std::string id_;
    std::string name_;
    std::string email_;
    std::string createdAt_;

public:
    UserResponseDTO(std::string id, std::string name, std::string email, std::string createdAt)
        : id_(std::move(id)), name_(std::move(name)), email_(std::move(email)), createdAt_(std::move(createdAt)) {}

    const std::string& id() const { return id_; }
    const std::string& name() const { return name_; }
    const std::string& email() const { return email_; }
    const std::string& createdAt() const { return createdAt_; }
};

std::string hashPassword(const std::string& password) {
    std::uint32_t h = 0;
    for (unsigned char c : password) h = 31 * h + c;
    std::ostringstream out;
    out << "hash_" << std::hex << h;
    return out.str();
}

// In the controller or a mapper file
UserResponseDTO toDTO(const User& user) {
    return UserResponseDTO(
        user.id().toString(),
        user.name(),
        user.email(),
        formatTimestamp(user.createdAt())
        // passwordHash, role, isDeleted are omitted on purpose
    );
}

User toDomain(const CreateUserRequestDTO& dto) {
    return User(
        Uuid::random(),
        dto.name,
        dto.email,
        hashPassword(dto.password),   // transform on the way in
        Role::USER                    // always set server side
    );
}

int main() {
    User saved(Uuid::fromString("00000000-0000-0000-0000-000000000101"), "John",
               "john@example.com", hashPassword("password123"), Role::USER, Date{2025, 1, 1});
    UserResponseDTO response = toDTO(saved);
    std::cout << "Response DTO: id=" << response.id() << ", name=" << response.name()
              << ", email=" << response.email() << ", createdAt=" << response.createdAt() << "\n";

    CreateUserRequestDTO request{"Alice", "alice@x.com", "secret123"};
    User created = toDomain(request);
    std::cout << "Domain user: name=" << created.name() << ", email=" << created.email()
              << ", passwordHash=" << created.passwordHash() << ", role=" << roleName(created.role()) << "\n";
    return 0;
}
```

**javascript**

```javascript
// In the controller or a mapper class
public static UserResponseDTO toDTO(User user) {
    return new UserResponseDTO(
        user.getId().toString(),
        user.getName(),
        user.getEmail(),
        user.getCreatedAt().toString()
        // passwordHash, role, isDeleted → omitted on purpose
    );
}

public static User toDomain(CreateUserRequestDTO dto) {
    return new User(
        UUID.randomUUID(),
        dto.name(),
        dto.email(),
        hashPassword(dto.password()),  // transform on the way in
        Role.USER                       // always set server-side
    );
}
```

**csharp**

```csharp
using System;

enum Role { USER, ADMIN }

class User
{
    public Guid Id { get; private set; }
    public string Name { get; private set; }
    public string Email { get; private set; }
    public string PasswordHash { get; private set; }
    public Role Role { get; private set; }
    public DateTime CreatedAt { get; private set; }
    public bool IsDeleted { get; private set; }

    public User(Guid id, string name, string email, string passwordHash, Role role)
        : this(id, name, email, passwordHash, role, DateTime.Today)
    {
    }

    public User(Guid id, string name, string email, string passwordHash, Role role, DateTime createdAt)
    {
        Id = id;
        Name = name;
        Email = email;
        PasswordHash = passwordHash;
        Role = role;
        CreatedAt = createdAt;
        IsDeleted = false;
    }
}

class CreateUserRequestDTO
{
    public string Name { get; private set; }
    public string Email { get; private set; }
    public string Password { get; private set; }

    public CreateUserRequestDTO(string name, string email, string password)
    {
        Name = name;
        Email = email;
        Password = password;
    }
}

class UserResponseDTO
{
    public string Id { get; private set; }
    public string Name { get; private set; }
    public string Email { get; private set; }
    public string CreatedAt { get; private set; }

    public UserResponseDTO(string id, string name, string email, string createdAt)
    {
        Id = id;
        Name = name;
        Email = email;
        CreatedAt = createdAt;
    }
}

class Program
{
    static void Main(string[] args)
    {
        User saved = new User(Guid.Parse("00000000-0000-0000-0000-000000000101"), "John",
            "john@example.com", HashPassword("password123"), Role.USER, new DateTime(2025, 1, 1));
        UserResponseDTO response = ToDTO(saved);
        Console.WriteLine("Response DTO: id=" + response.Id + ", name=" + response.Name
            + ", email=" + response.Email + ", createdAt=" + response.CreatedAt);

        CreateUserRequestDTO request = new CreateUserRequestDTO("Alice", "alice@x.com", "secret123");
        User created = ToDomain(request);
        Console.WriteLine("Domain user: name=" + created.Name + ", email=" + created.Email
            + ", passwordHash=" + created.PasswordHash + ", role=" + created.Role);
    }

    // In the controller or a mapper class
    public static UserResponseDTO ToDTO(User user)
    {
        return new UserResponseDTO(
            user.Id.ToString(),
            user.Name,
            user.Email,
            user.CreatedAt.ToString("yyyy-MM-dd")
            // passwordHash, role, isDeleted are omitted on purpose
        );
    }

    public static User ToDomain(CreateUserRequestDTO dto)
    {
        return new User(
            Guid.NewGuid(),
            dto.Name,
            dto.Email,
            HashPassword(dto.Password),  // transform on the way in
            Role.USER                     // always set server side
        );
    }

    static string HashPassword(string password)
    {
        uint h = 0;
        foreach (char c in password)
        {
            unchecked { h = 31 * h + c; }
        }
        return "hash_" + h.ToString("x");
    }
}
```

**go**

```go
package main

import (
	"crypto/rand"
	"fmt"
	"time"
)

type Role string

const (
	RoleUser  Role = "USER"
	RoleAdmin Role = "ADMIN"
)

type UUID string

func randomUUID() UUID {
	b := make([]byte, 16)
	rand.Read(b)
	return UUID(fmt.Sprintf("%x-%x-%x-%x-%x", b[0:4], b[4:6], b[6:8], b[8:10], b[10:16]))
}

type User struct {
	ID           UUID
	Name         string
	Email        string
	PasswordHash string
	Role         Role
	CreatedAt    time.Time
	IsDeleted    bool
}

func NewUser(id UUID, name, email, passwordHash string, role Role) User {
	return User{ID: id, Name: name, Email: email, PasswordHash: passwordHash, Role: role, CreatedAt: time.Now()}
}

type CreateUserRequestDTO struct {
	Name     string
	Email    string
	Password string
}

type UserResponseDTO struct {
	ID        string
	Name      string
	Email     string
	CreatedAt string
}

func hashPassword(password string) string {
	var h uint32
	for _, c := range []byte(password) {
		h = 31*h + uint32(c)
	}
	return fmt.Sprintf("hash_%x", h)
}

// In the controller or a mapper file
func toDTO(user User) UserResponseDTO {
	return UserResponseDTO{
		ID:        string(user.ID),
		Name:      user.Name,
		Email:     user.Email,
		CreatedAt: user.CreatedAt.Format("2006-01-02"),
		// passwordHash, role, isDeleted are omitted on purpose
	}
}

func toDomain(dto CreateUserRequestDTO) User {
	return NewUser(
		randomUUID(),
		dto.Name,
		dto.Email,
		hashPassword(dto.Password), // transform on the way in
		RoleUser,                   // always set server side
	)
}

func main() {
	saved := User{
		ID:           UUID("00000000-0000-0000-0000-000000000101"),
		Name:         "John",
		Email:        "john@example.com",
		PasswordHash: hashPassword("password123"),
		Role:         RoleUser,
		CreatedAt:    time.Date(2025, 1, 1, 0, 0, 0, 0, time.UTC),
	}
	response := toDTO(saved)
	fmt.Printf("Response DTO: id=%s, name=%s, email=%s, createdAt=%s\n",
		response.ID, response.Name, response.Email, response.CreatedAt)

	request := CreateUserRequestDTO{Name: "Alice", Email: "alice@x.com", Password: "secret123"}
	created := toDomain(request)
	fmt.Printf("Domain user: name=%s, email=%s, passwordHash=%s, role=%s\n",
		created.Name, created.Email, created.PasswordHash, created.Role)
}
```

**2. Dedicated mapper class **

**java**

```java
import java.time.LocalDate;
import java.util.Arrays;
import java.util.List;
import java.util.UUID;
import static java.util.stream.Collectors.toList;

public class Main {
    public static void main(String[] args) {
        List<User> users = Arrays.asList(
            new User(UUID.fromString("00000000-0000-0000-0000-000000000101"), "John",
                    "john@example.com", "hash_53ab39b7", Role.USER, LocalDate.of(2025, 1, 1)),
            new User(UUID.fromString("00000000-0000-0000-0000-000000000102"), "Priya",
                    "priya@example.com", "hash_1a2b3c4d", Role.ADMIN, LocalDate.of(2025, 2, 14))
        );
        for (UserResponseDTO dto : UserMapper.toResponseList(users)) {
            System.out.println("Response DTO: id=" + dto.getId() + ", name=" + dto.getName()
                    + ", email=" + dto.getEmail() + ", createdAt=" + dto.getCreatedAt());
        }

        User created = UserMapper.toDomain(new CreateUserRequestDTO("Alice", "alice@x.com", "secret123"));
        System.out.println("Domain user: name=" + created.getName() + ", email=" + created.getEmail()
                + ", passwordHash=" + created.getPasswordHash() + ", role=" + created.getRole());
    }
}

class UserMapper {

    public static UserResponseDTO toResponse(User user) {
        return new UserResponseDTO(
            user.getId().toString(),
            user.getName(),
            user.getEmail(),
            user.getCreatedAt().toString()
        );
    }

    public static List<UserResponseDTO> toResponseList(List<User> users) {
        return users.stream()
                    .map(UserMapper::toResponse)
                    .collect(toList());
    }

    public static User toDomain(CreateUserRequestDTO dto) {
        return new User(UUID.randomUUID(), dto.name(), dto.email(),
                        hashPassword(dto.password()), Role.USER);
    }

    private static String hashPassword(String password) {
        return "hash_" + Integer.toHexString(password.hashCode());
    }
}

enum Role { USER, ADMIN }

class User {
    private final UUID id;
    private final String name;
    private final String email;
    private final String passwordHash;
    private final Role role;
    private final LocalDate createdAt;
    private boolean isDeleted;

    User(UUID id, String name, String email, String passwordHash, Role role) {
        this(id, name, email, passwordHash, role, LocalDate.now());
    }

    User(UUID id, String name, String email, String passwordHash, Role role, LocalDate createdAt) {
        this.id = id;
        this.name = name;
        this.email = email;
        this.passwordHash = passwordHash;
        this.role = role;
        this.createdAt = createdAt;
        this.isDeleted = false;
    }

    public UUID getId() { return id; }
    public String getName() { return name; }
    public String getEmail() { return email; }
    public String getPasswordHash() { return passwordHash; }
    public Role getRole() { return role; }
    public LocalDate getCreatedAt() { return createdAt; }
    public boolean isDeleted() { return isDeleted; }
}

class CreateUserRequestDTO {
    private final String name;
    private final String email;
    private final String password;

    CreateUserRequestDTO(String name, String email, String password) {
        this.name = name;
        this.email = email;
        this.password = password;
    }

    public String name() { return name; }
    public String email() { return email; }
    public String password() { return password; }
}

class UserResponseDTO {
    private final String id;
    private final String name;
    private final String email;
    private final String createdAt;

    UserResponseDTO(String id, String name, String email, String createdAt) {
        this.id = id;
        this.name = name;
        this.email = email;
        this.createdAt = createdAt;
    }

    public String getId() { return id; }
    public String getName() { return name; }
    public String getEmail() { return email; }
    public String getCreatedAt() { return createdAt; }
}
```

**python**

```python
import uuid
from dataclasses import dataclass
from datetime import date
from enum import Enum


class Role(Enum):
    USER = "USER"
    ADMIN = "ADMIN"


class User:
    def __init__(self, id, name, email, password_hash, role, created_at=None):
        self.id = id
        self.name = name
        self.email = email
        self.password_hash = password_hash
        self.role = role
        self.created_at = created_at or date.today()
        self.is_deleted = False


@dataclass(frozen=True)
class CreateUserRequestDTO:
    name: str
    email: str
    password: str


@dataclass(frozen=True)
class UserResponseDTO:
    id: str
    name: str
    email: str
    created_at: str


class UserMapper:

    @staticmethod
    def to_response(user):
        return UserResponseDTO(
            str(user.id),
            user.name,
            user.email,
            str(user.created_at),
        )

    @staticmethod
    def to_response_list(users):
        return [UserMapper.to_response(u) for u in users]

    @staticmethod
    def to_domain(dto):
        return User(uuid.uuid4(), dto.name, dto.email,
                    UserMapper._hash_password(dto.password), Role.USER)

    @staticmethod
    def _hash_password(password):
        h = 0
        for c in password:
            h = (31 * h + ord(c)) & 0xFFFFFFFF
        return f"hash_{h:x}"


def main():
    users = [
        User(uuid.UUID("00000000-0000-0000-0000-000000000101"), "John",
             "john@example.com", "hash_53ab39b7", Role.USER, date(2025, 1, 1)),
        User(uuid.UUID("00000000-0000-0000-0000-000000000102"), "Priya",
             "priya@example.com", "hash_1a2b3c4d", Role.ADMIN, date(2025, 2, 14)),
    ]
    for dto in UserMapper.to_response_list(users):
        print(f"Response DTO: id={dto.id}, name={dto.name}, "
              f"email={dto.email}, createdAt={dto.created_at}")

    created = UserMapper.to_domain(CreateUserRequestDTO("Alice", "alice@x.com", "secret123"))
    print(f"Domain user: name={created.name}, email={created.email}, "
          f"passwordHash={created.password_hash}, role={created.role.value}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <cstdint>
#include <cstdio>
#include <ctime>
#include <iostream>
#include <random>
#include <sstream>
#include <string>
#include <utility>
#include <vector>

enum class Role { USER, ADMIN };

std::string roleName(Role r) {
    return r == Role::USER ? "USER" : "ADMIN";
}

class Uuid {
    std::string value;

    explicit Uuid(std::string v) : value(std::move(v)) {}

public:
    static Uuid fromString(const std::string& s) { return Uuid(s); }

    static Uuid random() {
        std::random_device rd;
        std::mt19937 gen(rd());
        std::uniform_int_distribution<int> dist(0, 15);
        const char* hex = "0123456789abcdef";
        std::string s;
        for (int i = 0; i < 32; i++) {
            if (i == 8 || i == 12 || i == 16 || i == 20) s += '-';
            s += hex[dist(gen)];
        }
        return Uuid(s);
    }

    const std::string& toString() const { return value; }
};

struct Date {
    int year;
    int month;
    int day;

    static Date today() {
        std::time_t t = std::time(nullptr);
        std::tm* tm = std::localtime(&t);
        return Date{tm->tm_year + 1900, tm->tm_mon + 1, tm->tm_mday};
    }
};

std::string formatTimestamp(const Date& d) {
    char buf[16];
    std::snprintf(buf, sizeof(buf), "%04d-%02d-%02d", d.year, d.month, d.day);
    return buf;
}

class User {
    Uuid id_;
    std::string name_;
    std::string email_;
    std::string passwordHash_;
    Role role_;
    Date createdAt_;
    bool isDeleted_ = false;

public:
    User(Uuid id, std::string name, std::string email, std::string passwordHash, Role role)
        : User(std::move(id), std::move(name), std::move(email), std::move(passwordHash), role, Date::today()) {}

    User(Uuid id, std::string name, std::string email, std::string passwordHash, Role role, Date createdAt)
        : id_(std::move(id)), name_(std::move(name)), email_(std::move(email)),
          passwordHash_(std::move(passwordHash)), role_(role), createdAt_(createdAt) {}

    const Uuid& id() const { return id_; }
    const std::string& name() const { return name_; }
    const std::string& email() const { return email_; }
    const std::string& passwordHash() const { return passwordHash_; }
    Role role() const { return role_; }
    const Date& createdAt() const { return createdAt_; }
    bool isDeleted() const { return isDeleted_; }
};

struct CreateUserRequestDTO {
    std::string name;
    std::string email;
    std::string password;
};

class UserResponseDTO {
    std::string id_;
    std::string name_;
    std::string email_;
    std::string createdAt_;

public:
    UserResponseDTO(std::string id, std::string name, std::string email, std::string createdAt)
        : id_(std::move(id)), name_(std::move(name)), email_(std::move(email)), createdAt_(std::move(createdAt)) {}

    const std::string& id() const { return id_; }
    const std::string& name() const { return name_; }
    const std::string& email() const { return email_; }
    const std::string& createdAt() const { return createdAt_; }
};

std::string hashPassword(const std::string& password) {
    std::uint32_t h = 0;
    for (unsigned char c : password) h = 31 * h + c;
    std::ostringstream out;
    out << "hash_" << std::hex << h;
    return out.str();
}

class UserMapper {
public:
    static UserResponseDTO toResponse(const User& user) {
        return UserResponseDTO(
            user.id().toString(),
            user.name(),
            user.email(),
            formatTimestamp(user.createdAt())
        );
    }

    static std::vector<UserResponseDTO> toResponseList(const std::vector<User>& users) {
        std::vector<UserResponseDTO> out;
        out.reserve(users.size());
        for (const auto& user : users) out.push_back(toResponse(user));
        return out;
    }

    static User toDomain(const CreateUserRequestDTO& dto) {
        return User(Uuid::random(), dto.name, dto.email,
                    hashPassword(dto.password), Role::USER);
    }
};

int main() {
    std::vector<User> users = {
        User(Uuid::fromString("00000000-0000-0000-0000-000000000101"), "John",
             "john@example.com", "hash_53ab39b7", Role::USER, Date{2025, 1, 1}),
        User(Uuid::fromString("00000000-0000-0000-0000-000000000102"), "Priya",
             "priya@example.com", "hash_1a2b3c4d", Role::ADMIN, Date{2025, 2, 14})
    };
    for (const auto& dto : UserMapper::toResponseList(users)) {
        std::cout << "Response DTO: id=" << dto.id() << ", name=" << dto.name()
                  << ", email=" << dto.email() << ", createdAt=" << dto.createdAt() << "\n";
    }

    User created = UserMapper::toDomain(CreateUserRequestDTO{"Alice", "alice@x.com", "secret123"});
    std::cout << "Domain user: name=" << created.name() << ", email=" << created.email()
              << ", passwordHash=" << created.passwordHash() << ", role=" << roleName(created.role()) << "\n";
    return 0;
}
```

**javascript**

```javascript
public class UserMapper {

    public static UserResponseDTO toResponse(User user) {
        return new UserResponseDTO(
            user.getId().toString(),
            user.getName(),
            user.getEmail(),
            user.getCreatedAt().toString()
        );
    }

    public static List<UserResponseDTO> toResponseList(List<User> users) {
        return users.stream()
                    .map(UserMapper::toResponse)
                    .collect(Collectors.toList());
    }

    public static User toDomain(CreateUserRequestDTO dto) {
        return new User(UUID.randomUUID(), dto.name(), dto.email(),
                        hashPassword(dto.password()), Role.USER);
    }
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

enum Role { USER, ADMIN }

class User
{
    public Guid Id { get; private set; }
    public string Name { get; private set; }
    public string Email { get; private set; }
    public string PasswordHash { get; private set; }
    public Role Role { get; private set; }
    public DateTime CreatedAt { get; private set; }
    public bool IsDeleted { get; private set; }

    public User(Guid id, string name, string email, string passwordHash, Role role)
        : this(id, name, email, passwordHash, role, DateTime.Today)
    {
    }

    public User(Guid id, string name, string email, string passwordHash, Role role, DateTime createdAt)
    {
        Id = id;
        Name = name;
        Email = email;
        PasswordHash = passwordHash;
        Role = role;
        CreatedAt = createdAt;
        IsDeleted = false;
    }
}

class CreateUserRequestDTO
{
    public string Name { get; private set; }
    public string Email { get; private set; }
    public string Password { get; private set; }

    public CreateUserRequestDTO(string name, string email, string password)
    {
        Name = name;
        Email = email;
        Password = password;
    }
}

class UserResponseDTO
{
    public string Id { get; private set; }
    public string Name { get; private set; }
    public string Email { get; private set; }
    public string CreatedAt { get; private set; }

    public UserResponseDTO(string id, string name, string email, string createdAt)
    {
        Id = id;
        Name = name;
        Email = email;
        CreatedAt = createdAt;
    }
}

class UserMapper
{
    public static UserResponseDTO ToResponse(User user)
    {
        return new UserResponseDTO(
            user.Id.ToString(),
            user.Name,
            user.Email,
            user.CreatedAt.ToString("yyyy-MM-dd")
        );
    }

    public static List<UserResponseDTO> ToResponseList(List<User> users)
    {
        return users.Select(u => ToResponse(u)).ToList();
    }

    public static User ToDomain(CreateUserRequestDTO dto)
    {
        return new User(Guid.NewGuid(), dto.Name, dto.Email,
                        HashPassword(dto.Password), Role.USER);
    }

    private static string HashPassword(string password)
    {
        uint h = 0;
        foreach (char c in password)
        {
            unchecked { h = 31 * h + c; }
        }
        return "hash_" + h.ToString("x");
    }
}

class Program
{
    static void Main(string[] args)
    {
        List<User> users = new List<User>
        {
            new User(Guid.Parse("00000000-0000-0000-0000-000000000101"), "John",
                "john@example.com", "hash_53ab39b7", Role.USER, new DateTime(2025, 1, 1)),
            new User(Guid.Parse("00000000-0000-0000-0000-000000000102"), "Priya",
                "priya@example.com", "hash_1a2b3c4d", Role.ADMIN, new DateTime(2025, 2, 14))
        };
        foreach (UserResponseDTO dto in UserMapper.ToResponseList(users))
        {
            Console.WriteLine("Response DTO: id=" + dto.Id + ", name=" + dto.Name
                + ", email=" + dto.Email + ", createdAt=" + dto.CreatedAt);
        }

        User created = UserMapper.ToDomain(new CreateUserRequestDTO("Alice", "alice@x.com", "secret123"));
        Console.WriteLine("Domain user: name=" + created.Name + ", email=" + created.Email
            + ", passwordHash=" + created.PasswordHash + ", role=" + created.Role);
    }
}
```

**go**

```go
package main

import (
	"crypto/rand"
	"fmt"
	"time"
)

type Role string

const (
	RoleUser  Role = "USER"
	RoleAdmin Role = "ADMIN"
)

type UUID string

func randomUUID() UUID {
	b := make([]byte, 16)
	rand.Read(b)
	return UUID(fmt.Sprintf("%x-%x-%x-%x-%x", b[0:4], b[4:6], b[6:8], b[8:10], b[10:16]))
}

type User struct {
	ID           UUID
	Name         string
	Email        string
	PasswordHash string
	Role         Role
	CreatedAt    time.Time
	IsDeleted    bool
}

func NewUser(id UUID, name, email, passwordHash string, role Role) User {
	return User{ID: id, Name: name, Email: email, PasswordHash: passwordHash, Role: role, CreatedAt: time.Now()}
}

type CreateUserRequestDTO struct {
	Name     string
	Email    string
	Password string
}

type UserResponseDTO struct {
	ID        string
	Name      string
	Email     string
	CreatedAt string
}

type userMapper struct{}

var UserMapper userMapper

func (userMapper) ToResponse(user User) UserResponseDTO {
	return UserResponseDTO{
		ID:        string(user.ID),
		Name:      user.Name,
		Email:     user.Email,
		CreatedAt: user.CreatedAt.Format("2006-01-02"),
	}
}

func (m userMapper) ToResponseList(users []User) []UserResponseDTO {
	out := make([]UserResponseDTO, 0, len(users))
	for _, u := range users {
		out = append(out, m.ToResponse(u))
	}
	return out
}

func (userMapper) ToDomain(dto CreateUserRequestDTO) User {
	return NewUser(randomUUID(), dto.Name, dto.Email,
		hashPassword(dto.Password), RoleUser)
}

func hashPassword(password string) string {
	var h uint32
	for _, c := range []byte(password) {
		h = 31*h + uint32(c)
	}
	return fmt.Sprintf("hash_%x", h)
}

func main() {
	users := []User{
		{ID: "00000000-0000-0000-0000-000000000101", Name: "John", Email: "john@example.com",
			PasswordHash: "hash_53ab39b7", Role: RoleUser, CreatedAt: time.Date(2025, 1, 1, 0, 0, 0, 0, time.UTC)},
		{ID: "00000000-0000-0000-0000-000000000102", Name: "Priya", Email: "priya@example.com",
			PasswordHash: "hash_1a2b3c4d", Role: RoleAdmin, CreatedAt: time.Date(2025, 2, 14, 0, 0, 0, 0, time.UTC)},
	}
	for _, dto := range UserMapper.ToResponseList(users) {
		fmt.Printf("Response DTO: id=%s, name=%s, email=%s, createdAt=%s\n",
			dto.ID, dto.Name, dto.Email, dto.CreatedAt)
	}

	created := UserMapper.ToDomain(CreateUserRequestDTO{Name: "Alice", Email: "alice@x.com", Password: "secret123"})
	fmt.Printf("Domain user: name=%s, email=%s, passwordHash=%s, role=%s\n",
		created.Name, created.Email, created.PasswordHash, created.Role)
}
```

---

### Example: User Registration Flow

This diagram shows why we use **Request DTOs and Response DTOs**.

A client wants to create a new user and sends the following data:

**java**

```java
public class Main {
    public static void main(String[] args) {
        CreateUserRequestDTO request = new CreateUserRequestDTO("John", "password123");
        System.out.println(toJson(request));
    }

    static String toJson(CreateUserRequestDTO request) {
        return "{\n"
                + "  \"name\": \"" + request.name() + "\",\n"
                + "  \"password\": \"" + request.password() + "\"\n"
                + "}";
    }
}

class CreateUserRequestDTO {
    private final String name;
    private final String password;

    CreateUserRequestDTO(String name, String password) {
        this.name = name;
        this.password = password;
    }

    public String name() { return name; }
    public String password() { return password; }
}
```

**python**

```python
from dataclasses import dataclass


@dataclass(frozen=True)
class CreateUserRequestDTO:
    name: str
    password: str


def to_json(request):
    return (
        "{\n"
        f'  "name": "{request.name}",\n'
        f'  "password": "{request.password}"\n'
        "}"
    )


def main():
    request = CreateUserRequestDTO("John", "password123")
    print(to_json(request))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>

struct CreateUserRequestDTO {
    std::string name;
    std::string password;
};

std::string toJson(const CreateUserRequestDTO& request) {
    return "{\n"
           "  \"name\": \"" + request.name + "\",\n"
           "  \"password\": \"" + request.password + "\"\n"
           "}";
}

int main() {
    CreateUserRequestDTO request{"John", "password123"};
    std::cout << toJson(request) << "\n";
    return 0;
}
```

**javascript**

```javascript
{
  "name": "John",
  "password": "password123"
}
```

**csharp**

```csharp
using System;

class CreateUserRequestDTO
{
    public string Name { get; private set; }
    public string Password { get; private set; }

    public CreateUserRequestDTO(string name, string password)
    {
        Name = name;
        Password = password;
    }
}

class Program
{
    static string ToJson(CreateUserRequestDTO request)
    {
        return "{\n"
            + "  \"name\": \"" + request.Name + "\",\n"
            + "  \"password\": \"" + request.Password + "\"\n"
            + "}";
    }

    static void Main(string[] args)
    {
        CreateUserRequestDTO request = new CreateUserRequestDTO("John", "password123");
        Console.WriteLine(ToJson(request));
    }
}
```

**go**

```go
package main

import "fmt"

type CreateUserRequestDTO struct {
	Name     string
	Password string
}

func toJSON(request CreateUserRequestDTO) string {
	return "{\n" +
		"  \"name\": \"" + request.Name + "\",\n" +
		"  \"password\": \"" + request.Password + "\"\n" +
		"}"
}

func main() {
	request := CreateUserRequestDTO{Name: "John", Password: "password123"}
	fmt.Println(toJSON(request))
}
```

This data first goes into a **Request DTO**, where validation happens. For example, the application can check that the name is not empty and the password meets security requirements.

After validation, the service creates a **User Entity**. At this stage, the system adds information that the client should not control, such as:

**java**

```java
id = 101
role = USER
passwordHash = x7a9b...
createdAt = 2025-01-01
```

Notice that the plain password is never stored. Instead, it is converted into a secure password hash.

When sending the response back to the client, we do not expose the entire entity. A **Response DTO** is created containing only the fields that the client needs:

**java**

```java
public class Main {
    public static void main(String[] args) {
        UserResponseDTO response = new UserResponseDTO(101, "John", "john@example.com", "2025-01-01");
        System.out.println(toJson(response));
    }

    static String toJson(UserResponseDTO response) {
        return "{\n"
                + "  \"id\": " + response.id() + ",\n"
                + "  \"name\": \"" + response.name() + "\",\n"
                + "  \"email\": \"" + response.email() + "\",\n"
                + "  \"createdAt\": \"" + response.createdAt() + "\"\n"
                + "}";
    }
}

class UserResponseDTO {
    private final long id;
    private final String name;
    private final String email;
    private final String createdAt;

    UserResponseDTO(long id, String name, String email, String createdAt) {
        this.id = id;
        this.name = name;
        this.email = email;
        this.createdAt = createdAt;
    }

    public long id() { return id; }
    public String name() { return name; }
    public String email() { return email; }
    public String createdAt() { return createdAt; }
}
```

**python**

```python
from dataclasses import dataclass


@dataclass(frozen=True)
class UserResponseDTO:
    id: int
    name: str
    email: str
    created_at: str


def to_json(response):
    return (
        "{\n"
        f'  "id": {response.id},\n'
        f'  "name": "{response.name}",\n'
        f'  "email": "{response.email}",\n'
        f'  "createdAt": "{response.created_at}"\n'
        "}"
    )


def main():
    response = UserResponseDTO(101, "John", "john@example.com", "2025-01-01")
    print(to_json(response))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>

struct UserResponseDTO {
    long id;
    std::string name;
    std::string email;
    std::string createdAt;
};

std::string toJson(const UserResponseDTO& response) {
    return "{\n"
           "  \"id\": " + std::to_string(response.id) + ",\n"
           "  \"name\": \"" + response.name + "\",\n"
           "  \"email\": \"" + response.email + "\",\n"
           "  \"createdAt\": \"" + response.createdAt + "\"\n"
           "}";
}

int main() {
    UserResponseDTO response{101, "John", "john@example.com", "2025-01-01"};
    std::cout << toJson(response) << "\n";
    return 0;
}
```

**javascript**

```javascript
{
  "id": 101,
  "name": "John",
  "email": "john@example.com",
  "createdAt": "2025-01-01"
}
```

**csharp**

```csharp
using System;

class UserResponseDTO
{
    public long Id { get; private set; }
    public string Name { get; private set; }
    public string Email { get; private set; }
    public string CreatedAt { get; private set; }

    public UserResponseDTO(long id, string name, string email, string createdAt)
    {
        Id = id;
        Name = name;
        Email = email;
        CreatedAt = createdAt;
    }
}

class Program
{
    static string ToJson(UserResponseDTO response)
    {
        return "{\n"
            + "  \"id\": " + response.Id + ",\n"
            + "  \"name\": \"" + response.Name + "\",\n"
            + "  \"email\": \"" + response.Email + "\",\n"
            + "  \"createdAt\": \"" + response.CreatedAt + "\"\n"
            + "}";
    }

    static void Main(string[] args)
    {
        UserResponseDTO response = new UserResponseDTO(101, "John", "john@example.com", "2025-01-01");
        Console.WriteLine(ToJson(response));
    }
}
```

**go**

```go
package main

import "fmt"

type UserResponseDTO struct {
	ID        int64
	Name      string
	Email     string
	CreatedAt string
}

func toJSON(response UserResponseDTO) string {
	return fmt.Sprintf("{\n  \"id\": %d,\n  \"name\": \"%s\",\n  \"email\": \"%s\",\n  \"createdAt\": \"%s\"\n}",
		response.ID, response.Name, response.Email, response.CreatedAt)
}

func main() {
	response := UserResponseDTO{ID: 101, Name: "John", Email: "john@example.com", CreatedAt: "2025-01-01"}
	fmt.Println(toJSON(response))
}
```

Fields such as `passwordHash`, `role`, internal flags, or other sensitive data are intentionally excluded.

That's why the flow is:

> **Raw Client Data → Request DTO → User Entity → Response DTO → Safe API Response**

The Request DTO protects what can come **into** the system, while the Response DTO controls what can go **out** of the system.

---

## 8. Request DTO vs Response DTO

One of the most important decisions: should you use **one DTO for both input and output**, or separate DTOs? The answer is almost always: **separate them**.

#### 1. Request DTO

A **Request DTO** represents the data sent by the client to the server. It contains only the fields that the client is allowed to provide as part of the request. Request DTOs are typically validated before being processed by the application and should not contain server-managed fields such as IDs, timestamps, or internal flags.

#### 2. Response DTO

A **Response DTO** represents the data returned by the server to the client. It contains only the information that the client needs to see and should never expose sensitive data such as passwords or internal implementation details. Response DTOs are often designed to be immutable to ensure the returned data cannot be modified accidentally.

**java**

```java
public class Main {
    public static void main(String[] args) {
        CreateUserRequestDTO request = new CreateUserRequestDTO("John", "john@example.com", "password123");
        UserResponseDTO response = new UserResponseDTO("101", request.name(), request.email(), "2025-01-01");
        UpdateUserRequestDTO update = new UpdateUserRequestDTO("John Smith", "john.smith@example.com");

        System.out.println("Create request: name=" + request.name() + ", email=" + request.email()
                + ", password=" + request.password());
        System.out.println("Response: id=" + response.id() + ", name=" + response.name()
                + ", email=" + response.email() + ", createdAt=" + response.createdAt());
        System.out.println("Update request: name=" + update.name() + ", email=" + update.email());
    }
}

// REQUEST — what the client sends to create a user
final class CreateUserRequestDTO {
    private final String name;
    private final String email;
    private final String password;     // accepted from client, but never returned

    CreateUserRequestDTO(String name, String email, String password) {
        this.name = name;
        this.email = email;
        this.password = password;
    }

    public String name() { return name; }
    public String email() { return email; }
    public String password() { return password; }
}

// RESPONSE — what the server returns after creating
final class UserResponseDTO {
    private final String id;          // server-generated, returned to client
    private final String name;
    private final String email;
    private final String createdAt;   // server-generated timestamp
    // password → never returned
    // role → not needed by client here

    UserResponseDTO(String id, String name, String email, String createdAt) {
        this.id = id;
        this.name = name;
        this.email = email;
        this.createdAt = createdAt;
    }

    public String id() { return id; }
    public String name() { return name; }
    public String email() { return email; }
    public String createdAt() { return createdAt; }
}

// UPDATE — what the client sends to update their profile
final class UpdateUserRequestDTO {
    private final String name;        // they can change their name
    private final String email;       // they can change their email
    // id → NOT included — comes from the URL path (/users/{id})
    // role → NOT included — can't self-promote

    UpdateUserRequestDTO(String name, String email) {
        this.name = name;
        this.email = email;
    }

    public String name() { return name; }
    public String email() { return email; }
}
```

**python**

```python
from dataclasses import dataclass


# REQUEST, what the client sends to create a user
@dataclass(frozen=True)
class CreateUserRequestDTO:
    name: str
    email: str
    password: str     # accepted from client, but never returned


# RESPONSE, what the server returns after creating
@dataclass(frozen=True)
class UserResponseDTO:
    id: str           # server generated, returned to client
    name: str
    email: str
    created_at: str   # server generated timestamp
    # password is never returned
    # role, not needed by client here


# UPDATE, what the client sends to update their profile
@dataclass(frozen=True)
class UpdateUserRequestDTO:
    name: str         # they can change their name
    email: str        # they can change their email
    # id is NOT included, it comes from the URL path (/users/{id})
    # role is NOT included, can't self promote


def main():
    request = CreateUserRequestDTO("John", "john@example.com", "password123")
    response = UserResponseDTO("101", request.name, request.email, "2025-01-01")
    update = UpdateUserRequestDTO("John Smith", "john.smith@example.com")

    print(f"Create request: name={request.name}, email={request.email}, password={request.password}")
    print(f"Response: id={response.id}, name={response.name}, "
          f"email={response.email}, createdAt={response.created_at}")
    print(f"Update request: name={update.name}, email={update.email}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>

// REQUEST, what the client sends to create a user
struct CreateUserRequestDTO {
    std::string name;
    std::string email;
    std::string password;    // accepted from client, but never returned
};

// RESPONSE, what the server returns after creating
struct UserResponseDTO {
    std::string id;
    std::string name;
    std::string email;
    std::string createdAt;   // no password, no role, no internal flags
};

// UPDATE, what the client sends to update their profile
struct UpdateUserRequestDTO {
    std::string name;
    std::string email;       // no id (it comes from the URL path), no role
};

int main() {
    const CreateUserRequestDTO request{"John", "john@example.com", "password123"};
    const UserResponseDTO response{"101", request.name, request.email, "2025-01-01"};
    const UpdateUserRequestDTO update{"John Smith", "john.smith@example.com"};

    std::cout << "Create request: name=" << request.name << ", email=" << request.email
              << ", password=" << request.password << "\n";
    std::cout << "Response: id=" << response.id << ", name=" << response.name
              << ", email=" << response.email << ", createdAt=" << response.createdAt << "\n";
    std::cout << "Update request: name=" << update.name << ", email=" << update.email << "\n";
    return 0;
}
```

**javascript**

```javascript
// REQUEST — what the client sends to create a user
public record CreateUserRequestDTO(
    String name,
    String email,
    String password     // accepted from client, but never returned
) {}

// RESPONSE — what the server returns after creating
public record UserResponseDTO(
    String id,          // server-generated, returned to client
    String name,
    String email,
    String createdAt    // server-generated timestamp
    // password → never returned
    // role → not needed by client here
) {}

// UPDATE — what the client sends to update their profile
public record UpdateUserRequestDTO(
    String name,        // they can change their name
    String email        // they can change their email
    // id → NOT included — comes from the URL path (/users/{id})
    // role → NOT included — can't self-promote
) {}
```

**csharp**

```csharp
using System;

// REQUEST, what the client sends to create a user
sealed class CreateUserRequestDTO
{
    public string Name { get; private set; }
    public string Email { get; private set; }
    public string Password { get; private set; }     // accepted from client, but never returned

    public CreateUserRequestDTO(string name, string email, string password)
    {
        Name = name;
        Email = email;
        Password = password;
    }
}

// RESPONSE, what the server returns after creating
sealed class UserResponseDTO
{
    public string Id { get; private set; }           // server generated, returned to client
    public string Name { get; private set; }
    public string Email { get; private set; }
    public string CreatedAt { get; private set; }    // server generated timestamp
    // password is never returned
    // role, not needed by client here

    public UserResponseDTO(string id, string name, string email, string createdAt)
    {
        Id = id;
        Name = name;
        Email = email;
        CreatedAt = createdAt;
    }
}

// UPDATE, what the client sends to update their profile
sealed class UpdateUserRequestDTO
{
    public string Name { get; private set; }         // they can change their name
    public string Email { get; private set; }        // they can change their email
    // id is NOT included, it comes from the URL path (/users/{id})
    // role is NOT included, can't self promote

    public UpdateUserRequestDTO(string name, string email)
    {
        Name = name;
        Email = email;
    }
}

class Program
{
    static void Main(string[] args)
    {
        CreateUserRequestDTO request = new CreateUserRequestDTO("John", "john@example.com", "password123");
        UserResponseDTO response = new UserResponseDTO("101", request.Name, request.Email, "2025-01-01");
        UpdateUserRequestDTO update = new UpdateUserRequestDTO("John Smith", "john.smith@example.com");

        Console.WriteLine("Create request: name=" + request.Name + ", email=" + request.Email
            + ", password=" + request.Password);
        Console.WriteLine("Response: id=" + response.Id + ", name=" + response.Name
            + ", email=" + response.Email + ", createdAt=" + response.CreatedAt);
        Console.WriteLine("Update request: name=" + update.Name + ", email=" + update.Email);
    }
}
```

**go**

```go
package main

import "fmt"

// REQUEST, what the client sends to create a user
type CreateUserRequestDTO struct {
	Name     string
	Email    string
	Password string // accepted from client, but never returned
}

// RESPONSE, what the server returns after creating
type UserResponseDTO struct {
	ID        string // server generated, returned to client
	Name      string
	Email     string
	CreatedAt string // server generated timestamp
	// password is never returned
	// role, not needed by client here
}

// UPDATE, what the client sends to update their profile
type UpdateUserRequestDTO struct {
	Name  string // they can change their name
	Email string // they can change their email
	// id is NOT included, it comes from the URL path (/users/{id})
	// role is NOT included, can't self promote
}

func main() {
	request := CreateUserRequestDTO{Name: "John", Email: "john@example.com", Password: "password123"}
	response := UserResponseDTO{ID: "101", Name: request.Name, Email: request.Email, CreatedAt: "2025-01-01"}
	update := UpdateUserRequestDTO{Name: "John Smith", Email: "john.smith@example.com"}

	fmt.Printf("Create request: name=%s, email=%s, password=%s\n", request.Name, request.Email, request.Password)
	fmt.Printf("Response: id=%s, name=%s, email=%s, createdAt=%s\n",
		response.ID, response.Name, response.Email, response.CreatedAt)
	fmt.Printf("Update request: name=%s, email=%s\n", update.Name, update.Email)
}
```

**TIP: HAVE AS MANY DTOS AS YOU NEED**

Don't be afraid of multiple DTOs. A "**summary**" DTO for list views, a "**detail**" DTO for single item views, a "**create**" DTO, an "update" DTO each tailored to its specific use case. Reusing one DTO for everything leads to either over-fetching or over-exposing.

![image.png](../images/dtos/1780651753241-274145806.png)

---

## 9. Common Mistakes

DTOs are intentionally simple, but developers often misuse them by mixing responsibilities, exposing internal data, or treating them like domain objects, leading to tight coupling and maintainability issues.

#### Mistake 1: Putting business logic inside a DTO

A DTO that validates complex business rules, calculates totals, or makes decisions is no longer a DTO it's a service pretending to be a DTO. Keep business logic in the service layer.

**BUSINESS LOGIC IN A DTO**

**java**

```java
import java.util.Arrays;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        OrderDTO order = new OrderDTO(Arrays.asList(new ItemDTO(45.0, 2), new ItemDTO(5.5, 3)));
        System.out.println("Total computed inside the DTO: " + String.format("%.2f", order.calculateTotal()));
        System.out.println("Discount decided inside the DTO: " + order.isEligibleForDiscount());
        System.out.println("This logic belongs in an OrderService, not in the DTO");
    }
}

final class ItemDTO {
    private final double price;
    private final int qty;

    ItemDTO(double price, int qty) {
        this.price = price;
        this.qty = qty;
    }

    public double price() { return price; }
    public int qty() { return qty; }
}

final class OrderDTO {
    private final List<ItemDTO> items;

    OrderDTO(List<ItemDTO> items) {
        this.items = items;
    }

    public List<ItemDTO> items() { return items; }

    public double calculateTotal() {   // wrong — this is business logic
        return items.stream().mapToDouble(i -> i.price() * i.qty()).sum();
    }
    public boolean isEligibleForDiscount() { return calculateTotal() > 100; }  // also wrong
}
```

**python**

```python
from dataclasses import dataclass
from typing import List


@dataclass(frozen=True)
class ItemDTO:
    price: float
    qty: int


@dataclass(frozen=True)
class OrderDTO:
    items: List[ItemDTO]

    def calculate_total(self):   # wrong, this is business logic
        return sum(i.price * i.qty for i in self.items)

    def is_eligible_for_discount(self):   # also wrong
        return self.calculate_total() > 100


def main():
    order = OrderDTO([ItemDTO(45.0, 2), ItemDTO(5.5, 3)])
    print(f"Total computed inside the DTO: {order.calculate_total():.2f}")
    print(f"Discount decided inside the DTO: {str(order.is_eligible_for_discount()).lower()}")
    print("This logic belongs in an OrderService, not in the DTO")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <cstdio>
#include <iostream>
#include <vector>

struct ItemDTO {
    double price;
    int qty;
};

struct OrderDTO {
    std::vector<ItemDTO> items;

    double calculateTotal() const {    // wrong, this is business logic
        double sum = 0.0;
        for (const auto& i : items) sum += i.price * i.qty;
        return sum;
    }
    bool isEligibleForDiscount() const { return calculateTotal() > 100; }   // also wrong
};

int main() {
    OrderDTO order{{{45.0, 2}, {5.5, 3}}};
    std::printf("Total computed inside the DTO: %.2f\n", order.calculateTotal());
    std::cout << "Discount decided inside the DTO: " << (order.isEligibleForDiscount() ? "true" : "false") << "\n";
    std::cout << "This logic belongs in an OrderService, not in the DTO\n";
    return 0;
}
```

**javascript**

```javascript
public record OrderDTO(List<ItemDTO> items) {
    public double calculateTotal() {   // wrong — this is business logic
        return items.stream().mapToDouble(i -> i.price() * i.qty()).sum();
    }
    public boolean isEligibleForDiscount() { ... }  // also wrong
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

sealed class ItemDTO
{
    public double Price { get; private set; }
    public int Qty { get; private set; }

    public ItemDTO(double price, int qty)
    {
        Price = price;
        Qty = qty;
    }
}

sealed class OrderDTO
{
    public List<ItemDTO> Items { get; private set; }

    public OrderDTO(List<ItemDTO> items)
    {
        Items = items;
    }

    public double CalculateTotal()   // wrong, this is business logic
    {
        return Items.Sum(i => i.Price * i.Qty);
    }
    public bool IsEligibleForDiscount() { return CalculateTotal() > 100; }  // also wrong
}

class Program
{
    static void Main(string[] args)
    {
        OrderDTO order = new OrderDTO(new List<ItemDTO> { new ItemDTO(45.0, 2), new ItemDTO(5.5, 3) });
        Console.WriteLine("Total computed inside the DTO: " + order.CalculateTotal().ToString("F2", CultureInfo.InvariantCulture));
        Console.WriteLine("Discount decided inside the DTO: " + (order.IsEligibleForDiscount() ? "true" : "false"));
        Console.WriteLine("This logic belongs in an OrderService, not in the DTO");
    }
}
```

**go**

```go
package main

import "fmt"

type ItemDTO struct {
	Price float64
	Qty   int
}

type OrderDTO struct {
	Items []ItemDTO
}

func (o OrderDTO) CalculateTotal() float64 { // wrong, this is business logic
	sum := 0.0
	for _, i := range o.Items {
		sum += i.Price * float64(i.Qty)
	}
	return sum
}

func (o OrderDTO) IsEligibleForDiscount() bool { return o.CalculateTotal() > 100 } // also wrong

func main() {
	order := OrderDTO{Items: []ItemDTO{{45.0, 2}, {5.5, 3}}}
	fmt.Printf("Total computed inside the DTO: %.2f\n", order.CalculateTotal())
	fmt.Printf("Discount decided inside the DTO: %t\n", order.IsEligibleForDiscount())
	fmt.Println("This logic belongs in an OrderService, not in the DTO")
}
```

#### Mistake 2: Using the domain entity as the DTO

Returning your JPA entity directly from a REST controller couples your API to your database schema and leaks internal fields. Every time you change the entity, the API changes. Every time you add a sensitive field to the entity, it might accidentally get exposed.

#### Mistake 3: One giant DTO for everything

A `UserDTO` with 40 fields used for creation, update, listing, and detail views is a maintenance nightmare. Fields meant for one use case carry through all the others. Use purpose-specific DTOs they're cheap to create.

#### Mistake 4: Mutable response DTOs

If a response DTO has setters, any code that receives it could silently mutate the data before the response is sent. Response DTOs should be immutable use `record` or `final` fields with no setters.

#### Mistake 5: Skipping validation on request DTOs

A request DTO that accepts any value without validation means invalid data propagates deep into your service and domain layer before failing. Validate at the boundary the moment the DTO is created.

**NO VALIDATION: BAD DATA REACHES THE SERVICE**

**java**

```java
public class Main {
    public static void main(String[] args) {
        CreateUserRequestDTO dto = new CreateUserRequestDTO("", "not-an-email", "x");
        System.out.println("DTO created: name=\"" + dto.name() + "\", email=\"" + dto.email()
                + "\", password=\"" + dto.password() + "\"");
        System.out.println("No error was raised, bad data goes on to the service");
    }
}

final class CreateUserRequestDTO {
    private final String name;
    private final String email;
    private final String password;

    CreateUserRequestDTO(String name, String email, String password) {
        this.name = name;
        this.email = email;
        this.password = password;
    }

    public String name() { return name; }
    public String email() { return email; }
    public String password() { return password; }
}
// Nothing stops: name="", email="not-an-email", password="x"
```

**python**

```python
from dataclasses import dataclass


@dataclass(frozen=True)
class CreateUserRequestDTO:
    name: str
    email: str
    password: str
# Nothing stops: name="", email="not-an-email", password="x"


def main():
    dto = CreateUserRequestDTO("", "not-an-email", "x")
    print(f'DTO created: name="{dto.name}", email="{dto.email}", password="{dto.password}"')
    print("No error was raised, bad data goes on to the service")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>

struct CreateUserRequestDTO {
    std::string name;
    std::string email;
    std::string password;
};
// Nothing stops: name="", email="not-an-email", password="x"

int main() {
    CreateUserRequestDTO dto{"", "not-an-email", "x"};
    std::cout << "DTO created: name=\"" << dto.name << "\", email=\"" << dto.email
              << "\", password=\"" << dto.password << "\"\n";
    std::cout << "No error was raised, bad data goes on to the service\n";
    return 0;
}
```

**javascript**

```javascript
public record CreateUserRequestDTO(String name, String email, String password) {}
// Nothing stops: name="", email="not-an-email", password="x"
```

**csharp**

```csharp
using System;

sealed class CreateUserRequestDTO
{
    public string Name { get; private set; }
    public string Email { get; private set; }
    public string Password { get; private set; }

    public CreateUserRequestDTO(string name, string email, string password)
    {
        Name = name;
        Email = email;
        Password = password;
    }
}
// Nothing stops: name="", email="not-an-email", password="x"

class Program
{
    static void Main(string[] args)
    {
        CreateUserRequestDTO dto = new CreateUserRequestDTO("", "not-an-email", "x");
        Console.WriteLine("DTO created: name=\"" + dto.Name + "\", email=\"" + dto.Email
            + "\", password=\"" + dto.Password + "\"");
        Console.WriteLine("No error was raised, bad data goes on to the service");
    }
}
```

**go**

```go
package main

import "fmt"

type CreateUserRequestDTO struct {
	Name     string
	Email    string
	Password string
}

// Nothing stops: name="", email="not-an-email", password="x"

func main() {
	dto := CreateUserRequestDTO{Name: "", Email: "not-an-email", Password: "x"}
	fmt.Printf("DTO created: name=%q, email=%q, password=%q\n", dto.Name, dto.Email, dto.Password)
	fmt.Println("No error was raised, bad data goes on to the service")
}
```

**VALIDATE AT CONSTRUCTION TIME**

**java**

```java
import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;
import java.lang.reflect.Field;
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) throws IllegalAccessException {
        CreateUserRequestDTO bad = new CreateUserRequestDTO("", "not-an-email", "x");
        List<String> errors = Validator.validate(bad);
        System.out.println("Bad request rejected with " + errors.size() + " errors:");
        for (String e : errors) System.out.println("  " + e);

        CreateUserRequestDTO good = new CreateUserRequestDTO("John", "john@example.com", "password123");
        System.out.println("Good request errors: " + Validator.validate(good).size());
    }
}

@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.FIELD)
@interface NotBlank {}

@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.FIELD)
@interface Email {}

@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.FIELD)
@interface Size {
    int min() default 0;
}

final class CreateUserRequestDTO {
    @NotBlank private final String name;
    @Email private final String email;
    @Size(min=8) private final String password;

    CreateUserRequestDTO(String name, String email, String password) {
        this.name = name;
        this.email = email;
        this.password = password;
    }

    public String name() { return name; }
    public String email() { return email; }
    public String password() { return password; }
}

class Validator {
    static List<String> validate(Object dto) throws IllegalAccessException {
        List<String> errors = new ArrayList<>();
        for (Field f : dto.getClass().getDeclaredFields()) {
            f.setAccessible(true);
            Object v = f.get(dto);
            String s = v == null ? "" : v.toString();
            if (f.isAnnotationPresent(NotBlank.class) && s.trim().isEmpty()) {
                errors.add(f.getName() + " must not be blank");
            }
            if (f.isAnnotationPresent(Email.class) && !s.matches("[^@\\s]+@[^@\\s]+\\.[^@\\s]+")) {
                errors.add(f.getName() + " must be a valid email");
            }
            Size size = f.getAnnotation(Size.class);
            if (size != null && s.length() < size.min()) {
                errors.add(f.getName() + " must be at least " + size.min() + " characters");
            }
        }
        return errors;
    }
}
```

**python**

```python
import re
from dataclasses import dataclass, field, fields


@dataclass(frozen=True)
class CreateUserRequestDTO:
    name: str = field(metadata={"NotBlank": True})
    email: str = field(metadata={"Email": True})
    password: str = field(metadata={"Size": {"min": 8}})


class Validator:
    EMAIL = re.compile(r"[^@\s]+@[^@\s]+\.[^@\s]+")

    @staticmethod
    def validate(dto):
        errors = []
        for f in fields(dto):
            value = getattr(dto, f.name)
            s = "" if value is None else str(value)
            if f.metadata.get("NotBlank") and not s.strip():
                errors.append(f"{f.name} must not be blank")
            if f.metadata.get("Email") and not Validator.EMAIL.fullmatch(s):
                errors.append(f"{f.name} must be a valid email")
            size = f.metadata.get("Size")
            if size is not None and len(s) < size["min"]:
                errors.append(f"{f.name} must be at least {size['min']} characters")
        return errors


def main():
    bad = CreateUserRequestDTO("", "not-an-email", "x")
    errors = Validator.validate(bad)
    print(f"Bad request rejected with {len(errors)} errors:")
    for e in errors:
        print(f"  {e}")

    good = CreateUserRequestDTO("John", "john@example.com", "password123")
    print(f"Good request errors: {len(Validator.validate(good))}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <regex>
#include <string>
#include <vector>

bool looksLikeEmail(const std::string& s) {
    static const std::regex pattern("[^@\\s]+@[^@\\s]+\\.[^@\\s]+");
    return std::regex_match(s, pattern);
}

struct CreateUserRequestDTO {
    std::string name;      // required, must not be blank
    std::string email;     // required, must look like an email
    std::string password;  // required, at least 8 characters

    // C++ has no validation annotations, so the same contract is
    // enforced in one place, at the edge, before the DTO is used
    std::vector<std::string> validate() const {
        std::vector<std::string> errors;
        if (name.find_first_not_of(" \t\n") == std::string::npos) errors.push_back("name must not be blank");
        if (!looksLikeEmail(email))      errors.push_back("email must be a valid email");
        if (password.size() < 8)         errors.push_back("password must be at least 8 characters");
        return errors;
    }
};

int main() {
    CreateUserRequestDTO bad{"", "not-an-email", "x"};
    std::vector<std::string> errors = bad.validate();
    std::cout << "Bad request rejected with " << errors.size() << " errors:\n";
    for (const auto& e : errors) std::cout << "  " << e << "\n";

    CreateUserRequestDTO good{"John", "john@example.com", "password123"};
    std::cout << "Good request errors: " << good.validate().size() << "\n";
    return 0;
}
```

**javascript**

```javascript
public record CreateUserRequestDTO(
    @NotBlank String name,
    @Email String email,
    @Size(min=8) String password
) {}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Reflection;
using System.Text.RegularExpressions;

[AttributeUsage(AttributeTargets.Property)]
class NotBlankAttribute : Attribute
{
}

[AttributeUsage(AttributeTargets.Property)]
class EmailAttribute : Attribute
{
}

[AttributeUsage(AttributeTargets.Property)]
class SizeAttribute : Attribute
{
    public int Min { get; set; }
}

sealed class CreateUserRequestDTO
{
    [NotBlank] public string Name { get; private set; }
    [Email] public string Email { get; private set; }
    [Size(Min = 8)] public string Password { get; private set; }

    public CreateUserRequestDTO(string name, string email, string password)
    {
        Name = name;
        Email = email;
        Password = password;
    }
}

static class Validator
{
    private static readonly Regex EmailPattern = new Regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$");

    public static List<string> Validate(object dto)
    {
        List<string> errors = new List<string>();
        foreach (PropertyInfo p in dto.GetType().GetProperties())
        {
            object v = p.GetValue(dto, null);
            string s = v == null ? "" : v.ToString();
            string fieldName = char.ToLowerInvariant(p.Name[0]) + p.Name.Substring(1);
            if (p.GetCustomAttribute<NotBlankAttribute>() != null && s.Trim().Length == 0)
            {
                errors.Add(fieldName + " must not be blank");
            }
            if (p.GetCustomAttribute<EmailAttribute>() != null && !EmailPattern.IsMatch(s))
            {
                errors.Add(fieldName + " must be a valid email");
            }
            SizeAttribute size = p.GetCustomAttribute<SizeAttribute>();
            if (size != null && s.Length < size.Min)
            {
                errors.Add(fieldName + " must be at least " + size.Min + " characters");
            }
        }
        return errors;
    }
}

class Program
{
    static void Main(string[] args)
    {
        CreateUserRequestDTO bad = new CreateUserRequestDTO("", "not-an-email", "x");
        List<string> errors = Validator.Validate(bad);
        Console.WriteLine("Bad request rejected with " + errors.Count + " errors:");
        foreach (string e in errors) Console.WriteLine("  " + e);

        CreateUserRequestDTO good = new CreateUserRequestDTO("John", "john@example.com", "password123");
        Console.WriteLine("Good request errors: " + Validator.Validate(good).Count);
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"reflect"
	"regexp"
	"strconv"
	"strings"
)

type CreateUserRequestDTO struct {
	Name     string `json:"name" validate:"notblank"`
	Email    string `json:"email" validate:"email"`
	Password string `json:"password" validate:"min=8"`
}

var emailPattern = regexp.MustCompile(`^[^@\s]+@[^@\s]+\.[^@\s]+$`)

func validate(dto interface{}) []string {
	var errors []string
	v := reflect.ValueOf(dto)
	t := v.Type()
	for i := 0; i < t.NumField(); i++ {
		f := t.Field(i)
		name := f.Tag.Get("json")
		s := v.Field(i).String()
		for _, rule := range strings.Split(f.Tag.Get("validate"), ",") {
			switch {
			case rule == "notblank" && strings.TrimSpace(s) == "":
				errors = append(errors, name+" must not be blank")
			case rule == "email" && !emailPattern.MatchString(s):
				errors = append(errors, name+" must be a valid email")
			case strings.HasPrefix(rule, "min="):
				min, _ := strconv.Atoi(strings.TrimPrefix(rule, "min="))
				if len(s) < min {
					errors = append(errors, fmt.Sprintf("%s must be at least %d characters", name, min))
				}
			}
		}
	}
	return errors
}

func main() {
	bad := CreateUserRequestDTO{Name: "", Email: "not-an-email", Password: "x"}
	errors := validate(bad)
	fmt.Printf("Bad request rejected with %d errors:\n", len(errors))
	for _, e := range errors {
		fmt.Println("  " + e)
	}

	good := CreateUserRequestDTO{Name: "John", Email: "john@example.com", Password: "password123"}
	fmt.Printf("Good request errors: %d\n", len(validate(good)))
}
```

---

## 10. Summary

- **A DTO is a simple data container fields only, no business logic, no behaviour. Its only job is to move data between layers or systems.
- **DTOs decouple your internal domain model from what you expose externally protecting sensitive fields, decoupling the API from the database schema, and controlling what clients can send.
- **Domain models stay inside the service layer. DTOs live at the boundary they're the first thing in (requests) and last thing out (responses).
- **Use **separate DTOs** for requests and responses they serve different purposes and have different fields.
- **Have as many DTOs as your use cases need summary, detail, create, update. Purpose-specific DTOs are cheap and clear.
- **Response DTOs should be immutable. Request DTOs should validate their input at construction time.
- **Use Java `record` for DTOs immutable, auto-generated equals/hashCode/toString, zero boilerplate.
- **Map between DTOs and domain models in a dedicated mapper class or using MapStruct keep the mapping logic out of controllers and services.
- **Never put business logic inside a DTO. If it's calculating, deciding, or validating domain rules it belongs in the service layer.
