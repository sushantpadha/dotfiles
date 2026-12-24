# Dotfiles maintenance prompt

1. Review the staged diff and shared config for hostnames, private paths, hardware, and per-project setup. Inspect existing `.local` overrides before moving settings. Keep private values out of the report and staged diff.
2. Move machine and project values to ignored `.local` files. Use `bash/env.local` for paths and environment variables and `bash/aliases.local` for local commands. Put rebuild instructions in private `vault/machine` notes.
3. Put portable defaults in the shared config. Define a shared variable there even when one machine overrides its value locally. For example, every host gets `SHCRIPTS_DIR` with a `$HOME/shcripts` default, while the Jekyll gem path belongs to the machine that builds the site.
4. Check source order and keep one effective definition per setting. Test shared config with and without optional tools, then check that local overrides still win and `*.local` files remain ignored.
