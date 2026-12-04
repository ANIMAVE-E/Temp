# whereis

*Linux › 12: Searching*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/whereis

`whereis` finds a command's binary, its source and its manual page. It looks in a fixed set of standard locations rather than in `PATH`.

---

## 1. Three Kinds of Answer

![whereis reporting the binary source and manual page](../images/whereis/1785568892219-931379978.png)

```bash
whereis nginx
nginx: /usr/sbin/nginx /etc/nginx /usr/share/nginx /usr/share/man/man8/nginx.8.gz
```

One command gives you the program, its configuration directory and its manual page. `which` would only have told you the first.

---

## 2. It Ignores PATH

This is the important difference. `which` searches your `PATH`. `whereis` searches a built in list of standard directories.

```bash
whereis -b nginx     # binary only
whereis -m nginx     # manual page only
whereis -s nginx     # source only
```

So `whereis` can find things that are not in your `PATH`, such as an administrative binary in `/usr/sbin` that a normal user cannot run directly.

---

## 3. A Real-Life Analogy

A building directory against following the corridor you happen to be in.

The directory lists every department and where each one sits. Walking the corridor only finds what is on your route.

---

## 4. Which One to Use

| Question | Tool |
|---|---|
| Which binary will run | which or type |
| Where is this thing installed | whereis |
| Where is its manual | whereis -m |
| Is it a builtin or an alias | type |
| Every file the package installed | dpkg -L or rpm -ql |

That last row is the complete answer when `whereis` is not enough. The package manager knows exactly what it put where.

---

## 5. Finding Config You Cannot Locate

```bash
whereis nginx
nginx: /usr/sbin/nginx /etc/nginx ...
```

This is where it earns its keep. You install something and cannot find its configuration. `whereis` often shows the config directory alongside the binary in one line.

---

## 6. When It Finds Nothing

```bash
whereis mytool
mytool:
```

An empty result means the program is not in any standard location. That is normal for anything installed into an unusual prefix or into your home directory.

```bash
which mytool          # is it in PATH at all
find / -name mytool -type f 2>/dev/null   # last resort
```

---

