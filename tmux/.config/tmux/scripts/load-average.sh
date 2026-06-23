#!/usr/bin/env bash

set -euo pipefail

uptime | sed -E 's/^.*load averages?: //' | awk -F'[, ]+' '{ print $1 }'
