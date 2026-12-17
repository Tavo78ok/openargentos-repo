#!/bin/bash
set -e

REPO_DIR="$HOME/openargentos-repo"
GPG_EMAIL="el-tavo78@hotmail.com"
ORIGEN="$1"

if [ -z "$ORIGEN" ] || [ ! -d "$ORIGEN" ]; then
    echo "Uso: $0 /ruta/a/carpeta/con/los/.deb"
    exit 1
fi

cd "$REPO_DIR"

echo "📦 Copiando todos los .deb desde $ORIGEN ..."
cp "$ORIGEN"/*.deb pool/main/

echo "📊 Regenerando índice (se queda con la versión más nueva de cada app)..."
dpkg-scanpackages pool/main /dev/null > dists/stable/main/binary-amd64/Packages
gzip -k -9 -f dists/stable/main/binary-amd64/Packages

echo "📝 Regenerando Release..."
apt-ftparchive \
    -o APT::FTPArchive::Release::Suite="stable" \
    -o APT::FTPArchive::Release::Codename="stable" \
    -o APT::FTPArchive::Release::Architectures="amd64" \
    -o APT::FTPArchive::Release::Components="main" \
    release dists/stable > dists/stable/Release

echo "🔐 Ingresá tu contraseña GPG:"
read -s -p "Passphrase: " GPG_PASS
echo ""

gpg --batch --yes --pinentry-mode loopback --passphrase "$GPG_PASS" \
    --default-key "$GPG_EMAIL" --clearsign \
    -o dists/stable/InRelease dists/stable/Release

gpg --batch --yes --pinentry-mode loopback --passphrase "$GPG_PASS" \
    --default-key "$GPG_EMAIL" --armor --detach-sign \
    -o dists/stable/Release.gpg dists/stable/Release

unset GPG_PASS

echo "✅ Índices y firmas listos."
echo "Ahora subí todo a GitHub:"
echo "  cd $REPO_DIR"
echo "  git add ."
echo "  git commit -m \"Incluir nuevas apps en el repo\""
echo "  git push"
