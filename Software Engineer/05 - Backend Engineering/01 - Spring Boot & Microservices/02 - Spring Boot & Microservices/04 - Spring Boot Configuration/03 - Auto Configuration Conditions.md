# Auto Configuration Conditions

*Spring Boot & Microservices › Spring Boot Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-4-spring-boot-configuration/spring-boot-microservices-a-to-z-auto-configuration-conditions

*The previous topic mentioned that each candidate auto configuration class checks its own conditions before registering any beans without naming what those conditions look like in real code. This topic names them directly and walks through the specific condition annotations Spring Boot relies on most.*

![A single candidate class carrying several conditional annotations at once with every one of those conditions needing to pass together before this candidate registers any beans at all](../images/spring-boot-microservices-a-to-z-auto-configuration-conditions/1787203033163-635142853.png)

---

## 1. What are Auto Configuration Conditions?

A condition is a small check attached to a candidate auto configuration class that decides whether that candidate should apply during a given application run.

This same small check idea already appeared informally back when the previous topic described a station checking for its required part before switching on.

Recognising this connection makes conditions feel like a natural continuation of the previous topic rather than an entirely new concept.

Several conditions can sit on the same candidate at once with every single one of them needing to pass before that candidate contributes any beans.

Stacking several conditions together lets one candidate express a fairly precise set of requirements without needing any custom logic at all.

This precision is exactly what keeps a well written candidate from ever applying somewhere it clearly should not.

> 💡 **Definition**
> 
> A condition is a small check attached to a candidate auto configuration class that decides whether that candidate should apply during a given application run.

---

## 2. Why Attach Conditions to a Candidate?

A candidate written for a database feature has no business registering its beans inside an application that never declared any database dependency at all.

Registering an unnecessary bean like this would waste memory at best and could cause a confusing startup failure at worst.

Avoiding this exact outcome is one of the strongest arguments for taking conditions seriously rather than treating them as an afterthought.

### 2.1 What Conditions Provide

- A precise gate deciding exactly when a candidate should apply
- Protection against registering a bean that has nothing to work with
- Room for a developer's own explicit bean to take priority automatically
- A readable way to express intent directly through an annotation

### 2.2 What Would Happen Without Conditions

Without conditions every candidate would need to apply unconditionally leaving broken or conflicting beans scattered across applications that never asked for them.

This scattered mess is exactly what conditions were designed from the start to prevent across every kind of Spring Boot application.

Seeing conditions this way reframes them as a foundational safety mechanism rather than a minor implementation detail.

| Without Conditions | With Conditions |
|---|---|
| Every candidate applies regardless of what is present | A candidate applies only when its specific requirements are met |
| A missing library could cause a startup failure | A missing library simply causes that candidate to be skipped |
| Overriding a default requires disabling auto configuration broadly | Overriding a default is as simple as defining one explicit bean |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Bouncer At A Club Door Checking A Specific List Of Entry Requirements**
> 
> A bouncer at a club door checks a specific list of entry requirements one by one before letting anyone in. Only a guest meeting every single requirement on that list gets let inside while anyone missing even one requirement gets turned away politely. Auto configuration conditions work through this exact same gatekeeping structure. Every candidate carries its own list of requirements checked one by one and only a candidate meeting every single one of them gets to register its beans.

![A bouncer at a club door checking a specific list of entry requirements one by one with only a guest meeting every requirement getting let in mirroring how auto configuration conditions gate each candidate](../images/spring-boot-microservices-a-to-z-auto-configuration-conditions/1787203033433-550353782.png)

---

## 4. Core Concepts

A handful of specific condition annotations cover the overwhelming majority of everyday auto configuration needs.

### 4.1 @ConditionalOnClass Checks the Classpath

@ConditionalOnClass checks whether a specific library sits on the classpath letting a candidate apply only when that library is present.

This particular condition is by far the most common one seen across the built in candidates covered throughout earlier topics in this course.

### 4.2 @ConditionalOnMissingBean Checks Existing Beans

@ConditionalOnMissingBean checks whether a bean of a given type does not already exist letting a developer's own explicit bean take priority automatically.

This priority behaviour already appeared informally back in the very first topic of this module without naming the specific annotation responsible for it.

### 4.3 @ConditionalOnProperty Checks Configuration

@ConditionalOnProperty checks a specific configuration value letting a candidate apply or not based purely on what a developer has configured.

This particular condition gives a developer a clean toggle for turning a whole feature on or off without touching any Java code at all.

![ConditionalOnClass checking whether a library sits on the classpath ConditionalOnMissingBean checking whether a bean does not already exist ConditionalOnProperty checking a specific configuration value and every attached condition needing to pass together before this candidate's beans are registered](../images/spring-boot-microservices-a-to-z-auto-configuration-conditions/1787203033515-568123310.png)

---

## 5. How It Works

A short sequence explains exactly how Spring Boot evaluates the conditions attached to one candidate during startup.

1. A candidate is reached in its evaluation sequence
2. Its first attached condition is evaluated
3. If any single condition fails the whole candidate is skipped immediately
4. Once every condition passes the candidate's beans are registered

![A candidate being reached in sequence its first attached condition being evaluated the whole candidate being skipped immediately if that condition fails the next attached condition being evaluated the same way and once every condition passes the candidate's beans being registered](../images/spring-boot-microservices-a-to-z-auto-configuration-conditions/1787203033569-804725984.png)

---

## 6. Architecture & Components

Several condition annotations stacked together on one candidate show exactly how these checks combine in practice.

**java**

```java
@AutoConfiguration
@ConditionalOnClass(DataSource.class)
@ConditionalOnProperty(name = "app.datasource.enabled", havingValue = "true")
public class SimpleDataSourceAutoConfiguration { @Bean @ConditionalOnMissingBean public DataSource dataSource() { return DataSourceBuilder.create().build(); }
}
```

This candidate only applies when the DataSource class is present the enabled property is true and no other DataSource bean already exists.

Three separate conditions working together like this show how precisely a single candidate can describe exactly when it should apply.

---

## 7. Setup & Configuration

A candidate checking against a configuration property reads that property the exact same way any other layered property covered earlier in this course does.

**properties**

```properties
app.datasource.enabled=true
```

Flipping this single property between true and false is enough to turn the whole matching candidate on or off without touching any code.

This same toggle behaviour scales naturally to any feature a team wants to enable or disable per environment through configuration alone.

---

## 8. Basic Implementation

Checking for the absence of a specific class rather than its presence uses the natural counterpart annotation for exactly that purpose.

**java**

```java
@Bean
@ConditionalOnMissingClass("com.example.LegacyDataSource")
public DataSource modernDataSource() { return DataSourceBuilder.create().build();
}
```

This bean only applies when that specific legacy class is nowhere on the classpath letting a modern default step in cleanly in its absence.

A migration away from an older library often relies on exactly this kind of condition to swap in a modern replacement automatically.

---

## 9. Advanced Concepts

Two details matter once a developer starts combining conditions across several interacting candidates.

### 9.1 Order Matters When One Condition Depends on Another Candidate

A condition checking for a bean added by an earlier candidate depends entirely on the evaluation order.

This dependency on ordering is exactly why the previous topic's coverage of ordering annotations matters just as much here as it did there.

![A condition checking for a bean added by an earlier candidate depending entirely on evaluation order compared to a highly specific custom check being authored as a brand new condition type](../images/spring-boot-microservices-a-to-z-auto-configuration-conditions/1787203033628-594292495.png)

### 9.2 A Custom Condition Can Be Authored

A highly specific check that none of the built in condition annotations cover can still be authored as a brand new condition type.

Most teams never need to reach for this level of customisation since the built in condition annotations already cover the overwhelming majority of everyday cases.

---

## 10. Practical / Real-World Usage

Real teams see these conditions at work constantly even when the underlying annotation itself stays invisible in everyday development.

- The embedded server candidates earlier each checking for their own library on the classpath
- A team gating an optional feature behind a single configuration property
- A developer relying on @ConditionalOnMissingBean to override just one default bean
- A platform team authoring a custom condition for a highly specific internal requirement

![The embedded server candidates earlier each checking for their own library on the classpath with only the matching server getting configured](../images/spring-boot-microservices-a-to-z-auto-configuration-conditions/1787203033683-698612558.png)

---

## 11. Error Handling & Troubleshooting

Most condition related confusion traces back to a misunderstanding of exactly which requirement a candidate is checking.

Reading a candidate's full set of attached annotations carefully is usually enough to resolve this kind of confusion without needing deeper investigation.

| Symptom | What It Usually Means |
|---|---|
| A candidate never applies despite the library being present | A different attached condition such as a property check is also failing |
| A bean appears even though a property was set to false | The property name or expected value does not exactly match what the condition checks |
| An override bean has no effect on a candidate | That candidate never used @ConditionalOnMissingBean in the first place |
| A custom condition behaves unpredictably | Its underlying check depends on state that is not yet available at evaluation time |

> **Debugging Tip**
> 
> A candidate that never applies despite its required library being present almost always means one of its other attached conditions such as a property check is quietly failing.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test can toggle a property backed condition directly to verify both the enabled and disabled behaviour of a feature gated this way.

This kind of test gives real confidence that a feature toggle behaves correctly in both of its two possible states.

### 12.2 Performance

Evaluating a handful of conditions per candidate adds a negligible amount of time compared to the overall cost of starting an application.

This negligible cost holds true even for a large application relying on dozens of candidates each carrying several conditions of its own.

### 12.3 Security

A feature gated behind a property backed condition offers a clean way to disable a risky capability entirely through configuration alone.

This clean disabling path is often far safer than needing to remove or comment out code during an incident.

---

## 13. Best Practices

- Reach for a built in condition annotation before authoring a custom one
- Combine conditions narrowly so a candidate only applies exactly when appropriate
- Always pair a bean intended for overriding with @ConditionalOnMissingBean
- Document any property backed condition clearly for the rest of the team
- Test both the applied and skipped paths of any condition heavy candidate

### Key Takeaway

1. A condition decides whether a candidate auto configuration class should apply
2. @ConditionalOnClass @ConditionalOnMissingBean and @ConditionalOnProperty cover most everyday needs
3. Every attached condition on a candidate must pass together for it to apply
4. A highly specific need can still be met by authoring a brand new custom condition

