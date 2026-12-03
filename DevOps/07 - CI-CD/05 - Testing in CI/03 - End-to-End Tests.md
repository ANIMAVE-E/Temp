# End-to-End Tests

*CI/CD › Testing in CI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-end-to-end-tests

End-to-end tests exercise a complete real user flow through an entire application from the user interface all the way through every backend layer.

This topic covers this test type sitting at the narrow top of the testing pyramid following unit and integration tests covered in the two previous topics.

These tests provide the strongest possible confidence a feature genuinely works at the cost of speed and reliability compared to lower level tests.

The next topic smoke tests covers a specific much narrower application of this same end-to-end testing approach.

---

## 1. What is It?

An end-to-end test simulates a real user interacting with the complete running application verifying an entire flow works correctly start to finish.

- Exercises the full application stack frontend through backend exactly as a real user would
- Verifies a complete meaningful user flow not just one isolated piece of it

![A user opens the app clicks through a real flow and sees the expected result exactly what this test type verifies](../images/ci-cd-end-to-end-tests/1785623474085-638681568.png)

*The core defining scenario this test type covers*

---

## 2. Why Do We Need It?

Even with strong unit and integration test coverage something can still break specifically in how all the pieces come together for a real user.

- Provides the strongest most direct confidence that a feature genuinely works for real users
- Catches issues specifically in how every layer of the application comes together in practice

![End-to-end tests sit at the narrow top of the testing pyramid few in number but individually quite valuable](../images/ci-cd-end-to-end-tests/1785623475490-614524975.png)

*Their intentionally limited but important role*

---

## 3. Real-World Use Case

An end-to-end test verifies a user can log in add an item to their cart and successfully complete checkout all through the real actual application.

```javascript
test('user can complete a purchase', async () => {
  await page.goto('/login');
  await page.fill('#email', 'user@example.com');
  await page.click('#login-button');
  await page.click('#add-to-cart');
  await page.click('#checkout');
  await expect(page.locator('#confirmation')).toBeVisible();
});
```

---

## 4. How It Works

1. A real or realistic browser drives the actual application exactly as a genuine user would
2. It performs a full meaningful sequence of real actions not just a single isolated step
3. It verifies the final expected outcome is genuinely visible and correct at the end

---

## 5. Syntax

```bash
$ npx playwright test
```

```bash
$ npx cypress run
```

- Playwright and Cypress are among the most widely used tools for this specific test type
- Both drive a real browser closely simulating genuine user interaction

---

## 6. Hands-On Example

- Identify one genuinely critical user flow in your application
- Write an end-to-end test exercising that complete flow from start to finish
- Run it against a real deployed test environment to confirm it works correctly

```bash
$ npx playwright test checkout.spec.ts
```

---

## 7. Output and its Explanation

```bash
✓ user can complete a purchase (4.2s)
1 passed
```

- This confirms the entire real flow works correctly end to end exactly as a genuine user would experience it
- This is meaningfully stronger evidence than any combination of lower level tests alone could provide

---

## 8. Production Example

![An end-to-end test is inherently slower and more prone to flakiness than a lower level unit or integration test](../images/ci-cd-end-to-end-tests/1785623476898-972195718.png)

*A genuine well known tradeoff of this approach*

Production teams deliberately keep their end-to-end test suite small and focused specifically on the most genuinely critical user flows rather than attempting broad coverage.

```bash
# A handful of critical flows, not hundreds of end-to-end tests
login, checkout, password-reset
```

This focused scope keeps the suite maintainable despite the inherent overhead of this test type.

---

## 9. Best Practices

- Reserve end-to-end tests specifically for genuinely critical high value user flows
- Use explicit waits for actual application state rather than a fixed arbitrary delay
- Run end-to-end tests against a realistic close to production test environment

---

## 10. Common Mistakes

- Writing far too many end-to-end tests attempting broad coverage this test type is not suited for
- Using a fixed arbitrary sleep instead of waiting for actual specific application state

| Mistake | Consequence |
|---|---|
| Too many end-to-end tests attempted | Slow hard to maintain suite with diminishing returns |
| Fixed sleep instead of explicit waits | Flaky tests that fail intermittently and unpredictably |

Keeping this suite intentionally small and well targeted avoids both of these common pitfalls.

---

## 11. Security Performance & Cost Optimization

End-to-end tests are the most compute expensive test type reserving them for genuinely critical flows keeps this cost proportionate to their real value.

---

## 12. Limitations

End-to-end tests are inherently slower and more prone to environmental flakiness than any lower level test type in the pyramid.

---

## 13. Debugging & Troubleshooting

![A flaky end-to-end test should be fixed by adding explicit waits rather than relying on fixed arbitrary timing](../images/ci-cd-end-to-end-tests/1785623478384-663057780.png)

*The standard correct fix for this very common problem*

| Symptom | Fix |
|---|---|
| End-to-end test flaky intermittent failures | add explicit waits for actual state rather than fixed timing |
| Test suite growing slow and hard to maintain | reconsider scope keeping only genuinely critical flows |

---

## 14. Key Takeaways

- An end-to-end test verifies a complete real user flow through the entire application
- It sits at the narrow top of the testing pyramid providing strong but expensive confidence
- This test type should be reserved for genuinely critical user flows not broad coverage
- Explicit waits for real state not fixed timing are essential for keeping this test type reliable
