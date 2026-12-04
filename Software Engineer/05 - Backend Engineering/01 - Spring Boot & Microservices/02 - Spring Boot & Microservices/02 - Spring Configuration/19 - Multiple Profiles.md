# Multiple Profiles

*Spring Boot & Microservices › Spring Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-2-spring-configuration/spring-boot-microservices-a-to-z-multiple-profiles

*Profile covered how a single profile name decides whether one bean registers. Real deployments rarely stop at just one profile though and this topic covers activating several profiles together and combining them with proper logic.*

![spring.profiles.active set to dev comma debug activating both profiles together with every bean matching either profile registering](../images/spring-boot-microservices-a-to-z-multiple-profiles/1787198770903-347713643.png)

---

## 1. What is Combining Multiple Profiles?

Combining multiple profiles means activating more than one profile at once and writing a bean's Profile condition to match against several profile names using clear logical rules.

An application launched with both prod and eu dash region active at the same time pulling in production tier beans alongside region specific beans is a realistic picture of this in practice.

This builds directly on the single profile mechanics from the previous topic since every rule covered there still applies once several profiles enter the picture together.

Nothing about a single Profile annotation changes here since combining several profiles simply adds a small amount of extra logic on top of what already exists.

> 💡 **Definition**
> 
> Combining multiple profiles means activating more than one profile at once and writing a bean's Profile condition to match against several profile names using clear logical rules.

---

## 2. Why Do We Need It?

A real deployment often needs to combine more than one independent concern such as an environment tier and a region at the same time.

This need grows clearer the moment a project scales beyond a handful of environments into several regions or several feature variants.

### 2.1 What Combining Profiles Makes Possible

- Activating an environment tier and a region or feature set together in one launch
- Writing a bean that registers whenever any one of several profiles is active
- Writing a bean that only registers when two specific profiles are both active together
- Always adding a baseline profile regardless of whatever else gets activated externally

### 2.2 What Would Be Lost Without It

Without proper combination logic a team would need a separate profile for every possible pairing of concerns which grows unmanageable extremely fast.

| Without Multiple Profile Logic | With Multiple Profile Logic |
|---|---|
| A separate profile is needed for every combination | Two independent profiles combine cleanly through logic |
| Activating several concerns needs several unrelated flags | One comma separated list activates everything at once |
| No way to guarantee a baseline profile always applies | profiles.include always adds a baseline regardless of overrides |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Light Fixture Wired To Multiple Switches**
> 
> One lamp in a house gets wired so that either the hallway switch or the bedroom switch alone can turn it on nobody needs to flip both at once. A completely different lamp elsewhere in the same house gets wired so that it only turns on when the main switch and the accent switch are both flipped on together neither one alone is enough. Combining profiles works exactly like these two different wiring styles. An array of profile names behaves like the first lamp turning a bean on when any one listed profile is active while an expression using an ampersand behaves like the second lamp requiring every listed profile to be active together before that bean registers.

![One lamp wired so either the hallway switch or the bedroom switch alone turns it on next to a second lamp requiring both the main switch and the accent switch together mirroring OR and AND profile logic](../images/spring-boot-microservices-a-to-z-multiple-profiles/1787198771284-787343494.png)

---

## 4. Core Concepts

A handful of rules explain exactly how several profiles combine together.

### 4.1 An Array Of Profile Names Means OR

Writing Profile with an array of several names registers that bean whenever any single one of those listed profiles happens to be active.

### 4.2 Ampersand Inside An Expression Means AND

A profile expression using an ampersand between two names only matches when both of those specific profiles are active at the same time.

### 4.3 Pipe Inside An Expression Means OR

A profile expression using a pipe between two names matches when either one of those profiles is active exactly like the array syntax already does.

### 4.4 profiles.include Always Adds Extra Profiles

Setting spring dot profiles dot include adds a baseline profile on top of whatever else gets activated rather than replacing it.

### 4.5 Parentheses Group A More Complex Expression

Wrapping part of a profile expression in parentheses controls exactly how the ampersand and pipe operators combine when more than two profiles are involved.

![An array of profile names meaning OR an ampersand inside an expression meaning AND a pipe inside an expression meaning OR and profiles.include always adding extra profiles as the core rules](../images/spring-boot-microservices-a-to-z-multiple-profiles/1787198771369-882468396.png)

---

## 5. How It Works

A short sequence explains exactly how the container evaluates a bean against several active profiles.

1. The container reads the full list of every currently active profile
2. Each bean's Profile condition gets evaluated against that full list
3. An array style condition checks for any matching profile using OR logic
4. An expression style condition checks the ampersand pipe and exclamation operators before the bean registers

![The container reading the full active profile list each bean's expression being evaluated array syntax checking for any match and expression syntax checking ampersand pipe and bang before matching beans register](../images/spring-boot-microservices-a-to-z-multiple-profiles/1787198771560-256593754.png)

---

## 6. Architecture & Components

An array of profile names shows the OR style combination in its simplest realistic form.

**java**

```java
@Configuration
@Profile({"dev", "qa"})
public class RelaxedSecurityConfig {
}
```

This class registers whenever either the dev profile or the qa profile is active without needing two separate near identical classes.

**java**

```java
@Bean
@Profile("dev | qa")
public RelaxedCorsConfig relaxedCorsConfig() { return new RelaxedCorsConfig();
}
```

This expression style pipe achieves the exact same OR outcome as the array syntax shown earlier just written a different way.

---

## 7. Setup & Configuration

Activating two profiles together only needs a comma separated list on the same command line earlier in this module.

**bash**

```bash
java -Dspring.profiles.active=prod,eu-region -jar orders-service.jar
```

Both prod and eu dash region become active together for this single launch letting beans tagged for either one register normally.

Adding a third profile to that same comma separated list activates it alongside the other two without needing any other change.

A retailer running the same codebase across several countries often relies on exactly this combination to keep one deployable artifact working everywhere.

---

## 8. Basic Implementation

A profile expression using both an ampersand and an exclamation mark shows the AND and NOT operators working together.

**java**

```java
@Bean
@Profile("prod &!eu-region")
public PaymentGateway usPaymentGateway() { return new UsPaymentGateway();
}
```

This bean only registers when prod is active and eu dash region is specifically not active covering exactly one region's production configuration.

A parallel bean using prod ampersand eu dash region without the exclamation mark would cover the opposite regional case cleanly.

This layering through profiles.include means a developer never has to remember to manually add the debugging profile to every single launch command.

---

## 9. Advanced Concepts

Two details are worth understanding clearly before relying on multiple profiles in a real deployment.

### 9.1 spring.profiles.active Gets Fully Replaced When Set Externally

Setting spring dot profiles dot active from an environment variable or a system property completely replaces whatever was configured inside a file rather than adding to it.

![spring.profiles.active being fully replaced when set externally compared to spring.profiles.include always adding on top and surviving an override](../images/spring-boot-microservices-a-to-z-multiple-profiles/1787198771648-249007896.png)

### 9.2 spring.profiles.include Always Adds On Top

Unlike active this include property always adds its listed profiles on top of whatever else gets activated making it useful for a baseline profile that should never disappear.

A shared debugging profile is a common candidate for this treatment since a team usually wants it available no matter which environment gets launched.

This same sharing pattern works equally well for a relaxed logging configuration reused across every non production environment at once.

This combination lets a team validate a risky feature against real staging infrastructure before ever considering a production rollout.

---

## 10. Practical / Real-World Usage

Real deployments reach for multiple profiles whenever two truly independent concerns need to combine.

- An environment tier combined with a region to select both scale and locale specific beans
- A shared debugging profile layered on top of any environment through profiles.include
- A feature flag profile combined with an environment tier to test a feature safely in staging first
- A relaxed security profile shared across both dev and qa through a single OR based class

![prod and eu-region both activated together with production tier beans and region specific beans both registering letting the application run correctly for that region](../images/spring-boot-microservices-a-to-z-multiple-profiles/1787198771728-294367457.png)

---

## 11. Error Handling & Troubleshooting

Problems with combined profiles usually trace back to a misunderstood OR versus AND or an unexpected override.

| Symptom | What It Usually Means |
|---|---|
| A bean meant to require two profiles registers with just one | Array syntax was used by mistake instead of an ampersand expression |
| A baseline profile disappears after deployment | It was set through active instead of include and got overridden |
| Two profiles combine unexpectedly | The active profile list contains more entries than the team expected |
| A NOT condition never seems to exclude anything | The exclamation mark syntax inside the expression was written incorrectly |

Printing the exact expression string being evaluated alongside the active profile list usually reveals the typo quickly.

> **Debugging Tip**
> 
> A bean that should require two profiles together but registers with just one almost always means array syntax was used instead of an ampersand expression.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test can combine a dedicated test profile with an existing environment profile through an AND expression to isolate exactly the beans that test needs.

This combination keeps a test scoped tightly enough that it never accidentally pulls in beans meant for an unrelated environment.

### 12.2 Performance

Evaluating a combined profile expression costs no more than evaluating a single profile since both happen once during the same bean registration pass.

This holds true even for an expression combining several operators together across a handful of profile names.

### 12.3 Security

A NOT expression meant to exclude production from a relaxed configuration deserves careful review since a typo here can accidentally leave that relaxed configuration active in production.

A quick automated check confirming no relaxed configuration class ever matches the prod profile is a simple safeguard worth adding to a build pipeline.

---

## 13. Best Practices

- Prefer array syntax for simple OR logic and reserve expressions for AND or NOT logic
- Use profiles.include for a baseline profile that should always stay active
- Log the full list of active profiles during startup to make combinations easy to verify
- Keep a profile expression short and readable rather than chaining too many operators together
- Test a NOT based exclusion carefully since it directly protects against a production mistake

### Key Takeaway

1. An array of profile names combines with OR logic matching any one listed profile
2. An expression using ampersand pipe and exclamation supports AND OR and NOT logic
3. spring.profiles.active gets fully replaced when set externally rather than merged
4. spring.profiles.include always adds its profiles on top and survives an override

