# claude-desktop-fedora

Repackages Anthropic's official Claude Desktop `.deb` as an RPM for Fedora.

> Unsupported: Anthropic's [Linux beta](https://code.claude.com/docs/en/desktop-linux)
> covers only Debian and Ubuntu. For personal use; do not redistribute the built packages.

## Quick start

```bash
sudo dnf install podman curl gnupg2 binutils make
make link                  # puts claude-desktop-upgrade on PATH
claude-desktop-upgrade     # build and install; asks for your sudo password
```

## Usage

| Command | Make target | Does |
|---|---|---|
| `claude-desktop-upgrade` | `make upgrade` | Check, build, install |
| `claude-desktop-upgrade --check` | `make check` | Report whether a new version exists |
| | `make build` | Build the newest RPM into `dist/` |
| | `make lint` | Check the scripts |
| | `make test` | Run the offline tests |
| | `make clean` | Delete built packages |

The app does not update itself. After an upgrade, quit and reopen Claude.

## Layout

```
src/bin/claude-desktop-upgrade   command you run
src/build.sh                     download, verify, build (in a Fedora container)
src/lib/common.sh                settings and signature verification
src/rpm/claude-desktop.spec      RPM recipe and Fedora dependencies
tests/                           offline tests
docs/                            maintenance and troubleshooting
dist/                            built RPMs (ignored by git)
```

## Verification

The pinned signing key verifies `Release`, which lists the checksum of `Packages`,
which lists the checksum of the `.deb`. A failure stops the build.
The resulting RPM is unsigned, so it is installed with `--nogpgcheck`.

See [docs/maintenance.md](docs/maintenance.md) for Cowork setup, rollback and troubleshooting.
