#!/bin/bash


# Check if ffmpeg is installed
if ! command -v ffmpeg &> /dev/null; then
    echo "❌ Error: ffmpeg is not installed. Please install it to run this script."
    exit 1
fi

# Check if there are any .avi files in the directory
shopt -s nullglob
avi_files=( *.avi )

if [ ${#avi_files[@]} -eq 0 ]; then
    echo "❌ Error: No files with .avi extension found in this directory"
    exit 1
fi

echo "🚀 Found files for conversion: ${#avi_files[@]}"
echo "------------------------------------------------"

# Loop to iterate through all files
for file in "${avi_files[@]}"; do
    # Get the file name without extension (e.g., "movie" instead of "movie.avi")
    filename="${file%.avi}"
    output="${filename}.mp4"

    echo "🎬 Converting: \"$file\" -> \"$output\"..."

    # Run FFmpeg for each file
    ffmpeg -i "$file" -c:v copy -c:a copy "$output"

    # Check if the conversion was successful
    if [ $? -eq 0 ]; then
        echo "✅ Successfully created: \"$output\""
        # If you want to automatically delete the old .avi after conversion,
        # uncomment the following line (remove the # symbol):
        rm "$file"
    else
        echo "❌ Error during conversion of file: \"$file\""
    fi
    echo "------------------------------------------------"
done

echo "🎉 All files successfully processed!"

