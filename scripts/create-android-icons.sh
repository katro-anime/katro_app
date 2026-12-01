
#!/usr/bin/env bash
set -euo pipefail

# KATRO pre-generated PNG icons
ICON_DIR="."
RES="android/app/src/main/res"
MANIFEST="android/app/src/main/AndroidManifest.xml"

echo "Checking KATRO icon files..."

# Check all required source images
for file in \
  "$ICON_DIR/ic_launcher_mdpi.png" \
  "$ICON_DIR/ic_launcher_hdpi.png" \
  "$ICON_DIR/ic_launcher_xhdpi.png" \
  "$ICON_DIR/ic_launcher_xxhdpi.png" \
  "$ICON_DIR/ic_launcher_xxxhdpi.png" \
  "$ICON_DIR/ic_launcher_foreground.png"; do

  if [ ! -s "$file" ]; then
    echo "ERROR: Missing icon: $file"
    exit 1
  fi
done

if [ ! -f "$MANIFEST" ]; then
  echo "ERROR: AndroidManifest.xml not found"
  exit 1
fi

# Create Android resource folders
mkdir -p "$RES/drawable-nodpi"
mkdir -p "$RES/mipmap-mdpi"
mkdir -p "$RES/mipmap-hdpi"
mkdir -p "$RES/mipmap-xhdpi"
mkdir -p "$RES/mipmap-xxhdpi"
mkdir -p "$RES/mipmap-xxxhdpi"
mkdir -p "$RES/mipmap-anydpi-v26"
mkdir -p "$RES/values"

echo "Installing KATRO PNG icons..."

# Copy original density icons
cp ic_launcher_mdpi.png "$RES/mipmap-mdpi/ic_launcher.png"
cp ic_launcher_hdpi.png "$RES/mipmap-hdpi/ic_launcher.png"
cp ic_launcher_xhdpi.png "$RES/mipmap-xhdpi/ic_launcher.png"
cp ic_launcher_xxhdpi.png "$RES/mipmap-xxhdpi/ic_launcher.png"
cp ic_launcher_xxxhdpi.png "$RES/mipmap-xxxhdpi/ic_launcher.png"

# Create round variants
for density in mdpi hdpi xhdpi xxhdpi xxxhdpi; do
  cp "$RES/mipmap-$density/ic_launcher.png" \
     "$RES/mipmap-$density/ic_launcher_round.png"
done

# Copy adaptive foreground
cp ic_launcher_foreground.png \
   "$RES/drawable-nodpi/ic_launcher_foreground.png"

# Adaptive icon background color
cat > "$RES/values/katro_icon_colors.xml" <<'EOF'
<resources>
    <color name="katro_icon_background">#FFFFFF</color>
</resources>
EOF

# Adaptive launcher icon
cat > "$RES/mipmap-anydpi-v26/ic_launcher.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/katro_icon_background"/>
    <foreground android:drawable="@drawable/ic_launcher_foreground"/>
</adaptive-icon>
EOF

# Adaptive round launcher icon
cat > "$RES/mipmap-anydpi-v26/ic_launcher_round.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/katro_icon_background"/>
    <foreground android:drawable="@drawable/ic_launcher_foreground"/>
</adaptive-icon>
EOF

# Update AndroidManifest
python3 - <<'PY'
from pathlib import Path
import re

manifest = Path("android/app/src/main/AndroidManifest.xml")
content = manifest.read_text(encoding="utf-8")

match = re.search(r"<application\b[^>]*>", content, flags=re.DOTALL)

if not match:
    raise SystemExit("ERROR: application tag not found")

tag = match.group(0)

tag = re.sub(r'\s+android:icon\s*=\s*"[^"]*"', '', tag)
tag = re.sub(r'\s+android:roundIcon\s*=\s*"[^"]*"', '', tag)

tag = tag[:-1] + (
    ' android:icon="@mipmap/ic_launcher"'
    ' android:roundIcon="@mipmap/ic_launcher_round">'
)

content = content[:match.start()] + tag + content[match.end():]

manifest.write_text(content, encoding="utf-8")

print("KATRO launcher icons linked successfully!")
PY

# Verify resources
for file in \
  "$RES/mipmap-mdpi/ic_launcher.png" \
  "$RES/mipmap-hdpi/ic_launcher.png" \
  "$RES/mipmap-xhdpi/ic_launcher.png" \
  "$RES/mipmap-xxhdpi/ic_launcher.png" \
  "$RES/mipmap-xxxhdpi/ic_launcher.png" \
  "$RES/mipmap-anydpi-v26/ic_launcher.xml" \
  "$RES/mipmap-anydpi-v26/ic_launcher_round.xml" \
  "$RES/drawable-nodpi/ic_launcher_foreground.png" \
  "$RES/values/katro_icon_colors.xml"; do

  if [ ! -s "$file" ]; then
    echo "ERROR: Missing resource: $file"
    exit 1
  fi
done

echo "=================================="
echo "KATRO ICONS INSTALLED SUCCESSFULLY"
echo "=================================="
