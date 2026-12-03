# Count Files by Extension

**Topic:** Find and Bulk Operations · **Level 3** (Hard) · **Problem #147** · Full Access

Source: https://algorithmxlr8.io/solve-devops/count-files-per-extension

## Task

How many files of each type are under `~/assets`? Write one line per extension to `~/ext-counts.txt` as `<extension> <count>`, sorted by extension. Every file has an extension.

## Checks

Your answer passes when all of these are true:

- [ ] `ext-counts.txt` has the count per extension

## Hints

<details><summary>Hint 1</summary>

`sed 's/.*\.//'` keeps only the text after the last dot.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `assets` · mode `755`
📁 `assets/css` · mode `755`
📄 `assets/css/print.css` · mode `644` · 0 bytes
📄 `assets/css/main.css` · mode `644` · 0 bytes
📁 `assets/img` · mode `755`
📄 `assets/img/hero.png` · mode `644` · 0 bytes
📁 `assets/img/icons` · mode `755`
📄 `assets/img/icons/cart.svg` · mode `644` · 0 bytes
📄 `assets/img/icons/user.svg` · mode `644` · 0 bytes
📄 `assets/img/icons/search.svg` · mode `644` · 0 bytes
📄 `assets/img/logo.png` · mode `644` · 0 bytes
📄 `assets/img/bg.png` · mode `644` · 0 bytes
📁 `assets/js` · mode `755`
📄 `assets/js/charts.js` · mode `644` · 0 bytes
📄 `assets/js/app.js` · mode `644` · 0 bytes
📄 `assets/js/vendor.js` · mode `644` · 0 bytes

## Try it

```bash
./lab.sh start count-files-per-extension
```
