#!/bin/sh
# Starts the release X.Y.Z of the app in @@DEPLOY_DIR@@. The deploy key of GitLab CI can run only
# this script (forced command in ~deploy/.ssh/authorized_keys). The version comes in
# SSH_ORIGINAL_COMMAND.
set -eu

version=${SSH_ORIGINAL_COMMAND:-${1:-}}
case $version in
'' | *[!0-9.]*) version= ;;
esac
if ! printf '%s' "$version" | grep -Eqx '[0-9]+\.[0-9]+\.[0-9]+'; then
	echo "usage: @@NAME@@-deploy X.Y.Z" >&2
	exit 2
fi
image=@@IMAGE@@:$version

cd @@DEPLOY_DIR@@
docker pull --quiet "$image"
sed -i "s|image: @@IMAGE@@:.*|image: $image|" compose.yaml
# The container applies the migrations when it starts. --wait returns when it is healthy.
docker compose -f compose.yaml up --detach --wait --wait-timeout 180 @@SERVICE@@
echo "@@NAME@@ $version is running"
