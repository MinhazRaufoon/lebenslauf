#!/bin/bash
set -euo pipefail

cd -- "$(dirname -- "$0")"
project_dir="$PWD"
tex_root="$project_dir/.tools/TinyTeX"

if [[ "$(uname -s)" != Darwin ]]; then
  printf '%s\n' 'This setup script requires macOS.' >&2
  exit 1
fi

if [[ ! -d "$tex_root" ]]; then
  mkdir -p "$project_dir/.tools"
  printf '%s\n' 'Downloading TinyTeX...'
  curl --fail --location --connect-timeout 15 --max-time 600 \
    'https://github.com/rstudio/tinytex-releases/releases/download/daily/TinyTeX-1-darwin.tar.xz' \
    --output "$project_dir/.tools/TinyTeX.tar.xz"
  tar -xJf "$project_dir/.tools/TinyTeX.tar.xz" -C "$project_dir/.tools"
  rm "$project_dir/.tools/TinyTeX.tar.xz"
fi

tex_bins=("$tex_root"/bin/*)
export PATH="${tex_bins[0]}:$PATH"
export TEXMFVAR="$tex_root/texmf-var"
export TEXMFCONFIG="$tex_root/texmf-config"

if [[ ! -x "${tex_bins[0]}/tlmgr" ]]; then
  printf '%s\n' "TinyTeX is incomplete. Check $tex_root." >&2
  exit 1
fi

if [[ ! -f "$tex_root/.cv-packages-installed" ]]; then
  tlmgr option repository https://mirror.ctan.org/systems/texlive/tlnet
  tlmgr install latexmk sourcesans babel-english babel-german ragged2e \
    geometry fontawesome marvosym standalone lipsum multibbl etoolbox \
    xcolor xargs microtype bigfoot lm fancyhdr hyperref fontspec xunicode
  touch "$tex_root/.cv-packages-installed"
fi

latexmk -norc -xelatex -interaction=nonstopmode -halt-on-error -file-line-error \
  -latexoption=-no-shell-escape main_de.tex main_en.tex
