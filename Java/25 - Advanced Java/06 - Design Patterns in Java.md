# Design Patterns in Java

*Java › Advanced Java*

Source: https://algorithmxlr8.io/languages/java/module-25-advanced-java/design-patterns-in-java

A **design pattern** is a named, reusable solution to a problem that keeps showing up across otherwise unrelated codebases, not a library to import or new syntax to learn, but a shape of solution worth recognizing when it fits. Many of the classic patterns catalogued decades ago in the original Gang of Four book translate very differently into modern Java, some feel dated, others map almost directly onto features already covered in this course.  
This topic is a concise survey, not a deep dive into each pattern, covering Singleton, including the enum based approach that is now the safest modern implementation, Factory, Builder, tying directly back to Records and immutability, and a brief look at Observer through the lens of real world event listener patterns.

---

## 1. What a Design Pattern Actually Is

A design pattern names a recurring shape of solution, not a specific block of code to copy. Ensuring exactly one instance of a class exists, choosing which concrete class to construct based on a condition, building a complex object step by step, and notifying multiple interested parties when something changes are all problems that come up repeatedly, regardless of what the surrounding application actually does.

![Singleton, Factory, and Builder are creational patterns, concerned with how objects get constructed, while Observer is a behavioral pattern, concerned with how objects communicate once they exist](images/design-patterns-in-java/1784373667569-780642431.png)

*This survey covers a small, genuinely useful slice of a much larger catalog, chosen because each one shows up regularly in real Java code.*

> **A pattern applied where it does not fit is just extra complexity**
>
> Every pattern in this topic solves a specific, real problem. Reaching for Builder on a class with two required fields, or Observer where a single direct method call would do, adds indirection without adding any actual benefit. Recognizing the problem a pattern solves matters more than memorizing its structure.

---

## 2. Singleton: The Naive Approach and Why It Is Tricky

**Singleton** ensures a class has exactly one instance, shared everywhere it is used, commonly for a configuration object, a connection pool, or a logging facility. A first attempt usually checks a static field for null, and lazily constructs the instance the first time it is needed.

```java
public class ConfigManager {
    private static ConfigManager instance;

    private ConfigManager() { }

    public static ConfigManager getInstance() {
        if (instance == null) {
            instance = new ConfigManager();
        }
        return instance;
    }
}
```

Under Multithreading and Concurrency, covered in Module 17, this exact method is a textbook race condition, two threads can both see instance as null at the same time and each construct a separate instance, silently breaking the entire point of a singleton. A common fix, **double checked locking**, adds a synchronized block around just the construction step to reduce locking overhead, but getting it fully correct requires also marking the field **volatile**, without which a thread can observe a partially constructed object due to instruction reordering, a subtle enough detail that this pattern has a long history of being implemented incorrectly in real code.

![Two threads can both observe instance as null before either has finished constructing it, and without a volatile field, double checked locking can still let a thread observe a partially constructed object](images/design-patterns-in-java/1784373669504-218167487.png)

*This is exactly the kind of subtle threading bug that made double checked locking notorious, it looks correct while quietly depending on details easy to get wrong.*

> **Double checked locking can be made correct, but it is easy to get wrong**
>
> A properly written double checked locking singleton does work, with a volatile instance field and careful null checks both outside and inside the synchronized block. The next section covers an approach that avoids needing to get any of those details right in the first place.

---

## 3. Singleton: The Enum Based Approach

The **enum based singleton** sidesteps the entire double checked locking problem. A single enum constant is, by the language's own guarantee, constructed exactly once, and the JVM handles that construction safely across threads with no manual synchronization required at all.

```java
public enum ConfigManager {
    INSTANCE;

    private final Map<String, String> settings = new HashMap<>();

    public String get(String key) {
        return settings.get(key);
    }

    public void set(String key, String value) {
        settings.put(key, value);
    }
}

// usage
ConfigManager.INSTANCE.set("timeout", "30");
String timeout = ConfigManager.INSTANCE.get("timeout");
```

![An enum with a single constant, INSTANCE, is guaranteed by the JVM to be constructed exactly once and is inherently safe against multiple threads racing to construct it](images/design-patterns-in-java/1784373671098-435525968.png)

*This removes the entire class of subtle bugs the naive and double checked locking approaches are exposed to, with less code, not more.*

This approach also solves a problem the field based version does not handle cleanly at all: a naive singleton can accidentally be duplicated through **serialization**, deserializing a previously saved instance produces a second, separate object unless extra code is written to prevent it. Enum serialization is defined by the language to always resolve back to the same constant, so ConfigManager.INSTANCE stays a true singleton even across a serialization round trip.

> **This is considered the safest modern Singleton implementation**
>
> Effective Java, a widely referenced source of practical Java guidance, specifically recommends the single element enum as the best way to implement a singleton in Java, precisely because it handles thread safety and serialization correctly with no extra effort from the developer.

---

## 4. Factory: A Simple Factory Method

**Factory** centralizes the decision of which concrete class to construct behind a single method, so calling code depends only on a shared type, and never has to know, or change, when a new concrete implementation is added. A simple factory method typically takes some kind of identifier and returns the matching implementation.

```java
public interface Vehicle {
    void drive();
}

public class Car implements Vehicle {
    public void drive() { System.out.println("Driving a car"); }
}

public class Bike implements Vehicle {
    public void drive() { System.out.println("Riding a bike"); }
}

public class VehicleFactory {
    public static Vehicle create(String type) {
        return switch (type) {
            case "car"  -> new Car();
            case "bike" -> new Bike();
            default     -> throw new IllegalArgumentException("Unknown vehicle type: " + type);
        };
    }
}

Vehicle vehicle = VehicleFactory.create("car");
vehicle.drive(); // Driving a car
```

![Calling code asks VehicleFactory.create with a type string, and the factory method alone decides whether that becomes a Car, a Bike, or a Truck](images/design-patterns-in-java/1784373672644-267596020.png)

*The calling code above never mentions Car or Bike directly at all, only the shared Vehicle type and the factory method.*

> **The enhanced switch expression from Module 5 fits this pattern naturally**
>
> A factory method's whole job is picking one of several branches based on an input, which is exactly the shape the enhanced switch expression was designed for, producing a value directly with no separate variable declared beforehand.

---

## 5. Builder: Fluent, Immutable Construction

Records, covered earlier in this module, are the right tool for a small, fixed set of required values. Once a class has many fields, several of them genuinely optional, a record's single constructor listing every component becomes awkward to call correctly. **Builder** solves that by constructing the object step by step through a fluent chain of method calls, then producing a single, fully immutable result at the end.

```java
public final class HttpRequest {
    private final String url;
    private final String method;
    private final Map<String, String> headers;

    private HttpRequest(Builder builder) {
        this.url = builder.url;
        this.method = builder.method;
        this.headers = Map.copyOf(builder.headers);
    }

    public static class Builder {
        private String url;
        private String method = "GET";
        private final Map<String, String> headers = new HashMap<>();

        public Builder url(String url) {
            this.url = url;
            return this;
        }

        public Builder method(String method) {
            this.method = method;
            return this;
        }

        public Builder header(String name, String value) {
            this.headers.put(name, value);
            return this;
        }

        public HttpRequest build() {
            if (url == null) {
                throw new IllegalStateException("url is required");
            }
            return new HttpRequest(this);
        }
    }
}

HttpRequest request = new HttpRequest.Builder()
    .url("https://api.example.com/orders")
    .method("POST")
    .header("Authorization", "Bearer token123")
    .header("Content-Type", "application/json")
    .build();
```

![Each Builder method sets one piece of state and returns the same Builder, allowing calls to chain fluently, and build produces one fully constructed, immutable HttpRequest at the end](images/design-patterns-in-java/1784373674184-942692858.png)

*HttpRequest itself has no public constructor and no setters, exactly like a record, the Builder is the only path to creating one, and every instance it produces is immutable from the moment it exists.*

> **Builder and records solve related but different problems**
>
> A record is the right choice when a small, fixed set of values can be passed to one constructor clearly. Builder earns its extra ceremony once there are enough optional fields, or enough validation logic, that a single long constructor call would become error prone or hard to read.

---

## 6. Observer: Reacting to Change

**Observer** lets one object, the subject, notify a list of interested listeners whenever something relevant happens, without the subject needing to know anything concrete about who is listening or what they do with that notification. This is the exact shape behind real world event listener patterns used constantly in Java, from a GUI button's click listener to a message queue consumer reacting to a new message.

```java
public interface PriceListener {
    void onPriceChanged(double newPrice);
}

public class StockTicker {
    private final List<PriceListener> listeners = new ArrayList<>();
    private double price;

    public void addListener(PriceListener listener) {
        listeners.add(listener);
    }

    public void setPrice(double price) {
        this.price = price;
        for (PriceListener listener : listeners) {
            listener.onPriceChanged(price);
        }
    }
}

StockTicker ticker = new StockTicker();
ticker.addListener(newPrice -> System.out.println("Dashboard updated: " + newPrice));
ticker.addListener(newPrice -> {
    if (newPrice > 100) System.out.println("Alert: price crossed threshold");
});

ticker.setPrice(105.0);
```

![StockTicker holds a list of PriceListener instances and notifies every one of them whenever the price changes, with no listener needing to know about any other listener](images/design-patterns-in-java/1784373675762-963096650.png)

*PriceListener, written here as a single method functional interface, is exactly the kind of shape Lambda Expressions from Module 14 were designed to plug into directly.*

> **The JDK's own old Observer and Observable are deprecated**
>
> Java's original java.util.Observer and Observable classes, present since Java 1.0, are deprecated as of Java 9. The pattern itself is still very much in active use, just expressed today through a custom functional interface and lambdas, exactly as shown above, rather than through those specific deprecated JDK classes.

---

## 7. Key Takeaways

- A **design pattern** is a named, recurring shape of solution, worth recognizing where it genuinely fits, not a piece of code to apply everywhere by default.
- The naive lazy **Singleton** is a real race condition under concurrency, and even a correctly written double checked locking version depends on a volatile field to be safe.
- The **enum based Singleton** is the safest modern implementation, the JVM guarantees single construction and correct behavior across serialization with no manual effort.
- **Factory** centralizes which concrete class gets constructed behind one method, so calling code only ever depends on a shared type, not the specific implementations.
- **Builder** constructs a complex, immutable object step by step through a fluent chain, the natural choice once a class has more optional fields than a record's single constructor comfortably handles.
- **Observer** is the pattern behind everyday event listener code, a subject notifies a list of listeners on change, commonly expressed today through a functional interface and lambdas rather than a dedicated Observer class.
