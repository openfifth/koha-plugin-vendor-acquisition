#!/usr/bin/env bash
#
# Works out the version of the next o5th build and prints it as
# key=value lines (suitable for $GITHUB_OUTPUT):
#
#   base=3.5          the latest upstream release this branch is built on
#   version=3.5.4     base plus our own build counter
#   tag=v3.5.4-o5th   the tag to give the build
#
# Upstream releases are tags like v3.5.  Our builds are tagged
# v<base>.<n>-o5th, where n counts up for as long as the branch stays on the
# same upstream release.  When upstream releases and we rebase, the base
# changes and n starts again at 1; 3.6.1 sorts above 3.5.n, so Koha treats it
# as an upgrade.  Koha compares plugin versions as dotted numbers, so the
# version has to stay purely numeric.
#
# Re-running on a commit that already has an o5th tag returns that tag, so
# re-running a build does not burn a number.

set -euo pipefail

head=${1:-HEAD}

base_tag=$(git describe --tags --abbrev=0 --match 'v[0-9]*.[0-9]*' --exclude '*-o5th' "$head" 2>/dev/null) || {
    echo "No upstream release tag (vX.Y) found in the history of $head; fetch upstream's tags." >&2
    exit 1
}
base=${base_tag#v}

existing=$(git tag --points-at "$head" --list "v${base}.*-o5th" | head -n 1)
if [ -n "$existing" ]; then
    version=${existing#v}
    version=${version%-o5th}
else
    last=0
    while read -r t; do
        n=${t#"v${base}."}
        n=${n%-o5th}
        case $n in
            '' | *[!0-9]*) continue ;;
        esac
        [ "$n" -gt "$last" ] && last=$n
    done < <(git tag --list "v${base}.*-o5th")
    version="${base}.$((last + 1))"
fi

echo "base=${base}"
echo "version=${version}"
echo "tag=v${version}-o5th"
