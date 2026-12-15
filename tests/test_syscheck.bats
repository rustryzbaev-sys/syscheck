#!/usr/bin/env bats

@test "text format contains all keys" {
  run ./syscheck.sh
  [ "$status" -eq 0 ]
  [[ "$output" == *"hostname"* ]]
  [[ "$output" == *"macOS"* ]]
  [[ "$output" == *"architecture"* ]]
  [[ "$output" == *"disk_free"* ]]
  [[ "$output" == *"homebrew"* ]]
  [[ "$output" == *"python3"* ]]
  [[ "$output" == *"node"* ]]
}

@test "json format is valid" {
  run ./syscheck.sh --format json
  [ "$status" -eq 0 ]
  echo "$output" | jq . > /dev/null
}

@test "json format has all keys" {
  run ./syscheck.sh --format json
  [ "$status" -eq 0 ]
  echo "$output" | jq -e '.hostname' > /dev/null
  echo "$output" | jq -e '.macOS' > /dev/null
  echo "$output" | jq -e '.architecture' > /dev/null
}

@test "unknown format exits with 1" {
  run ./syscheck.sh --format xml
  [ "$status" -eq 1 ]
}
