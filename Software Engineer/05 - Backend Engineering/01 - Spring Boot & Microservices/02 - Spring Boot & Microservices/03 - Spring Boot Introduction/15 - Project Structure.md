# Project Structure

*Spring Boot & Microservices › Spring Boot Introduction*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-3-spring-boot-introduction/spring-boot-microservices-a-to-z-project-structure

*Spring Initializr covered how a project gets generated in the first place without ever explaining what the folders inside that download mean. This topic covers the standard layout every generated project follows and how to organize it well as it grows.*

![The standard Maven layout with src main java src main resources src test java and target or build](../images/spring-boot-microservices-a-to-z-project-structure/1787201966024-424288414.png)

---

## 1. What is Project Structure?

Project Structure refers to the standard folder layout a Spring Boot project follows separating source code configuration and tests into their own clearly defined locations.

This standard layout is exactly what Spring Initializr generates automatically and what every build tool already expects by convention without any extra configuration.

A growing orders service outgrowing a simple package by layer structure and getting reorganized into package by feature groups is a realistic picture of this topic in practice.

Nothing about the individual classes themselves needed to change during that reorganization only where each one physically lived inside the project.

> 💡 **Definition**
> 
> Project Structure refers to the standard folder layout a Spring Boot project follows separating source code configuration and tests into their own clearly defined locations.

---

## 2. Why Do We Need a Standard Structure?

A consistent predictable folder layout lets any developer navigate a completely unfamiliar Spring Boot project within seconds.

This predictability becomes especially valuable the moment a developer needs to quickly understand an open source project they have never seen before.

### 2.1 What a Standard Structure Makes Possible

- Navigating an unfamiliar project quickly since every Spring Boot project follows the same layout
- Letting a build tool locate source code and resources without any extra configuration
- Keeping tests cleanly separated from the production code they verify
- Scaling a growing codebase through a deliberate package organization strategy

### 2.2 What Would Be Lost Without It

Without a standard structure every project would need its own custom build configuration just to tell the build tool where to find source code and resources.

| Without Standard Structure | With Standard Structure |
|---|---|
| Every project needs custom build configuration for file locations | A build tool finds everything through convention alone |
| Navigating a new project takes real time to understand | Any developer already knows where to look immediately |
| Tests and production code risk mixing together | Tests stay cleanly separated in their own dedicated location |

---

## 3. Analogy - Understand It in Simple Terms

> 💡 **Analogy: A Kitchen With Labeled Drawers Kept Strictly Separate By Purpose**
> 
> A well organized kitchen never mixes raw ingredients cooking tools and written recipes into one giant drawer. The pantry holds every ingredient the utensil drawer holds every tool and a recipe binder holds every written recipe each one clearly labeled and kept strictly separate from the others. A Spring Boot project's standard structure follows this exact same labeled drawer discipline. Source code lives in src main java configuration and static assets live in src main resources and tests live in src test java each one playing the role of one clearly labeled kitchen drawer kept separate from the rest.

![A pantry holding ingredients a utensil drawer holding tools and a recipe binder holding written recipes each drawer having one clear labeled purpose mirroring src main java src main resources and src test java](../images/spring-boot-microservices-a-to-z-project-structure/1787201966263-255325376.png)

---

## 4. Core Concepts

A handful of rules explain exactly what each standard folder is responsible for.

### 4.1 src main java Holds All Production Source Code

Every class that becomes part of the running application including controllers services and repositories lives inside this exact folder.

### 4.2 src main resources Holds Config Static And Templates

Application properties or yml files live directly here while static holds public web assets and templates holds server rendered view files.

### 4.3 src test java Mirrors The Main Package Structure

Test classes live in a package structure that mirrors src main java letting a test sit right alongside the exact class it verifies.

### 4.4 target Or build Is Generated Output Never Committed

Compiled classes and the final packaged jar land inside target for Maven or build for Gradle a folder that should never be committed to version control.

### 4.5 A gitignore File Keeps Generated Output Out

A generated project already includes a gitignore file listing target or build by default keeping that generated output from ever being committed accidentally.

![src main java holding all production source code src main resources holding config static and templates src test java mirroring the main package structure and target or build being generated output never committed](../images/spring-boot-microservices-a-to-z-project-structure/1787201966405-169597271.png)

---

## 5. How It Works

A short sequence explains exactly how a build tool uses this standard layout without any extra configuration.

1. The build tool reads this layout automatically through convention
2. It compiles every class found inside src main java
3. It copies everything inside src main resources directly onto the classpath
4. It compiles and runs src test java separately before packaging the final jar

![The build tool reading this layout by convention compiling src main java copying src main resources onto the classpath compiling and running src test java separately and packaging everything into the final jar](../images/spring-boot-microservices-a-to-z-project-structure/1787201966459-47320652.png)

---

## 6. Architecture & Components

A typical generated project shows exactly how these folders look once populated with real code.

**text**

```text
orders-service/ src/main/java/com/company/orders/ OrdersServiceApplication.java controller/OrderController.java service/OrderService.java repository/OrderRepository.java src/main/resources/ application.yml static/ templates/ src/test/java/com/company/orders/ OrdersServiceApplicationTests.java
```

Every file here sits exactly where the build tool already expects it to be without a single line of custom configuration needed to locate any of them.

**text**

```text
target/ classes/ orders-service-0.0.1-SNAPSHOT.jar
```

This exact folder appears only after running a build and should never be committed since it can always be regenerated from the source files above it.

---

## 7. Setup & Configuration

Placing a static asset and a server rendered template shows exactly why resources gets split into these two distinct sub folders.

**text**

```text
src/main/resources/static/logo.png
src/main/resources/templates/home.html
```

A file inside static gets served directly to a browser exactly as is while a file inside templates gets processed by a view engine before ever reaching a browser.

Mixing up these two folders is a surprisingly common mistake that usually surfaces as a broken image or an unprocessed template showing raw markup.

This separation stays worth maintaining even for a project that serves very few static assets since the convention itself costs nothing to follow.

---

## 8. Basic Implementation

A test class mirroring its production counterpart's package shows exactly how src test java stays organized.

**java**

```java
package com.company.orders.service; class OrderServiceTest {
}
```

Placing this test inside the exact same package as OrderService itself even though it lives under a separate test source folder keeps the two closely associated.

An IDE can usually jump directly between a class and its matching test thanks entirely to this consistent mirrored package structure.

This consistency pays for itself the very first time a teammate needs to quickly locate the test for a specific class.

---

## 9. Advanced Concepts

One real structural choice becomes increasingly important as a project grows well beyond its initial size.

### 9.1 Package By Layer Groups Every Controller Together

A package by layer structure keeps every controller in one package every service in another and every repository in a third regardless of which feature each one belongs to.

![Package by layer grouping all controllers together across every feature compared to package by feature grouping each feature's controller service and repository together](../images/spring-boot-microservices-a-to-z-project-structure/1787201966541-336122089.png)

### 9.2 Package By Feature Groups Related Classes Together

A package by feature structure instead groups a feature's controller service and repository together inside one shared package making that feature easier to find and reason about as a whole.

This grouping becomes especially valuable once a project grows past a dozen or so distinct features each with its own controller service and repository.

This kind of restructuring is usually easiest to do gradually one feature at a time rather than attempting the entire codebase all at once.

This starting point works well for a small project since there is rarely enough complexity yet to justify a more elaborate structure.

---

## 10. Practical / Real-World Usage

Real projects reach for a deliberate structure decision the moment a codebase grows beyond a handful of simple features.

- A small project starting with the simpler package by layer structure
- A growing project restructuring into package by feature once navigation becomes difficult
- Keeping static assets and templates cleanly separated inside resources
- Mirroring test package structure consistently against the main source tree

![A growing orders service outgrowing package by layer and getting restructured into package by feature](../images/spring-boot-microservices-a-to-z-project-structure/1787201966596-377146748.png)

---

## 11. Error Handling & Troubleshooting

Problems tied to project structure usually trace back to a file sitting in the wrong standard location.

| Symptom | What It Usually Means |
|---|---|
| A class never gets compiled or discovered | It was placed outside the src main java folder entirely |
| A static asset returns a not found error in the browser | It was placed inside templates instead of static or vice versa |
| A committed target or build folder bloats the repository | That generated folder was never added to the ignore file |
| A test class cannot find the class it is meant to test | Its package does not mirror the corresponding main package |

Removing that folder from version control and adding it to the ignore file afterward resolves this bloat permanently.

> **Debugging Tip**
> 
> A static asset returning a not found error in the browser almost always means it was placed inside templates instead of static or the reverse of that exact mistake.

---

## 12. Testing Performance & Security

### 12.1 Testing

Keeping src test java structured as a mirror of src main java makes it immediately obvious which class a given test is meant to verify.

This obvious mapping saves real time during a code review since a reviewer never has to hunt for the corresponding test file.

### 12.2 Performance

This standard structure adds no runtime performance cost at all since it only affects how source files get organized before compilation.

This holds true regardless of whether a project follows package by layer or package by feature since both compile down to the exact same bytecode.

### 12.3 Security

A credential accidentally placed inside a static file gets served directly to any visitor so resources needs the same careful review as any other configuration location.

A quick scan through the static folder before a release is a simple habit that catches this exact mistake before it ever reaches production.

---

## 13. Best Practices

- Keep every production class inside src main java without exception
- Split static assets and server rendered templates into their correct dedicated folders
- Mirror test package structure consistently against the main source tree
- Add target or build to the ignore file immediately after generating a project
- Reconsider package by layer versus package by feature once a project grows significantly

### Key Takeaway

1. src main java src main resources and src test java each have one clear standard purpose
2. A build tool locates everything through this convention without any extra configuration
3. static and templates inside resources serve truly different purposes
4. Package by layer and package by feature are two real structural choices worth weighing deliberately

