# unset

*Linux › 21: Environment Variables*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/unset

`unset` removes a variable entirely. That is different from setting it to an empty string, and the difference matters.

---

## 1. Removing Against Emptying

![An empty variable that exists against one that does not](../images/unset/1785570110156-189416510.png)

```bash
name=""
[ -z "$name" ] && echo "empty"        # empty
[ -v name ] && echo "exists"          # exists

unset name
[ -v name ] || echo "does not exist"  # does not exist
```

An empty variable is still defined. An unset one is not, and code that checks for definition rather than emptiness behaves differently.

---

## 2. Where It Shows Up

```bash
echo "${name:-default}"    # default if unset OR empty
echo "${name-default}"     # default only if unset
```

The colon is the difference. Without it, an empty value is accepted as a real value.

This matters for a setting where empty is a legitimate choice, such as a prefix you deliberately want to be nothing.

---

## 3. A Real-Life Analogy

A blank form field against no field at all.

Blank says somebody looked at it and left it empty. A missing field says the question was never asked. Software often needs to tell those apart.

---

## 4. Clearing Credentials

```bash
export AWS_SECRET_ACCESS_KEY="..."
aws s3 ls
unset AWS_SECRET_ACCESS_KEY
```

Removing a credential from the environment when you are finished with it is a small habit worth having, especially on a shared machine.

It does not remove it from your shell history, which is a separate problem and usually the bigger one.

---

## 5. Unsetting Functions

```bash
greet() { echo "hi"; }
unset -f greet        # remove the function
unset -v greet        # remove a variable of that name
```

A name can be both a variable and a function at once. The flags say which one you mean.

---

## 6. Some Cannot Be Unset

```bash
unset PATH        # allowed and a very bad idea
unset PWD         # the shell resets it immediately
unset UID         # refused, it is read only
```

Unsetting `PATH` leaves a shell where no command can be found. You can recover with a full path such as `/bin/bash`, and it is easier not to do it.

---

## 7. In Scripts

```bash
#!/bin/bash
set -u        # unset variables are an error

echo "$UNDEFINED"     # the script stops here
```

`set -u` turns a typo in a variable name into an immediate error instead of an empty string that quietly propagates.

Combined with `unset` for cleanup, it makes a script's assumptions explicit rather than accidental.

---

