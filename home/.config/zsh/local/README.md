# Machine-only shell config

`~/.zshrc` sources every `*.zsh` file here, in name order, as its last step.
Nothing here is committed except this README and `example.zsh.sample`: put
secrets and setup that belongs to one machine here (one file per concern, e.g.
`secrets.zsh`, `safe-chain.zsh`), never in `.zshrc`.

On a new machine, start from the example:

```sh
cp ~/.config/zsh/local/example.zsh.sample ~/.config/zsh/local/secrets.zsh
```

When an installer appends lines to `~/.zshrc`, move them into a file here.
