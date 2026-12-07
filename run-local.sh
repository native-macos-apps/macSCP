#!/bin/bash

exec "$(dirname "${BASH_SOURCE[0]}")/build-local.sh" --open "$@"
