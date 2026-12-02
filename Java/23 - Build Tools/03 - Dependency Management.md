# Dependency Management

*Java › Build Tools*

Source: https://algorithmxlr8.io/languages/java/module-23-build-tools/dependency-management

Maven Basics showed the dependencies section of a pom.xml as a short list of coordinates, and left the resolution behind it for this topic. That resolution process is where most of the genuinely confusing problems in a Java build actually come from, not the pom.xml syntax itself.  
This topic covers what a dependency really is, where it physically comes from, how one dependency can silently pull in others, and the version conflicts, and fixes, that follow from that.

---

## 1. What a Dependency Actually Is

A **dependency** is a compiled jar file, published once to a shared repository, and identified unambiguously by the same three coordinates covered in Maven Basics: groupId, artifactId, and version. Declaring a dependency in pom.xml is not downloading anything yourself, it is telling Maven exactly which published jar your project needs, and letting Maven fetch it.

![A dependency is a jar published to a shared repository and identified by coordinates, not a file you find and paste into your project by hand](images/dependency-management/1784370116359-710134852.png)

*This single idea, a shared, versioned, coordinate addressed jar, is what every build tool in the Java ecosystem is built around.*

> **This is genuinely how libraries are consumed in practice**
>
> Nobody writing real Java code downloads a .jar file from a website and copies it into a lib folder anymore. Every widely used Java library, from testing frameworks to entire web frameworks, is consumed by declaring its coordinates and letting Maven or Gradle resolve it.

---

## 2. Maven Central: The Standard Public Repository

**Maven Central** is the default, standard public repository almost every Java project resolves dependencies from. It hosts the published jars, source code, and metadata for the enormous majority of open source Java libraries, each one addressable purely by its coordinates.  
When Maven encounters a dependency it does not already have, Maven Central is the first place it looks, with no configuration required for a typical project.

![A project declares a dependency by coordinates, Maven Central is the standard public repository holding the actual jar that matches those coordinates](images/dependency-management/1784370119127-885387377.png)

*Every dependency you have ever added to a Java project almost certainly came through Maven Central, even when using Gradle instead of Maven itself.*

> **Maven Central is not Maven specific, despite the name**
>
> Gradle resolves from Maven Central just as readily, using the exact same repository and the exact same groupId, artifactId, version coordinate system. The name reflects where the format and repository originated, not which build tool is allowed to use it.

---

## 3. Transitive Dependencies

A **transitive dependency** is a dependency of a dependency: a jar your project never declared directly, pulled in automatically because something you did declare needs it. Real libraries are built on other libraries constantly, so declaring even one dependency in your pom.xml can quietly add many more jars to your project.

![order-service never declares jackson-databind directly, yet two different copies of it arrive transitively, one through spring-boot-starter-web and one through aws-java-sdk-s3](images/dependency-management/1784370121889-904910289.png)

*Neither jackson-databind dependency was written by hand in pom.xml, both arrived because something else your project actually declared needed it.*

This is genuinely convenient. Declaring a single dependency like **spring-boot-starter-web** brings in dozens of supporting libraries automatically, sparing you from declaring each one individually. The same convenience is exactly what creates the problem covered next.

---

## 4. Dependency Hell: A Real Version Conflict Example

The pom.xml below declares two direct dependencies, a web framework and an AWS SDK client, both entirely reasonable to want in the same real application.

```xml
<dependencies>
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-web</artifactId>
        <version>3.2.4</version>
    </dependency>
    <dependency>
        <groupId>com.amazonaws</groupId>
        <artifactId>aws-java-sdk-s3</artifactId>
        <version>1.12.671</version>
    </dependency>
</dependencies>
```

Neither declaration mentions **jackson-databind** at all, yet both pull it in transitively, at two genuinely different versions: spring-boot-starter-web 3.2.4 depends on jackson-databind 2.15.2, while aws-java-sdk-s3 1.12.671, an older library, depends on the far older jackson-databind 2.6.7. This exact scenario, an older AWS SDK v1 dependency bundling a very old jackson-databind alongside a modern Spring Boot application, is a real, commonly hit case of what developers call **dependency hell**.

![When two dependencies request different versions of the same transitive jar at the same depth, Maven resolves the conflict silently and picks exactly one version](images/dependency-management/1784370124959-332322754.png)

*The build succeeds either way, the danger is entirely in which version quietly gets chosen and whether your code actually needs the other one.*

```bash
mvn dependency:tree

com.algorithmxlr8:order-service:jar:1.0.0
+- org.springframework.boot:spring-boot-starter-web:jar:3.2.4:compile
|  \- com.fasterxml.jackson.core:jackson-databind:jar:2.15.2:compile
\- com.amazonaws:aws-java-sdk-s3:jar:1.12.671:compile
   \- (com.fasterxml.jackson.core:jackson-databind:jar:2.6.7:compile - omitted for conflict with 2.15.2)
```

> **This conflict is real and well documented, not a hypothetical**
>
> AWS SDK for Java v1 bundling an old jackson-databind version alongside modern web frameworks is a frequently reported real world issue. It is a genuinely useful example precisely because it still shows up in real dependency trees today.

---

## 5. Conflict Resolution: Nearest Wins in Maven

Maven resolves a conflict like the one above using a rule called **nearest wins**: whichever version sits at the shallowest depth in the dependency tree, counting from your own project, is the one Maven selects. If two versions sit at exactly the same depth, the one declared first in pom.xml wins the tie.  
In the example above, both jackson-databind versions arrive at the same depth, two levels down, so the outcome depends on declaration order rather than on which version is actually correct for your code.

| Rule | What it means |
|---|---|
| Nearest declared wins | The version at the shallowest depth from your own project is selected |
| Equal depth: declaration order wins | If two versions sit at the same depth, whichever dependency is declared first in pom.xml wins |
| A direct dependency always wins over any transitive one | Declaring a dependency yourself puts it at depth one, which beats any deeper transitive copy |

That last rule is also the practical fix. Declaring jackson-databind directly, at the version your code actually needs, forces it to depth one, which now unambiguously beats both transitive copies at depth two.

```xml
<dependencies>
    <dependency>
        <groupId>com.fasterxml.jackson.core</groupId>
        <artifactId>jackson-databind</artifactId>
        <version>2.15.2</version>
    </dependency>
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-web</artifactId>
        <version>3.2.4</version>
    </dependency>
    <dependency>
        <groupId>com.amazonaws</groupId>
        <artifactId>aws-java-sdk-s3</artifactId>
        <version>1.12.671</version>
    </dependency>
</dependencies>
```

![Declaring jackson-databind directly at depth one wins over both transitive copies arriving at depth two, resolving the conflict deterministically instead of by declaration order](images/dependency-management/1784370127849-355425347.png)

*This is the single most common real fix for a transitive version conflict, pin the version yourself and let nearest wins do the rest.*

> **Gradle resolves the same kind of conflict differently**
>
> Gradle's default strategy for a version conflict is not nearest wins, it selects the highest version requested among the conflicting dependencies by default. Both approaches exist specifically to make an otherwise silent conflict resolve to one predictable, well defined answer.

---

## 6. Excluding a Transitive Dependency

Pinning a version yourself works well when your code can run on the newer version. Sometimes the cleaner fix is the opposite: telling Maven to never pull in a specific transitive dependency from a specific parent at all, using an **exclusion**.

```xml
<dependency>
    <groupId>com.amazonaws</groupId>
    <artifactId>aws-java-sdk-s3</artifactId>
    <version>1.12.671</version>
    <exclusions>
        <exclusion>
            <groupId>com.fasterxml.jackson.core</groupId>
            <artifactId>jackson-databind</artifactId>
        </exclusion>
    </exclusions>
</dependency>
```

This tells Maven that aws-java-sdk-s3 should be resolved without its own jackson-databind entirely, leaving only the one already coming from spring-boot-starter-web. Exclusions are declared per dependency, so the exact same jackson-databind coming through spring-boot-starter-web elsewhere is entirely unaffected.

> **mvn dependency:tree is the essential diagnostic step**
>
> Before fixing a version conflict, run mvn dependency:tree and actually read it, exactly like the output shown above. It shows every transitive dependency, its depth, and which version conflicts were resolved, before you guess at a fix.

---

## 7. The Local .m2 Repository Cache

Every jar Maven ever downloads, whether a direct or a transitive dependency, is stored once in a **local repository cache** on your machine, by default at **~/.m2/repository**. The folder structure mirrors the coordinates exactly: groupId segments become nested folders, then the artifactId, then the version.

```bash
~/.m2/repository/com/fasterxml/jackson/core/jackson-databind/2.15.2/jackson-databind-2.15.2.jar
```

![The first build that needs a dependency downloads it into the local .m2 cache; every later build, even in a completely different project, reuses that same cached copy instead of downloading it again](images/dependency-management/1784370130311-661353666.png)

*This is why a second project on the same laptop that happens to need the same dependency version builds noticeably faster, and works fine with no network connection at all.*

| Coordinate | Becomes | Example |
|---|---|---|
| groupId | Nested folders, dots become slashes | com/fasterxml/jackson/core |
| artifactId | One folder inside that path | jackson-databind |
| version | One folder inside the artifactId folder | 2.15.2 |

> **A corrupted cache entry can look like a network problem**
>
> If a download was interrupted, ~/.m2/repository can end up with a partial or broken jar for one specific version. Deleting just that one version's folder and re-running the build forces a clean re-download, a common real fix for a build that fails with a confusing artifact error despite a working internet connection.

---

## 8. Key Takeaways

- A **dependency** is a jar published once to a shared repository and pulled in by coordinates, never something downloaded and pasted in by hand.
- **Maven Central** is the standard public repository almost every Java dependency, Maven or Gradle project alike, ultimately resolves from.
- A **transitive dependency** is a dependency of a dependency, and it is entirely possible for two different transitive dependencies to request two different versions of the very same jar.
- Maven resolves a conflict using **nearest wins**: the shallowest declared depth wins, with declaration order breaking ties at equal depth, and a direct declaration always beating a transitive one.
- An **exclusion** removes one specific transitive dependency from one specific parent, an alternative fix to simply pinning a version yourself.
- Every downloaded jar is cached once in the local **~/.m2/repository** folder, so later builds, even in other projects, reuse it instead of downloading it again.
