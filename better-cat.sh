#!/bin/zsh

# A program to display file contents in a more readable and interactive way.
# It supports various modes via command-line flags.
# [TODO] Default mode: prints the text just like
# [TODO] Hex mode: shows a hex editor like structure to show the hex contents of the file. a format can be given
# [TODO] Code mode: display a code editor like structure to show each line by line with syntax highlighting
# [TODO] Image mode: displays all available information about the image
# [TODO] Video mode: displays all available information about the video

# -- Modules ---
SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"

source "${SCRIPT_DIR}/modules/modes/code.sh"

# --- Functions ---
# Function to display usage instructions
show_usage() {
    echo "Usage: $0 [options] <file>"
    echo ""
    echo "Options:"
    echo "  --code-mode     Display the file with syntax highlighting (e.g., source code)."
    echo "  --image-mode    Display information about an image file (e.g., metadata)."
    echo "  --hex-mode      Display the file's contents in a hexadecimal format."
    echo "  --video-mode    Display information about a video file."
    exit 1
}

# --- GLOBAL STATE ---
FILE_PATH=""

# The main function of the program, which handles all logic.
# It is called with all command-line arguments passed to the script.
better-cat() {
    # Check for a filename
    if [ -z "$1" ] || [[ "$1" =~ ^-- ]]; then
        show_usage
    fi
    
    # Store the file path from the first argument.
    FILE_PATH="$1"

    # Check if the file exists and is readable
    if [ ! -r "$FILE_PATH" ]; then
        echo "Error: File '$FILE_PATH' does not exist or is not readable."
        exit 1
    fi
    
    # Shift the arguments to process flags. The first argument is now the first flag.
    shift
    
    # Check for the first mode flag and execute its logic immediately.
    # This structure is more direct and shorter than using a separate if/else block.
    case "$1" in
        --code)
            better-cat-code-mode
            ;;
        --image)
            echo "Image mode not implemented. File: $FILE_PATH"
            ;;
        --hex)
            echo "Hex mode not implemented. File: $FILE_PATH"
            ;;
        --video)
            echo "Video mode not implemented. File: $FILE_PATH"
            ;;
        *)
            echo "No specific mode flag provided. Default 'raw' mode not implemented. File: $FILE_PATH"
            ;;
    esac
}

# Call the main function with all arguments passed to the script.
better-cat "$@"
