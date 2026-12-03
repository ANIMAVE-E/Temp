# Secure an API Key File

**Topic:** Permissions · **Level 1** (Easy) · **Problem #92** · Full Access

Source: https://algorithmxlr8.io/solve-devops/secure-an-api-key

## Task

`~/secrets/api.key` is readable by everyone. Change it so only you can read and write it, and nobody else has any access (mode `600`).

## Checks

Your answer passes when all of these are true:

- [ ] `secrets/api.key` has mode `600`

## Hints

<details><summary>Hint 1</summary>

In octal, 6 is read plus write (4 + 2) and 0 is no access.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `secrets` · mode `755`
📄 `secrets/api.key` · mode `644` · 20 bytes

## Try it

```bash
./lab.sh start secure-an-api-key
```
