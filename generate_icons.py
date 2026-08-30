#!/usr/bin/env python3
import os
from PIL import Image, ImageDraw

# Create a simple default icon
def create_default_icon(size, output_path):
    # Create a new image with a gradient background
    img = Image.new('RGBA', (size, size), (33, 150, 243, 255))  # Material Blue
    draw = ImageDraw.Draw(img)
    
    # Add a simple geometric shape
    margin = size // 8
    draw.ellipse([margin, margin, size-margin, size-margin], fill=(255, 255, 255, 255))
    
    # Save the image
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    img.save(output_path, 'PNG')

# Icon sizes for different densities
icon_sizes = {
    'mipmap-mdpi': 48,
    'mipmap-hdpi': 72,
    'mipmap-xhdpi': 96,
    'mipmap-xxhdpi': 144,
    'mipmap-xxxhdpi': 192
}

base_path = 'android/app/src/main/res'

for folder, size in icon_sizes.items():
    icon_path = os.path.join(base_path, folder, 'ic_launcher.png')
    create_default_icon(size, icon_path)
    print(f"Created {icon_path}")

print("All launcher icons created successfully!")
