# mdcat

Renders Markdown in the terminal with headings, lists, tables, code blocks and links styled, and images shown inline in terminals that support them.

## Install

Not in Ubuntu's apt repos, so it builds from crates.io with cargo:

```bash
cargo install mdcat --locked
```

Releases after 2.14.0 need `rustc` 1.95 or newer. If your toolchain is older, pin 2.14.0, which needs only `rustc` 1.83:

```bash
cargo install mdcat --locked --version 2.14.0
```

The binary lands in `~/.cargo/bin/mdcat`, which `rustup` adds to `PATH`.

## Usage

```bash
mdcat README.md
mdcat --paginate README.md   # page through long files
```

When output is piped, mdcat drops the styling, so use `--paginate` rather than piping into `less`.
