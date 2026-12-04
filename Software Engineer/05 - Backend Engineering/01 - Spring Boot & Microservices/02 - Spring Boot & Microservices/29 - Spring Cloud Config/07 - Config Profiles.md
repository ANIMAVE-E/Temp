# Config Profiles

*Spring Boot & Microservices › Spring Cloud Config*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-29-spring-cloud-config/spring-boot-microservices-a-to-z-config-profiles

*Config Profiles zoom into the profile mechanism that selects those overrides since a profile is just a named label attached to a running instance controlling which beans and settings load.*

![Environment specific configuration covered layering overrides on a base while config profiles zoom into the profile mechanism that selects those overrides since a profile is just a named label attached to a running instance](../images/spring-boot-microservices-a-to-z-config-profiles/1788241825143-94036458.png)

---

## 1. What is a Config Profile?

A profile name is set through a startup property or environment variable.

Multiple profiles can be active together on one instance.

Profile specific beans and properties activate only when their profile is active.

> 💡 **Definition**
> 
> A config profile is a named label an instance activates at startup that determines which profile specific beans and property files load alongside the shared base configuration.

---

## 2. Why Config Profiles Matter

Using one vague profile name for several unrelated purposes makes it unclear what activating that profile turns on.

Giving each profile a clear single responsibility instead makes the effect of activating any given profile easy to predict.

### What Well Scoped Profiles Provide

- A predictable effect from activating any single profile
- The ability to combine multiple focused profiles together
- Clear separation between environment concerns and other cross cutting ones
- Easier onboarding since profile names describe exactly what they do

---

## 3. Analogy: A Name Tag At Different Conferences

Picture a name tag worn at a different conference each week where the same person gets different badge colors and access levels per event and the badge alone determines which rooms that person can enter.

> 💡 **Analogy**
> 
> A name tag worn at a different conference each week has the same person get different badge colors and access levels per event. The badge alone determines which rooms that person can enter without anyone checking further. A config profile determines what an instance loads that same badge driven way.

![A name tag worn at a different conference each week where the same person gets different badge colors and access levels per event and the badge alone determines which rooms that person can enter](../images/spring-boot-microservices-a-to-z-config-profiles/1788241825717-387348110.png)

---

## 4. Core Concepts

A few core ideas define exactly how config profiles behave.

### 4.1 Setting An Active Profile

A profile name is set through a startup property or environment variable.

### 4.2 Combining Profiles

Multiple profiles can be active together on one instance.

### 4.3 Conditional Activation

Profile specific beans and properties activate only when their profile is active.

![Core config profile ideas including a profile name is set through a startup property or environment variable multiple profiles can be active together on one instance and profile specific beans and properties activate only when their profile is active](../images/spring-boot-microservices-a-to-z-config-profiles/1788241826286-356730357.png)

---

## 5. How It Works

Every active profile filters which beans and property files get loaded at startup.

1. An instance launches with an active profiles environment variable set
2. Spring reads that value as the list of currently active profiles
3. Beans and property files tagged with those profiles are loaded
4. Everything tagged with a different profile is skipped entirely

![Instance launching with an active profiles environment variable set spring reading that value as the list of currently active profiles beans and property files tagged with those profiles being loaded and everything tagged with a different profile being skipped entirely](../images/spring-boot-microservices-a-to-z-config-profiles/1788241826884-766175626.png)

---

## 6. Architecture & Components

Profiles tie together property files bean definitions and startup configuration under one shared naming mechanism.

- An active profiles list read at startup
- Property files named with a profile suffix
- Beans annotated with Profile to conditionally activate
- Support for combining several focused profiles at once

| Profile Naming | Tradeoff |
|---|---|
| Using one vague profile name for several unrelated purposes | Makes it unclear what activating that profile turns on |
| Giving each profile a clear single responsibility instead | Makes the effect of activating any given profile easy to predict |

---

## 7. Setup & Configuration

The active profiles property is the single point of control for which profiles a running instance uses.

**yaml**

```yaml
spring:
  profiles:
    active: prod,eu-region
```

This exact configuration activates both the prod profile and the eu-region profile together on the same instance.

---

## 8. Basic Implementation

A Profile annotated bean only registers when its named profile is active.

**java**

```java
@Bean
@Profile("eu-region")
public RoutingRules euRoutingRules() {
    return new EuRoutingRules();
}
```

This exact bean only exists in the application context when the eu-region profile is among the active profiles.

---

## 9. Advanced Concepts

Choosing vague profile names versus focused ones dramatically affects how predictable a platform's configuration behavior stays.

### 9.1 Vague Profile Names

Using one vague profile name for several unrelated purposes makes it unclear what activating that profile turns on.

### 9.2 Focused Single Responsibility Profiles

Giving each profile a clear single responsibility instead makes the effect of activating any given profile easy to predict.

![Using one vague profile name for several unrelated purposes making it unclear what activating that profile turns on compared to giving each profile a clear single responsibility instead making the effect of activating any given profile easy to predict](../images/spring-boot-microservices-a-to-z-config-profiles/1788241827483-292568902.png)

---

## 10. Practical / Real-World Usage

Combining a prod profile with a region specific profile shows exactly how focused profiles compose cleanly.

- A service activates both the prod profile and the eu-region profile together
- Production settings and eu specific routing rules both apply at once
- Neither profile had to know about the other to work together
- A different region could combine with prod just as cleanly

![Service activating both the prod profile and the eu region profile together with production settings and eu specific routing rules both applying at once so neither profile had to know about the other to work together](../images/spring-boot-microservices-a-to-z-config-profiles/1788241828049-906376767.png)

---

## 11. Error Handling & Troubleshooting

Most config profile issues trace back to a profile that was never activated or a name that does not match anywhere.

| Problem | Likely Cause | Fix |
|---|---|---|
| A profile specific bean never appears | The expected profile was not included in the active profiles list | Verify the active profiles list includes the intended profile |
| Two profiles conflict when combined | Both define incompatible values for the same setting | Review overlapping settings between the combined profiles |
| A typo in the profile name silently does nothing | Spring does not error on an unmatched profile name | Double check profile name spelling against the property file names |
| Profile behavior differs from what documentation describes | The profile's responsibility grew unclear over time | Refactor overly broad profiles into smaller focused ones |

> **Note**
> 
> Config profiles stay predictable only when each one covers a single clear responsibility rather than growing into a catch all for unrelated settings.

---

## 12. Testing Performance & Security

### Testing

Verify each combination of active profiles a platform uses produces the expected configuration.

### Performance

Profile resolution happens once at startup so it adds no measurable cost during steady state operation.

### Security

A misconfigured active profile could accidentally load development settings in production so activation should be verified carefully.

---

## 13. Best Practices

- Give each profile a clear single responsibility
- Document what activating each available profile enables
- Test combinations of profiles a platform uses together
- Verify active profile settings carefully before a production deployment
- Avoid letting a profile grow into an unrelated catch all

### Key Takeaway

1. A config profile is a named label controlling which settings and beans load
2. Multiple focused profiles can combine cleanly on one instance
3. Clear single responsibility profiles keep configuration behavior predictable
4. This mechanism is what environment specific configuration relies on underneath

