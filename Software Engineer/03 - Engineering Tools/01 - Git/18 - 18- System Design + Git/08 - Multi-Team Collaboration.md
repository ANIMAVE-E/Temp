# Multi-Team Collaboration

*Git › 18: System Design + Git*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/multi-team-collaboration

Several teams in one codebase works when the boundaries are explicit. Most of the friction comes from boundaries that exist in people's heads and nowhere else.

---

## 1. Make the Boundaries Real

![Ownership rules and clear interfaces letting teams move independently](../images/multi-team-collaboration/1785586812988-387817507.png)

```bash
# CODEOWNERS
/services/payments/   @payments-team
/services/orders/     @orders-team
/packages/core/       @platform-team
/infra/               @sre-team
```

A directory structure that matches team ownership makes review routing automatic and makes it obvious who to ask.

---

## 2. Interfaces Not Implementations

```typescript
// packages/contracts/orders.ts
export interface OrderService {
  create(input: CreateOrderInput): Promise<Order>;
}
```

Teams should depend on each other's interfaces rather than reaching into internals. Otherwise every change is a cross team negotiation.

---

## 3. A Real-Life Analogy

Flatmates with a written agreement.

Whose shelf, whose turn, how noise works. Written down it is boring and it prevents the arguments that otherwise happen monthly.

---

## 4. Cross Team Changes

```bash
# 1. propose the interface change, get agreement
# 2. add the new thing, keep the old
# 3. each team migrates on their own schedule
# 4. remove the old thing once everyone has moved
```

Expand then contract again. It is the only pattern that lets teams move at different speeds without blocking each other.

---

## 5. Shared Standards

```markdown
# CONTRIBUTING.md
- Conventional commits
- Squash merge
- Branch naming
- Required reviews from the owning team
```

Teams can differ on plenty. Commit format, merge style and branch naming are worth being the same everywhere, because they affect everyone reading the history.

---

## 6. Do Not Block on Review

```bash
# CODEOWNERS requires the owning team
# other teams can comment without blocking
```

Requiring approval from four teams means nothing ever merges. Require the owner and let everyone else comment.

---

## 7. Own the Ripples

If your team lands a change that breaks three other teams' branches, helping them is part of the work. A team that refactors and disappears is why the next refactor gets resisted.

```bash
gh pr list --search "is:open"        # who will be affected
```

---

