#!/usr/bin/env bash
# e-ultra/lib/images.sh — filterable image browser
# Requires: helper_box, _tty_read, color vars from parent e script

E_IMG_DIRS=( "$HOME/Pictures" "$HOME/Downloads" "$HOME/Desktop"
             "$HOME/DCIM"     "$HOME/Photos"    "$HOME/Images" )
E_IMG_EXTS=( jpg jpeg png gif bmp webp tiff tif heic avif svg )
E_IMG_TAGS="${XDG_CACHE_HOME:-$HOME/.cache}/e-ultra/image-tags.json"

_img_ext_expr() {
  local parts=()
  for ext in "${E_IMG_EXTS[@]}"; do parts+=( "-iname" "*.${ext}" "-o" ); done
  unset 'parts[-1]'  # remove trailing -o
  echo "\\( ${parts[*]} \\)"
}

# _images_scan QUERY — populates IMAGES_FILES[]
# Filters by filename if query is specific; returns all images if query is generic
_images_scan() {
  local query="${1,,}"
  IMAGES_FILES=()

  local expr
  expr=$(_img_ext_expr)
  local -a all_files=()

  for dir in "${E_IMG_DIRS[@]}"; do
    [[ -d "$dir" ]] || continue
    while IFS= read -r -d '' f; do
      all_files+=("$f")
    done < <(eval "find \"\$dir\" -type f $expr -print0 2>/dev/null")
  done

  local filter
  filter=$(echo "$query" | sed 's/\b\(image\|images\|photo\|photos\|picture\|pictures\|show\|browse\|find\|open\|a\|the\|with\|in\|it\|me\|want\|i\)\b//g' | tr -s ' ' | sed 's/^ *//;s/ *$//')

  if [[ -z "$filter" ]]; then
    IMAGES_FILES=( "${all_files[@]}" )
    return
  fi

  local -a matched=()
  for f in "${all_files[@]}"; do
    local fname
    fname=$(basename "$f" | tr '[:upper:]' '[:lower:]')
    local fpath="${f,,}"
    local hit=false
    for word in $filter; do
      [[ ${#word} -lt 3 ]] && continue
      [[ "$fname" =~ $word || "$fpath" =~ $word ]] && { hit=true; break; }
    done
    $hit && matched+=("$f")
  done

  # image-tags.json is optional, written by your own tagging script
  if [[ -f "$E_IMG_TAGS" ]] && command -v jq &>/dev/null && [[ ${#matched[@]} -eq 0 ]]; then
    local -a tagged=()
    for word in $filter; do
      [[ ${#word} -lt 3 ]] && continue
      while IFS= read -r path; do
        [[ -f "$path" ]] && tagged+=("$path")
      done < <(jq -r --arg w "$word" '.[] | select(.tags[]? | test($w;"i")) | .path' "$E_IMG_TAGS" 2>/dev/null)
    done
    matched=( "${tagged[@]}" )
  fi

  if [[ ${#matched[@]} -eq 0 ]]; then
    echo -e "  ${CY}$(_t 'No file name matches "%s", showing all images' "$filter")${C0}" >&2
    IMAGES_FILES=( "${all_files[@]}" )
  else
    IMAGES_FILES=( "${matched[@]}" )
  fi
}

# _images_browse QUERY — interactive picker → opens selected with xdg-open
_images_browse() {
  local query="$1"
  _images_scan "$query"

  local total=${#IMAGES_FILES[@]}
  if (( total == 0 )); then
    echo -e "  ${CY}$(_t 'No images found in:')${C0} ${E_IMG_DIRS[*]}"
    return 1
  fi

  local cap=$(( total < 24 ? total : 24 ))
  local -a display=()
  for (( i=0; i<cap; i++ )); do
    local f="${IMAGES_FILES[$i]}"
    local base="${f##*/}"
    local dir="${f%/*}"; dir="${dir/$HOME/\~}"
    local sz
    sz=$(du -sh "$f" 2>/dev/null | cut -f1) || sz="?"
    display+=( "$(_pad "$base" 36)  $dir  ($sz)" )
  done
  (( total > cap )) && display+=( "$(_t "... %s in total. Narrow it with: e images <keyword>" "$total")" )

  local sel
  sel=$(helper_box "e: $(_t 'images (%s found)' "$total")" \
        "$(_t 'Pick an image to open')  [${query}]" \
        "${display[@]}")
  [[ "$sel" == "0" || -z "$sel" ]] && return 0
  (( sel > cap )) && { echo -e "  $(_t 'Narrow it with: %s' "${CL}e images <keyword>${C0}")"; return 0; }

  local chosen="${IMAGES_FILES[$((sel-1))]}"
  echo -e "  ${CL}→${C0} ${CB}${chosen##*/}${C0}  ${CD}(${chosen%/*})${C0}"
  ${E_OPEN_CMD:-xdg-open} "$chosen" 2>/dev/null &
}
