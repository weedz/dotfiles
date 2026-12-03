#!/usr/bin/bash

# set -eu

# STATUS=$(sendspin-cli status-kv)
# echo $STATUS

declare -A VALUES

while read -r var; do
  # echo "$var"
  IFS='=' read -r id value <<<"$var"
  # echo "$id = $value"
  VALUES["$id"]=$value
done < <(sendspin-cli status-kv)

# for key in ${!VALUES[@]}; do
#   echo "$key, ${VALUES[${key}]}"
# done

if test "$#" -eq 0; then
  track_info=
  if test -n "${VALUES["artist"]+"${VALUES["artist"]}"}" && test -n "${VALUES["title"]+"${VALUES["title"]}"}"; then
    track_info="${VALUES["artist"]} - ${VALUES["title"]}"
  elif test -n "${VALUES["title"]+"${VALUES["title"]}"}"; then
    track_info="${VALUES["title"]}"
  elif test -n "${VALUES["artist"]+"${VALUES["artist"]}"}"; then
    track_info="${VALUES["artist"]}"
  fi

  if test -n "$track_info"; then
    if test "${VALUES["state"]}" = "playing"; then
      track_info=" ${track_info}"
    else
      track_info=" ${track_info}"
    fi
  fi

  echo "$track_info"
else
  case $1 in
  toggle)
    if test "${VALUES["state"]}" = "playing"; then
      sendspin-cli pause
    else
      sendspin-cli play
    fi
    ;;
  next)
    sendspin-cli next
    ;;
  prev)
    sendspin-cli prev
    ;;
  vol-up)
    target_volume=$((VALUES["player_volume"] + 5))
    if test "${target_volume}" -le 100; then
      sendspin-cli player-vol "${target_volume}"
    fi
    ;;
  vol-down)
    target_volume=$((VALUES["player_volume"] - 5))
    if test "${target_volume}" -ge 0; then
      sendspin-cli player-vol "${target_volume}"
    fi
    ;;
  esac
fi
