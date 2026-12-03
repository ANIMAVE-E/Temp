# Manual DI vs Framework DI

*Master Low Level Design › Dependency Management & Extensibility*

Source: https://algorithmxlr8.io/lld/manual-di-vs-framework-di

Imagine joining a startup on day one. The entire application has only three classes: `OrderController`, `OrderService`, and `OrderRepository`. Creating these objects manually is easy you simply instantiate them and connect them together. Everything fits on a single screen, and there is no reason to introduce a framework.

Fast forward one year. The application now has hundreds of classes and services. `OrderService` depends on `PricingEngine`, `PaymentGateway`, and `InventoryService`.

`PricingEngine` has its own dependencies, and those dependencies have even more dependencies. Your startup code has turned into a giant chain of object creation where the order of initialization matters.

**At this point**, the problem is no longer business logic; the problem is managing the dependency graph itself. This is the moment teams start asking whether manual dependency injection is still the right approach or whether a framework should take over.

---

### Note
Real-Life Analogy
Think about building furniture.

If you buy a small bookshelf with four or five parts, you assemble it yourself by following a simple instruction sheet. Doing it manually is easy and usually faster than involving anyone else.

Now imagine furnishing an entire house with hundreds of pieces of furniture, electricians, plumbers, and carpenters who all depend on each other's work. Coordinating everything manually becomes difficult and error-prone. Instead of managing every task yourself, you hire a general contractor who knows the dependencies and ensures everything happens in the correct order.

Manual Dependency Injection is like assembling the bookshelf yourself.

Framework Dependency Injection is like hiring the general contractor.

When the project is small, manual wiring is simpler. As the system grows and the dependency graph becomes complex, a framework becomes valuable because it can manage the coordination better than a human doing everything by hand.

## 1. What Are Manual DI and Framework DI?

**Manual Dependency Injection** is an approach in which the developer explicitly creates every object and manually passes dependencies to constructors, controlling the entire object creation and wiring process inside a composition root or startup code.

**Framework Dependency Injection** is an approach in which a dependency injection container, such as Spring or Dagger, automatically manages object creation and dependency wiring by analyzing the dependency graph and injecting the required dependencies without the developer writing the wiring code manually.

### Early: Trivial to Wire by Hand

![User Authentication Flow-2026-06-30-063609.png](../images/manual-di-vs-framework-di/1782802430428-839388381.png)

At the beginning of a project, the dependency graph is very small.`OrderService`depends only on`OrderRepository`. To start the application, you simply create an`OrderRepository`object and pass it to`OrderService`.

The wiring is **straightforward**, easy to read, and fits in a few lines of code. There is little chance of making mistakes, so introducing a framework would add unnecessary complexity.

---

### Six Months Later: Actual Dependency Graph

As the application evolves, `OrderService` now depends on `PricingEngine`. `PricingEngine` needs both `TaxRateProvider` and `CurrencyConverter`, and both of those depend on a shared `HttpClient`, which itself depends on a `ConnectionPool`.

Now the startup code has to create objects in exactly the right order. First the `ConnectionPool`, then the `HttpClient`, then the `TaxRateProvider` and `CurrencyConverter`, then the `PricingEngine`, and finally the `OrderService`.

The **challenge** is no longer creating objects it's managing the dependency graph correctly. Missing one dependency or constructing something in the wrong order can cause the application to fail during startup.

> This is the point where many teams introduce a dependency injection framework because the dependency graph has become too large and interconnected to manage comfortably by hand. The framework can automatically understand the relationships between objects and wire everything together correctly.

#### 

### Manual DI: Every Construction Step Is Written by Hand

In Manual Dependency Injection, the developer is responsible for creating every object and wiring all dependencies in the correct order. The composition root knows the entire dependency graph, from `ConnectionPool` all the way to `OrderService`.

As the application grows, this startup code becomes longer and more complex. The developer must remember which object depends on which other object and ensure everything is created in the right sequence. Forgetting one dependency or creating objects in the wrong order can cause application startup failures.

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderService orderService = new CompositionRoot().buildOrderService();
        orderService.placeOrder("A1");
    }
}

class DbConfig {
    private final String url;

    DbConfig(String url) {
        this.url = url;
    }

    String getUrl() {
        return url;
    }
}

class ConnectionPool {
    ConnectionPool(DbConfig config) {
        System.out.println("Created ConnectionPool for " + config.getUrl());
    }
}

class HttpClient {
    HttpClient(ConnectionPool pool) {
        System.out.println("Created HttpClient");
    }
}

class TaxRateProvider {
    TaxRateProvider(HttpClient client) {
        System.out.println("Created TaxRateProvider");
    }
}

class CurrencyConverter {
    CurrencyConverter(HttpClient client) {
        System.out.println("Created CurrencyConverter");
    }
}

class PricingEngine {
    PricingEngine(TaxRateProvider tax, CurrencyConverter currency) {
        System.out.println("Created PricingEngine");
    }
}

interface OrderRepository {
    void save(String orderId);
}

class PostgresOrderRepository implements OrderRepository {
    PostgresOrderRepository(ConnectionPool pool) {
        System.out.println("Created PostgresOrderRepository");
    }

    public void save(String orderId) {
        System.out.println("Saved order " + orderId + " to Postgres");
    }
}

class OrderService {
    private final OrderRepository repository;
    private final PricingEngine pricing;

    OrderService(OrderRepository repository, PricingEngine pricing) {
        this.repository = repository;
        this.pricing = pricing;
        System.out.println("Created OrderService");
    }

    void placeOrder(String orderId) {
        repository.save(orderId);
    }
}

class CompositionRoot {
    OrderService buildOrderService() {
        ConnectionPool pool = new ConnectionPool(loadDbConfig());          // step 1, must come first
        HttpClient httpClient = new HttpClient(pool);                  // step 2, needs step 1
        TaxRateProvider taxProvider = new TaxRateProvider(httpClient); // step 3, needs step 2
        CurrencyConverter converter = new CurrencyConverter(httpClient); // step 4, also needs step 2
        PricingEngine pricing = new PricingEngine(taxProvider, converter); // step 5, needs 3 and 4
        OrderRepository repository = new PostgresOrderRepository(pool);   // step 6, needs step 1 too
        return new OrderService(repository, pricing);            // step 7, needs 5 and 6
    }

    DbConfig loadDbConfig() {
        return new DbConfig("postgres://localhost/orders");
    }
}
// get the order wrong, or forget one line, and the failure shows up as a null three frames deep
```

**python**

```python
from abc import ABC, abstractmethod


class DbConfig:
    def __init__(self, url):
        self.url = url

    def get_url(self):
        return self.url


class ConnectionPool:
    def __init__(self, config):
        print("Created ConnectionPool for " + config.get_url())


class HttpClient:
    def __init__(self, pool):
        print("Created HttpClient")


class TaxRateProvider:
    def __init__(self, client):
        print("Created TaxRateProvider")


class CurrencyConverter:
    def __init__(self, client):
        print("Created CurrencyConverter")


class PricingEngine:
    def __init__(self, tax, currency):
        print("Created PricingEngine")


class OrderRepository(ABC):
    @abstractmethod
    def save(self, order_id):
        pass


class PostgresOrderRepository(OrderRepository):
    def __init__(self, pool):
        print("Created PostgresOrderRepository")

    def save(self, order_id):
        print("Saved order " + order_id + " to Postgres")


class OrderService:
    def __init__(self, repository, pricing):
        self.repository = repository
        self.pricing = pricing
        print("Created OrderService")

    def place_order(self, order_id):
        self.repository.save(order_id)


class CompositionRoot:
    def build_order_service(self):
        pool = ConnectionPool(self.load_db_config())              # step 1, must come first
        http_client = HttpClient(pool)                            # step 2, needs step 1
        tax_provider = TaxRateProvider(http_client)               # step 3, needs step 2
        converter = CurrencyConverter(http_client)                # step 4, also needs step 2
        pricing = PricingEngine(tax_provider, converter)          # step 5, needs 3 and 4
        repository = PostgresOrderRepository(pool)                # step 6, needs step 1 too
        return OrderService(repository, pricing)                  # step 7, needs 5 and 6

    def load_db_config(self):
        return DbConfig("postgres://localhost/orders")
# get the order wrong, or forget one line, and the failure shows up as a None three frames deep


def main():
    order_service = CompositionRoot().build_order_service()
    order_service.place_order("A1")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>

class DbConfig {
public:
    explicit DbConfig(const std::string& url) : url(url) {}

    std::string getUrl() const {
        return url;
    }

private:
    std::string url;
};

class ConnectionPool {
public:
    explicit ConnectionPool(const DbConfig& config) {
        std::cout << "Created ConnectionPool for " << config.getUrl() << std::endl;
    }
};

class HttpClient {
public:
    explicit HttpClient(ConnectionPool* pool) {
        std::cout << "Created HttpClient" << std::endl;
    }
};

class TaxRateProvider {
public:
    explicit TaxRateProvider(HttpClient* client) {
        std::cout << "Created TaxRateProvider" << std::endl;
    }
};

class CurrencyConverter {
public:
    explicit CurrencyConverter(HttpClient* client) {
        std::cout << "Created CurrencyConverter" << std::endl;
    }
};

class PricingEngine {
public:
    PricingEngine(TaxRateProvider* tax, CurrencyConverter* currency) {
        std::cout << "Created PricingEngine" << std::endl;
    }
};

class OrderRepository {
public:
    virtual ~OrderRepository() = default;
    virtual void save(const std::string& orderId) = 0;
};

class PostgresOrderRepository : public OrderRepository {
public:
    explicit PostgresOrderRepository(ConnectionPool* pool) {
        std::cout << "Created PostgresOrderRepository" << std::endl;
    }

    void save(const std::string& orderId) override {
        std::cout << "Saved order " << orderId << " to Postgres" << std::endl;
    }
};

class OrderService {
public:
    OrderService(OrderRepository* repository, PricingEngine* pricing) : repository(repository), pricing(pricing) {
        std::cout << "Created OrderService" << std::endl;
    }

    void placeOrder(const std::string& orderId) {
        repository->save(orderId);
    }

private:
    OrderRepository* repository;
    PricingEngine* pricing;
};

class CompositionRoot {
public:
    OrderService buildOrderService() {
        ConnectionPool* pool = new ConnectionPool(loadDbConfig());              // step 1, must come first
        HttpClient* httpClient = new HttpClient(pool);                         // step 2, needs step 1
        TaxRateProvider* taxProvider = new TaxRateProvider(httpClient);        // step 3, needs step 2
        CurrencyConverter* converter = new CurrencyConverter(httpClient);      // step 4, also needs step 2
        PricingEngine* pricing = new PricingEngine(taxProvider, converter);    // step 5, needs 3 and 4
        OrderRepository* repository = new PostgresOrderRepository(pool);      // step 6, needs step 1 too
        return OrderService(repository, pricing);                             // step 7, needs 5 and 6
    }

    DbConfig loadDbConfig() {
        return DbConfig("postgres://localhost/orders");
    }
};
// get the order wrong, or forget one line, and the failure shows up as a null pointer three frames deep

int main() {
    OrderService orderService = CompositionRoot().buildOrderService();
    orderService.placeOrder("A1");
    return 0;
}
```

**csharp**

```csharp
using System;

class DbConfig
{
    private readonly string url;

    public DbConfig(string url)
    {
        this.url = url;
    }

    public string GetUrl()
    {
        return url;
    }
}

class ConnectionPool
{
    public ConnectionPool(DbConfig config)
    {
        Console.WriteLine("Created ConnectionPool for " + config.GetUrl());
    }
}

class HttpClient
{
    public HttpClient(ConnectionPool pool)
    {
        Console.WriteLine("Created HttpClient");
    }
}

class TaxRateProvider
{
    public TaxRateProvider(HttpClient client)
    {
        Console.WriteLine("Created TaxRateProvider");
    }
}

class CurrencyConverter
{
    public CurrencyConverter(HttpClient client)
    {
        Console.WriteLine("Created CurrencyConverter");
    }
}

class PricingEngine
{
    public PricingEngine(TaxRateProvider tax, CurrencyConverter currency)
    {
        Console.WriteLine("Created PricingEngine");
    }
}

interface OrderRepository
{
    void Save(string orderId);
}

class PostgresOrderRepository : OrderRepository
{
    public PostgresOrderRepository(ConnectionPool pool)
    {
        Console.WriteLine("Created PostgresOrderRepository");
    }

    public void Save(string orderId)
    {
        Console.WriteLine("Saved order " + orderId + " to Postgres");
    }
}

class OrderService
{
    private readonly OrderRepository repository;
    private readonly PricingEngine pricing;

    public OrderService(OrderRepository repository, PricingEngine pricing)
    {
        this.repository = repository;
        this.pricing = pricing;
        Console.WriteLine("Created OrderService");
    }

    public void PlaceOrder(string orderId)
    {
        repository.Save(orderId);
    }
}

class CompositionRoot
{
    public OrderService BuildOrderService()
    {
        ConnectionPool pool = new ConnectionPool(LoadDbConfig());               // step 1, must come first
        HttpClient httpClient = new HttpClient(pool);                           // step 2, needs step 1
        TaxRateProvider taxProvider = new TaxRateProvider(httpClient);          // step 3, needs step 2
        CurrencyConverter converter = new CurrencyConverter(httpClient);        // step 4, also needs step 2
        PricingEngine pricing = new PricingEngine(taxProvider, converter);      // step 5, needs 3 and 4
        OrderRepository repository = new PostgresOrderRepository(pool);        // step 6, needs step 1 too
        return new OrderService(repository, pricing);                           // step 7, needs 5 and 6
    }

    private DbConfig LoadDbConfig()
    {
        return new DbConfig("postgres://localhost/orders");
    }
}
// get the order wrong, or forget one line, and the failure shows up as a null three frames deep

class Program
{
    static void Main(string[] args)
    {
        OrderService orderService = new CompositionRoot().BuildOrderService();
        orderService.PlaceOrder("A1");
    }
}
```

**go**

```go
package main

import "fmt"

type DbConfig struct {
	url string
}

func newDbConfig(url string) *DbConfig {
	return &DbConfig{url: url}
}

func (c *DbConfig) getURL() string {
	return c.url
}

type ConnectionPool struct{}

func newConnectionPool(config *DbConfig) *ConnectionPool {
	fmt.Println("Created ConnectionPool for " + config.getURL())
	return &ConnectionPool{}
}

type HttpClient struct{}

func newHttpClient(pool *ConnectionPool) *HttpClient {
	fmt.Println("Created HttpClient")
	return &HttpClient{}
}

type TaxRateProvider struct{}

func newTaxRateProvider(client *HttpClient) *TaxRateProvider {
	fmt.Println("Created TaxRateProvider")
	return &TaxRateProvider{}
}

type CurrencyConverter struct{}

func newCurrencyConverter(client *HttpClient) *CurrencyConverter {
	fmt.Println("Created CurrencyConverter")
	return &CurrencyConverter{}
}

type PricingEngine struct{}

func newPricingEngine(tax *TaxRateProvider, currency *CurrencyConverter) *PricingEngine {
	fmt.Println("Created PricingEngine")
	return &PricingEngine{}
}

type OrderRepository interface {
	save(orderID string)
}

type PostgresOrderRepository struct{}

func newPostgresOrderRepository(pool *ConnectionPool) *PostgresOrderRepository {
	fmt.Println("Created PostgresOrderRepository")
	return &PostgresOrderRepository{}
}

func (r *PostgresOrderRepository) save(orderID string) {
	fmt.Println("Saved order " + orderID + " to Postgres")
}

type OrderService struct {
	repository OrderRepository
	pricing    *PricingEngine
}

func newOrderService(repository OrderRepository, pricing *PricingEngine) *OrderService {
	fmt.Println("Created OrderService")
	return &OrderService{repository: repository, pricing: pricing}
}

func (s *OrderService) placeOrder(orderID string) {
	s.repository.save(orderID)
}

type CompositionRoot struct{}

func (r *CompositionRoot) buildOrderService() *OrderService {
	pool := newConnectionPool(r.loadDbConfig())                       // step 1, must come first
	httpClient := newHttpClient(pool)                                 // step 2, needs step 1
	taxProvider := newTaxRateProvider(httpClient)                     // step 3, needs step 2
	converter := newCurrencyConverter(httpClient)                     // step 4, also needs step 2
	pricing := newPricingEngine(taxProvider, converter)               // step 5, needs 3 and 4
	var repository OrderRepository = newPostgresOrderRepository(pool) // step 6, needs step 1 too
	return newOrderService(repository, pricing)                       // step 7, needs 5 and 6
}

func (r *CompositionRoot) loadDbConfig() *DbConfig {
	return newDbConfig("postgres://localhost/orders")
}

// get the order wrong, or forget one line, and the failure shows up as a nil three frames deep

func main() {
	orderService := (&CompositionRoot{}).buildOrderService()
	orderService.placeOrder("A1")
}
```

The benefit is that everything is explicit and easy to understand in small applications. The drawback is that the wiring code becomes difficult to maintain as the dependency graph grows.

---

### Framework DI: The Container Resolves the Dependency Graph

In Framework Dependency Injection, each class declares only its direct dependencies. `PricingEngine` says it needs a `TaxRateProvider` and a `CurrencyConverter`. `HttpClient` says it needs a `ConnectionPool`. No class needs to know the entire construction order.

At **startup**, the DI container, such as Spring, scans all these declarations, builds the dependency graph, determines the correct initialization order, creates the objects, and injects them automatically.

**java**

```java
import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;
import java.lang.reflect.Constructor;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Main {
    public static void main(String[] args) throws Exception {
        Container container = new Container();
        container.scan(OrderService.class, PricingEngine.class, PostgresOrderRepository.class,
                CurrencyConverter.class, TaxRateProvider.class, HttpClient.class,
                ConnectionPool.class, DbConfig.class);

        OrderService orderService = container.resolve(OrderService.class);
        orderService.placeOrder("A1");
    }
}

@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.TYPE)
@interface Component {
}

@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.TYPE)
@interface Service {
}

@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.CONSTRUCTOR)
@interface Autowired {
}

// Each class declares ONLY its own direct dependencies — never the full ordering
@Component
class DbConfig {
    DbConfig() {
        System.out.println("Loaded DbConfig");
    }
}

@Component
class ConnectionPool {
    @Autowired
    ConnectionPool(DbConfig config) {
        System.out.println("Created ConnectionPool");
    }
}

@Component
class HttpClient {
    @Autowired
    HttpClient(ConnectionPool pool) {
        System.out.println("Created HttpClient");
    }
}

@Component
class TaxRateProvider {
    @Autowired
    TaxRateProvider(HttpClient client) {
        System.out.println("Created TaxRateProvider");
    }
}

@Component
class CurrencyConverter {
    @Autowired
    CurrencyConverter(HttpClient client) {
        System.out.println("Created CurrencyConverter");
    }
}

@Component
class PricingEngine {
    @Autowired
    PricingEngine(TaxRateProvider tax, CurrencyConverter currency) {
        System.out.println("Created PricingEngine");
    }
    // no idea, and no need to know, what TaxRateProvider or CurrencyConverter need internally
}

interface OrderRepository {
    void save(String orderId);
}

@Component
class PostgresOrderRepository implements OrderRepository {
    @Autowired
    PostgresOrderRepository(ConnectionPool pool) {
        System.out.println("Created PostgresOrderRepository");
    }

    public void save(String orderId) {
        System.out.println("Saved order " + orderId + " to Postgres");
    }
}

@Service
class OrderService {
    private final OrderRepository repository;
    private final PricingEngine pricing;

    @Autowired
    OrderService(OrderRepository repository, PricingEngine pricing) {
        this.repository = repository;
        this.pricing = pricing;
        System.out.println("Created OrderService");
    }

    void placeOrder(String orderId) {
        repository.save(orderId);
    }
}
// Spring's container reads ALL these declarations at startup, builds the graph,
// determines the correct order on its own, and constructs everything — no 200-line function exists

class Container {
    private final List<Class<?>> components = new ArrayList<>();
    private final Map<Class<?>, Object> instances = new HashMap<>();

    void scan(Class<?>... types) {
        for (Class<?> type : types) {
            if (type.isAnnotationPresent(Component.class) || type.isAnnotationPresent(Service.class)) {
                components.add(type);
            }
        }
    }

    <T> T resolve(Class<T> type) throws Exception {
        Class<?> implementation = findImplementation(type);
        Object existing = instances.get(implementation);
        if (existing != null) {
            return type.cast(existing);
        }
        Constructor<?> constructor = findConstructor(implementation);
        Class<?>[] needs = constructor.getParameterTypes();
        Object[] args = new Object[needs.length];
        for (int i = 0; i < needs.length; i++) {
            args[i] = resolve(needs[i]);
        }
        Object created = constructor.newInstance(args);
        instances.put(implementation, created);
        return type.cast(created);
    }

    private Constructor<?> findConstructor(Class<?> implementation) {
        Constructor<?>[] constructors = implementation.getDeclaredConstructors();
        for (Constructor<?> constructor : constructors) {
            if (constructor.isAnnotationPresent(Autowired.class)) {
                return constructor;
            }
        }
        return constructors[0];
    }

    private Class<?> findImplementation(Class<?> type) {
        for (Class<?> component : components) {
            if (type.isAssignableFrom(component)) {
                return component;
            }
        }
        throw new IllegalStateException("No component for " + type.getSimpleName());
    }
}
```

**python**

```python
import typing
from abc import ABC, abstractmethod

_COMPONENTS = []


def component(cls):
    _COMPONENTS.append(cls)
    return cls


def service(cls):
    _COMPONENTS.append(cls)
    return cls


def autowired(init):
    return init


# Each class declares ONLY its own direct dependencies, never the full ordering
@component
class DbConfig:
    def __init__(self):
        print("Loaded DbConfig")


@component
class ConnectionPool:
    @autowired
    def __init__(self, config: DbConfig):
        print("Created ConnectionPool")


@component
class HttpClient:
    @autowired
    def __init__(self, pool: ConnectionPool):
        print("Created HttpClient")


@component
class TaxRateProvider:
    @autowired
    def __init__(self, client: HttpClient):
        print("Created TaxRateProvider")


@component
class CurrencyConverter:
    @autowired
    def __init__(self, client: HttpClient):
        print("Created CurrencyConverter")


@component
class PricingEngine:
    @autowired
    def __init__(self, tax: TaxRateProvider, currency: CurrencyConverter):
        print("Created PricingEngine")
    # no idea, and no need to know, what TaxRateProvider or CurrencyConverter need internally


class OrderRepository(ABC):
    @abstractmethod
    def save(self, order_id):
        pass


@component
class PostgresOrderRepository(OrderRepository):
    @autowired
    def __init__(self, pool: ConnectionPool):
        print("Created PostgresOrderRepository")

    def save(self, order_id):
        print("Saved order " + order_id + " to Postgres")


@service
class OrderService:
    @autowired
    def __init__(self, repository: OrderRepository, pricing: PricingEngine):
        self.repository = repository
        self.pricing = pricing
        print("Created OrderService")

    def place_order(self, order_id):
        self.repository.save(order_id)
# The container reads ALL these declarations at startup, builds the graph,
# determines the correct order on its own, and constructs everything, no 200 line function exists


class Container:
    def __init__(self):
        self.components = []
        self.instances = {}

    def scan(self, *types):
        for t in types:
            if t in _COMPONENTS:
                self.components.append(t)

    def resolve(self, wanted):
        implementation = self._find_implementation(wanted)
        if implementation in self.instances:
            return self.instances[implementation]
        hints = typing.get_type_hints(implementation.__init__)
        args = [self.resolve(need) for name, need in hints.items() if name != "return"]
        created = implementation(*args)
        self.instances[implementation] = created
        return created

    def _find_implementation(self, wanted):
        for c in self.components:
            if issubclass(c, wanted):
                return c
        raise LookupError("No component for " + wanted.__name__)


def main():
    container = Container()
    container.scan(OrderService, PricingEngine, PostgresOrderRepository,
                   CurrencyConverter, TaxRateProvider, HttpClient,
                   ConnectionPool, DbConfig)

    order_service = container.resolve(OrderService)
    order_service.place_order("A1")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <functional>
#include <iostream>
#include <map>
#include <memory>
#include <stdexcept>
#include <string>
#include <typeindex>
#include <typeinfo>

class Container {
public:
    template <typename T>
    void add(std::function<std::shared_ptr<T>(Container&)> factory) {
        factories[std::type_index(typeid(T))] = [factory](Container& c) {
            return std::static_pointer_cast<void>(factory(c));
        };
    }

    template <typename T>
    T* resolve() {
        std::type_index key(typeid(T));
        auto existing = instances.find(key);
        if (existing != instances.end()) {
            return static_cast<T*>(existing->second.get());
        }
        auto factory = factories.find(key);
        if (factory == factories.end()) {
            throw std::runtime_error(std::string("No component for ") + typeid(T).name());
        }
        std::shared_ptr<void> created = factory->second(*this);
        instances[key] = created;
        return static_cast<T*>(created.get());
    }

private:
    std::map<std::type_index, std::function<std::shared_ptr<void>(Container&)>> factories;
    std::map<std::type_index, std::shared_ptr<void>> instances;
};

// Each class declares ONLY its own direct dependencies, never the full ordering
class DbConfig {
public:
    DbConfig() {
        std::cout << "Loaded DbConfig" << std::endl;
    }
};

class ConnectionPool {
public:
    explicit ConnectionPool(DbConfig* config) {
        std::cout << "Created ConnectionPool" << std::endl;
    }
};

class HttpClient {
public:
    explicit HttpClient(ConnectionPool* pool) {
        std::cout << "Created HttpClient" << std::endl;
    }
};

class TaxRateProvider {
public:
    explicit TaxRateProvider(HttpClient* client) {
        std::cout << "Created TaxRateProvider" << std::endl;
    }
};

class CurrencyConverter {
public:
    explicit CurrencyConverter(HttpClient* client) {
        std::cout << "Created CurrencyConverter" << std::endl;
    }
};

class PricingEngine {
public:
    PricingEngine(TaxRateProvider* tax, CurrencyConverter* currency) {
        std::cout << "Created PricingEngine" << std::endl;
    }
    // no idea, and no need to know, what TaxRateProvider or CurrencyConverter need internally
};

class OrderRepository {
public:
    virtual ~OrderRepository() = default;
    virtual void save(const std::string& orderId) = 0;
};

class PostgresOrderRepository : public OrderRepository {
public:
    explicit PostgresOrderRepository(ConnectionPool* pool) {
        std::cout << "Created PostgresOrderRepository" << std::endl;
    }

    void save(const std::string& orderId) override {
        std::cout << "Saved order " << orderId << " to Postgres" << std::endl;
    }
};

class OrderService {
public:
    OrderService(OrderRepository* repository, PricingEngine* pricing) : repository(repository), pricing(pricing) {
        std::cout << "Created OrderService" << std::endl;
    }

    void placeOrder(const std::string& orderId) {
        repository->save(orderId);
    }

private:
    OrderRepository* repository;
    PricingEngine* pricing;
};

// The container reads all these declarations at startup, builds the graph,
// determines the correct order on its own, and constructs everything, no composition root function exists
int main() {
    Container container;
    container.add<OrderService>([](Container& c) {
        return std::make_shared<OrderService>(c.resolve<OrderRepository>(), c.resolve<PricingEngine>());
    });
    container.add<PricingEngine>([](Container& c) {
        return std::make_shared<PricingEngine>(c.resolve<TaxRateProvider>(), c.resolve<CurrencyConverter>());
    });
    container.add<OrderRepository>([](Container& c) {
        return std::shared_ptr<OrderRepository>(std::make_shared<PostgresOrderRepository>(c.resolve<ConnectionPool>()));
    });
    container.add<CurrencyConverter>([](Container& c) {
        return std::make_shared<CurrencyConverter>(c.resolve<HttpClient>());
    });
    container.add<TaxRateProvider>([](Container& c) {
        return std::make_shared<TaxRateProvider>(c.resolve<HttpClient>());
    });
    container.add<HttpClient>([](Container& c) {
        return std::make_shared<HttpClient>(c.resolve<ConnectionPool>());
    });
    container.add<ConnectionPool>([](Container& c) {
        return std::make_shared<ConnectionPool>(c.resolve<DbConfig>());
    });
    container.add<DbConfig>([](Container& c) {
        return std::make_shared<DbConfig>();
    });

    OrderService* orderService = container.resolve<OrderService>();
    orderService->placeOrder("A1");
    return 0;
}
```

**go**

```go
package main

import (
	"fmt"
	"reflect"
)

// Each type declares ONLY its own direct dependencies, never the full ordering
type DbConfig struct{}

func newDbConfig() *DbConfig {
	fmt.Println("Loaded DbConfig")
	return &DbConfig{}
}

type ConnectionPool struct{}

func newConnectionPool(config *DbConfig) *ConnectionPool {
	fmt.Println("Created ConnectionPool")
	return &ConnectionPool{}
}

type HttpClient struct{}

func newHttpClient(pool *ConnectionPool) *HttpClient {
	fmt.Println("Created HttpClient")
	return &HttpClient{}
}

type TaxRateProvider struct{}

func newTaxRateProvider(client *HttpClient) *TaxRateProvider {
	fmt.Println("Created TaxRateProvider")
	return &TaxRateProvider{}
}

type CurrencyConverter struct{}

func newCurrencyConverter(client *HttpClient) *CurrencyConverter {
	fmt.Println("Created CurrencyConverter")
	return &CurrencyConverter{}
}

type PricingEngine struct{}

func newPricingEngine(tax *TaxRateProvider, currency *CurrencyConverter) *PricingEngine {
	fmt.Println("Created PricingEngine")
	return &PricingEngine{}
}

type OrderRepository interface {
	save(orderID string)
}

type PostgresOrderRepository struct{}

func newPostgresOrderRepository(pool *ConnectionPool) *PostgresOrderRepository {
	fmt.Println("Created PostgresOrderRepository")
	return &PostgresOrderRepository{}
}

func (r *PostgresOrderRepository) save(orderID string) {
	fmt.Println("Saved order " + orderID + " to Postgres")
}

type OrderService struct {
	repository OrderRepository
	pricing    *PricingEngine
}

func newOrderService(repository OrderRepository, pricing *PricingEngine) *OrderService {
	fmt.Println("Created OrderService")
	return &OrderService{repository: repository, pricing: pricing}
}

func (s *OrderService) placeOrder(orderID string) {
	s.repository.save(orderID)
}

// The container reads ALL these constructors at startup, builds the graph,
// determines the correct order on its own, and constructs everything, no 200 line function exists

type Container struct {
	components []reflect.Value
	instances  map[reflect.Type]reflect.Value
}

func newContainer() *Container {
	return &Container{instances: map[reflect.Type]reflect.Value{}}
}

func (c *Container) scan(constructors ...interface{}) {
	for _, constructor := range constructors {
		c.components = append(c.components, reflect.ValueOf(constructor))
	}
}

func (c *Container) resolve(t reflect.Type) reflect.Value {
	constructor := c.findImplementation(t)
	built := constructor.Type().Out(0)
	if existing, ok := c.instances[built]; ok {
		return existing
	}
	args := make([]reflect.Value, constructor.Type().NumIn())
	for i := range args {
		args[i] = c.resolve(constructor.Type().In(i))
	}
	created := constructor.Call(args)[0]
	c.instances[built] = created
	return created
}

func (c *Container) findImplementation(t reflect.Type) reflect.Value {
	for _, constructor := range c.components {
		built := constructor.Type().Out(0)
		if built == t || (t.Kind() == reflect.Interface && built.Implements(t)) {
			return constructor
		}
	}
	panic("No component for " + t.String())
}

func main() {
	container := newContainer()
	container.scan(newOrderService, newPricingEngine, newPostgresOrderRepository,
		newCurrencyConverter, newTaxRateProvider, newHttpClient,
		newConnectionPool, newDbConfig)

	orderService := container.resolve(reflect.TypeOf(&OrderService{})).Interface().(*OrderService)
	orderService.placeOrder("A1")
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Reflection;

[AttributeUsage(AttributeTargets.Class)]
class ComponentAttribute : Attribute
{
}

[AttributeUsage(AttributeTargets.Class)]
class ServiceAttribute : Attribute
{
}

[AttributeUsage(AttributeTargets.Constructor)]
class AutowiredAttribute : Attribute
{
}

// Each class declares ONLY its own direct dependencies, never the full ordering
[Component]
class DbConfig
{
    public DbConfig()
    {
        Console.WriteLine("Loaded DbConfig");
    }
}

[Component]
class ConnectionPool
{
    [Autowired]
    public ConnectionPool(DbConfig config)
    {
        Console.WriteLine("Created ConnectionPool");
    }
}

[Component]
class HttpClient
{
    [Autowired]
    public HttpClient(ConnectionPool pool)
    {
        Console.WriteLine("Created HttpClient");
    }
}

[Component]
class TaxRateProvider
{
    [Autowired]
    public TaxRateProvider(HttpClient client)
    {
        Console.WriteLine("Created TaxRateProvider");
    }
}

[Component]
class CurrencyConverter
{
    [Autowired]
    public CurrencyConverter(HttpClient client)
    {
        Console.WriteLine("Created CurrencyConverter");
    }
}

[Component]
class PricingEngine
{
    [Autowired]
    public PricingEngine(TaxRateProvider tax, CurrencyConverter currency)
    {
        Console.WriteLine("Created PricingEngine");
    }
    // no idea, and no need to know, what TaxRateProvider or CurrencyConverter need internally
}

interface OrderRepository
{
    void Save(string orderId);
}

[Component]
class PostgresOrderRepository : OrderRepository
{
    [Autowired]
    public PostgresOrderRepository(ConnectionPool pool)
    {
        Console.WriteLine("Created PostgresOrderRepository");
    }

    public void Save(string orderId)
    {
        Console.WriteLine("Saved order " + orderId + " to Postgres");
    }
}

[Service]
class OrderService
{
    private readonly OrderRepository repository;
    private readonly PricingEngine pricing;

    [Autowired]
    public OrderService(OrderRepository repository, PricingEngine pricing)
    {
        this.repository = repository;
        this.pricing = pricing;
        Console.WriteLine("Created OrderService");
    }

    public void PlaceOrder(string orderId)
    {
        repository.Save(orderId);
    }
}
// The container reads ALL these declarations at startup, builds the graph,
// determines the correct order on its own, and constructs everything, no 200 line function exists

class Container
{
    private readonly List<Type> components = new List<Type>();
    private readonly Dictionary<Type, object> instances = new Dictionary<Type, object>();

    public void Scan(params Type[] types)
    {
        foreach (Type type in types)
        {
            if (type.IsDefined(typeof(ComponentAttribute), false) || type.IsDefined(typeof(ServiceAttribute), false))
            {
                components.Add(type);
            }
        }
    }

    public T Resolve<T>()
    {
        return (T)Resolve(typeof(T));
    }

    private object Resolve(Type type)
    {
        Type implementation = FindImplementation(type);
        object existing;
        if (instances.TryGetValue(implementation, out existing))
        {
            return existing;
        }
        ConstructorInfo constructor = FindConstructor(implementation);
        ParameterInfo[] needs = constructor.GetParameters();
        object[] args = new object[needs.Length];
        for (int i = 0; i < needs.Length; i++)
        {
            args[i] = Resolve(needs[i].ParameterType);
        }
        object created = constructor.Invoke(args);
        instances[implementation] = created;
        return created;
    }

    private ConstructorInfo FindConstructor(Type implementation)
    {
        ConstructorInfo[] constructors = implementation.GetConstructors();
        foreach (ConstructorInfo constructor in constructors)
        {
            if (constructor.IsDefined(typeof(AutowiredAttribute), false))
            {
                return constructor;
            }
        }
        return constructors[0];
    }

    private Type FindImplementation(Type type)
    {
        foreach (Type component in components)
        {
            if (type.IsAssignableFrom(component))
            {
                return component;
            }
        }
        throw new InvalidOperationException("No component for " + type.Name);
    }
}

class Program
{
    static void Main(string[] args)
    {
        Container container = new Container();
        container.Scan(typeof(OrderService), typeof(PricingEngine), typeof(PostgresOrderRepository),
            typeof(CurrencyConverter), typeof(TaxRateProvider), typeof(HttpClient),
            typeof(ConnectionPool), typeof(DbConfig));

        OrderService orderService = container.Resolve<OrderService>();
        orderService.PlaceOrder("A1");
    }
}
```

The benefit is that developers no longer manage a large and complex composition root manually. **The drawback is that some of the wiring** becomes hidden inside the framework, making it harder to see exactly how objects are being created without understanding the container.

---

## 2. The Trade-Offs of Framework Dependency Injection

Framework DI removes much of the complexity of manually wiring large applications by letting the container manage object creation and dependencies. However, that convenience comes with its own costs, including additional abstraction, framework-specific knowledge, and reduced visibility into how objects are constructed behind the scenes.

### What Framework DI Gives You

- No manually maintained construction order the container computes it automatically.
- Adding a new dependency usually requires changes in only one place.
- Object lifecycles, such as singletons and request-scoped objects, are managed declaratively.
- Scales well to applications with hundreds of objects and dependencies.
- Keeps startup code and composition roots small and maintainable.

### What Framework DI Costs You

- Object construction is no longer visible in one place and is spread across many classes and annotations.
- Misconfigurations often fail at runtime with framework-specific error messages.
- Developers must learn the framework's configuration model and conventions.
- Some frameworks have slower startup times due to scanning and dependency resolution.
- Debugging object creation can be more difficult because the container performs the wiring behind the scenes.

---

## 3. When Should You Switch to Framework DI?

There is no fixed number of classes or dependencies where you must adopt a DI framework. The right time to switch is when managing object construction and dependency lifecycles by hand starts becoming a source of complexity and bugs. Until then, manual dependency injection is often the simpler and more readable approach.

#### Signs It's Time to Switch

- The dependency graph has become deep enough that the construction order is no longer obvious.
- Different parts of the application need different object lifecycles, such as singletons, request-scoped objects, or test-specific instances.
- The team already uses a framework like Spring that provides DI capabilities out of the box.

#### Signs You Should Stay with Manual DI

- The application is still small, and the composition root is easy to understand.
- The team is small, and introducing a framework would add unnecessary complexity and learning overhead.

---

## 4. Common Mistakes

1. Introducing a DI Framework Too Early: **Adding a full DI framework on day one of a small project often creates more complexity than it removes. You end up learning and configuring a tool for a problem that doesn't exist yet.
2. Sticking with Manual DI for Too Long: **As the application grows, a large composition root can become difficult to maintain, and wiring mistakes may become a recurring source of bugs. At this point, a framework can simplify the problem.
3. Assuming a Framework Solves Design Problems: **A DI framework automatically creates objects, but it cannot fix poor architecture, circular dependencies, or an overly tangled dependency graph.
4. Treating the Decision as Permanent: **The choice between Manual DI and Framework DI is not irreversible. A project can start with Manual DI and move to a framework later. Good constructor injection practices make this transition much easier because only the wiring changes, not the classes themselves.

---

---

## 6. Framework DI Costs, Named Precisely: Startup, Learning Curve, and Traceability

Section 2 listed framework trade-offs as two flat bullet lists. It is worth naming the three biggest costs on their own, because each one shows up differently in a real project and each has a different fix.

#### Startup Cost

A hand-wired application starts as fast as the constructors it calls, nothing more. A framework container typically scans the classpath or package tree for annotated classes, builds a dependency graph in memory, and only then starts constructing objects. On a small service this adds a few milliseconds. On a large application with thousands of annotated beans, that scanning and resolution step can add several seconds to every restart, which matters during local development and during fast auto scaling.

#### Learning Curve

Manual DI needs no special vocabulary, it is just constructors written in a language the team already knows. Framework DI introduces its own vocabulary: annotations, scopes, profiles, conditional beans, proxies, and lifecycle callbacks, and each of those concepts has edge cases. A new engineer can read a composition root in five minutes. Understanding how a container resolves ambiguous candidates, or why one bean is a singleton and another is created fresh per request, takes considerably longer to master.

#### Traceability: Knowing What Gets Injected Where

In manual DI, jumping to the definition of any object from your editor tells you the whole truth, every call site that constructs something is ordinary, readable code. In framework DI, the container often creates the real implementation behind an interface at runtime, sometimes through a dynamically generated proxy, so jumping to the implementation from the injection point does not always land where you expect. Answering "which concrete class actually gets injected here" can require running the application and inspecting the container rather than just reading the source.

> **A Note on Magic**
> 
> Framework DI is not literally magic, every container follows a documented, inspectable algorithm for resolving beans. The real complaint is indirection: the decision of what gets wired to what lives in configuration and annotations scattered across the codebase, instead of in one function you can read top to bottom.

Put side by side, manual DI trades automation for visibility, and framework DI trades visibility for automation. Neither trade is free, and the right choice depends entirely on how large and how volatile the dependency graph actually is.

**✅ Pros**

- Every object creation is explicit and visible in a single composition root, with no reflection or proxies to interpret.
- Zero framework dependency, zero container startup cost, and no framework upgrade cycle to track.
- A new engineer can read the entire wiring in minutes because it is just plain constructor calls.
- Debugging is direct, the stack trace points straight at the line that built the object.

**❌ Cons**

- The composition root grows with every new dependency and can become a long, ordering sensitive function.
- Object lifecycles, such as singleton versus per request instances, must be coded by hand instead of declared.
- Reusing the same wiring across tests, staging, and production means writing that variation yourself instead of relying on profiles or scopes.
- Nothing enforces a consistent wiring style across a large codebase, that discipline is on the team.

---

## 7. When Manual Wiring Is Still the Better Choice

None of the framework costs above are fatal, they are simply real. The question for a small or medium project is whether paying them buys the team anything yet. Often it does not.

#### Team Size and Project Scope

A two or three person team building a service with a few dozen classes rarely benefits from a DI container. The entire dependency graph fits comfortably in one composition root, changes to it are infrequent, and every engineer already understands it because they wrote it. Introducing a framework here trades a problem the team does not have, an unmanageable graph, for a cost it now has to pay regardless, learning the container, its annotations, and its failure modes.

#### Zero Magic Is a Feature, Not a Consolation

"Zero magic" can sound like a consolation prize, but for a small codebase it is a genuine advantage. Every object is created by an explicit line of code that any engineer, including one unfamiliar with whatever framework the team might otherwise pick, can read and understand immediately. There is no proxy to unwrap, no bean definition to hunt for, and no classpath scan to reason about. For a project that will stay small, that clarity outweighs the automation a framework would offer.

> 🧪 **A Small Team, a Real Decision**
> 
> A three engineer team building an internal reporting tool has around thirty classes in total. Their composition root is forty lines long and has not needed a structural change in months. Adopting a framework here would mean learning annotations, bean scopes, and configuration classes to solve a problem, a long and error prone composition root, that the team simply does not have yet. They keep manual DI, and agree to revisit the decision only if the class count grows into the hundreds or the team doubles.

#### Manual DI Still Makes Sense When

- The dependency graph is shallow, usually one or two levels deep, and its shape rarely changes.
- The team is small enough that everyone already understands the whole wiring, often because they wrote it themselves.
- The project has no near term need for scoped instances, per request objects, or plugin style extensibility.
- Startup time and binary size matter, such as in a command line tool or a small serverless function.
- There is no existing team wide investment in a DI framework to build on.

---

## 8. Worked Example: One Dependency Graph, Two Approaches

To make the comparison concrete, here is the same small dependency graph wired first by hand, and then again using an annotation based, framework style approach. The graph: a ReceiptService depends on a ReceiptFormatter and a DeliveryDispatcher. ReceiptFormatter depends on a CurrencyFormatter. DeliveryDispatcher depends on an EmailChannel and an SmsChannel.

#### Manual Wiring Version

Every object is created explicitly, in an order the developer chooses, inside one composition root.

**java**

```java
public class Main {
    public static void main(String[] args) {
        ReceiptService receiptService = new CompositionRoot().buildReceiptService();
        System.out.println("ReceiptService ready");
    }
}

class LocaleConfig {
    final String locale;

    LocaleConfig(String locale) {
        this.locale = locale;
    }
}

class SmtpConfig {
    final String host;

    SmtpConfig(String host) {
        this.host = host;
    }
}

class SmsConfig {
    final String gateway;

    SmsConfig(String gateway) {
        this.gateway = gateway;
    }
}

class CurrencyFormatter {
    CurrencyFormatter(LocaleConfig config) {
        System.out.println("Created CurrencyFormatter for " + config.locale);
    }
}

class ReceiptFormatter {
    ReceiptFormatter(CurrencyFormatter currencyFormatter) {
        System.out.println("Created ReceiptFormatter");
    }
}

class EmailChannel {
    EmailChannel(SmtpConfig config) {
        System.out.println("Created EmailChannel via " + config.host);
    }
}

class SmsChannel {
    SmsChannel(SmsConfig config) {
        System.out.println("Created SmsChannel via " + config.gateway);
    }
}

class DeliveryDispatcher {
    DeliveryDispatcher(EmailChannel emailChannel, SmsChannel smsChannel) {
        System.out.println("Created DeliveryDispatcher");
    }
}

class ReceiptService {
    ReceiptService(ReceiptFormatter receiptFormatter, DeliveryDispatcher dispatcher) {
        System.out.println("Created ReceiptService");
    }
}

class CompositionRoot {
    ReceiptService buildReceiptService() {
        CurrencyFormatter currencyFormatter = new CurrencyFormatter(loadLocaleConfig());
        ReceiptFormatter receiptFormatter = new ReceiptFormatter(currencyFormatter);
        EmailChannel emailChannel = new EmailChannel(loadSmtpConfig());
        SmsChannel smsChannel = new SmsChannel(loadSmsConfig());
        DeliveryDispatcher dispatcher = new DeliveryDispatcher(emailChannel, smsChannel);
        return new ReceiptService(receiptFormatter, dispatcher);
    }

    LocaleConfig loadLocaleConfig() {
        return new LocaleConfig("en-IN");
    }

    SmtpConfig loadSmtpConfig() {
        return new SmtpConfig("smtp.example.com");
    }

    SmsConfig loadSmsConfig() {
        return new SmsConfig("sms.example.com");
    }
}
// five classes, five explicit construction lines, one obvious order to follow
// anyone reading this function top to bottom knows the entire graph
```

**python**

```python
class LocaleConfig:
    def __init__(self, locale):
        self.locale = locale


class SmtpConfig:
    def __init__(self, host):
        self.host = host


class SmsConfig:
    def __init__(self, gateway):
        self.gateway = gateway


class CurrencyFormatter:
    def __init__(self, config):
        print("Created CurrencyFormatter for " + config.locale)


class ReceiptFormatter:
    def __init__(self, currency_formatter):
        print("Created ReceiptFormatter")


class EmailChannel:
    def __init__(self, config):
        print("Created EmailChannel via " + config.host)


class SmsChannel:
    def __init__(self, config):
        print("Created SmsChannel via " + config.gateway)


class DeliveryDispatcher:
    def __init__(self, email_channel, sms_channel):
        print("Created DeliveryDispatcher")


class ReceiptService:
    def __init__(self, receipt_formatter, dispatcher):
        print("Created ReceiptService")


class CompositionRoot:
    def build_receipt_service(self):
        currency_formatter = CurrencyFormatter(self.load_locale_config())
        receipt_formatter = ReceiptFormatter(currency_formatter)
        email_channel = EmailChannel(self.load_smtp_config())
        sms_channel = SmsChannel(self.load_sms_config())
        dispatcher = DeliveryDispatcher(email_channel, sms_channel)
        return ReceiptService(receipt_formatter, dispatcher)

    def load_locale_config(self):
        return LocaleConfig("en-IN")

    def load_smtp_config(self):
        return SmtpConfig("smtp.example.com")

    def load_sms_config(self):
        return SmsConfig("sms.example.com")
# five classes, five explicit construction lines, one obvious order to follow
# anyone reading this function top to bottom knows the entire graph


def main():
    receipt_service = CompositionRoot().build_receipt_service()
    print("ReceiptService ready")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>

class LocaleConfig {
public:
    explicit LocaleConfig(const std::string& locale) : locale(locale) {}
    std::string locale;
};

class SmtpConfig {
public:
    explicit SmtpConfig(const std::string& host) : host(host) {}
    std::string host;
};

class SmsConfig {
public:
    explicit SmsConfig(const std::string& gateway) : gateway(gateway) {}
    std::string gateway;
};

class CurrencyFormatter {
public:
    explicit CurrencyFormatter(const LocaleConfig& config) {
        std::cout << "Created CurrencyFormatter for " << config.locale << std::endl;
    }
};

class ReceiptFormatter {
public:
    explicit ReceiptFormatter(CurrencyFormatter* currencyFormatter) {
        std::cout << "Created ReceiptFormatter" << std::endl;
    }
};

class EmailChannel {
public:
    explicit EmailChannel(const SmtpConfig& config) {
        std::cout << "Created EmailChannel via " << config.host << std::endl;
    }
};

class SmsChannel {
public:
    explicit SmsChannel(const SmsConfig& config) {
        std::cout << "Created SmsChannel via " << config.gateway << std::endl;
    }
};

class DeliveryDispatcher {
public:
    DeliveryDispatcher(EmailChannel* emailChannel, SmsChannel* smsChannel) {
        std::cout << "Created DeliveryDispatcher" << std::endl;
    }
};

class ReceiptService {
public:
    ReceiptService(ReceiptFormatter* receiptFormatter, DeliveryDispatcher* dispatcher) {
        std::cout << "Created ReceiptService" << std::endl;
    }
};

class CompositionRoot {
public:
    ReceiptService buildReceiptService() {
        CurrencyFormatter* currencyFormatter = new CurrencyFormatter(loadLocaleConfig());
        ReceiptFormatter* receiptFormatter = new ReceiptFormatter(currencyFormatter);
        EmailChannel* emailChannel = new EmailChannel(loadSmtpConfig());
        SmsChannel* smsChannel = new SmsChannel(loadSmsConfig());
        DeliveryDispatcher* dispatcher = new DeliveryDispatcher(emailChannel, smsChannel);
        return ReceiptService(receiptFormatter, dispatcher);
    }

    LocaleConfig loadLocaleConfig() {
        return LocaleConfig("en-IN");
    }

    SmtpConfig loadSmtpConfig() {
        return SmtpConfig("smtp.example.com");
    }

    SmsConfig loadSmsConfig() {
        return SmsConfig("sms.example.com");
    }
};
// five classes, five explicit construction lines, one obvious order to follow
// anyone reading this function top to bottom knows the entire graph

int main() {
    ReceiptService receiptService = CompositionRoot().buildReceiptService();
    std::cout << "ReceiptService ready" << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class LocaleConfig
{
    public readonly string Locale;

    public LocaleConfig(string locale)
    {
        Locale = locale;
    }
}

class SmtpConfig
{
    public readonly string Host;

    public SmtpConfig(string host)
    {
        Host = host;
    }
}

class SmsConfig
{
    public readonly string Gateway;

    public SmsConfig(string gateway)
    {
        Gateway = gateway;
    }
}

class CurrencyFormatter
{
    public CurrencyFormatter(LocaleConfig config)
    {
        Console.WriteLine("Created CurrencyFormatter for " + config.Locale);
    }
}

class ReceiptFormatter
{
    public ReceiptFormatter(CurrencyFormatter currencyFormatter)
    {
        Console.WriteLine("Created ReceiptFormatter");
    }
}

class EmailChannel
{
    public EmailChannel(SmtpConfig config)
    {
        Console.WriteLine("Created EmailChannel via " + config.Host);
    }
}

class SmsChannel
{
    public SmsChannel(SmsConfig config)
    {
        Console.WriteLine("Created SmsChannel via " + config.Gateway);
    }
}

class DeliveryDispatcher
{
    public DeliveryDispatcher(EmailChannel emailChannel, SmsChannel smsChannel)
    {
        Console.WriteLine("Created DeliveryDispatcher");
    }
}

class ReceiptService
{
    public ReceiptService(ReceiptFormatter receiptFormatter, DeliveryDispatcher dispatcher)
    {
        Console.WriteLine("Created ReceiptService");
    }
}

class CompositionRoot
{
    public ReceiptService BuildReceiptService()
    {
        CurrencyFormatter currencyFormatter = new CurrencyFormatter(LoadLocaleConfig());
        ReceiptFormatter receiptFormatter = new ReceiptFormatter(currencyFormatter);
        EmailChannel emailChannel = new EmailChannel(LoadSmtpConfig());
        SmsChannel smsChannel = new SmsChannel(LoadSmsConfig());
        DeliveryDispatcher dispatcher = new DeliveryDispatcher(emailChannel, smsChannel);
        return new ReceiptService(receiptFormatter, dispatcher);
    }

    private LocaleConfig LoadLocaleConfig()
    {
        return new LocaleConfig("en-IN");
    }

    private SmtpConfig LoadSmtpConfig()
    {
        return new SmtpConfig("smtp.example.com");
    }

    private SmsConfig LoadSmsConfig()
    {
        return new SmsConfig("sms.example.com");
    }
}
// five classes, five explicit construction lines, one obvious order to follow
// anyone reading this function top to bottom knows the entire graph

class Program
{
    static void Main(string[] args)
    {
        ReceiptService receiptService = new CompositionRoot().BuildReceiptService();
        Console.WriteLine("ReceiptService ready");
    }
}
```

**go**

```go
package main

import "fmt"

type LocaleConfig struct {
	locale string
}

type SmtpConfig struct {
	host string
}

type SmsConfig struct {
	gateway string
}

type CurrencyFormatter struct{}

func newCurrencyFormatter(config *LocaleConfig) *CurrencyFormatter {
	fmt.Println("Created CurrencyFormatter for " + config.locale)
	return &CurrencyFormatter{}
}

type ReceiptFormatter struct{}

func newReceiptFormatter(currencyFormatter *CurrencyFormatter) *ReceiptFormatter {
	fmt.Println("Created ReceiptFormatter")
	return &ReceiptFormatter{}
}

type EmailChannel struct{}

func newEmailChannel(config *SmtpConfig) *EmailChannel {
	fmt.Println("Created EmailChannel via " + config.host)
	return &EmailChannel{}
}

type SmsChannel struct{}

func newSmsChannel(config *SmsConfig) *SmsChannel {
	fmt.Println("Created SmsChannel via " + config.gateway)
	return &SmsChannel{}
}

type DeliveryDispatcher struct{}

func newDeliveryDispatcher(emailChannel *EmailChannel, smsChannel *SmsChannel) *DeliveryDispatcher {
	fmt.Println("Created DeliveryDispatcher")
	return &DeliveryDispatcher{}
}

type ReceiptService struct{}

func newReceiptService(receiptFormatter *ReceiptFormatter, dispatcher *DeliveryDispatcher) *ReceiptService {
	fmt.Println("Created ReceiptService")
	return &ReceiptService{}
}

type CompositionRoot struct{}

func (r *CompositionRoot) buildReceiptService() *ReceiptService {
	currencyFormatter := newCurrencyFormatter(r.loadLocaleConfig())
	receiptFormatter := newReceiptFormatter(currencyFormatter)
	emailChannel := newEmailChannel(r.loadSmtpConfig())
	smsChannel := newSmsChannel(r.loadSmsConfig())
	dispatcher := newDeliveryDispatcher(emailChannel, smsChannel)
	return newReceiptService(receiptFormatter, dispatcher)
}

func (r *CompositionRoot) loadLocaleConfig() *LocaleConfig {
	return &LocaleConfig{locale: "en-IN"}
}

func (r *CompositionRoot) loadSmtpConfig() *SmtpConfig {
	return &SmtpConfig{host: "smtp.example.com"}
}

func (r *CompositionRoot) loadSmsConfig() *SmsConfig {
	return &SmsConfig{gateway: "sms.example.com"}
}

// five classes, five explicit construction lines, one obvious order to follow
// anyone reading this function top to bottom knows the entire graph

func main() {
	(&CompositionRoot{}).buildReceiptService()
	fmt.Println("ReceiptService ready")
}
```

#### Framework Annotation Version

Each class declares only its own direct dependencies through an annotation. A container reads every declaration, builds the graph, and constructs everything without anyone writing an explicit build order.

**java**

```java
import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;
import java.lang.reflect.Constructor;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Main {
    public static void main(String[] args) throws Exception {
        Container container = new Container();
        container.scan(ReceiptService.class, DeliveryDispatcher.class, SmsChannel.class,
                EmailChannel.class, ReceiptFormatter.class, CurrencyFormatter.class,
                SmsConfig.class, SmtpConfig.class, LocaleConfig.class);

        ReceiptService receiptService = container.resolve(ReceiptService.class);
        System.out.println("ReceiptService ready");
    }
}

@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.TYPE)
@interface Component {
}

@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.TYPE)
@interface Service {
}

@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.CONSTRUCTOR)
@interface Autowired {
}

@Component
class LocaleConfig {
    LocaleConfig() {
        System.out.println("Loaded LocaleConfig");
    }
}

@Component
class SmtpConfig {
    SmtpConfig() {
        System.out.println("Loaded SmtpConfig");
    }
}

@Component
class SmsConfig {
    SmsConfig() {
        System.out.println("Loaded SmsConfig");
    }
}

@Component
class CurrencyFormatter {
    @Autowired
    CurrencyFormatter(LocaleConfig config) {
        System.out.println("Created CurrencyFormatter");
    }
}

@Component
class ReceiptFormatter {
    @Autowired
    ReceiptFormatter(CurrencyFormatter currencyFormatter) {
        System.out.println("Created ReceiptFormatter");
    }
}

@Component
class EmailChannel {
    @Autowired
    EmailChannel(SmtpConfig config) {
        System.out.println("Created EmailChannel");
    }
}

@Component
class SmsChannel {
    @Autowired
    SmsChannel(SmsConfig config) {
        System.out.println("Created SmsChannel");
    }
}

@Component
class DeliveryDispatcher {
    @Autowired
    DeliveryDispatcher(EmailChannel emailChannel, SmsChannel smsChannel) {
        System.out.println("Created DeliveryDispatcher");
    }
}

@Service
class ReceiptService {
    @Autowired
    ReceiptService(ReceiptFormatter receiptFormatter, DeliveryDispatcher dispatcher) {
        System.out.println("Created ReceiptService");
    }
}
// same five classes, same graph, but no single function lists the build order
// the container reads these annotations at startup and assembles everything itself

class Container {
    private final List<Class<?>> components = new ArrayList<>();
    private final Map<Class<?>, Object> instances = new HashMap<>();

    void scan(Class<?>... types) {
        for (Class<?> type : types) {
            if (type.isAnnotationPresent(Component.class) || type.isAnnotationPresent(Service.class)) {
                components.add(type);
            }
        }
    }

    <T> T resolve(Class<T> type) throws Exception {
        Class<?> implementation = findImplementation(type);
        Object existing = instances.get(implementation);
        if (existing != null) {
            return type.cast(existing);
        }
        Constructor<?> constructor = findConstructor(implementation);
        Class<?>[] needs = constructor.getParameterTypes();
        Object[] args = new Object[needs.length];
        for (int i = 0; i < needs.length; i++) {
            args[i] = resolve(needs[i]);
        }
        Object created = constructor.newInstance(args);
        instances.put(implementation, created);
        return type.cast(created);
    }

    private Constructor<?> findConstructor(Class<?> implementation) {
        Constructor<?>[] constructors = implementation.getDeclaredConstructors();
        for (Constructor<?> constructor : constructors) {
            if (constructor.isAnnotationPresent(Autowired.class)) {
                return constructor;
            }
        }
        return constructors[0];
    }

    private Class<?> findImplementation(Class<?> type) {
        for (Class<?> component : components) {
            if (type.isAssignableFrom(component)) {
                return component;
            }
        }
        throw new IllegalStateException("No component for " + type.getSimpleName());
    }
}
```

**python**

```python
import typing

_COMPONENTS = []


def component(cls):
    _COMPONENTS.append(cls)
    return cls


def service(cls):
    _COMPONENTS.append(cls)
    return cls


def autowired(init):
    return init


@component
class LocaleConfig:
    def __init__(self):
        print("Loaded LocaleConfig")


@component
class SmtpConfig:
    def __init__(self):
        print("Loaded SmtpConfig")


@component
class SmsConfig:
    def __init__(self):
        print("Loaded SmsConfig")


@component
class CurrencyFormatter:
    @autowired
    def __init__(self, config: LocaleConfig):
        print("Created CurrencyFormatter")


@component
class ReceiptFormatter:
    @autowired
    def __init__(self, currency_formatter: CurrencyFormatter):
        print("Created ReceiptFormatter")


@component
class EmailChannel:
    @autowired
    def __init__(self, config: SmtpConfig):
        print("Created EmailChannel")


@component
class SmsChannel:
    @autowired
    def __init__(self, config: SmsConfig):
        print("Created SmsChannel")


@component
class DeliveryDispatcher:
    @autowired
    def __init__(self, email_channel: EmailChannel, sms_channel: SmsChannel):
        print("Created DeliveryDispatcher")


@service
class ReceiptService:
    @autowired
    def __init__(self, receipt_formatter: ReceiptFormatter, dispatcher: DeliveryDispatcher):
        print("Created ReceiptService")
# same five classes, same graph, but no single function lists the build order
# the container reads these annotations at startup and assembles everything itself


class Container:
    def __init__(self):
        self.components = []
        self.instances = {}

    def scan(self, *types):
        for t in types:
            if t in _COMPONENTS:
                self.components.append(t)

    def resolve(self, wanted):
        implementation = self._find_implementation(wanted)
        if implementation in self.instances:
            return self.instances[implementation]
        hints = typing.get_type_hints(implementation.__init__)
        args = [self.resolve(need) for name, need in hints.items() if name != "return"]
        created = implementation(*args)
        self.instances[implementation] = created
        return created

    def _find_implementation(self, wanted):
        for c in self.components:
            if issubclass(c, wanted):
                return c
        raise LookupError("No component for " + wanted.__name__)


def main():
    container = Container()
    container.scan(ReceiptService, DeliveryDispatcher, SmsChannel,
                   EmailChannel, ReceiptFormatter, CurrencyFormatter,
                   SmsConfig, SmtpConfig, LocaleConfig)

    receipt_service = container.resolve(ReceiptService)
    print("ReceiptService ready")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <functional>
#include <iostream>
#include <map>
#include <memory>
#include <stdexcept>
#include <string>
#include <typeindex>
#include <typeinfo>

class Container {
public:
    template <typename T>
    void add(std::function<std::shared_ptr<T>(Container&)> factory) {
        factories[std::type_index(typeid(T))] = [factory](Container& c) {
            return std::static_pointer_cast<void>(factory(c));
        };
    }

    template <typename T>
    T* resolve() {
        std::type_index key(typeid(T));
        auto existing = instances.find(key);
        if (existing != instances.end()) {
            return static_cast<T*>(existing->second.get());
        }
        auto factory = factories.find(key);
        if (factory == factories.end()) {
            throw std::runtime_error(std::string("No component for ") + typeid(T).name());
        }
        std::shared_ptr<void> created = factory->second(*this);
        instances[key] = created;
        return static_cast<T*>(created.get());
    }

private:
    std::map<std::type_index, std::function<std::shared_ptr<void>(Container&)>> factories;
    std::map<std::type_index, std::shared_ptr<void>> instances;
};

class LocaleConfig {
public:
    LocaleConfig() {
        std::cout << "Loaded LocaleConfig" << std::endl;
    }
};

class SmtpConfig {
public:
    SmtpConfig() {
        std::cout << "Loaded SmtpConfig" << std::endl;
    }
};

class SmsConfig {
public:
    SmsConfig() {
        std::cout << "Loaded SmsConfig" << std::endl;
    }
};

class CurrencyFormatter {
public:
    explicit CurrencyFormatter(LocaleConfig* config) {
        std::cout << "Created CurrencyFormatter" << std::endl;
    }
};

class ReceiptFormatter {
public:
    explicit ReceiptFormatter(CurrencyFormatter* currencyFormatter) {
        std::cout << "Created ReceiptFormatter" << std::endl;
    }
};

class EmailChannel {
public:
    explicit EmailChannel(SmtpConfig* config) {
        std::cout << "Created EmailChannel" << std::endl;
    }
};

class SmsChannel {
public:
    explicit SmsChannel(SmsConfig* config) {
        std::cout << "Created SmsChannel" << std::endl;
    }
};

class DeliveryDispatcher {
public:
    DeliveryDispatcher(EmailChannel* emailChannel, SmsChannel* smsChannel) {
        std::cout << "Created DeliveryDispatcher" << std::endl;
    }
};

class ReceiptService {
public:
    ReceiptService(ReceiptFormatter* receiptFormatter, DeliveryDispatcher* dispatcher) {
        std::cout << "Created ReceiptService" << std::endl;
    }
};

// same five classes, same graph, but no single function lists the build order
// the container reads these constructor signatures at startup and assembles everything itself
int main() {
    Container container;
    container.add<ReceiptService>([](Container& c) {
        return std::make_shared<ReceiptService>(c.resolve<ReceiptFormatter>(), c.resolve<DeliveryDispatcher>());
    });
    container.add<DeliveryDispatcher>([](Container& c) {
        return std::make_shared<DeliveryDispatcher>(c.resolve<EmailChannel>(), c.resolve<SmsChannel>());
    });
    container.add<SmsChannel>([](Container& c) {
        return std::make_shared<SmsChannel>(c.resolve<SmsConfig>());
    });
    container.add<EmailChannel>([](Container& c) {
        return std::make_shared<EmailChannel>(c.resolve<SmtpConfig>());
    });
    container.add<ReceiptFormatter>([](Container& c) {
        return std::make_shared<ReceiptFormatter>(c.resolve<CurrencyFormatter>());
    });
    container.add<CurrencyFormatter>([](Container& c) {
        return std::make_shared<CurrencyFormatter>(c.resolve<LocaleConfig>());
    });
    container.add<SmsConfig>([](Container& c) {
        return std::make_shared<SmsConfig>();
    });
    container.add<SmtpConfig>([](Container& c) {
        return std::make_shared<SmtpConfig>();
    });
    container.add<LocaleConfig>([](Container& c) {
        return std::make_shared<LocaleConfig>();
    });

    container.resolve<ReceiptService>();
    std::cout << "ReceiptService ready" << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Reflection;

[AttributeUsage(AttributeTargets.Class)]
class ComponentAttribute : Attribute
{
}

[AttributeUsage(AttributeTargets.Class)]
class ServiceAttribute : Attribute
{
}

[AttributeUsage(AttributeTargets.Constructor)]
class AutowiredAttribute : Attribute
{
}

[Component]
class LocaleConfig
{
    public LocaleConfig()
    {
        Console.WriteLine("Loaded LocaleConfig");
    }
}

[Component]
class SmtpConfig
{
    public SmtpConfig()
    {
        Console.WriteLine("Loaded SmtpConfig");
    }
}

[Component]
class SmsConfig
{
    public SmsConfig()
    {
        Console.WriteLine("Loaded SmsConfig");
    }
}

[Component]
class CurrencyFormatter
{
    [Autowired]
    public CurrencyFormatter(LocaleConfig config)
    {
        Console.WriteLine("Created CurrencyFormatter");
    }
}

[Component]
class ReceiptFormatter
{
    [Autowired]
    public ReceiptFormatter(CurrencyFormatter currencyFormatter)
    {
        Console.WriteLine("Created ReceiptFormatter");
    }
}

[Component]
class EmailChannel
{
    [Autowired]
    public EmailChannel(SmtpConfig config)
    {
        Console.WriteLine("Created EmailChannel");
    }
}

[Component]
class SmsChannel
{
    [Autowired]
    public SmsChannel(SmsConfig config)
    {
        Console.WriteLine("Created SmsChannel");
    }
}

[Component]
class DeliveryDispatcher
{
    [Autowired]
    public DeliveryDispatcher(EmailChannel emailChannel, SmsChannel smsChannel)
    {
        Console.WriteLine("Created DeliveryDispatcher");
    }
}

[Service]
class ReceiptService
{
    [Autowired]
    public ReceiptService(ReceiptFormatter receiptFormatter, DeliveryDispatcher dispatcher)
    {
        Console.WriteLine("Created ReceiptService");
    }
}
// same five classes, same graph, but no single function lists the build order
// the container reads these attributes at startup and assembles everything itself

class Container
{
    private readonly List<Type> components = new List<Type>();
    private readonly Dictionary<Type, object> instances = new Dictionary<Type, object>();

    public void Scan(params Type[] types)
    {
        foreach (Type type in types)
        {
            if (type.IsDefined(typeof(ComponentAttribute), false) || type.IsDefined(typeof(ServiceAttribute), false))
            {
                components.Add(type);
            }
        }
    }

    public T Resolve<T>()
    {
        return (T)Resolve(typeof(T));
    }

    private object Resolve(Type type)
    {
        Type implementation = FindImplementation(type);
        object existing;
        if (instances.TryGetValue(implementation, out existing))
        {
            return existing;
        }
        ConstructorInfo constructor = FindConstructor(implementation);
        ParameterInfo[] needs = constructor.GetParameters();
        object[] args = new object[needs.Length];
        for (int i = 0; i < needs.Length; i++)
        {
            args[i] = Resolve(needs[i].ParameterType);
        }
        object created = constructor.Invoke(args);
        instances[implementation] = created;
        return created;
    }

    private ConstructorInfo FindConstructor(Type implementation)
    {
        ConstructorInfo[] constructors = implementation.GetConstructors();
        foreach (ConstructorInfo constructor in constructors)
        {
            if (constructor.IsDefined(typeof(AutowiredAttribute), false))
            {
                return constructor;
            }
        }
        return constructors[0];
    }

    private Type FindImplementation(Type type)
    {
        foreach (Type component in components)
        {
            if (type.IsAssignableFrom(component))
            {
                return component;
            }
        }
        throw new InvalidOperationException("No component for " + type.Name);
    }
}

class Program
{
    static void Main(string[] args)
    {
        Container container = new Container();
        container.Scan(typeof(ReceiptService), typeof(DeliveryDispatcher), typeof(SmsChannel),
            typeof(EmailChannel), typeof(ReceiptFormatter), typeof(CurrencyFormatter),
            typeof(SmsConfig), typeof(SmtpConfig), typeof(LocaleConfig));

        ReceiptService receiptService = container.Resolve<ReceiptService>();
        Console.WriteLine("ReceiptService ready");
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"reflect"
)

type LocaleConfig struct{}

func newLocaleConfig() *LocaleConfig {
	fmt.Println("Loaded LocaleConfig")
	return &LocaleConfig{}
}

type SmtpConfig struct{}

func newSmtpConfig() *SmtpConfig {
	fmt.Println("Loaded SmtpConfig")
	return &SmtpConfig{}
}

type SmsConfig struct{}

func newSmsConfig() *SmsConfig {
	fmt.Println("Loaded SmsConfig")
	return &SmsConfig{}
}

type CurrencyFormatter struct{}

func newCurrencyFormatter(config *LocaleConfig) *CurrencyFormatter {
	fmt.Println("Created CurrencyFormatter")
	return &CurrencyFormatter{}
}

type ReceiptFormatter struct{}

func newReceiptFormatter(currencyFormatter *CurrencyFormatter) *ReceiptFormatter {
	fmt.Println("Created ReceiptFormatter")
	return &ReceiptFormatter{}
}

type EmailChannel struct{}

func newEmailChannel(config *SmtpConfig) *EmailChannel {
	fmt.Println("Created EmailChannel")
	return &EmailChannel{}
}

type SmsChannel struct{}

func newSmsChannel(config *SmsConfig) *SmsChannel {
	fmt.Println("Created SmsChannel")
	return &SmsChannel{}
}

type DeliveryDispatcher struct{}

func newDeliveryDispatcher(emailChannel *EmailChannel, smsChannel *SmsChannel) *DeliveryDispatcher {
	fmt.Println("Created DeliveryDispatcher")
	return &DeliveryDispatcher{}
}

type ReceiptService struct{}

func newReceiptService(receiptFormatter *ReceiptFormatter, dispatcher *DeliveryDispatcher) *ReceiptService {
	fmt.Println("Created ReceiptService")
	return &ReceiptService{}
}

// same five types, same graph, but no single function lists the build order
// the container reads these constructors at startup and assembles everything itself

type Container struct {
	components []reflect.Value
	instances  map[reflect.Type]reflect.Value
}

func newContainer() *Container {
	return &Container{instances: map[reflect.Type]reflect.Value{}}
}

func (c *Container) scan(constructors ...interface{}) {
	for _, constructor := range constructors {
		c.components = append(c.components, reflect.ValueOf(constructor))
	}
}

func (c *Container) resolve(t reflect.Type) reflect.Value {
	constructor := c.findImplementation(t)
	built := constructor.Type().Out(0)
	if existing, ok := c.instances[built]; ok {
		return existing
	}
	args := make([]reflect.Value, constructor.Type().NumIn())
	for i := range args {
		args[i] = c.resolve(constructor.Type().In(i))
	}
	created := constructor.Call(args)[0]
	c.instances[built] = created
	return created
}

func (c *Container) findImplementation(t reflect.Type) reflect.Value {
	for _, constructor := range c.components {
		built := constructor.Type().Out(0)
		if built == t || (t.Kind() == reflect.Interface && built.Implements(t)) {
			return constructor
		}
	}
	panic("No component for " + t.String())
}

func main() {
	container := newContainer()
	container.scan(newReceiptService, newDeliveryDispatcher, newSmsChannel,
		newEmailChannel, newReceiptFormatter, newCurrencyFormatter,
		newSmsConfig, newSmtpConfig, newLocaleConfig)

	container.resolve(reflect.TypeOf(&ReceiptService{}))
	fmt.Println("ReceiptService ready")
}
```

The object graph produced is identical in both versions, the same five classes and the same relationships. What differs is where the wiring knowledge lives: in one readable file, or spread across annotations that a container assembles at runtime.

| Aspect | Manual Wiring | Framework Annotations |
|---|---|---|
| Where the wiring lives | One composition root function, plain code | Spread across annotations on each class |
| Startup cost | Negligible, only constructor calls run | Classpath scan plus graph resolution on every boot |
| Adding a new dependency | Add one line to the composition root, in the right spot | Add one annotation to the class that needs it |
| Debugging a missing dependency | A compiler error or an obvious null at the construction line | A runtime container error naming a bean that could not be resolved |
| Learning curve for a new engineer | None beyond the language itself | Framework specific annotations, scopes, and conventions |

> Same graph, same five classes, two very different places to look when something goes wrong.

---

## 9. Quick Reference

**Manual DI:** The developer creates and wires objects manually, usually in a single composition root. It is simple, explicit, and easy to follow in small applications.

**Framework DI:** A container automatically resolves dependencies and manages object creation. It scales well for large and complex applications but introduces additional abstraction.

**The Trigger to Switch:** When managing construction order by hand becomes difficult and starts causing real maintenance problems or bugs.

**What You Give Up:** A single place where all object creation is visible, replaced by configuration and container-managed wiring.

**Why the Switch Is Possible:** If your classes already use constructor injection, moving from Manual DI to Framework DI usually requires changing only the wiring code, not the business classes themselves.
