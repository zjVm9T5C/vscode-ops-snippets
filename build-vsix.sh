#!/usr/bin/env bash
# build-vsix.sh — stage and package the local Ops Snippet Pack VSIX.
# Explicit allow-list only. No npm install, no network, no local state.
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$SRC_DIR/build"
STAGE="$BUILD_DIR/extension"

VERSION="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["version"])' "$SRC_DIR/package.json")"
PUBLISHER="${PUBLISHER:-local}"
VSIX_NAME="${VSIX_NAME:-${PUBLISHER}.ops-snippets-${VERSION}.vsix}"
OUT="$SRC_DIR/$VSIX_NAME"

for required in package.json README.md LICENSE CHANGELOG.md \
                snippets/yaml.json snippets/shellscript.json snippets/typescript.json \
                snippets/ini.json snippets/python.json; do
    [ -f "$SRC_DIR/$required" ] || { echo "missing required file: $required" >&2; exit 1; }
done

rm -rf "$STAGE"
mkdir -p "$STAGE/snippets"
cp "$SRC_DIR/package.json" "$SRC_DIR/README.md" "$SRC_DIR/LICENSE" "$SRC_DIR/CHANGELOG.md" "$STAGE/"
cp "$SRC_DIR/snippets/yaml.json" "$SRC_DIR/snippets/shellscript.json" \
   "$SRC_DIR/snippets/typescript.json" "$SRC_DIR/snippets/ini.json" \
   "$SRC_DIR/snippets/python.json" "$STAGE/snippets/"
find "$STAGE" -type f -exec chmod 0644 {} +

cat > "$BUILD_DIR/[Content_Types].xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="json" ContentType="application/json" />
  <Default Extension="md" ContentType="text/markdown" />
  <Default Extension="vsixmanifest" ContentType="text/xml" />
  <Default Extension="xml" ContentType="application/xml" />
  <Override PartName="/extension.vsixmanifest" ContentType="application/xml" />
</Types>
XML

cat > "$BUILD_DIR/extension.vsixmanifest" <<XML
<?xml version="1.0" encoding="utf-8"?>
<PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011" xmlns:d="http://schemas.microsoft.com/developer/vsx-schema-design/2011">
  <Metadata>
    <Identity Language="en-US" Id="ops-snippets" Version="${VERSION}" Publisher="${PUBLISHER}" />
    <DisplayName>Ops Snippet Pack</DisplayName>
    <Description xml:space="preserve">Local snippets for Salt SLS, systemd, nftables review, shell operations, Pulumi TypeScript and loopback Python clients.</Description>
    <Tags>salt, sls, systemd, nftables, pulumi, kubernetes, shell, snippets</Tags>
    <Categories>Snippets,Other</Categories>
    <GalleryBannerTheme>dark</GalleryBannerTheme>
    <License>LICENSE</License>
  </Metadata>
  <Installation>
    <InstallationTarget Id="Microsoft.VisualStudio.Code" />
  </Installation>
  <Dependencies />
  <Assets>
    <Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true" />
    <Asset Type="Microsoft.VisualStudio.Services.Content.Details" Path="extension/README.md" Addressable="true" />
    <Asset Type="Microsoft.VisualStudio.Services.Content.License" Path="extension/LICENSE" Addressable="true" />
  </Assets>
</PackageManifest>
XML

chmod 0644 "$BUILD_DIR/[Content_Types].xml" "$BUILD_DIR/extension.vsixmanifest"
rm -f "$OUT" "$OUT.sha256"
(
    cd "$BUILD_DIR"
    zip -q -r -X "$OUT" '[Content_Types].xml' extension.vsixmanifest extension
)
(
    cd "$SRC_DIR"
    sha256sum "$VSIX_NAME" > "$VSIX_NAME.sha256"
)

echo "built: $OUT"
echo "sha256: $(awk '{print $1}' "$OUT.sha256")"
echo "verify: sha256sum -c $(basename "$OUT.sha256")"
