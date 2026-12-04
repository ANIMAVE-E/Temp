# Spring Boot Parent

*Spring Boot & Microservices › Spring Boot Introduction*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-3-spring-boot-introduction/spring-boot-microservices-a-to-z-spring-boot-parent

*Spring Boot Starters explained how one dependency pulls in a curated bundle of libraries without ever explaining where those bundled versions come from. This topic covers the parent project every one of those starters quietly relies on for its version management and build defaults.*

![The parent tag pointing to spring-boot-starter-parent with a project inheriting dependency version management default plugin configuration and a default Java version](../images/spring-boot-microservices-a-to-z-spring-boot-parent/1787201402951-510695019.png)

---

## 1. What is Spring Boot Parent?

Spring Boot Parent is a Maven parent project a build inherits from gaining dependency version management default plugin configuration and a default Java version without configuring any of it manually.

Every starter's version compatibility already referenced in the previous topic ultimately traces back to this exact parent's dependency management section.

A fresh Maven project needing only three lines of parent configuration to gain a fully configured build including Java version and executable jar packaging is a realistic picture of this parent used well.

Nothing about that build file needed any further plugin configuration since the parent already supplied every sensible default a typical project needs.

> 💡 **Definition**
> 
> Spring Boot Parent is a Maven parent project a build inherits from gaining dependency version management default plugin configuration and a default Java version without configuring any of it manually.

---

## 2. Why Do We Need a Parent Project?

A build needs somewhere to hold every default a project would otherwise have to configure by hand in every single new project.

Centralizing these defaults in one place also makes upgrading an entire fleet of projects far simpler than editing each one individually.

### 2.1 What Spring Boot Parent Makes Possible

- Adding a starter dependency without ever specifying its version manually
- Building an executable jar without configuring the packaging plugin by hand
- Starting a new project with sensible compiler and encoding defaults already set
- Keeping every project across a team consistent by inheriting from the same source

### 2.2 What Would Be Lost Without It

Without a parent project every new build would need its own repeated dependency management block and its own repeated plugin configuration copied from project to project.

| Without Spring Boot Parent | With Spring Boot Parent |
|---|---|
| Every dependency version must be specified manually | Compatible versions are already managed through inheritance |
| Plugin configuration for building a jar must be written by hand | Sensible plugin defaults are already inherited |
| A new project starts from a blank build file | A new project starts already configured with sensible defaults |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Company Style Guide Every New Document Inherits From**
> 
> A company keeps one master style guide defining a default font default margins and the official letterhead every new document should use. An employee writing a new memo never redefines the font or redraws the letterhead by hand it simply inherits from that one shared style guide automatically the moment the document gets created. Spring Boot Parent plays this exact same style guide role for a Maven build. A new project never redefines its own dependency versions or plugin configuration by hand it simply inherits from this one shared parent the moment its build file points to it.

![A master style guide providing a default font default margins and company letterhead that every new document automatically inherits mirroring a project inheriting dependency versions and plugin configuration from Spring Boot Parent](../images/spring-boot-microservices-a-to-z-spring-boot-parent/1787201403179-480421075.png)

---

## 4. Core Concepts

A handful of rules explain exactly what a project gains by inheriting from this parent.

### 4.1 The Parent Tag Establishes Maven Inheritance

A project's build file declares this parent through a dedicated parent element naming the exact group artifact and version to inherit from.

### 4.2 dependencyManagement Lets A Child Omit Version Numbers

The parent's dependencyManagement section already lists a compatible version for every common dependency letting a child project add one without specifying its version at all.

### 4.3 Default Plugin Config Builds An Executable Jar

The parent already configures the plugin responsible for packaging a project into a single runnable jar including every dependency bundled inside it.

### 4.4 Resource Filtering Enables Placeholders In Properties

The parent enables resource filtering by default letting a build level property get substituted directly into application dot properties during packaging.

### 4.5 The Parent Also Sets Sensible Encoding Defaults

UTF dash 8 source and resource encoding come already configured through this parent removing a subtle source of cross platform build inconsistency.

This approach lets a large organization keep its own required parent while still gaining every Spring Boot version benefit.

![The parent tag establishing Maven inheritance dependencyManagement letting a child omit version numbers default plugin config building an executable jar and resource filtering enabling placeholders in properties](../images/spring-boot-microservices-a-to-z-spring-boot-parent/1787201403320-501936253.png)

---

## 5. How It Works

A short sequence explains exactly how a project ends up with every one of these inherited defaults.

1. Maven reads the parent coordinates declared in the child project's build file
2. It resolves and downloads that parent project
3. It merges the parent's dependency management and plugin configuration down into the child
4. The child project builds with every one of those inherited defaults already applied

![Maven reading the parent coordinates resolving the parent POM merging dependency management and plugin config down and the child project building with every inherited default applied](../images/spring-boot-microservices-a-to-z-spring-boot-parent/1787201403408-865562696.png)

---

## 6. Architecture & Components

A minimal build file shows exactly how little configuration is needed to inherit from this parent.

**xml**

```xml
<parent> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-parent</artifactId> <version>3.2.0</version>
</parent>
```

These three lines alone already establish every dependency version default and every plugin default this entire topic has covered so far.

**bash**

```bash
mvn help:effective-pom
```

Running this command reveals the full merged configuration Maven builds with including every default this parent quietly contributed.

---

## 7. Setup & Configuration

Adding a starter dependency underneath this parent shows exactly why no version number is needed.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-web</artifactId>
</dependency>
```

This dependency resolves to whatever version the inherited parent's dependency management already declared as compatible for this exact Spring Boot release.

Upgrading the parent version alone is often enough to move an entire project onto a newer compatible set of dependency versions at once.

Spring Initializr covered later in this module always wires this parent in automatically for a brand new project.

---

## 8. Basic Implementation

Overriding just one inherited property shows how a project can still adjust a single default without losing everything else the parent provides.

**xml**

```xml
<properties> <java.version>21</java.version>
</properties>
```

This one override changes only the target Java version while every other inherited default from the parent stays completely untouched.

This selective override pattern works equally well for nearly any other single property a project needs to adjust from its inherited default.

This kind of targeted override is far more common in practice than replacing the parent's defaults wholesale.

---

## 9. Advanced Concepts

One important limitation is worth understanding clearly before adopting this parent in every situation.

### 9.1 A Project With Its Own Corporate Parent Cannot Inherit From Two Parents

Maven only allows a project to declare a single parent so a company already using its own internal parent project cannot also inherit directly from Spring Boot Parent.

![A project already having its own corporate parent unable to inherit from two parents at once importing spring-boot-dependencies instead for the same BOM benefit without requiring parent inheritance](../images/spring-boot-microservices-a-to-z-spring-boot-parent/1787201403465-423065924.png)

### 9.2 Importing spring-boot-dependencies Solves This

Adding spring dash boot dash dependencies as an import scope entry inside dependencyManagement gives the exact same version management benefit without requiring actual parent inheritance.

**xml**

```xml
<dependencyManagement> <dependencies> <dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-dependencies</artifactId> <version>3.2.0</version> <type>pom</type> <scope>import</scope> </dependency> </dependencies>
</dependencyManagement>
```

This block achieves the same version management benefit as inheriting from the parent directly while still letting a project keep its own existing corporate parent.

Bumping this one version number across every project's build file becomes the single coordinated step behind a team wide upgrade.

---

## 10. Practical / Real-World Usage

Real projects rely on this parent as the very foundation nearly every Spring Boot build starts from.

- A brand new project generated through Spring Initializr already including this parent
- A team standardizing on one Spring Boot version across every project through this parent
- A company with its own corporate parent importing spring-boot-dependencies instead
- A project overriding just the Java version while keeping every other inherited default

![Three lines of parent configuration resulting in Java version jar packaging and dependency versions all already configured](../images/spring-boot-microservices-a-to-z-spring-boot-parent/1787201403520-608308335.png)

---

## 11. Error Handling & Troubleshooting

Problems tied to this parent usually trace back to a missing inheritance or a conflicting parent declaration.

| Symptom | What It Usually Means |
|---|---|
| A starter dependency fails to resolve a version | The project never inherits from Spring Boot Parent |
| A build error mentions more than one parent declared | The project tried inheriting from both a corporate parent and this one directly |
| A placeholder inside application.properties never gets replaced | Resource filtering was never enabled for that build |
| An unexpected Java version gets used during compilation | The java.version property was never explicitly overridden |

Checking the inherited default against what the project truly needs usually resolves this kind of mismatch quickly.

> **Debugging Tip**
> 
> A starter dependency failing to resolve a version almost always means the project never inherits from Spring Boot Parent or an equivalent imported dependency management entry.

---

## 12. Testing Performance & Security

### 12.1 Testing

This parent's inherited plugin configuration already wires the Surefire plugin correctly letting a test suite run with zero additional build setup.

A developer running a test suite for the very first time on a brand new project benefits directly from this quiet inherited configuration.

### 12.2 Performance

Inheriting from this parent adds no runtime performance cost at all since every one of its effects only applies during the build itself.

### 12.3 Security

Keeping this parent's version current is one of the simplest ways to receive dependency version updates including security relevant ones across an entire project at once.

A single parent version bump can quietly deliver several compatible dependency upgrades across an entire project all at once.

---

## 13. Best Practices

- Inherit from this parent directly whenever a project has no competing corporate parent
- Import spring-boot-dependencies instead whenever a corporate parent already exists
- Avoid manually pinning a dependency version already managed through this parent
- Override only the specific property a project truly needs to change
- Keep this parent's version aligned with the Spring Boot version the project targets

### Key Takeaway

1. Spring Boot Parent provides dependency version management default plugins and a default Java version
2. A project inherits all of this through a simple parent declaration in its build file
3. A project with its own corporate parent should import spring-boot-dependencies instead
4. Any single inherited default can still be overridden without losing every other one

