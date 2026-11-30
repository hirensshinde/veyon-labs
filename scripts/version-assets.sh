#!/bin/sh
# Stamp the CSS/JS links in every page with a short content hash, e.g.
#   assets/css/main.css?v=3f9a1c2b
# Assets are served with a one-year immutable cache, so without this a
# returning visitor keeps the old stylesheet after a deploy. Run it after
# changing main.css or main.js, before committing. Safe to run repeatedly.
set -eu
cd "$(dirname "$0")/.."
css=$(shasum assets/css/main.css | cut -c1-8)
js=$(shasum assets/js/main.js | cut -c1-8)
for f in *.html; do
  perl -pi -e "s#assets/css/main\.css(\?v=[0-9a-f]+)?\"#assets/css/main.css?v=$css\"#g; s#assets/js/main\.js(\?v=[0-9a-f]+)?\"#assets/js/main.js?v=$js\"#g" "$f"
done
echo "main.css?v=$css  main.js?v=$js"
