# bw-lock: lock the Bitwarden CLI now and remove the session from the Keychain
# (the same as the automatic lock that bw-unlock schedules).
function bw-lock --description 'Lock bw now and remove the session from the Keychain'
    set -l autolock (path resolve (path resolve (status dirname))/../../bin/bw-autolock.sh)
    $autolock
    echo "bw: "(env -u BITWARDENCLI_APPDATA_DIR bw status 2>/dev/null | jq -r .status)
end
