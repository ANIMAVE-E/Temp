# DOM Traversal

*JavaScript › DOM*

Source: https://algorithmxlr8.io/languages/javascript/module-15-dom/js-dom-traversal

querySelector from earlier in this module finds elements anywhere in the document but sometimes the right element is easier to describe relative to one already found.

DOM traversal is exactly that since it moves from one known element to a related one nearby whether that's a parent a child or a sibling sitting right next to it.

![Traversal moves from one known element to a related one](../images/js-dom-traversal/1789452700093-205128511.png)

*This complements selecting elements directly by selector*

---

## 1. Moving Up To The Parent

parentElement returns the element directly containing the current one and is the natural way to move upward one level in the tree at a time.

> 💡 **What Is DOM Traversal?**
> 
> DOM traversal is moving between related elements in the tree starting from one already known. Properties like parentElement children and nextElementSibling let code move upward downward or sideways relative to a starting point instead of searching the whole document again.

```javascript
// listItem.parentElement gives the ul or ol element directly containing it
console.log("parentElement moves up exactly one level to the containing element");
```

---

## 2. Moving Down To Children

children returns every direct child element of the current one as a live collection which is useful for iterating over everything nested directly one level below.

![Traversal properties move in several different directions](../images/js-dom-traversal/1789452700873-957924669.png)

*Together they cover every relationship an element can have*

```javascript
// Array.from(list.children).forEach((item) => console.log(item.textContent))
console.log("children gives every direct child element as a live collection");
```

---

## 3. Moving Sideways To Siblings

nextElementSibling and previousElementSibling move to the element immediately next to the current one on either side without touching its parent or children at all.

```javascript
// currentItem.nextElementSibling gives the element right after it at the same level
// currentItem.previousElementSibling gives the element right before it at the same level
console.log("sibling properties move sideways without touching parent or child relationships");
```

---

## 4. children Versus childNodes

children includes only real element nodes while childNodes includes every node type including plain text and comments which usually makes children the more predictable choice.

![children filters to real elements only](../images/js-dom-traversal/1789452701525-100857239.png)

*childNodes includes text and comment nodes too*

> **Whitespace Text Nodes Are A Common Surprise**
> 
> Formatting an HTML file with line breaks between tags creates actual whitespace text nodes in childNodes which is exactly why children is usually preferred when only real elements matter.

---

## 5. Finding The Nearest Matching Ancestor With closest

closest starts at an element itself and searches upward through its ancestors stopping at the very first one matching a given CSS selector or returning null if nothing ever matches.

![closest searches upward for the first matching ancestor](../images/js-dom-traversal/1789452702074-944090976.png)

*It includes the starting element itself in that search*

```javascript
// button.closest(".card") finds the nearest ancestor card starting from the button itself
console.log("closest searches upward including the starting element itself");
```

> 💡 **An Analogy For DOM Traversal**
> 
> DOM traversal is like navigating a family tree by relationship rather than searching an entire phone book for a name. Starting from one known person moving to their parent child or sibling is direct and immediate.

---

## 6. A Practical Traversal Example

Combining a few traversal steps together such as finding a clicked item's closest containing card and then reading that card's own children is an extremely common real world pattern.

```javascript
function describeTraversal(clickedItemName) {
    // let card = clickedItem.closest(".card");
    // let siblingCount = card.children.length;
    console.log(clickedItemName, "would trigger walking up to its card and reading its children");
}
describeTraversal("delete button");
```

---

## 7. Getting The First And Last Child Directly

firstElementChild and lastElementChild jump straight to the first or last direct child without needing to read the full children collection first.

```javascript
// list.firstElementChild gives the very first direct child element
// list.lastElementChild gives the very last direct child element
console.log("firstElementChild and lastElementChild skip straight to either end without reading the whole list");
```

---

## 8. A Quick Reference Table

| Property Or Method | Direction |
|---|---|
| parentElement | moves up exactly one level |
| children | moves down to every direct child element |
| nextElementSibling and previousElementSibling | moves sideways to an adjacent element |
| closest | searches upward for the first matching ancestor |

---

## 9. Common Mistakes

- Using childNodes when children would avoid unexpected text and comment nodes
- Forgetting closest includes the starting element itself in its search
- Assuming nextElementSibling skips past non matching elements automatically
- Traversing several steps manually when closest with a selector would be simpler

---

## 10. Key Takeaways

- DOM traversal moves between related elements starting from one already known
- parentElement children and sibling properties cover upward downward and sideways movement
- children filters to real elements while childNodes includes every node type
- closest searches upward for the first ancestor matching a given selector
- Combining a few traversal steps together is a common real world pattern

