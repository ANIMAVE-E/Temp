# Iterator

*Master Low Level Design › Behavioral Design Patterns*

Source: https://algorithmxlr8.io/lld/iterator

Every collection stores its elements a little differently. An array keeps them in contiguous slots. A linked list chains them through pointers. A tree nests them in a branching structure.

If client code has to know which of these it is dealing with just to walk through the elements one by one, that client code becomes fragile. It breaks the moment the collection changes shape internally.

The Iterator pattern solves exactly this. It gives every collection a uniform way to be walked through, one element at a time, while keeping the internal layout completely hidden from whoever is doing the walking.

This is one of the most quietly used patterns in software. Almost every language bakes it into its core loop syntax, which is why it can feel invisible until you look closely at what a for-of loop or a for-each loop is actually doing under the hood.

> Iterator provides a way to access the elements of a collection sequentially, without exposing the underlying representation of that collection.

The word sequentially is doing a lot of work in that definition. The iterator does not need to understand the whole collection at once. It only needs to know two things: is there a next element, and what is it.

---

## 1. The Problem: Every Collection Traverses Differently

Say a codebase has three kinds of collections in play: a plain array of tasks, a linked list of chat messages, and a tree of file system folders.

Each one needs a different piece of logic to walk through its elements in order.

- An array needs an integer index that increments from zero to length minus one.
- A linked list needs a pointer that follows the next reference until it hits null.
- A tree needs a traversal strategy, such as in-order, that uses recursion or an explicit stack.

#### The Naive Approach

Without an iterator, client code ends up branching on the type of collection it received, and then reaching into that collection to pull out its raw internals.

![Client code branching on collection type into separate array index, linked list pointer, and tree recursion traversal logic](../images/iterator/1783499534123-10207999.png)

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    static void printAll(Collection collection) {
        if (collection.type == Type.ARRAY) {
            for (int i = 0; i < collection.items.size(); i++) {
                System.out.println(collection.items.get(i));
            }
        } else if (collection.type == Type.LINKED_LIST) {
            Node node = collection.head;
            while (node != null) {
                System.out.println(node.value);
                node = node.next;
            }
        } else if (collection.type == Type.TREE) {
            // yet another traversal, written inline here
        }
    }

    public static void main(String[] args) {
        Collection array = new Collection(Type.ARRAY);
        array.items.add(1);
        array.items.add(2);
        array.items.add(3);

        Collection list = new Collection(Type.LINKED_LIST);
        list.head = new Node(4, new Node(5, new Node(6, null)));

        System.out.println("Array:");
        printAll(array);
        System.out.println("Linked list:");
        printAll(list);
    }
}

enum Type {
    ARRAY,
    LINKED_LIST,
    TREE
}

class Node {
    int value;
    Node next;

    Node(int value, Node next) {
        this.value = value;
        this.next = next;
    }
}

class Collection {
    Type type;
    List<Integer> items = new ArrayList<>();
    Node head;

    Collection(Type type) {
        this.type = type;
    }
}
```

**python**

```python
class Node:
    def __init__(self, value, next=None):
        self.value = value
        self.next = next


class Collection:
    def __init__(self, type):
        self.type = type
        self.items = []
        self.head = None


def print_all(collection):
    if collection.type == 'array':
        for i in range(len(collection.items)):
            print(collection.items[i])
    elif collection.type == 'linkedList':
        node = collection.head
        while node is not None:
            print(node.value)
            node = node.next
    elif collection.type == 'tree':
        # yet another traversal, written inline here
        pass


def main():
    array = Collection('array')
    array.items.append(1)
    array.items.append(2)
    array.items.append(3)

    linked = Collection('linkedList')
    linked.head = Node(4, Node(5, Node(6)))

    print("Array:")
    print_all(array)
    print("Linked list:")
    print_all(linked)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

using namespace std;

struct Node {
    int value;
    Node* next;
};

struct Collection {
    string type;
    vector<int> items;   // used when type == "array"
    Node* head;           // used when type == "linkedList"
};

void printAll(const Collection& collection) {
    if (collection.type == "array") {
        for (size_t i = 0; i < collection.items.size(); i++) {
            cout << collection.items[i] << endl;
        }
    } else if (collection.type == "linkedList") {
        Node* node = collection.head;
        while (node != nullptr) {
            cout << node->value << endl;
            node = node->next;
        }
    } else if (collection.type == "tree") {
        // yet another traversal, written inline here
    }
}

int main() {
    Collection array{"array", {1, 2, 3}, nullptr};

    Node third{6, nullptr};
    Node second{5, &third};
    Node first{4, &second};
    Collection list{"linkedList", {}, &first};

    cout << "Array:" << endl;
    printAll(array);
    cout << "Linked list:" << endl;
    printAll(list);
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

enum Type
{
    ARRAY,
    LINKED_LIST,
    TREE
}

class Node
{
    public int value;
    public Node next;

    public Node(int value, Node next)
    {
        this.value = value;
        this.next = next;
    }
}

class Collection
{
    public Type type;
    public List<int> items = new List<int>();
    public Node head;

    public Collection(Type type)
    {
        this.type = type;
    }
}

class Program
{
    static void PrintAll(Collection collection)
    {
        if (collection.type == Type.ARRAY)
        {
            for (int i = 0; i < collection.items.Count; i++)
            {
                Console.WriteLine(collection.items[i]);
            }
        }
        else if (collection.type == Type.LINKED_LIST)
        {
            Node node = collection.head;
            while (node != null)
            {
                Console.WriteLine(node.value);
                node = node.next;
            }
        }
        else if (collection.type == Type.TREE)
        {
            // yet another traversal, written inline here
        }
    }

    static void Main(string[] args)
    {
        Collection array = new Collection(Type.ARRAY);
        array.items.Add(1);
        array.items.Add(2);
        array.items.Add(3);

        Collection list = new Collection(Type.LINKED_LIST);
        list.head = new Node(4, new Node(5, new Node(6, null)));

        Console.WriteLine("Array:");
        PrintAll(array);
        Console.WriteLine("Linked list:");
        PrintAll(list);
    }
}
```

**go**

```go
package main

import "fmt"

type Type int

const (
	ARRAY Type = iota
	LINKED_LIST
	TREE
)

type Node struct {
	value int
	next  *Node
}

type Collection struct {
	collectionType Type
	items          []int
	head           *Node
}

func printAll(collection *Collection) {
	if collection.collectionType == ARRAY {
		for i := 0; i < len(collection.items); i++ {
			fmt.Println(collection.items[i])
		}
	} else if collection.collectionType == LINKED_LIST {
		node := collection.head
		for node != nil {
			fmt.Println(node.value)
			node = node.next
		}
	} else if collection.collectionType == TREE {
		// yet another traversal, written inline here
	}
}

func main() {
	array := &Collection{collectionType: ARRAY}
	array.items = append(array.items, 1)
	array.items = append(array.items, 2)
	array.items = append(array.items, 3)

	list := &Collection{collectionType: LINKED_LIST}
	list.head = &Node{4, &Node{5, &Node{6, nil}}}

	fmt.Println("Array:")
	printAll(array)
	fmt.Println("Linked list:")
	printAll(list)
}
```

This function now has to understand three different data structures. Add a fourth collection type, say a hash set, and this function needs another branch.

---

#### Why This Breaks Down

- Client code is coupled to internal fields like items, head, and next, so changing those fields breaks every caller.
- Every new collection type means touching every place that loops over collections, instead of touching one place.
- There is no shared contract, so two developers writing traversal logic for the same kind of collection can easily do it two different ways.
- Encapsulation is broken. The whole point of a collection class is to hide how it stores data, and this approach throws that away.

What is actually needed is a single, small contract that any collection can implement, and that any client code can rely on, regardless of what sits underneath.

---

## 2. Understanding the Iterator Pattern

The Iterator pattern introduces a small object, the iterator, whose only job is to remember where it currently is in a traversal and know how to move forward.

The collection itself does not do the walking. It just knows how to hand out an iterator when asked.

![Collection produces an iterator through createIterator, and client code talks only to that iterator through hasNext and next](../images/iterator/1783499536029-111942430.png)

#### The Two Roles

- Iterable, sometimes called Aggregate: the collection. Its job is to produce an iterator on request, through a method commonly called createIterator or iterator.
- Iterator: the object that actually walks the collection. Its job is to answer two questions: is there more, and give me the next one.

> **Two Separate Objects**
> 
> The collection and the iterator are not the same object. A collection can even hand out several independent iterators at once, each remembering its own position, so two loops over the same list never interfere with each other.

This separation is the entire trick. The collection is free to store its data however it wants. The iterator is the only thing that needs to understand that storage, and it hides that understanding behind two tiny methods.

#### Internal Versus External Iterators

The style described here, where the client explicitly calls hasNext and next, is called an external iterator. The client drives the loop.

Some languages also support internal iterators, where the collection itself drives the loop and simply calls a function passed to it for every element, such as forEach. Both styles rely on the same underlying idea of hiding the traversal logic.

---

## 3. The hasNext and next Interface

Almost every iterator, in almost every language, boils down to the same two operations, even when the method names differ.

![Loop flow of calling hasNext to check for more elements, calling next and processing the element, then repeating until hasNext is false](../images/iterator/1783499537579-204885622.png)

#### hasNext

Answers a simple yes or no question: are there any elements left to visit? Client code calls this before every step so it knows when to stop.

#### next

Returns the next element in the sequence and moves the internal cursor forward by one step. Calling it again later returns whatever comes after that.

| Concept | Java | JavaScript | Python |
|---|---|---|---|
| Has more elements | hasNext returns boolean | done flag on the result object | raises StopIteration when exhausted |
| Get next element | next returns the element | next returns an object with value and done | __next__ returns the element |
| Get an iterator from a collection | iterator method from Iterable | Symbol.iterator method | __iter__ method |

The names differ, but the shape is identical everywhere: a way to check for more, and a way to advance and read.

> 🧪 **A Minimal Iterator Contract**
> 
> interface Iterator has two methods: hasNext, which returns true or false, and next, which returns the next element and advances the cursor by one position. Any object that implements both can be looped over by any generic loop that only knows about this interface.

---

## 4. Implementing a Custom Iterator From Scratch

To make this concrete, consider a small custom collection called a Playlist, which stores songs internally in a plain array.

Nothing about the client code should need to know that an array is being used underneath. That is the whole point.

#### Step 1: Define the Iterator Contract

Both languages that support interfaces will define a small contract with hasNext and next.

#### Step 2: Implement a Concrete Iterator

The concrete iterator holds a reference to the collection and a cursor tracking the current position.

#### Step 3: Have the Collection Hand Out Iterators

The Playlist class exposes a single method, createIterator, that returns a fresh PlaylistIterator every time it is called.

**java**

```java
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Playlist playlist = new Playlist();
        playlist.addSong("Song A");
        playlist.addSong("Song B");
        playlist.addSong("Song C");

        Iterator<String> it = playlist.createIterator();
        while (it.hasNext()) {
            System.out.println(it.next());
        }
    }
}

class Playlist {
    private List<String> songs = new ArrayList<>();

    void addSong(String song) {
        songs.add(song);
    }

    Iterator<String> createIterator() {
        return new PlaylistIterator(songs);
    }

    private static class PlaylistIterator implements Iterator<String> {
        private final List<String> songs;
        private int position = 0;

        PlaylistIterator(List<String> songs) {
            this.songs = songs;
        }

        public boolean hasNext() {
            return position < songs.size();
        }

        public String next() {
            String song = songs.get(position);
            position += 1;
            return song;
        }
    }
}
```

**python**

```python
class Playlist:
    def __init__(self):
        self.songs = []

    def add_song(self, song):
        self.songs.append(song)

    def create_iterator(self):
        return PlaylistIterator(self.songs)


class PlaylistIterator:
    def __init__(self, songs):
        self.songs = songs
        self.position = 0

    def has_next(self):
        return self.position < len(self.songs)

    def next(self):
        song = self.songs[self.position]
        self.position += 1
        return song


def main():
    playlist = Playlist()
    playlist.add_song('Song A')
    playlist.add_song('Song B')
    playlist.add_song('Song C')

    it = playlist.create_iterator()
    while it.has_next():
        print(it.next())


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

using namespace std;

class Iterator {
public:
    virtual bool hasNext() = 0;
    virtual string next() = 0;
    virtual ~Iterator() = default;
};

class PlaylistIterator : public Iterator {
private:
    vector<string> songs;
    int position = 0;

public:
    PlaylistIterator(vector<string> songs) : songs(songs) {}

    bool hasNext() override {
        return position < (int)songs.size();
    }

    string next() override {
        string song = songs[position];
        position += 1;
        return song;
    }
};

class Playlist {
private:
    vector<string> songs;

public:
    void addSong(string song) {
        songs.push_back(song);
    }

    Iterator* createIterator() {
        return new PlaylistIterator(songs);
    }
};

int main() {
    Playlist playlist;
    playlist.addSong("Song A");
    playlist.addSong("Song B");
    playlist.addSong("Song C");

    Iterator* it = playlist.createIterator();
    while (it->hasNext()) {
        cout << it->next() << endl;
    }
    delete it;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

interface IIterator<T>
{
    bool HasNext();
    T Next();
}

class Playlist
{
    private List<string> songs = new List<string>();

    public void AddSong(string song)
    {
        songs.Add(song);
    }

    public IIterator<string> CreateIterator()
    {
        return new PlaylistIterator(songs);
    }

    private class PlaylistIterator : IIterator<string>
    {
        private readonly List<string> songs;
        private int position = 0;

        public PlaylistIterator(List<string> songs)
        {
            this.songs = songs;
        }

        public bool HasNext()
        {
            return position < songs.Count;
        }

        public string Next()
        {
            string song = songs[position];
            position += 1;
            return song;
        }
    }
}

class Program
{
    static void Main(string[] args)
    {
        Playlist playlist = new Playlist();
        playlist.AddSong("Song A");
        playlist.AddSong("Song B");
        playlist.AddSong("Song C");

        IIterator<string> it = playlist.CreateIterator();
        while (it.HasNext())
        {
            Console.WriteLine(it.Next());
        }
    }
}
```

**go**

```go
package main

import "fmt"

type Iterator interface {
	HasNext() bool
	Next() string
}

type PlaylistIterator struct {
	songs    []string
	position int
}

func (p *PlaylistIterator) HasNext() bool {
	return p.position < len(p.songs)
}

func (p *PlaylistIterator) Next() string {
	song := p.songs[p.position]
	p.position += 1
	return song
}

type Playlist struct {
	songs []string
}

func (p *Playlist) AddSong(song string) {
	p.songs = append(p.songs, song)
}

func (p *Playlist) CreateIterator() Iterator {
	return &PlaylistIterator{songs: p.songs}
}

func main() {
	playlist := &Playlist{}
	playlist.AddSong("Song A")
	playlist.AddSong("Song B")
	playlist.AddSong("Song C")

	it := playlist.CreateIterator()
	for it.HasNext() {
		fmt.Println(it.Next())
	}
}
```

The internal field, songs, and the array holding it, never leave the Playlist and PlaylistIterator classes. Client code only ever sees hasNext and next.

---

## 5. Using the Custom Iterator in a Loop

With the iterator in place, client code can walk the Playlist without ever touching the underlying array.

**java**

```java
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Playlist playlist = new Playlist();
        playlist.addSong("Song A");
        playlist.addSong("Song B");
        playlist.addSong("Song C");

        Iterator<String> it = playlist.createIterator();
        while (it.hasNext()) {
            String song = it.next();
            System.out.println(song);
        }
    }
}

class Playlist {
    private List<String> songs = new ArrayList<>();

    void addSong(String song) {
        songs.add(song);
    }

    Iterator<String> createIterator() {
        return new PlaylistIterator(songs);
    }

    private static class PlaylistIterator implements Iterator<String> {
        private final List<String> songs;
        private int position = 0;

        PlaylistIterator(List<String> songs) {
            this.songs = songs;
        }

        public boolean hasNext() {
            return position < songs.size();
        }

        public String next() {
            String song = songs.get(position);
            position += 1;
            return song;
        }
    }
}
```

**python**

```python
class Playlist:
    def __init__(self):
        self.songs = []

    def add_song(self, song):
        self.songs.append(song)

    def create_iterator(self):
        return PlaylistIterator(self.songs)


class PlaylistIterator:
    def __init__(self, songs):
        self.songs = songs
        self.position = 0

    def has_next(self):
        return self.position < len(self.songs)

    def next(self):
        song = self.songs[self.position]
        self.position += 1
        return song


def main():
    playlist = Playlist()
    playlist.add_song('Song A')
    playlist.add_song('Song B')
    playlist.add_song('Song C')

    it = playlist.create_iterator()
    while it.has_next():
        song = it.next()
        print(song)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

using namespace std;

class Iterator {
public:
    virtual bool hasNext() = 0;
    virtual string next() = 0;
    virtual ~Iterator() = default;
};

class PlaylistIterator : public Iterator {
private:
    vector<string> songs;
    int position = 0;

public:
    PlaylistIterator(vector<string> songs) : songs(songs) {}

    bool hasNext() override {
        return position < (int)songs.size();
    }

    string next() override {
        string song = songs[position];
        position += 1;
        return song;
    }
};

class Playlist {
private:
    vector<string> songs;

public:
    void addSong(string song) {
        songs.push_back(song);
    }

    Iterator* createIterator() {
        return new PlaylistIterator(songs);
    }
};

int main() {
    Playlist playlist;
    playlist.addSong("Song A");
    playlist.addSong("Song B");
    playlist.addSong("Song C");

    Iterator* it = playlist.createIterator();
    while (it->hasNext()) {
        string song = it->next();
        cout << song << endl;
    }
    delete it;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

interface IIterator<T>
{
    bool HasNext();
    T Next();
}

class Playlist
{
    private List<string> songs = new List<string>();

    public void AddSong(string song)
    {
        songs.Add(song);
    }

    public IIterator<string> CreateIterator()
    {
        return new PlaylistIterator(songs);
    }

    private class PlaylistIterator : IIterator<string>
    {
        private readonly List<string> songs;
        private int position = 0;

        public PlaylistIterator(List<string> songs)
        {
            this.songs = songs;
        }

        public bool HasNext()
        {
            return position < songs.Count;
        }

        public string Next()
        {
            string song = songs[position];
            position += 1;
            return song;
        }
    }
}

class Program
{
    static void Main(string[] args)
    {
        Playlist playlist = new Playlist();
        playlist.AddSong("Song A");
        playlist.AddSong("Song B");
        playlist.AddSong("Song C");

        IIterator<string> it = playlist.CreateIterator();
        while (it.HasNext())
        {
            string song = it.Next();
            Console.WriteLine(song);
        }
    }
}
```

**go**

```go
package main

import "fmt"

type Iterator interface {
	HasNext() bool
	Next() string
}

type PlaylistIterator struct {
	songs    []string
	position int
}

func (p *PlaylistIterator) HasNext() bool {
	return p.position < len(p.songs)
}

func (p *PlaylistIterator) Next() string {
	song := p.songs[p.position]
	p.position += 1
	return song
}

type Playlist struct {
	songs []string
}

func (p *Playlist) AddSong(song string) {
	p.songs = append(p.songs, song)
}

func (p *Playlist) CreateIterator() Iterator {
	return &PlaylistIterator{songs: p.songs}
}

func main() {
	playlist := &Playlist{}
	playlist.AddSong("Song A")
	playlist.AddSong("Song B")
	playlist.AddSong("Song C")

	it := playlist.CreateIterator()
	for it.HasNext() {
		song := it.Next()
		fmt.Println(song)
	}
}
```

If the Playlist were rewritten tomorrow to store songs in a linked list instead of an array, none of this client code would need to change.

Only the internals of PlaylistIterator would need updating, because it is the only piece that ever touched the storage details.

---

#### Walking the Collection, Step by Step

The diagram below shows the shape of every one of these loops: the client only ever talks to the iterator, and the iterator is the only party that ever talks to the raw storage.

![Client code calling hasNext and next on an iterator, which internally walks an array, linked list, or tree, without the client seeing that internal structure](../images/iterator/1783494831705-55688243.png)

From the client side, an array, a linked list, and a tree are indistinguishable. Each one just answers hasNext and next.

---

## 6. How Built-in Language Constructs Use This Same Idea

Most languages do not make developers write hasNext and next by hand for their own loops. They standardize the contract and wire a loop keyword directly into it.

![JavaScript Symbol.iterator, Python dunder iter and dunder next, and Java Iterable and Iterator all implementing the same underlying iterator contract](../images/iterator/1783499539380-111467624.png)

#### JavaScript: the Iterable Protocol and for-of

An object becomes iterable in JavaScript by implementing a method named Symbol.iterator, which returns an iterator object with a next method.

That next method returns an object shaped like value and done, instead of using a separate hasNext call.

#### Python: __iter__, __next__, and StopIteration

Python asks an object for __iter__, which returns an iterator implementing __next__.

Instead of a boolean hasNext, Python simply raises a StopIteration exception from __next__ once there is nothing left, and the for loop catches that signal automatically.

#### Java: the Iterable and Iterator Interfaces

Java standardizes this through two interfaces from java.util and java.lang: Iterable, with a single method iterator, and Iterator, with hasNext and next.

Any class implementing Iterable can be used directly inside a for-each loop, because the compiler quietly calls iterator, hasNext, and next behind the scenes.

**java**

```java
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Playlist playlist = new Playlist();
        playlist.addSong("Song A");
        playlist.addSong("Song B");

        for (String song : playlist) {
            System.out.println(song);
        }
    }
}

class Playlist implements Iterable<String> {
    private List<String> songs = new ArrayList<>();

    void addSong(String song) {
        songs.add(song);
    }

    public Iterator<String> iterator() {
        return songs.iterator();
    }
}
```

**python**

```python
class Playlist:
    def __init__(self):
        self.songs = []

    def add_song(self, song):
        self.songs.append(song)

    def __iter__(self):
        return iter(self.songs)


def main():
    playlist = Playlist()
    playlist.add_song('Song A')
    playlist.add_song('Song B')

    for song in playlist:
        print(song)


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

using namespace std;

class Playlist {
private:
    vector<string> songs;

public:
    void addSong(string song) {
        songs.push_back(song);
    }

    vector<string>::iterator begin() {
        return songs.begin();
    }

    vector<string>::iterator end() {
        return songs.end();
    }
};

int main() {
    Playlist playlist;
    playlist.addSong("Song A");
    playlist.addSong("Song B");

    for (string song : playlist) {
        cout << song << endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections;
using System.Collections.Generic;

class Playlist : IEnumerable<string>
{
    private List<string> songs = new List<string>();

    public void AddSong(string song)
    {
        songs.Add(song);
    }

    public IEnumerator<string> GetEnumerator()
    {
        return songs.GetEnumerator();
    }

    IEnumerator IEnumerable.GetEnumerator()
    {
        return GetEnumerator();
    }
}

class Program
{
    static void Main(string[] args)
    {
        Playlist playlist = new Playlist();
        playlist.AddSong("Song A");
        playlist.AddSong("Song B");

        foreach (string song in playlist)
        {
            Console.WriteLine(song);
        }
    }
}
```

**go**

```go
package main

import "fmt"

type Playlist struct {
	songs []string
}

func (p *Playlist) AddSong(song string) {
	p.songs = append(p.songs, song)
}

func (p *Playlist) Iterator() <-chan string {
	ch := make(chan string)
	go func() {
		for _, song := range p.songs {
			ch <- song
		}
		close(ch)
	}()
	return ch
}

func main() {
	playlist := &Playlist{}
	playlist.AddSong("Song A")
	playlist.AddSong("Song B")

	for song := range playlist.Iterator() {
		fmt.Println(song)
	}
}
```

Notice that the client loop looks identical across all three languages: for-of, for, and for-each. Each one is quietly running hasNext and next underneath, using whatever name the language gives those steps.

---

## 7. Worked Example: Iterating a Binary Search Tree

Arrays and linked lists are the easy cases. A tree is where the value of the Iterator pattern becomes obvious, because the traversal logic is genuinely more involved.

An in-order traversal of a binary search tree visits nodes in ascending sorted order, but that traversal is naturally recursive. An iterator needs to expose it one step at a time instead.

#### The Trick: an Explicit Stack

A BST iterator keeps its own stack of nodes and pushes left children as it descends, which lets it pause between calls to next instead of running the whole recursion in one shot.

![Binary search tree iterator using an explicit stack to descend left children, then popping a node and pushing the left spine of its right child](../images/iterator/1783499541253-893995619.png)

**java**

```java
import java.util.ArrayDeque;
import java.util.Deque;

public class Main {
    public static void main(String[] args) {
        Node root = new Node(5);
        root.left = new Node(3);
        root.right = new Node(8);
        root.left.left = new Node(1);
        root.left.right = new Node(4);
        root.right.left = new Node(7);
        root.right.right = new Node(9);

        BSTIterator it = new BSTIterator(root);
        while (it.hasNext()) {
            System.out.println(it.next());
        }
    }
}

class Node {
    int value;
    Node left;
    Node right;

    Node(int value) {
        this.value = value;
    }
}

class BSTIterator {
    private final Deque<Node> stack = new ArrayDeque<>();

    BSTIterator(Node root) {
        pushLeft(root);
    }

    private void pushLeft(Node node) {
        while (node != null) {
            stack.push(node);
            node = node.left;
        }
    }

    boolean hasNext() {
        return !stack.isEmpty();
    }

    int next() {
        Node node = stack.pop();
        if (node.right != null) {
            pushLeft(node.right);
        }
        return node.value;
    }
}
```

**python**

```python
class Node:
    def __init__(self, value):
        self.value = value
        self.left = None
        self.right = None


class BSTIterator:
    def __init__(self, root):
        self.stack = []
        self._push_left(root)

    def _push_left(self, node):
        while node is not None:
            self.stack.append(node)
            node = node.left

    def has_next(self):
        return len(self.stack) > 0

    def next(self):
        node = self.stack.pop()
        if node.right is not None:
            self._push_left(node.right)
        return node.value


def main():
    root = Node(5)
    root.left = Node(3)
    root.right = Node(8)
    root.left.left = Node(1)
    root.left.right = Node(4)
    root.right.left = Node(7)
    root.right.right = Node(9)

    it = BSTIterator(root)
    while it.has_next():
        print(it.next())


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <stack>

using namespace std;

struct Node {
    int value;
    Node* left;
    Node* right;

    Node(int value) : value(value), left(nullptr), right(nullptr) {}
};

class BSTIterator {
private:
    stack<Node*> nodeStack;

    void pushLeft(Node* node) {
        while (node != nullptr) {
            nodeStack.push(node);
            node = node->left;
        }
    }

public:
    BSTIterator(Node* root) {
        pushLeft(root);
    }

    bool hasNext() {
        return !nodeStack.empty();
    }

    int next() {
        Node* node = nodeStack.top();
        nodeStack.pop();
        if (node->right != nullptr) {
            pushLeft(node->right);
        }
        return node->value;
    }
};

int main() {
    Node* root = new Node(5);
    root->left = new Node(3);
    root->right = new Node(8);
    root->left->left = new Node(1);
    root->left->right = new Node(4);
    root->right->left = new Node(7);
    root->right->right = new Node(9);

    BSTIterator it(root);
    while (it.hasNext()) {
        cout << it.next() << endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Node
{
    public int value;
    public Node left;
    public Node right;

    public Node(int value)
    {
        this.value = value;
    }
}

class BSTIterator
{
    private readonly Stack<Node> stack = new Stack<Node>();

    public BSTIterator(Node root)
    {
        PushLeft(root);
    }

    private void PushLeft(Node node)
    {
        while (node != null)
        {
            stack.Push(node);
            node = node.left;
        }
    }

    public bool HasNext()
    {
        return stack.Count > 0;
    }

    public int Next()
    {
        Node node = stack.Pop();
        if (node.right != null)
        {
            PushLeft(node.right);
        }
        return node.value;
    }
}

class Program
{
    static void Main(string[] args)
    {
        Node root = new Node(5);
        root.left = new Node(3);
        root.right = new Node(8);
        root.left.left = new Node(1);
        root.left.right = new Node(4);
        root.right.left = new Node(7);
        root.right.right = new Node(9);

        BSTIterator it = new BSTIterator(root);
        while (it.HasNext())
        {
            Console.WriteLine(it.Next());
        }
    }
}
```

**go**

```go
package main

import "fmt"

type Node struct {
	value int
	left  *Node
	right *Node
}

type BSTIterator struct {
	stack []*Node
}

func NewBSTIterator(root *Node) *BSTIterator {
	it := &BSTIterator{}
	it.pushLeft(root)
	return it
}

func (it *BSTIterator) pushLeft(node *Node) {
	for node != nil {
		it.stack = append(it.stack, node)
		node = node.left
	}
}

func (it *BSTIterator) HasNext() bool {
	return len(it.stack) > 0
}

func (it *BSTIterator) Next() int {
	node := it.stack[len(it.stack)-1]
	it.stack = it.stack[:len(it.stack)-1]
	if node.right != nil {
		it.pushLeft(node.right)
	}
	return node.value
}

func main() {
	root := &Node{value: 5}
	root.left = &Node{value: 3}
	root.right = &Node{value: 8}
	root.left.left = &Node{value: 1}
	root.left.right = &Node{value: 4}
	root.right.left = &Node{value: 7}
	root.right.right = &Node{value: 9}

	it := NewBSTIterator(root)
	for it.HasNext() {
		fmt.Println(it.Next())
	}
}
```

The caller never sees a stack, a left pointer, or a right pointer. It only ever calls hasNext and next, the same two calls used for the array-backed Playlist earlier.

#### The Payoff

- The same client loop shape works whether the underlying collection is an array, a linked list, or a tree.
- The traversal algorithm, however complex, is written once inside the iterator and never duplicated in client code.
- Switching the traversal order, say to pre-order instead of in-order, only means swapping the iterator implementation.

---

## 8. Comparing This to Exposing Internals Directly

It helps to lay the two approaches side by side, since the tradeoff is not purely theoretical.

| Aspect | Exposing internals directly | Using an Iterator |
|---|---|---|
| Client coupling | Client code depends on array indices, node pointers, or tree shape | Client code depends only on hasNext and next |
| Adding a new collection type | Every traversal call site needs a new branch | Only a new iterator class is needed |
| Encapsulation | Broken, internal fields are read from the outside | Preserved, internals stay private to the collection |
| Multiple simultaneous traversals | Awkward, callers must manage their own indices | Natural, each call to createIterator returns an independent cursor |
| Changing storage later | Forces changes across every caller | Only the iterator implementation changes |

**✅ Pros**

- Client code becomes storage agnostic, so the collection can change its internal representation freely.
- A uniform hasNext and next contract lets generic algorithms work over any collection that implements it.
- Multiple independent iterators can run over the same collection at once without interfering with each other.
- Built-in language loop syntax already expects this shape, so custom collections slot in naturally.

**❌ Cons**

- For a genuinely simple collection, a plain array with a for loop is more direct and needs no extra classes.
- An extra iterator object is created on every traversal, which is a small overhead in very hot loops.
- Getting external iterator state right, especially for concurrent modification, takes some care.

---

## 9. When a Custom Iterator Is Worth Writing

Not every collection needs a hand written iterator. Most languages already give arrays, lists, and maps a built-in one for free.

#### Reach for a Built-in Collection When

- The data really is just a list, set, or map, and a standard library type already models it well.
- There is no custom traversal order or filtering logic layered on top of the raw storage.
- Performance work has not identified the built-in type as a bottleneck.

#### Write a Custom Iterator When

- The underlying structure is not a flat list, such as a tree, graph, or paginated remote data source.
- The traversal needs to hide something meaningful, like lazily fetching the next page from a network call only when next is invoked.
- Multiple traversal orders need to exist side by side, such as in-order and pre-order over the same tree, without duplicating client code.
- The collection is part of a public API, where hiding the storage choice protects consumers from future internal changes.

> **A Practical Rule of Thumb**
> 
> If a piece of code loops over the same custom structure in more than one place, and that loop keeps repeating the same walk-the-pointers logic, that repetition is the signal to pull it out into an iterator.

The underlying question is always the same one this pattern was built to answer: should the code that consumes a collection know how that collection is built. Usually, the answer is no, and an iterator is the cleanest way to keep it that way.
