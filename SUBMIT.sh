#!/bin/sh
# Mac e Linux: submete um job (precisa do PowerShell 7, comando pwsh)
DIR="$(cd "$(dirname "$0")" && pwd)"
exec pwsh -NoProfile -File "$DIR/sistema/jes.ps1" "$@"
