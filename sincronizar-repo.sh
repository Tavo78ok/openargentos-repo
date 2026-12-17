#!/bin/bash
set -e
REPO="$HOME/openargentos-repo"
GPG_EMAIL="el-tavo78@hotmail.com"
MSG="${1:-Actualizar repositorio APT}"

cd "$REPO"

echo "📊 Regenerando índices..."
dpkg-scanpackages pool/main /dev/null > dists/stable/main/binary-amd64/Packages
gzip -k -9 -f dists/stable/main/binary-amd64/Packages

echo "📝 Regenerando Release..."
apt-ftparchive \
    -o APT::FTPArchive::Release::Suite="stable" \
    -o APT::FTPArchive::Release::Codename="stable" \
    -o APT::FTPArchive::Release::Architectures="amd64" \
    -o APT::FTPArchive::Release::Components="main" \
    release dists/stable > dists/stable/Release

echo ""
read -s -p "🔐 Passphrase GPG: " GPG_PASS
echo ""

gpg --batch --yes --pinentry-mode loopback --passphrase "$GPG_PASS" \
    --default-key "$GPG_EMAIL" --clearsign \
    -o dists/stable/InRelease dists/stable/Release
gpg --batch --yes --pinentry-mode loopback --passphrase "$GPG_PASS" \
    --default-key "$GPG_EMAIL" --armor --detach-sign \
    -o dists/stable/Release.gpg dists/stable/Release

unset GPG_PASS

git add -A
git commit -m "$MSG" || echo "Sin cambios para commitear"
git push
echo "✅ Listo. GitHub Pages actualiza en 1-2 minutos."
