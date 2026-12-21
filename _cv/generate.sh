#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
if ! command -v soffice >/dev/null; then
  sudo apt-get update -qq
  sudo apt-get install -y --no-install-recommends libreoffice-writer fonts-liberation2
fi
if [[ -z "${CV_PYTHON:-}" ]]; then
  python3 -m venv "$work/venv"
  CV_PYTHON="$work/venv/bin/python"
  "$CV_PYTHON" -m pip install --disable-pip-version-check python-docx==1.2.0
fi
mkdir -p _site
bundle exec ruby _cv/records.rb | "$CV_PYTHON" _cv/build.py
soffice "-env:UserInstallation=file://$work/profile" --headless --convert-to pdf --outdir "$work" _cv/George-Parisis-CV.docx
test -s "$work/George-Parisis-CV.pdf"
mv "$work/George-Parisis-CV.pdf" _site/
