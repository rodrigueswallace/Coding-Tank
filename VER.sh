#!/bin/sh
# Mac e Linux: mostra o conteudo de um dataset
DIR="$(cd "$(dirname "$0")" && pwd)"
exec pwsh -NoProfile -File "$DIR/sistema/jes.ps1" -Ver "$@"
