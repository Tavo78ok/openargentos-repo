#!/bin/bash
set -e
REPO_DIR="$HOME/openargentos-repo"
cd "$REPO_DIR"

# Regenerar índices
dpkg-scanpackages pool/main /dev/null > dists/stable/main/binary-amd64/Packages
gzip -k -9 -f dists/stable/main/binary-amd64/Packages

# Regenerar Release
apt-ftparchive \
    -o APT::FTPArchive::Release::Suite="stable" \
    -o APT::FTPArchive::Release::Codename="stable" \
    -o APT::FTPArchive::Release::Architectures="amd64" \
    -o APT::FTPArchive::Release::Components="main" \
    release dists/stable > dists/stable/Release

echo "Listo. Ahora firmá con:"
echo "gpg --batch --yes --pinentry-mode loopback --passphrase 'TU_CLAVE' --default-key 'el-tavo78@hotmail.com' --clearsign -o dists/stable/InRelease dists/stable/Release"
echo "gpg --batch --yes --pinentry-mode loopback --passphrase 'TU_CLAVE' --default-key 'el-tavo78@hotmail.com' --armor --detach-sign -o dists/stable/Release.gpg dists/stable/Release"
