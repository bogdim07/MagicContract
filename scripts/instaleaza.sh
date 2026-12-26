#!/usr/bin/env bash
# Instalează MagiContract: verifică dependențele (le instalează dacă lipsesc), construiește aplicația,
# rulează testele și o instalează. Rulare din folderul proiectului:
#   scripts/instaleaza.sh                instalare în ~/.local
#   scripts/instaleaza.sh --prefix DIR   instalare în alt folder
#   scripts/instaleaza.sh --fara-teste   fără rularea testelor
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD="$ROOT/build"
PREFIX="$HOME/.local"
RUN_TESTS=1

while [ "$#" -gt 0 ]; do
    case "$1" in
        --prefix)
            if [ "$#" -lt 2 ]; then
                echo "Lipsește folderul după --prefix." >&2
                exit 2
            fi
            PREFIX="$2"
            shift 2
            ;;
        --fara-teste)
            RUN_TESTS=0
            shift
            ;;
        -h|--help)
            sed -n '2,6p' "$0"
            exit 0
            ;;
        *)
            echo "Opțiune necunoscută: $1" >&2
            exit 2
            ;;
    esac
done

# 1. Dependențele, aceleași ca în README: compilatorul și CMake, Qt 6 cu driverul SQLite, fonturile
#    folosite de PDF și, pentru teste, pdftotext (din poppler-utils). Pe Ubuntu și Debian, cele lipsă
#    se instalează cu apt. Dacă nu rulezi ca root, apt se rulează cu sudo.
if command -v apt-get >/dev/null 2>&1; then
    SUDO=""
    if [ "$(id -u)" -ne 0 ]; then
        SUDO="sudo"
    fi
    needed=()
    command -v g++ >/dev/null 2>&1 || needed+=(build-essential)
    command -v cmake >/dev/null 2>&1 || needed+=(cmake)
    for pkg in qt6-base-dev libqt6sql6-sqlite fonts-liberation fonts-dejavu-core; do
        dpkg -s "$pkg" >/dev/null 2>&1 || needed+=("$pkg")
    done
    if [ "$RUN_TESTS" -eq 1 ]; then
        dpkg -s poppler-utils >/dev/null 2>&1 || needed+=(poppler-utils)
    fi
    if [ "${#needed[@]}" -gt 0 ]; then
        echo "Instalez pachetele lipsă: ${needed[*]}"
        $SUDO apt-get update
        $SUDO apt-get install -y "${needed[@]}"
    fi
else
    echo "Nu găsesc apt-get. Dependențele nu se instalează automat pe acest sistem." >&2
fi

# 2. Construirea și testele. Dacă ceva pică, scriptul se oprește înainte să instaleze.
echo "Construiesc în $BUILD"
cmake -S "$ROOT" -B "$BUILD" -DCMAKE_BUILD_TYPE=Release
cmake --build "$BUILD" -j"$(nproc)"
if [ "$RUN_TESTS" -eq 1 ]; then
    (cd "$BUILD" && ctest --output-on-failure)
fi

# 3. Instalarea: executabilul, lansatorul din meniu și pictograma.
cmake --install "$BUILD" --prefix "$PREFIX"

# 4. Datele: la prima instalare sub noul nume, copiem folderul vechi. Cel vechi rămâne neatins.
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
if [ -d "$DATA_HOME/MagicContract" ] && [ ! -e "$DATA_HOME/MagiContract" ]; then
    cp -a "$DATA_HOME/MagicContract" "$DATA_HOME/MagiContract"
    echo "Datele din $DATA_HOME/MagicContract au fost copiate în $DATA_HOME/MagiContract."
fi

# 5. Meniul și pictogramele se reîmprospătează, dacă sistemul are uneltele.
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database -q "$PREFIX/share/applications" || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -q -t -f "$PREFIX/share/icons/hicolor" || true
fi

echo
echo "MagiContract este instalat în $PREFIX."
case ":$PATH:" in
    *":$PREFIX/bin:"*)
        echo "Pornire: MagiContract"
        ;;
    *)
        echo "Folderul $PREFIX/bin nu e în PATH. Adaugă în ~/.bashrc:"
        echo "    export PATH=\"$PREFIX/bin:\$PATH\""
        ;;
esac
echo "Clauzele instalate sunt în $PREFIX/share/MagiContract/templates."
