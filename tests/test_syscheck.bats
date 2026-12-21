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
  echo "$output" | jq -e '.disk_free' > /dev/null
  echo "$output" | jq -e '.homebrew' > /dev/null
  echo "$output" | jq -e '.python3' > /dev/null
  echo "$output" | jq -e '.node' > /dev/null
}

@test "--format=json syntax works" {
  run ./syscheck.sh --format=json
  [ "$status" -eq 0 ]
  echo "$output" | jq -e . > /dev/null
}

@test "unknown format exits with 1" {
  run ./syscheck.sh --format xml
  [ "$status" -eq 1 ]
}

@test "unknown argument exits with 1" {
  run ./syscheck.sh --foo
  [ "$status" -eq 1 ]
  [[ "$output" == *"Unknown argument"* ]]
}

@test "--help exits with 0 and shows usage" {
  run ./syscheck.sh --help
  [ "$status" -eq 0 ]
  [[ "$output" == *"Usage:"* ]]
  [[ "$output" == *"--format"* ]]
}

@test "-h is a shorthand for --help" {
  run ./syscheck.sh -h
  [ "$status" -eq 0 ]
  [[ "$output" == *"Usage:"* ]]
}

@test "--format without value exits with 1" {
  run ./syscheck.sh --format
  [ "$status" -eq 1 ]
  [[ "$output" == *"requires a value"* ]]
}

@test "json escapes special characters in hostname" {
  run env SC_HOSTNAME='he"llo\world' ./syscheck.sh --format json
  [ "$status" -eq 0 ]
  echo "$output" | jq -e . > /dev/null
  [ "$(echo "$output" | jq -r '.hostname')" = 'he"llo\world' ]
}
