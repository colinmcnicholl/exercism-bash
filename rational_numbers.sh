#!/usr/bin/env bash

valid_op() {
  if [[ "$1" == "+" || "$1" == "-" || "$1" == "*" || "$1" == "/" ||
        "$1" == "abs" || "$1" == "pow" || "$1" == "rpow" ||
        "$1" == "reduce" ]]; then
    return 0
  else
    return 1
  fi
}

valid_operand() {
  if [[ "$1" =~ ^-?[0-9]+/-?[0-9]+$ ]] || [[ "$1" =~ ^-?[0-9]+$ ]]; then
    return 0
  else
    printf '%s\n' "invalid operand" >&2
    return 1
  fi
}

abs() {
  local x="${1//-/}"
  printf '%s\n' "$(reduce $x)"
}

gcd() {
  local a="$1"
  local b="$2"
  local temp

  while (( b != 0 )); do
    temp=$(( a % b ))
    a="$b"
    b="$temp"
  done

  echo "$a"
}

slash_index() {
  local i

  for (( i = 0; i < "${#1}"; i++ )); do
    if [[ "${1:i:1}" == "/" ]]; then
      printf '%s\n' "$i"
      return 0
    fi
  done
}

get_numerator() {
  local r="$1"
  local -i index
  index=$(slash_index "$r")

  printf '%s\n' "${r:0:index}"
}

get_denominator() {
  local r="$1"
  local -i index
  index=$(slash_index "$r")

  printf '%s\n' "${r:index+1}"
}

reduce() {
  local r="$1"
  local a b divisor
  a=$(get_numerator "$r")
  b=$(get_denominator "$r")
  divisor=$(gcd "$a" "$b")
  (( a /= divisor ))
  (( b /= divisor ))

  if (( b < 0 )); then
    (( a *= -1 ))
    (( b *= -1 ))
  fi

  printf '%s\n' "$a/$b"
}

add() {
  local operand1="$1" operand2="$2"
  local a1 b1 a2 b2 a3 b3
  a1=$(get_numerator "$operand1")
  b1=$(get_denominator "$operand1")
  a2=$(get_numerator "$operand2")
  b2=$(get_denominator "$operand2")
  a3=$(( a1 * b2 + a2 * b1 ))
  b3=$(( b1 * b2 ))
  printf '%s\n' "$(reduce $a3/$b3)"
}

subtract() {
  local operand1="$1" operand2="$2"
  local a1 b1 a2 b2 a3 b3
  a1=$(get_numerator "$operand1")
  b1=$(get_denominator "$operand1")
  a2=$(get_numerator "$operand2")
  b2=$(get_denominator "$operand2")
  a3=$(( a1 * b2 - a2 * b1 ))
  b3=$(( b1 * b2 ))
  printf '%s\n' "$(reduce $a3/$b3)"
}

multiply() {
  local operand1="$1" operand2="$2"
  local a1 b1 a2 b2 a3 b3
  a1=$(get_numerator "$operand1")
  b1=$(get_denominator "$operand1")
  a2=$(get_numerator "$operand2")
  b2=$(get_denominator "$operand2")
  a3=$(( a1 * a2))
  b3=$(( b1 * b2 ))
  printf '%s\n' "$(reduce $a3/$b3)"
}

divide() {
  local operand1="$1" operand2="$2"
  local a1 b1 a2 b2 a3 b3
  a1=$(get_numerator "$operand1")
  b1=$(get_denominator "$operand1")
  a2=$(get_numerator "$operand2")
  b2=$(get_denominator "$operand2")
  a3=$(( a1 * b2))
  b3=$(( a2 * b1 ))
  if (( a2 != 0 )); then
    printf '%s\n' "$(reduce $a3/$b3)"
    return 0
  else
    printf '%s\n' "error: division by zero" >&2
    return 1
  fi
}

power() {
  local r="$1" n="$2"
  local a b a2 b2
  a=$(get_numerator "$r")
  b=$(get_denominator "$r")
  if (( n < 0 )); then
    local temp
    temp="$a"
    a="$b"
    b="$temp"
    (( n *= -1 ))
  fi
  a2=$(( a**n ))
  b2=$(( b**n ))
  printf '%s\n' "$(reduce $a2/$b2)"
}

root() {
  local x="$1" n="$2"

}

rpower() {
  :
}

main () {
  if ! [[ "$#" -ge 2 && "$#" -le 3 ]]; then
    return 1
  fi

  if ! valid_op "$1"; then
    return 1
  fi

  case "$1" in
    abs|reduce) local op="$1"
                if valid_operand "$2"; then
                  local r="$2"
                else
                  return 1
                fi
                "$op" "$r"
                ;;
    *) local op="$1"
       if valid_operand "$2" && valid_operand "$3"; then
         local operand1="$2" operand2="$3"
       else
         return 1
       fi

       if [[ "$op" == "+" ]]; then
         add "$operand1" "$operand2"
       elif [[ "$op" == "-" ]]; then
         subtract "$operand1" "$operand2"
       elif [[ "$op" == "*" ]]; then
         multiply "$operand1" "$operand2"
       elif [[ "$op" == "/" ]]; then
         divide "$operand1" "$operand2"
       elif [[ "$op" == "pow" ]]; then
         power "$operand1" "$operand2"
       elif [[ "$op" == "rpow" ]]; then
         rpower "$operand1" "$operand2"
       fi 
       ;;
  esac
}

main "$@"
