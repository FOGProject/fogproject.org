#!/bin/sh
# Updates the fogproject.org web root from the built site on the `site` branch.
# Runs on the web server (162.213.199.177), as root, from cron.
#
#   sh sync-site.sh            show what would change; changes nothing
#   sh sync-site.sh --apply    update the web root
#
# The `pages` workflow builds the site and pushes the result to the `site`
# branch. This script keeps a checkout of that branch and copies it into the
# web root. It never touches version/: that is the fog-version-check checkout
# every FOG install asks "am I up to date?" (see that repo's README).
#
# First run: run without --apply and read the list. Every "*deleting" line is
# a file in the web root that the new site does not have, such as the old
# download.php. Move anything you want to keep under an excluded
# path, or add an --exclude, before you use --apply.
set -eu
REPO=https://github.com/FOGProject/fogproject.org.git
CHECKOUT=${CHECKOUT:-/var/www/fogproject.org-site}
WEBROOT=${WEBROOT:-/var/www/html/website}

if [ ! -d "$CHECKOUT/.git" ]; then
    git clone -q --branch site --single-branch "$REPO" "$CHECKOUT"
fi
# cd, not git -C: the server's git (1.8.3 on CentOS 7) predates -C.
(cd "$CHECKOUT" && git fetch -q origin site && git reset -q --hard origin/site)

dry=--dry-run
[ "${1:-}" = "--apply" ] && dry=
rsync -a --delete $dry --itemize-changes \
    --exclude=/.git/ --exclude=/version/ \
    --chown=nginx:nginx \
    "$CHECKOUT/" "$WEBROOT/"
