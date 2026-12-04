# printenv

*Linux › 21: Environment Variables*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/printenv

`printenv` prints environment variables. It overlaps heavily with `env` and is slightly better for reading one value.

---

## 1. One Value or All

![printenv showing everything or one named variable](../images/printenv/1785570110156-742209850.png)

```bash
printenv              # everything
printenv PATH         # just this one
printenv HOME USER    # two of them
```

Naming a variable prints only its value with no name and no equals sign, which is exactly what a script wants.

---

## 2. Against echo

```bash
echo $PATH          # prints an empty line if unset
printenv PATH       # prints nothing and exits non zero if unset
```

The exit status is the difference. `printenv` lets a script tell an unset variable from an empty one.

```bash
printenv API_KEY > /dev/null || { echo "API_KEY not set" >&2; exit 1; }
```

---

## 3. A Real-Life Analogy

Asking for one item from a list against being handed the whole list.

Both give you the answer. Only one of them means you have to search for it afterwards.

---

## 4. It Only Sees Exported Variables

```bash
name="Asha"
printenv name        # nothing, it was never exported

export name="Asha"
printenv name        # Asha
```

A shell variable is not an environment variable until it is exported. This catches people who set something, see it with `echo`, and then find a child process cannot see it.

```bash
set | grep name       # shell variables too
declare -p name       # what it actually is
```

---

## 5. env or printenv

| Task | Better tool |
|---|---|
| List everything | Either |
| Get one value | printenv |
| Run with a modified environment | env |
| Run with an empty environment | env -i |
| In a shebang line | env |

---

## 6. Checking Inside a Container

```bash
docker exec mycontainer printenv
kubectl exec mypod -- printenv
```

Containers are configured almost entirely through environment variables. When an application in a container misbehaves, printing its environment is usually the first useful step.

---

## 7. Not for Secrets

```bash
printenv | grep -i secret
```

Anything in the environment can be read by the process owner and by root. It is visible in `/proc` and it can end up in a crash dump.

Fine for configuration. Not the right place for a database password on a machine other people can log into.

---

