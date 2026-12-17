#!/bin/bash
set -e

REPO_DIR="$HOME/openargentos-repo"
GPG_EMAIL="el-tavo78@hotmail.com"

if [ -z "$1" ]; then
    echo "Uso: $0 /ruta/al/paquete.deb"
    exit 1
fi

DEB_FILE="$1"
if [ ! -f "$DEB_FILE" ]; then
    echo "❌ No existe: $DEB_FILE"
    exit 1
fi

cd "$REPO_DIR"

echo "📦 Copiando $(basename "$DEB_FILE") al pool..."
cp "$DEB_FILE" pool/main/

# Opcional: borrar versiones viejas del mismo paquete (deja solo la más nueva)
PKG_NAME=$(dpkg-deb -f "$DEB_FILE" Package)
echo "🧹 Limpiando versiones anteriores de $PKG_NAME..."
find pool/main -maxdepth 1 -name "${PKG_NAME}_*.deb" ! -name "$(basename "$DEB_FILE")" -delete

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

echo "🔐 Ingresá tu contraseña GPG (no se mostrará en pantalla):"
read -s -p "Passphrase: " GPG_PASS
echo ""

gpg --batch --yes --pinentry-mode loopback --passphrase "$GPG_PASS" \
    --default-key "$GPG_EMAIL" --clearsign \
    -o dists/stable/InRelease dists/stable/Release

gpg --batch --yes --pinentry-mode loopback --passphrase "$GPG_PASS" \
    --default-key "$GPG_EMAIL" --armor --detach-sign \
    -o dists/stable/Release.gpg dists/stable/Release

unset GPG_PASS

echo "✅ Índices y firmas actualizados."
echo ""
echo "Ahora subí los cambios a GitHub:"
echo "  cd ~/openargentos-repo"
echo "  git add ."
echo "  git commit -m \"Publicar $PKG_NAME\""
echo "  git push"
