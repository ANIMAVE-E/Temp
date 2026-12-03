# Memento

*Master Low Level Design › Behavioral Design Patterns*

Source: https://algorithmxlr8.io/lld/memento

Every editor has an undo button. Press it enough times and the document crawls back through every change you made, word by word, until it looks like it did an hour ago.

That behavior looks simple from the outside. Underneath, something has to remember what the document looked like at each point in time, and hand that memory back on request.

The tricky part is doing this without turning every object into an open book. The text editor should not have to expose its cursor position, its formatting runs, and its internal buffer just so some history manager can copy them out.

Memento solves exactly this problem. It lets an object save and restore its own state while keeping that state private from everyone else.

> Memento captures an object's internal state in a sealed snapshot, so that state can be restored later without any other object being able to read or modify it.

The pattern shows up anywhere you need undo, redo, checkpoints, or rollback: text editors, drawing tools, game saves, database transactions, form wizards. Anywhere "go back to how things were" matters.

It belongs to the behavioral family of design patterns, alongside things like Command and Observer, because it is about how objects coordinate over time rather than how they are built or structured.

By the end of this lesson you should be able to spot when Memento fits a problem, implement it cleanly in any of a few languages, and reason about when the memory cost is worth paying.

## 1. Undo without breaking encapsulation

Say you are building a text editor. The core object, call it the document, holds the text, the cursor position, and maybe the selected font.

![Document keeps private state, choosing between exposing getters and setters that leak internal fields, or creating an opaque memento handed to the history manager](../images/memento/1783499584894-656914823.png)

You want an undo feature. The obvious first instinct is to have some history manager reach into the document, read its fields, and stash a copy.

#### Why the obvious approach hurts

- The document has to make its internal fields public, or add getters for every single one, just so the history manager can read them.
- Any future field you add to the document (say, a zoom level) forces you to update the history manager too.
- The history manager now understands the internal shape of the document, so the two classes are tightly coupled.
- Nothing stops other code from grabbing that same internal state and mutating it in ways the document never agreed to.

You want a design where the document is the only thing that ever reads or writes its own internals. Everyone else just gets a sealed box back.

> **The core tension**
> 
> You need to save state that lives outside the object (so it can be restored later), but you cannot let that state leak out in a form anyone can inspect or tamper with.

That sealed box is the memento. It is opaque to everyone except the object that created it.

#### A note on encapsulation

Encapsulation is not just about hiding fields for tidiness. It is what lets the document change its internal representation later without breaking the undo feature, or anything else that depends on it.

If the history manager depended on specific field names or types, refactoring the document would mean also refactoring the history manager. Memento removes that dependency entirely.

## 2. The three roles

Memento is a small pattern, just three participants, and each one has exactly one job.

#### Originator

The object whose state matters. It knows how to package its own state into a memento, and later knows how to unpack a memento and restore itself to that state.

#### Memento

A snapshot of the originator's state at one moment. It is a passive value object. It exposes nothing to the outside world except maybe a label or a timestamp for display purposes.

#### Caretaker

The object that holds onto mementos over time, usually in a stack or a list. It decides when to ask the originator to save, and when to hand a memento back for restoring. It never looks inside a memento.

![Originator produces a memento, the caretaker stores it without inspecting it, and later hands it back so the originator can restore its own state](../images/memento/1783494827304-865015568.png)

The caretaker is like a coat check. It hands you a ticket for your coat, and later exchanges that ticket for the coat back. It never opens the coat and inspects what is in the pockets.

> 🧪 **Coat check analogy**
> 
> The originator is the coat owner. The memento is the coat, sealed in a bag. The caretaker is the person at the counter who stores bagged coats on a rack and returns the right one when you show your ticket, never once looking inside the bag.

#### Why three roles, and not two

You could imagine collapsing the memento into the caretaker, letting the caretaker hold the raw state directly. That is exactly the design this pattern avoids.

Keeping the memento as its own object is what makes the state opaque. Without it, the caretaker would need direct access to the originator's fields, which is the very coupling the pattern exists to prevent.

## 3. Implementing the memento

The trick to keeping a memento opaque is access control, not obfuscation. Most languages give you a clean way to do this.

#### A narrow public surface

The memento class exposes almost nothing publicly. Only the originator, often through a private or package-level constructor, is allowed to reach in and read the saved fields.

#### Immutability

Once created, a memento should never change. If the caretaker or anyone else could mutate it, restoring from it would become unreliable.

**javascript**

```javascript
class EditorMemento {
  // Fields are conventionally private; only Editor is meant to read them.
  #text;
  #cursor;

  constructor(text, cursor) {
    this.#text = text;
    this.#cursor = cursor;
  }

  // Package-private access point: only Editor calls this.
  _getState() {
    return { text: this.#text, cursor: this.#cursor };
  }
}

class Editor {
  #text = '';
  #cursor = 0;

  type(chars) {
    this.#text = this.#text.slice(0, this.#cursor) + chars + this.#text.slice(this.#cursor);
    this.#cursor += chars.length;
  }

  save() {
    // Originator builds its own memento; nobody else can construct one meaningfully.
    return new EditorMemento(this.#text, this.#cursor);
  }

  restore(memento) {
    const { text, cursor } = memento._getState();
    this.#text = text;
    this.#cursor = cursor;
  }

  get text() { return this.#text; }
}
```

**python**

```python
class EditorMemento:
    def __init__(self, text, cursor):
        # Leading underscore signals "internal, do not touch"
        self._text = text
        self._cursor = cursor

    def _get_state(self):
        return self._text, self._cursor


class Editor:
    def __init__(self):
        self._text = ""
        self._cursor = 0

    def type(self, chars):
        self._text = self._text[:self._cursor] + chars + self._text[self._cursor:]
        self._cursor += len(chars)

    def save(self):
        return EditorMemento(self._text, self._cursor)

    def restore(self, memento):
        self._text, self._cursor = memento._get_state()

    @property
    def text(self):
        return self._text


if __name__ == "__main__":
    editor = Editor()
    editor.type("Hello")
    saved = editor.save()

    editor.type(", world")
    print(editor.text)  # Hello, world

    editor.restore(saved)
    print(editor.text)  # Hello
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Editor editor = new Editor();
        editor.type("Hello");
        EditorMemento saved = editor.save();

        editor.type(", world");
        System.out.println(editor.getText()); // Hello, world

        editor.restore(saved);
        System.out.println(editor.getText()); // Hello
    }
}

final class EditorMemento {
    private final String text;
    private final int cursor;

    // Package-private constructor: only Editor (same package) can create one.
    EditorMemento(String text, int cursor) {
        this.text = text;
        this.cursor = cursor;
    }

    String getText() { return text; }
    int getCursor() { return cursor; }
}

class Editor {
    private String text = "";
    private int cursor = 0;

    void type(String chars) {
        text = text.substring(0, cursor) + chars + text.substring(cursor);
        cursor += chars.length();
    }

    EditorMemento save() {
        return new EditorMemento(text, cursor);
    }

    void restore(EditorMemento memento) {
        this.text = memento.getText();
        this.cursor = memento.getCursor();
    }

    String getText() { return text; }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>

class EditorMemento {
private:
    std::string text;
    int cursor;

    // Only Editor can create one, via the friend declaration below
    EditorMemento(const std::string& text, int cursor) : text(text), cursor(cursor) {}

    friend class Editor;

public:
    std::string getText() const { return text; }
    int getCursor() const { return cursor; }
};

class Editor {
private:
    std::string text;
    int cursor = 0;

public:
    void type(const std::string& chars) {
        text = text.substr(0, cursor) + chars + text.substr(cursor);
        cursor += static_cast<int>(chars.size());
    }

    EditorMemento save() const {
        return EditorMemento(text, cursor);
    }

    void restore(const EditorMemento& memento) {
        text = memento.getText();
        cursor = memento.getCursor();
    }

    std::string getText() const { return text; }
};

int main() {
    Editor editor;
    editor.type("Hello");
    EditorMemento saved = editor.save();

    editor.type(", world");
    std::cout << editor.getText() << std::endl; // Hello, world

    editor.restore(saved);
    std::cout << editor.getText() << std::endl; // Hello
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Editor editor = new Editor();
        editor.Type("Hello");
        EditorMemento saved = editor.Save();

        editor.Type(", world");
        Console.WriteLine(editor.GetText());

        editor.Restore(saved);
        Console.WriteLine(editor.GetText());
    }
}

class EditorMemento
{
    private readonly string text;
    private readonly int cursor;

    internal EditorMemento(string text, int cursor)
    {
        this.text = text;
        this.cursor = cursor;
    }

    internal string GetText() { return text; }
    internal int GetCursor() { return cursor; }
}

class Editor
{
    private string text = "";
    private int cursor = 0;

    public void Type(string chars)
    {
        text = text.Substring(0, cursor) + chars + text.Substring(cursor);
        cursor += chars.Length;
    }

    public EditorMemento Save()
    {
        return new EditorMemento(text, cursor);
    }

    public void Restore(EditorMemento memento)
    {
        this.text = memento.GetText();
        this.cursor = memento.GetCursor();
    }

    public string GetText() { return text; }
}

```

**go**

```go
package main

import "fmt"

type EditorMemento struct {
	text   string
	cursor int
}

func newEditorMemento(text string, cursor int) *EditorMemento {
	return &EditorMemento{text: text, cursor: cursor}
}

func (m *EditorMemento) GetText() string { return m.text }
func (m *EditorMemento) GetCursor() int  { return m.cursor }

type Editor struct {
	text   string
	cursor int
}

func (e *Editor) Type(chars string) {
	e.text = e.text[:e.cursor] + chars + e.text[e.cursor:]
	e.cursor += len(chars)
}

func (e *Editor) Save() *EditorMemento {
	return newEditorMemento(e.text, e.cursor)
}

func (e *Editor) Restore(memento *EditorMemento) {
	e.text = memento.GetText()
	e.cursor = memento.GetCursor()
}

func (e *Editor) GetText() string { return e.text }

func main() {
	editor := &Editor{}
	editor.Type("Hello")
	saved := editor.Save()

	editor.Type(", world")
	fmt.Println(editor.GetText())

	editor.Restore(saved)
	fmt.Println(editor.GetText())
}

```

Notice the memento never exposes a public setter. The only way to build one is through the originator, and the only way to read one is through a method the originator itself calls.

> **Language note**
> 
> Java and C# often use a nested private class or a package-private constructor. JavaScript can use private class fields. Python leans on the underscore convention since true privacy is not enforced by the language.

#### Testing mementos

A good sanity check is a round-trip test: save a memento, mutate the originator heavily, restore from the memento, and assert the originator matches its pre-mutation state exactly.

If that round trip ever fails, either the save method is missing a field or the restore method is not writing one back, both easy mistakes to make as an originator grows more fields over time.

> **Watch for missed fields**
> 
> The most common bug in a hand-written memento is adding a new field to the originator and forgetting to include it in both save and restore. A round-trip test catches this immediately.

## 4. The caretaker's job

The caretaker is deliberately dumb. It does not know what a memento contains, and it should never try to find out.

![Caretaker holding a stack of mementos, pushing a new memento on save and popping the top one back to the originator on undo](../images/memento/1783499586958-565833283.png)

#### What the caretaker does

1. Asks the originator to save a memento at the right moments (after a meaningful change, not after every keystroke).
2. Stores mementos in an ordered structure, usually two stacks: one for undo history, one for redo history.
3. Hands a memento back to the originator when the user asks to undo or redo.
4. Enforces any limits, such as capping history at the last 50 snapshots.

#### What the caretaker never does

- Read fields out of a memento.
- Modify a memento after it is created.
- Construct a memento itself, that is the originator's job.

This separation is what keeps the pattern honest. The caretaker manages timing and storage. The originator owns meaning.

#### Multiple caretakers, one originator

Nothing stops an application from having more than one caretaker watching the same originator, say, an undo stack and a separate autosave list.

Because the originator only ever exposes save and restore, adding a second caretaker costs nothing extra on the originator's side.

## 5. A worked example: undo and redo in a text editor

Let's wire the Editor from earlier into a full undo and redo flow using a caretaker with two stacks.

![Editor state changes push onto the undo stack, undo pops a memento to restore previous state and pushes onto the redo stack, redo pops it back](../images/memento/1783499588783-285502010.png)

#### The flow

1. Before each edit, the caretaker asks the editor to save a memento onto the undo stack.
2. On undo, the caretaker pops the undo stack, restores the editor to that state, and pushes the editor's current state onto the redo stack first.
3. On redo, the caretaker pops the redo stack and restores that state, pushing the current one back onto the undo stack.

**javascript**

```javascript
class History {
  #undoStack = [];
  #redoStack = [];

  constructor(editor) {
    this.editor = editor;
  }

  recordBeforeEdit() {
    this.#undoStack.push(this.editor.save());
    this.#redoStack = []; // new edit invalidates redo history
  }

  undo() {
    if (this.#undoStack.length === 0) return;
    this.#redoStack.push(this.editor.save());
    const memento = this.#undoStack.pop();
    this.editor.restore(memento);
  }

  redo() {
    if (this.#redoStack.length === 0) return;
    this.#undoStack.push(this.editor.save());
    const memento = this.#redoStack.pop();
    this.editor.restore(memento);
  }
}

// Usage
const editor = new Editor();
const history = new History(editor);

history.recordBeforeEdit();
editor.type('Hello');

history.recordBeforeEdit();
editor.type(', world');

console.log(editor.text); // "Hello, world"
history.undo();
console.log(editor.text); // "Hello"
history.redo();
console.log(editor.text); // "Hello, world"
```

**python**

```python
# Restated from the Editor/EditorMemento shown earlier in this
# topic, included here so this example can run on its own
class EditorMemento:
    def __init__(self, text, cursor):
        self._text = text
        self._cursor = cursor

    def _get_state(self):
        return self._text, self._cursor


class Editor:
    def __init__(self):
        self._text = ""
        self._cursor = 0

    def type(self, chars):
        self._text = self._text[:self._cursor] + chars + self._text[self._cursor:]
        self._cursor += len(chars)

    def save(self):
        return EditorMemento(self._text, self._cursor)

    def restore(self, memento):
        self._text, self._cursor = memento._get_state()

    @property
    def text(self):
        return self._text


class History:
    def __init__(self, editor):
        self.editor = editor
        self._undo_stack = []
        self._redo_stack = []

    def record_before_edit(self):
        self._undo_stack.append(self.editor.save())
        self._redo_stack.clear()

    def undo(self):
        if not self._undo_stack:
            return
        self._redo_stack.append(self.editor.save())
        memento = self._undo_stack.pop()
        self.editor.restore(memento)

    def redo(self):
        if not self._redo_stack:
            return
        self._undo_stack.append(self.editor.save())
        memento = self._redo_stack.pop()
        self.editor.restore(memento)


if __name__ == "__main__":
    editor = Editor()
    history = History(editor)

    history.record_before_edit()
    editor.type("Hello")

    history.record_before_edit()
    editor.type(", world")

    print(editor.text)  # Hello, world
    history.undo()
    print(editor.text)  # Hello
    history.redo()
    print(editor.text)  # Hello, world
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Editor editor = new Editor();
        History history = new History(editor);

        history.recordBeforeEdit();
        editor.type("Hello");

        history.recordBeforeEdit();
        editor.type(", world");

        System.out.println(editor.getText()); // Hello, world
        history.undo();
        System.out.println(editor.getText()); // Hello
        history.redo();
        System.out.println(editor.getText()); // Hello, world
    }
}

// Restated from the Editor/EditorMemento shown earlier in this
// topic, included here so this example can run on its own
final class EditorMemento {
    private final String text;
    private final int cursor;

    EditorMemento(String text, int cursor) {
        this.text = text;
        this.cursor = cursor;
    }

    String getText() { return text; }
    int getCursor() { return cursor; }
}

class Editor {
    private String text = "";
    private int cursor = 0;

    void type(String chars) {
        text = text.substring(0, cursor) + chars + text.substring(cursor);
        cursor += chars.length();
    }

    EditorMemento save() {
        return new EditorMemento(text, cursor);
    }

    void restore(EditorMemento memento) {
        this.text = memento.getText();
        this.cursor = memento.getCursor();
    }

    String getText() { return text; }
}

class History {
    private final Editor editor;
    private final java.util.Deque<EditorMemento> undoStack = new java.util.ArrayDeque<>();
    private final java.util.Deque<EditorMemento> redoStack = new java.util.ArrayDeque<>();

    History(Editor editor) {
        this.editor = editor;
    }

    void recordBeforeEdit() {
        undoStack.push(editor.save());
        redoStack.clear();
    }

    void undo() {
        if (undoStack.isEmpty()) return;
        redoStack.push(editor.save());
        EditorMemento memento = undoStack.pop();
        editor.restore(memento);
    }

    void redo() {
        if (redoStack.isEmpty()) return;
        undoStack.push(editor.save());
        EditorMemento memento = redoStack.pop();
        editor.restore(memento);
    }
}

```

**cpp**

```cpp
// Restated from the Editor/EditorMemento shown earlier in this
// topic, included here so this example can run on its own
#include <iostream>
#include <string>
#include <stack>

class EditorMemento {
private:
    std::string text;
    int cursor;

    EditorMemento(const std::string& text, int cursor) : text(text), cursor(cursor) {}

    friend class Editor;

public:
    std::string getText() const { return text; }
    int getCursor() const { return cursor; }
};

class Editor {
private:
    std::string text;
    int cursor = 0;

public:
    void type(const std::string& chars) {
        text = text.substr(0, cursor) + chars + text.substr(cursor);
        cursor += static_cast<int>(chars.size());
    }

    EditorMemento save() const {
        return EditorMemento(text, cursor);
    }

    void restore(const EditorMemento& memento) {
        text = memento.getText();
        cursor = memento.getCursor();
    }

    std::string getText() const { return text; }
};

class History {
private:
    Editor& editor;
    std::stack<EditorMemento> undoStack;
    std::stack<EditorMemento> redoStack;

public:
    explicit History(Editor& editor) : editor(editor) {}

    void recordBeforeEdit() {
        undoStack.push(editor.save());
        while (!redoStack.empty()) redoStack.pop();
    }

    void undo() {
        if (undoStack.empty()) return;
        redoStack.push(editor.save());
        EditorMemento memento = undoStack.top();
        undoStack.pop();
        editor.restore(memento);
    }

    void redo() {
        if (redoStack.empty()) return;
        undoStack.push(editor.save());
        EditorMemento memento = redoStack.top();
        redoStack.pop();
        editor.restore(memento);
    }
};

int main() {
    Editor editor;
    History history(editor);

    history.recordBeforeEdit();
    editor.type("Hello");

    history.recordBeforeEdit();
    editor.type(", world");

    std::cout << editor.getText() << std::endl; // Hello, world
    history.undo();
    std::cout << editor.getText() << std::endl; // Hello
    history.redo();
    std::cout << editor.getText() << std::endl; // Hello, world
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    public static void Main(string[] args)
    {
        Editor editor = new Editor();
        History history = new History(editor);

        history.RecordBeforeEdit();
        editor.Type("Hello");

        history.RecordBeforeEdit();
        editor.Type(", world");

        Console.WriteLine(editor.GetText());
        history.Undo();
        Console.WriteLine(editor.GetText());
        history.Redo();
        Console.WriteLine(editor.GetText());
    }
}

class EditorMemento
{
    private readonly string text;
    private readonly int cursor;

    internal EditorMemento(string text, int cursor)
    {
        this.text = text;
        this.cursor = cursor;
    }

    internal string GetText() { return text; }
    internal int GetCursor() { return cursor; }
}

class Editor
{
    private string text = "";
    private int cursor = 0;

    public void Type(string chars)
    {
        text = text.Substring(0, cursor) + chars + text.Substring(cursor);
        cursor += chars.Length;
    }

    public EditorMemento Save()
    {
        return new EditorMemento(text, cursor);
    }

    public void Restore(EditorMemento memento)
    {
        this.text = memento.GetText();
        this.cursor = memento.GetCursor();
    }

    public string GetText() { return text; }
}

class History
{
    private readonly Editor editor;
    private readonly Stack<EditorMemento> undoStack = new Stack<EditorMemento>();
    private readonly Stack<EditorMemento> redoStack = new Stack<EditorMemento>();

    public History(Editor editor)
    {
        this.editor = editor;
    }

    public void RecordBeforeEdit()
    {
        undoStack.Push(editor.Save());
        redoStack.Clear();
    }

    public void Undo()
    {
        if (undoStack.Count == 0) return;
        redoStack.Push(editor.Save());
        EditorMemento memento = undoStack.Pop();
        editor.Restore(memento);
    }

    public void Redo()
    {
        if (redoStack.Count == 0) return;
        undoStack.Push(editor.Save());
        EditorMemento memento = redoStack.Pop();
        editor.Restore(memento);
    }
}

```

**go**

```go
package main

import "fmt"

type EditorMemento struct {
	text   string
	cursor int
}

func newEditorMemento(text string, cursor int) *EditorMemento {
	return &EditorMemento{text: text, cursor: cursor}
}

func (m *EditorMemento) GetText() string { return m.text }
func (m *EditorMemento) GetCursor() int  { return m.cursor }

type Editor struct {
	text   string
	cursor int
}

func (e *Editor) Type(chars string) {
	e.text = e.text[:e.cursor] + chars + e.text[e.cursor:]
	e.cursor += len(chars)
}

func (e *Editor) Save() *EditorMemento {
	return newEditorMemento(e.text, e.cursor)
}

func (e *Editor) Restore(memento *EditorMemento) {
	e.text = memento.GetText()
	e.cursor = memento.GetCursor()
}

func (e *Editor) GetText() string { return e.text }

type History struct {
	editor    *Editor
	undoStack []*EditorMemento
	redoStack []*EditorMemento
}

func NewHistory(editor *Editor) *History {
	return &History{editor: editor}
}

func (h *History) RecordBeforeEdit() {
	h.undoStack = append(h.undoStack, h.editor.Save())
	h.redoStack = nil
}

func (h *History) Undo() {
	if len(h.undoStack) == 0 {
		return
	}
	h.redoStack = append(h.redoStack, h.editor.Save())
	memento := h.undoStack[len(h.undoStack)-1]
	h.undoStack = h.undoStack[:len(h.undoStack)-1]
	h.editor.Restore(memento)
}

func (h *History) Redo() {
	if len(h.redoStack) == 0 {
		return
	}
	h.undoStack = append(h.undoStack, h.editor.Save())
	memento := h.redoStack[len(h.redoStack)-1]
	h.redoStack = h.redoStack[:len(h.redoStack)-1]
	h.editor.Restore(memento)
}

func main() {
	editor := &Editor{}
	history := NewHistory(editor)

	history.RecordBeforeEdit()
	editor.Type("Hello")

	history.RecordBeforeEdit()
	editor.Type(", world")

	fmt.Println(editor.GetText())
	history.Undo()
	fmt.Println(editor.GetText())
	history.Redo()
	fmt.Println(editor.GetText())
}

```

The editor never knows a History object exists. It just answers save and restore requests. The History object never peeks inside a memento, it just moves them between two stacks.

> **Clearing redo on new edits**
> 
> Notice recordBeforeEdit wipes the redo stack. Once the user makes a new change after undoing, the old redo branch no longer makes sense, the same rule most editors and version control tools follow.

## 6. The memory cost of remembering everything

Every memento is a copy of state. Keep enough of them around and that adds up fast, especially if the originator's state is large.

![Three strategies for saving state: full snapshots that are simple but large, incremental diffs that are smaller but more complex, and a capped history that bounds memory use](../images/memento/1783499590920-398357717.png)

#### Where the cost comes from

- A naive memento copies the entire object state, even if only a tiny part changed since the last snapshot.
- Long editing sessions with no cap on history can accumulate thousands of snapshots.
- Deep copies of nested structures (say, a document with embedded images) are far more expensive than copying a string.

#### Ways to keep it manageable

1. Cap the undo stack at a fixed size and drop the oldest entries once it fills up.
2. Store diffs between states instead of full copies, and replay diffs to reconstruct a snapshot on demand.
3. Snapshot at coarser granularity, after a pause in typing or after a whole action, not after every keystroke.
4. Evict less-recent mementos to disk if memory pressure becomes a real concern.

| Strategy | Memory cost | Restore speed | Complexity |
|---|---|---|---|
| Full snapshot every change | High | Fast | Low |
| Full snapshot, capped history | Medium | Fast | Low |
| Diff-based snapshots | Low | Slower, needs replay | Higher |
| Coarse-grained snapshots | Low | Fast | Medium |

There is no single right answer here. A small settings object can afford full snapshots forever. A large document editor usually needs a cap or a diff strategy.

> **Measure before optimizing**
> 
> Do not reach for diff-based mementos on day one. Start with full snapshots and a reasonable cap, then move to diffs only if profiling shows memory from history is actually a problem.

## 7. Why not just expose all the fields

It is tempting to skip the pattern entirely. Just make the document's fields public, or add getters and setters for everything, and let the history manager copy what it needs.

This works, right up until the document changes shape. Add a field, and every place that manually copies state has to be updated too, including code you may have forgotten about.

**✅ Pros**

- Memento keeps state-copying logic in exactly one place, inside the originator.
- External code can never accidentally corrupt saved state, because it never gets write access to memento internals.
- The originator is free to change its internal representation without breaking any caretaker code.
- Multiple caretakers (undo history, autosave, checkpoints) can all reuse the same save and restore methods.

**❌ Cons**

- Introduces an extra class (the memento) even for simple cases.
- Naive full-state snapshots can be memory-heavy if not managed.
- Some languages make true encapsulation of the memento awkward, relying on convention rather than enforcement.

The public-fields approach trades a small amount of short-term simplicity for long-term coupling. Memento pays a small structural cost up front to avoid that coupling entirely.

---

## 8. Real-world uses beyond text editors

Text editor undo is the classic teaching example, but the same shape of problem shows up in plenty of other systems.

#### Game saves

A save file is a memento of the entire game world at one point in time. The game engine is the originator, the save slot is the caretaker, and loading a save restores state without the save file needing to understand game logic.

#### Database transactions

A savepoint inside a transaction is conceptually a memento. The database captures enough state to roll back to that point, and the transaction manager (caretaker) decides when to roll back, without the application needing to know how rollback is implemented internally.

#### Multi-step form wizards

Each step forward can save a memento of the form state. Clicking "back" restores the previous step's memento instead of forcing the user to re-enter data.

#### Drawing and design tools

Every brush stroke or shape placement can be captured as a memento, letting a user undo one stroke at a time without the canvas exposing its raw pixel or vector buffer to a history panel.

- Game engines: save slots as sealed world-state snapshots.
- Databases: savepoints and transaction rollback.
- Form wizards: step-by-step state you can navigate back through.
- Design tools: per-action undo for strokes, shapes, and edits.
- Configuration systems: "restore previous settings" after a risky change.

## 9. Memento versus Command for undo

Memento is not the only way to build undo. Command is the other common approach, and the two solve the same user-facing problem differently.

![Command approach stores reverse logic and runs the inverse on undo, while Memento approach stores a state snapshot and restores it directly on undo](../images/memento/1783499593361-19248623.png)

#### The Command approach

Each action is wrapped in a command object that knows how to do the action and how to undo it, usually by applying the inverse operation. Undo means calling the inverse method of the last command.

#### The Memento approach

Instead of reversing an action, Memento just snapshots the state before the action and restores wholesale. There is no need to compute an inverse operation.

| Aspect | Command (inverse operations) | Memento (state snapshots) |
|---|---|---|
| Best for | Simple, easily reversible actions | Complex state that is hard to invert |
| Memory use | Usually low, stores just the operation | Can be higher, stores full or partial state |
| Implementation effort | Needs an inverse for every action | Needs a save and restore on the originator |
| Fits naturally with | Macro recording, redo logs | Checkpoints, rollback, save and load |

Some systems combine both: commands for the day-to-day undo stack, and an occasional memento as a checkpoint so a long chain of commands never has to be replayed from the very beginning.

> **Not mutually exclusive**
> 
> Choosing Memento over Command, or the reverse, is not a permanent commitment. Plenty of production undo systems use commands for common actions and fall back to a memento snapshot for anything too complex to cleanly invert.

## 10. When Memento earns its keep

Reach for Memento when an object's state genuinely needs to travel back in time, undo stacks, savepoints, checkpoints in a workflow, or rollback after a failed operation.

It is not worth the ceremony for state that never needs restoring. A stateless calculator does not need a memento. A multi-step form wizard that lets users go back and forth almost certainly does.

The real signal to watch is the memory curve. If snapshots are small or infrequent, take full copies and move on. If history grows large or state is heavy, cap the stack or switch to diffs before it becomes a problem in production.

Used well, Memento gives you undo and redo, checkpoints, and safe rollback, all without ever cracking open the object whose state you are protecting. That guarantee is worth a little extra bookkeeping.

Start simple: full snapshots, a capped stack, and a clear split between originator and caretaker. Reach for diffs or coarser granularity only once real usage tells you that memory is actually tight.
