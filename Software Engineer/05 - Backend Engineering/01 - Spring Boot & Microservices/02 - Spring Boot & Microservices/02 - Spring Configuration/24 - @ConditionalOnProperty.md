# @ConditionalOnProperty

*Spring Boot & Microservices › Spring Configuration*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-2-spring-configuration/spring-boot-microservices-a-to-z-conditionalonproperty

*Conditional and its full attribute set showed how a custom Condition class can check absolutely anything. ConditionalOnProperty is Spring Boot's ready made shortcut for the single most common check of all reading one configuration property directly.*

![ConditionalOnProperty with name feature.reporting.enabled and havingValue true checking that specific property's value before the bean registers](../images/spring-boot-microservices-a-to-z-conditionalonproperty/1787199212943-950597239.png)

---

## 1. What is @ConditionalOnProperty?

ConditionalOnProperty is a ready made conditional annotation that registers a bean only when a named configuration property resolves to an expected value.

Instead of writing a custom Condition class just to check one property this single annotation reads that property directly through its own attributes.

A bean guarded by ConditionalOnProperty checking feature dot reporting dot enabled against the value true is a realistic picture of this annotation used well.

Nothing about this bean's own code needs to know it is even guarded this way since the annotation handles the entire check on its own.

> 💡 **Definition**
> 
> ConditionalOnProperty is a ready made conditional annotation that registers a bean only when a named configuration property resolves to an expected value.

---

## 2. Why Do We Need It?

Checking one property to decide whether a bean should exist is such a common need that writing a custom Condition class for it every time would be wasteful.

This convenience is exactly why nearly every Spring Boot starter relies on this same annotation somewhere in its own autoconfiguration.

This exact pattern is why disabling an unwanted starter often only needs one line in application dot yml rather than any code change.

### 2.1 What @ConditionalOnProperty Makes Possible

- Toggling an entire bean on or off through a single configuration property
- Letting an operator disable a feature without touching any code at all
- Avoiding a custom Condition class for the single most common kind of check
- Choosing a sensible default behaviour for when the property was never set

### 2.2 What Would Be Lost Without It

Without this ready made annotation every property based toggle would need its own small custom Condition class repeating nearly identical logic each time.

| Without @ConditionalOnProperty | With @ConditionalOnProperty |
|---|---|
| A custom Condition class is needed for every property toggle | One annotation attribute directly names the property to check |
| Handling a missing property needs manual logic each time | matchIfMissing declares that behaviour directly on the annotation |
| Comparing against an expected value needs custom code | havingValue declares the expected value directly |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Circuit Breaker Checked By Name And Position**
> 
> An electrician troubleshooting a house never rewires the whole panel just to check one room. They find the breaker labeled for that specific room and confirm whether it sits in the on position before assuming power should be flowing there. If that breaker was never installed at all the electrician falls back on a sensible default assumption about that room. ConditionalOnProperty checks a bean's power supply the exact same way. It finds the property named for that specific bean and confirms whether its value matches the expected position before letting that bean register with matchIfMissing covering the case where the breaker was never installed in the first place.

![An electrician finding the breaker labeled kitchen and checking whether it is switched to on with power flowing to the kitchen only when it is mirroring ConditionalOnProperty checking a named property's value](../images/spring-boot-microservices-a-to-z-conditionalonproperty/1787199213385-522288798.png)

---

## 4. Core Concepts

A handful of attributes explain exactly how this annotation controls a bean's registration.

### 4.1 name Or value Names The Property Key

Either the name attribute or the value attribute names exactly which configuration key this annotation should check.

### 4.2 havingValue Sets The Exact Expected Value

The havingValue attribute names the exact string the property must resolve to for the check to pass rather than accepting any non empty value.

### 4.3 matchIfMissing Decides The Outcome When Absent

Setting matchIfMissing to true registers the bean even when the property was never configured at all rather than treating a missing property as a failure.

### 4.4 prefix Combines With name To Build The Full Key

An optional prefix attribute gets combined with name letting several related properties share one common prefix without repeating it on every annotation.

### 4.5 An Array Of Names Requires Every One To Match

Passing more than one property name to this same annotation requires every single one of them to satisfy the check before the bean registers.

An entire module gated this way never even gets instantiated when disabled saving both memory and startup time for that unused code path.

![name or value naming the property key havingValue setting the exact expected value matchIfMissing deciding the outcome when absent and prefix combining with name to build the full key](../images/spring-boot-microservices-a-to-z-conditionalonproperty/1787199213472-551617024.png)

---

## 5. How It Works

A short sequence explains exactly how the container evaluates this annotation.

1. The container reads the named property through Environment
2. It checks whether that property is present at all
3. A missing property falls back to whatever matchIfMissing declares
4. A present property gets compared against havingValue to decide the final outcome

![The container reading the named property checking whether it is present falling back to matchIfMissing when absent and comparing against havingValue when present to decide the outcome](../images/spring-boot-microservices-a-to-z-conditionalonproperty/1787199213555-52584889.png)

---

## 6. Architecture & Components

A small bean guarded by this annotation shows the pattern in its simplest realistic form.

**java**

```java
@Bean
@ConditionalOnProperty(name = "feature.reporting.enabled", havingValue = "true")
public ReportingService reportingService() { return new ReportingService();
}
```

This bean only registers when feature dot reporting dot enabled resolves to the literal string true anywhere in the property source stack.

**bash**

```bash
java -Dfeature.reporting.enabled=true -jar orders-service.jar
```

Passing this same key through a system property instead of a file works exactly the same way since ConditionalOnProperty reads through Environment.

---

## 7. Setup & Configuration

Setting the matching property in application dot yml is all that is needed to enable this bean.

**yaml**

```yaml
feature: reporting: enabled: true
```

Changing this single value to false or removing it entirely flips whether reportingService registers without touching a single line of Java code.

This flexibility is exactly what lets an operator toggle a feature during an incident without waiting on a new deployment.

This kind of temporary toggle is especially useful during an active incident when a team needs extra detail without redeploying anything.

---

## 8. Basic Implementation

Setting matchIfMissing to true shows a bean that stays enabled by default unless someone explicitly turns it off.

**java**

```java
@Bean
@ConditionalOnProperty(name = "feature.audit-logging.enabled", havingValue = "true", matchIfMissing = true)
public AuditLogger auditLogger() { return new AuditLogger();
}
```

This bean registers automatically even if nobody ever configures the property at all since matchIfMissing treats an absent key as a passing check.

Choosing this default carefully matters most for a feature that should stay safe and enabled unless someone deliberately opts out.

---

## 9. Advanced Concepts

Two details commonly trip up a developer relying on this annotation for the first time.

### 9.1 No havingValue Only Checks For The Literal String true

Leaving havingValue unset still only matches the exact string true meaning any other non empty value such as yes or enabled will not pass the check.

![No havingValue specified only checking for the literal string true compared to matchIfMissing defaulting to false meaning a missing property means the bean does not register](../images/spring-boot-microservices-a-to-z-conditionalonproperty/1787199213644-750551015.png)

### 9.2 matchIfMissing Defaults To False

Without explicitly setting matchIfMissing to true a completely unconfigured property means the bean simply never registers which surprises a developer expecting it to default to enabled.

Reading the annotation's attributes carefully during a code review is a simple habit that catches this exact surprise before it reaches production.

A pair of beans each guarded by an opposite havingValue on the same property makes this kind of migration switch especially clean to express.

---

## 10. Practical / Real-World Usage

Real projects reach for this annotation constantly wherever a whole feature needs a simple on and off switch.

- A starter library letting an application fully disable its autoconfigured beans
- A feature flag controlling whether an entire optional module even loads
- An operator toggling verbose diagnostics on temporarily through one property
- A migration flag controlling whether a legacy bean or its replacement registers

![A starter library's autoconfiguration guarded by ConditionalOnProperty letting an application fully disable that starter by setting one property](../images/spring-boot-microservices-a-to-z-conditionalonproperty/1787199213732-818453206.png)

---

## 11. Error Handling & Troubleshooting

Problems with this annotation usually trace back to the havingValue default or a matchIfMissing surprise.

| Symptom | What It Usually Means |
|---|---|
| A bean never registers despite the property looking set | The property's actual value does not exactly match havingValue |
| A bean disappears the moment a property is removed | matchIfMissing was left at its default false value |
| A property set to yes or enabled does not enable the bean | havingValue only matches the literal string true by default |
| Two related properties behave inconsistently | One uses a shared prefix while the other was configured without it |

Double checking whether both properties share the exact same prefix usually resolves this kind of inconsistency quickly.

> **Debugging Tip**
> 
> A bean that never registers despite the property looking correctly set almost always means the resolved value does not exactly match the string configured in havingValue.

---

## 12. Testing Performance & Security

### 12.1 Testing

A test can set the exact property this annotation checks to flip a bean on or off deliberately for that specific test scenario.

This makes ConditionalOnProperty one of the easiest conditional annotations to test since setting one property is all a test needs to do.

### 12.2 Performance

Checking one property through this annotation costs no more than any other Environment lookup earlier in this module.

This cost stays negligible even across dozens of beans each guarded by their own ConditionalOnProperty check.

### 12.3 Security

A security relevant feature guarded by this annotation deserves careful review of its matchIfMissing setting since a wrong default could leave a feature enabled unintentionally.

Defaulting a sensitive feature to disabled through matchIfMissing false is almost always the safer choice unless a strong reason argues otherwise.

---

## 13. Best Practices

- Set havingValue explicitly rather than relying on its implicit true default
- Choose matchIfMissing deliberately rather than leaving its behaviour to chance
- Use a shared prefix for a family of related feature toggle properties
- Document exactly which property name a bean depends on for the next engineer
- Prefer this annotation over a custom Condition class for any simple property check

### Key Takeaway

1. ConditionalOnProperty registers a bean based on one named configuration property
2. havingValue names the exact expected value defaulting to the literal string true
3. matchIfMissing decides the outcome when the property was never configured at all
4. prefix combines with name letting related properties share one common root

