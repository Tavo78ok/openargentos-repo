# 📦 Repositorio APT de OpenArgentOS

Repositorio oficial de paquetes `.deb` para **OpenArgentOS** (basado en Debian 13 *Trixie*, arquitectura `amd64`).

Permite instalar y actualizar las aplicaciones del ecosistema OpenArgentOS usando `apt` de forma segura, con firmas GPG verificadas.

---

## 🚀 Instalación rápida del repositorio

Ejecutá estos tres comandos en tu terminal:

```bash

# 1. Descargar e instalar la clave pública del repositorio
curl -fsSL https://tavo78ok.github.io/openargentos-repo/public.key | sudo gpg --dearmor -o /usr/share/keyrings/openargentos.gpg

# 2. Agregar el repositorio a APT
echo "deb [arch=amd64 signed-by=/usr/share/keyrings/openargentos.gpg] https://tavo78ok.github.io/openargentos-repo stable main" | sudo tee /etc/apt/sources.list.d/openargentos.list

# 3. Actualizar la lista de paquetes
sudo apt update
```
A partir de ese momento, podés instalar o actualizar cualquier app del repositorio con apt.

## 📲 Aplicaciones disponibles

. Paquete: argent-bitacora

. Descripción: Control y gestión de logs del sistema (systemd / journalctl) con visor, filtros, búsqueda, exportación y limpieza guiada

. Instalación:

```bash
sudo apt install argent-bitacora
```
## Ejemplo de instalación
```bash
sudo apt install argent-bitacora
```
## Actualizar todas las apps del repositorio
```bash
sudo apt update && sudo apt upgrade
```
## 🔐 Seguridad y firma GPG
Todos los índices (InRelease y Release.gpg) están firmados con la clave privada del repositorio. 

La clave pública se distribuye en public.key y se instala en /usr/share/keyrings/openargentos.gpg.

Podés verificar la clave instalada con:
```bash
gpg --show-keys /usr/share/keyrings/openargentos.gpg
```
APT rechazará automáticamente cualquier paquete o índice que no esté firmado correctamente.

## ⚠️ Requisitos y notas
Distribución: OpenArgentOS / Debian 13 (Trixie) o superior.

Arquitectura: amd64.

Dependencias: las aplicaciones declaran sus dependencias (Python 3, GTK 4, Libadwaita, Polkit, etc.) y apt las resuelve automáticamente desde los repositorios oficiales de Debian.

Permisos de logs (Argent Bitácora): si la app muestra "Sin permisos", podés otorgarlos desde la propia aplicación con el botón Otorgar permisos (requiere reiniciar sesión) o ejecutando:
```bash
sudo usermod -aG adm,systemd-journal $USER
```

## 🗑️ Cómo quitar el repositorio
Si alguna vez querés dejar de usar el repositorio:
```bash
sudo rm /etc/apt/sources.list.d/openargentos.list
sudo rm /usr/share/keyrings/openargentos.gpg
sudo apt update
```
--------------------------------------------------------------------------
## 🛠️ Para desarrolladores: cómo publicar una nueva app
1-Generar el paquete .deb de la aplicación (por ejemplo con un script build-deb.sh).

2-Publicarlo en este repositorio local:
```bash
./publicar-app.sh /ruta/a/mi-app_1.0.0_all.deb
```
3-Subir los cambios a GitHub:
```bash
git add .
git commit -m "Publicar mi-app 1.0.0"
git push
```
4-En unos minutos, GitHub Pages actualiza los índices y los usuarios ya pueden instalar o actualizar con apt.

--------------------------------------------------------------------------
## 🏛️ Ecosistema OpenArgentOS
Este repositorio forma parte del ecosistema de herramientas nativas de OpenArgentOS, pensado para ofrecer aplicaciones ligeras, modernas y con identidad propia para la comunidad argentina de software libre.

- Sitio del repositorio: https://tavo78ok.github.io/openargentos-repo/

- Mantenimiento: OpenArgentOS / Tavo78ok

- Licencia: Software libre — GPLv3 (según cada aplicación).


Hecho con ❤️ en Argentina 🇦🇷

