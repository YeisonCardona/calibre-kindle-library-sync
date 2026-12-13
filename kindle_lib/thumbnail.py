import base64
import os
import zipfile
from io import BytesIO
from pathlib import Path

from PIL import Image


def extract_cbz_cover(cbz_path, output_dir="output_cover"):
    """
    Extracts the cover image (the first sorted image file) from a CBZ file.
    """
    # Supported image extensions
    valid_extensions = (".jpg", ".jpeg", ".png", ".webp", ".gif")

    if not os.path.exists(cbz_path):
        print(f"Error: File '{cbz_path}' not found.")
        return

    # Create output directory if it does not exist
    os.makedirs(output_dir, exist_ok=True)

    with zipfile.ZipFile(cbz_path, "r") as cbz_ref:
        # Get all file names inside the archive
        file_list = cbz_ref.namelist()

        # Filter only image files and sort them to find the first page
        image_files = sorted(
            [
                f
                for f in file_list
                if f.lower().endswith(valid_extensions)
                and not f.startswith("__MACOSX/")
            ]
        )

        if not image_files:
            print("Error: No image files found in the CBZ archive.")
            return

        # The cover is typically the first image alphabetically/numerically
        cover_filename = image_files[0]

        # Extract the cover image
        extracted_path = cbz_ref.extract(cover_filename, output_dir)

        new_filename = (cbz_path.with_suffix("." + cover_filename.split(".")[1])).name
        os.rename(extracted_path, os.path.join(output_dir, new_filename))

        return Path(os.path.join(output_dir, new_filename))


def resize_image_to_base64(image_path: str, target_width: int, format="png") -> str:
    """
    Resize an image and return a data URI containing its Base64-encoded bytes.
    """
    with Image.open(image_path) as img:
        original_width, original_height = img.size
        target_height = int(target_width * (original_height / original_width))

        # Resize using high-quality resampling
        resized_image = img.resize(
            (target_width, target_height), Image.Resampling.LANCZOS
        )

        # Encode using the requested image format.
        byte_buffer = BytesIO()
        output_format = "PNG" if format.lower() == "png" else "JPEG"
        resized_image.save(byte_buffer, format=output_format)

        # Encode to Base64 string
        base64_string = base64.b64encode(byte_buffer.getvalue()).decode("utf-8")

        mime_subtype = "png" if output_format == "PNG" else "jpeg"
        return f"data:image/{mime_subtype};base64," + base64_string
