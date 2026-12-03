# Install Dotfiles with Symlinks

**Topic:** Environment and Shell Config · **Level 3** (Hard) · **Problem #269** · Full Access

Source: https://algorithmxlr8.io/solve-devops/install-dotfiles-with-symlinks

## Task

Your dotfiles live in `~/dotfiles` (`bashrc`, `vimrc`, `gitconfig`). Back up the existing `~/.bashrc` to `~/.bashrc.bak`, then make `~/.bashrc`, `~/.vimrc` and `~/.gitconfig` symbolic links to the files in `~/dotfiles`.

## Checks

Your answer passes when all of these are true:

- [ ] `.bashrc.bak` holds the old `.bashrc`
- [ ] `.bashrc`, `.vimrc` and `.gitconfig` link to `dotfiles`

## Hints

<details><summary>Hint 1</summary>

Move the old file out of the way before creating the link.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `dotfiles` · mode `755`
📄 `dotfiles/gitconfig` · mode `644` · 21 bytes
📄 `dotfiles/vimrc` · mode `644` · 11 bytes
📄 `dotfiles/bashrc` · mode `644` · 25 bytes
📄 `.bashrc` · mode `644` · 17 bytes

## Try it

```bash
./lab.sh start install-dotfiles-with-symlinks
```
