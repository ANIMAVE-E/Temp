# Rendering Optimization

*JavaScript › Performance*

Source: https://algorithmxlr8.io/languages/javascript/module-25-performance/js-rendering-optimization

Memory optimization focused entirely on how much memory a program actually allocates without touching what happens once the screen itself needs to update.

Rendering optimization shifts focus to exactly that since every DOM change eventually costs the browser real layout and painting work that can visibly slow a page down if handled carelessly.

![A DOM change triggers layout recalculation and then a repaint](../images/js-rendering-optimization/1789586212935-667261811.png)

*Both steps cost real time the browser has to spend before pixels update*

---

## 1. Reflow And Repaint

A reflow recalculates an element's size and position on the page while a repaint redraws its actual visible pixels and a reflow is by far the more expensive of the two operations.

```javascript
let operations = {
    reflow: "recalculates size and position",
    repaint: "redraws visible pixels"
};
console.log(Object.keys(operations).length === 2);
```

---

## 2. How Reading Layout Forces A Synchronous Reflow

Reading a layout property like offsetHeight immediately after writing a style change forces the browser to recalculate layout synchronously right then instead of waiting for its normal scheduled moment.

![Reading a layout property right after writing one forces a synchronous reflow](../images/js-rendering-optimization/1789586214139-784795491.png)

*This defeats the browser's own normal batching and hurts performance*

```javascript
// element.style.width = "100px";
// let height = element.offsetHeight;
function simulateForcedReflow(writeThenRead) {
    return writeThenRead ? "forced synchronous reflow" : "normally batched reflow";
}
console.log(simulateForcedReflow(true) === "forced synchronous reflow");
```

---

## 3. Batching DOM Writes Together

Grouping several DOM writes together before letting the browser process any of them lets it collapse what would have been many separate reflows into one single combined reflow.

![Batching several DOM writes together collapses many reflows into one](../images/js-rendering-optimization/1789586215124-134171277.png)

*This is exactly the difference careful rendering optimization aims for*

```javascript
function batchWrites(writes) {
    let pending = [];
    writes.forEach(w => pending.push(w));
    let result = pending.map(w => w());
    return result;
}
let results = batchWrites([() => 1, () => 2, () => 3]);
console.log(results.length === 3);
```

> 💡 **What Is Rendering Optimization?**
> 
> Rendering optimization minimizes the layout and paint work a browser must do after a DOM change. Reading a layout property right after writing one forces an expensive synchronous reflow while batching writes together avoids that cost.

---

## 4. Using A DocumentFragment For Bulk Inserts

Building a group of new elements inside a detached DocumentFragment first and inserting that fragment once avoids triggering a separate reflow for every single individual element added.

```javascript
// let fragment = document.createDocumentFragment();
// items.forEach(item => fragment.appendChild(createElement(item)));
// container.appendChild(fragment);
function buildBatch(items) {
    return items.map(item => ({ tag: "li", text: item }));
}
let batch = buildBatch(["a", "b", "c"]);
console.log(batch.length === 3);
```

---

## 5. requestAnimationFrame For Visual Updates

requestAnimationFrame schedules a callback to run right before the browser's next repaint which lines a visual update up perfectly instead of running it at some arbitrary unrelated moment.

![requestAnimationFrame runs a callback right before the next repaint](../images/js-rendering-optimization/1789586216034-954778209.png)

*This lines a visual update up perfectly with the browser's own rendering schedule*

```javascript
console.log(typeof requestAnimationFrame);
if (typeof requestAnimationFrame !== "undefined") {
    console.log("browser environment");
} else {
    console.log("no browser requestAnimationFrame available here");
}
```

---

## 6. CSS Transforms Avoid Layout Entirely

Animating a transform or opacity property skips layout recalculation entirely since the browser can handle both purely on the compositing layer rather than touching size or position at all.

| Property | Triggers Layout |
|---|---|
| width or top | yes |
| transform or opacity | no |

> **Layout Thrashing Is The Worst Case**
> 
> Repeatedly alternating writes and layout reads in a loop causes layout thrashing where the browser is forced into a full synchronous reflow on every single iteration.

---

## 7. An Analogy For Rendering Optimization

Rendering optimization behaves like rearranging an entire room in one single planned pass rather than moving one item then immediately stepping back to check the result over and over.

> 💡 **An Analogy For Rendering Optimization**
> 
> Rendering optimization is like rearranging an entire room in one single planned pass. Moving one item then immediately stepping back to check the result over and over wastes far more effort than planning the whole layout first.

---

## 8. Virtual DOM Diffing

A framework like React keeps a lightweight virtual copy of the DOM comparing an old version against a new one and applying only the minimal set of real changes actually needed.

```javascript
function diff(oldTree, newTree) {
    let changes = [];
    Object.keys(newTree).forEach((key) => {
        if (oldTree[key] !== newTree[key]) {
            changes.push(key);
        }
    });
    return changes;
}
let result = diff({ text: "hi", color: "red" }, { text: "hi", color: "blue" });
console.log(result.length === 1);
console.log(result[0] === "color");
```

---

## 9. Common Mistakes

- Reading a layout property immediately after writing one inside the same function
- Inserting elements into the DOM one at a time instead of batching them together
- Animating a layout triggering property instead of transform or opacity
- Alternating reads and writes inside a loop causing repeated layout thrashing

---

## 10. Key Takeaways

- A reflow recalculates layout while a repaint redraws visible pixels
- Reading layout right after writing it forces an expensive synchronous reflow
- Batching DOM writes together collapses many reflows into one
- requestAnimationFrame times a visual update with the browser's next repaint
- Transform and opacity animate without triggering layout at all

