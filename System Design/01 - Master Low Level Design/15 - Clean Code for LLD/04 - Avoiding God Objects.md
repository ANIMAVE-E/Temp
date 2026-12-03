# Avoiding God Objects

*Master Low Level Design › Clean Code for LLD*

Source: https://algorithmxlr8.io/lld/avoiding-god-objects

A God Object does not appear overnight. It starts as a normal class that gradually attracts more and more responsibilities because it is convenient to place new functionality there. Over time, that class becomes the center of the system, knowing too much, doing too much, and depending on everything around it.

This lesson focuses on prevention rather than repair. Detecting and splitting a God Object is important, but preventing one from forming in the first place is even better. Prevention is about making good architectural decisions early so that responsibilities naturally stay distributed across the system instead of accumulating in a single class.

---

## 1. Why Prevention Is Different from Detection

Detecting a God Object is a reactive activity. The code already exists, and the goal is to identify classes that have accumulated too many responsibilities.

Prevention is proactive. It happens during design, before the code is written. It involves deciding where responsibilities belong, how classes interact, and how new features will be added as the system grows.

Most God Objects are not created intentionally. They emerge because one class becomes the easiest place to add new functionality. Every individual change seems reasonable, but over time the same class receives more and more responsibilities until it becomes the center of the system.

The key to prevention is ensuring that every new responsibility gets its own proper home instead of automatically being added to the most convenient existing class.

![image.png](../images/avoiding-god-objects/1782032373945-610158686.png)

### 

### Prevention Technique 1: Assign Data Ownership Early

One of the most common causes of a God Object is shared data that has no clear owner.

When data such as the current user, application configuration, or a cache can be accessed from anywhere, new features often get added to the same convenient class. Over time, that class becomes responsible for everything.

**The solution is simple:** Every piece of shared data should have exactly one owner.

Before writing any business logic, decide which class owns the data and is responsible for modifying it. Other classes should interact with that owner instead of accessing the data directly.

#### Bad Design

In this design, one class owns unrelated pieces of state. As new features are added, more methods get attached to the same class, eventually turning it into a God Object.

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        AppContext.currentUser = new User("Asha");
        AppContext.appConfig = new Config("dark");
        AppContext.cache = new HashMap<>();
        AppContext.cache.put("order:42", "pending");

        System.out.println("Current user: " + AppContext.currentUser.getName());
        System.out.println("Theme: " + AppContext.appConfig.getTheme());
        System.out.println("Cached order:42 = " + AppContext.cache.get("order:42"));
        System.out.println("AppContext holds user, config and cache in one place");
    }
}

class AppContext {

    static User currentUser;
    static Config appConfig;
    static Map<String, Object> cache;
}

class User {
    private final String name;

    User(String name) {
        this.name = name;
    }

    String getName() {
        return name;
    }
}

class Config {
    private final String theme;

    Config(String theme) {
        this.theme = theme;
    }

    String getTheme() {
        return theme;
    }
}
```

**python**

```python
class AppContext:

    current_user = None
    app_config = None
    cache = None


class User:

    def __init__(self, name):
        self.name = name


class Config:

    def __init__(self, theme):
        self.theme = theme


def main():
    AppContext.current_user = User("Asha")
    AppContext.app_config = Config("dark")
    AppContext.cache = {}
    AppContext.cache["order:42"] = "pending"

    print(f"Current user: {AppContext.current_user.name}")
    print(f"Theme: {AppContext.app_config.theme}")
    print(f"Cached order:42 = {AppContext.cache['order:42']}")
    print("AppContext holds user, config and cache in one place")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <string>

class User;
class Config;

class AppContext {
public:
    static User* currentUser;
    static Config* appConfig;
    static std::map<std::string, void*> cache;
};

class User {
private:
    std::string name;

public:
    User(const std::string& name) : name(name) {}

    std::string getName() const {
        return name;
    }
};

class Config {
private:
    std::string theme;

public:
    Config(const std::string& theme) : theme(theme) {}

    std::string getTheme() const {
        return theme;
    }
};

User* AppContext::currentUser = nullptr;
Config* AppContext::appConfig = nullptr;
std::map<std::string, void*> AppContext::cache;

int main() {
    User user("Asha");
    Config config("dark");
    std::string pending = "pending";

    AppContext::currentUser = &user;
    AppContext::appConfig = &config;
    AppContext::cache["order:42"] = &pending;

    std::cout << "Current user: " << AppContext::currentUser->getName() << std::endl;
    std::cout << "Theme: " << AppContext::appConfig->getTheme() << std::endl;
    std::cout << "Cached order:42 = " << *static_cast<std::string*>(AppContext::cache["order:42"]) << std::endl;
    std::cout << "AppContext holds user, config and cache in one place" << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    public static void Main(string[] args)
    {
        AppContext.currentUser = new User("Asha");
        AppContext.appConfig = new Config("dark");
        AppContext.cache = new Dictionary<string, object>();
        AppContext.cache["order:42"] = "pending";

        Console.WriteLine("Current user: " + AppContext.currentUser.GetName());
        Console.WriteLine("Theme: " + AppContext.appConfig.GetTheme());
        Console.WriteLine("Cached order:42 = " + AppContext.cache["order:42"]);
        Console.WriteLine("AppContext holds user, config and cache in one place");
    }
}

class AppContext
{
    public static User currentUser;
    public static Config appConfig;
    public static Dictionary<string, object> cache;
}

class User
{
    private readonly string name;

    public User(string name)
    {
        this.name = name;
    }

    public string GetName()
    {
        return name;
    }
}

class Config
{
    private readonly string theme;

    public Config(string theme)
    {
        this.theme = theme;
    }

    public string GetTheme()
    {
        return theme;
    }
}
```

**go**

```go
package main

import "fmt"

type appContext struct {
	currentUser *User
	appConfig   *Config
	cache       map[string]interface{}
}

var AppContext appContext

type User struct {
	name string
}

func NewUser(name string) *User {
	return &User{name: name}
}

func (u *User) GetName() string {
	return u.name
}

type Config struct {
	theme string
}

func NewConfig(theme string) *Config {
	return &Config{theme: theme}
}

func (c *Config) GetTheme() string {
	return c.theme
}

func main() {
	AppContext.currentUser = NewUser("Asha")
	AppContext.appConfig = NewConfig("dark")
	AppContext.cache = map[string]interface{}{}
	AppContext.cache["order:42"] = "pending"

	fmt.Println("Current user: " + AppContext.currentUser.GetName())
	fmt.Println("Theme: " + AppContext.appConfig.GetTheme())
	fmt.Println("Cached order:42 =", AppContext.cache["order:42"])
	fmt.Println("AppContext holds user, config and cache in one place")
}
```

#### Better Design

Give each piece of state its own dedicated owner.

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        SessionManager sessions = new SessionManager();
        sessions.login(new User("Asha"));
        ConfigService configService = new ConfigService(new Config("dark"));
        RecordCache recordCache = new RecordCache();
        recordCache.put("order:42", "pending");

        System.out.println("Session user: " + sessions.getCurrentUser().getName());
        System.out.println("Config theme: " + configService.getConfig().getTheme());
        System.out.println("Cached order:42 = " + recordCache.get("order:42"));
        System.out.println("Each piece of state now has one owner");
    }
}

class SessionManager {
    private User currentUser;

    void login(User user) {
        this.currentUser = user;
    }

    User getCurrentUser() {
        return currentUser;
    }
}

class ConfigService {
    private Config config;

    ConfigService(Config config) {
        this.config = config;
    }

    Config getConfig() {
        return config;
    }
}

class RecordCache {
    private Map<String, Object> entries = new HashMap<>();

    void put(String key, Object value) {
        entries.put(key, value);
    }

    Object get(String key) {
        return entries.get(key);
    }
}

class User {
    private final String name;

    User(String name) {
        this.name = name;
    }

    String getName() {
        return name;
    }
}

class Config {
    private final String theme;

    Config(String theme) {
        this.theme = theme;
    }

    String getTheme() {
        return theme;
    }
}
```

**python**

```python
class SessionManager:

    def __init__(self):
        self._current_user = None

    def login(self, user):
        self._current_user = user

    def get_current_user(self):
        return self._current_user


class ConfigService:

    def __init__(self, config):
        self._config = config

    def get_config(self):
        return self._config


class RecordCache:

    def __init__(self):
        self._entries = {}

    def put(self, key, value):
        self._entries[key] = value

    def get(self, key):
        return self._entries.get(key)


class User:

    def __init__(self, name):
        self.name = name


class Config:

    def __init__(self, theme):
        self.theme = theme


def main():
    sessions = SessionManager()
    sessions.login(User("Asha"))
    config_service = ConfigService(Config("dark"))
    record_cache = RecordCache()
    record_cache.put("order:42", "pending")

    print(f"Session user: {sessions.get_current_user().name}")
    print(f"Config theme: {config_service.get_config().theme}")
    print(f"Cached order:42 = {record_cache.get('order:42')}")
    print("Each piece of state now has one owner")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <string>

class User {
private:
    std::string name;

public:
    User(const std::string& name) : name(name) {}

    std::string getName() const {
        return name;
    }
};

class Config {
private:
    std::string theme;

public:
    Config(const std::string& theme) : theme(theme) {}

    std::string getTheme() const {
        return theme;
    }
};

class SessionManager {
private:
    User* currentUser = nullptr;

public:
    void login(User* user) {
        currentUser = user;
    }

    User* getCurrentUser() const {
        return currentUser;
    }
};

class ConfigService {
private:
    Config* config;

public:
    ConfigService(Config* config) : config(config) {}

    Config* getConfig() const {
        return config;
    }
};

class RecordCache {
private:
    std::map<std::string, void*> entries;

public:
    void put(const std::string& key, void* value) {
        entries[key] = value;
    }

    void* get(const std::string& key) const {
        auto it = entries.find(key);
        return it == entries.end() ? nullptr : it->second;
    }
};

int main() {
    User user("Asha");
    Config config("dark");
    std::string pending = "pending";

    SessionManager sessions;
    sessions.login(&user);
    ConfigService configService(&config);
    RecordCache recordCache;
    recordCache.put("order:42", &pending);

    std::cout << "Session user: " << sessions.getCurrentUser()->getName() << std::endl;
    std::cout << "Config theme: " << configService.getConfig()->getTheme() << std::endl;
    std::cout << "Cached order:42 = " << *static_cast<std::string*>(recordCache.get("order:42")) << std::endl;
    std::cout << "Each piece of state now has one owner" << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    public static void Main(string[] args)
    {
        SessionManager sessions = new SessionManager();
        sessions.Login(new User("Asha"));
        ConfigService configService = new ConfigService(new Config("dark"));
        RecordCache recordCache = new RecordCache();
        recordCache.Put("order:42", "pending");

        Console.WriteLine("Session user: " + sessions.GetCurrentUser().GetName());
        Console.WriteLine("Config theme: " + configService.GetConfig().GetTheme());
        Console.WriteLine("Cached order:42 = " + recordCache.Get("order:42"));
        Console.WriteLine("Each piece of state now has one owner");
    }
}

class SessionManager
{
    private User currentUser;

    public void Login(User user)
    {
        currentUser = user;
    }

    public User GetCurrentUser()
    {
        return currentUser;
    }
}

class ConfigService
{
    private Config config;

    public ConfigService(Config config)
    {
        this.config = config;
    }

    public Config GetConfig()
    {
        return config;
    }
}

class RecordCache
{
    private Dictionary<string, object> entries = new Dictionary<string, object>();

    public void Put(string key, object value)
    {
        entries[key] = value;
    }

    public object Get(string key)
    {
        object value;
        return entries.TryGetValue(key, out value) ? value : null;
    }
}

class User
{
    private readonly string name;

    public User(string name)
    {
        this.name = name;
    }

    public string GetName()
    {
        return name;
    }
}

class Config
{
    private readonly string theme;

    public Config(string theme)
    {
        this.theme = theme;
    }

    public string GetTheme()
    {
        return theme;
    }
}
```

**go**

```go
package main

import "fmt"

type SessionManager struct {
	currentUser *User
}

func (s *SessionManager) Login(user *User) {
	s.currentUser = user
}

func (s *SessionManager) GetCurrentUser() *User {
	return s.currentUser
}

type ConfigService struct {
	config *Config
}

func NewConfigService(config *Config) *ConfigService {
	return &ConfigService{config: config}
}

func (c *ConfigService) GetConfig() *Config {
	return c.config
}

type RecordCache struct {
	entries map[string]interface{}
}

func NewRecordCache() *RecordCache {
	return &RecordCache{entries: map[string]interface{}{}}
}

func (r *RecordCache) Put(key string, value interface{}) {
	r.entries[key] = value
}

func (r *RecordCache) Get(key string) interface{} {
	return r.entries[key]
}

type User struct {
	name string
}

func NewUser(name string) *User {
	return &User{name: name}
}

func (u *User) GetName() string {
	return u.name
}

type Config struct {
	theme string
}

func NewConfig(theme string) *Config {
	return &Config{theme: theme}
}

func (c *Config) GetTheme() string {
	return c.theme
}

func main() {
	sessions := &SessionManager{}
	sessions.Login(NewUser("Asha"))
	configService := NewConfigService(NewConfig("dark"))
	recordCache := NewRecordCache()
	recordCache.Put("order:42", "pending")

	fmt.Println("Session user: " + sessions.GetCurrentUser().GetName())
	fmt.Println("Config theme: " + configService.GetConfig().GetTheme())
	fmt.Println("Cached order:42 =", recordCache.Get("order:42"))
	fmt.Println("Each piece of state now has one owner")
}
```

Now each class has a clear responsibility, and new features naturally go to the correct place instead of accumulating in a single central class.

---

### Prevention Technique 2: Use a Facade, Not a God Object

Sometimes multiple subsystems need to work together to complete a task. A common mistake is putting all that logic into one large class, which eventually grows into a God Object.

The better approach is to use a **Facade**. A facade acts as a single entry point for clients, but it does not own the actual business logic. Instead, it forwards work to the classes responsible for each concern.

#### Facade vs God Object

A God Object performs the work itself. A Facade simply coordinates existing services.

The key rule is:** A facade should route requests, not implement business logic.

#### Example

The checkout process needs pricing, inventory, and payment services. Instead of placing all that logic in one large class, a facade delegates the work to the appropriate services.

**java**

```java
import java.util.Arrays;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Cart cart = new Cart(Arrays.asList(new Item("keyboard", 49.5), new Item("mouse", 25.0)));
        CheckoutFacade facade = new CheckoutFacade(new PricingEngine(), new InventoryService(), new PaymentGateway());

        Receipt receipt = facade.checkout(cart);
        System.out.println(receipt.summary());
    }
}

class CheckoutFacade {

    private final PricingEngine pricing;
    private final InventoryService inventory;
    private final PaymentGateway payments;

    CheckoutFacade(PricingEngine pricing, InventoryService inventory, PaymentGateway payments) {
        this.pricing = pricing;
        this.inventory = inventory;
        this.payments = payments;
    }

    Receipt checkout(Cart cart) {
        double total = pricing.calculateTotal(cart);
        inventory.reserve(cart.items());
        PaymentResult result = payments.charge(total);
        return new Receipt(cart, total, result);
    }
}

class Item {
    private final String name;
    private final double price;

    Item(String name, double price) {
        this.name = name;
        this.price = price;
    }

    String name() {
        return name;
    }

    double price() {
        return price;
    }
}

class Cart {
    private final List<Item> items;

    Cart(List<Item> items) {
        this.items = items;
    }

    List<Item> items() {
        return items;
    }
}

class PricingEngine {
    double calculateTotal(Cart cart) {
        double total = 0;
        for (Item item : cart.items()) {
            total += item.price();
        }
        System.out.println("Pricing total: " + total);
        return total;
    }
}

class InventoryService {
    void reserve(List<Item> items) {
        for (Item item : items) {
            System.out.println("Reserved " + item.name());
        }
    }
}

class PaymentGateway {
    PaymentResult charge(double amount) {
        System.out.println("Charged " + amount);
        return new PaymentResult(true, "TXN-1001");
    }
}

class PaymentResult {
    private final boolean success;
    private final String transactionId;

    PaymentResult(boolean success, String transactionId) {
        this.success = success;
        this.transactionId = transactionId;
    }

    boolean isSuccess() {
        return success;
    }

    String getTransactionId() {
        return transactionId;
    }
}

class Receipt {
    private final Cart cart;
    private final double total;
    private final PaymentResult result;

    Receipt(Cart cart, double total, PaymentResult result) {
        this.cart = cart;
        this.total = total;
        this.result = result;
    }

    String summary() {
        String status = result.isSuccess() ? "paid" : "failed";
        return "Receipt: " + cart.items().size() + " items, total " + total + ", " + status + " " + result.getTransactionId();
    }
}
```

**python**

```python
class CheckoutFacade:

    def __init__(self, pricing, inventory, payments):
        self.pricing = pricing
        self.inventory = inventory
        self.payments = payments

    def checkout(self, cart):
        total = self.pricing.calculate_total(cart)
        self.inventory.reserve(cart.items)
        result = self.payments.charge(total)
        return Receipt(cart, total, result)


class Item:

    def __init__(self, name, price):
        self.name = name
        self.price = price


class Cart:

    def __init__(self, items):
        self.items = items


class PricingEngine:

    def calculate_total(self, cart):
        total = 0.0
        for item in cart.items:
            total += item.price
        print(f"Pricing total: {total}")
        return total


class InventoryService:

    def reserve(self, items):
        for item in items:
            print(f"Reserved {item.name}")


class PaymentGateway:

    def charge(self, amount):
        print(f"Charged {amount}")
        return PaymentResult(True, "TXN-1001")


class PaymentResult:

    def __init__(self, success, transaction_id):
        self.success = success
        self.transaction_id = transaction_id


class Receipt:

    def __init__(self, cart, total, result):
        self.cart = cart
        self.total = total
        self.result = result

    def summary(self):
        status = "paid" if self.result.success else "failed"
        return f"Receipt: {len(self.cart.items)} items, total {self.total}, {status} {self.result.transaction_id}"


def main():
    cart = Cart([Item("keyboard", 49.5), Item("mouse", 25.0)])
    facade = CheckoutFacade(PricingEngine(), InventoryService(), PaymentGateway())

    receipt = facade.checkout(cart)
    print(receipt.summary())


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

std::string formatDouble(double value) {
    std::ostringstream out;
    out << value;
    std::string text = out.str();
    if (text.find('.') == std::string::npos) {
        text += ".0";
    }
    return text;
}

class Item {
private:
    std::string itemName;
    double itemPrice;

public:
    Item(const std::string& name, double price) : itemName(name), itemPrice(price) {}

    std::string name() const {
        return itemName;
    }

    double price() const {
        return itemPrice;
    }
};

class Cart {
private:
    std::vector<Item> cartItems;

public:
    Cart(const std::vector<Item>& items) : cartItems(items) {}

    const std::vector<Item>& items() const {
        return cartItems;
    }
};

class PricingEngine {
public:
    double calculateTotal(const Cart& cart) {
        double total = 0;
        for (const Item& item : cart.items()) {
            total += item.price();
        }
        std::cout << "Pricing total: " << formatDouble(total) << std::endl;
        return total;
    }
};

class InventoryService {
public:
    void reserve(const std::vector<Item>& items) {
        for (const Item& item : items) {
            std::cout << "Reserved " << item.name() << std::endl;
        }
    }
};

class PaymentResult {
private:
    bool success;
    std::string transactionId;

public:
    PaymentResult(bool success, const std::string& transactionId) : success(success), transactionId(transactionId) {}

    bool isSuccess() const {
        return success;
    }

    std::string getTransactionId() const {
        return transactionId;
    }
};

class PaymentGateway {
public:
    PaymentResult charge(double amount) {
        std::cout << "Charged " << formatDouble(amount) << std::endl;
        return PaymentResult(true, "TXN-1001");
    }
};

class Receipt {
private:
    Cart cart;
    double total;
    PaymentResult result;

public:
    Receipt(const Cart& cart, double total, const PaymentResult& result) : cart(cart), total(total), result(result) {}

    std::string summary() const {
        std::string status = result.isSuccess() ? "paid" : "failed";
        return "Receipt: " + std::to_string(cart.items().size()) + " items, total " + formatDouble(total) + ", " + status + " " + result.getTransactionId();
    }
};

class CheckoutFacade {
private:
    PricingEngine* pricing;
    InventoryService* inventory;
    PaymentGateway* payments;

public:
    CheckoutFacade(PricingEngine* pricing, InventoryService* inventory, PaymentGateway* payments)
        : pricing(pricing), inventory(inventory), payments(payments) {}

    Receipt checkout(Cart cart) {
        double total = pricing->calculateTotal(cart);
        inventory->reserve(cart.items());
        PaymentResult result = payments->charge(total);
        return Receipt(cart, total, result);
    }
};

int main() {
    Cart cart({Item("keyboard", 49.5), Item("mouse", 25.0)});
    PricingEngine pricing;
    InventoryService inventory;
    PaymentGateway payments;
    CheckoutFacade facade(&pricing, &inventory, &payments);

    Receipt receipt = facade.checkout(cart);
    std::cout << receipt.summary() << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        Cart cart = new Cart(new List<Item> { new Item("keyboard", 49.5), new Item("mouse", 25.0) });
        CheckoutFacade facade = new CheckoutFacade(new PricingEngine(), new InventoryService(), new PaymentGateway());

        Receipt receipt = facade.Checkout(cart);
        Console.WriteLine(receipt.Summary());
    }

    public static string FormatDouble(double value)
    {
        string text = value.ToString(CultureInfo.InvariantCulture);
        if (!text.Contains("."))
        {
            text += ".0";
        }
        return text;
    }
}

class CheckoutFacade
{
    private readonly PricingEngine pricing;
    private readonly InventoryService inventory;
    private readonly PaymentGateway payments;

    public CheckoutFacade(PricingEngine pricing, InventoryService inventory, PaymentGateway payments)
    {
        this.pricing = pricing;
        this.inventory = inventory;
        this.payments = payments;
    }

    public Receipt Checkout(Cart cart)
    {
        double total = pricing.CalculateTotal(cart);
        inventory.Reserve(cart.Items);
        PaymentResult result = payments.Charge(total);
        return new Receipt(cart, total, result);
    }
}

class Item
{
    public string Name { get; private set; }
    public double Price { get; private set; }

    public Item(string name, double price)
    {
        Name = name;
        Price = price;
    }
}

class Cart
{
    public List<Item> Items { get; private set; }

    public Cart(List<Item> items)
    {
        Items = items;
    }
}

class PricingEngine
{
    public double CalculateTotal(Cart cart)
    {
        double total = 0;
        foreach (Item item in cart.Items)
        {
            total += item.Price;
        }
        Console.WriteLine("Pricing total: " + Program.FormatDouble(total));
        return total;
    }
}

class InventoryService
{
    public void Reserve(List<Item> items)
    {
        foreach (Item item in items)
        {
            Console.WriteLine("Reserved " + item.Name);
        }
    }
}

class PaymentGateway
{
    public PaymentResult Charge(double amount)
    {
        Console.WriteLine("Charged " + Program.FormatDouble(amount));
        return new PaymentResult(true, "TXN-1001");
    }
}

class PaymentResult
{
    public bool Success { get; private set; }
    public string TransactionId { get; private set; }

    public PaymentResult(bool success, string transactionId)
    {
        Success = success;
        TransactionId = transactionId;
    }
}

class Receipt
{
    private readonly Cart cart;
    private readonly double total;
    private readonly PaymentResult result;

    public Receipt(Cart cart, double total, PaymentResult result)
    {
        this.cart = cart;
        this.total = total;
        this.result = result;
    }

    public string Summary()
    {
        string status = result.Success ? "paid" : "failed";
        return "Receipt: " + cart.Items.Count + " items, total " + Program.FormatDouble(total) + ", " + status + " " + result.TransactionId;
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func formatDouble(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type CheckoutFacade struct {
	pricing   *PricingEngine
	inventory *InventoryService
	payments  *PaymentGateway
}

func NewCheckoutFacade(pricing *PricingEngine, inventory *InventoryService, payments *PaymentGateway) *CheckoutFacade {
	return &CheckoutFacade{pricing: pricing, inventory: inventory, payments: payments}
}

func (f *CheckoutFacade) Checkout(cart *Cart) *Receipt {
	total := f.pricing.CalculateTotal(cart)
	f.inventory.Reserve(cart.Items())
	result := f.payments.Charge(total)
	return NewReceipt(cart, total, result)
}

type Item struct {
	name  string
	price float64
}

func (i Item) Name() string {
	return i.name
}

func (i Item) Price() float64 {
	return i.price
}

type Cart struct {
	items []Item
}

func (c *Cart) Items() []Item {
	return c.items
}

type PricingEngine struct{}

func (p *PricingEngine) CalculateTotal(cart *Cart) float64 {
	total := 0.0
	for _, item := range cart.Items() {
		total += item.Price()
	}
	fmt.Println("Pricing total: " + formatDouble(total))
	return total
}

type InventoryService struct{}

func (s *InventoryService) Reserve(items []Item) {
	for _, item := range items {
		fmt.Println("Reserved " + item.Name())
	}
}

type PaymentGateway struct{}

func (g *PaymentGateway) Charge(amount float64) *PaymentResult {
	fmt.Println("Charged " + formatDouble(amount))
	return &PaymentResult{success: true, transactionID: "TXN-1001"}
}

type PaymentResult struct {
	success       bool
	transactionID string
}

func (r *PaymentResult) IsSuccess() bool {
	return r.success
}

func (r *PaymentResult) GetTransactionID() string {
	return r.transactionID
}

type Receipt struct {
	cart   *Cart
	total  float64
	result *PaymentResult
}

func NewReceipt(cart *Cart, total float64, result *PaymentResult) *Receipt {
	return &Receipt{cart: cart, total: total, result: result}
}

func (r *Receipt) Summary() string {
	status := "failed"
	if r.result.IsSuccess() {
		status = "paid"
	}
	return "Receipt: " + strconv.Itoa(len(r.cart.Items())) + " items, total " + formatDouble(r.total) + ", " + status + " " + r.result.GetTransactionID()
}

func main() {
	cart := &Cart{items: []Item{{name: "keyboard", price: 49.5}, {name: "mouse", price: 25.0}}}
	facade := NewCheckoutFacade(&PricingEngine{}, &InventoryService{}, &PaymentGateway{})

	receipt := facade.Checkout(cart)
	fmt.Println(receipt.Summary())
}
```

Notice that the facade owns no business rules. Pricing decisions belong to `PricingEngine`, inventory management belongs to `InventoryService`, and payment processing belongs to `PaymentGateway`.

As long as the facade only delegates work, it remains a simple coordinator rather than becoming a God Object.

---

### Prevention Technique 3: Use a Mediator for Communication

A God Object often forms when many objects need to communicate with each other. Over time, one object starts holding references to all the others and becomes the central hub of the system.

The **Mediator Pattern** prevents this by introducing a dedicated object that manages communication between participants.

#### Example

In a chat application, users communicate through a chat room instead of directly referencing other users.

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        ChatRoom room = new ChatRoom();
        User alice = new User("Alice", room);
        User bob = new User("Bob", room);
        User carol = new User("Carol", room);
        room.register(alice);
        room.register(bob);
        room.register(carol);

        alice.send("Hi team");
        bob.send("Hello Alice");
    }
}

interface ChatMediator {
    void sendMessage(String msg, User from);
}

class ChatRoom implements ChatMediator {

    private List<User> users = new ArrayList<>();

    void register(User user) {
        users.add(user);
    }

    public void sendMessage(String msg, User from) {
        for (User user : users) {
            if (user != from) {
                user.receive(msg, from);
            }
        }
    }
}

class User {

    private final String name;
    private final ChatMediator mediator;

    User(String name, ChatMediator mediator) {
        this.name = name;
        this.mediator = mediator;
    }

    String getName() {
        return name;
    }

    void send(String msg) {
        mediator.sendMessage(msg, this);
    }

    void receive(String msg, User from) {
        System.out.println(name + " received \"" + msg + "\" from " + from.getName());
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class ChatMediator(ABC):

    @abstractmethod
    def send_message(self, msg, sender):
        pass


class ChatRoom(ChatMediator):

    def __init__(self):
        self._users = []

    def register(self, user):
        self._users.append(user)

    def send_message(self, msg, sender):
        for user in self._users:
            if user is not sender:
                user.receive(msg, sender)


class User:

    def __init__(self, name, mediator):
        self.name = name
        self._mediator = mediator

    def send(self, msg):
        self._mediator.send_message(msg, self)

    def receive(self, msg, sender):
        print(f"{self.name} received \"{msg}\" from {sender.name}")


def main():
    room = ChatRoom()
    alice = User("Alice", room)
    bob = User("Bob", room)
    carol = User("Carol", room)
    room.register(alice)
    room.register(bob)
    room.register(carol)

    alice.send("Hi team")
    bob.send("Hello Alice")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

class User;

class ChatMediator {
public:
    virtual void sendMessage(const std::string& msg, User* from) = 0;
    virtual ~ChatMediator() {}
};

class ChatRoom : public ChatMediator {
private:
    std::vector<User*> users;

public:
    void registerUser(User* user) {
        users.push_back(user);
    }

    void sendMessage(const std::string& msg, User* from) override;
};

class User {
private:
    std::string name;
    ChatMediator* mediator;

public:
    User(const std::string& name, ChatMediator* mediator) : name(name), mediator(mediator) {}

    std::string getName() const {
        return name;
    }

    void send(const std::string& msg) {
        mediator->sendMessage(msg, this);
    }

    void receive(const std::string& msg, User* from) {
        std::cout << name << " received \"" << msg << "\" from " << from->getName() << std::endl;
    }
};

void ChatRoom::sendMessage(const std::string& msg, User* from) {
    for (User* user : users) {
        if (user != from) {
            user->receive(msg, from);
        }
    }
}

int main() {
    ChatRoom room;
    User alice("Alice", &room);
    User bob("Bob", &room);
    User carol("Carol", &room);
    room.registerUser(&alice);
    room.registerUser(&bob);
    room.registerUser(&carol);

    alice.send("Hi team");
    bob.send("Hello Alice");
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    public static void Main(string[] args)
    {
        ChatRoom room = new ChatRoom();
        User alice = new User("Alice", room);
        User bob = new User("Bob", room);
        User carol = new User("Carol", room);
        room.Register(alice);
        room.Register(bob);
        room.Register(carol);

        alice.Send("Hi team");
        bob.Send("Hello Alice");
    }
}

interface ChatMediator
{
    void SendMessage(string msg, User from);
}

class ChatRoom : ChatMediator
{
    private List<User> users = new List<User>();

    public void Register(User user)
    {
        users.Add(user);
    }

    public void SendMessage(string msg, User from)
    {
        foreach (User user in users)
        {
            if (user != from)
            {
                user.Receive(msg, from);
            }
        }
    }
}

class User
{
    private readonly string name;
    private readonly ChatMediator mediator;

    public User(string name, ChatMediator mediator)
    {
        this.name = name;
        this.mediator = mediator;
    }

    public string GetName()
    {
        return name;
    }

    public void Send(string msg)
    {
        mediator.SendMessage(msg, this);
    }

    public void Receive(string msg, User from)
    {
        Console.WriteLine(name + " received \"" + msg + "\" from " + from.GetName());
    }
}
```

**go**

```go
package main

import "fmt"

type ChatMediator interface {
	SendMessage(msg string, from *User)
}

type ChatRoom struct {
	users []*User
}

func (r *ChatRoom) Register(user *User) {
	r.users = append(r.users, user)
}

func (r *ChatRoom) SendMessage(msg string, from *User) {
	for _, user := range r.users {
		if user != from {
			user.Receive(msg, from)
		}
	}
}

type User struct {
	name     string
	mediator ChatMediator
}

func NewUser(name string, mediator ChatMediator) *User {
	return &User{name: name, mediator: mediator}
}

func (u *User) GetName() string {
	return u.name
}

func (u *User) Send(msg string) {
	u.mediator.SendMessage(msg, u)
}

func (u *User) Receive(msg string, from *User) {
	fmt.Println(u.name + " received \"" + msg + "\" from " + from.GetName())
}

func main() {
	room := &ChatRoom{}
	alice := NewUser("Alice", room)
	bob := NewUser("Bob", room)
	carol := NewUser("Carol", room)
	room.Register(alice)
	room.Register(bob)
	room.Register(carol)

	alice.Send("Hi team")
	bob.Send("Hello Alice")
}
```

Notice that a`User`never references another`User`. The mediator handles all communication, preventing any participant from gradually becoming a God Object.

---

### Prevention Technique 4: Enforce Module Boundaries

Preventing God Objects is not only a class-level concern. The same problem can appear at the module or package level.

A common warning sign is a module that every other part of the system depends on. Over time, it becomes a dumping ground for unrelated functionality and turns into a system-wide God Object.

If Module A depends on Module B, Module B should not depend on Module A. Circular dependencies cause modules to accumulate each other's responsibilities and become tightly coupled.

Another common problem is a generic `utils` or `common` module. These modules often become the default home for code that does not have a clear owner.

The solution is to define clear module responsibilities and ensure that every piece of functionality has a proper home instead of collecting unrelated code in a shared location.

---

## 2. Concrete Refactoring Techniques

Once a class has already accumulated too many responsibilities, prevention advice is not enough. The following techniques are the practical tools for pulling a growing class apart before it hardens into something nobody wants to touch.

#### Extract Class

Extract Class is the most direct tool against a God Object. Look for a group of fields and methods inside the class that only ever talk to each other and rarely touch the rest of the class. That cluster is a hidden class waiting to be pulled out.

The mechanical steps are consistent every time. First, create the new class and give it a name that describes the cluster of behavior, not a generic name like Helper or Manager. Second, move the relevant fields into the new class. Third, move the methods that operate on those fields, adjusting them to use the new class instance instead of the fields directly. Finally, replace the original fields and methods in the old class with a reference to the new class and thin delegating calls.

#### Extract Interface

Extract Interface addresses a different symptom of a God Object: callers that only need a small slice of its behavior but end up depending on the entire class because that is the only thing available.

Instead of exposing the whole class, define a narrow interface that captures exactly what a given group of callers needs, then have the class implement that interface alongside any others. A reporting module might only need a ReceiptSource interface with one method, while an admin module needs a broader OrderAdministration interface. Each caller depends on the smallest interface that satisfies it, which does not immediately shrink the implementing class but stops new callers from reinforcing the assumption that everything belongs in one place.

#### Move Method to the Class That Actually Owns the Data

A method that spends most of its logic reading fields from another object, rather than from its own object, is a sign known as feature envy. It is a strong hint that the method is living in the wrong class.

The fix is to move the method to the class whose data it depends on most heavily. If a method on OrderManager mostly reads and manipulates fields on a Cart object, that method belongs on Cart, or on a small class dedicated to cart calculations, not on the order manager.

---

## 3. Step by Step: Refactoring a God Object into Focused Classes

The techniques above are easier to apply with a concrete example. Consider an OrderManager class that has grown to handle charging the customer, updating inventory, sending a confirmation email, and logging, all inside a single placeOrder method. It is still small enough to read comfortably, but every new requirement, a discount rule, a new notification channel, a retry policy for payments, has nowhere to go except back into this same method, which is exactly how a God Object grows.

**java**

```java
import java.util.Arrays;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        OrderManager manager = new OrderManager(new PaymentGateway(1000.0), new InventoryStore(), new EmailClient(), new Logger());

        Order first = new Order("ORD-1", "cust-7", "asha@example.com", Arrays.asList(new Item("KB-1", 49.5, 1), new Item("MS-2", 25.0, 2)));
        manager.placeOrder(first);

        Order second = new Order("ORD-2", "cust-9", "ravi@example.com", Arrays.asList(new Item("TV-9", 1200.0, 1)));
        try {
            manager.placeOrder(second);
        } catch (PaymentException e) {
            System.out.println("Order " + second.id() + " failed: " + e.getMessage());
        }
    }
}

class OrderManager {

    private PaymentGateway paymentGateway;
    private InventoryStore inventoryStore;
    private EmailClient emailClient;
    private Logger logger;

    OrderManager(PaymentGateway paymentGateway, InventoryStore inventoryStore, EmailClient emailClient, Logger logger) {
        this.paymentGateway = paymentGateway;
        this.inventoryStore = inventoryStore;
        this.emailClient = emailClient;
        this.logger = logger;
    }

    void placeOrder(Order order) {
        double total = order.items().stream().mapToDouble(Item::price).sum();
        boolean charged = paymentGateway.charge(order.customerId(), total);
        if (!charged) {
            logger.log("payment failed for order " + order.id());
            throw new PaymentException("charge declined");
        }
        for (Item item : order.items()) {
            inventoryStore.decrement(item.sku(), item.quantity());
        }
        emailClient.send(order.customerEmail(), "Order confirmed", buildReceiptText(order, total));
        logger.log("order placed " + order.id());
    }

    private String buildReceiptText(Order order, double total) {
        return "Thanks for your order, total: " + total;
    }
}

class Item {
    private final String sku;
    private final double price;
    private final int quantity;

    Item(String sku, double price, int quantity) {
        this.sku = sku;
        this.price = price;
        this.quantity = quantity;
    }

    String sku() {
        return sku;
    }

    double price() {
        return price;
    }

    int quantity() {
        return quantity;
    }
}

class Order {
    private final String id;
    private final String customerId;
    private final String customerEmail;
    private final List<Item> items;

    Order(String id, String customerId, String customerEmail, List<Item> items) {
        this.id = id;
        this.customerId = customerId;
        this.customerEmail = customerEmail;
        this.items = items;
    }

    String id() {
        return id;
    }

    String customerId() {
        return customerId;
    }

    String customerEmail() {
        return customerEmail;
    }

    List<Item> items() {
        return items;
    }
}

class PaymentGateway {
    private final double limit;

    PaymentGateway(double limit) {
        this.limit = limit;
    }

    boolean charge(String customerId, double amount) {
        System.out.println("Charging " + customerId + " for " + amount);
        return amount <= limit;
    }
}

class InventoryStore {
    void decrement(String sku, int quantity) {
        System.out.println("Stock " + sku + " reduced by " + quantity);
    }
}

class EmailClient {
    void send(String to, String subject, String body) {
        System.out.println("Email to " + to + " [" + subject + "] " + body);
    }
}

class Logger {
    void log(String message) {
        System.out.println("LOG " + message);
    }
}

class PaymentException extends RuntimeException {
    PaymentException(String message) {
        super(message);
    }
}
```

**python**

```python
class OrderManager:

    def __init__(self, payment_gateway, inventory_store, email_client, logger):
        self.payment_gateway = payment_gateway
        self.inventory_store = inventory_store
        self.email_client = email_client
        self.logger = logger

    def place_order(self, order):
        total = sum(item.price for item in order.items)
        charged = self.payment_gateway.charge(order.customer_id, total)
        if not charged:
            self.logger.log(f"payment failed for order {order.id}")
            raise PaymentException("charge declined")
        for item in order.items:
            self.inventory_store.decrement(item.sku, item.quantity)
        self.email_client.send(order.customer_email, "Order confirmed", self._build_receipt_text(order, total))
        self.logger.log(f"order placed {order.id}")

    def _build_receipt_text(self, order, total):
        return f"Thanks for your order, total: {total}"


class PaymentException(Exception):
    pass


class Item:

    def __init__(self, sku, price, quantity):
        self.sku = sku
        self.price = price
        self.quantity = quantity


class Order:

    def __init__(self, order_id, customer_id, customer_email, items):
        self.id = order_id
        self.customer_id = customer_id
        self.customer_email = customer_email
        self.items = items


class PaymentGateway:

    def __init__(self, limit):
        self.limit = limit

    def charge(self, customer_id, amount):
        print(f"Charging {customer_id} for {amount}")
        return amount <= self.limit


class InventoryStore:

    def decrement(self, sku, quantity):
        print(f"Stock {sku} reduced by {quantity}")


class EmailClient:

    def send(self, to, subject, body):
        print(f"Email to {to} [{subject}] {body}")


class Logger:

    def log(self, message):
        print(f"LOG {message}")


def main():
    manager = OrderManager(PaymentGateway(1000.0), InventoryStore(), EmailClient(), Logger())

    first = Order("ORD-1", "cust-7", "asha@example.com", [Item("KB-1", 49.5, 1), Item("MS-2", 25.0, 2)])
    manager.place_order(first)

    second = Order("ORD-2", "cust-9", "ravi@example.com", [Item("TV-9", 1200.0, 1)])
    try:
        manager.place_order(second)
    except PaymentException as e:
        print(f"Order {second.id} failed: {e}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

std::string formatDouble(double value) {
    std::ostringstream out;
    out << value;
    std::string text = out.str();
    if (text.find('.') == std::string::npos) {
        text += ".0";
    }
    return text;
}

class Item {
private:
    std::string itemSku;
    double itemPrice;
    int itemQuantity;

public:
    Item(const std::string& sku, double price, int quantity) : itemSku(sku), itemPrice(price), itemQuantity(quantity) {}

    std::string sku() const {
        return itemSku;
    }

    double price() const {
        return itemPrice;
    }

    int quantity() const {
        return itemQuantity;
    }
};

class Order {
private:
    std::string orderId;
    std::string orderCustomerId;
    std::string orderCustomerEmail;
    std::vector<Item> orderItems;

public:
    Order(const std::string& id, const std::string& customerId, const std::string& customerEmail, const std::vector<Item>& items)
        : orderId(id), orderCustomerId(customerId), orderCustomerEmail(customerEmail), orderItems(items) {}

    std::string id() const {
        return orderId;
    }

    std::string customerId() const {
        return orderCustomerId;
    }

    std::string customerEmail() const {
        return orderCustomerEmail;
    }

    const std::vector<Item>& items() const {
        return orderItems;
    }
};

class PaymentGateway {
private:
    double limit;

public:
    PaymentGateway(double limit) : limit(limit) {}

    bool charge(const std::string& customerId, double amount) {
        std::cout << "Charging " << customerId << " for " << formatDouble(amount) << std::endl;
        return amount <= limit;
    }
};

class InventoryStore {
public:
    void decrement(const std::string& sku, int quantity) {
        std::cout << "Stock " << sku << " reduced by " << quantity << std::endl;
    }
};

class EmailClient {
public:
    void send(const std::string& to, const std::string& subject, const std::string& body) {
        std::cout << "Email to " << to << " [" << subject << "] " << body << std::endl;
    }
};

class Logger {
public:
    void log(const std::string& message) {
        std::cout << "LOG " << message << std::endl;
    }
};

class PaymentException {
public:
    PaymentException(const std::string& msg) : message(msg) {}
    std::string message;
};

class OrderManager {
private:
    PaymentGateway* paymentGateway;
    InventoryStore* inventoryStore;
    EmailClient* emailClient;
    Logger* logger;

    std::string buildReceiptText(const Order& order, double total) {
        return "Thanks for your order, total: " + formatDouble(total);
    }

public:
    OrderManager(PaymentGateway* paymentGateway, InventoryStore* inventoryStore, EmailClient* emailClient, Logger* logger)
        : paymentGateway(paymentGateway), inventoryStore(inventoryStore), emailClient(emailClient), logger(logger) {}

    void placeOrder(const Order& order) {
        double total = 0;
        for (const Item& item : order.items()) {
            total += item.price();
        }
        bool charged = paymentGateway->charge(order.customerId(), total);
        if (!charged) {
            logger->log("payment failed for order " + order.id());
            throw PaymentException("charge declined");
        }
        for (const Item& item : order.items()) {
            inventoryStore->decrement(item.sku(), item.quantity());
        }
        emailClient->send(order.customerEmail(), "Order confirmed", buildReceiptText(order, total));
        logger->log("order placed " + order.id());
    }
};

int main() {
    PaymentGateway gateway(1000.0);
    InventoryStore inventoryStore;
    EmailClient emailClient;
    Logger logger;
    OrderManager manager(&gateway, &inventoryStore, &emailClient, &logger);

    Order first("ORD-1", "cust-7", "asha@example.com", {Item("KB-1", 49.5, 1), Item("MS-2", 25.0, 2)});
    manager.placeOrder(first);

    Order second("ORD-2", "cust-9", "ravi@example.com", {Item("TV-9", 1200.0, 1)});
    try {
        manager.placeOrder(second);
    } catch (const PaymentException& e) {
        std::cout << "Order " << second.id() << " failed: " << e.message << std::endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

public class Program
{
    public static void Main(string[] args)
    {
        OrderManager manager = new OrderManager(new PaymentGateway(1000.0), new InventoryStore(), new EmailClient(), new Logger());

        Order first = new Order("ORD-1", "cust-7", "asha@example.com", new List<Item> { new Item("KB-1", 49.5, 1), new Item("MS-2", 25.0, 2) });
        manager.PlaceOrder(first);

        Order second = new Order("ORD-2", "cust-9", "ravi@example.com", new List<Item> { new Item("TV-9", 1200.0, 1) });
        try
        {
            manager.PlaceOrder(second);
        }
        catch (PaymentException e)
        {
            Console.WriteLine("Order " + second.Id + " failed: " + e.Message);
        }
    }

    public static string FormatDouble(double value)
    {
        string text = value.ToString(CultureInfo.InvariantCulture);
        if (!text.Contains("."))
        {
            text += ".0";
        }
        return text;
    }
}

class OrderManager
{
    private PaymentGateway paymentGateway;
    private InventoryStore inventoryStore;
    private EmailClient emailClient;
    private Logger logger;

    public OrderManager(PaymentGateway paymentGateway, InventoryStore inventoryStore, EmailClient emailClient, Logger logger)
    {
        this.paymentGateway = paymentGateway;
        this.inventoryStore = inventoryStore;
        this.emailClient = emailClient;
        this.logger = logger;
    }

    public void PlaceOrder(Order order)
    {
        double total = order.Items.Sum(item => item.Price);
        bool charged = paymentGateway.Charge(order.CustomerId, total);
        if (!charged)
        {
            logger.Log("payment failed for order " + order.Id);
            throw new PaymentException("charge declined");
        }
        foreach (Item item in order.Items)
        {
            inventoryStore.Decrement(item.Sku, item.Quantity);
        }
        emailClient.Send(order.CustomerEmail, "Order confirmed", BuildReceiptText(order, total));
        logger.Log("order placed " + order.Id);
    }

    private string BuildReceiptText(Order order, double total)
    {
        return "Thanks for your order, total: " + Program.FormatDouble(total);
    }
}

class Item
{
    public string Sku { get; private set; }
    public double Price { get; private set; }
    public int Quantity { get; private set; }

    public Item(string sku, double price, int quantity)
    {
        Sku = sku;
        Price = price;
        Quantity = quantity;
    }
}

class Order
{
    public string Id { get; private set; }
    public string CustomerId { get; private set; }
    public string CustomerEmail { get; private set; }
    public List<Item> Items { get; private set; }

    public Order(string id, string customerId, string customerEmail, List<Item> items)
    {
        Id = id;
        CustomerId = customerId;
        CustomerEmail = customerEmail;
        Items = items;
    }
}

class PaymentGateway
{
    private readonly double limit;

    public PaymentGateway(double limit)
    {
        this.limit = limit;
    }

    public bool Charge(string customerId, double amount)
    {
        Console.WriteLine("Charging " + customerId + " for " + Program.FormatDouble(amount));
        return amount <= limit;
    }
}

class InventoryStore
{
    public void Decrement(string sku, int quantity)
    {
        Console.WriteLine("Stock " + sku + " reduced by " + quantity);
    }
}

class EmailClient
{
    public void Send(string to, string subject, string body)
    {
        Console.WriteLine("Email to " + to + " [" + subject + "] " + body);
    }
}

class Logger
{
    public void Log(string message)
    {
        Console.WriteLine("LOG " + message);
    }
}

class PaymentException : Exception
{
    public PaymentException(string message) : base(message)
    {
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func formatDouble(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type Item struct {
	sku      string
	price    float64
	quantity int
}

func (i Item) Sku() string {
	return i.sku
}

func (i Item) Price() float64 {
	return i.price
}

func (i Item) Quantity() int {
	return i.quantity
}

type Order struct {
	id            string
	customerID    string
	customerEmail string
	items         []Item
}

func (o *Order) ID() string {
	return o.id
}

func (o *Order) CustomerID() string {
	return o.customerID
}

func (o *Order) CustomerEmail() string {
	return o.customerEmail
}

func (o *Order) Items() []Item {
	return o.items
}

type PaymentGateway struct {
	limit float64
}

func (g *PaymentGateway) Charge(customerID string, amount float64) bool {
	fmt.Println("Charging " + customerID + " for " + formatDouble(amount))
	return amount <= g.limit
}

type InventoryStore struct{}

func (s *InventoryStore) Decrement(sku string, quantity int) {
	fmt.Println("Stock " + sku + " reduced by " + strconv.Itoa(quantity))
}

type EmailClient struct{}

func (c *EmailClient) Send(to, subject, body string) {
	fmt.Println("Email to " + to + " [" + subject + "] " + body)
}

type Logger struct{}

func (l *Logger) Log(message string) {
	fmt.Println("LOG " + message)
}

type PaymentException struct {
	message string
}

func (e *PaymentException) Error() string {
	return e.message
}

type OrderManager struct {
	paymentGateway *PaymentGateway
	inventoryStore *InventoryStore
	emailClient    *EmailClient
	logger         *Logger
}

func NewOrderManager(paymentGateway *PaymentGateway, inventoryStore *InventoryStore, emailClient *EmailClient, logger *Logger) *OrderManager {
	return &OrderManager{paymentGateway: paymentGateway, inventoryStore: inventoryStore, emailClient: emailClient, logger: logger}
}

func (m *OrderManager) PlaceOrder(order *Order) error {
	total := 0.0
	for _, item := range order.Items() {
		total += item.Price()
	}
	charged := m.paymentGateway.Charge(order.CustomerID(), total)
	if !charged {
		m.logger.Log("payment failed for order " + order.ID())
		return &PaymentException{message: "charge declined"}
	}
	for _, item := range order.Items() {
		m.inventoryStore.Decrement(item.Sku(), item.Quantity())
	}
	m.emailClient.Send(order.CustomerEmail(), "Order confirmed", m.buildReceiptText(order, total))
	m.logger.Log("order placed " + order.ID())
	return nil
}

func (m *OrderManager) buildReceiptText(order *Order, total float64) string {
	return "Thanks for your order, total: " + formatDouble(total)
}

func main() {
	manager := NewOrderManager(&PaymentGateway{limit: 1000.0}, &InventoryStore{}, &EmailClient{}, &Logger{})

	first := &Order{id: "ORD-1", customerID: "cust-7", customerEmail: "asha@example.com", items: []Item{{sku: "KB-1", price: 49.5, quantity: 1}, {sku: "MS-2", price: 25.0, quantity: 2}}}
	if err := manager.PlaceOrder(first); err != nil {
		fmt.Println("Order " + first.ID() + " failed: " + err.Error())
	}

	second := &Order{id: "ORD-2", customerID: "cust-9", customerEmail: "ravi@example.com", items: []Item{{sku: "TV-9", price: 1200.0, quantity: 1}}}
	if err := manager.PlaceOrder(second); err != nil {
		fmt.Println("Order " + second.ID() + " failed: " + err.Error())
	}
}
```

#### Step 1: Identify Responsibility Clusters

Reading through placeOrder, four distinct clusters emerge: charging the customer through the payment gateway, decrementing inventory, sending a confirmation email, and writing a log entry. Each cluster depends on a different collaborator and would change for a different reason, which is the classic sign that they should live in separate classes.

#### Step 2: Extract the First Class

Start with the cluster that is most self contained. The payment logic only touches the payment gateway and the order total, so it is extracted first into a PaymentProcessor class. OrderManager keeps its remaining responsibilities for now but delegates charging to the new class.

**java**

```java
import java.util.Arrays;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        PaymentProcessor payments = new PaymentProcessor(new PaymentGateway(1000.0));
        OrderManager manager = new OrderManager(payments, new InventoryStore(), new EmailClient(), new Logger());

        Order first = new Order("ORD-1", "cust-7", "asha@example.com", Arrays.asList(new Item("KB-1", 49.5, 1), new Item("MS-2", 25.0, 2)));
        manager.placeOrder(first);

        Order second = new Order("ORD-2", "cust-9", "ravi@example.com", Arrays.asList(new Item("TV-9", 1200.0, 1)));
        try {
            manager.placeOrder(second);
        } catch (PaymentException e) {
            System.out.println("Order " + second.id() + " failed: " + e.getMessage());
        }
    }
}

class PaymentProcessor {

    private final PaymentGateway gateway;

    PaymentProcessor(PaymentGateway gateway) {
        this.gateway = gateway;
    }

    double charge(String customerId, List<Item> items) {
        double total = items.stream().mapToDouble(Item::price).sum();
        boolean charged = gateway.charge(customerId, total);
        if (!charged) {
            throw new PaymentException("charge declined");
        }
        return total;
    }
}

class OrderManager {

    private final PaymentProcessor payments;
    private InventoryStore inventoryStore;
    private EmailClient emailClient;
    private Logger logger;

    OrderManager(PaymentProcessor payments, InventoryStore inventoryStore, EmailClient emailClient, Logger logger) {
        this.payments = payments;
        this.inventoryStore = inventoryStore;
        this.emailClient = emailClient;
        this.logger = logger;
    }

    void placeOrder(Order order) {
        double total = payments.charge(order.customerId(), order.items());
        for (Item item : order.items()) {
            inventoryStore.decrement(item.sku(), item.quantity());
        }
        emailClient.send(order.customerEmail(), "Order confirmed", "Thanks for your order, total: " + total);
        logger.log("order placed " + order.id());
    }
}

class Item {
    private final String sku;
    private final double price;
    private final int quantity;

    Item(String sku, double price, int quantity) {
        this.sku = sku;
        this.price = price;
        this.quantity = quantity;
    }

    String sku() {
        return sku;
    }

    double price() {
        return price;
    }

    int quantity() {
        return quantity;
    }
}

class Order {
    private final String id;
    private final String customerId;
    private final String customerEmail;
    private final List<Item> items;

    Order(String id, String customerId, String customerEmail, List<Item> items) {
        this.id = id;
        this.customerId = customerId;
        this.customerEmail = customerEmail;
        this.items = items;
    }

    String id() {
        return id;
    }

    String customerId() {
        return customerId;
    }

    String customerEmail() {
        return customerEmail;
    }

    List<Item> items() {
        return items;
    }
}

class PaymentGateway {
    private final double limit;

    PaymentGateway(double limit) {
        this.limit = limit;
    }

    boolean charge(String customerId, double amount) {
        System.out.println("Charging " + customerId + " for " + amount);
        return amount <= limit;
    }
}

class InventoryStore {
    void decrement(String sku, int quantity) {
        System.out.println("Stock " + sku + " reduced by " + quantity);
    }
}

class EmailClient {
    void send(String to, String subject, String body) {
        System.out.println("Email to " + to + " [" + subject + "] " + body);
    }
}

class Logger {
    void log(String message) {
        System.out.println("LOG " + message);
    }
}

class PaymentException extends RuntimeException {
    PaymentException(String message) {
        super(message);
    }
}
```

**python**

```python
class PaymentProcessor:

    def __init__(self, gateway):
        self.gateway = gateway

    def charge(self, customer_id, items):
        total = sum(item.price for item in items)
        charged = self.gateway.charge(customer_id, total)
        if not charged:
            raise PaymentException("charge declined")
        return total


class OrderManager:

    def __init__(self, payments, inventory_store, email_client, logger):
        self.payments = payments
        self.inventory_store = inventory_store
        self.email_client = email_client
        self.logger = logger

    def place_order(self, order):
        total = self.payments.charge(order.customer_id, order.items)
        for item in order.items:
            self.inventory_store.decrement(item.sku, item.quantity)
        self.email_client.send(order.customer_email, "Order confirmed", f"Thanks for your order, total: {total}")
        self.logger.log(f"order placed {order.id}")


class PaymentException(Exception):
    pass


class Item:

    def __init__(self, sku, price, quantity):
        self.sku = sku
        self.price = price
        self.quantity = quantity


class Order:

    def __init__(self, order_id, customer_id, customer_email, items):
        self.id = order_id
        self.customer_id = customer_id
        self.customer_email = customer_email
        self.items = items


class PaymentGateway:

    def __init__(self, limit):
        self.limit = limit

    def charge(self, customer_id, amount):
        print(f"Charging {customer_id} for {amount}")
        return amount <= self.limit


class InventoryStore:

    def decrement(self, sku, quantity):
        print(f"Stock {sku} reduced by {quantity}")


class EmailClient:

    def send(self, to, subject, body):
        print(f"Email to {to} [{subject}] {body}")


class Logger:

    def log(self, message):
        print(f"LOG {message}")


def main():
    payments = PaymentProcessor(PaymentGateway(1000.0))
    manager = OrderManager(payments, InventoryStore(), EmailClient(), Logger())

    first = Order("ORD-1", "cust-7", "asha@example.com", [Item("KB-1", 49.5, 1), Item("MS-2", 25.0, 2)])
    manager.place_order(first)

    second = Order("ORD-2", "cust-9", "ravi@example.com", [Item("TV-9", 1200.0, 1)])
    try:
        manager.place_order(second)
    except PaymentException as e:
        print(f"Order {second.id} failed: {e}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

std::string formatDouble(double value) {
    std::ostringstream out;
    out << value;
    std::string text = out.str();
    if (text.find('.') == std::string::npos) {
        text += ".0";
    }
    return text;
}

class Item {
private:
    std::string itemSku;
    double itemPrice;
    int itemQuantity;

public:
    Item(const std::string& sku, double price, int quantity) : itemSku(sku), itemPrice(price), itemQuantity(quantity) {}

    std::string sku() const {
        return itemSku;
    }

    double price() const {
        return itemPrice;
    }

    int quantity() const {
        return itemQuantity;
    }
};

class Order {
private:
    std::string orderId;
    std::string orderCustomerId;
    std::string orderCustomerEmail;
    std::vector<Item> orderItems;

public:
    Order(const std::string& id, const std::string& customerId, const std::string& customerEmail, const std::vector<Item>& items)
        : orderId(id), orderCustomerId(customerId), orderCustomerEmail(customerEmail), orderItems(items) {}

    std::string id() const {
        return orderId;
    }

    std::string customerId() const {
        return orderCustomerId;
    }

    std::string customerEmail() const {
        return orderCustomerEmail;
    }

    const std::vector<Item>& items() const {
        return orderItems;
    }
};

class PaymentGateway {
private:
    double limit;

public:
    PaymentGateway(double limit) : limit(limit) {}

    bool charge(const std::string& customerId, double amount) {
        std::cout << "Charging " << customerId << " for " << formatDouble(amount) << std::endl;
        return amount <= limit;
    }
};

class InventoryStore {
public:
    void decrement(const std::string& sku, int quantity) {
        std::cout << "Stock " << sku << " reduced by " << quantity << std::endl;
    }
};

class EmailClient {
public:
    void send(const std::string& to, const std::string& subject, const std::string& body) {
        std::cout << "Email to " << to << " [" << subject << "] " << body << std::endl;
    }
};

class Logger {
public:
    void log(const std::string& message) {
        std::cout << "LOG " << message << std::endl;
    }
};

class PaymentException {
public:
    PaymentException(const std::string& msg) : message(msg) {}
    std::string message;
};

class PaymentProcessor {
private:
    PaymentGateway* gateway;

public:
    PaymentProcessor(PaymentGateway* gateway) : gateway(gateway) {}

    double charge(const std::string& customerId, const std::vector<Item>& items) {
        double total = 0;
        for (const Item& item : items) {
            total += item.price();
        }
        bool charged = gateway->charge(customerId, total);
        if (!charged) {
            throw PaymentException("charge declined");
        }
        return total;
    }
};

class OrderManager {
private:
    PaymentProcessor* payments;
    InventoryStore* inventoryStore;
    EmailClient* emailClient;
    Logger* logger;

public:
    OrderManager(PaymentProcessor* payments, InventoryStore* inventoryStore, EmailClient* emailClient, Logger* logger)
        : payments(payments), inventoryStore(inventoryStore), emailClient(emailClient), logger(logger) {}

    void placeOrder(const Order& order) {
        double total = payments->charge(order.customerId(), order.items());
        for (const Item& item : order.items()) {
            inventoryStore->decrement(item.sku(), item.quantity());
        }
        emailClient->send(order.customerEmail(), "Order confirmed", "Thanks for your order, total: " + formatDouble(total));
        logger->log("order placed " + order.id());
    }
};

int main() {
    PaymentGateway gateway(1000.0);
    InventoryStore inventoryStore;
    EmailClient emailClient;
    Logger logger;
    PaymentProcessor payments(&gateway);
    OrderManager manager(&payments, &inventoryStore, &emailClient, &logger);

    Order first("ORD-1", "cust-7", "asha@example.com", {Item("KB-1", 49.5, 1), Item("MS-2", 25.0, 2)});
    manager.placeOrder(first);

    Order second("ORD-2", "cust-9", "ravi@example.com", {Item("TV-9", 1200.0, 1)});
    try {
        manager.placeOrder(second);
    } catch (const PaymentException& e) {
        std::cout << "Order " << second.id() << " failed: " << e.message << std::endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

public class Program
{
    public static void Main(string[] args)
    {
        PaymentProcessor payments = new PaymentProcessor(new PaymentGateway(1000.0));
        OrderManager manager = new OrderManager(payments, new InventoryStore(), new EmailClient(), new Logger());

        Order first = new Order("ORD-1", "cust-7", "asha@example.com", new List<Item> { new Item("KB-1", 49.5, 1), new Item("MS-2", 25.0, 2) });
        manager.PlaceOrder(first);

        Order second = new Order("ORD-2", "cust-9", "ravi@example.com", new List<Item> { new Item("TV-9", 1200.0, 1) });
        try
        {
            manager.PlaceOrder(second);
        }
        catch (PaymentException e)
        {
            Console.WriteLine("Order " + second.Id + " failed: " + e.Message);
        }
    }

    public static string FormatDouble(double value)
    {
        string text = value.ToString(CultureInfo.InvariantCulture);
        if (!text.Contains("."))
        {
            text += ".0";
        }
        return text;
    }
}

class PaymentProcessor
{
    private readonly PaymentGateway gateway;

    public PaymentProcessor(PaymentGateway gateway)
    {
        this.gateway = gateway;
    }

    public double Charge(string customerId, List<Item> items)
    {
        double total = items.Sum(item => item.Price);
        bool charged = gateway.Charge(customerId, total);
        if (!charged)
        {
            throw new PaymentException("charge declined");
        }
        return total;
    }
}

class OrderManager
{
    private readonly PaymentProcessor payments;
    private InventoryStore inventoryStore;
    private EmailClient emailClient;
    private Logger logger;

    public OrderManager(PaymentProcessor payments, InventoryStore inventoryStore, EmailClient emailClient, Logger logger)
    {
        this.payments = payments;
        this.inventoryStore = inventoryStore;
        this.emailClient = emailClient;
        this.logger = logger;
    }

    public void PlaceOrder(Order order)
    {
        double total = payments.Charge(order.CustomerId, order.Items);
        foreach (Item item in order.Items)
        {
            inventoryStore.Decrement(item.Sku, item.Quantity);
        }
        emailClient.Send(order.CustomerEmail, "Order confirmed", "Thanks for your order, total: " + Program.FormatDouble(total));
        logger.Log("order placed " + order.Id);
    }
}

class Item
{
    public string Sku { get; private set; }
    public double Price { get; private set; }
    public int Quantity { get; private set; }

    public Item(string sku, double price, int quantity)
    {
        Sku = sku;
        Price = price;
        Quantity = quantity;
    }
}

class Order
{
    public string Id { get; private set; }
    public string CustomerId { get; private set; }
    public string CustomerEmail { get; private set; }
    public List<Item> Items { get; private set; }

    public Order(string id, string customerId, string customerEmail, List<Item> items)
    {
        Id = id;
        CustomerId = customerId;
        CustomerEmail = customerEmail;
        Items = items;
    }
}

class PaymentGateway
{
    private readonly double limit;

    public PaymentGateway(double limit)
    {
        this.limit = limit;
    }

    public bool Charge(string customerId, double amount)
    {
        Console.WriteLine("Charging " + customerId + " for " + Program.FormatDouble(amount));
        return amount <= limit;
    }
}

class InventoryStore
{
    public void Decrement(string sku, int quantity)
    {
        Console.WriteLine("Stock " + sku + " reduced by " + quantity);
    }
}

class EmailClient
{
    public void Send(string to, string subject, string body)
    {
        Console.WriteLine("Email to " + to + " [" + subject + "] " + body);
    }
}

class Logger
{
    public void Log(string message)
    {
        Console.WriteLine("LOG " + message);
    }
}

class PaymentException : Exception
{
    public PaymentException(string message) : base(message)
    {
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func formatDouble(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type Item struct {
	sku      string
	price    float64
	quantity int
}

func (i Item) Sku() string {
	return i.sku
}

func (i Item) Price() float64 {
	return i.price
}

func (i Item) Quantity() int {
	return i.quantity
}

type Order struct {
	id            string
	customerID    string
	customerEmail string
	items         []Item
}

func (o *Order) ID() string {
	return o.id
}

func (o *Order) CustomerID() string {
	return o.customerID
}

func (o *Order) CustomerEmail() string {
	return o.customerEmail
}

func (o *Order) Items() []Item {
	return o.items
}

type PaymentGateway struct {
	limit float64
}

func (g *PaymentGateway) Charge(customerID string, amount float64) bool {
	fmt.Println("Charging " + customerID + " for " + formatDouble(amount))
	return amount <= g.limit
}

type InventoryStore struct{}

func (s *InventoryStore) Decrement(sku string, quantity int) {
	fmt.Println("Stock " + sku + " reduced by " + strconv.Itoa(quantity))
}

type EmailClient struct{}

func (c *EmailClient) Send(to, subject, body string) {
	fmt.Println("Email to " + to + " [" + subject + "] " + body)
}

type Logger struct{}

func (l *Logger) Log(message string) {
	fmt.Println("LOG " + message)
}

type PaymentException struct {
	message string
}

func (e *PaymentException) Error() string {
	return e.message
}

type PaymentProcessor struct {
	gateway *PaymentGateway
}

func NewPaymentProcessor(gateway *PaymentGateway) *PaymentProcessor {
	return &PaymentProcessor{gateway: gateway}
}

func (p *PaymentProcessor) Charge(customerID string, items []Item) (float64, error) {
	total := 0.0
	for _, item := range items {
		total += item.Price()
	}
	charged := p.gateway.Charge(customerID, total)
	if !charged {
		return 0, &PaymentException{message: "charge declined"}
	}
	return total, nil
}

type OrderManager struct {
	payments       *PaymentProcessor
	inventoryStore *InventoryStore
	emailClient    *EmailClient
	logger         *Logger
}

func NewOrderManager(payments *PaymentProcessor, inventoryStore *InventoryStore, emailClient *EmailClient, logger *Logger) *OrderManager {
	return &OrderManager{payments: payments, inventoryStore: inventoryStore, emailClient: emailClient, logger: logger}
}

func (m *OrderManager) PlaceOrder(order *Order) error {
	total, err := m.payments.Charge(order.CustomerID(), order.Items())
	if err != nil {
		return err
	}
	for _, item := range order.Items() {
		m.inventoryStore.Decrement(item.Sku(), item.Quantity())
	}
	m.emailClient.Send(order.CustomerEmail(), "Order confirmed", "Thanks for your order, total: "+formatDouble(total))
	m.logger.Log("order placed " + order.ID())
	return nil
}

func main() {
	payments := NewPaymentProcessor(&PaymentGateway{limit: 1000.0})
	manager := NewOrderManager(payments, &InventoryStore{}, &EmailClient{}, &Logger{})

	first := &Order{id: "ORD-1", customerID: "cust-7", customerEmail: "asha@example.com", items: []Item{{sku: "KB-1", price: 49.5, quantity: 1}, {sku: "MS-2", price: 25.0, quantity: 2}}}
	if err := manager.PlaceOrder(first); err != nil {
		fmt.Println("Order " + first.ID() + " failed: " + err.Error())
	}

	second := &Order{id: "ORD-2", customerID: "cust-9", customerEmail: "ravi@example.com", items: []Item{{sku: "TV-9", price: 1200.0, quantity: 1}}}
	if err := manager.PlaceOrder(second); err != nil {
		fmt.Println("Order " + second.ID() + " failed: " + err.Error())
	}
}
```

Notice that OrderManager still directly handles inventory, email, and logging at this point. Extraction is done one cluster at a time so each step stays reviewable and each intermediate version of the code still compiles and passes its tests.

#### Step 3: Extract the Remaining Classes and Introduce a Coordinator

The same move method and extract class steps are repeated for inventory and notification. Inventory decrementing becomes InventoryReserver, and the email plus logging pair becomes OrderNotifier, since both fire together whenever an order completes. What remains of OrderManager is renamed OrderService and shrinks down to a coordinator that simply calls the three collaborators in order.

**java**

```java
import java.util.Arrays;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        PaymentProcessor payments = new PaymentProcessor(new PaymentGateway(1000.0));
        InventoryReserver inventory = new InventoryReserver(new InventoryStore());
        OrderNotifier notifier = new OrderNotifier(new EmailClient(), new Logger());
        OrderService service = new OrderService(payments, inventory, notifier);

        Order first = new Order("ORD-1", "cust-7", "asha@example.com", Arrays.asList(new Item("KB-1", 49.5, 1), new Item("MS-2", 25.0, 2)));
        service.placeOrder(first);

        Order second = new Order("ORD-2", "cust-9", "ravi@example.com", Arrays.asList(new Item("TV-9", 1200.0, 1)));
        try {
            service.placeOrder(second);
        } catch (PaymentException e) {
            System.out.println("Order " + second.id() + " failed: " + e.getMessage());
        }
    }
}

class OrderService {

    private final PaymentProcessor payments;
    private final InventoryReserver inventory;
    private final OrderNotifier notifier;

    OrderService(PaymentProcessor payments, InventoryReserver inventory, OrderNotifier notifier) {
        this.payments = payments;
        this.inventory = inventory;
        this.notifier = notifier;
    }

    void placeOrder(Order order) {
        double total = payments.charge(order.customerId(), order.items());
        inventory.reserve(order.items());
        notifier.orderConfirmed(order, total);
    }
}

class InventoryReserver {
    private InventoryStore store;

    InventoryReserver(InventoryStore store) {
        this.store = store;
    }

    void reserve(List<Item> items) {
        for (Item item : items) {
            store.decrement(item.sku(), item.quantity());
        }
    }
}

class OrderNotifier {
    private EmailClient emailClient;
    private Logger logger;

    OrderNotifier(EmailClient emailClient, Logger logger) {
        this.emailClient = emailClient;
        this.logger = logger;
    }

    void orderConfirmed(Order order, double total) {
        emailClient.send(order.customerEmail(), "Order confirmed", "Thanks for your order, total: " + total);
        logger.log("order placed " + order.id());
    }
}

class PaymentProcessor {

    private final PaymentGateway gateway;

    PaymentProcessor(PaymentGateway gateway) {
        this.gateway = gateway;
    }

    double charge(String customerId, List<Item> items) {
        double total = items.stream().mapToDouble(Item::price).sum();
        boolean charged = gateway.charge(customerId, total);
        if (!charged) {
            throw new PaymentException("charge declined");
        }
        return total;
    }
}

class Item {
    private final String sku;
    private final double price;
    private final int quantity;

    Item(String sku, double price, int quantity) {
        this.sku = sku;
        this.price = price;
        this.quantity = quantity;
    }

    String sku() {
        return sku;
    }

    double price() {
        return price;
    }

    int quantity() {
        return quantity;
    }
}

class Order {
    private final String id;
    private final String customerId;
    private final String customerEmail;
    private final List<Item> items;

    Order(String id, String customerId, String customerEmail, List<Item> items) {
        this.id = id;
        this.customerId = customerId;
        this.customerEmail = customerEmail;
        this.items = items;
    }

    String id() {
        return id;
    }

    String customerId() {
        return customerId;
    }

    String customerEmail() {
        return customerEmail;
    }

    List<Item> items() {
        return items;
    }
}

class PaymentGateway {
    private final double limit;

    PaymentGateway(double limit) {
        this.limit = limit;
    }

    boolean charge(String customerId, double amount) {
        System.out.println("Charging " + customerId + " for " + amount);
        return amount <= limit;
    }
}

class InventoryStore {
    void decrement(String sku, int quantity) {
        System.out.println("Stock " + sku + " reduced by " + quantity);
    }
}

class EmailClient {
    void send(String to, String subject, String body) {
        System.out.println("Email to " + to + " [" + subject + "] " + body);
    }
}

class Logger {
    void log(String message) {
        System.out.println("LOG " + message);
    }
}

class PaymentException extends RuntimeException {
    PaymentException(String message) {
        super(message);
    }
}
```

**python**

```python
class OrderService:

    def __init__(self, payments, inventory, notifier):
        self.payments = payments
        self.inventory = inventory
        self.notifier = notifier

    def place_order(self, order):
        total = self.payments.charge(order.customer_id, order.items)
        self.inventory.reserve(order.items)
        self.notifier.order_confirmed(order, total)


class InventoryReserver:

    def __init__(self, store):
        self.store = store

    def reserve(self, items):
        for item in items:
            self.store.decrement(item.sku, item.quantity)


class OrderNotifier:

    def __init__(self, email_client, logger):
        self.email_client = email_client
        self.logger = logger

    def order_confirmed(self, order, total):
        self.email_client.send(order.customer_email, "Order confirmed", f"Thanks for your order, total: {total}")
        self.logger.log(f"order placed {order.id}")


class PaymentException(Exception):
    pass


class Item:

    def __init__(self, sku, price, quantity):
        self.sku = sku
        self.price = price
        self.quantity = quantity


class Order:

    def __init__(self, order_id, customer_id, customer_email, items):
        self.id = order_id
        self.customer_id = customer_id
        self.customer_email = customer_email
        self.items = items


class PaymentGateway:

    def __init__(self, limit):
        self.limit = limit

    def charge(self, customer_id, amount):
        print(f"Charging {customer_id} for {amount}")
        return amount <= self.limit


class InventoryStore:

    def decrement(self, sku, quantity):
        print(f"Stock {sku} reduced by {quantity}")


class EmailClient:

    def send(self, to, subject, body):
        print(f"Email to {to} [{subject}] {body}")


class Logger:

    def log(self, message):
        print(f"LOG {message}")


class PaymentProcessor:

    def __init__(self, gateway):
        self.gateway = gateway

    def charge(self, customer_id, items):
        total = sum(item.price for item in items)
        charged = self.gateway.charge(customer_id, total)
        if not charged:
            raise PaymentException("charge declined")
        return total


def main():
    payments = PaymentProcessor(PaymentGateway(1000.0))
    inventory = InventoryReserver(InventoryStore())
    notifier = OrderNotifier(EmailClient(), Logger())
    service = OrderService(payments, inventory, notifier)

    first = Order("ORD-1", "cust-7", "asha@example.com", [Item("KB-1", 49.5, 1), Item("MS-2", 25.0, 2)])
    service.place_order(first)

    second = Order("ORD-2", "cust-9", "ravi@example.com", [Item("TV-9", 1200.0, 1)])
    try:
        service.place_order(second)
    except PaymentException as e:
        print(f"Order {second.id} failed: {e}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

std::string formatDouble(double value) {
    std::ostringstream out;
    out << value;
    std::string text = out.str();
    if (text.find('.') == std::string::npos) {
        text += ".0";
    }
    return text;
}

class Item {
private:
    std::string itemSku;
    double itemPrice;
    int itemQuantity;

public:
    Item(const std::string& sku, double price, int quantity) : itemSku(sku), itemPrice(price), itemQuantity(quantity) {}

    std::string sku() const {
        return itemSku;
    }

    double price() const {
        return itemPrice;
    }

    int quantity() const {
        return itemQuantity;
    }
};

class Order {
private:
    std::string orderId;
    std::string orderCustomerId;
    std::string orderCustomerEmail;
    std::vector<Item> orderItems;

public:
    Order(const std::string& id, const std::string& customerId, const std::string& customerEmail, const std::vector<Item>& items)
        : orderId(id), orderCustomerId(customerId), orderCustomerEmail(customerEmail), orderItems(items) {}

    std::string id() const {
        return orderId;
    }

    std::string customerId() const {
        return orderCustomerId;
    }

    std::string customerEmail() const {
        return orderCustomerEmail;
    }

    const std::vector<Item>& items() const {
        return orderItems;
    }
};

class PaymentGateway {
private:
    double limit;

public:
    PaymentGateway(double limit) : limit(limit) {}

    bool charge(const std::string& customerId, double amount) {
        std::cout << "Charging " << customerId << " for " << formatDouble(amount) << std::endl;
        return amount <= limit;
    }
};

class InventoryStore {
public:
    void decrement(const std::string& sku, int quantity) {
        std::cout << "Stock " << sku << " reduced by " << quantity << std::endl;
    }
};

class EmailClient {
public:
    void send(const std::string& to, const std::string& subject, const std::string& body) {
        std::cout << "Email to " << to << " [" << subject << "] " << body << std::endl;
    }
};

class Logger {
public:
    void log(const std::string& message) {
        std::cout << "LOG " << message << std::endl;
    }
};

class PaymentException {
public:
    PaymentException(const std::string& msg) : message(msg) {}
    std::string message;
};

class PaymentProcessor {
private:
    PaymentGateway* gateway;

public:
    PaymentProcessor(PaymentGateway* gateway) : gateway(gateway) {}

    double charge(const std::string& customerId, const std::vector<Item>& items) {
        double total = 0;
        for (const Item& item : items) {
            total += item.price();
        }
        bool charged = gateway->charge(customerId, total);
        if (!charged) {
            throw PaymentException("charge declined");
        }
        return total;
    }
};

class InventoryReserver {
private:
    InventoryStore* store;

public:
    InventoryReserver(InventoryStore* store) : store(store) {}

    void reserve(const std::vector<Item>& items) {
        for (const Item& item : items) {
            store->decrement(item.sku(), item.quantity());
        }
    }
};

class OrderNotifier {
private:
    EmailClient* emailClient;
    Logger* logger;

public:
    OrderNotifier(EmailClient* emailClient, Logger* logger) : emailClient(emailClient), logger(logger) {}

    void orderConfirmed(const Order& order, double total) {
        emailClient->send(order.customerEmail(), "Order confirmed", "Thanks for your order, total: " + formatDouble(total));
        logger->log("order placed " + order.id());
    }
};

class OrderService {
private:
    PaymentProcessor* payments;
    InventoryReserver* inventory;
    OrderNotifier* notifier;

public:
    OrderService(PaymentProcessor* payments, InventoryReserver* inventory, OrderNotifier* notifier)
        : payments(payments), inventory(inventory), notifier(notifier) {}

    void placeOrder(const Order& order) {
        double total = payments->charge(order.customerId(), order.items());
        inventory->reserve(order.items());
        notifier->orderConfirmed(order, total);
    }
};

int main() {
    PaymentGateway gateway(1000.0);
    InventoryStore inventoryStore;
    EmailClient emailClient;
    Logger logger;
    PaymentProcessor payments(&gateway);
    InventoryReserver inventory(&inventoryStore);
    OrderNotifier notifier(&emailClient, &logger);
    OrderService service(&payments, &inventory, &notifier);

    Order first("ORD-1", "cust-7", "asha@example.com", {Item("KB-1", 49.5, 1), Item("MS-2", 25.0, 2)});
    service.placeOrder(first);

    Order second("ORD-2", "cust-9", "ravi@example.com", {Item("TV-9", 1200.0, 1)});
    try {
        service.placeOrder(second);
    } catch (const PaymentException& e) {
        std::cout << "Order " << second.id() << " failed: " << e.message << std::endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

public class Program
{
    public static void Main(string[] args)
    {
        PaymentProcessor payments = new PaymentProcessor(new PaymentGateway(1000.0));
        InventoryReserver inventory = new InventoryReserver(new InventoryStore());
        OrderNotifier notifier = new OrderNotifier(new EmailClient(), new Logger());
        OrderService service = new OrderService(payments, inventory, notifier);

        Order first = new Order("ORD-1", "cust-7", "asha@example.com", new List<Item> { new Item("KB-1", 49.5, 1), new Item("MS-2", 25.0, 2) });
        service.PlaceOrder(first);

        Order second = new Order("ORD-2", "cust-9", "ravi@example.com", new List<Item> { new Item("TV-9", 1200.0, 1) });
        try
        {
            service.PlaceOrder(second);
        }
        catch (PaymentException e)
        {
            Console.WriteLine("Order " + second.Id + " failed: " + e.Message);
        }
    }

    public static string FormatDouble(double value)
    {
        string text = value.ToString(CultureInfo.InvariantCulture);
        if (!text.Contains("."))
        {
            text += ".0";
        }
        return text;
    }
}

class OrderService
{
    private readonly PaymentProcessor payments;
    private readonly InventoryReserver inventory;
    private readonly OrderNotifier notifier;

    public OrderService(PaymentProcessor payments, InventoryReserver inventory, OrderNotifier notifier)
    {
        this.payments = payments;
        this.inventory = inventory;
        this.notifier = notifier;
    }

    public void PlaceOrder(Order order)
    {
        double total = payments.Charge(order.CustomerId, order.Items);
        inventory.Reserve(order.Items);
        notifier.OrderConfirmed(order, total);
    }
}

class InventoryReserver
{
    private InventoryStore store;

    public InventoryReserver(InventoryStore store)
    {
        this.store = store;
    }

    public void Reserve(List<Item> items)
    {
        foreach (Item item in items)
        {
            store.Decrement(item.Sku, item.Quantity);
        }
    }
}

class OrderNotifier
{
    private EmailClient emailClient;
    private Logger logger;

    public OrderNotifier(EmailClient emailClient, Logger logger)
    {
        this.emailClient = emailClient;
        this.logger = logger;
    }

    public void OrderConfirmed(Order order, double total)
    {
        emailClient.Send(order.CustomerEmail, "Order confirmed", "Thanks for your order, total: " + Program.FormatDouble(total));
        logger.Log("order placed " + order.Id);
    }
}

class PaymentProcessor
{
    private readonly PaymentGateway gateway;

    public PaymentProcessor(PaymentGateway gateway)
    {
        this.gateway = gateway;
    }

    public double Charge(string customerId, List<Item> items)
    {
        double total = items.Sum(item => item.Price);
        bool charged = gateway.Charge(customerId, total);
        if (!charged)
        {
            throw new PaymentException("charge declined");
        }
        return total;
    }
}

class Item
{
    public string Sku { get; private set; }
    public double Price { get; private set; }
    public int Quantity { get; private set; }

    public Item(string sku, double price, int quantity)
    {
        Sku = sku;
        Price = price;
        Quantity = quantity;
    }
}

class Order
{
    public string Id { get; private set; }
    public string CustomerId { get; private set; }
    public string CustomerEmail { get; private set; }
    public List<Item> Items { get; private set; }

    public Order(string id, string customerId, string customerEmail, List<Item> items)
    {
        Id = id;
        CustomerId = customerId;
        CustomerEmail = customerEmail;
        Items = items;
    }
}

class PaymentGateway
{
    private readonly double limit;

    public PaymentGateway(double limit)
    {
        this.limit = limit;
    }

    public bool Charge(string customerId, double amount)
    {
        Console.WriteLine("Charging " + customerId + " for " + Program.FormatDouble(amount));
        return amount <= limit;
    }
}

class InventoryStore
{
    public void Decrement(string sku, int quantity)
    {
        Console.WriteLine("Stock " + sku + " reduced by " + quantity);
    }
}

class EmailClient
{
    public void Send(string to, string subject, string body)
    {
        Console.WriteLine("Email to " + to + " [" + subject + "] " + body);
    }
}

class Logger
{
    public void Log(string message)
    {
        Console.WriteLine("LOG " + message);
    }
}

class PaymentException : Exception
{
    public PaymentException(string message) : base(message)
    {
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func formatDouble(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type Item struct {
	sku      string
	price    float64
	quantity int
}

func (i Item) Sku() string {
	return i.sku
}

func (i Item) Price() float64 {
	return i.price
}

func (i Item) Quantity() int {
	return i.quantity
}

type Order struct {
	id            string
	customerID    string
	customerEmail string
	items         []Item
}

func (o *Order) ID() string {
	return o.id
}

func (o *Order) CustomerID() string {
	return o.customerID
}

func (o *Order) CustomerEmail() string {
	return o.customerEmail
}

func (o *Order) Items() []Item {
	return o.items
}

type PaymentGateway struct {
	limit float64
}

func (g *PaymentGateway) Charge(customerID string, amount float64) bool {
	fmt.Println("Charging " + customerID + " for " + formatDouble(amount))
	return amount <= g.limit
}

type InventoryStore struct{}

func (s *InventoryStore) Decrement(sku string, quantity int) {
	fmt.Println("Stock " + sku + " reduced by " + strconv.Itoa(quantity))
}

type EmailClient struct{}

func (c *EmailClient) Send(to, subject, body string) {
	fmt.Println("Email to " + to + " [" + subject + "] " + body)
}

type Logger struct{}

func (l *Logger) Log(message string) {
	fmt.Println("LOG " + message)
}

type PaymentException struct {
	message string
}

func (e *PaymentException) Error() string {
	return e.message
}

type OrderService struct {
	payments  *PaymentProcessor
	inventory *InventoryReserver
	notifier  *OrderNotifier
}

func NewOrderService(payments *PaymentProcessor, inventory *InventoryReserver, notifier *OrderNotifier) *OrderService {
	return &OrderService{payments: payments, inventory: inventory, notifier: notifier}
}

func (s *OrderService) PlaceOrder(order *Order) error {
	total, err := s.payments.Charge(order.CustomerID(), order.Items())
	if err != nil {
		return err
	}
	s.inventory.Reserve(order.Items())
	s.notifier.OrderConfirmed(order, total)
	return nil
}

type InventoryReserver struct {
	store *InventoryStore
}

func NewInventoryReserver(store *InventoryStore) *InventoryReserver {
	return &InventoryReserver{store: store}
}

func (r *InventoryReserver) Reserve(items []Item) {
	for _, item := range items {
		r.store.Decrement(item.Sku(), item.Quantity())
	}
}

type OrderNotifier struct {
	emailClient *EmailClient
	logger      *Logger
}

func NewOrderNotifier(emailClient *EmailClient, logger *Logger) *OrderNotifier {
	return &OrderNotifier{emailClient: emailClient, logger: logger}
}

func (n *OrderNotifier) OrderConfirmed(order *Order, total float64) {
	n.emailClient.Send(order.CustomerEmail(), "Order confirmed", "Thanks for your order, total: "+formatDouble(total))
	n.logger.Log("order placed " + order.ID())
}

type PaymentProcessor struct {
	gateway *PaymentGateway
}

func NewPaymentProcessor(gateway *PaymentGateway) *PaymentProcessor {
	return &PaymentProcessor{gateway: gateway}
}

func (p *PaymentProcessor) Charge(customerID string, items []Item) (float64, error) {
	total := 0.0
	for _, item := range items {
		total += item.Price()
	}
	charged := p.gateway.Charge(customerID, total)
	if !charged {
		return 0, &PaymentException{message: "charge declined"}
	}
	return total, nil
}

func main() {
	payments := NewPaymentProcessor(&PaymentGateway{limit: 1000.0})
	inventory := NewInventoryReserver(&InventoryStore{})
	notifier := NewOrderNotifier(&EmailClient{}, &Logger{})
	service := NewOrderService(payments, inventory, notifier)

	first := &Order{id: "ORD-1", customerID: "cust-7", customerEmail: "asha@example.com", items: []Item{{sku: "KB-1", price: 49.5, quantity: 1}, {sku: "MS-2", price: 25.0, quantity: 2}}}
	if err := service.PlaceOrder(first); err != nil {
		fmt.Println("Order " + first.ID() + " failed: " + err.Error())
	}

	second := &Order{id: "ORD-2", customerID: "cust-9", customerEmail: "ravi@example.com", items: []Item{{sku: "TV-9", price: 1200.0, quantity: 1}}}
	if err := service.PlaceOrder(second); err != nil {
		fmt.Println("Order " + second.ID() + " failed: " + err.Error())
	}
}
```

OrderService now reads like a short summary of the checkout workflow, and each collaborator can change independently. A new tax calculation only touches PaymentProcessor, a new notification channel only touches OrderNotifier, and nobody needs to reread the whole class to make either change safely.

#### Step 4: Verify Behavior Did Not Change

A refactor is only safe if the observable behavior of placeOrder is identical before and after. Before extracting anything, write or confirm tests that cover the existing method: a successful order, a declined payment, and an inventory update. Run those same tests after each extraction step without modifying their assertions, so a failing test points directly at the class that was just touched instead of forcing a search through the entire order flow.

---

## 4. Warning Signs a Class Is Growing Into a God Object

Most God Objects give plenty of warning before they become painful. The trouble is that each individual warning looks harmless on its own, which is why it helps to know the pattern to watch for.

- Method count climbing quickly: a class that gains several new public methods every sprint, with no corresponding removal, is absorbing responsibilities faster than it is shedding them.
- Unrelated groups of methods: methods that can be sorted into two or three clusters with almost no overlap in the fields they touch are a sign the class already contains several smaller classes.
- A growing and unrelated import list: when the imports at the top of a file span persistence, networking, formatting, and business rules all at once, the class is reaching into every layer of the system.
- A constructor that keeps gaining parameters: each new collaborator injected into the constructor is a new responsibility the class has taken on.
- A name that only fits by being vague: names like Manager, Handler, Processor, or Service without a qualifier often exist because the class does too many different things to be named precisely.
- Frequent merge conflicts on the same file: if several unrelated features all require edits to the same class in the same sprint, that class has become a shared bottleneck.
- Difficulty writing a focused unit test: needing to mock five or six unrelated collaborators just to test one small behavior is a sign the class is doing more than one job.

---

## 5. Catching It Early in Code Review

Code review is one of the cheapest places to stop a God Object before it forms, because the cost of splitting a class goes up every time more code is written against its current shape. A reviewer does not need special tooling to notice a class drifting toward doing too much, just a few habits applied consistently.

- Look at the diff, not just the new lines: if a change adds a method to a class that already has thirty methods, ask out loud whether this new method belongs there or in a smaller, more specific class.
- Read the import list before reading the logic: a sudden new import from an unrelated layer, such as a persistence class showing up in a class that used to only deal with formatting, is worth a comment even if the change itself works.
- Ask where the data for this method comes from: if most of the new method reads fields from a different object than the one it lives on, point that out as a candidate for move method rather than approving it as is.
- Push back gently on just one more method requests: it is tempting to approve a small addition to avoid slowing a teammate down, but a class that has absorbed ten just one more methods is indistinguishable from a class that was designed poorly from the start.
- Track file size and method count over time: a file that doubles in size across a few months without ever being split is a signal worth raising in a retro, even if no single review comment flagged it.

> **Reviewer Checklist**
> 
> Before approving a change to a large class, ask: does this new code belong here, does it read mostly from this class or from another one, and would a new reviewer be able to describe this class in one sentence after reading the diff. If the answer to the last question keeps getting harder over successive reviews, it is time to schedule a refactor rather than adding one more method, moving the conversation from an emergency rewrite months later to a small, low risk adjustment during a normal review.

---

## 6. Common Mistakes

- Turning a Facade into a God Object: **A facade should only delegate work. If business rules, calculations, or complex decisions start appearing inside it, the facade is becoming a God Object.
- Bypassing the Mediator: **The mediator pattern only works when participants communicate through the mediator. Allowing direct communication between participants defeats the purpose of the pattern.
- Breaking Ownership Rules: **If a class owns a piece of data, all changes should go through that class. Creating shortcuts or duplicate copies leads to confusion and multiple sources of truth.
- Ignoring Module-Level Coupling: **Even if individual classes are well-designed, a module can still become a system-wide God Object if every other module depends on it.

---

## 7. Quick Reference

1. Why God Objects Form: **New features keep getting added to the same convenient class.
2. Assign Ownership Early: **Every piece of shared data should have one clear owner.
3. Facade Pattern: **One entry point that delegates work to specialized classes.
4. Mediator Pattern: **Participants communicate through a mediator instead of directly with each other.
5. Module Boundaries: **Keep dependencies flowing in one direction and avoid circular dependencies.
6. Prevention vs Detection: **Detection fixes an existing God Object. Prevention stops one from forming in the first place.
