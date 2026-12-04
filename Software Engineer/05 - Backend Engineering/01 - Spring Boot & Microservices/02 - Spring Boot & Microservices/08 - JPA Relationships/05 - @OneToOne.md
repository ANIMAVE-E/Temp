# @OneToOne

*Spring Boot & Microservices › JPA Relationships*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-8-jpa-relationships/spring-boot-microservices-a-to-z-onetoone

*@OneToOne exposes several attributes controlling cascading fetch timing and whether the relationship is required.*

![One to one annotation attributes control behavior cascade fetch optional](../images/spring-boot-microservices-a-to-z-onetoone/1787575925752-568348853.png)

---

## 1. What is @OneToOne?

@OneToOne is the specific annotation that declares a one to one relationship between two entities.

Beyond simply marking the relationship it exposes attributes that fine tune exactly how it behaves.

Understanding those attributes matters just as much as understanding the relationship concept itself.

> 💡 **Definition**
> 
> @OneToOne is the annotation declaring a one to one relationship with attributes controlling cascade fetch and optionality.

---

## 2. Why @OneToOne Attributes Matter

The default behavior of @OneToOne is not always what a given relationship needs.

### What understanding its attributes gives you

- Control over whether related operations cascade automatically
- Control over eager or lazy loading through the fetch attribute
- The ability to mark a relationship as optional
- Cleanup behavior through orphanRemoval when needed
- Confidence tuning the relationship for a specific real use case

---

## 3. Analogy: The Settings Panel On A Device

Think of @OneToOne like a settings panel on a device. Each toggle changes behavior on the same underlying device.

> 💡 **Analogy**
> 
> The same device behaves very differently depending on which settings are toggled. The annotation works the same way through its attributes.

![Settings panel on a device each toggle changes behavior same device different configuration](../images/spring-boot-microservices-a-to-z-onetoone/1787575926628-734617206.png)

---

## 4. Core Concepts

Three attributes cover most of what needs tuning on @OneToOne.

- cascade controlling which operations propagate to the related entity
- fetch controlling eager or lazy loading behavior
- optional controlling whether the relationship can be null
- orphanRemoval controlling automatic deletion when unlinked

![Cascade attribute fetch attribute optional attribute](../images/spring-boot-microservices-a-to-z-onetoone/1787575926772-688519193.png)

---

## 5. How It Works

The provider reads every attribute on @OneToOne once at application startup.

Those settings then get applied consistently across every save load and delete operation touching that relationship.

![Annotation attributes read at startup behavior configured accordingly applied on every operation](../images/spring-boot-microservices-a-to-z-onetoone/1787575926901-988616698.png)

---

## 6. Architecture & Components

@OneToOne's attributes reach into several different parts of the persistence lifecycle.

- cascade affecting how save and delete operations propagate
- fetch affecting when related data gets loaded
- optional affecting nullability constraints on the relationship
- orphanRemoval affecting cleanup when a link is removed

---

## 7. Setup & Configuration

No extra dependency is required beyond the standard Spring Data JPA starter.

**xml**

```xml
<dependency> <groupId>org.springframework.boot</groupId> <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

---

## 8. Basic Implementation

A User owning its UserProfile with cascade and orphan removal enabled.

**java**

```java
@Entity
public class User { @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id; @OneToOne(cascade = CascadeType.ALL, orphanRemoval = true) @JoinColumn(name = "profile_id") private UserProfile profile;
}
```

---

## 9. Advanced Concepts

Setting orphanRemoval to true means that removing the reference to a related entity automatically deletes it from the database.

This is especially useful when the related entity has no independent existence separate from its owning parent entity.

![Orphan removal true deletes child when unlinked](../images/spring-boot-microservices-a-to-z-onetoone/1787575926992-335912597.png)

---

## 10. Practical / Real-World Usage

Configuring cascade ALL together with orphanRemoval true so a UserProfile is deleted right along with its User is a very common real world pattern.

![Cascade all orphan removal true profile deleted with user full lifecycle tied together](../images/spring-boot-microservices-a-to-z-onetoone/1787575927079-429400893.png)

---

## 11. Error Handling & Troubleshooting

| Problem | Likely Cause | Fix |
|---|---|---|
| Related entity not saved automatically | cascade attribute missing or too narrow for the intended operation | Add the appropriate CascadeType covering persist and merge |
| Related row lingers after unlinking | orphanRemoval left at its default of false | Set orphanRemoval to true when the child should not outlive the link |
| Unwanted eager loading on every query | fetch left at its default of EAGER for a rarely used relationship | Switch fetch to LAZY for the relationship |
| Save fails on a optional relationship | optional attribute left at its default of true incorrectly rejected | Verify optional matches the actual nullability requirement |

> **Note**
> 
> The default fetch type for @OneToOne is EAGER. It is often switched to LAZY for relationships not always needed.

---

## 12. Testing, Performance & Security

### Testing

Test cascade and orphanRemoval behavior explicitly confirming related rows are created updated and removed as expected.

### Performance

Switching fetch to LAZY where eager loading is unnecessary can noticeably reduce unneeded query overhead.

### Security

Cascading deletes through orphanRemoval should be used deliberately to avoid accidentally destroying important data.

---

## 13. Best Practices

- Set cascade deliberately rather than defaulting to CascadeType.ALL everywhere
- Use orphanRemoval only when the child truly has no independent lifecycle
- Switch fetch to LAZY for relationships not always immediately needed
- Set optional to false only when the relationship is required
- Test cascading behavior explicitly rather than assuming it works correctly

### Key Takeaway

1. @OneToOne exposes cascade fetch optional and orphanRemoval attributes
2. Cascade controls which operations propagate to the related entity
3. OrphanRemoval deletes the related row automatically once unlinked
4. Its default fetch type is EAGER and is often switched to LAZY

