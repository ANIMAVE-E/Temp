# @Bean

*Spring Boot & Microservices › Spring Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-2-spring-configuration/spring-boot-microservices-a-to-z-bean-m2

*Module 1 covered Bean as a method level annotation explaining exactly how a single method becomes a factory for one specific object. This module revisits the same annotation focused specifically on how to design a Bean method well including one truly tricky edge case around static methods that the earlier coverage never needed to touch.*

![A Bean method declaring its dependencies as parameters with the container resolving each one first before returning a fully configured object](../images/spring-boot-microservices-a-to-z-bean-m2/1787197581049-215776870.png)

---

## 1. What is Good Bean Method Design?

Good Bean method design means writing a factory method that clearly declares what it depends on stays focused on producing exactly one object and avoids surprising the container during startup.

The clearest sign of well designed Bean method is declaring every dependency as a method parameter rather than reaching for another Bean method directly inside the body.

A static placeholder configurer method sitting alongside several ordinary instance Bean methods inside the same Configuration class is a realistic picture of where this design consideration matters most.

Spotting this exact combination inside a real Configuration class is a good sign the class was written thoughtfully rather than by simply copying an unrelated example.

> 💡 **Definition**
> 
> Good Bean method design declares every dependency as a parameter stays focused on one object and correctly uses a static method for the rare case that requires one.

---

## 2. Why Do We Need To Understand It?

A carelessly written Bean method can accidentally trigger the wrong bean too early or produce a confusing startup failure that has nothing to do with the actual logic inside it.

This kind of subtle timing bug is exactly the sort of problem this topic aims to prevent by establishing clear habits before a codebase grows large enough for the issue to hide easily.

### 2.1 What Understanding Good Bean Design Makes Possible

- Writing Bean methods that read clearly and declare their dependencies honestly
- Avoiding a subtle startup ordering bug tied to a special category of early beans
- Keeping each method focused on producing exactly one well understood object
- Recognising the rare situation where a static Bean method is truly required

### 2.2 What Would Be Lost Without It

Without careful Bean method design a Configuration class can quietly develop subtle ordering bugs that only surface as a confusing failure during application startup.

| Without Careful Bean Method Design | With Careful Bean Method Design |
|---|---|
| Dependencies hidden inside method calls rather than declared clearly | Every dependency is visible directly in the method signature |
| A special early bean risks triggering the whole class too soon | A static method avoids that exact ordering problem cleanly |
| Bean methods grow unfocused mixing several responsibilities | Each method stays focused on producing one clear object |

This clarity pays off most during a large refactor where a developer needs to quickly understand exactly what each method is responsible for before changing anything.

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A 3D Printer Following A Precise Blueprint**
> 
> A 3D printer never begins printing on a guess. It first receives a precise blueprint describing every measurement and every material it needs before a single layer of the object gets built. Skipping that blueprint step would risk the printer producing something broken or entirely wrong. A well designed Bean method works exactly the same way. It declares exactly what it needs as parameters just like the printer needs its blueprint before it even starts running. The container resolves every one of those parameters first guaranteeing the method only ever runs once everything it depends on is fully ready.

Neither the printer nor the Bean method ever has to guess whether an input is ready. Both simply wait until every required piece has been supplied before doing any real work.

![A 3D printer receiving a precise blueprint before printing an object exactly to specification mirroring a Bean method declaring its dependencies as parameters before the container invokes it](../images/spring-boot-microservices-a-to-z-bean-m2/1787197581411-411975455.png)

---

## 4. Core Concepts

A handful of design principles separate a clean Bean method from a fragile one.

### 4.1 Parameters Preferred Over Direct Method Calls

Declaring a dependency as a method parameter lets the container resolve it explicitly rather than relying on the CGLIB proxy behaviour covered in the earlier Configuration topic.

This explicit resolution is the exact same mechanism covered when Autowired was introduced many topics earlier simply applied here to a Bean method instead of a constructor.

### 4.2 Static Methods Needed For A Special Early Bean Category

A bean that must exist before the surrounding Configuration class itself finishes initialising such as a BeanFactoryPostProcessor needs its Bean method declared static to avoid a startup ordering problem.

### 4.5 Recognising This Category Of Bean

A class implementing BeanFactoryPostProcessor or a closely related interface is the clearest signal that its Bean method needs this exact static treatment.

### 4.3 Explicit Naming Improves Clarity At Scale

Naming a Bean method clearly after exactly what it produces makes a large Configuration class far easier to scan and understand at a glance.

A method named simply config or setup tells a reader almost nothing while a method named objectMapper or securityFilterChain communicates its purpose immediately.

### 4.4 Each Method Stays Small And Focused

A Bean method mixing several unrelated setup steps together is harder to test and harder to reason about than several smaller focused methods.

![Good Bean method design preferring parameters over direct method calls using static methods for a special early bean category naming methods explicitly and keeping each one small and focused](../images/spring-boot-microservices-a-to-z-bean-m2/1787197581499-281493197.png)

---

## 5. How It Works

The container follows the same resolution sequence for every Bean method regardless of how it was designed.

1. The container reaches a method marked Bean
2. Every declared parameter is resolved first from the container
3. The method is invoked with those fully resolved arguments
4. The returned object is registered as a bean exactly as usual

![The container reaching a Bean method resolving every declared parameter first invoking the method with those arguments and registering the returned object as a bean](../images/spring-boot-microservices-a-to-z-bean-m2/1787197581593-403164181.png)

---

## 6. Architecture & Components

A minimal example shows the preferred parameter based style compared to the direct call style covered in Module 1.

**java**

```java
@Configuration
public class AppConfig { @Bean public DataSource dataSource() { return new HikariDataSource(); } @Bean public JdbcTemplate jdbcTemplate(DataSource dataSource) { return new JdbcTemplate(dataSource); }
}
```

Declaring dataSource as a parameter here reads more clearly than calling dataSource directly and works correctly even in the rare lite mode situation covered in the earlier Configuration topic.

| Style | Reliability |
|---|---|
| Parameter based dependency | Works correctly in both full and lite mode |
| Direct method call | Only reliable in full mode with the CGLIB proxy active |

---

## 7. Setup & Configuration

A static Bean method looks almost identical to an ordinary one aside from the static keyword itself.

**java**

```java
@Configuration
public class PropertyConfig { @Bean public static PropertySourcesPlaceholderConfigurer placeholderConfigurer() { return new PropertySourcesPlaceholderConfigurer(); }
}
```

This static declaration lets Spring create placeholderConfigurer before PropertyConfig itself needs to be fully instantiated avoiding a subtle chicken and egg ordering problem during startup.

Without this static keyword Spring would need to fully construct PropertyConfig first creating exactly the kind of circular ordering problem this special category of bean is meant to avoid.

---

## 8. Basic Implementation

A slightly larger example shows a well organised Configuration class mixing an ordinary Bean method with a static one for good reason.

**java**

```java
@Configuration
public class InfrastructureConfig { @Bean public static PropertySourcesPlaceholderConfigurer placeholderConfigurer() { return new PropertySourcesPlaceholderConfigurer(); } @Bean public ObjectMapper objectMapper() { return new ObjectMapper(); }
}
```

placeholderConfigurer stays static purely because of its special early role while objectMapper remains an ordinary instance method exactly like every other Bean method covered throughout this course.

A developer reading this class for the first time can immediately tell which method follows the ordinary pattern and which one exists for this narrow special reason.

---

## 9. Advanced Concepts

Two points explain exactly why this static exception exists and when it truly applies.

### 9.1 Why BeanFactoryPostProcessor Needs A Static Method

A BeanFactoryPostProcessor must exist before the container finishes processing Configuration classes themselves and declaring its Bean method static lets Spring create it without first fully instantiating the enclosing class.

![A special early processor bean requiring a static Bean method to avoid triggering the whole Configuration class too early compared to an ordinary instance Bean method running normally alongside every other bean](../images/spring-boot-microservices-a-to-z-bean-m2/1787197581680-444149896.png)

### 9.2 This Exception Is Rare

The overwhelming majority of Bean methods should remain ordinary instance methods with the static exception reserved specifically for this narrow category of early processing beans.

Reaching for static by default rather than only when truly needed is a common mistake worth avoiding since it can quietly hide a design problem rather than solve one.

---

## 10. Practical / Real-World Usage

Real applications apply these design principles constantly even without consciously naming them.

- A static placeholder configurer method handling property resolution early in startup
- Ordinary instance Bean methods declaring their dependencies as clear parameters
- A Configuration class with clearly named focused methods rather than one tangled block
- A team code review catching a direct method call that should have used a parameter instead

Every one of these examples reflects the same underlying discipline of writing a Bean method that is honest about exactly what it needs and exactly what it produces.

![A static placeholder configurer method processing property placeholders early alongside an ordinary ObjectMapper Bean method registered normally like any other bean](../images/spring-boot-microservices-a-to-z-bean-m2/1787197581771-766289928.png)

---

## 11. Error Handling & Troubleshooting

Bean method design related problems usually trace back to either a missing static keyword or an unnecessarily tangled method.

| Symptom | What It Usually Means |
|---|---|
| BeanCreationException mentioning a BeanFactoryPostProcessor | Its Bean method is missing the static keyword it needs |
| A Bean method behaves differently than expected in lite mode | A direct method call was used instead of a declared parameter |
| A Configuration class becomes hard to review | Bean methods have grown too large or mix unrelated responsibilities |
| Two Bean methods appear tangled together unexpectedly | One method is doing work that should belong to a separate focused method |

> **Debugging Tip**
> 
> A BeanCreationException specifically mentioning a BeanFactoryPostProcessor almost always means that particular Bean method needs the static keyword added to it.

---

## 12. Testing Performance & Security

### 12.1 Testing

A Bean method designed with clear parameters is easy to test directly by simply calling it with mock arguments without needing the full Spring container at all.

This ease of direct testing is one more reason the parameter based style consistently wins over the direct method call style covered as an alternative earlier in this topic.

### 12.2 Performance

Whether a Bean method is static or an ordinary instance method makes no measurable performance difference since both still run exactly once for a singleton bean.

This absence of any performance tradeoff means the choice between static and instance should be driven entirely by correctness rather than any concern about speed.

### 12.3 Security

A clearly designed Bean method makes a security review faster since a reviewer can trust the method signature itself to reveal every dependency rather than searching through the method body.

A reviewer scanning a well designed method signature can immediately answer what this bean depends on without needing to read through the entire method body line by line.

---

## 13. Best Practices

- Prefer declaring dependencies as parameters over calling another Bean method directly
- Reserve the static keyword specifically for a BeanFactoryPostProcessor or similarly early bean
- Name every Bean method clearly after exactly what it produces
- Keep each Bean method focused on constructing exactly one object
- Review any Bean method that has grown large enough to mix several responsibilities together

Following these practices keeps every Bean method across a growing codebase predictable readable and free of the subtle ordering surprises this topic set out to explain clearly.

### Key Takeaway

1. Declaring dependencies as parameters is clearer and safer than calling another Bean method directly
2. A static Bean method is required specifically for a BeanFactoryPostProcessor or similarly early bean
3. This static requirement is a rare exception rather than a general rule for ordinary beans
4. Clear naming and a narrow focus keep every Bean method easy to read and maintain

