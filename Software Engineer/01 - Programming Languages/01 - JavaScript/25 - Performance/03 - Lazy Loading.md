# Lazy Loading

*JavaScript › Performance*

Source: https://algorithmxlr8.io/languages/javascript/module-25-performance/js-lazy-loading

Code splitting covered later in this module breaks a large bundle into smaller pieces without yet explaining exactly when each of those pieces should actually load.

Lazy loading answers that timing question directly by delaying a resource's loading until the moment it's genuinely about to be needed rather than loading everything upfront.

![Lazy loading delays a resource until it's genuinely about to be needed](../images/js-lazy-loading/1789585694356-323904824.png)

*This differs from loading absolutely everything upfront regardless of whether it's used*

---

## 1. Static Imports Versus Dynamic Imports

A static import written at the top of a file loads immediately when that file runs while a dynamic import call only actually loads its target once that call itself is invoked.

![A static import loads immediately while a dynamic import loads only when invoked](../images/js-lazy-loading/1789585695588-294282904.png)

*This distinction is exactly what makes lazy loading a module possible*

```javascript
async function loadPath() {
    let path = await import("path");
    return path.join("a", "b");
}
loadPath().then((result) => console.log(result.length > 0));
```

---

## 2. Lazy Loading A Module Only When Needed

A dynamic import call can sit inside a conditional branch so the module it targets only actually loads when that specific branch of code genuinely runs.

```javascript
async function processData(needsPath) {
    if (needsPath) {
        let path = await import("path");
        return path.sep;
    }
    return null;
}
processData(true).then((result) => console.log(typeof result === "string"));
```

---

## 3. Lazy Loading Images

An image sitting far below the visible screen doesn't need to load immediately since a browser can wait until that image actually scrolls into view before requesting it.

![An image far below the visible screen stays unloaded until it scrolls into view](../images/js-lazy-loading/1789585696379-987635242.png)

*Waiting to load it avoids wasting bandwidth on something never even seen yet*

```javascript
let imageMarkup = '<img src="photo.jpg" loading="lazy">';
console.log(imageMarkup.includes("loading=\"lazy\""));
```

> 💡 **What Is Lazy Loading?**
> 
> Lazy loading delays a resource's loading until the moment it's genuinely about to be needed rather than loading everything upfront. A dynamic import loads a module on demand while a lazy image loads only once it scrolls into view.

---

## 4. IntersectionObserver Detects Visibility

IntersectionObserver watches a given element and fires a callback the moment that element actually enters the visible viewport which is exactly the mechanism powering real lazy image loading.

![IntersectionObserver fires a callback the moment a watched element enters the viewport](../images/js-lazy-loading/1789585698612-454784723.png)

*This is exactly the browser mechanism that powers real lazy image loading*

```javascript
console.log(typeof IntersectionObserver);
if (typeof IntersectionObserver !== "undefined") {
    console.log("browser environment");
} else {
    console.log("no browser IntersectionObserver available here");
}
```

---

## 5. Lazy Loading A Component

A framework like React offers its own lazy helper wrapping a dynamic import so an entire component's code only actually loads the first time that component is genuinely rendered.

```javascript
// const Settings = React.lazy(() => import("./Settings"));
async function loadComponent(name) {
    if (name === "settings") {
        return { name: "Settings", loaded: true };
    }
    return null;
}
loadComponent("settings").then((comp) => console.log(comp.loaded === true));
```

---

## 6. The Tradeoff Lazy Loading Makes

Lazy loading trades a slightly longer wait at the exact moment something is first needed for a much faster initial page load overall since far less gets fetched upfront.

| Approach | Initial Load |
|---|---|
| Loading everything upfront | slower initial load |
| Lazy loading | faster initial load |

> **Lazy Loading Pairs Naturally With Code Splitting**
> 
> The next topic covers code splitting which is exactly the tool a bundler uses to physically break an application into the separate pieces lazy loading actually requests on demand.

---

## 7. An Analogy For Lazy Loading

Lazy loading behaves like a restaurant cooking each dish only after it's actually ordered rather than preparing every single item on the menu before any guest even arrives.

> 💡 **An Analogy For Lazy Loading**
> 
> Lazy loading is like a restaurant cooking each dish only after it's actually ordered. Preparing everything on the menu upfront would waste effort on dishes nobody ends up choosing that evening at all.

---

## 8. Preloading A Likely Next Resource

A page can hint that a resource will probably be needed soon so a browser starts fetching it quietly in advance without actually blocking anything happening right now.

```javascript
let preloadHint = '<link rel="preload" href="next-page.js" as="script">';
console.log(preloadHint.includes("preload"));
```

---

## 9. Common Mistakes

- Lazy loading content a user needs to see the very instant a page loads
- Forgetting a dynamic import returns a promise that must actually be awaited
- Never providing a loading indicator while a lazily loaded piece is still fetching
- Lazy loading so many tiny pieces that the extra requests outweigh any real benefit

---

## 10. Key Takeaways

- Lazy loading delays a resource until it's genuinely about to be needed
- A dynamic import call loads a module only when that call is actually invoked
- IntersectionObserver detects when an element enters the visible viewport
- Lazy loading trades a small delay when needed for a much faster initial load
- Lazy loading pairs naturally with code splitting to physically separate pieces

