findings=$(nib check --format=errfmt "$@") || status=$?
printf '%s' "${findings:+$findings$'\n'}"
[[ -z $findings ]] && exit "${status:-0}"
exit 1
