# Code Splitting

*JavaScript › Performance*

Source: https://algorithmxlr8.io/languages/javascript/module-25-performance/js-code-splitting

Lazy loading explained exactly when a resource should actually load without saying much about how a bundler physically produces separate pieces to load in the first place.

Code splitting is that missing physical step since a bundler tool divides one giant application bundle into several smaller chunk files that can each be requested independently.

![Code splitting divides one giant bundle into several smaller chunk files](../images/js-code-splitting/1789585779734-352936929.png)

*Each chunk can then be requested independently rather than all at once*

---

## 1. Why A Single Giant Bundle Becomes A Problem

Every single line of an application shipped inside one giant file forces every visitor to download all of it even for a page that only actually needs a small fraction of that code.

```javascript
let bundleSize = 500;
let neededForThisPage = 50;
let wasted = bundleSize - neededForThisPage;
console.log(wasted === 450);
```

---

## 2. Code Splitting Versus Lazy Loading

Code splitting answers how a bundle gets physically divided into separate chunk files while lazy loading answers a related but different question of when each of those chunks actually gets requested.

![Code splitting decides how a bundle gets divided into chunks](../images/js-code-splitting/1789585780996-49489492.png)

*Lazy loading then decides when each divided chunk actually loads*

```javascript
let concerns = {
    codeSplitting: "how a bundle gets physically divided",
    lazyLoading: "when each divided piece actually loads"
};
console.log(Object.keys(concerns).length === 2);
```

---

## 3. A Dynamic Import Creates A Split Point

A bundler treats every dynamic import call as a natural boundary automatically generating a separate chunk file for whatever module that call actually targets.

```javascript
async function loadFeature() {
    let path = await import("path");
    return path.sep;
}
loadFeature().then((sep) => console.log(typeof sep === "string"));
```

> 💡 **What Is Code Splitting?**
> 
> Code splitting is a bundler dividing one giant application bundle into several smaller chunk files that can each be requested independently. A dynamic import call is exactly what a bundler treats as a natural chunk boundary.

---

## 4. Route Based Splitting

A common splitting strategy gives every page or route its own dedicated chunk so a visitor only downloads the exact code needed for whichever route they're actually currently viewing.

![Route based splitting gives every page its own dedicated chunk](../images/js-code-splitting/1789585781779-775606580.png)

*A visitor only downloads the code needed for the route they're actually viewing*

```javascript
let routes = {
    home: () => import("path"),
    settings: () => import("os")
};
console.log(typeof routes.home === "function");
console.log(typeof routes.settings === "function");
```

---

## 5. Vendor Chunk Splitting

Separating rarely changing third party libraries into their own vendor chunk lets a returning visitor's browser reuse that cached chunk even after the application's own code changes.

![Vendor libraries that rarely change split into their own separate chunk](../images/js-code-splitting/1789585782511-258093540.png)

*This lets a returning visitor reuse that cached chunk even after other code changes*

```javascript
let chunks = {
    app: "changes with every deploy",
    vendor: "rarely changes between deploys"
};
console.log(chunks.vendor !== chunks.app);
```

---

## 6. Shared Chunks Avoid Duplication

A bundler can recognize when several separate chunks depend on the exact same shared module and extract that module into its own chunk rather than duplicating it inside every one that needs it.

```javascript
function sharedModule() {
    return "shared logic";
}
function chunkA() {
    return sharedModule();
}
function chunkB() {
    return sharedModule();
}
console.log(chunkA() === chunkB());
```

> **Bundlers Handle Splitting Automatically**
> 
> Modern bundlers like webpack and Vite analyze dynamic import calls automatically and generate the resulting chunk files without needing every split point configured manually.

---

## 7. An Analogy For Code Splitting

Code splitting behaves like packing a move into several labeled boxes instead of one impossibly heavy crate so only the boxes actually needed right now get carried in first.

> 💡 **An Analogy For Code Splitting**
> 
> Code splitting is like packing a move into several labeled boxes instead of one impossibly heavy crate. Only the boxes actually needed right now get carried in first while the rest wait until they're genuinely required.

---

## 8. Measuring The Impact Of Splitting

Comparing a bundle's total size against the size of just its initial chunk shows exactly how much code splitting actually removed from a visitor's very first page load.

```javascript
let totalBundleSize = 500;
let initialChunkSize = 80;
let savedOnFirstLoad = totalBundleSize - initialChunkSize;
console.log(savedOnFirstLoad === 420);
```

---

## 9. Common Mistakes

- Splitting a bundle into so many tiny chunks that the extra requests hurt performance
- Forgetting a dynamic import must actually be awaited before its module is usable
- Never separating vendor code causing a full re-download after every small change
- Splitting by file size alone instead of by how code is genuinely used together

---

## 10. Key Takeaways

- Code splitting divides one giant bundle into several smaller chunk files
- It differs from lazy loading which decides when each chunk actually loads
- A dynamic import call is exactly what a bundler treats as a chunk boundary
- Route based splitting gives each page its own dedicated chunk
- Vendor chunk splitting lets rarely changing libraries stay cached longer

