#!/usr/bin/env bash
# Build and preview the site locally with live-reload.
# Usage: ./serve.sh
set -euo pipefail
cd "$(dirname "$0")"

# Use the Homebrew Ruby (system Ruby is too old for this project's bundler).
if [ -d /opt/homebrew/opt/ruby/bin ]; then
  export PATH="/opt/homebrew/opt/ruby/bin:$PATH"
fi

# Old Liquid (pinned by the github-pages gem) calls String#tainted?, which
# Ruby removed in 3.2+. Restore a harmless no-op so it doesn't crash locally.
export RUBYOPT="-r$(pwd)/dev/ruby_compat.rb"

bundle check >/dev/null 2>&1 || bundle install

echo "Serving at http://localhost:4000 (Ctrl+C to stop)"
bundle exec jekyll serve --livereload
