# Folder Structure and Feature Sliced Design

*System Design For Frontend Engineers › Component Architecture*

Source: https://algorithmxlr8.io/frontend-system-design/folder-structure-and-feature-sliced-design

Open a React project that has lived for three years and you will often find a components folder with hundreds of files and a utils folder nobody dares to clean. Folder structure sounds like a cosmetic choice. It decides how fast a new developer finds the code for a screen. It decides whether a feature can be deleted cleanly and whether imports slowly turn into a web of circles. **Feature Sliced Design** is a published methodology that answers these questions with layers and slices and a strict rule about imports.

![Six layers from top to bottom. app holds routing and providers and global styles. pages holds CheckoutPage and CalendarEditorPage. widgets holds OrderSummary and SiteHeader. features holds apply coupon and upload artwork. entities holds order and product and customer. shared holds the UI kit and the http client and helpers. Each layer imports only from the layers below it](../images/folder-structure-and-feature-sliced-design/overview.png)

*Six layers. Imports only point down.*

This lesson compares folders by type and folders by feature and then explains Feature Sliced Design. It covers its layers and slices and segments and the three import rules that hold it together. You will read how a printing company in Sivakasi moved a four year old app to this layout one page at a time. A demo then builds a small import checker that finds the same mistakes a lint rule would.

---

## 1. Understanding Folder Structure

These words come up whenever a team argues about where files should go.

- **Folders by type:** Top level folders named after kinds of files such as components and hooks and utils.
- **Folders by feature:** Top level folders named after what the code does for the user such as checkout or search.
- **Colocation:** Keeping files that change together in the same place.
- **Layer:** In Feature Sliced Design a top level folder that marks how much of the app a piece of code knows about.
- **Slice:** A folder inside a layer for one business area such as order or apply coupon.
- **Segment:** A folder inside a slice for one kind of code. The usual names are ui and model and api and lib and config.
- **Public API:** The index file of a slice. It lists what the rest of the app may import from that slice.

> 💡 **Think of It Like This**
> 
> Think about a family shifting to a new city with a packers and movers team. One crew packs by type. All glass items go in one heap of boxes and all clothes in another and all books in a third. On the first night nobody can make tea. The kettle is in a box of steel items and the tea leaves sit in a grocery box somewhere in another heap.
> 
> A better crew packs by room. Each kitchen box holds things for the kitchen and carries a list on the outside. A small toolkit box that every room needs travels separately and is opened first. The heaviest boxes go at the bottom of the truck and nothing below ever leans on what sits above it.
> 
> **Packing by type is folders by type. Packing by room is slicing by feature. The list on the outside of a box is the public API. The toolkit box is the shared layer. Loading the truck from the bottom up is the layer rule.**

---

## 2. Three Ways to Organise Folders

Most frontend projects use one of these three layouts or a mix of them.

| Approach | Top Level Folders | Works Well For | Breaks When |
|---|---|---|---|
| By type | components and hooks and utils and services | Small apps and component libraries | Hundreds of files and many features |
| By feature | One folder per feature with its own parts | Medium apps with clear features | Features start importing each other freely |
| Feature Sliced Design | Layers then slices then segments | Large apps and several teams | The team ignores the import rules |

Folders by type look tidy at first. Then one small feature ends up spread across the whole tree.

![The apply coupon feature is split across four folders. CouponInput sits in components and useCoupon in hooks and couponApi in services and couponRules in utils](../images/folder-structure-and-feature-sliced-design/by-type.png)

*One feature and four folders to search.*

Changing the coupon rule means opening four folders. Deleting the feature means finding every piece first. Folders by feature fix this by putting the pieces together. They still leave one question open. What may a feature import? Without an answer features reach into one another until every folder depends on every other one.

---

## 3. Layers and Slices and Segments

Feature Sliced Design answers that question with three levels of folders.

- **app.** Everything that makes the app run. Routing and providers and global styles and the entry file. It has no slices.
- **pages.** One slice per page or screen. A page arranges widgets and features.
- **widgets.** Large self contained blocks of UI that pages reuse such as an order summary or a site header.
- **features.** User actions that bring value. Apply a coupon or upload artwork or add to cart.
- **entities.** The business objects the app works with. Order and product and customer.
- **shared.** Reusable code with no business meaning. The UI kit and the http client and date helpers. It has no slices.

An older processes layer is now deprecated and new projects leave it out. Here is how part of the print shop app looks on disk.

```plaintext
src/
  app/
    providers/
    routes/
  pages/
    checkout/
      ui/CheckoutPage.tsx
      index.ts
  widgets/
    order-summary/
      ui/OrderSummary.tsx
      index.ts
  features/
    apply-coupon/
      ui/CouponInput.tsx
      model/useApplyCoupon.ts
      api/applyCoupon.ts
      index.ts
  entities/
    order/
      model/types.ts
      lib/orderTotal.ts
      index.ts
  shared/
    ui/
    api/
    lib/
```

![The features/apply-coupon slice holds a ui segment with CouponInput and a model segment with useApplyCoupon and an api segment with applyCoupon. Its index.ts is the only door other slices may use](../images/folder-structure-and-feature-sliced-design/slice.png)

*A slice keeps one feature together and shows one door.*

These layers are not the same thing as the UI and application and domain and data layers from the previous lesson. Those split code by kind of work. Feature Sliced Design splits it by how much of the product a piece of code knows about. Inside a slice the segments still separate the UI from the model and the API calls.

---

## 4. The Three Import Rules

The folders only help if imports follow three rules.

1. **Only import downward.** A module may import only from layers strictly below its own. A feature may use entities and shared but never a widget or a page.
2. **No imports between slices on one layer.** The apply coupon slice cannot reach into the upload artwork slice.
3. **Use the front door.** Code outside a slice imports only from its index file and never from its inner files.

```typescript
export { CouponInput } from "./ui/CouponInput";
export { useApplyCoupon } from "./model/useApplyCoupon";

import { CouponInput } from "@/features/apply-coupon";
import { useApplyCoupon } from "@/features/apply-coupon/model/useApplyCoupon";
```

The first two lines are the slice's index file. The third line imports through it. The last line reaches past the index into an inner file and breaks rule three.

![pages/checkout imports widgets/order-summary which imports features/apply-coupon. That feature imports entities/order which imports shared. An import from apply-coupon into upload-artwork is blocked and so is an import from entities/order back up into apply-coupon](../images/folder-structure-and-feature-sliced-design/import-rule.png)

*Down is allowed. Sideways and up are blocked.*

What if two features need the same thing? Move it down. Shared business data such as a coupon type becomes part of an entity. A piece of UI with no business meaning moves to shared. A widget may combine two features because it sits above both of them.

Rules that live only in a wiki get broken within a month. ESLint's `no-restricted-imports` can block patterns for each folder and plugins such as eslint-plugin-boundaries check layer rules in CI. The demo below builds a tiny checker of its own.

> **Golden Rule**
> 
> Organise by what the code is for and not by what kind of file it is. Let imports flow only downward and only through a slice's front door.

- **Where It Shines**: Apps with many screens and several teams. Products that add and drop features often. Codebases where new people join every few months and need to find things fast.
- **Where It Costs Too Much**: A small app with five screens. A component library with no business features. A team that will not enforce the rules. There the extra folders only slow people down.

---

## 5. A Real Story: The Calendar Shop With 340 Components

Sivakasi in southern Tamil Nadu is famous for its printing presses as well as its fireworks and matches. A printing company there sells calendars and diaries and product labels online to shops and offices across India. Customers upload artwork and preview it and pay.

Its React app had grown for four years with folders by type. The components folder alone held 340 files. In one quarter three things went wrong. Two developers had each written a formatRupees helper and the cart and the invoice showed totals rounded differently. A circular import between the order total code and the coupon code crashed the checkout page at startup after a refactor. When the business dropped photo mugs nobody could say which files were no longer needed.

Frontend lead Muthukumar Pandian decided to move the app to Feature Sliced Design one page at a time.

> 💡 **Step by Step**
> 
> - Muthukumar created the six layers next to the old folders so both layouts could live together during the move.
> - Shared code moved first. The UI kit and the http client and a single formatRupees went into shared.
> - Order and product and customer became entities with an index file each. The coupon type moved into the order entity.
> - Each user action such as apply coupon and upload artwork became a feature slice.
> - Pages moved one by one. A page counted as done when it imported nothing from the old folders.
> - A lint rule in CI blocked upward imports and imports between slices and deep imports past an index file.

![Before the move 340 files sat in one components folder and two formatRupees helpers gave two answers. A circular import crashed checkout and removing a feature meant a hunt. After the move there are six layers with slices per feature and one helper in shared. Lint blocks upward and cross imports and a feature is deleted as two folders after one check](../images/folder-structure-and-feature-sliced-design/story.png)

*Same app. Every file now has an obvious home.*

The move took about three months alongside normal work. The circular import could not come back because the lint rule rejects any import from an entity up into a feature. Deleting the photo mug designer meant removing one feature folder and one page folder after a quick check showed nothing else used them. New joiner Revathi Kannan shipped her first change in her first week because the folder names matched the screens.

---

## 6. An Import Checker in JavaScript

This demo describes a few files of the print shop app as plain data. It checks every import against the three rules and lists what breaks. It then applies the fixes from the story and asks who still depends on the photo mug designer.

The code needs Node.js 18 or newer and uses no packages.

```js
const LAYERS = ["app", "pages", "widgets", "features", "entities", "shared"];
const NO_SLICES = new Set(["app", "shared"]);

function locate(path) {
  const parts = path.replace(/^@\//, "").split("/");
  const layer = parts[0];
  const slice = NO_SLICES.has(layer) ? null : parts[1];
  return { layer, slice, depth: parts.length, rank: LAYERS.indexOf(layer) };
}

function checkImport(file, spec) {
  const from = locate(file);
  const to = locate(spec);
  if (to.rank < from.rank) return `upward import from ${from.layer} into ${to.layer}`;
  if (to.rank === from.rank && from.slice && from.slice !== to.slice) return `cross import between ${from.layer} slices`;
  if (from.slice !== to.slice && to.depth > 2) return "skips the public index";
  return null;
}

function lint(project) {
  const problems = [];
  for (const [file, imports] of Object.entries(project)) {
    for (const spec of imports) {
      const why = checkImport(file, spec);
      if (why) problems.push(`${file}\n      imports ${spec}\n      ${why}`);
    }
  }
  return problems;
}

function dependentsOf(project, slicePath) {
  return Object.entries(project)
    .filter(([file, imports]) => !file.startsWith(slicePath) && imports.some((s) => s.replace(/^@\//, "").startsWith(slicePath)))
    .map(([file]) => file);
}

const before = {
  "pages/checkout/ui/CheckoutPage.tsx": ["@/widgets/order-summary", "@/features/apply-coupon", "@/shared/ui"],
  "pages/photo-mug/ui/PhotoMugPage.tsx": ["@/features/design-photo-mug", "@/shared/ui"],
  "widgets/order-summary/ui/OrderSummary.tsx": ["@/entities/order", "@/features/apply-coupon"],
  "features/apply-coupon/model/useApplyCoupon.ts": ["@/entities/order", "@/features/upload-artwork"],
  "features/upload-artwork/ui/ArtworkUploader.tsx": ["@/entities/product/lib/minDpi", "@/shared/api"],
  "features/design-photo-mug/ui/MugEditor.tsx": ["@/entities/product", "@/shared/ui"],
  "entities/order/lib/orderTotal.ts": ["@/features/apply-coupon", "@/shared/lib"],
  "entities/product/lib/minDpi.ts": ["@/shared/config"],
};

const after = {
  ...before,
  "features/apply-coupon/model/useApplyCoupon.ts": ["@/entities/order", "@/shared/api"],
  "features/upload-artwork/ui/ArtworkUploader.tsx": ["@/entities/product", "@/shared/api"],
  "entities/order/lib/orderTotal.ts": ["@/shared/lib"],
};

console.log("1. Import check on the first migrated pages");
const found = lint(before);
found.forEach((line) => console.log(`   ${line}`));
console.log(`   ${found.length} problems`);

console.log("\n2. After moving the coupon type into entities/order and using the product index");
const left = lint(after);
left.forEach((line) => console.log(`   ${line}`));
console.log(`   ${left.length} problems`);

console.log("\n3. Who depends on the photo mug designer before we delete it");
const users = dependentsOf(after, "features/design-photo-mug");
users.forEach((file) => console.log(`   ${file}`));
const pageUsers = dependentsOf(after, "pages/photo-mug");
console.log(`   pages/photo-mug is used by ${pageUsers.length} other files so both folders can go`);

console.log("\n4. Where the coupon code lives in each layout");
const byType = ["components/CouponInput.tsx", "hooks/useCoupon.ts", "services/couponApi.ts", "utils/couponRules.ts", "types/coupon.ts"];
const sliced = ["features/apply-coupon/ui/CouponInput.tsx", "features/apply-coupon/model/useApplyCoupon.ts", "features/apply-coupon/api/applyCoupon.ts", "features/apply-coupon/index.ts"];
const folders = (list) => new Set(list.map((f) => f.split("/")[0] === "features" ? f.split("/").slice(0, 2).join("/") : f.split("/")[0])).size;
console.log(`   by type   ${byType.length} files in ${folders(byType)} top level folders`);
console.log(`   sliced    ${sliced.length} files in ${folders(sliced)} slice folder`);
```

Save the file as fsd_check.mjs and run `node fsd_check.mjs` in a terminal.

```plaintext
1. Import check on the first migrated pages
   features/apply-coupon/model/useApplyCoupon.ts
      imports @/features/upload-artwork
      cross import between features slices
   features/upload-artwork/ui/ArtworkUploader.tsx
      imports @/entities/product/lib/minDpi
      skips the public index
   entities/order/lib/orderTotal.ts
      imports @/features/apply-coupon
      upward import from entities into features
   3 problems

2. After moving the coupon type into entities/order and using the product index
   0 problems

3. Who depends on the photo mug designer before we delete it
   pages/photo-mug/ui/PhotoMugPage.tsx
   pages/photo-mug is used by 0 other files so both folders can go

4. Where the coupon code lives in each layout
   by type   5 files in 5 top level folders
   sliced    4 files in 1 slice folder
```

Here is what each part of the code does.

1. **LAYERS.** The six layers from top to bottom. A lower position means a higher layer.
2. **locate.** Reads the layer and slice from a path. app and shared have no slices.
3. **checkImport.** Applies the three rules and returns the reason when an import breaks one.
4. **lint.** Runs the check over every import in the project and collects the problems.
5. **dependentsOf.** Lists files outside a slice that import from it.

The first run finds three problems. One is a feature reaching sideways into another feature. One is a deep import past the product index. The last is the order entity importing the coupon feature. With the coupon feature already importing the order entity that closes a circle. After the fixes the count drops to zero. Only the photo mug page uses the photo mug feature and nothing uses the page so both folders can go.

Try these changes yourself.

1. Make shared/lib import an entity and check that the rule catches it.
2. Add a widgets/cart-drawer slice that imports two features and confirm it passes.
3. Teach checkImport to allow deep imports inside the same slice only through relative paths.

---

## 7. Common Mistakes

These mistakes undo most of the benefit of a good layout.

- Putting everything in shared because it might be reused one day.
- Letting one feature use another instead of moving the common part down.
- Importing a slice's inner files and skipping its index.
- Making every component a feature even when it has no user action.
- Moving the whole app in one big pull request instead of page by page.
- Writing the rules in a document and never adding a lint check.

---

## 8. Interview Questions

These questions check whether you can defend a folder layout and not just draw one.

| Question | Short Answer |
|---|---|
| Why move away from folders by type? | One feature ends up spread across many folders. Changing or deleting it means hunting through all of them. |
| What are the layers in Feature Sliced Design? | app and pages and widgets and features and entities and shared from top to bottom. |
| What is the main import rule? | A module may import only from layers strictly below its own. |
| Can two features import each other? | No. Move the common part down into an entity or into shared or combine them in a widget. |
| What is a slice's public API? | Its index file. Other code imports only from it and never from inner files. |
| What is the difference between a feature and an entity? | An entity is a business object such as order. A feature is a user action on it such as applying a coupon. |
| How do you move an existing app? | Add the layers beside the old folders and move page by page with a lint rule guarding new code. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- Folders by type scatter one feature across many folders.
- Folders by feature keep the parts of one feature together.
- Feature Sliced Design adds layers and slices and segments.
- The layers are app and pages and widgets and features and entities and shared.
- Import only downward and never between slices on one layer.
- Use each slice's index file as its only door and enforce it with lint.

The next lesson **Frontend Monorepos** looks at keeping several apps and shared packages in one repository.
