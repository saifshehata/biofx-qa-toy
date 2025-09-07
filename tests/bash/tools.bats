#!/usr/bin/env bats

@test "fastqc available" {
  run bash -lc "fastqc -h"
  [ "$status" -eq 0 ]
}

@test "samtools version pinned" {
  run bash -lc "samtools --version | head -n1"
  [ "$status" -eq 0 ]
  [[ "$output" =~ "samtools 1.20" || "$output" =~ "samtools 1.19" ]]
}
