# Git Hooks

*Git › 13: Advanced Git*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/git-hooks

A hook is a script Git runs at a particular point. It is how you enforce a rule at the moment it matters rather than in a document nobody reads.

---

## 1. Scripts in a Directory

![A pre-commit hook deciding whether the commit proceeds](../images/git-hooks/1785586170958-192868472.png)

```bash
ls .git/hooks/
# pre-commit.sample  commit-msg.sample  pre-push.sample

cat > .git/hooks/pre-commit <<'EOF'
#!/bin/sh
npm run lint || exit 1
EOF
chmod +x .git/hooks/pre-commit
```

A non-zero exit stops the operation. That is the whole interface.

---

## 2. The Useful Ones

| Hook | Runs |
|---|---|
| pre-commit | Before the commit is created |
| commit-msg | With the message can reject it |
| pre-push | Before anything is sent to a remote |
| post-merge | After a successful merge |
| pre-receive | On the server before accepting a push |

`pre-receive` is the only one that cannot be skipped, because it runs on the server.

---

## 3. A Real-Life Analogy

A spellchecker that will not let you send the email.

It catches the obvious mistake at the moment you were about to make it. Useful, and not a substitute for proofreading.

---

## 4. Hooks Are Not Committed

```bash
git config core.hooksPath .githooks
git add .githooks/pre-commit
```

`.git/hooks` is not part of the repository, so a hook you write is yours alone. Pointing `core.hooksPath` at a tracked directory is how you share them.

---

## 5. Tooling

```bash
npx husky init
echo "npm test" > .husky/pre-commit

pip install pre-commit
pre-commit install
```

These manage the hook directory and the installation step, so a new clone gets the hooks after one command.

---

## 6. Keep Them Fast

```bash
npx lint-staged        # only the files being committed
```

A pre-commit hook taking thirty seconds gets bypassed within a week. Lint only the staged files and leave the full suite to CI.

---

## 7. They Can Be Skipped

```bash
git commit --no-verify
git push --no-verify
```

Client side hooks are a convenience, not a control. Anything that must not be bypassed belongs in branch protection or a server side hook.

---

