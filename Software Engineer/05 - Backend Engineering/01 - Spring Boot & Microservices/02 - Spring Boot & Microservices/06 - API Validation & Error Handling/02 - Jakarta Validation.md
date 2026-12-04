# Jakarta Validation

*Spring Boot & Microservices › API Validation & Error Handling*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-6-api-validation-error-handling/spring-boot-microservices-a-to-z-jakarta-validation

*Jakarta Validation is the current name and namespace for the Bean Validation specification. It is the result of the Java EE to Jakarta EE rename that changed every javax package to jakarta.*

![Jakarta Validation as javax.validation renamed to jakarta.validation](../images/spring-boot-microservices-a-to-z-jakarta-validation/1787222214935-943263364.png)

---

## 1. What is Jakarta Validation?

Jakarta Validation is the same Bean Validation specification developers have used for years. It is now published under the jakarta.validation package namespace instead of the older javax.validation namespace.

The rename happened when Java EE moved to the Eclipse Foundation and became Jakarta EE. Oracle would not allow the javax trademark to continue under community governance so every javax package across the specification was renamed to jakarta.

For Spring Boot developers this matters directly. Spring Boot 3 and later require jakarta.validation while Spring Boot 2 used javax.validation making this a concrete migration concern and not just a naming detail.

> 💡 **Definition**
> 
> Jakarta Validation is the Bean Validation specification under its current jakarta.validation namespace. It is required by Spring Boot 3 and later.

---

## 2. Why Jakarta Validation Matters

Understanding this rename is essential for anyone maintaining or upgrading a Spring Boot application. The wrong import silently fails to compile or worse fails silently at runtime.

### What understanding Jakarta Validation gives you

- Correct imports when working with Spring Boot 3 and later
- Awareness of what breaks when upgrading from Spring Boot 2
- Clarity on which validation library dependency version to use
- Confidence reading library documentation across both namespaces
- Fewer confusing compile errors from mismatched dependency versions

---

## 3. Analogy: The Renamed Street

Think of Jakarta Validation like a street that got renamed by the city. The neighborhood the buildings and the community stayed the same. Only the name on the street sign and the address you write on an envelope changed.

> 💡 **Analogy**
> 
> The Bean Validation specification itself did not fundamentally change. Only its name and package changed just like a renamed street is still the same street underneath.

![Jakarta Validation analogy as a renamed street in the same neighborhood](../images/spring-boot-microservices-a-to-z-jakarta-validation/1787222215667-67210444.png)

---

## 4. Core Concepts

A few facts anchor how Jakarta Validation fits into the Spring Boot ecosystem.

- jakarta.validation.constraints holds annotations like NotNull and Size
- Spring Boot 3 and later require jakarta.validation and not javax.validation
- Migration from javax mostly means updating import statements
- Hibernate Validator still implements the specification underneath

![Jakarta Validation core facts jakarta constraints Spring Boot 3 requirement migration](../images/spring-boot-microservices-a-to-z-jakarta-validation/1787222216467-430472321.png)

---

## 5. How It Works

When the validation starter is added to a Spring Boot 3 project it pulls in a version of Hibernate Validator that implements the jakarta.validation specification.

Every constraint annotation you write is imported from jakarta.validation.constraints. The rest of the validation flow triggering through @Valid and collecting ConstraintViolations works exactly as it did under javax.validation.

![Dependency on classpath using jakarta namespace with annotations imported accordingly](../images/spring-boot-microservices-a-to-z-jakarta-validation/1787222217135-765581338.png)

---

## 6. Architecture & Components

The underlying architecture of Bean Validation did not change with the rename. Only the package names across the specification and its implementations changed.

- jakarta.validation.constraints is the annotation package
- jakarta.validation.Validator is the interface for triggering validation
- Hibernate Validator is still the default implementation in Spring Boot
- spring-boot-starter-validation brings the correct namespace version

---

## 7. Setup & Configuration

The starter dependency is identical in name. Spring Boot resolves the correct jakarta based version automatically based on the Spring Boot version in use.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

---

## 8. Basic Implementation

The only visible difference in code is the import statement. Everything else about writing constraints stays the same.

**java**

```java
// Spring Boot 3 and later
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Email; public class UserDTO { @NotBlank private String name; @Email private String email;
}
```

---

## 9. Advanced Concepts

Third party libraries that have not yet migrated to jakarta can cause conflicts when mixed with a jakarta based Spring Boot 3 project. A library expecting javax.validation types will not recognize jakarta.validation ones.

Automated migration tools such as the OpenRewrite jakarta migration recipe can rewrite an entire codebase's javax imports to jakarta automatically. This is far faster than manual find and replace across a large project.

![Mixed classpath with javax validation and jakarta validation causing a conflict](../images/spring-boot-microservices-a-to-z-jakarta-validation/1787222217820-392651294.png)

---

## 10. Practical / Real-World Usage

Upgrading an existing Spring Boot 2 application to Spring Boot 3 is the most common real world scenario where this matters. Every javax.validation import across the codebase must become jakarta.validation.

![Spring Boot 2 app upgraded to Boot 3 with imports switched to jakarta](../images/spring-boot-microservices-a-to-z-jakarta-validation/1787222218547-85100615.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Import cannot be resolved after upgrade | Old javax.validation import left in place | Update the import to jakarta.validation.constraints |
| ClassNotFoundException for a validation class | Mixed javax and jakarta versions on the classpath | Ensure all validation related dependencies target jakarta |
| Third party library validation not recognized | Library still uses javax.validation internally | Check for a jakarta compatible version of that library |
| Large codebase migration feels overwhelming | Manual find and replace across many files | Use an automated migration tool like OpenRewrite |

> **Note**
> 
> When upgrading to Spring Boot 3 search the entire codebase for javax.validation imports specifically. They are easy to miss in files that otherwise compile fine.

---

## 12. Testing, Performance & Security

### Testing

After a namespace migration rerun the full validation test suite to confirm every constraint still triggers correctly under the new jakarta imports.

### Performance

The namespace rename has no performance implications. The underlying validation engine and its behavior are unchanged.

### Security

A partially migrated codebase with mixed javax and jakarta validation can silently skip validation on some classes. Review carefully rather than assuming a mixed migration is safe.

---

## 13. Best Practices

- Use jakarta.validation for any Spring Boot 3 or later project
- Search for and eliminate any leftover javax.validation imports
- Verify third party libraries are jakarta compatible before upgrading
- Use an automated migration tool for large codebases
- Run the full test suite after any namespace migration

### Key Takeaway

1. Jakarta Validation is Bean Validation renamed from javax to jakarta
2. Spring Boot 3 and later require the jakarta.validation namespace
3. The specification's behavior is unchanged and only the package name differs
4. Migration mainly means updating imports and checking library compatibility

