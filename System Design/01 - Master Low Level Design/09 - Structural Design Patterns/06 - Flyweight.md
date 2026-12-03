# Flyweight

*Master Low Level Design › Structural Design Patterns*

Source: https://algorithmxlr8.io/lld/flyweight

Have you ever played a game with thousands of trees on the map?

Every tree looks the same texture, same color, same shape. Only their **position** is different.

Now imagine creating a brand new object for every single tree, storing all that data thousands of times over.

Your app would run out of memory.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245782493-912d1dd4.png

> **That reusable shared design is the Flyweight.**

## 1. The Problem: Rendering Trees

Imagine you're building an open world game that needs to render trees on screen something like Minecraft or any city builder.

Every tree on screen needs rendering properties like: tree type, color, texture.

On top of that, each tree has its own position on the map (its x and y coordinates).

The straightforward approach is to create a full object for every tree, bundling all this data together. Here is what the naive code looks like:

**javascript**

```javascript
class Tree {
    private String type;       // e.g., "Oak", "Pine"
    private String color;      // e.g., "green"
    private String texture;    // e.g., "bark.png"
    private int x;             // position X
    private int y;             // position Y

    public Tree(String type, String color, String texture, int x, int y) {
        this.type    = type;
        this.color   = color;
        this.texture = texture;
        this.x       = x;
        this.y       = y;
    }

    public void render() {
        System.out.println("Rendering " + type + " tree | color: "
            + color + " texture: " + texture + " at (" + x + "," + y + ")");
    }
}
```

**python**

```python
class Tree:
    # Naive design: every tree stores a full copy of type, color and texture.
    def __init__(self, tree_type, color, texture, x, y):
        self.type = tree_type       # e.g. "Oak", "Pine"
        self.color = color          # e.g. "green"
        self.texture = texture      # e.g. "bark.png"
        self.x = x                  # position X
        self.y = y                  # position Y

    def render(self):
        print(f"Rendering {self.type} tree | color: {self.color} texture: {self.texture} at ({self.x},{self.y})")


if __name__ == "__main__":
    # Naive approach: every tree gets its own full copy of type/color/texture
    t1 = Tree("Oak", "green", "bark.png", 100, 200)
    t2 = Tree("Oak", "green", "bark.png", 300, 150)
    t3 = Tree("Pine", "darkgreen", "pine.png", 200, 300)

    t1.render()
    t2.render()
    t3.render()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Naive approach: every tree gets its own full copy of type/color/texture
        Tree t1 = new Tree("Oak", "green", "bark.png", 100, 200);
        Tree t2 = new Tree("Oak", "green", "bark.png", 300, 150);
        Tree t3 = new Tree("Pine", "darkgreen", "pine.png", 200, 300);

        t1.render();
        t2.render();
        t3.render();
    }
}

class Tree {
    private String type;       // e.g., "Oak", "Pine"
    private String color;      // e.g., "green"
    private String texture;    // e.g., "bark.png"
    private int x;             // position X
    private int y;             // position Y

    public Tree(String type, String color, String texture, int x, int y) {
        this.type    = type;
        this.color   = color;
        this.texture = texture;
        this.x       = x;
        this.y       = y;
    }

    public void render() {
        System.out.println("Rendering " + type + " tree | color: "
            + color + " texture: " + texture + " at (" + x + "," + y + ")");
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

class Tree {
private:
    std::string type;      // e.g., "Oak", "Pine"
    std::string color;     // e.g., "green"
    std::string texture;   // e.g., "bark.png"
    int x;                 // position X
    int y;                 // position Y

public:
    Tree(std::string type, std::string color, std::string texture, int x, int y)
        : type(std::move(type)), color(std::move(color)), texture(std::move(texture)), x(x), y(y) {}

    void render() const {
        std::cout << "Rendering " << type << " tree | color: " << color
                   << " texture: " << texture << " at (" << x << "," << y << ")" << std::endl;
    }
};

int main() {
    // Naive approach: every tree gets its own full copy of type/color/texture
    Tree t1("Oak", "green", "bark.png", 100, 200);
    Tree t2("Oak", "green", "bark.png", 300, 150);
    Tree t3("Pine", "darkgreen", "pine.png", 200, 300);

    t1.render();
    t2.render();
    t3.render();

    return 0;
}
```

**csharp**

```csharp
using System;

class Tree
{
    private string type;
    private string color;
    private string texture;
    private int x;
    private int y;

    public Tree(string type, string color, string texture, int x, int y)
    {
        this.type = type;
        this.color = color;
        this.texture = texture;
        this.x = x;
        this.y = y;
    }

    public void Render()
    {
        Console.WriteLine("Rendering " + type + " tree | color: "
            + color + " texture: " + texture + " at (" + x + "," + y + ")");
    }
}

class Program
{
    static void Main(string[] args)
    {
        Tree t1 = new Tree("Oak", "green", "bark.png", 100, 200);
        Tree t2 = new Tree("Oak", "green", "bark.png", 300, 150);
        Tree t3 = new Tree("Pine", "darkgreen", "pine.png", 200, 300);

        t1.Render();
        t2.Render();
        t3.Render();
    }
}
```

**go**

```go
package main

import "fmt"

type Tree struct {
	treeType string
	color    string
	texture  string
	x        int
	y        int
}

func NewTree(treeType, color, texture string, x, y int) *Tree {
	return &Tree{treeType: treeType, color: color, texture: texture, x: x, y: y}
}

func (t *Tree) Render() {
	fmt.Printf("Rendering %s tree | color: %s texture: %s at (%d,%d)\n", t.treeType, t.color, t.texture, t.x, t.y)
}

func main() {
	t1 := NewTree("Oak", "green", "bark.png", 100, 200)
	t2 := NewTree("Oak", "green", "bark.png", 300, 150)
	t3 := NewTree("Pine", "darkgreen", "pine.png", 200, 300)

	t1.Render()
	t2.Render()
	t3.Render()
}
```

Now imagine an open world map with **50,000 trees**. Each tree carries its own copy of type, color, and texture. Yet most trees share the exact same properties. That is a massive amount of wasted memory.

---

#### Why This Is a Problem?

The naive design works fine for a small map. But as the world grows, serious problems appear.

**1. High Memory Usage**

Every tree object stores its own copy of type, color, and texture. In a typical game map, most trees share identical data. If each object takes roughly 100 bytes of rendering data, a 50,000-tree map wastes around **5MB on duplicated information alone.**

The actual position only needs 8 bytes per tree. Everything else is pure redundancy.

**2. Performance Bottleneck**

Creating and managing 50,000 individual objects puts enormous pressure on memory. Each object sits on the heap. The garbage collector has to track, scan, and collect all of them.

On lower-end devices this causes **visible lag, frame drops, and stuttering** during gameplay especially when new areas of the map load in.

**3. Poor Scalability**

One small map is just the beginning. What about a larger world with forests, jungles, and plains? Or multiple maps loaded at once?

Memory usage multiplies with every new area. What worked in a small prototype becomes completely unworkable at real game scale.

**4. No State Separation**

The core issue is that intrinsic state and extrinsic state are tangled together in every object.

- **Intrinsic state** (type, color, texture) shared across many trees
- **Extrinsic state** (x and y position) unique to each tree

By lumping them into one object, every tree becomes unique even when only the position differs. There is no way to share what can be shared.

---

#### What We Really Need

- Share rendering data (type, color, texture) among all trees that look the same
- Store only truly unique data (position) per tree instance
- Avoid duplicating redundant data while still rendering every tree accurately
- Use a central factory to manage and cache shared instances

This is exactly what the Flyweight Pattern solves.

---

## 2. What is the Flyweight Pattern

The Flyweight Pattern is a structural design pattern that minimizes memory usage by sharing common state across a large number of similar objects instead of storing that state in each object individually.

Two characteristics define the Flyweight Pattern and set it apart from other structural patterns:

**1. Intrinsic/Extrinsic State Separation**

The pattern splits object state into two parts. Intrinsic state is shared and immutable stored inside the flyweight. Extrinsic state is unique per instance stored outside and passed in at runtime. This separation is what makes sharing possible.

**javascript**

```javascript
Intrinsic  →  type, color, texture   (stored ONCE, shared by all trees)
Extrinsic  →  x, y position          (unique per tree, passed in at render time)
```

**python**

```python
# Intrinsic -> type, color, texture   (stored ONCE, shared by all trees)
# Extrinsic -> x, y position          (unique per tree, passed in at render time)
```

**java**

```java
Intrinsic  ->  type, color, texture   (stored ONCE, shared by all trees)
Extrinsic  ->  x, y position          (unique per tree, passed in at render time)
```

**cpp**

```cpp
// Intrinsic -> type, color, texture   (stored ONCE, shared by all trees)
// Extrinsic -> x, y position          (unique per tree, passed in at render time)
```

2. Factory-Managed Caching

A dedicated factory controls the creation and reuse of flyweights. Clients never create flyweights directly.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245782608-a2f6f38f.png

They ask the factory, which checks its cache first if the tree type already exists, it returns the same object. No duplicates, ever.

**javascript**

```javascript
Client asks: "Give me an Oak tree"
Factory checks cache → already exists → returns same Oak object 

Client asks again:   "Give me an Oak tree"
Factory checks cache → returns same Oak object again (not a new one)
```

**python**

```python
def main():
    print("Client asks: \"Give me an Oak tree\"")
    print("Factory checks cache -> already exists -> returns same Oak object")
    print("")
    print("Client asks again:   \"Give me an Oak tree\"")
    print("Factory checks cache -> returns same Oak object again (not a new one)")


if __name__ == "__main__":
    main()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("Client asks: \"Give me an Oak tree\"");
        System.out.println("Factory checks cache -> already exists -> returns same Oak object");
        System.out.println("");
        System.out.println("Client asks again:   \"Give me an Oak tree\"");
        System.out.println("Factory checks cache -> returns same Oak object again (not a new one)");
    }
}
```

**cpp**

```cpp
#include <iostream>

int main() {
    std::cout << "Client asks: \"Give me an Oak tree\"" << std::endl;
    std::cout << "Factory checks cache -> already exists -> returns same Oak object" << std::endl;
    std::cout << "" << std::endl;
    std::cout << "Client asks again:   \"Give me an Oak tree\"" << std::endl;
    std::cout << "Factory checks cache -> returns same Oak object again (not a new one)" << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Program
{
    static void Main(string[] args)
    {
        Console.WriteLine("Client asks: \"Give me an Oak tree\"");
        Console.WriteLine("Factory checks cache -> already exists -> returns same Oak object");
        Console.WriteLine("");
        Console.WriteLine("Client asks again:   \"Give me an Oak tree\"");
        Console.WriteLine("Factory checks cache -> returns same Oak object again (not a new one)");
    }
}
```

**go**

```go
package main

import "fmt"

func main() {
	fmt.Println("Client asks: \"Give me an Oak tree\"")
	fmt.Println("Factory checks cache -> already exists -> returns same Oak object")
	fmt.Println("")
	fmt.Println("Client asks again:   \"Give me an Oak tree\"")
	fmt.Println("Factory checks cache -> returns same Oak object again (not a new one)")
}
```

#### What Each Part Does

**TreeFlyweight Interface** declares `render(x, y)` which takes the extrinsic state (position) as a parameter.

**ConcreteTree** implements the flyweight and stores intrinsic state: type, color, and texture. This object is created once and reused thousands of times.

**TreeFactory** holds a cache of all created tree types. When the client asks for an Oak, it checks the cache first. If Oak already exists, it returns it. If not, it creates it, stores it, and returns it.

**Client** holds only the extrinsic state (x, y positions). It never creates trees directly. It asks the factory and calls `render(x, y)` with the position.

*The Key Insight*

**

**javascript**

```javascript
Without Flyweight:
50,000 trees = 50,000 full objects in memory 

With Flyweight:
50,000 trees = 3 shared objects + 50,000 lightweight positions 
```

**python**

```python
# Without Flyweight:
# 50,000 trees = 50,000 full objects in memory
#
# With Flyweight:
# 50,000 trees = 3 shared objects + 50,000 lightweight positions
```

**java**

```java
Without Flyweight:
50,000 trees = 50,000 full objects in memory

With Flyweight:
50,000 trees = 3 shared objects + 50,000 lightweight positions
```

**cpp**

```cpp
// Without Flyweight:
// 50,000 trees = 50,000 full objects in memory
//
// With Flyweight:
// 50,000 trees = 3 shared objects + 50,000 lightweight positions
```

The tree design is stored **3 times**(Oak, Pine, Birch). The position is stored **50,000 times **but that is just two integers each. Tiny.

---

## 3. Implementing the Flyweight Pattern

Let's implement the Flyweight Pattern to optimize how we render trees in an open world game. Our goal is to share common rendering properties (type, color, texture) across trees and store only unique data (position) at the instance level.

The fix is to split each tree into two parts: the rendering data that can be shared (intrinsic state) and the position that is unique to each tree (extrinsic state). A factory manages the shared objects, and the client combines them with position data at render time.

##### Step 1: Define the Flyweight Interface

The flyweight interface declares a single method `render(x, y)` where x and y represent extrinsic state. The flyweight itself does not store position. The caller passes position in at render time. This is the key decision that makes sharing possible.

**javascript**

```javascript
interface TreeFlyweight {
    void render(int x, int y);
}
```

**python**

```python
from abc import ABC, abstractmethod


class TreeFlyweight(ABC):
    @abstractmethod
    def render(self, x, y):
        """Render this flyweight at the given extrinsic position."""


if __name__ == "__main__":
    # A minimal inline implementation just to prove the interface works.
    class SampleTree(TreeFlyweight):
        def render(self, x, y):
            print(f"Rendering tree at ({x},{y})")

    SampleTree().render(10, 20)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // A minimal inline implementation just to prove the interface works.
        TreeFlyweight sample = (x, y) -> System.out.println("Rendering tree at (" + x + "," + y + ")");
        sample.render(10, 20);
    }
}

interface TreeFlyweight {
    void render(int x, int y);
}
```

**cpp**

```cpp
#include <iostream>

class TreeFlyweight {
public:
    virtual void render(int x, int y) const = 0;
    virtual ~TreeFlyweight() = default;
};

class SampleTree : public TreeFlyweight {
public:
    void render(int x, int y) const override {
        std::cout << "Rendering tree at (" << x << "," << y << ")" << std::endl;
    }
};

int main() {
    // A minimal inline implementation just to prove the interface works.
    SampleTree sample;
    sample.render(10, 20);
    return 0;
}
```

**csharp**

```csharp
using System;

interface ITreeFlyweight
{
    void Render(int x, int y);
}

class SampleTree : ITreeFlyweight
{
    public void Render(int x, int y)
    {
        Console.WriteLine("Rendering tree at (" + x + "," + y + ")");
    }
}

class Program
{
    static void Main(string[] args)
    {
        ITreeFlyweight sample = new SampleTree();
        sample.Render(10, 20);
    }
}
```

**go**

```go
package main

import "fmt"

type TreeFlyweight interface {
	Render(x, y int)
}

type SampleTree struct{}

func (s SampleTree) Render(x, y int) {
	fmt.Printf("Rendering tree at (%d,%d)\n", x, y)
}

func main() {
	var sample TreeFlyweight = SampleTree{}
	sample.Render(10, 20)
}
```

Every flyweight object implements this `interface`. The client calls `render` with any position, and the flyweight combines that position with its stored rendering data. One flyweight instance can serve thousands of trees.

---

##### Step 2: Implement the Concrete Flyweight

The concrete flyweight stores intrinsic state only: tree type, color, and texture. These fields are immutable. Once created, they never change.

**javascript**

```javascript
class ConcreteTree implements TreeFlyweight {
    private final String type;
    private final String color;
    private final String texture;

    public ConcreteTree(String type, String color, String texture) {
        this.type    = type;
        this.color   = color;
        this.texture = texture;
    }

    @Override
    public void render(int x, int y) {
        System.out.println("Rendering " + type + " tree [Color: " + color +
            ", Texture: " + texture + "] at (" + x + "," + y + ")");
    }
}
```

**python**

```python
class TreeFlyweight:
    def render(self, x, y):
        raise NotImplementedError


class ConcreteTree(TreeFlyweight):
    # Stores only intrinsic state: type, color and texture (immutable).
    def __init__(self, tree_type, color, texture):
        self._type = tree_type
        self._color = color
        self._texture = texture

    def render(self, x, y):
        print(f"Rendering {self._type} tree [Color: {self._color}, Texture: {self._texture}] at ({x},{y})")


if __name__ == "__main__":
    oak = ConcreteTree("Oak", "green", "bark.png")
    oak.render(100, 200)
    oak.render(300, 150)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        ConcreteTree oak = new ConcreteTree("Oak", "green", "bark.png");
        oak.render(100, 200);
        oak.render(300, 150);
    }
}

interface TreeFlyweight {
    void render(int x, int y);
}

class ConcreteTree implements TreeFlyweight {
    private final String type;
    private final String color;
    private final String texture;

    public ConcreteTree(String type, String color, String texture) {
        this.type    = type;
        this.color   = color;
        this.texture = texture;
    }

    @Override
    public void render(int x, int y) {
        System.out.println("Rendering " + type + " tree [Color: " + color +
            ", Texture: " + texture + "] at (" + x + "," + y + ")");
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

class TreeFlyweight {
public:
    virtual void render(int x, int y) const = 0;
    virtual ~TreeFlyweight() = default;
};

class ConcreteTree : public TreeFlyweight {
private:
    const std::string type;
    const std::string color;
    const std::string texture;

public:
    ConcreteTree(std::string type, std::string color, std::string texture)
        : type(std::move(type)), color(std::move(color)), texture(std::move(texture)) {}

    void render(int x, int y) const override {
        std::cout << "Rendering " << type << " tree [Color: " << color
                   << ", Texture: " << texture << "] at (" << x << "," << y << ")" << std::endl;
    }
};

int main() {
    ConcreteTree oak("Oak", "green", "bark.png");
    oak.render(100, 200);
    oak.render(300, 150);
    return 0;
}
```

**csharp**

```csharp
using System;

interface ITreeFlyweight
{
    void Render(int x, int y);
}

class ConcreteTree : ITreeFlyweight
{
    private readonly string type;
    private readonly string color;
    private readonly string texture;

    public ConcreteTree(string type, string color, string texture)
    {
        this.type = type;
        this.color = color;
        this.texture = texture;
    }

    public void Render(int x, int y)
    {
        Console.WriteLine("Rendering " + type + " tree [Color: " + color +
            ", Texture: " + texture + "] at (" + x + "," + y + ")");
    }
}

class Program
{
    static void Main(string[] args)
    {
        ConcreteTree oak = new ConcreteTree("Oak", "green", "bark.png");
        oak.Render(100, 200);
        oak.Render(300, 150);
    }
}
```

**go**

```go
package main

import "fmt"

type TreeFlyweight interface {
	Render(x, y int)
}

type ConcreteTree struct {
	treeType string
	color    string
	texture  string
}

func NewConcreteTree(treeType, color, texture string) *ConcreteTree {
	return &ConcreteTree{treeType: treeType, color: color, texture: texture}
}

func (c *ConcreteTree) Render(x, y int) {
	fmt.Printf("Rendering %s tree [Color: %s, Texture: %s] at (%d,%d)\n", c.treeType, c.color, c.texture, x, y)
}

func main() {
	oak := NewConcreteTree("Oak", "green", "bark.png")
	oak.Render(100, 200)
	oak.Render(300, 150)
}
```

Notice the constructor takes only three parameters position is completely gone from the object's state. The `final`modifiers mean these fields are set once and never change.

This immutability is what makes sharing safe. No matter how many clients reference the same flyweight, none of them can corrupt it.

---

##### Step 3: Create the Flyweight Factory

The factory maintains a map of already-created flyweights, keyed by a string combining all intrinsic fields. When a client requests a tree type, the factory checks the cache first. If it exists, it returns the same instance. If not, it creates one, stores it, and returns it.

**javascript**

```javascript
class TreeFactory {
    private final Map<String, TreeFlyweight> cache = new HashMap<>();

    public TreeFlyweight getTree(String type, String color, String texture) {
        String key = type + color + texture;
        cache.putIfAbsent(key, new ConcreteTree(type, color, texture));
        return cache.get(key);
    }

    public int getTreeTypeCount() {
        return cache.size();
    }
}
```

**python**

```python
class TreeFlyweight:
    def render(self, x, y):
        raise NotImplementedError


class ConcreteTree(TreeFlyweight):
    def __init__(self, tree_type, color, texture):
        self._type = tree_type
        self._color = color
        self._texture = texture

    def render(self, x, y):
        print(f"Rendering {self._type} tree [Color: {self._color}, Texture: {self._texture}] at ({x},{y})")


class TreeFactory:
    # Caches flyweights so the same intrinsic state is never created twice.
    def __init__(self):
        self._cache = {}

    def get_tree(self, tree_type, color, texture):
        key = (tree_type, color, texture)
        if key not in self._cache:
            self._cache[key] = ConcreteTree(tree_type, color, texture)
        return self._cache[key]

    def get_tree_type_count(self):
        return len(self._cache)


if __name__ == "__main__":
    factory = TreeFactory()

    oak1 = factory.get_tree("Oak", "green", "bark.png")
    oak2 = factory.get_tree("Oak", "green", "bark.png")

    oak1.render(100, 200)
    oak2.render(300, 150)

    print(f"Same object? {str(oak1 is oak2).lower()}")
    print(f"Tree types cached: {factory.get_tree_type_count()}")
```

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        TreeFactory factory = new TreeFactory();

        TreeFlyweight oak1 = factory.getTree("Oak", "green", "bark.png");
        TreeFlyweight oak2 = factory.getTree("Oak", "green", "bark.png");

        oak1.render(100, 200);
        oak2.render(300, 150);

        System.out.println("Same object? " + (oak1 == oak2));
        System.out.println("Tree types cached: " + factory.getTreeTypeCount());
    }
}

interface TreeFlyweight {
    void render(int x, int y);
}

class ConcreteTree implements TreeFlyweight {
    private final String type;
    private final String color;
    private final String texture;

    public ConcreteTree(String type, String color, String texture) {
        this.type    = type;
        this.color   = color;
        this.texture = texture;
    }

    @Override
    public void render(int x, int y) {
        System.out.println("Rendering " + type + " tree [Color: " + color +
            ", Texture: " + texture + "] at (" + x + "," + y + ")");
    }
}

class TreeFactory {
    private final Map<String, TreeFlyweight> cache = new HashMap<>();

    public TreeFlyweight getTree(String type, String color, String texture) {
        String key = type + color + texture;
        cache.putIfAbsent(key, new ConcreteTree(type, color, texture));
        return cache.get(key);
    }

    public int getTreeTypeCount() {
        return cache.size();
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_map>
#include <memory>

class TreeFlyweight {
public:
    virtual void render(int x, int y) const = 0;
    virtual ~TreeFlyweight() = default;
};

class ConcreteTree : public TreeFlyweight {
private:
    std::string type;
    std::string color;
    std::string texture;

public:
    ConcreteTree(std::string type, std::string color, std::string texture)
        : type(std::move(type)), color(std::move(color)), texture(std::move(texture)) {}

    void render(int x, int y) const override {
        std::cout << "Rendering " << type << " tree [Color: " << color
                   << ", Texture: " << texture << "] at (" << x << "," << y << ")" << std::endl;
    }
};

class TreeFactory {
private:
    std::unordered_map<std::string, std::shared_ptr<TreeFlyweight>> cache;

public:
    std::shared_ptr<TreeFlyweight> getTree(const std::string& type, const std::string& color, const std::string& texture) {
        std::string key = type + color + texture;
        auto it = cache.find(key);
        if (it == cache.end()) {
            auto tree = std::make_shared<ConcreteTree>(type, color, texture);
            cache[key] = tree;
            return tree;
        }
        return it->second;
    }

    int getTreeTypeCount() const {
        return static_cast<int>(cache.size());
    }
};

int main() {
    TreeFactory factory;

    auto oak1 = factory.getTree("Oak", "green", "bark.png");
    auto oak2 = factory.getTree("Oak", "green", "bark.png");

    oak1->render(100, 200);
    oak2->render(300, 150);

    std::cout << "Same object? " << (oak1 == oak2 ? "true" : "false") << std::endl;
    std::cout << "Tree types cached: " << factory.getTreeTypeCount() << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

interface ITreeFlyweight
{
    void Render(int x, int y);
}

class ConcreteTree : ITreeFlyweight
{
    private readonly string type;
    private readonly string color;
    private readonly string texture;

    public ConcreteTree(string type, string color, string texture)
    {
        this.type = type;
        this.color = color;
        this.texture = texture;
    }

    public void Render(int x, int y)
    {
        Console.WriteLine("Rendering " + type + " tree [Color: " + color +
            ", Texture: " + texture + "] at (" + x + "," + y + ")");
    }
}

class TreeFactory
{
    private readonly Dictionary<string, ITreeFlyweight> cache = new Dictionary<string, ITreeFlyweight>();

    public ITreeFlyweight GetTree(string type, string color, string texture)
    {
        string key = type + color + texture;
        if (!cache.ContainsKey(key))
        {
            cache[key] = new ConcreteTree(type, color, texture);
        }
        return cache[key];
    }

    public int GetTreeTypeCount()
    {
        return cache.Count;
    }
}

class Program
{
    static void Main(string[] args)
    {
        TreeFactory factory = new TreeFactory();

        ITreeFlyweight oak1 = factory.GetTree("Oak", "green", "bark.png");
        ITreeFlyweight oak2 = factory.GetTree("Oak", "green", "bark.png");

        oak1.Render(100, 200);
        oak2.Render(300, 150);

        Console.WriteLine("Same object? " + (ReferenceEquals(oak1, oak2) ? "true" : "false"));
        Console.WriteLine("Tree types cached: " + factory.GetTreeTypeCount());
    }
}
```

**go**

```go
package main

import "fmt"

type TreeFlyweight interface {
	Render(x, y int)
}

type ConcreteTree struct {
	treeType string
	color    string
	texture  string
}

func NewConcreteTree(treeType, color, texture string) *ConcreteTree {
	return &ConcreteTree{treeType: treeType, color: color, texture: texture}
}

func (c *ConcreteTree) Render(x, y int) {
	fmt.Printf("Rendering %s tree [Color: %s, Texture: %s] at (%d,%d)\n", c.treeType, c.color, c.texture, x, y)
}

type TreeFactory struct {
	cache map[string]TreeFlyweight
}

func NewTreeFactory() *TreeFactory {
	return &TreeFactory{cache: make(map[string]TreeFlyweight)}
}

func (f *TreeFactory) GetTree(treeType, color, texture string) TreeFlyweight {
	key := treeType + color + texture
	if _, ok := f.cache[key]; !ok {
		f.cache[key] = NewConcreteTree(treeType, color, texture)
	}
	return f.cache[key]
}

func (f *TreeFactory) GetTreeTypeCount() int {
	return len(f.cache)
}

func main() {
	factory := NewTreeFactory()

	oak1 := factory.GetTree("Oak", "green", "bark.png")
	oak2 := factory.GetTree("Oak", "green", "bark.png")

	oak1.Render(100, 200)
	oak2.Render(300, 150)

	fmt.Println("Same object?", oak1 == oak2)
	fmt.Println("Tree types cached:", factory.GetTreeTypeCount())
}
```

The factory guarantees that if two trees share the same type, color, and texture, they point to the exact same object in memory. `getTreeTypeCount()` is useful for verifying how much sharing actually occurred.

---

##### Step 4: Create the Client

The client has two parts. `PlacedTree` is a lightweight wrapper pairing a shared flyweight with a specific position. `GameMapClient` is the main orchestrator it uses the factory to get flyweights, wraps them with position data, and renders the entire map.

**javascript**

```javascript
class GameMapClient {
    private final TreeFactory factory = new TreeFactory();
    private final List<PlacedTree> map = new ArrayList<>();

    public void addTree(String type, String color, String texture, int x, int y) {
        TreeFlyweight tree = factory.getTree(type, color, texture);
        map.add(new PlacedTree(tree, x, y));
    }

    public void renderMap() {
        for (PlacedTree t : map) {
            t.render();
        }
        System.out.println("Total tree types in memory: " + factory.getTreeTypeCount());
    }

    private static class PlacedTree {
        private final TreeFlyweight tree;
        private final int x, y;

        public PlacedTree(TreeFlyweight tree, int x, int y) {
            this.tree = tree;
            this.x    = x;
            this.y    = y;
        }

        public void render() {
            tree.render(x, y);
        }
    }
}
```

**python**

```python
class TreeFlyweight:
    def render(self, x, y):
        raise NotImplementedError


class ConcreteTree(TreeFlyweight):
    def __init__(self, tree_type, color, texture):
        self._type = tree_type
        self._color = color
        self._texture = texture

    def render(self, x, y):
        print(f"Rendering {self._type} tree [Color: {self._color}, Texture: {self._texture}] at ({x},{y})")


class TreeFactory:
    def __init__(self):
        self._cache = {}

    def get_tree(self, tree_type, color, texture):
        key = (tree_type, color, texture)
        if key not in self._cache:
            self._cache[key] = ConcreteTree(tree_type, color, texture)
        return self._cache[key]

    def get_tree_type_count(self):
        return len(self._cache)


class _PlacedTree:
    # Lightweight wrapper pairing a shared flyweight with a specific position.
    def __init__(self, tree, x, y):
        self._tree = tree
        self._x = x
        self._y = y

    def render(self):
        self._tree.render(self._x, self._y)


class GameMapClient:
    def __init__(self):
        self._factory = TreeFactory()
        self._map = []

    def add_tree(self, tree_type, color, texture, x, y):
        tree = self._factory.get_tree(tree_type, color, texture)
        self._map.append(_PlacedTree(tree, x, y))

    def render_map(self):
        for placed in self._map:
            placed.render()
        print(f"Total tree types in memory: {self._factory.get_tree_type_count()}")


if __name__ == "__main__":
    game = GameMapClient()

    game.add_tree("Oak", "green", "bark.png", 100, 200)
    game.add_tree("Oak", "green", "bark.png", 300, 150)
    game.add_tree("Pine", "darkgreen", "pine.png", 200, 300)

    game.render_map()
```

**java**

```java
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        GameMapClient game = new GameMapClient();

        game.addTree("Oak",  "green", "bark.png",  100, 200);
        game.addTree("Oak",  "green", "bark.png",  300, 150);
        game.addTree("Pine", "darkgreen", "pine.png", 200, 300);

        game.renderMap();
    }
}

interface TreeFlyweight {
    void render(int x, int y);
}

class ConcreteTree implements TreeFlyweight {
    private final String type;
    private final String color;
    private final String texture;

    public ConcreteTree(String type, String color, String texture) {
        this.type    = type;
        this.color   = color;
        this.texture = texture;
    }

    @Override
    public void render(int x, int y) {
        System.out.println("Rendering " + type + " tree [Color: " + color +
            ", Texture: " + texture + "] at (" + x + "," + y + ")");
    }
}

class TreeFactory {
    private final Map<String, TreeFlyweight> cache = new HashMap<>();

    public TreeFlyweight getTree(String type, String color, String texture) {
        String key = type + color + texture;
        cache.putIfAbsent(key, new ConcreteTree(type, color, texture));
        return cache.get(key);
    }

    public int getTreeTypeCount() {
        return cache.size();
    }
}

class GameMapClient {
    private final TreeFactory factory = new TreeFactory();
    private final List<PlacedTree> map = new ArrayList<>();

    public void addTree(String type, String color, String texture, int x, int y) {
        TreeFlyweight tree = factory.getTree(type, color, texture);
        map.add(new PlacedTree(tree, x, y));
    }

    public void renderMap() {
        for (PlacedTree t : map) {
            t.render();
        }
        System.out.println("Total tree types in memory: " + factory.getTreeTypeCount());
    }

    private static class PlacedTree {
        private final TreeFlyweight tree;
        private final int x, y;

        public PlacedTree(TreeFlyweight tree, int x, int y) {
            this.tree = tree;
            this.x    = x;
            this.y    = y;
        }

        public void render() {
            tree.render(x, y);
        }
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_map>
#include <memory>
#include <vector>

class TreeFlyweight {
public:
    virtual void render(int x, int y) const = 0;
    virtual ~TreeFlyweight() = default;
};

class ConcreteTree : public TreeFlyweight {
private:
    std::string type;
    std::string color;
    std::string texture;

public:
    ConcreteTree(std::string type, std::string color, std::string texture)
        : type(std::move(type)), color(std::move(color)), texture(std::move(texture)) {}

    void render(int x, int y) const override {
        std::cout << "Rendering " << type << " tree [Color: " << color
                   << ", Texture: " << texture << "] at (" << x << "," << y << ")" << std::endl;
    }
};

class TreeFactory {
private:
    std::unordered_map<std::string, std::shared_ptr<TreeFlyweight>> cache;

public:
    std::shared_ptr<TreeFlyweight> getTree(const std::string& type, const std::string& color, const std::string& texture) {
        std::string key = type + color + texture;
        auto it = cache.find(key);
        if (it == cache.end()) {
            auto tree = std::make_shared<ConcreteTree>(type, color, texture);
            cache[key] = tree;
            return tree;
        }
        return it->second;
    }

    int getTreeTypeCount() const {
        return static_cast<int>(cache.size());
    }
};

class PlacedTree {
private:
    std::shared_ptr<TreeFlyweight> tree;
    int x, y;

public:
    PlacedTree(std::shared_ptr<TreeFlyweight> tree, int x, int y)
        : tree(std::move(tree)), x(x), y(y) {}

    void render() const {
        tree->render(x, y);
    }
};

class GameMapClient {
private:
    TreeFactory factory;
    std::vector<PlacedTree> map;

public:
    void addTree(const std::string& type, const std::string& color, const std::string& texture, int x, int y) {
        auto tree = factory.getTree(type, color, texture);
        map.emplace_back(tree, x, y);
    }

    void renderMap() {
        for (const auto& t : map) {
            t.render();
        }
        std::cout << "Total tree types in memory: " << factory.getTreeTypeCount() << std::endl;
    }
};

int main() {
    GameMapClient game;

    game.addTree("Oak", "green", "bark.png", 100, 200);
    game.addTree("Oak", "green", "bark.png", 300, 150);
    game.addTree("Pine", "darkgreen", "pine.png", 200, 300);

    game.renderMap();

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

interface ITreeFlyweight
{
    void Render(int x, int y);
}

class ConcreteTree : ITreeFlyweight
{
    private readonly string type;
    private readonly string color;
    private readonly string texture;

    public ConcreteTree(string type, string color, string texture)
    {
        this.type = type;
        this.color = color;
        this.texture = texture;
    }

    public void Render(int x, int y)
    {
        Console.WriteLine("Rendering " + type + " tree [Color: " + color +
            ", Texture: " + texture + "] at (" + x + "," + y + ")");
    }
}

class TreeFactory
{
    private readonly Dictionary<string, ITreeFlyweight> cache = new Dictionary<string, ITreeFlyweight>();

    public ITreeFlyweight GetTree(string type, string color, string texture)
    {
        string key = type + color + texture;
        if (!cache.ContainsKey(key))
        {
            cache[key] = new ConcreteTree(type, color, texture);
        }
        return cache[key];
    }

    public int GetTreeTypeCount()
    {
        return cache.Count;
    }
}

class GameMapClient
{
    private readonly TreeFactory factory = new TreeFactory();
    private readonly List<PlacedTree> map = new List<PlacedTree>();

    public void AddTree(string type, string color, string texture, int x, int y)
    {
        ITreeFlyweight tree = factory.GetTree(type, color, texture);
        map.Add(new PlacedTree(tree, x, y));
    }

    public void RenderMap()
    {
        foreach (PlacedTree t in map)
        {
            t.Render();
        }
        Console.WriteLine("Total tree types in memory: " + factory.GetTreeTypeCount());
    }

    private class PlacedTree
    {
        private readonly ITreeFlyweight tree;
        private readonly int x;
        private readonly int y;

        public PlacedTree(ITreeFlyweight tree, int x, int y)
        {
            this.tree = tree;
            this.x = x;
            this.y = y;
        }

        public void Render()
        {
            tree.Render(x, y);
        }
    }
}

class Program
{
    static void Main(string[] args)
    {
        GameMapClient game = new GameMapClient();

        game.AddTree("Oak", "green", "bark.png", 100, 200);
        game.AddTree("Oak", "green", "bark.png", 300, 150);
        game.AddTree("Pine", "darkgreen", "pine.png", 200, 300);

        game.RenderMap();
    }
}
```

**go**

```go
package main

import "fmt"

type TreeFlyweight interface {
	Render(x, y int)
}

type ConcreteTree struct {
	treeType string
	color    string
	texture  string
}

func NewConcreteTree(treeType, color, texture string) *ConcreteTree {
	return &ConcreteTree{treeType: treeType, color: color, texture: texture}
}

func (c *ConcreteTree) Render(x, y int) {
	fmt.Printf("Rendering %s tree [Color: %s, Texture: %s] at (%d,%d)\n", c.treeType, c.color, c.texture, x, y)
}

type TreeFactory struct {
	cache map[string]TreeFlyweight
}

func NewTreeFactory() *TreeFactory {
	return &TreeFactory{cache: make(map[string]TreeFlyweight)}
}

func (f *TreeFactory) GetTree(treeType, color, texture string) TreeFlyweight {
	key := treeType + color + texture
	if _, ok := f.cache[key]; !ok {
		f.cache[key] = NewConcreteTree(treeType, color, texture)
	}
	return f.cache[key]
}

func (f *TreeFactory) GetTreeTypeCount() int {
	return len(f.cache)
}

type placedTree struct {
	tree TreeFlyweight
	x    int
	y    int
}

func (p placedTree) Render() {
	p.tree.Render(p.x, p.y)
}

type GameMapClient struct {
	factory *TreeFactory
	treeMap []placedTree
}

func NewGameMapClient() *GameMapClient {
	return &GameMapClient{factory: NewTreeFactory()}
}

func (g *GameMapClient) AddTree(treeType, color, texture string, x, y int) {
	tree := g.factory.GetTree(treeType, color, texture)
	g.treeMap = append(g.treeMap, placedTree{tree: tree, x: x, y: y})
}

func (g *GameMapClient) RenderMap() {
	for _, t := range g.treeMap {
		t.Render()
	}
	fmt.Println("Total tree types in memory:", g.factory.GetTreeTypeCount())
}

func main() {
	game := NewGameMapClient()

	game.AddTree("Oak", "green", "bark.png", 100, 200)
	game.AddTree("Oak", "green", "bark.png", 300, 150)
	game.AddTree("Pine", "darkgreen", "pine.png", 200, 300)

	game.RenderMap()
}
```

Each `PlacedTree` is extremely lightweight just a reference to a shared flyweight and two integers. The heavy rendering data lives in the flyweight, and thousands of `PlacedTree` instances point to the same one. This is where the memory savings come from.

---

#### Using the Flyweight from the Client

**javascript**

```javascript
public class GameDemo {
    public static void main(String[] args) {
        GameMapClient game = new GameMapClient();

        // Plant a forest of Oak trees
        game.addTree("Oak",  "green", "bark.png",  100, 200);
        game.addTree("Oak",  "green", "bark.png",  300, 150);
        game.addTree("Oak",  "green", "bark.png",  500, 400);

        // Add some Pine trees
        game.addTree("Pine", "darkgreen", "pine.png", 200, 300);
        game.addTree("Pine", "darkgreen", "pine.png", 400, 250);

        game.renderMap();
    }
}
```

**python**

```python
class TreeFlyweight:
    def render(self, x, y):
        raise NotImplementedError


class ConcreteTree(TreeFlyweight):
    def __init__(self, tree_type, color, texture):
        self._type = tree_type
        self._color = color
        self._texture = texture

    def render(self, x, y):
        print(f"Rendering {self._type} tree [Color: {self._color}, Texture: {self._texture}] at ({x},{y})")


class TreeFactory:
    def __init__(self):
        self._cache = {}

    def get_tree(self, tree_type, color, texture):
        key = (tree_type, color, texture)
        if key not in self._cache:
            self._cache[key] = ConcreteTree(tree_type, color, texture)
        return self._cache[key]

    def get_tree_type_count(self):
        return len(self._cache)


class _PlacedTree:
    def __init__(self, tree, x, y):
        self._tree = tree
        self._x = x
        self._y = y

    def render(self):
        self._tree.render(self._x, self._y)


class GameMapClient:
    def __init__(self):
        self._factory = TreeFactory()
        self._map = []

    def add_tree(self, tree_type, color, texture, x, y):
        tree = self._factory.get_tree(tree_type, color, texture)
        self._map.append(_PlacedTree(tree, x, y))

    def render_map(self):
        for placed in self._map:
            placed.render()
        print(f"Total tree types in memory: {self._factory.get_tree_type_count()}")


if __name__ == "__main__":
    game = GameMapClient()

    # Plant a forest of Oak trees
    game.add_tree("Oak", "green", "bark.png", 100, 200)
    game.add_tree("Oak", "green", "bark.png", 300, 150)
    game.add_tree("Oak", "green", "bark.png", 500, 400)

    # Add some Pine trees
    game.add_tree("Pine", "darkgreen", "pine.png", 200, 300)
    game.add_tree("Pine", "darkgreen", "pine.png", 400, 250)

    game.render_map()
```

**java**

```java
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        GameMapClient game = new GameMapClient();

        // Plant a forest of Oak trees
        game.addTree("Oak",  "green", "bark.png",  100, 200);
        game.addTree("Oak",  "green", "bark.png",  300, 150);
        game.addTree("Oak",  "green", "bark.png",  500, 400);

        // Add some Pine trees
        game.addTree("Pine", "darkgreen", "pine.png", 200, 300);
        game.addTree("Pine", "darkgreen", "pine.png", 400, 250);

        game.renderMap();
    }
}

interface TreeFlyweight {
    void render(int x, int y);
}

class ConcreteTree implements TreeFlyweight {
    private final String type;
    private final String color;
    private final String texture;

    public ConcreteTree(String type, String color, String texture) {
        this.type    = type;
        this.color   = color;
        this.texture = texture;
    }

    @Override
    public void render(int x, int y) {
        System.out.println("Rendering " + type + " tree [Color: " + color +
            ", Texture: " + texture + "] at (" + x + "," + y + ")");
    }
}

class TreeFactory {
    private final Map<String, TreeFlyweight> cache = new HashMap<>();

    public TreeFlyweight getTree(String type, String color, String texture) {
        String key = type + color + texture;
        cache.putIfAbsent(key, new ConcreteTree(type, color, texture));
        return cache.get(key);
    }

    public int getTreeTypeCount() {
        return cache.size();
    }
}

class GameMapClient {
    private final TreeFactory factory = new TreeFactory();
    private final List<PlacedTree> map = new ArrayList<>();

    public void addTree(String type, String color, String texture, int x, int y) {
        TreeFlyweight tree = factory.getTree(type, color, texture);
        map.add(new PlacedTree(tree, x, y));
    }

    public void renderMap() {
        for (PlacedTree t : map) {
            t.render();
        }
        System.out.println("Total tree types in memory: " + factory.getTreeTypeCount());
    }

    private static class PlacedTree {
        private final TreeFlyweight tree;
        private final int x, y;

        public PlacedTree(TreeFlyweight tree, int x, int y) {
            this.tree = tree;
            this.x    = x;
            this.y    = y;
        }

        public void render() {
            tree.render(x, y);
        }
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_map>
#include <memory>
#include <vector>

class TreeFlyweight {
public:
    virtual void render(int x, int y) const = 0;
    virtual ~TreeFlyweight() = default;
};

class ConcreteTree : public TreeFlyweight {
private:
    std::string type;
    std::string color;
    std::string texture;

public:
    ConcreteTree(std::string type, std::string color, std::string texture)
        : type(std::move(type)), color(std::move(color)), texture(std::move(texture)) {}

    void render(int x, int y) const override {
        std::cout << "Rendering " << type << " tree [Color: " << color
                   << ", Texture: " << texture << "] at (" << x << "," << y << ")" << std::endl;
    }
};

class TreeFactory {
private:
    std::unordered_map<std::string, std::shared_ptr<TreeFlyweight>> cache;

public:
    std::shared_ptr<TreeFlyweight> getTree(const std::string& type, const std::string& color, const std::string& texture) {
        std::string key = type + color + texture;
        auto it = cache.find(key);
        if (it == cache.end()) {
            auto tree = std::make_shared<ConcreteTree>(type, color, texture);
            cache[key] = tree;
            return tree;
        }
        return it->second;
    }

    int getTreeTypeCount() const {
        return static_cast<int>(cache.size());
    }
};

class PlacedTree {
private:
    std::shared_ptr<TreeFlyweight> tree;
    int x, y;

public:
    PlacedTree(std::shared_ptr<TreeFlyweight> tree, int x, int y)
        : tree(std::move(tree)), x(x), y(y) {}

    void render() const {
        tree->render(x, y);
    }
};

class GameMapClient {
private:
    TreeFactory factory;
    std::vector<PlacedTree> map;

public:
    void addTree(const std::string& type, const std::string& color, const std::string& texture, int x, int y) {
        auto tree = factory.getTree(type, color, texture);
        map.emplace_back(tree, x, y);
    }

    void renderMap() {
        for (const auto& t : map) {
            t.render();
        }
        std::cout << "Total tree types in memory: " << factory.getTreeTypeCount() << std::endl;
    }
};

int main() {
    GameMapClient game;

    // Plant a forest of Oak trees
    game.addTree("Oak", "green", "bark.png", 100, 200);
    game.addTree("Oak", "green", "bark.png", 300, 150);
    game.addTree("Oak", "green", "bark.png", 500, 400);

    // Add some Pine trees
    game.addTree("Pine", "darkgreen", "pine.png", 200, 300);
    game.addTree("Pine", "darkgreen", "pine.png", 400, 250);

    game.renderMap();

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

interface ITreeFlyweight
{
    void Render(int x, int y);
}

class ConcreteTree : ITreeFlyweight
{
    private readonly string type;
    private readonly string color;
    private readonly string texture;

    public ConcreteTree(string type, string color, string texture)
    {
        this.type = type;
        this.color = color;
        this.texture = texture;
    }

    public void Render(int x, int y)
    {
        Console.WriteLine("Rendering " + type + " tree [Color: " + color +
            ", Texture: " + texture + "] at (" + x + "," + y + ")");
    }
}

class TreeFactory
{
    private readonly Dictionary<string, ITreeFlyweight> cache = new Dictionary<string, ITreeFlyweight>();

    public ITreeFlyweight GetTree(string type, string color, string texture)
    {
        string key = type + color + texture;
        if (!cache.ContainsKey(key))
        {
            cache[key] = new ConcreteTree(type, color, texture);
        }
        return cache[key];
    }

    public int GetTreeTypeCount()
    {
        return cache.Count;
    }
}

class GameMapClient
{
    private readonly TreeFactory factory = new TreeFactory();
    private readonly List<PlacedTree> map = new List<PlacedTree>();

    public void AddTree(string type, string color, string texture, int x, int y)
    {
        ITreeFlyweight tree = factory.GetTree(type, color, texture);
        map.Add(new PlacedTree(tree, x, y));
    }

    public void RenderMap()
    {
        foreach (PlacedTree t in map)
        {
            t.Render();
        }
        Console.WriteLine("Total tree types in memory: " + factory.GetTreeTypeCount());
    }

    private class PlacedTree
    {
        private readonly ITreeFlyweight tree;
        private readonly int x;
        private readonly int y;

        public PlacedTree(ITreeFlyweight tree, int x, int y)
        {
            this.tree = tree;
            this.x = x;
            this.y = y;
        }

        public void Render()
        {
            tree.Render(x, y);
        }
    }
}

class Program
{
    static void Main(string[] args)
    {
        GameMapClient game = new GameMapClient();

        game.AddTree("Oak", "green", "bark.png", 100, 200);
        game.AddTree("Oak", "green", "bark.png", 300, 150);
        game.AddTree("Oak", "green", "bark.png", 500, 400);

        game.AddTree("Pine", "darkgreen", "pine.png", 200, 300);
        game.AddTree("Pine", "darkgreen", "pine.png", 400, 250);

        game.RenderMap();
    }
}
```

**go**

```go
package main

import "fmt"

type TreeFlyweight interface {
	Render(x, y int)
}

type ConcreteTree struct {
	treeType string
	color    string
	texture  string
}

func NewConcreteTree(treeType, color, texture string) *ConcreteTree {
	return &ConcreteTree{treeType: treeType, color: color, texture: texture}
}

func (c *ConcreteTree) Render(x, y int) {
	fmt.Printf("Rendering %s tree [Color: %s, Texture: %s] at (%d,%d)\n", c.treeType, c.color, c.texture, x, y)
}

type TreeFactory struct {
	cache map[string]TreeFlyweight
}

func NewTreeFactory() *TreeFactory {
	return &TreeFactory{cache: make(map[string]TreeFlyweight)}
}

func (f *TreeFactory) GetTree(treeType, color, texture string) TreeFlyweight {
	key := treeType + color + texture
	if _, ok := f.cache[key]; !ok {
		f.cache[key] = NewConcreteTree(treeType, color, texture)
	}
	return f.cache[key]
}

func (f *TreeFactory) GetTreeTypeCount() int {
	return len(f.cache)
}

type placedTree struct {
	tree TreeFlyweight
	x    int
	y    int
}

func (p placedTree) Render() {
	p.tree.Render(p.x, p.y)
}

type GameMapClient struct {
	factory *TreeFactory
	treeMap []placedTree
}

func NewGameMapClient() *GameMapClient {
	return &GameMapClient{factory: NewTreeFactory()}
}

func (g *GameMapClient) AddTree(treeType, color, texture string, x, y int) {
	tree := g.factory.GetTree(treeType, color, texture)
	g.treeMap = append(g.treeMap, placedTree{tree: tree, x: x, y: y})
}

func (g *GameMapClient) RenderMap() {
	for _, t := range g.treeMap {
		t.Render()
	}
	fmt.Println("Total tree types in memory:", g.factory.GetTreeTypeCount())
}

func main() {
	game := NewGameMapClient()

	game.AddTree("Oak", "green", "bark.png", 100, 200)
	game.AddTree("Oak", "green", "bark.png", 300, 150)
	game.AddTree("Oak", "green", "bark.png", 500, 400)

	game.AddTree("Pine", "darkgreen", "pine.png", 200, 300)
	game.AddTree("Pine", "darkgreen", "pine.png", 400, 250)

	game.RenderMap()
}
```

**Output**

**javascript**

```javascript
Rendering Oak tree [Color: green, Texture: bark.png] at (100,200)
Rendering Oak tree [Color: green, Texture: bark.png] at (300,150)
Rendering Oak tree [Color: green, Texture: bark.png] at (500,400)
Rendering Pine tree [Color: darkgreen, Texture: pine.png] at (200,300)
Rendering Pine tree [Color: darkgreen, Texture: pine.png] at (400,250)
Total tree types in memory: 2
```

**python**

```python
# Program output:
Rendering Oak tree [Color: green, Texture: bark.png] at (100,200)
Rendering Oak tree [Color: green, Texture: bark.png] at (300,150)
Rendering Oak tree [Color: green, Texture: bark.png] at (500,400)
Rendering Pine tree [Color: darkgreen, Texture: pine.png] at (200,300)
Rendering Pine tree [Color: darkgreen, Texture: pine.png] at (400,250)
Total tree types in memory: 2
```

**cpp**

```cpp
// Program output:
Rendering Oak tree [Color: green, Texture: bark.png] at (100,200)
Rendering Oak tree [Color: green, Texture: bark.png] at (300,150)
Rendering Oak tree [Color: green, Texture: bark.png] at (500,400)
Rendering Pine tree [Color: darkgreen, Texture: pine.png] at (200,300)
Rendering Pine tree [Color: darkgreen, Texture: pine.png] at (400,250)
Total tree types in memory: 2
```

We rendered **5 trees** but only **2 flyweight objects **were created. Three Oak trees share one object. Two Pine trees share another. The position of each tree is stored separately but that is just two integers each. Tiny.

---

#### What We Achieved

**Memory efficiency** type, color, and texture are stored once per tree type, not once per tree. Three Oak trees at different positions use the exact same object.

**Better performance** fewer objects means less pressure on the garbage collector and better CPU cache usage. No lag when loading large maps.

**Clean separation** rendering data (intrinsic) and position (extrinsic) are completely separated. Changing how positions work never touches the flyweight objects.

**Scalability** a map with 50,000 trees might only need 5 flyweight objects, one per unique tree type. Memory stays flat no matter how many trees you `add`.

---

## 4. Practical Example: City Street Light Rendering

Let's apply the Flyweight Pattern to a city simulation game. Imagine you are building a 2D city map that renders thousands of street lights across different districts. There are only a handful of distinct light types. Each type has its own name, color, and model, but every light also has a unique position on the map.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245782874-e83d67bf.png

**Intrinsic state (shared)** light name, color, and model. Identical for every light of the same type, so we share them across all instances.

**Extrinsic state (unique)** the x and y coordinates on the map. Every light placement has its own position, so this stays outside the flyweight.

**javascript**

```javascript
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

// Flyweight interface
interface LightFlyweight {
    void render(int x, int y);
}

// Concrete flyweight
class ConcreteLight implements LightFlyweight {
    private final String name;
    private final String color;
    private final String model;

    public ConcreteLight(String name, String color, String model) {
        this.name  = name;
        this.color = color;
        this.model = model;
    }

    @Override
    public void render(int x, int y) {
        System.out.println("Illuminating " + name + " [color=" + color +
            ", model=" + model + "] at (" + x + "," + y + ")");
    }
}

// Flyweight factory
class LightFactory {
    private final Map<String, LightFlyweight> lights = new HashMap<>();

    public LightFlyweight getLight(String name, String color, String model) {
        String key = name + "_" + color + "_" + model;
        lights.putIfAbsent(key, new ConcreteLight(name, color, model));
        return lights.get(key);
    }

    public int getLightCount() {
        return lights.size();
    }
}

// Extrinsic state holder
class StreetLight {
    private final LightFlyweight type;
    private final int x;
    private final int y;

    public StreetLight(LightFlyweight type, int x, int y) {
        this.type = type;
        this.x    = x;
        this.y    = y;
    }

    public void illuminate() {
        type.render(x, y);
    }
}

// Client
class City {
    private final LightFactory        factory = new LightFactory();
    private final List<StreetLight>   lights  = new ArrayList<>();

    public void installLight(int x, int y, String name, String color, String model) {
        LightFlyweight type = factory.getLight(name, color, model);
        lights.add(new StreetLight(type, x, y));
    }

    public void render() {
        for (StreetLight light : lights) {
            light.illuminate();
        }
        System.out.println("\nTotal lights installed: " + lights.size());
        System.out.println("Unique light types created: " + factory.getLightCount());
    }
}

public class CityDemo {
    public static void main(String[] args) {
        City city = new City();

        city.installLight(10, 20, "Sodium",  "orange", "SX-100");
        city.installLight(50, 80, "LED",     "white",  "LX-200");
        city.installLight(30, 60, "Sodium",  "orange", "SX-100");
        city.installLight(70, 40, "Halogen", "yellow", "HX-300");
        city.installLight(90, 10, "LED",     "white",  "LX-200");

        city.render();
    }
}
```

**python**

```python
class LightFlyweight:
    def render(self, x, y):
        raise NotImplementedError


class ConcreteLight(LightFlyweight):
    def __init__(self, name, color, model):
        self._name = name
        self._color = color
        self._model = model

    def render(self, x, y):
        print(f"Illuminating {self._name} [color={self._color}, model={self._model}] at ({x},{y})")


class LightFactory:
    def __init__(self):
        self._lights = {}

    def get_light(self, name, color, model):
        key = f"{name}_{color}_{model}"
        if key not in self._lights:
            self._lights[key] = ConcreteLight(name, color, model)
        return self._lights[key]

    def get_light_count(self):
        return len(self._lights)


class StreetLight:
    def __init__(self, light_type, x, y):
        self._type = light_type
        self._x = x
        self._y = y

    def illuminate(self):
        self._type.render(self._x, self._y)


class City:
    def __init__(self):
        self._factory = LightFactory()
        self._lights = []

    def install_light(self, x, y, name, color, model):
        light_type = self._factory.get_light(name, color, model)
        self._lights.append(StreetLight(light_type, x, y))

    def render(self):
        for light in self._lights:
            light.illuminate()
        print(f"\nTotal lights installed: {len(self._lights)}")
        print(f"Unique light types created: {self._factory.get_light_count()}")


if __name__ == "__main__":
    city = City()

    city.install_light(10, 20, "Sodium", "orange", "SX-100")
    city.install_light(50, 80, "LED", "white", "LX-200")
    city.install_light(30, 60, "Sodium", "orange", "SX-100")
    city.install_light(70, 40, "Halogen", "yellow", "HX-300")
    city.install_light(90, 10, "LED", "white", "LX-200")

    city.render()
```

**java**

```java
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        City city = new City();

        city.installLight(10, 20, "Sodium",  "orange", "SX-100");
        city.installLight(50, 80, "LED",     "white",  "LX-200");
        city.installLight(30, 60, "Sodium",  "orange", "SX-100");
        city.installLight(70, 40, "Halogen", "yellow", "HX-300");
        city.installLight(90, 10, "LED",     "white",  "LX-200");

        city.render();
    }
}

// Flyweight interface
interface LightFlyweight {
    void render(int x, int y);
}

// Concrete flyweight
class ConcreteLight implements LightFlyweight {
    private final String name;
    private final String color;
    private final String model;

    public ConcreteLight(String name, String color, String model) {
        this.name  = name;
        this.color = color;
        this.model = model;
    }

    @Override
    public void render(int x, int y) {
        System.out.println("Illuminating " + name + " [color=" + color +
            ", model=" + model + "] at (" + x + "," + y + ")");
    }
}

// Flyweight factory
class LightFactory {
    private final Map<String, LightFlyweight> lights = new HashMap<>();

    public LightFlyweight getLight(String name, String color, String model) {
        String key = name + "_" + color + "_" + model;
        lights.putIfAbsent(key, new ConcreteLight(name, color, model));
        return lights.get(key);
    }

    public int getLightCount() {
        return lights.size();
    }
}

// Extrinsic state holder
class StreetLight {
    private final LightFlyweight type;
    private final int x;
    private final int y;

    public StreetLight(LightFlyweight type, int x, int y) {
        this.type = type;
        this.x    = x;
        this.y    = y;
    }

    public void illuminate() {
        type.render(x, y);
    }
}

// Client
class City {
    private final LightFactory        factory = new LightFactory();
    private final List<StreetLight>   lights  = new ArrayList<>();

    public void installLight(int x, int y, String name, String color, String model) {
        LightFlyweight type = factory.getLight(name, color, model);
        lights.add(new StreetLight(type, x, y));
    }

    public void render() {
        for (StreetLight light : lights) {
            light.illuminate();
        }
        System.out.println("\nTotal lights installed: " + lights.size());
        System.out.println("Unique light types created: " + factory.getLightCount());
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <unordered_map>
#include <memory>
#include <vector>

class LightFlyweight {
public:
    virtual void render(int x, int y) const = 0;
    virtual ~LightFlyweight() = default;
};

class ConcreteLight : public LightFlyweight {
private:
    std::string name;
    std::string color;
    std::string model;

public:
    ConcreteLight(std::string name, std::string color, std::string model)
        : name(std::move(name)), color(std::move(color)), model(std::move(model)) {}

    void render(int x, int y) const override {
        std::cout << "Illuminating " << name << " [color=" << color
                   << ", model=" << model << "] at (" << x << "," << y << ")" << std::endl;
    }
};

class LightFactory {
private:
    std::unordered_map<std::string, std::shared_ptr<LightFlyweight>> lights;

public:
    std::shared_ptr<LightFlyweight> getLight(const std::string& name, const std::string& color, const std::string& model) {
        std::string key = name + "_" + color + "_" + model;
        auto it = lights.find(key);
        if (it == lights.end()) {
            auto light = std::make_shared<ConcreteLight>(name, color, model);
            lights[key] = light;
            return light;
        }
        return it->second;
    }

    int getLightCount() const {
        return static_cast<int>(lights.size());
    }
};

class StreetLight {
private:
    std::shared_ptr<LightFlyweight> type;
    int x, y;

public:
    StreetLight(std::shared_ptr<LightFlyweight> type, int x, int y)
        : type(std::move(type)), x(x), y(y) {}

    void illuminate() const {
        type->render(x, y);
    }
};

class City {
private:
    LightFactory factory;
    std::vector<StreetLight> lights;

public:
    void installLight(int x, int y, const std::string& name, const std::string& color, const std::string& model) {
        auto type = factory.getLight(name, color, model);
        lights.emplace_back(type, x, y);
    }

    void render() {
        for (const auto& light : lights) {
            light.illuminate();
        }
        std::cout << "\nTotal lights installed: " << lights.size() << std::endl;
        std::cout << "Unique light types created: " << factory.getLightCount() << std::endl;
    }
};

int main() {
    City city;

    city.installLight(10, 20, "Sodium", "orange", "SX-100");
    city.installLight(50, 80, "LED", "white", "LX-200");
    city.installLight(30, 60, "Sodium", "orange", "SX-100");
    city.installLight(70, 40, "Halogen", "yellow", "HX-300");
    city.installLight(90, 10, "LED", "white", "LX-200");

    city.render();

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

interface ILightFlyweight
{
    void Render(int x, int y);
}

class ConcreteLight : ILightFlyweight
{
    private readonly string name;
    private readonly string color;
    private readonly string model;

    public ConcreteLight(string name, string color, string model)
    {
        this.name = name;
        this.color = color;
        this.model = model;
    }

    public void Render(int x, int y)
    {
        Console.WriteLine("Illuminating " + name + " [color=" + color +
            ", model=" + model + "] at (" + x + "," + y + ")");
    }
}

class LightFactory
{
    private readonly Dictionary<string, ILightFlyweight> lights = new Dictionary<string, ILightFlyweight>();

    public ILightFlyweight GetLight(string name, string color, string model)
    {
        string key = name + "_" + color + "_" + model;
        if (!lights.ContainsKey(key))
        {
            lights[key] = new ConcreteLight(name, color, model);
        }
        return lights[key];
    }

    public int GetLightCount()
    {
        return lights.Count;
    }
}

class StreetLight
{
    private readonly ILightFlyweight type;
    private readonly int x;
    private readonly int y;

    public StreetLight(ILightFlyweight type, int x, int y)
    {
        this.type = type;
        this.x = x;
        this.y = y;
    }

    public void Illuminate()
    {
        type.Render(x, y);
    }
}

class City
{
    private readonly LightFactory factory = new LightFactory();
    private readonly List<StreetLight> lights = new List<StreetLight>();

    public void InstallLight(int x, int y, string name, string color, string model)
    {
        ILightFlyweight type = factory.GetLight(name, color, model);
        lights.Add(new StreetLight(type, x, y));
    }

    public void Render()
    {
        foreach (StreetLight light in lights)
        {
            light.Illuminate();
        }
        Console.WriteLine("\nTotal lights installed: " + lights.Count);
        Console.WriteLine("Unique light types created: " + factory.GetLightCount());
    }
}

class Program
{
    static void Main(string[] args)
    {
        City city = new City();

        city.InstallLight(10, 20, "Sodium", "orange", "SX-100");
        city.InstallLight(50, 80, "LED", "white", "LX-200");
        city.InstallLight(30, 60, "Sodium", "orange", "SX-100");
        city.InstallLight(70, 40, "Halogen", "yellow", "HX-300");
        city.InstallLight(90, 10, "LED", "white", "LX-200");

        city.Render();
    }
}
```

**go**

```go
package main

import "fmt"

type LightFlyweight interface {
	Render(x, y int)
}

type ConcreteLight struct {
	name  string
	color string
	model string
}

func NewConcreteLight(name, color, model string) *ConcreteLight {
	return &ConcreteLight{name: name, color: color, model: model}
}

func (c *ConcreteLight) Render(x, y int) {
	fmt.Printf("Illuminating %s [color=%s, model=%s] at (%d,%d)\n", c.name, c.color, c.model, x, y)
}

type LightFactory struct {
	lights map[string]LightFlyweight
}

func NewLightFactory() *LightFactory {
	return &LightFactory{lights: make(map[string]LightFlyweight)}
}

func (f *LightFactory) GetLight(name, color, model string) LightFlyweight {
	key := name + "_" + color + "_" + model
	if _, ok := f.lights[key]; !ok {
		f.lights[key] = NewConcreteLight(name, color, model)
	}
	return f.lights[key]
}

func (f *LightFactory) GetLightCount() int {
	return len(f.lights)
}

type StreetLight struct {
	lightType LightFlyweight
	x         int
	y         int
}

func NewStreetLight(lightType LightFlyweight, x, y int) *StreetLight {
	return &StreetLight{lightType: lightType, x: x, y: y}
}

func (s *StreetLight) Illuminate() {
	s.lightType.Render(s.x, s.y)
}

type City struct {
	factory *LightFactory
	lights  []*StreetLight
}

func NewCity() *City {
	return &City{factory: NewLightFactory()}
}

func (c *City) InstallLight(x, y int, name, color, model string) {
	lightType := c.factory.GetLight(name, color, model)
	c.lights = append(c.lights, NewStreetLight(lightType, x, y))
}

func (c *City) Render() {
	for _, light := range c.lights {
		light.Illuminate()
	}
	fmt.Println("\nTotal lights installed:", len(c.lights))
	fmt.Println("Unique light types created:", c.factory.GetLightCount())
}

func main() {
	city := NewCity()

	city.InstallLight(10, 20, "Sodium", "orange", "SX-100")
	city.InstallLight(50, 80, "LED", "white", "LX-200")
	city.InstallLight(30, 60, "Sodium", "orange", "SX-100")
	city.InstallLight(70, 40, "Halogen", "yellow", "HX-300")
	city.InstallLight(90, 10, "LED", "white", "LX-200")

	city.Render()
}
```

**Output:**

Five lights installed, but only **3 flyweight objects** in memory. The two Sodium lights share one object. The two LED lights share another. Halogen gets its own.

In a real city simulation with 100,000 street lights and 10 light types, you would have 100,000 `StreetLight` objects each holding just a reference and two coordinates but only **10** `ConcreteLight` objects storing the heavy color and model data.

That is the power of Flyweight in a domain where memory directly impacts how smoothly your city simulation runs.
