# Maintenance

## Cowork setup

Enable virtualization in firmware, then run `sudo usermod -aG kvm $USER` and log in again.
QEMU, OVMF and virtiofsd are installed as recommended packages.
If `/dev/vhost-vsock` is missing: `sudo modprobe vhost_vsock`.

## Rollback and removal

The two newest RPMs are kept in `dist/` after an upgrade.

    sudo dnf downgrade --nogpgcheck dist/claude-desktop-<old>-1.x86_64.rpm
    sudo dnf remove claude-desktop

## Troubleshooting

- **signature check FAILED:** do not bypass it. Compare `KEY_FINGERPRINT` in
  `src/lib/common.sh` with the official docs. On 2026-12-24 the repository's `InRelease`
  had a bad signature while `Release` + `Release.gpg` were good, so those are used.
- **Container image not found** (right after a Fedora release):
  `FEDORA=45 make build`.
- **New version fails to start:** compare the `.deb`'s `Depends:` and `postinst` with
  the spec, and run `ldd /usr/lib/claude-desktop/claude-desktop | grep 'not found'`.

## Differences from the .deb

Left out: apt repository setup, AppArmor profile, GNOME Shell search provider and the
`/usr/bin/ccd` link. If a build ships `resources/bin/ccd` and you want it, add it to the spec.
