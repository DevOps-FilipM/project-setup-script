#!/bin/bash

# project_setup.sh - Tworzenie struktury projektu

# Sprawdzamy, czy podano nazwę projektu
if [[ $# -eq 0 ]]; then
    echo "Użycie: $0 <nazwa_projektu>"
    exit 1
fi

project_name="$1"
base_dirs=("src" "tests" "docs" "config")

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

# Tworzenie README
create_readme "$project_name"

# Inicjalizacja git
if command -v git &>/dev/null; then
    (cd "$project_name" && git init && echo "✅ Zainicjalizowano repozytorium Git")
fi

echo "✨ Projekt $project_name został pomyślnie utworzony!"
