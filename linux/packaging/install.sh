#!/bin/sh
# Устанавливает Budget Tracker для текущего пользователя (без root):
# приложение — в ~/.local/share/budget-tracker, ярлык — в меню приложений.
# Удаление: ./install.sh --uninstall
set -eu

APP_ID=com.antigravity.budget.budget_app
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
TARGET="$DATA_HOME/budget-tracker"
DESKTOP="$DATA_HOME/applications/$APP_ID.desktop"
ICON="$DATA_HOME/icons/hicolor/512x512/apps/$APP_ID.png"

if [ "${1:-}" = "--uninstall" ]; then
  rm -rf "$TARGET"
  rm -f "$DESKTOP" "$ICON"
  echo "Budget Tracker removed."
  exit 0
fi

SOURCE="$(cd "$(dirname "$0")" && pwd)"

rm -rf "$TARGET"
mkdir -p "$TARGET" "$(dirname "$DESKTOP")" "$(dirname "$ICON")"
cp -R "$SOURCE/budget_app" "$SOURCE/lib" "$SOURCE/data" "$TARGET/"
cp "$SOURCE/data/app_icon.png" "$ICON"
sed "s|@EXEC@|$TARGET/budget_app|" "$SOURCE/$APP_ID.desktop" > "$DESKTOP"
chmod +x "$TARGET/budget_app"

command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$DATA_HOME/applications" || true
command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -q "$DATA_HOME/icons/hicolor" || true

echo "Budget Tracker installed: $TARGET"
echo "Find it in the applications menu or run $TARGET/budget_app"
