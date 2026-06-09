#!/usr/bin/env bash
set -e

command -v chezmoi >/dev/null || brew install chezmoi
chezmoi init --apply --source ~/bash/chezmoi
