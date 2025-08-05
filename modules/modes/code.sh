#!/bin/zsh

# Color constants
COLOR_BLACK="\e[0;30m"
COLOR_RED="\e[0;31m"
COLOR_GREEN="\e[0;32m"
COLOR_YELLOW="\e[0;33m"
COLOR_BLUE="\e[0;34m"
COLOR_MAGENTA="\e[0;35m"
COLOR_CYAN="\e[0;36m"
COLOR_WHITE="\e[0;37m"
COLOR_GRAY="\e[0;37m"

COLOR_BOLD_BLACK="\e[1;30m"
COLOR_BOLD_RED="\e[1;31m"
COLOR_BOLD_GREEN="\e[1;32m"
COLOR_BOLD_YELLOW="\e[1;33m"
COLOR_BOLD_BLUE="\e[1;34m"
COLOR_BOLD_MAGENTA="\e[1;35m"
COLOR_BOLD_CYAN="\e[1;36m"
COLOR_BOLD_WHITE="\e[1;37m"

COLOR_RESET="\e[0m"

_apply-line-numbers() {
    local file_contents="$1"

    # Calculate line count. Use tr to remove spaces for a clean number.
    local line_count=$(echo -n "$file_contents" | wc -l | tr -d ' ')

    # Calculate the column width from the clean line count.
    ((line_count++))
    local max_linenumber_col_width=${#line_count}
    ((max_linenumber_col_width++))
    
    local current_line_number=1

    # Read the file contents line by line.
    while IFS= read -r line; do
        # Use printf to format and print each line directly.
        printf "$COLOR_GRAY%${max_linenumber_col_width}d |$COLOR_RESET %s\n" "$current_line_number" "$line"
        ((current_line_number++))
    done <<< "$file_contents"
}

_apply-syntax-highlighting-std() {
    return
}

# Syntax highlighting for .env file
_apply-syntax-highlighting-env() {
    local file_contents="$1"
    local new_buffer=""
    
    # Save the original IFS and restore it upon function exit.
    local IFS_OLD="$IFS"
    IFS=""

    # Go over the buffer line by line
    while IFS= read -r line; do
        local trimmed_line=$(echo "$line" | sed -e 's/^[[:space:]]*//')

        # Check for empty lines.
        # if [[ -z "$trimmed_line" ]]; then
        #     new_buffer+="\n"
        #     continue
        # fi

        # Check for comments
        if [[ "$trimmed_line" =~ ^# ]]; then
            new_buffer+="${COLOR_GRAY}${line}${COLOR_RESET}\n"
            continue
        fi

        # Handle key-value pairs
        if [[ "$trimmed_line" =~ "=" ]]; then
            # Split the line at the first '='.
            local key="${trimmed_line%%=*}"
            local value_and_comment="${trimmed_line#*=}"
            
            # Extract the value and potential trailing comment.
            local value="${value_and_comment%%#*}"
            local comment="${value_and_comment#$value}"

            # Apply colors to the different parts of the line.
            new_buffer+="${COLOR_YELLOW}${key}${COLOR_RESET}${COLOR_WHITE}=${COLOR_RESET}"
            
            # Check for double-quoted strings
            if [[ "$value" == \"*\" ]]; then
                new_buffer+="${COLOR_GREEN}${value}${COLOR_RESET}"
            # Check for single-quoted strings
            elif [[ "$value" == \'*\' ]]; then
                new_buffer+="${COLOR_GREEN}${value}${COLOR_RESET}"
            # Otherwise, assume it's a regular value
            else
                new_buffer+="${COLOR_GREEN}${value}${COLOR_RESET}"
            fi

            # Add the comment if it exists.
            if [[ -n "$comment" ]]; then
                new_buffer+="${COLOR_GRAY}${comment}${COLOR_RESET}"
            fi
            
            # Add a newline.
            new_buffer+="\n"
            continue
        fi

        # If it's a line that doesn't match the pattern, print it uncolored.
        new_buffer+="${line}\n"
    done <<< "$file_contents"
    
    # Use printf to print the final buffer with correct newline interpretation.
    echo "$new_buffer"
    
    # Restore the original IFS
    IFS="$IFS_OLD"
}

better-cat-code-mode() {
    USE_SYNTAX_HIGHLIGHTING=true
    USE_LINE_NUMBERS=true
    MAX_WIDTH=0

    # First read the file to get the file contents
    file_contents="$(cat "$FILE_PATH")"

    if [[ "$USE_SYNTAX_HIGHLIGHTING" = "true" ]]; then
        file_contents="$(_apply-syntax-highlighting-env "$file_contents")"
    fi

    if [[ "$USE_LINE_NUMBERS" == "true" ]]; then
        file_contents="$(_apply-line-numbers "$file_contents")"
    fi

    # echo "$COLOR_BLUE test $COLOR_RESET"

    echo -e "$file_contents"
}