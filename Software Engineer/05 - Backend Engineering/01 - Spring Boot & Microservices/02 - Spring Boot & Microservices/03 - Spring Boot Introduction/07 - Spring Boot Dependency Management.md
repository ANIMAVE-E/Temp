# Spring Boot Dependency Management

*Spring Boot & Microservices › Spring Boot Introduction*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-3-spring-boot-introduction/spring-boot-microservices-a-to-z-spring-boot-dependency-management

*Spring Boot Parent covered where dependency version management comes from without covering how a developer works with it day to day. This topic goes hands on checking what is already managed overriding one specific version deliberately and doing the same thing in Gradle.*

![Checking what is already managed overriding one specific version property and Gradle using its own dependency management plugin as practical dependency management](../images/spring-boot-microservices-a-to-z-spring-boot-dependency-management/1787201467968-244551843.png)

---

## 1. What is Spring Boot Dependency Management in Practice?

Spring Boot Dependency Management in practice means knowing how to inspect which version a managed dependency resolved to and how to override just one of those versions deliberately when a real need arises.

Most versions inside Spring Boot's dependency management are exposed as overridable properties rather than being hardcoded letting a single property override change just one dependency's version.

A team needing a specific Jackson patch version for a security fix overriding only jackson dash bom dot version while every other managed dependency stays untouched is a realistic picture of this practice used well.

Nothing about the rest of the project's dependencies needed to change since the override touched exactly one property and nothing more.

> 💡 **Definition**
> 
> Spring Boot Dependency Management in practice means inspecting which version a managed dependency resolved to and overriding just one of those versions deliberately through an exposed property.

---

## 2. Why Do We Need to Manage Dependencies This Way?

Sometimes the version already managed by Spring Boot is not the exact version a project needs whether for a security patch or a specific new feature.

Waiting for the next Spring Boot release to pick up a needed fix is not always realistic when a security issue demands an immediate response.

This exact scenario is often the single most common reason a team reaches for a targeted override in the first place.

### 2.1 What This Practice Makes Possible

- Confirming exactly which version a dependency resolved to before assuming anything
- Overriding just one dependency version without disturbing everything else managed together
- Applying a security patch quickly without waiting for the next Spring Boot release
- Working with dependency management the same way whether a project uses Maven or Gradle

### 2.2 What Would Be Lost Without It

Without knowing how to inspect and override a specific version a developer would either accept whatever version ships by default or risk breaking every managed dependency by replacing the whole BOM.

| Without Practical Dependency Management | With Practical Dependency Management |
|---|---|
| A team waits for the next release for any version change | A team can override just one version immediately when needed |
| Confirming a resolved version means guessing or reading source | A single command reveals every resolved version directly |
| Maven and Gradle projects use entirely unrelated mental models | The same underlying BOM concept applies to both tools |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: Swapping One Ingredient In A Chef's Tested Recipe**
> 
> A chef's published recipe lists a specific flour a specific amount of yeast and a specific baking time all calibrated together through careful testing. A home cook can still swap in a different flour brand for one specific reason such as an allergy but doing so risks throwing off the balance the chef originally tested unless that substitution is made thoughtfully. Overriding one dependency version inside Spring Boot's managed set works exactly the same way. Every version inside that BOM was tested together as one coherent set so overriding just one of them for a genuine reason is possible but should be done carefully rather than casually.

![A chef's recipe with flour yeast and baking time calibrated together and swapping just the flour brand risking throwing off the whole balance mirroring the risk of overriding one managed dependency version](../images/spring-boot-microservices-a-to-z-spring-boot-dependency-management/1787201468296-984619822.png)

---

## 4. Core Concepts

A handful of rules explain exactly how to work with managed dependency versions in practice.

### 4.1 Most BOM Versions Are Exposed As Overridable Properties

Spring Boot's dependency management exposes most versions as a named property rather than hardcoding them letting a single property override change just one dependency.

### 4.2 dependency:tree Shows Every Resolved Version

Running the dependency tree command against a Maven project reveals exactly which version every dependency including every transitive one resolved to.

### 4.3 Gradle Uses io.spring.dependency-management

A Gradle project gains the exact same BOM style version management through this dedicated plugin or through Gradle's own native platform import mechanism.

### 4.4 Overriding One Version Can Break Sibling Compatibility

Since every managed version was tested together as one set overriding a single one without checking compatibility risks introducing a subtle conflict with a sibling dependency.

### 4.5 The BOM Source Itself Lists Every Property Name

Spring Boot publishes its dependency management BOM as a browsable file letting a developer confirm the exact property name before attempting any override.

Linking an override to the exact bug report it works around helps a future teammate understand why that override exists at all.

![Most BOM versions being exposed as overridable properties dependency tree showing every resolved version Gradle using io.spring.dependency-management and overriding one version potentially breaking sibling compatibility](../images/spring-boot-microservices-a-to-z-spring-boot-dependency-management/1787201468386-792505626.png)

---

## 5. How It Works

A short sequence explains exactly how a deliberate version override takes effect.

1. A developer finds the exact version property name inside Spring Boot's dependency management
2. That property gets overridden in the project's own build file
3. The build tool applies the override only to that one specific dependency
4. Every other managed dependency continues resolving from the original BOM unaffected

![A developer finding the version property name overriding just that one property the build tool applying it only to that dependency and everything else still resolving from the BOM](../images/spring-boot-microservices-a-to-z-spring-boot-dependency-management/1787201468446-828205334.png)

---

## 6. Architecture & Components

Inspecting resolved versions is the natural first step before overriding anything.

**bash**

```bash
mvn dependency:tree
```

Running this command against any Maven project immediately shows every dependency's actual resolved version confirming exactly what is already in place before changing anything.

**bash**

```bash
mvn dependency:tree -Dincludes=com.fasterxml.jackson.core
```

Filtering the tree output this way narrows the result down to exactly the one dependency family being investigated.

Keeping two internal systems aligned on the same dependency version avoids a subtle integration issue that a mismatch could otherwise introduce.

---

## 7. Setup & Configuration

Overriding one specific managed version needs only a single property declaration.

**xml**

```xml
<properties> <jackson-bom.version>2.16.1</jackson-bom.version>
</properties>
```

This single property override changes only the Jackson version while every other dependency managed by the parent's BOM continues resolving exactly as before.

Confirming the override took effect afterward through another dependency tree run is a good habit worth building.

---

## 8. Basic Implementation

A Gradle project achieves the exact same effect through its own dependency management plugin syntax.

**groovy**

```groovy
ext['jackson-bom.version'] = '2.16.1'
```

This single line inside a Gradle build file overrides that same Jackson version property exactly the way the Maven property override did a moment ago.

Both build tools ultimately express the exact same underlying idea just through their own respective syntax.

---

## 9. Advanced Concepts

Two details are worth understanding clearly before overriding any managed version in a real project.

### 9.1 Check Release Notes Before Overriding A Version

Reading the release notes of both the original managed version and the intended override version helps confirm the change will not silently break a sibling dependency.

![Overriding one version without checking release notes potentially introducing a subtle incompatibility since the BOM tests every version together as one coherent set](../images/spring-boot-microservices-a-to-z-spring-boot-dependency-management/1787201468505-331427370.png)

### 9.2 A BOM Tests Every Version As One Coherent Set

Every version inside Spring Boot's managed dependency set was verified to work together meaning a single override effectively steps outside that verified combination.

This does not mean an override is dangerous by default it simply means the safety net that verification provided no longer covers that one specific dependency.

This kind of early adoption should still go through the exact same careful review as any other override before landing in a shared codebase.

---

## 10. Practical / Real-World Usage

Real teams reach for a targeted version override for a handful of well justified reasons.

- Applying an urgent security patch before the next Spring Boot release ships
- Adopting a specific new feature from a slightly newer library version early
- Working around a confirmed bug in the currently managed version
- Matching a specific version another internal system already depends on

![A team needing a Jackson security patch overriding only jackson-bom.version with every other managed dependency staying untouched](../images/spring-boot-microservices-a-to-z-spring-boot-dependency-management/1787201468576-395185220.png)

---

## 11. Error Handling & Troubleshooting

Problems after overriding a managed version usually trace back to an unchecked compatibility assumption.

| Symptom | What It Usually Means |
|---|---|
| A method suddenly cannot be found at runtime | The overridden version removed or changed a method a sibling dependency expected |
| An override property has no effect at all | The property name does not exactly match what the BOM truly exposes |
| A dependency tree still shows the old version | The build was not fully refreshed after the override was added |
| Two overrides conflict with each other | Both overrides affect dependencies that depend on one another directly |

Reviewing whether the two overridden dependencies depend on one another directly usually explains why the conflict happened.

> **Debugging Tip**
> 
> An override property having no visible effect almost always means its exact name does not match what the BOM truly exposes so checking the BOM source is worth doing immediately.

---

## 12. Testing Performance & Security

### 12.1 Testing

Running the full test suite immediately after any version override is the fastest way to confirm nothing silently broke from that change.

A test suite catching a regression here saves significant time compared to discovering the same issue much later in production.

### 12.2 Performance

A targeted version override adds no build performance cost since it only changes which artifact gets resolved rather than how resolution itself works.

This holds true regardless of how many individual overrides a project ends up accumulating over time.

### 12.3 Security

A version override is one of the most direct tools available for applying an urgent security patch without waiting on an entire framework upgrade.

Removing that temporary override once a proper framework upgrade lands keeps a project from quietly drifting away from its tested baseline.

---

## 13. Best Practices

- Confirm a resolved version with dependency tree before assuming anything about it
- Override only the exact property needed rather than pinning unrelated versions
- Read release notes for both versions before committing to an override
- Run the full test suite immediately after any override to catch a regression early
- Remove a temporary override once the next Spring Boot release includes the needed version

### Key Takeaway

1. Most managed dependency versions are exposed as overridable properties
2. dependency tree reveals exactly which version every dependency resolved to
3. Gradle achieves the same version management through its own dedicated plugin
4. Overriding one version steps outside the tested combination so it deserves careful review

