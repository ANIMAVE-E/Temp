# Layered Frontend Architecture

*System Design For Frontend Engineers › Component Architecture*

Source: https://algorithmxlr8.io/frontend-system-design/layered-frontend-architecture

In a young app one component often does everything. It fetches data with the server's field names. Then it works out a discount or a delivery fee. Finally it formats the result and draws it. That is quick to write and painful to change. A renamed API field breaks screens that have nothing to do with the API. A business rule copied into three components drifts into three answers. **Layered frontend architecture** splits the code by kind of work. Each layer has one job and a fixed rule about which other layers it may use.

![The UI layer with components uses the application layer with hooks and stores. The application layer uses the data layer with API clients and mappers and also the domain layer. The data layer points at the domain too. The domain holds models and pure rules and points at nothing](../images/layered-frontend-architecture/overview.png)

*Every arrow ends at the domain. The domain points at nothing.*

This lesson explains the four common layers and what each one may know. It covers the dependency rule and how mappers keep server shapes at the edge. It shows how to keep the layers honest without adding empty ones. You will read how a sweet shop in Mathura charged customers for a delivery the cart had called free. A demo then runs the same checkout with mixed code and with layers.

---

## 1. Understanding Layers

These words come up whenever a team talks about structuring a frontend by layer.

- **Layer:** A group of code that does one kind of work such as drawing the screen or talking to the server.
- **UI layer:** Components and styles and event handlers. It shows data and reports what the user did.
- **Application layer:** Hooks and stores plus use cases such as placeOrder. It decides what happens next and holds loading and error states.
- **Domain layer:** The models and rules of the business written as plain functions. A delivery fee rule lives here.
- **Data layer:** API clients and storage and the code that turns server data into domain models.
- **DTO:** Short for data transfer object. The exact shape the server sends or expects.
- **Mapper:** A small function that turns a DTO into a domain model or the other way round.
- **Dependency rule:** The rule that says which layer may import which. Every arrow ends at the domain and none leaves it.

> 💡 **Think of It Like This**
> 
> Think about applying for a trade licence at a municipal office. The clerk at the window takes your form and tells you what is missing. Behind him a section officer decides the steps your application goes through. The officer follows a printed rule book that says who qualifies and what the fee is. Old files live in a record room at the back.
> 
> The clerk never walks into the record room himself. When the office moved its records from paper registers to computers the clerk kept talking to you the same way. When the fee changed only one page of the rule book was replaced.
> 
> **The window clerk is the UI layer. His section officer is the application layer. The rule book is the domain. The record room is the data layer. Each one can change without the others noticing.**

---

## 2. The Four Layers and the Dependency Rule

Here is what each layer holds and what it must never know about.

| Layer | Holds | May Use | Must Not Know |
|---|---|---|---|
| UI | Components and styles and handlers | Application hooks and domain types | Raw API shapes or fetch |
| Application | Hooks and stores and flows | Domain rules and data layer functions | JSX or CSS |
| Domain | Models and pure rules | Nothing else in the app | React or HTTP or storage |
| Data | API clients and DTOs and mappers | Domain models it must return | Components or hooks |

The domain sits at the centre and imports nothing from the other layers. That is what makes it the safest place for rules. Stricter styles such as clean architecture go one step further. The application layer talks to the data layer only through interfaces and the real client is injected from outside. The previous lesson showed how that injection works.

Compare this with the single component most apps start with.

![One CheckoutSummary component holds a fetch with v1 field names and the free delivery rule and the JSX and styles. Any change to the API or the rule or the look edits this one file](../images/layered-frontend-architecture/mixed.png)

*Three reasons to change in one file means three ways to break it.*

---

## 3. The Data Layer Keeps Server Shapes at the Edge

The server's field names belong to the server. The data layer accepts them and hands the rest of the app a model in the app's own words.

```typescript
type ProductDtoV2 = { sku: string; display_name: string; price_paise: number; weight_g: number };

export interface Product {
  id: string;
  name: string;
  pricePaise: number;
  grams: number;
}

export function toProduct(dto: ProductDtoV2): Product {
  return { id: dto.sku, name: dto.display_name, pricePaise: dto.price_paise, grams: dto.weight_g };
}

export async function fetchProducts(): Promise<Product[]> {
  const res = await fetch("/api/v2/products");
  if (!res.ok) throw new Error(`Products failed with ${res.status}`);
  const body: ProductDtoV2[] = await res.json();
  return body.map(toProduct);
}
```

![The server sends price_paise 32000 and weight_g 500. A mapper in the data layer turns that into a Product with pricePaise 32000 and grams 500. Every other layer sees only Product](../images/layered-frontend-architecture/mapping.png)

*Server names stop at the mapper.*

Two details are worth copying. Money is stored as whole paise so rupee sums never pick up floating point errors such as 0.1 plus 0.2 giving 0.30000000000000004. The model is named for the app and not for the endpoint so a second endpoint can map into the same Product.

---

## 4. The Domain Holds the Rules

Business rules are plain functions with no React and no network. They take models and return answers.

```typescript
export const FREE_DELIVERY_FROM_PAISE = 49900;
export const DELIVERY_FEE_PAISE = 4000;

export type CartLine = { product: Product; qty: number };

export function subtotal(lines: CartLine[]): number {
  return lines.reduce((sum, l) => sum + l.product.pricePaise * l.qty, 0);
}

export function deliveryFee(lines: CartLine[]): number {
  return subtotal(lines) >= FREE_DELIVERY_FROM_PAISE ? 0 : DELIVERY_FEE_PAISE;
}

export function shortOfFreeDelivery(lines: CartLine[]): number {
  return Math.max(0, FREE_DELIVERY_FROM_PAISE - subtotal(lines));
}
```

These functions run in a plain unit test in a few milliseconds. The boundary value of exactly ₹499 is tested once here instead of being guessed in three components. A badge and a banner and a checkout page can now ask the same function and get the same answer.

> **Golden Rule**
> 
> Components never see raw server data and never hold business rules. Map at the edge and keep the rules pure.

---

## 5. The Application Layer and the UI

The application layer joins the pieces. It reads state and calls domain rules and asks the data layer to save.

```typescript
export function useCheckout() {
  const lines = useCartLines();
  const [status, setStatus] = useState<"idle" | "placing" | "failed">("idle");
  const fee = deliveryFee(lines);

  async function placeOrder() {
    setStatus("placing");
    try {
      await ordersApi.create(lines);
      setStatus("idle");
    } catch {
      setStatus("failed");
    }
  }

  return { fee, total: subtotal(lines) + fee, short: shortOfFreeDelivery(lines), status, placeOrder };
}

function CheckoutSummary() {
  const { fee, total, status, placeOrder } = useCheckout();
  return (
    <section>
      <p>Delivery {fee === 0 ? "Free" : formatPaise(fee)}</p>
      <p>To pay {formatPaise(total)}</p>
      <button onClick={placeOrder} disabled={status === "placing"}>Place order</button>
    </section>
  );
}
```

![A customer taps Place order. The UI calls placeOrder from useCheckout. The hook sets the status and reads the cart. The domain works out the fee and total while the data layer maps the cart and POSTs it. The reply is mapped to an Order and shown](../images/layered-frontend-architecture/request.png)

*Each step happens in exactly one layer.*

Now the component has nothing to test except what it draws. Layers cost something too so it helps to know when they pay off.

- **Layers Pay Off When**: Several screens share business rules. The API is versioned or owned by another team. The app will live for years and many people will change it. You want fast unit tests for rules.
- **Layers Get in the Way When**: The app is a small prototype. A layer only passes calls through without adding anything. Every tiny feature needs four new files. Keep layers thin and skip one when it adds nothing.

Rules on paper fade. A lint rule such as ESLint's `no-restricted-imports` can stop UI files from importing the API folder. The build then fails the moment someone takes a shortcut.

---

## 6. A Real Story: Free in the Cart and ₹40 at Checkout

Mathura is famous for its peda. A family sweet shop there sells peda and milk cake online and ships across western Uttar Pradesh and Delhi. Its web shop had grown screen by screen for four years.

Delivery was free from ₹499. That rule had been written three times. The cart badge used greater than or equal. The checkout used greater than. A banner said add more to reach ₹500. A customer whose cart came to exactly ₹499 saw Free delivery in the cart and then paid ₹40 at checkout. Owner Radhika Goyal started getting angry messages during the Raksha Bandhan rush.

Two weeks later the backend team moved the product API to v2 with prices in paise. Forty two files read the old field names straight from the response. A quick patch read the new paise field where rupees were expected. For one evening a 500 g box of peda showed as ₹32,000.

Tech lead Pankaj Chaturvedi asked developer Tushar Agrawal to split the web shop into layers before Diwali.

> 💡 **Step by Step**
> 
> - Tushar searched for every place that read a raw API field. He moved all fetch calls into an api folder with DTO types and mappers.
> - Products and cart lines became domain models with prices in whole paise.
> - The delivery rule moved into one deliveryFee function with tests at ₹498.99 and ₹499 and ₹520.
> - Hooks such as useCheckout and useCart moved into the application layer.
> - Components were trimmed until they only rendered values and called hook functions.
> - A lint rule stopped any component from importing the api folder.

![Before the change the delivery rule was written in three components and the cart said free while checkout charged ₹40. v2 prices showed a hundred times higher and 42 files read raw API field names. After the change one deliveryFee sits in the domain and all screens read the same result. The v2 switch changed one mapper and only the data layer sees API shapes](../images/layered-frontend-architecture/story.png)

*Same shop and same rules. Each one now lives in one place.*

The badge and the banner and the checkout now agree because they call the same function. When the backend later added a v3 field for festive packaging Tushar changed one mapper and one model. No component file was touched. The Diwali sale ran without a single wrong price.

---

## 7. Mixed Code and Layers in JavaScript

This demo runs the sweet shop checkout twice. First come the old screens with the rule copied three times and raw API fields everywhere. Then come the layered screens with mappers and one domain rule. The cart holds a peda box and a milk cake for exactly ₹499.

The code needs Node.js 18 or newer and uses no packages.

```js
const API = {
  v1: [
    { id: "peda-500", name: "Mathura peda 500 g", price: 320, weight: "500g" },
    { id: "milkcake-250", name: "Milk cake 250 g", price: 179, weight: "250g" },
  ],
  v2: [
    { sku: "peda-500", display_name: "Mathura peda 500 g", price_paise: 32000, weight_g: 500 },
    { sku: "milkcake-250", display_name: "Milk cake 250 g", price_paise: 17900, weight_g: 250 },
  ],
};
const rupees = (n) => `₹${n.toLocaleString("en-IN")}`;

const old = {
  productCard: (dto) => `${dto.name ?? dto.display_name}  ${rupees(dto.price ?? dto.price_paise)}`,
  total: (dtos) => dtos.reduce((s, d) => s + (d.price ?? d.price_paise), 0),
  cartBadge: (total) => (total >= 499 ? "Free delivery" : "Delivery ₹40"),
  checkout: (total) => `Delivery ${rupees(total > 499 ? 0 : 40)}  pay ${rupees(total + (total > 499 ? 0 : 40))}`,
  banner: (total) => (total < 500 ? `Add ${rupees(500 - total)} more for free delivery` : "You get free delivery"),
};

const data = {
  v1: (dto) => ({ id: dto.id, name: dto.name, pricePaise: Math.round(dto.price * 100), grams: parseInt(dto.weight, 10) }),
  v2: (dto) => ({ id: dto.sku, name: dto.display_name, pricePaise: dto.price_paise, grams: dto.weight_g }),
  fetchProducts: (version) => API[version].map(data[version]),
};

const domain = {
  FREE_FROM: 49900,
  FEE: 4000,
  subtotal: (cart) => cart.reduce((s, line) => s + line.product.pricePaise * line.qty, 0),
  deliveryFee: (cart) => (domain.subtotal(cart) >= domain.FREE_FROM ? 0 : domain.FEE),
  shortOfFree: (cart) => Math.max(0, domain.FREE_FROM - domain.subtotal(cart)),
};

const app = {
  useCheckout(version) {
    const cart = data.fetchProducts(version).map((product) => ({ product, qty: 1 }));
    const fee = domain.deliveryFee(cart);
    return { cart, fee, total: domain.subtotal(cart) + fee, short: domain.shortOfFree(cart) };
  },
};

const money = (paise) => rupees(paise / 100);
const ui = {
  productCard: (p) => `${p.name}  ${money(p.pricePaise)}`,
  cartBadge: (s) => (s.fee === 0 ? "Free delivery" : `Delivery ${money(s.fee)}`),
  checkout: (s) => `Delivery ${money(s.fee)}  pay ${money(s.total)}`,
  banner: (s) => (s.short > 0 ? `Add ${money(s.short)} more for free delivery` : "You get free delivery"),
};

console.log("1. Old screens with the rule copied three times and a cart of exactly ₹499");
const t = old.total(API.v1);
console.log(`   cart badge   ${old.cartBadge(t)}`);
console.log(`   checkout     ${old.checkout(t)}`);
console.log(`   banner       ${old.banner(t)}`);

console.log("\n2. Old product card when the API moves from v1 to v2");
for (const v of ["v1", "v2"]) console.log(`   ${v}  ${old.productCard(API[v][0])}`);

console.log("\n3. Layered screens on the same cart");
const screens = (v) => {
  const s = app.useCheckout(v);
  return [["card", ui.productCard(s.cart[0].product)], ["cart badge", ui.cartBadge(s)], ["checkout", ui.checkout(s)], ["banner", ui.banner(s)]];
};
screens("v1").forEach(([name, text]) => console.log(`   ${name.padEnd(12)} ${text}`));
const same = JSON.stringify(screens("v1")) === JSON.stringify(screens("v2"));
console.log(`   on API v2    ${same ? "all four lines match v1" : "lines differ"}`);

console.log("\n4. Domain rule tested on its own with no React and no network");
for (const paise of [49899, 49900, 52000]) {
  const cart = [{ product: { pricePaise: paise }, qty: 1 }];
  console.log(`   subtotal ${money(paise).padEnd(9)} fee ${money(domain.deliveryFee(cart))}`);
}
```

Save the file as layered_checkout.mjs and run `node layered_checkout.mjs` in a terminal.

```plaintext
1. Old screens with the rule copied three times and a cart of exactly ₹499
   cart badge   Free delivery
   checkout     Delivery ₹40  pay ₹539
   banner       Add ₹1 more for free delivery

2. Old product card when the API moves from v1 to v2
   v1  Mathura peda 500 g  ₹320
   v2  Mathura peda 500 g  ₹32,000

3. Layered screens on the same cart
   card         Mathura peda 500 g  ₹320
   cart badge   Free delivery
   checkout     Delivery ₹0  pay ₹499
   banner       You get free delivery
   on API v2    all four lines match v1

4. Domain rule tested on its own with no React and no network
   subtotal ₹498.99   fee ₹40
   subtotal ₹499      fee ₹0
   subtotal ₹520      fee ₹0
```

Here is what each part of the code does.

1. **API.** The same two products as the v1 and v2 endpoints return them.
2. **old.** Screens that read raw fields and each write their own delivery rule.
3. **data.** One mapper per API version. Both return the same Product model.
4. **domain.** The subtotal and the fee and how much is left for free delivery. Plain maths on paise.
5. **app and ui.** A checkout hook that joins data and rules plus four tiny views that only format.

The old screens give three different answers for one cart and turn ₹320 into ₹32,000 on v2. Layered screens agree with each other and print the same four lines on v1 and v2. The domain rule is tested at the boundary with no React and no network.

Try these changes yourself.

1. Change the free delivery limit to ₹599 and count how many places you edit in each design.
2. Add a v3 mapper where the server sends the price as a string and keep the screens unchanged.
3. Add a coupon rule to the domain and show the discount on the checkout line.

---

## 8. Common Mistakes

These mistakes blur the layers until they stop helping.

- Passing raw API responses straight into components.
- Writing a business rule inside a component or a hook instead of the domain.
- Importing React or fetch inside domain code.
- Adding layers that only pass calls through.
- Storing money as rupees with decimals.
- Relying on code review alone to keep imports pointing the right way.

---

## 9. Interview Questions

These questions check whether you can explain why layers exist and where each piece of code belongs.

| Question | Short Answer |
|---|---|
| What are the usual layers in a frontend? | UI and application and domain and data. Each one does one kind of work. |
| Which way should imports point? | Toward the domain. The domain imports nothing from the other layers. |
| Why map DTOs into domain models? | Server shapes stay in one place. An API change then touches one mapper instead of many screens. |
| Where does a delivery fee rule belong? | In the domain as a pure function that every screen calls. |
| What does the application layer do? | It joins state and rules and data calls. It holds loading and error status and use cases such as placeOrder. |
| How do you enforce the rules? | Folders per layer plus a lint rule that blocks imports in the wrong direction. |
| When are layers overkill? | Small prototypes and layers that only pass calls through. |

---

## 10. Quick Revision

Here is the whole lesson in a few lines.

- Split code into UI and application and domain and data layers.
- The domain sits in the middle and depends on nothing.
- Mappers turn server DTOs into the app's own models at the edge.
- Business rules are pure functions in the domain with their own tests.
- Hooks in the application layer tie state to rules and saving.
- Keep layers thin and enforce the import direction with a lint rule.

The next lesson **Folder Structure and Feature Sliced Design** shows how to lay out these layers and features as folders in a real project.
