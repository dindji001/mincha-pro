#!/bin/bash

# Remove corrupted icons
rm -f android/app/src/main/res/mipmap-*/ic_launcher.png

# Create a simple 1x1 transparent PNG as base64
ICON_BASE64="iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChAI9jINJxwAAAABJRU5ErkJggg=="

# Create directories and decode base64 to create minimal valid PNG files
for dir in mipmap-mdpi mipmap-hdpi mipmap-xhdpi mipmap-xxhdpi mipmap-xxxhdpi; do
    mkdir -p "android/app/src/main/res/$dir"
    echo "$ICON_BASE64" | base64 --decode > "android/app/src/main/res/$dir/ic_launcher.png"
done

echo "Created minimal launcher icons"
