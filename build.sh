#!/bin/bash
#
# Synex Chroot - Build Script
# Construye el paquete .deb y el source package automáticamente
#

set -e

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

PKG_NAME="synex-chroot"
PKG_VERSION=$(dpkg-parsechangelog -S Version)

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Synex Chroot - Build${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Verificar dependencias de build
echo -e "${YELLOW}[1/6]${NC} Verificando dependencias de build..."
for tool in dpkg-buildpackage fakeroot; do
    if ! command -v "$tool" &> /dev/null; then
        echo -e "${RED}ERROR:${NC} $tool no encontrado"
        echo "Instalar con: sudo apt install build-essential devscripts"
        exit 1
    fi
done
echo -e "${GREEN}✓${NC} Dependencias OK"
echo ""

# Verificar archivos requeridos
echo -e "${YELLOW}[2/6]${NC} Verificando archivos requeridos..."
required_files=(
    "usr/sbin/synex-chroot"
    "debian/changelog"
    "debian/control"
    "debian/install"
    "debian/rules"
)

for file in "${required_files[@]}"; do
    if [ ! -f "$file" ]; then
        echo -e "${RED}ERROR:${NC} Archivo faltante: $file"
        exit 1
    fi
done
echo -e "${GREEN}✓${NC} Todos los archivos presentes"
echo ""

# Limpiar builds anteriores
echo -e "${YELLOW}[3/6]${NC} Limpiando builds anteriores..."
rm -rf debian/.debhelper
rm -rf "debian/${PKG_NAME}"
rm -f debian/files
rm -f debian/debhelper-build-stamp
rm -f debian/*.substvars
rm -f debian/*.debhelper.log

rm -f ../${PKG_NAME}_*.deb
rm -f ../${PKG_NAME}_*.buildinfo
rm -f ../${PKG_NAME}_*.changes
rm -f ../${PKG_NAME}_*.dsc
rm -f ../${PKG_NAME}_*.tar.*
rm -f ../${PKG_NAME}_*.diff.gz
rm -f ../${PKG_NAME}_*.debian.tar.*
rm -f ../${PKG_NAME}_*.orig.tar.*

echo -e "${GREEN}✓${NC} Limpieza completada"
echo ""

# Dar permisos de ejecución
echo -e "${YELLOW}[4/6]${NC} Configurando permisos..."
chmod +x usr/sbin/synex-chroot
chmod +x debian/rules
echo -e "${GREEN}✓${NC} Permisos configurados"
echo ""

# Construir el paquete
echo -e "${YELLOW}[5/6]${NC} Construyendo paquete..."
echo ""
dpkg-buildpackage -us -uc
echo ""
echo -e "${GREEN}✓${NC} Paquete construido exitosamente"
echo ""

# Mostrar resultado
echo -e "${YELLOW}[6/6]${NC} Verificando resultado..."

# Buscar el archivo .deb generado
DEB_FILE=$(ls ../${PKG_NAME}_${PKG_VERSION}_*.deb 2>/dev/null | head -n1)

# Buscar el source tar generado por dpkg-buildpackage
SOURCE_TAR=$(ls ../${PKG_NAME}_*.tar.* 2>/dev/null | head -n1)

# Buscar archivo .dsc
DSC_FILE=$(ls ../${PKG_NAME}_*.dsc 2>/dev/null | head -n1)

if [ -f "$DEB_FILE" ]; then
    echo -e "${GREEN}✓${NC} Paquete generado: $DEB_FILE"

    if [ -f "$SOURCE_TAR" ]; then
        echo -e "${GREEN}✓${NC} Source tar generado: $SOURCE_TAR"
    else
        echo -e "${YELLOW}ADVERTENCIA:${NC} No se encontró source tar generado"
    fi

    if [ -f "$DSC_FILE" ]; then
        echo -e "${GREEN}✓${NC} Archivo .dsc generado: $DSC_FILE"
    else
        echo -e "${YELLOW}ADVERTENCIA:${NC} No se encontró archivo .dsc generado"
    fi

    echo ""
    echo -e "${BLUE}Información del paquete:${NC}"
    dpkg-deb -I "$DEB_FILE" | grep -E "Package:|Version:|Architecture:|Depends:"
    echo ""

    echo -e "${BLUE}Contenido del paquete:${NC}"
    dpkg-deb -c "$DEB_FILE"
    echo ""

    if [ -f "$SOURCE_TAR" ]; then
        echo -e "${BLUE}Contenido del source tar:${NC}"
        tar -tzf "$SOURCE_TAR" | head -n 40
        echo ""
    fi

    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}  BUILD COMPLETADO EXITOSAMENTE${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""

    echo -e "${BLUE}Archivos generados:${NC}"
    ls -lh ../${PKG_NAME}_* 2>/dev/null || true
    echo ""

    echo -e "${BLUE}Para instalar:${NC}"
    echo "  sudo dpkg -i $DEB_FILE"
    echo "  sudo apt install -f  ${YELLOW}(si hay dependencias faltantes)${NC}"
    echo ""

    echo -e "${BLUE}Para probar:${NC}"
    echo "  sudo synex-chroot --help"
    echo "  sudo synex-chroot --list"
    echo ""

else
    echo -e "${RED}ERROR:${NC} No se generó el paquete .deb"
    echo "Archivos en ../:"
    ls -lh ../${PKG_NAME}_* 2>/dev/null || echo "  (ningún archivo generado encontrado)"
    exit 1
fi
