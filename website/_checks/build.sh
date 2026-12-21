#!/usr/bin/env bash
set -euo pipefail
# Common production build for Pages, pull requests and scheduled checks.
export JEKYLL_ENV=production
bundle exec jekyll build --trace
bash _checks/photo.sh
bash _cv/generate.sh
bundle exec ruby _checks/integrity.rb
