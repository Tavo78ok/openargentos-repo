#!/bin/bash
set -e

REPO="$HOME/openargentos-repo"
SRC="$HOME/Descargas/01-PORTAFOLIO OPENARGENTOS"
GPG_EMAIL="el-tavo78@hotmail.com"

if [ ! -d "$SRC" ]; then
    echo "❌ No existe la carpeta: $SRC"
    exit 1
fi

cd "$REPO"
mkdir -p pool/main

echo "📦 Buscando todos los .deb dentro del portafolio..."
find "$SRC" -type f -name "*.deb" -print0 | while IFS= read -r -d '' file; do
    echo "  → $(basename "$file")"
    cp -u "$file" pool/main/
done

echo "🧹 Eliminando versiones viejas si hay paquetes repetidos..."
python3 - << 'PY'
import os, glob, subprocess
from functools import cmp_to_key

pool = os.path.expanduser("~/openargentos-repo/pool/main")
pkgs = {}
for f in glob.glob(os.path.join(pool, "*.deb")):
    out = subprocess.check_output(["dpkg-deb", "-f", f, "Package", "Version"], text=True)
    data = dict(line.split(": ", 1) for line in out.strip().splitlines() if ": " in line)
    pkg, ver = data.get("Package"), data.get("Version")
    if pkg and ver:
        pkgs.setdefault(pkg, []).append((ver, f))

def cmp_ver(a, b):
    if a[0] == b[0]:
        return 0
    return -1 if subprocess.run(["dpkg", "--compare-versions", a[0], "lt", b[0]]).returncode == 0 else 1

for pkg, files in pkgs.items():
    if len(files) > 1:
        files.sort(key=cmp_to_key(cmp_ver))
        for ver, f in files[:-1]:
            print(f"  Eliminando versión vieja: {os.path.basename(f)}")
            os.remove(f)
        print(f"  Se conserva: {os.path.basename(files[-1][1])}")
PY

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
echo "🔐 Ingresá tu contraseña GPG (la de la clave, no la de Linux ni el token):"
read -s -p "Passphrase GPG: " GPG_PASS
echo ""

gpg --batch --yes --pinentry-mode loopback --passphrase "$GPG_PASS" \
    --default-key "$GPG_EMAIL" --clearsign \
    -o dists/stable/InRelease dists/stable/Release

gpg --batch --yes --pinentry-mode loopback --passphrase "$GPG_PASS" \
    --default-key "$GPG_EMAIL" --armor --detach-sign \
    -o dists/stable/Release.gpg dists/stable/Release

unset GPG_PASS

echo "✅ Índices y firmas actualizados correctamente."
echo ""
echo "Para subir todo a GitHub ejecutá:"
echo "  cd $REPO"
echo "  git add ."
echo "  git commit -m \"Agregar apps del portafolio al repositorio APT\""
echo "  git push"
