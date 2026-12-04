# Playwright

*JavaScript › Testing*

Source: https://algorithmxlr8.io/languages/javascript/module-24-testing/js-playwright

Jest and Vitest both ran a piece of JavaScript directly without ever rendering an actual visible page in a real browser.

Playwright fills exactly that gap by automating a genuine browser clicking typing and reading a fully rendered page the exact same way a real person would.

![Playwright automates a real browser clicking typing and reading a rendered page](../images/js-playwright/1789585376040-696599447.png)

*This is something a purely JavaScript focused framework like Jest never actually does*

---

## 1. End To End Testing At The Top Of The Pyramid

Playwright sits at the very top of the testing pyramid covered earlier in this module since a full end to end test is the slowest but also the most realistic kind of test a suite can run.

![Playwright sits at the very top of the testing pyramid](../images/js-playwright/1789585378135-194764283.png)

*It's the slowest but also the most realistic kind of test a suite can run*

```javascript
let pyramidLayers = ["unit", "integration", "end to end"];
console.log(pyramidLayers[2] === "end to end");
console.log(pyramidLayers.length === 3);
```

---

## 2. Launching A Browser And Navigating A Page

A Playwright test launches a real browser instance opens a new page and navigates it to a given URL before any further interaction can actually happen.

```javascript
// const browser = await chromium.launch();
// const page = await browser.newPage();
// await page.goto("https://example.com");
function simulateNavigation(url) {
    return { currentUrl: url, loaded: true };
}
let page = simulateNavigation("https://example.com");
console.log(page.loaded === true);
```

---

## 3. Locators Find Elements On A Page

A locator describes exactly which element on a page a test wants to interact with such as a button carrying specific visible text or a specific test id attribute.

![A locator finds the right element on a page ready for a click or a fill](../images/js-playwright/1789585381136-915634292.png)

*This is exactly how a Playwright test targets a specific piece of the page*

```javascript
// const button = page.getByRole("button", { name: "Submit" });
function findByText(elements, text) {
    return elements.find(el => el.text === text);
}
let elements = [{ text: "Cancel" }, { text: "Submit" }];
let found = findByText(elements, "Submit");
console.log(found.text === "Submit");
```

> 💡 **What Is Playwright?**
> 
> Playwright is a testing tool that automates a real browser clicking typing and reading a rendered page the same way a real person would. It sits at the top of the testing pyramid as the slowest but most realistic kind of test.

---

## 4. Clicking And Typing Like A Real User

A Playwright test clicks buttons and types into fields through the exact same rendered page a real visitor would see rather than calling internal application code directly.

```javascript
// await page.getByLabel("Email").fill("maya@example.com");
// await page.getByRole("button", { name: "Submit" }).click();
function simulateFormSubmit(email) {
    return { submitted: true, email };
}
let result = simulateFormSubmit("maya@example.com");
console.log(result.submitted === true);
```

---

## 5. Assertions Against The Rendered Page

Playwright's own expect works against the actual page checking things like whether specific text became visible after an action rather than checking a plain JavaScript value directly.

```javascript
// await expect(page.getByText("Welcome Maya")).toBeVisible();
function isTextVisible(renderedText, target) {
    return renderedText.includes(target);
}
console.log(isTextVisible("Welcome Maya to the dashboard", "Welcome Maya"));
```

---

## 6. Testing Across Multiple Browsers

The exact same Playwright test script can run against Chromium Firefox and WebKit which catches a bug that only shows up in one specific browser engine.

![The exact same test script runs against three different browser engines](../images/js-playwright/1789585379503-990417778.png)

*This catches a bug that only actually shows up in one specific engine*

```javascript
let browsers = ["chromium", "firefox", "webkit"];
console.log(browsers.length === 3);
console.log(browsers.includes("webkit"));
```

---

## 7. Headless Versus Headed Mode

Headless mode runs a browser with no visible window at all which is faster for automated pipelines while headed mode opens a real visible window useful for watching a test run manually.

| Mode | Visible Window |
|---|---|
| Headless | no |
| Headed | yes |

> **Playwright Also Auto Waits For Elements**
> 
> Playwright automatically waits for an element to actually become ready before interacting with it which avoids a whole category of flaky timing related test failures.

---

## 8. An Analogy For Playwright

Playwright behaves like a tireless robotic hand controlling a real mouse and keyboard in front of an actual screen rather than reaching directly into a program's underlying code.

> 💡 **An Analogy For Playwright**
> 
> Playwright is like a tireless robotic hand controlling a real mouse and keyboard in front of an actual screen. It clicks and types through the visible page itself rather than reaching directly into a program's underlying code.

---

## 9. Common Mistakes

- Writing so many slow end to end tests that a suite takes far too long to run
- Using a brittle locator tied to internal styling instead of visible text or role
- Forgetting Playwright already auto waits and adding unnecessary manual delays
- Testing logic Playwright never needed a real browser to verify in the first place

---

## 10. Key Takeaways

- Playwright automates a real browser clicking typing and reading a rendered page
- It sits at the top of the testing pyramid as the slowest but most realistic layer
- Locators describe exactly which element on a page a test wants to interact with
- The same test script can run across Chromium Firefox and WebKit
- Headless mode runs faster while headed mode shows a real visible window

