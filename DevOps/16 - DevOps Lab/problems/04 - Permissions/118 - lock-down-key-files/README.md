# Lock Down Every Private Key

**Topic:** Permissions · **Level 3** (Hard) · **Problem #118** · Full Access

Source: https://algorithmxlr8.io/solve-devops/lock-down-key-files

## Task

`~/certs` holds TLS material for several services. Every file ending in `.key` or `.pem`, at any depth, must be `600`. Leave every other file as it is.

## Checks

Your answer passes when all of these are true:

- [ ] Every `.key` and `.pem` file is `600`
- [ ] Other files are still `644`

## Hints

<details><summary>Hint 1</summary>

Group two `-name` tests with escaped parentheses and `-o` for OR.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `certs` · mode `755`
📁 `certs/web` · mode `755`
📄 `certs/web/tls.pem` · mode `644` · 2 bytes
📄 `certs/web/README` · mode `644` · 2 bytes
📁 `certs/ca` · mode `755`
📄 `certs/ca/root.crt` · mode `644` · 2 bytes
📄 `certs/ca/root.pem` · mode `644` · 2 bytes
📁 `certs/api` · mode `755`
📄 `certs/api/server.key` · mode `644` · 2 bytes
📄 `certs/api/server.crt` · mode `644` · 2 bytes

## Try it

```bash
./lab.sh start lock-down-key-files
```
