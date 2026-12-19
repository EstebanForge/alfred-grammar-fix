#!/usr/bin/env bash
#
# Grammar Fix Workflow Packaging Script
# Author: EstebanForge

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

WORKFLOW_NAME="grammar-fix"
AUTHOR="EstebanForge"
OUTPUT_FILE="dist/${WORKFLOW_NAME}.alfredworkflow"

echo -e "${BLUE}📦 Grammar Fix Workflow Packaging Script${NC}"
echo -e "${BLUE}==========================================${NC}"
echo

# Check required files
echo -e "${YELLOW}🔍 Checking required files...${NC}"
required_files=(
    "info.plist"
    "scripts/check.sh"
)
missing_files=()
for file in "${required_files[@]}"; do
    [[ -f "$file" ]] || missing_files+=("$file")
done
if [[ ${#missing_files[@]} -gt 0 ]]; then
    echo -e "${RED}❌ Missing required files:${NC}"
    for file in "${missing_files[@]}"; do
        echo -e "${RED}   - $file${NC}"
    done
    exit 1
fi
echo -e "${GREEN}✅ All required files found${NC}"

# Version: info.plist is the single source; do not re-add a pinned VERSION here.
echo -e "${YELLOW}🔢 Reading workflow version...${NC}"
if command -v plutil >/dev/null 2>&1; then
    VERSION=$(plutil -extract version raw info.plist)
else
    VERSION=$(python3 -c 'import plistlib; print(plistlib.load(open("info.plist", "rb"))["version"])')
fi
if [[ -z "$VERSION" ]]; then
    echo -e "${RED}❌ Cannot read version from info.plist${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Version: $VERSION${NC}"

# Executable bit
echo -e "${YELLOW}🔧 Checking script permissions...${NC}"
if [[ ! -x "scripts/check.sh" ]]; then
    echo -e "${YELLOW}⚠️  Making check.sh executable...${NC}"
    chmod +x scripts/check.sh
else
    echo -e "${GREEN}✅ Script is executable${NC}"
fi

# Bash syntax check
echo -e "${YELLOW}🔍 Linting check.sh...${NC}"
if ! bash -n scripts/check.sh; then
    echo -e "${RED}❌ Syntax error in scripts/check.sh${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Syntax OK${NC}"

# Validate plist
echo -e "${YELLOW}🔍 Validating info.plist...${NC}"
if command -v plutil >/dev/null 2>&1; then
    if ! plutil -lint info.plist >/dev/null; then
        echo -e "${RED}❌ info.plist is invalid${NC}"
        exit 1
    fi
    echo -e "${GREEN}✅ info.plist valid${NC}"
elif command -v python3 >/dev/null 2>&1; then
    if ! python3 -c 'import plistlib; plistlib.load(open("info.plist", "rb"))' >/dev/null 2>&1; then
        echo -e "${RED}❌ info.plist is invalid${NC}"
        exit 1
    fi
    echo -e "${GREEN}✅ info.plist valid (plistlib)${NC}"
else
    echo -e "${YELLOW}ℹ️  Skipping plist check (no plutil or python3)${NC}"
fi

# Remove old package
mkdir -p "$(dirname "$OUTPUT_FILE")"
[[ -f "$OUTPUT_FILE" ]] && rm "$OUTPUT_FILE"

# Bundle (icon.png optional)
echo -e "${YELLOW}📦 Creating Alfred workflow package...${NC}"
bundle_files=(info.plist scripts/)
[[ -f "icon.png" ]] && bundle_files+=(icon.png)
zip -r "$OUTPUT_FILE" "${bundle_files[@]}" >/dev/null

if [[ -f "$OUTPUT_FILE" ]]; then
    package_size=$(du -h "$OUTPUT_FILE" | cut -f1)
    echo -e "${GREEN}✅ Package created successfully!${NC}"
    echo
    echo -e "  • Name:    $OUTPUT_FILE"
    echo -e "  • Size:    $package_size"
    echo -e "  • Author:  $AUTHOR"
    echo -e "  • Version: $VERSION"
    echo
    echo -e "${YELLOW}📋 Installation:${NC}"
    echo -e "  1. Double-click ${OUTPUT_FILE} to install in Alfred"
    echo -e "  2. Open the workflow → Configure Workflow… → set PROVIDER + API_KEY"
    echo -e "  3. Use \`grammar <text>\`, copy text and press ⌃⌘G, or select text and press ⌃⌥⌘G (⌥↵ replaces it in place)"
else
    echo -e "${RED}❌ Failed to create package${NC}"
    exit 1
fi

# Functional smoke test (error path needs no API key)
echo
echo -e "${YELLOW}🧪 Smoke test (no-key path)...${NC}"
test_result=$(./scripts/check.sh "" 2>/dev/null || true)
if printf '%s' "$test_result" | jq -e '.items[0].valid == false' >/dev/null 2>&1; then
    echo -e "${GREEN}✅ Script emits valid Alfred JSON (error item shown without a key)${NC}"
else
    echo -e "${YELLOW}⚠️  Smoke test inconclusive — verify with a real API key${NC}"
fi

echo
echo -e "${GREEN}🎉 Done! $OUTPUT_FILE is ready for distribution.${NC}"
