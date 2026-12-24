#!/bin/sh
# Updates the fogproject.org web root from the built site on the `site` branch.
# Runs on the web server (162.213.199.177), as root, from cron.
#
#   sh sync-site.sh            show what would change; changes nothing
#   sh sync-site.sh --apply    update the web root
#
# The `pages` workflow builds the site and pushes the result to the `site`
# branch. This script keeps a checkout of that branch and copies it into the
# web root.
#
# The web root holds much more than the website: the wiki, kernels, inits,
# installer packages and binaries, CA files, release tarballs, .well-known,
# and version/ (the fog-version-check service every FOG install calls).
# So this script never deletes by "not in the site". It records the files
# it installed in $MANIFEST, and removes only files from that record that a
# newer build no longer has. A file it never installed is never removed.
set -eu
REPO=https://github.com/FOGProject/fogproject.org.git
CHECKOUT=${CHECKOUT:-/var/www/fogproject.org-site}
WEBROOT=${WEBROOT:-/var/www/html/website}
MANIFEST=${MANIFEST:-$CHECKOUT.manifest}

if [ ! -d "$CHECKOUT/.git" ]; then
    git clone -q --branch site --single-branch "$REPO" "$CHECKOUT"
fi
# cd, not git -C: the server's git (1.8.3 on CentOS 7) predates -C.
# The full refspec matters: before git 1.8.4, "git fetch origin site" does not
# move origin/site, so the reset below would keep the first build forever.
(cd "$CHECKOUT" && git fetch -q origin +refs/heads/site:refs/remotes/origin/site &&
    git reset -q --hard origin/site)

apply=
dry=--dry-run
if [ "${1:-}" = "--apply" ]; then apply=1; dry=; fi

new=$(mktemp)
gone=$(mktemp)
trap 'rm -f "$new" "$gone"' EXIT
(cd "$CHECKOUT" && git ls-files) | grep -v '^version/' | sort > "$new"
touch "$MANIFEST"
sort "$MANIFEST" | comm -23 - "$new" > "$gone"

# Add and overwrite only; no --delete (see the header).
rsync -a $dry --itemize-changes \
    --exclude=/.git/ --exclude=/version/ \
    --chown=nginx:nginx \
    "$CHECKOUT/" "$WEBROOT/"

while IFS= read -r f; do
    if [ -n "$apply" ]; then
        rm -f -- "$WEBROOT/$f"
    fi
    echo "*removing $f (dropped from the site)"
done < "$gone"

if [ -n "$apply" ]; then
    cp "$new" "$MANIFEST"
fi
