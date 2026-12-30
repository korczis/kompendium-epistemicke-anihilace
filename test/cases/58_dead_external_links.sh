#!/usr/bin/env bash
# No link in content/ leads into an external location measured dead. Measured 2026-11-17 with
# curl: 30 technique pages linked the platform-era copy of chapter 1
# (prismatic-reality-com.github.io/prismatic-promo/kompendium/01-zakladni-techniky/, 404) and two
# linked a promotional site at korczis.github.io/prismatic-promo (404). Refused:
#   * korczis.github.io/prismatic-promo, any path: never served;
#   * prismatic-reality-com.github.io/prismatic-promo/kompendium, its root and every page below: the
#     copy of this book from the platform era. The pages were gone on 2026-11-17, the root too on
#     2026-12-28 (run 52315462452); every page has its page here, so the link is `@/…`;
#   * its glossary entry amygdala, 404 in the same run and absent from the site's gh-pages branch.
# The weekly .github/workflows/external-links.yml finds the next dead URL; a dead location found
# there that keeps coming back belongs in DEAD below, with its measurement.
# The case first proves each pattern on fixture lines (catches the dead URL, passes a live
# neighbour), then refuses any occurrence in the snapshot tree's content/.
set -euo pipefail

root=$(cd "$(dirname "$0")/../.." && pwd)
tree=${KEA_TEST_TREE:-$(git -C "$root" write-tree)}

DEAD=(
  'korczis\.github\.io/prismatic-promo'
  'prismatic-reality-com\.github\.io/prismatic-promo/kompendium([^[:alnum:]-]|$)'
  'prismatic-reality-com\.github\.io/prismatic-promo/glossary/amygdala([^[:alnum:]-]|$)'
)
re=$(IFS='|'; echo "${DEAD[*]}")

catches() { printf '%s\n' "$1" | grep -E "$re" >/dev/null || { echo "pattern misses: $1"; exit 1; }; }
passes()  { if printf '%s\n' "$1" | grep -E "$re" >/dev/null; then echo "pattern wrongly refuses: $1"; exit 1; fi; }

catches '- [EA-1.6](https://prismatic-reality-com.github.io/prismatic-promo/kompendium/01-zakladni-techniky/#subkategorie-1-6)'
catches '- [Propagační web](https://korczis.github.io/prismatic-promo) | [Kompendium](@/kompendium/_index.md)'
catches '<https://korczis.github.io/prismatic-promo/about/>'
catches '- Web z doby platformy: [kompendium](https://prismatic-reality-com.github.io/prismatic-promo/kompendium/).'
catches '<https://prismatic-reality-com.github.io/prismatic-promo/kompendium>'
catches 'https://prismatic-reality-com.github.io/prismatic-promo/kompendium'
catches '- [Amygdala](https://prismatic-reality-com.github.io/prismatic-promo/glossary/amygdala/) –'
passes  '- [Consent](https://prismatic-reality-com.github.io/prismatic-promo/glossary/consent/) – heslo platformy.'
passes  '- [Web platformy](https://prismatic-reality-com.github.io/prismatic-promo/)'
passes  '- [EA-1.6 Charizmatické vedení](@/kompendium/03-zakladni-kategorie/kapitola-1.md)'
passes  '- [Kniha](https://korczis.github.io/kompendium-epistemicke-anihilace/)'

hits=$(git -C "$root" grep -nE "$re" "$tree" -- content/ || true)
if [ -n "$hits" ]; then
  echo "links into locations measured dead (replace with the page here, or remove the link):"
  printf '%s\n' "$hits" | sed "s|^$tree:||"
  exit 1
fi
echo ok
