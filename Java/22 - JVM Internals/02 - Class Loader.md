# Class Loader

*Java › JVM Internals*

Source: https://algorithmxlr8.io/languages/java/module-22-jvm-internals/class-loader

Class Loading Process covered the algorithm every loader follows, delegate to the parent first, only try yourself once every ancestor fails, and touched custom loaders only as a concept, one loader per deployed application for isolation.  
This topic gets concrete. It looks at the actual **java.lang.ClassLoader** class every loader in that hierarchy extends, writes a real one, and uses it to explain exactly why a server like Tomcat cannot get by with a single shared loader for everything it hosts.

---

## 1. The ClassLoader Class: What You Actually Extend

java.lang.ClassLoader is an ordinary abstract class, not some special compiler construct, and every loader in the hierarchy from Class Loading Process, other than Bootstrap itself, is a real instance of it or a subclass of it.  
Bootstrap is the one exception: it is implemented in native code inside the JVM itself, which is why calling getClassLoader() on a class it loaded, such as java.lang.String, returns null rather than an actual ClassLoader object.

![loadClass checks its own cache, delegates to the parent, and falls back to findClass, which calls defineClass to turn bytes into a Class object](images/class-loader/1784368603277-54447926.png)

*Four methods cover almost everything ClassLoader does: loadClass, findLoadedClass, findClass, and defineClass.*

```java
ClassLoader appLoader = MyApp.class.getClassLoader();
ClassLoader platformLoader = appLoader.getParent();
ClassLoader bootstrapAsSeenFromHere = platformLoader.getParent();

System.out.println(appLoader);              // an actual ClassLoader instance
System.out.println(platformLoader);          // an actual ClassLoader instance
System.out.println(bootstrapAsSeenFromHere);  // null, Bootstrap has no Java object representation
```

> **getParent Can Legitimately Return null**
>
> A null parent does not mean something went wrong. It means you have reached Bootstrap, which every delegation chain terminates at and which the JVM never represents as a real ClassLoader object.

---

## 2. loadClass vs findClass: The Distinction That Matters

These two methods look similar and get confused constantly, but they exist to do completely different jobs, and mixing them up is the single most common mistake when writing a custom loader.

| Method | Visibility | Default Behavior | Should You Override It |
|---|---|---|---|
| loadClass(name) | public | Runs the full delegation algorithm from Class Loading Process: check cache, ask parent, fall back to findClass | Almost never, overriding it correctly means reimplementing delegation yourself and easily breaks the guarantees delegation exists to provide |
| findClass(name) | protected | Throws ClassNotFoundException unconditionally, ClassLoader itself has no idea where your bytecode lives | Yes, this is the one method the whole design expects a custom loader to override |

> **Override findClass, Not loadClass**
>
> findClass only runs after every ancestor loader has already said it cannot find the class. Overriding it plugs your custom lookup logic into exactly the right point in the algorithm without touching delegation itself.

---

## 3. Writing a Simple Custom ClassLoader

A custom loader's entire job usually comes down to answering one question inside findClass: given a class name, where do the raw .class bytes actually live, and how do they get read. The example below loads classes from a plugins directory that sits completely outside the normal application classpath.

```java
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

public class DirectoryClassLoader extends ClassLoader {
    private final Path baseDirectory;

    public DirectoryClassLoader(Path baseDirectory, ClassLoader parent) {
        super(parent); // always pass the parent explicitly, delegation still applies
        this.baseDirectory = baseDirectory;
    }

    @Override
    protected Class<?> findClass(String name) throws ClassNotFoundException {
        try {
            String relativePath = name.replace('.', '/') + ".class";
            Path classFile = baseDirectory.resolve(relativePath);
            byte[] bytecode = Files.readAllBytes(classFile);
            return defineClass(name, bytecode, 0, bytecode.length);
        } catch (IOException e) {
            throw new ClassNotFoundException(name, e);
        }
    }
}
```

![A requested class name is converted into a file path, its bytes are read from disk, and defineClass turns those bytes into a Class object](images/class-loader/1784368605485-625446037.png)

*defineClass is the one call that actually hands raw bytes to the JVM and gets a usable Class back.*

> **Never Skip the super(parent) Call**
>
> Forgetting to call super(parent), or passing null when you meant to pass the system loader, silently breaks delegation for every class this loader touches. It becomes its own isolated root instead of a proper link in the chain.

---

## 4. Trying It Out: Loading a Plugin Class at Runtime

With DirectoryClassLoader written, loading a plugin that was not even on the classpath when the application started is a handful of lines, exactly the pattern a plugin system needs.

```java
Path pluginsDir = Path.of("plugins");
ClassLoader systemLoader = ClassLoader.getSystemClassLoader();
DirectoryClassLoader loader = new DirectoryClassLoader(pluginsDir, systemLoader);

Class<?> pluginClass = loader.loadClass("com.example.plugins.ReportPlugin");
Object plugin = pluginClass.getDeclaredConstructor().newInstance();
System.out.println("Loaded plugin from: " + pluginClass.getClassLoader());
```

![Main calls loadClass, which internally calls findClass to read and define the class, then Main instantiates the returned Class](images/class-loader/1784368612639-567173562.png)

*loadClass is still the method the caller invokes, findClass is only the internal hook this loader supplied.*

---

## 5. Same Class Name, Two Different Types

The JVM identifies a loaded class by more than just its fully qualified name. A class's real runtime identity is the pair of its binary name and the exact ClassLoader instance that defined it, and that rule is precisely what makes the isolation this module keeps referring to actually work.

![The same ReportPlugin bytes loaded by two different loaders produce two distinct runtime types, and casting one as the other fails](images/class-loader/1784368607238-635846383.png)

*Same source file, same bytes, same fully qualified name, still two unrelated types as far as the JVM is concerned.*

```java
Class<?> fromLoaderA = loaderA.loadClass("com.example.plugins.ReportPlugin");
Class<?> fromLoaderB = loaderB.loadClass("com.example.plugins.ReportPlugin");

System.out.println(fromLoaderA == fromLoaderB);            // false, two distinct Class objects
System.out.println(fromLoaderA.getClassLoader() == loaderA); // true
```

> **The Confusing Error Message**
>
> A ClassCastException between two loads of what looks like the exact same class typically prints something like class ReportPlugin cannot be cast to class ReportPlugin. Both names really are ReportPlugin, the defining ClassLoader is the part that differs, and that part rarely shows up clearly in the message.

---

## 6. Why Tomcat Uses Custom Class Loaders

Class Loading Process already showed the isolation picture at a high level, two sibling loaders under a shared parent. Tomcat's real hierarchy adds one more tier and makes the reason for it concrete: a Common ClassLoader for Tomcat's own shared libraries, sitting above one dedicated loader per deployed web application.

![Bootstrap and System at the top, a Common ClassLoader below them, and a separate WebApp ClassLoader per deployed application](images/class-loader/1784368609008-520164553.png)

*Every WEB-INF/classes and WEB-INF/lib entry for one application is loaded by that application's own dedicated loader.*

| Tier | Loads | Shared Across Apps |
|---|---|---|
| Bootstrap and System | Core JDK classes and Tomcat's own startup classes | Yes |
| Common | Libraries Tomcat itself depends on, and any jars an administrator deliberately shares | Yes |
| Per WebApp | Each application's own WEB-INF/classes and WEB-INF/lib | No, one instance per deployed application |

Because each WebApp ClassLoader is its own instance, App A can bundle version 1 of a library and App B can bundle version 2 of the exact same library, and the identity rule from the previous section keeps their classes from colliding, even though both loaders share the same Common parent above them.

---

## 7. Redeploying Without Restarting the JVM

JVM Memory Model, in Module 18, noted that Method Area data is only reclaimed in the rare case that an entire class and its classloader become unreachable together. Tomcat's per-app loaders are exactly how that rare case becomes routine.

![Undeploying an application drops every reference to its old classloader, which then becomes unreachable and is collected as a unit, while a fresh classloader is created for the next deployment](images/class-loader/1784368610738-729253604.png)

*Redeploying discards an entire classloader and every class it ever loaded, then starts a brand new one, without touching the JVM process itself.*

When an application is undeployed, Tomcat simply drops its last reference to that application's WebApp ClassLoader. Once nothing anywhere, no thread, no static field, no other application's cache, still points to it, the whole loader and every class it defined becomes eligible for collection together, exactly the unit-level unloading JVM Memory Model described.

> **The Classic Classloader Leak**
>
> If any code outside the application keeps a reference alive, a JDBC driver still registered in java.sql.DriverManager is the textbook example, the entire old classloader and every class it loaded stays pinned in Metaspace even after undeploy. Enough repeated redeploys like this is a common real cause of OutOfMemoryError: Metaspace in long running application servers.

---

## 8. Key Takeaways

- java.lang.ClassLoader is an ordinary class every real loader extends, except Bootstrap, which is native code and has no Java object representation, so getClassLoader() returns null for classes it loaded.
- loadClass runs the full delegation algorithm and should almost never be overridden; findClass is the protected hook, throwing by default, that a custom loader is actually meant to override.
- A minimal custom loader converts a class name into raw bytes however it needs to, then hands those bytes to defineClass to get back a real Class object.
- The JVM treats a class's identity as its name plus its defining ClassLoader, so the same bytes loaded by two different loaders produce two distinct, mutually incompatible types.
- Tomcat gives every deployed web application its own ClassLoader under a shared Common parent specifically so different applications can bundle conflicting library versions without colliding.
- Redeploying without restarting the JVM works by discarding an entire old classloader, and every class it loaded, as a single unreachable unit, the same class-plus-classloader unloading rule JVM Memory Model introduced.
