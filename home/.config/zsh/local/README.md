# Machine-only shell config

`~/.zshrc` sources every `*.zsh` file here, in name order, as its last step.
Nothing here but this README is committed: put secrets and setup that belongs
to one machine here (one file per concern, e.g. `secrets.zsh`,
`safe-chain.zsh`), never in `.zshrc`.

When an installer appends lines to `~/.zshrc`, move them into a file here.
