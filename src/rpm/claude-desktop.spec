%global debug_package %{nil}
%global __os_install_post %{nil}
%global _build_id_links none
%global source_date_epoch_from_changelog 0

Name:           claude-desktop
Version:        %{ver}
Release:        1
Summary:        Claude Desktop, repackaged from the official .deb
License:        Proprietary
URL:            https://claude.ai
ExclusiveArch:  x86_64
# Bundled Electron libraries must not be advertised or auto-required.
AutoReqProv:    no
Requires:       gtk3 libnotify nss xdg-utils at-spi2-core libdrm mesa-libgbm libxcb
Requires:       libsecret libXtst libuuid pipewire-libs alsa-lib xdg-desktop-portal
Recommends:     libayatana-appindicator-gtk3 ca-certificates bubblewrap socat openssh-clients
Recommends:     qemu-system-x86 edk2-ovmf virtiofsd

%description
Anthropic's Claude Desktop for Linux, converted from the Debian package.
Fedora is not officially supported.

%install
tar -xf %{data} -C %{buildroot}
rm -rf %{buildroot}/usr/share/lintian
install -Dm644 %{buildroot}/usr/lib/claude-desktop/resources/linux-mime/com.anthropic.Claude.xml \
  %{buildroot}/usr/share/mime/packages/com.anthropic.Claude.xml

%files
/usr/bin/claude-desktop
/usr/lib/claude-desktop
/usr/share/applications/com.anthropic.Claude.desktop
/usr/share/doc/claude-desktop
/usr/share/icons/hicolor/*/apps/claude-desktop.png
/usr/share/pixmaps/claude-desktop.png
/usr/share/mime/packages/com.anthropic.Claude.xml
