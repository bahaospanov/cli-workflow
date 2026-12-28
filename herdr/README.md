# herdr — patched build

[herdr](https://github.com/herdrdev/herdr) 0.9.4 plus one local fix:
**images in herdr panes also show when herdr runs inside tmux** (my commit
`feat: show kitty graphics in a tmux-hosted client`). Stock herdr writes Kitty
graphics straight to the terminal; tmux drops those sequences, so under tmux
images never appear.

## Files

- `herdr.rb` — formula template for my local Homebrew tap `baha/local`:
  homebrew-core's 0.9.4 formula (0.9.5 has bugs) with the patch, no bottle,
  and a `revision` that marks the patched build.
- `tmux-kitty-graphics.patch` — the fix, a `git format-patch` of my commits on
  top of tag `v0.9.4` (`7e26bad9`).
- `scripts/install-herdr.sh` — writes the tap's formula (`herdr.rb`, then
  `__END__`, then the patch) and has brew build herdr from source.

## Install

```sh
./setup.sh --only herdr            # from the repo root
./herdr/scripts/install-herdr.sh   # same thing, directly
```

brew compiles herdr, pulling Rust and Zig 0.16 in as build dependencies, so
it takes a few minutes. Rerunning is cheap: it rebuilds only when the formula
changed. Because brew applies the patch itself, `brew reinstall` and
`brew upgrade` keep the fix.

The script stops, and you rerun it after one manual step, when:

- the formula isn't trusted yet (any fresh machine): run
  `brew trust --formula baha/local/herdr`. Homebrew 7 won't load formulae from
  an untrusted tap, so without it brew can't build herdr.
- homebrew-core's `herdr` got installed first: run `brew uninstall herdr`.
  brew takes a formula name from one tap only.

Afterwards quit and restart herdr. The fix lives only in the client, so a
running herdr server can stay up.

## Runtime requirements

- tmux with `allow-passthrough on`: set in `tmux/tmux.conf`; tested on tmux
  3.7b. While attached, herdr widens its own pane to `all` and restores the
  previous value on exit.
- Outer terminal Ghostty, Kitty, WezTerm or Rex: herdr recognizes it from tmux's
  `client_termname` / `client_termtype`.
- herdr's `kitty_graphics` setting left at its default (on).

## Changing the fix

```sh
HERDR_CFG="<cli-workflow checkout>/herdr"
git clone https://github.com/herdrdev/herdr ~/code/herdr
cd ~/code/herdr
git switch -c tmux-kitty-graphics v0.9.4
git am "$HERDR_CFG/tmux-kitty-graphics.patch"
# edit and commit; try a build with:
ZIG="$(brew --prefix zig@0.16)/bin/zig" cargo build --release
git format-patch v0.9.4..tmux-kitty-graphics --stdout > "$HERDR_CFG/tmux-kitty-graphics.patch"
```

Then bump `revision` in `herdr.rb` and rerun the install script.

## Moving to a newer herdr

Rebase the branch onto the new tag and regenerate the patch from that tag. In
`herdr.rb`, take `url`, `sha256` and any changed build steps from
homebrew-core's formula for that version and drop `revision`, keeping
`patch :DATA` and leaving out the bottle block. Update every `v0.9.4` here.
