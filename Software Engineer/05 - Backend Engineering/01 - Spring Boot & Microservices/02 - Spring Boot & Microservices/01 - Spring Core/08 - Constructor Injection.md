# Constructor Injection

*Spring Boot & Microservices › Spring Core*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-1-spring-core/spring-boot-microservices-a-to-z-constructor-injection

*The previous topic named three ways a class can receive an injected dependency and promised a dedicated deep dive into each one. This is the first of those three and it covers the one Spring itself recommends by default. Constructor Injection is not just one option among equals. It is the style the Spring team actively steers developers toward and by the end of this topic you will understand exactly why that recommendation exists and what you would be giving up by ignoring it.*

![Dependencies arriving as constructor parameters and being combined into a fully built object in one step](../images/spring-boot-microservices-a-to-z-constructor-injection/1787204130616-318394909.png)

---

## 1. What is Constructor Injection?

Constructor Injection is the style of Dependency Injection where every dependency a class needs is passed in as a parameter to its constructor. The object cannot be created at all until every required dependency has been supplied since the constructor call itself will not compile or run without them.

This single fact that the object simply cannot exist in an incomplete state is the foundation almost every other benefit of this style is built on top of. There is no window of time where the object exists but one of its dependencies is still missing.

Spring detects constructor injection automatically. When a class has exactly one constructor Spring uses it to build that bean and resolves every parameter by type without needing any extra annotation at all.

When a class has more than one constructor Spring needs help deciding which one to use and that is where the Autowired annotation comes in marking exactly one constructor as the one the container should call.

> 💡 **Definition**
> 
> Constructor Injection is the Dependency Injection style where every dependency a class needs is supplied through its constructor so the object cannot be created at all until every required dependency is already available.

---

## 2. Why Do We Need It?

Every injection style eventually gets a dependency into a class. What separates them is how much safety and clarity you get along the way and Constructor Injection consistently comes out ahead on both.

### 2.1 The Half Built Object Problem

Setter and field injection both allow an object to exist for a brief moment after construction but before its dependencies are set. If any code accidentally runs during that window a null dependency can slip through completely unnoticed until something crashes much later far from the real cause.

### 2.2 How Constructor Injection Avoids It

Because every dependency is a constructor parameter the object simply does not exist yet if a dependency is missing. The constructor call fails immediately and loudly instead of silently producing a half built object that fails somewhere else later on.

| Without Constructor Injection | With Constructor Injection |
|---|---|
| An object can exist with a missing dependency briefly | An object cannot exist at all until every dependency is present |
| Missing dependencies often surface as a null pointer later | Missing dependencies surface immediately at construction |
| Fields usually cannot be marked final | Fields can be marked final since they are set exactly once |
| Required dependencies are not obvious from the class alone | Required dependencies are listed directly in the constructor |

### 2.3 A Note On Readability

A long constructor parameter list is also a useful warning sign in its own right. A class needing six or seven dependencies through its constructor is often quietly doing too many unrelated jobs at once and splitting it into smaller classes usually reads better than adding a seventh parameter.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Car Leaving The Factory**
> 
> A car does not leave the factory without an engine. It does not leave without wheels either. Every essential part gets installed on the assembly line before the car is ever allowed to drive off the lot. Nobody bolts the engine on afterward once the car is already out on the road. Constructor Injection works exactly the same way. The essential dependencies of a class are its engine and its wheels. They get supplied together in one step through the constructor before the object is ever considered complete. Just like a car without an engine is not really a car yet a class missing a required dependency under Constructor Injection simply does not exist yet either.

![Engine chassis and wheels being installed on a factory assembly line to produce one complete car mirroring how constructor injection assembles every dependency into one fully built object](../images/spring-boot-microservices-a-to-z-constructor-injection/1787204130915-854224321.png)

---

## 4. Core Concepts

A handful of concrete properties fall directly out of the constructor injection approach and they are worth naming individually.

### 4.1 Fields Can Be Declared Final

Since a constructor parameter is only ever assigned once the field it gets stored in can be marked final. This tells both the compiler and every future reader of the class that this dependency will never change after construction.

### 4.2 The Object Never Exists Half Built

There is no intermediate state where the object exists but one of its dependencies has not been set yet. Construction either fully succeeds or does not happen at all.

Compare this to a bridge that is only half constructed. Nobody would drive across it yet a setter injected object in that same half wired state can still technically be called by other code before its dependencies are fully set.

### 4.3 Required Dependencies Are Explicit

Anyone reading the constructor signature immediately sees the full list of what that class needs to function without having to scan through the entire class body looking for setter methods or annotated fields.

### 4.4 Easy To Construct Directly In A Test

A plain unit test can call the constructor directly with hand built or mocked dependencies with no Spring Container involved at all and that makes constructor injected classes some of the easiest code in the entire project to test.

![Constructor Injection branching into its main benefits final fields no half built objects explicit required dependencies and easy direct unit testing](../images/spring-boot-microservices-a-to-z-constructor-injection/1787204130979-7320350.png)

---

## 5. How It Works

The container follows the exact same short sequence every single time it builds a constructor injected bean.

1. The container finds the constructor to use either the only one present or the one marked Autowired
2. It inspects every parameter on that constructor and notes the type each one expects
3. It resolves a matching bean for each parameter using the same type based resolution covered in the previous topic
4. It calls the constructor exactly once passing every resolved dependency in as arguments
5. The resulting object is a fully built bean with every dependency already in place

![The container finding the constructor resolving each parameter type calling the constructor once and producing a fully built bean](../images/spring-boot-microservices-a-to-z-constructor-injection/1787204131035-952172179.png)

---

## 6. Architecture & Components

A class with a single constructor needs no extra annotation at all since Spring treats that one constructor as the obvious choice.

**java**

```java
@Service
public class OrderService { private final PaymentGateway paymentGateway; public OrderService(PaymentGateway paymentGateway) { this.paymentGateway = paymentGateway; }
}
```

A class with more than one constructor needs Autowired on exactly one of them so the container knows which one to call since it cannot guess between competing options on its own.

**java**

```java
@Service
public class OrderService { private final PaymentGateway paymentGateway; @Autowired public OrderService(PaymentGateway paymentGateway) { this.paymentGateway = paymentGateway; } public OrderService() { this.paymentGateway = new NoOpPaymentGateway(); }
}
```

Many teams avoid this second scenario entirely by simply never writing more than one constructor on a Spring managed class and that keeps the whole picture simpler and avoids needing Autowired at all in most real code.

### 6.1 Why A Single Constructor Is The Common Case

Most Spring classes are written with exactly one constructor from the start rather than adding a second one later. This keeps the Autowired annotation unnecessary in the overwhelming majority of real Spring code you will encounter.

---

## 7. Setup & Configuration

No special setup is required beyond writing a normal constructor. Marking the class with a stereotype annotation such as Service is enough for Spring to discover it and apply constructor injection automatically.

**java**

```java
public interface InventoryChecker { boolean isInStock(String sku);
} @Repository
public class DatabaseInventoryChecker implements InventoryChecker { public boolean isInStock(String sku) { return true; }
}
```

**java**

```java
@Service
public class OrderService { private final PaymentGateway paymentGateway; private final InventoryChecker inventoryChecker; public OrderService(PaymentGateway paymentGateway, InventoryChecker inventoryChecker) { this.paymentGateway = paymentGateway; this.inventoryChecker = inventoryChecker; }
}
```

---

## 8. Basic Implementation

Putting the pieces together into one runnable example shows the entire flow from container startup to a fully working object.

**java**

```java
public class Main { public static void main(String[] args) { ApplicationContext context = new AnnotationConfigApplicationContext("com.example"); OrderService orderService = context.getBean(OrderService.class); orderService.checkout("SKU-101"); }
}
```

**java**

```java
@Service
public class OrderService { private final PaymentGateway paymentGateway; private final InventoryChecker inventoryChecker; public OrderService(PaymentGateway paymentGateway, InventoryChecker inventoryChecker) { this.paymentGateway = paymentGateway; this.inventoryChecker = inventoryChecker; } public void checkout(String sku) { if (inventoryChecker.isInStock(sku)) { paymentGateway.charge(); } }
}
```

Both fields on OrderService are final and both get set exactly once inside the constructor. There is no code path anywhere in this class where checkout could ever run against a null paymentGateway or a null inventoryChecker and that guarantee comes entirely for free just from choosing constructor injection.

### 8.1 What The Compiler Enforces

Because paymentGateway and inventoryChecker are both final the Java compiler itself refuses to compile OrderService unless every constructor assigns both fields exactly once. This safety is not a Spring feature at all. It comes directly from the Java language.

---

## 9. Advanced Concepts

Constructor injection interacts with a few deeper Spring behaviours worth understanding once the basics feel comfortable.

### 9.1 Circular Dependencies Are Harder To Work Around

If Bean A needs Bean B in its constructor and Bean B needs Bean A in its constructor the container has no way to build either one first since each one is truly incomplete without the other already existing. This produces a startup failure rather than the silent partial wiring that setter injection can sometimes get away with.

![Bean A and Bean B each requiring the other through their constructors producing a circular dependency the container cannot resolve at startup](../images/spring-boot-microservices-a-to-z-constructor-injection/1787204131092-965474489.png)

### 9.2 Reducing Boilerplate With Lombok

Projects that use the Lombok library often generate the constructor automatically with RequiredArgsConstructor which writes a constructor covering every final field without the developer typing it out by hand. The underlying constructor injection mechanics stay exactly the same.

### 9.3 Optional Dependencies Still Belong In Setters

A dependency that is truly optional does not fit constructor injection well since a constructor parameter is inherently required. Optional dependencies are usually better expressed through setter injection instead and that style is covered in the next topic.

### 9.4 Recognising A Required Versus Optional Dependency

| Question | Likely Injection Style |
|---|---|
| Does the class break without this dependency | Constructor Injection |
| Can the class function with a sensible default | Setter Injection |

---

## 10. Practical / Real-World Usage

Constructor injection is the style you will see used by default across almost every real Spring codebase from small services to large enterprise applications.

- A Controller constructor typically takes one or more Service dependencies
- A Service constructor typically takes one or more Repository dependencies
- A Repository constructor typically takes a DataSource or an EntityManager
- Configuration classes use constructor injection for any dependency a Bean method itself needs

![A Controller constructor taking two separate Service dependencies as parameters showing constructor injection wiring multiple collaborators at once](../images/spring-boot-microservices-a-to-z-constructor-injection/1787204131150-510536614.png)

---

## 11. Error Handling & Troubleshooting

Because constructor injection fails fast most of its errors show up clearly at application startup rather than hiding until later.

| Error | What It Usually Means |
|---|---|
| BeanCurrentlyInCreationException | Two or more beans have a circular constructor dependency on each other |
| NoSuchBeanDefinitionException | No bean exists matching one of the constructor parameter types |
| UnsatisfiedDependencyException | A specific constructor parameter could not be resolved even though the bean itself was found |
| Multiple constructors found error | More than one constructor exists and none is marked Autowired |

> **Debugging Tip**
> 
> A circular dependency error almost always means two classes should not both depend on each other directly. Introducing a third class that both of them depend on instead or moving shared logic into that new class usually resolves the cycle cleanly.

### A Habit Worth Building

- Count how many parameters a constructor takes before adding one more
- Ask whether every parameter is truly required before assuming it belongs in the constructor
- Read the constructor of an unfamiliar class first since it summarises what that class needs

---

## 12. Testing Performance & Security

### 12.1 Testing

Constructor injected classes are the easiest in the entire codebase to unit test since a test can call the constructor directly with mocks without starting the Spring Container or touching any framework code whatsoever.

### 12.2 Performance

Resolving constructor parameters happens once per bean during the refresh cycle. There is no repeated cost at runtime since the constructor only ever runs the single time that bean is created.

### 12.3 Security

Constructor injection carries no direct security behaviour of its own but the guarantee that a bean can never exist in a partially wired state does remove one entire category of subtle bugs that could otherwise affect security sensitive code.

---

## 13. Best Practices

- Default to constructor injection for every dependency a class truly requires
- Mark constructor injected fields as final to make the immutability explicit
- Avoid writing more than one constructor on a Spring managed class when possible
- Reach for a third collaborating class instead of forcing two beans to depend on each other directly
- Reserve setter injection for dependencies that are truly optional rather than required

### Key Takeaway

1. Constructor Injection supplies every dependency through the constructor so the object cannot exist until they are all available
2. This produces final fields no half built objects and an explicit list of required dependencies right in the signature
3. Spring recommends this style by default and only needs Autowired when a class has more than one constructor
4. Circular dependencies are the main tradeoff since two beans cannot both require each other through their constructors

