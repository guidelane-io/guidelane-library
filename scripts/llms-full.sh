#!/bin/sh
# Writes llms-full.txt: the README and every doc in one file, in reading order, for AI agents
# that read the whole documentation at once (https://llmstxt.org).
#
#   sh scripts/llms-full.sh            write llms-full.txt
#   sh scripts/llms-full.sh --check    exit with 1 if llms-full.txt is out of date
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"

docs="README.md
docs/requirements.md
docs/install-docker.md
docs/install-kubernetes.md
docs/install-linux.md
docs/install-macos.md
docs/install-windows.md
docs/install-proxmox.md
docs/first-start.md
docs/joining-devices.md
docs/managed-devices.md
docs/licenses.md
docs/networking.md
docs/certificates.md
docs/configuration.md
docs/operations.md
docs/security.md
docs/troubleshooting.md"

# Every doc must be in the list above, so a new one can't be left out.
for file in docs/*.md; do
	[ "$file" = docs/README.md ] && continue
	printf '%s\n' "$docs" | grep -qx "$file" || {
		echo "$file is not listed in scripts/llms-full.sh" >&2
		exit 1
	}
done

build() {
	printf '# Guidelane Library: full documentation\n\n'
	printf '> Generated from README.md and docs/ by scripts/llms-full.sh. Relative links point to\n'
	printf '> files in https://github.com/guidelane-io/guidelane-library.\n'
	printf '%s\n' "$docs" | while IFS= read -r file; do
		printf '\n\n<!-- Source: %s -->\n\n' "$file"
		cat "$file"
	done
}

if [ "${1:-}" = --check ]; then
	if ! build | cmp -s - llms-full.txt; then
		echo "llms-full.txt is out of date. Run: sh scripts/llms-full.sh" >&2
		exit 1
	fi
else
	build >llms-full.txt
fi
