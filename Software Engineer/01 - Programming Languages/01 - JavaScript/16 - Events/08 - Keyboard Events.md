# Keyboard Events

*JavaScript › Events*

Source: https://algorithmxlr8.io/languages/javascript/module-16-events/js-keyboard-events

Every event covered in this module so far has mostly used click as its running example.

Keyboard events cover a completely different kind of interaction letting JavaScript react to specific keys being pressed and released rather than just a pointer clicking something.

![Pressing a key fires a sequence of keyboard events](../images/js-keyboard-events/1789453273358-328256803.png)

*This covers a fundamentally different kind of interaction than clicking*

---

## 1. keydown And keyup

keydown fires the instant a key is physically pressed down while keyup fires once that same key is released and both carry detailed information about exactly which key was involved.

> 💡 **What Are Keyboard Events?**
> 
> Keyboard events are events like keydown and keyup that fire in response to physical key presses and releases. Each one carries information about exactly which key was involved through properties like key and code along with the state of any modifier keys held at the same time.

![keydown fires on press while keyup fires on release](../images/js-keyboard-events/1789453274074-730390784.png)

*Together they bracket the full duration a key is held*

```javascript
// input.addEventListener("keydown", (event) => console.log("pressed:", event.key));
console.log("keydown fires the instant a key is physically pressed down");
```

---

## 2. event.key Versus event.code

event.key reports the actual character or named key produced while event.code reports the physical key's position on the keyboard regardless of what character it actually types.

![key reports the actual character while code reports physical position](../images/js-keyboard-events/1789453274678-518660237.png)

*The two can genuinely differ especially with different keyboard layouts*

```javascript
function describeKey(key, code) {
    console.log("key:", key, "code:", code);
}
describeKey("a", "KeyA");
describeKey("Enter", "Enter");
describeKey("A", "KeyA"); // shift held changes key but not the physical code
```

---

## 3. Checking Modifier Keys

Every keyboard event carries boolean properties reporting whether shift control alt or the meta key were held down at that exact moment which is essential for detecting a keyboard shortcut.

![Every keyboard event reports the state of common modifier keys](../images/js-keyboard-events/1789453275278-309271984.png)

*This is essential for detecting a real keyboard shortcut correctly*

```javascript
function isSaveShortcut(event) {
    return (event.ctrlKey || event.metaKey) && event.key === "s";
}
console.log(isSaveShortcut({ ctrlKey: true, metaKey: false, key: "s" }));
console.log(isSaveShortcut({ ctrlKey: false, metaKey: false, key: "s" }));
```

---

## 4. Preventing A Key's Default Behavior

preventDefault covered earlier in this module works on keyboard events too and is commonly used to stop a browser's own shortcut from firing while a custom one takes over instead.

```javascript
// document.addEventListener("keydown", (event) => { if (event.key === "s" && event.ctrlKey) event.preventDefault(); });
console.log("preventDefault stops a browser's default handling for a specific keyboard shortcut");
```

> **Overriding Browser Shortcuts Can Surprise Users**
> 
> Preventing a well known browser shortcut like save or find can feel jarring to a user if the replacement behavior isn't clearly communicated so this should be done deliberately rather than by accident.

---

## 5. Handling Repeated Key Presses

event.repeat reports whether a keydown event fired because a key is being held down continuously rather than freshly pressed which matters for avoiding duplicate handling of a single sustained press.

```javascript
function handleKeydown(event) {
    if (event.repeat) {
        console.log("this is a repeated fire from holding the key down");
    } else {
        console.log("this is the initial press");
    }
}
handleKeydown({ repeat: false });
handleKeydown({ repeat: true });
```

> 💡 **An Analogy For Keyboard Events**
> 
> Keyboard events are like a doorbell reporting both the exact button pressed and whether someone is leaning on it continuously rather than a single quick press. That extra detail lets a response distinguish a sustained action from a brief one.

---

## 6. The Older keypress Event

keypress used to exist alongside keydown and keyup but is now deprecated since it never fired reliably for every kind of key which is exactly why keydown is the standard modern choice.

```javascript
console.log("keypress is deprecated in favor of keydown for detecting key presses reliably");
```

---

## 7. Detecting Multiple Keys Held Together

Tracking a set of currently held keys across separate keydown and keyup events makes it possible to detect a combination like two arrow keys pressed together rather than just a single key at a time.

```javascript
let heldKeys = new Set();
function onKeydown(key) { heldKeys.add(key); }
function onKeyup(key) { heldKeys.delete(key); }
onKeydown("ArrowUp");
onKeydown("ArrowRight");
console.log("keys currently held:", Array.from(heldKeys));
```

---

## 8. A Quick Reference Table

| Piece | Reports |
|---|---|
| keydown and keyup | the moment a key is pressed and released |
| event.key | the actual character or named key produced |
| event.code | the physical key's position regardless of what it types |
| shiftKey ctrlKey altKey metaKey | whether a specific modifier key was held at that moment |

---

## 9. Common Mistakes

- Confusing event.key with event.code and getting unexpected results across keyboard layouts
- Forgetting to check event.repeat and handling a held key press multiple times unintentionally
- Overriding a familiar browser shortcut without clearly communicating the new behavior
- Checking only ctrlKey and missing metaKey needed for the equivalent shortcut on some systems

---

## 10. Key Takeaways

- keydown fires on press while keyup fires on release
- event.key reports the actual character while event.code reports physical position
- Modifier key properties report whether shift control alt or meta were held at that moment
- preventDefault can override a browser's own default keyboard shortcut behavior
- event.repeat distinguishes a fresh key press from a sustained held down repeat

