#!/usr/bin/env bash
# e-ultra/lib/settings.sh: the `e ultra` settings menu and the config file behind it
# Requires: helper_box, ask_input, color vars from parent e script

E_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/e-ultra/config"

E_SETTING_KEYS=(confirm_install confirm_delete confirm_close confirm_services confirm_power confirm_files confirm_git simplify explain trash)

declare -A E_SET=(
  [confirm_install]=yes
  [confirm_delete]=yes
  [confirm_close]=yes
  [confirm_services]=yes
  [confirm_power]=yes
  [confirm_files]=no
  [confirm_git]=yes
  [simplify]=0
  [explain]=yes
  [trash]=yes
)

declare -A E_SET_LABEL=(
  [confirm_install]="Ask before install/remove"
  [confirm_delete]="Ask before deleting"
  [confirm_close]="Ask before closing apps"
  [confirm_services]="Ask before service changes"
  [confirm_power]="Ask before restart/shutdown"
  [confirm_files]="Ask before move/copy"
  [confirm_git]="Ask before git push"
  [simplify]="Simplify level"
  [explain]="Explain each command"
  [trash]="Delete to trash if possible"
)

SIMPLIFY_NAMES=("0 full" "1 simple" "2 simplest")

settings_load() {
  [[ -f "$E_CONFIG" ]] || return 0
  local line key val
  while IFS= read -r line || [[ -n "$line" ]]; do
    [[ "$line" =~ ^[[:space:]]*([a-z_]+)[[:space:]]*=[[:space:]]*([a-z0-9]+)[[:space:]]*$ ]] || continue
    key="${BASH_REMATCH[1]}"; val="${BASH_REMATCH[2]}"
    [[ -n "${E_SET[$key]+x}" ]] || continue
    if [[ "$key" == "simplify" ]]; then
      [[ "$val" =~ ^[0-2]$ ]] && E_SET[$key]="$val"
    else
      [[ "$val" =~ ^(yes|no)$ ]] && E_SET[$key]="$val"
    fi
  done < "$E_CONFIG"
}

settings_save() {
  mkdir -p "$(dirname "$E_CONFIG")"
  {
    echo "# e ultra settings. Edit here or run: e ultra"
    local k
    for k in "${E_SETTING_KEYS[@]}"; do echo "$k=${E_SET[$k]}"; done
  } > "$E_CONFIG"
}

settings_value() {
  local k="$1"
  if [[ "$k" == "simplify" ]]; then echo "${SIMPLIFY_NAMES[${E_SET[$k]}]}"
  elif [[ "${E_SET[$k]}" == yes ]]; then echo "on"
  else echo "off"
  fi
}

settings_show() {
  local k
  for k in "${E_SETTING_KEYS[@]}"; do
    printf "  %-30s %s\n" "${E_SET_LABEL[$k]}" "$(settings_value "$k")"
  done
  echo -e "\n  ${CD}Saved in ${E_CONFIG}${C0}"
}

settings_set() {
  local k="${1:-}" v="${2:-}"
  case "${v,,}" in on|true|1) [[ "$k" != simplify ]] && v=yes ;; off|false) v=no ;; esac
  if [[ -z "${E_SET[$k]+x}" ]]; then
    echo -e "  ${CR}e:${C0} unknown setting \"$k\". Settings: ${E_SETTING_KEYS[*]}"
    return 1
  fi
  if [[ "$k" == simplify && ! "$v" =~ ^[0-2]$ ]] || [[ "$k" != simplify && ! "$v" =~ ^(yes|no)$ ]]; then
    [[ "$k" == simplify ]] && echo -e "  ${CR}e:${C0} simplify takes 0, 1 or 2" || echo -e "  ${CR}e:${C0} $k takes on or off"
    return 1
  fi
  E_SET[$k]="$v"
  settings_save
  printf "  %-30s %s\n" "${E_SET_LABEL[$k]}" "$(settings_value "$k")"
}

settings_menu() {
  local sel k i
  local -a labels=()
  while true; do
    labels=()
    for k in "${E_SETTING_KEYS[@]}"; do
      labels+=("$(printf '%-30s%12s' "${E_SET_LABEL[$k]}" "[$(settings_value "$k")]")")
    done
    labels+=("Reset to defaults" "Done")
    sel=$(helper_box "e ultra settings" "Pick a setting to change it" "${labels[@]}")
    (( sel > 0 )) || break
    i=$(( sel - 1 ))
    if (( i < ${#E_SETTING_KEYS[@]} )); then
      k="${E_SETTING_KEYS[$i]}"
      if [[ "$k" == simplify ]]; then
        E_SET[$k]=$(( (E_SET[$k] + 1) % 3 ))
      elif [[ "${E_SET[$k]}" == yes ]]; then
        E_SET[$k]=no
      else
        E_SET[$k]=yes
      fi
      settings_save
    elif (( i == ${#E_SETTING_KEYS[@]} )); then
      rm -f "$E_CONFIG"
      echo -e "  ${CG}Settings reset.${C0}"
      exec bash "$SELF" ultra
    else
      break
    fi
  done
  echo -e "  ${CG}Saved.${C0} ${CD}Change them any time with: e ultra${C0}"
}

settings_help() {
  cat <<HELP
e ultra             open the settings menu
e ultra show        list the current settings
e ultra set K V     change one (example: e ultra set simplify 1)
e ultra reset       go back to the defaults

Simplify levels:
  0 full      the command and its complete output
  1 simple    short answers, like the top 4 programs using memory
  2 simplest  like 1, and hides the command, just the plain answer
HELP
}

settings_main() {
  case "${1:-}" in
    "")                settings_menu ;;
    show|list)         settings_show ;;
    set)               settings_set "${2:-}" "${3:-}" ;;
    reset)             rm -f "$E_CONFIG"; echo -e "  ${CG}Settings reset to defaults.${C0}" ;;
    help|-h|--help)    settings_help ;;
    *)                 settings_help; return 1 ;;
  esac
}
