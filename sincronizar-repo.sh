#!/bin/bash
set -e

REPO="$HOME/openargentos-repo"
GPG_EMAIL="el-tavo78@hotmail.com"
MENSAJE="${1:-Actualizar repositorio APT}"

cd "$REPO"

echo "📊 1/4 Regenerando índice de paquetes..."
dpkg-scanpackages pool/main /dev/null > dists/stable/main/binary-amd64/Packages
gzip -k -9 -f dists/stable/main/binary-amd64/Packages

echo "📝 2/4 Regenerando archivo Release..."
apt-ftparchive \
    -o APT::FTPArchive::Release::Suite="stable" \
    -o APT::FTPArchive::Release::Codename="stable" \
    -o APT::FTPArchive::Release::Architectures="amd64" \
    -o APT::FTPArchive::Release::Components="main" \
    release dists/stable > dists/stable/Release

echo "🔐 3/4 Firmando con tu clave GPG..."
read -s -p "Passphrase GPG: " GPG_PASS
echo ""

gpg --batch --yes --pinentry-mode loopback --passphrase "$GPG_PASS" \
    --default-key "$GPG_EMAIL" --clearsign \
    -o dists/stable/InRelease dists/stable/Release

gpg --batch --yes --pinentry-mode loopback --passphrase "$GPG_PASS" \
    --default-key "$GPG_EMAIL" --armor --detach-sign \
    -o dists/stable/Release.gpg dists/stable/Release

unset GPG_PASS

echo "🚀 4/4 Subiendo cambios a GitHub..."
git add -A

if git diff --cached --quiet; then
    echo "ℹ️  No hubo cambios nuevos para subir."
else
    git commit -m "$MENSAJE"
    git push
    echo "✅ ¡Listo! GitHub Pages actualiza en 1-2 minutos."
fi

echo ""
echo "Paquetes actualmente en el repositorio:"
ls pool/main/*.deb 2>/dev/null | xargs -n1 basename
