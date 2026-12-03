# Fix Permissions on a Web Root

**Topic:** Permissions · **Level 2** (Medium) · **Problem #101** · Full Access

Source: https://algorithmxlr8.io/solve-devops/web-root-dirs-and-files

## Task

Permissions in `~/site` are a mess after a bad upload. Set every directory (including `~/site` itself) to `755` and every file to `644`.

## Checks

Your answer passes when all of these are true:

- [ ] Every directory has mode `755`
- [ ] Every file has mode `644`

## Hints

<details><summary>Hint 1</summary>

`chmod -R 755` would make every file executable. Use `find -type d` and `find -type f` to treat them differently.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `site` · mode `755`
📄 `site/index.html` · mode `600` · 2 bytes
📁 `site/css` · mode `700`
📄 `site/css/main.css` · mode `640` · 2 bytes
📁 `site/img` · mode `711`
📁 `site/img/icons` · mode `755`
📄 `site/img/icons/cart.svg` · mode `644` · 2 bytes
📄 `site/img/logo.png` · mode `755` · 2 bytes
📁 `site/js` · mode `777`
📄 `site/js/app.js` · mode `777` · 2 bytes

## Try it

```bash
./lab.sh start web-root-dirs-and-files
```
