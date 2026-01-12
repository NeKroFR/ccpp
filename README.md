# ccpp

Git hooks template to work with `.cpp` locally while the remote repo stores `.cc`.

## How it works

| Event | What happens |
|---|---|
| `git commit` | `.cpp` files are committed as `.cc` |
| `git checkout` / `git pull` | `.cc` files are renamed to `.cpp` in your working tree |


## Setup

```sh
curl -fsSL https://raw.githubusercontent.com/NeKroFR/ccpp/refs/heads/main/setup-hooks.sh | bash
```

If hooks already exist in `.git/hooks/`, they are preserved and chained.
Won't reinstall if the hooks are already present.
