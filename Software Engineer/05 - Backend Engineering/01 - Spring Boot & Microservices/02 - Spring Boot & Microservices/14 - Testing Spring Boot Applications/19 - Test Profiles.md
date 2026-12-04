# Test Profiles

*Spring Boot & Microservices › Testing Spring Boot Applications*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-14-testing-spring-boot-applications/spring-boot-microservices-a-to-z-test-profiles

*Test profiles activate a specific named Spring profile during a test loading its own dedicated configuration and swapping out any profile specific beans.*

![A test class activating a test profile loading its dedicated application test yml configuration](../images/spring-boot-microservices-a-to-z-test-profiles/1788093788603-388073136.png)

---

## 1. What is Test Profiles?

A test profile is a named Spring profile activated specifically for a test using the ActiveProfiles annotation.

Spring Boot follows a naming convention where application-profile.yml holds configuration specific to that named profile.

Beans marked with a matching Profile annotation are included or excluded automatically based on which profile is active.

This gives a test its own dedicated configuration completely separate from what the real production environment uses.

> 💡 **Definition**
> 
> A test profile is a named Spring profile activated through ActiveProfiles that loads its own dedicated configuration and profile specific beans separate from production.

---

## 2. Why Test Profiles Matter

A test almost never wants to use the same external integrations or credentials the real production environment relies on.

A dedicated test profile lets those specifics change cleanly without touching a single line of the actual application code.

### What Test Profiles Provide

- A clean way to swap configuration values specifically for testing
- Automatic inclusion or exclusion of beans based on which profile is active
- A natural place to disable real external integrations during a test run
- Consistent test behavior across different environments and machines

---

## 3. Analogy: A Rehearsal Mode Switch Swapping Real Alarms For Silent Practice Ones

Think of a test profile like a rehearsal mode switch on a building's control panel that swaps the real fire alarms for silent practice ones during a drill.

> 💡 **Analogy**
> 
> Flipping a rehearsal mode switch changes the building's actual behavior for the duration of the drill without touching the building's real wiring at all. Real alarms get quietly swapped for silent practice versions just for this drill. A test profile flips that same kind of switch for an application's configuration and beans.

![A rehearsal mode switch on a building control panel swapping real fire alarms for silent practice ones](../images/spring-boot-microservices-a-to-z-test-profiles/1788093789161-909068477.png)

---

## 4. Core Concepts

Three pieces cover almost everything needed to work with test profiles.

### 4.1 ActiveProfiles

This annotation activates one or more named profiles specifically for a given test class.

### 4.2 The application-profile.yml Convention

A properties file named after a profile such as application-test.yml automatically loads and overrides values from the base application.yml.

### 4.3 The Profile Annotation On Beans

A bean marked with Profile only gets registered when its named profile is active letting different implementations exist for different profiles.

![Test profile concepts including the ActiveProfiles annotation the naming convention and the Profile annotation on beans](../images/spring-boot-microservices-a-to-z-test-profiles/1788093789744-208175271.png)

---

## 5. How It Works

Activating a profile changes both configuration values and which beans get registered.

1. A test class activates the test profile through ActiveProfiles
2. The base application.yml loads first as always
3. application-test.yml then loads and overrides any matching values
4. Every bean marked with a Profile annotation is checked against the active profile
5. A matching bean is included while a non matching one is excluded from the context

![A test activating a profile loading base then test specific configuration and including or excluding profile marked beans accordingly](../images/spring-boot-microservices-a-to-z-test-profiles/1788093790346-916896607.png)

---

## 6. Architecture & Components

A few pieces cooperate to give a test its own dedicated configuration environment.

- The ActiveProfiles annotation declaring which profiles are active
- application-profile.yml files holding profile specific configuration values
- Profile annotated beans providing alternate implementations per profile
- The base application.yml providing shared default configuration

| File | Purpose |
|---|---|
| application.yml | Base configuration shared across every profile |
| application-test.yml | Configuration specific to the test profile |
| application-prod.yml | Configuration specific to the production profile |

---

## 7. Setup & Configuration

Activating a test profile requires just one annotation on the test class.

**java**

```java
@SpringBootTest
@ActiveProfiles("test")
class OrderServiceIntegrationTest {
}
```

This single annotation ensures application-test.yml loads alongside the base configuration for this specific test class.

---

## 8. Basic Implementation

A profile specific bean provides an alternate implementation used only during testing.

**java**

```java
@Service
@Profile("test")
public class FakeEmailService implements EmailService { @Override public void send(String to, String subject) { log.info("Fake email would be sent to {}", to); }
}
```

This fake implementation is only registered when the test profile is active while the real EmailService implementation handles production traffic instead.

---

## 9. Advanced Concepts

Combining several profiles and understanding default fallback behavior matter once a project has more than one profile.

### 9.1 Combining Multiple Profiles

**java**

```java
@ActiveProfiles({"test", "local"})
```

Multiple profiles can be active simultaneously with later profiles able to override values from earlier ones.

### 9.2 Default Profile Fallback

A bean with no Profile annotation at all is registered regardless of which profile is active making it the natural default fallback.

![Multiple active profiles like test and local combined into one applied configuration](../images/spring-boot-microservices-a-to-z-test-profiles/1788093790929-674464995.png)

---

## 10. Practical / Real-World Usage

Disabling a real external email integration during testing shows test profiles solving a genuine practical need.

- An integration test activates the test profile through SpringBootTest and ActiveProfiles
- The real EmailService implementation is excluded since it lacks the test profile
- A fake no op EmailService implementation is registered instead
- The test runs without ever sending a real email to anyone

![An integration test with the real email service disabled and a fake no op email service used instead](../images/spring-boot-microservices-a-to-z-test-profiles/1788093791509-806197468.png)

---

## 11. Error Handling & Troubleshooting

Most test profile problems come from a missing properties file or a profile annotation mismatch.

| Problem | Likely Cause | Fix |
|---|---|---|
| Expected test specific configuration never applies | application-test.yml was never created or is misnamed | Confirm the file follows the exact application-profile.yml naming convention |
| A real external integration runs during a test unexpectedly | The real bean lacks a Profile restriction excluding it from test | Add an explicit Profile annotation to exclude that bean from the test profile |
| Two conflicting bean definitions cause a startup failure | Both a default and a profile specific bean satisfy the same type | Ensure the default bean explicitly excludes the profile the alternate covers |
| A CI pipeline behaves differently than local testing | Different profiles are active locally versus in CI | Standardize which profile activates consistently across every environment |

> **Note**
> 
> Confirm exactly which profile is active in CI matches what runs locally. A silent mismatch here is a common source of tests that pass locally but fail in CI.

---

## 12. Testing Performance & Security

### Testing

Use a dedicated test profile consistently across the suite to keep test behavior predictable regardless of which machine runs it.

### Performance

Profile specific configuration adds negligible overhead beyond the normal cost of loading a Spring context.

### Security

Never let test profile configuration accidentally leak real credentials into a test properties file committed to source control.

---

## 13. Best Practices

- Follow the application-profile.yml naming convention consistently
- Use Profile annotations to swap out real external integrations during testing
- Standardize which profile is active across local development and CI
- Never commit real credentials into any profile specific properties file
- Keep a default fallback bean available for profiles that need no special override

### Key Takeaway

1. Test profiles activate a named Spring profile specifically for testing
2. ActiveProfiles on a test class controls exactly which profiles load
3. application-profile.yml files hold configuration specific to each profile
4. Profile annotated beans let different implementations exist for testing versus production

