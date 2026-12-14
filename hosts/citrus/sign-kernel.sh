# shellcheck shell=bash
kernel=$1
cert=/var/lib/sbctl/keys/db/db.pem
if ! sbverify --cert "$cert" "$kernel" >/dev/null 2>&1; then
  sbsign --key /var/lib/sbctl/keys/db/db.key --cert "$cert" --output "$kernel.signed" "$kernel"
  sbverify --cert "$cert" "$kernel.signed"
  mv -f "$kernel.signed" "$kernel"
fi
