#!/bin/bash

# project_setup.sh - Tworzenie struktury projektu

# Domyślne katalogi
default_dirs=("src" "tests" "docs" "config")
skip_readme=false

# Parsowanie argumentów
if [[ $# -eq 0 ]]; then
    echo "Użycie: $0 <nazwa_projektu> [--no-readme] [katalog1 katalog2 ...]"
    exit 1
fi

project_name="$1"
shift

# Parsowanie flag i własnych katalogów
custom_dirs=()
for arg in "$@"; do
    if [[ "$arg" == "--no-readme" ]]; then
        skip_readme=true
    else
        custom_dirs+=("$arg")
    fi
done

# Użyj własnych katalogów jeśli podano, w przeciwnym razie użyj domyślnych
if [[ ${#custom_dirs[@]} -gt 0 ]]; then
    base_dirs=("${custom_dirs[@]}")
else
    base_dirs=("${default_dirs[@]}")
fi

# Funkcja do bezpiecznego tworzenia katalogu
create_dir() {
    local dir="$1"
    if [[ -d "$dir" ]]; then
        echo "⚠ Katalog $dir już istnieje"
        return 1
    fi
    if mkdir -p "$dir"; then
        echo "✅ Utworzono katalog $dir"
        return 0
    else
        echo "❌ Błąd przy tworzeniu $dir"
        return 1
    fi
}

# Funkcja do tworzenia podstawowego README
create_readme() {
    local project="$1"
    cat > "$project/README.md" << README
# $project

## O projekcie
Opis projektu

## Struktura
$(for dir in "${base_dirs[@]}"; do echo "- \`$dir/\`"; done)

## Instalacja
\`\`\`bash
git clone ...
cd $project
\`\`\`
README
    echo "✅ Utworzono README.md"
}

# Główna logika
echo "🚀 Tworzenie struktury projektu $project_name..."

# Tworzenie głównego katalogu
if ! create_dir "$project_name"; then
    echo "❌ Nie można utworzyć projektu"
    exit 1
fi

# Tworzenie podkatalogów
for dir in "${base_dirs[@]}"; do
    create_dir "$project_name/$dir"
done

# Tworzenie README (jeśli nie pominięto)
if [[ "$skip_readme" == false ]]; then
    create_readme "$project_name"
else
    echo "⏭ Pominięto tworzenie README.md"
fi

# Inicjalizacja git
if command -v git &>/dev/null; then
    (cd "$project_name" && git init && echo "✅ Zainicjalizowano repozytorium Git")
fi

echo "✨ Projekt $project_name został pomyślnie utworzony!"
