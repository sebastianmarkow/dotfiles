# tofu-env: run a command with infra secrets from the Bitwarden vault
# (vault.markow.io, folder "Infra (deckard)"), set only for that command
# (nothing leaks into the interactive session). Needs an unlocked bw session
# in the Keychain: run `bw-unlock` first.
#
# Usage:
#   tofu-env tofu -chdir=tofu plan
#   tofu-env make deploy
function tofu-env --description 'Run a command with OpenTofu/Ansible secrets from the Bitwarden vault'
    if test (count $argv) -eq 0
        echo "usage: tofu-env <command...>" >&2
        return 2
    end
    for c in bw jq
        if not command -q $c
            echo "tofu-env: $c not found" >&2
            return 1
        end
    end
    set -l session (security find-generic-password -s bw-session-sebastian -w 2>/dev/null)
    if test -z "$session"
        echo "tofu-env: no bw session; run 'bw-unlock' first" >&2
        return 1
    end
    set -l folder "Infra (deckard)"
    set -l fid (env -u BITWARDENCLI_APPDATA_DIR BW_SESSION=$session bw list folders 2>/dev/null | jq -r --arg f $folder '.[] | select(.name == $f) | .id')
    if test -z "$fid"
        echo "tofu-env: bw is locked or the folder '$folder' is missing; run 'bw-unlock'" >&2
        return 1
    end
    set -l items (env -u BITWARDENCLI_APPDATA_DIR BW_SESSION=$session bw list items --folderid $fid 2>/dev/null | string collect)

    # variable | entry | field (password or username)
    set -l spec \
        "HCLOUD_TOKEN|Hetzner Cloud API token (deckard)|password" \
        "CLOUDFLARE_API_TOKEN|Cloudflare token for OpenTofu|password" \
        "AWS_ACCESS_KEY_ID|Hetzner Object Storage admin key|username" \
        "AWS_SECRET_ACCESS_KEY|Hetzner Object Storage admin key|password" \
        "TF_VAR_state_passphrase|OpenTofu state passphrase|password" \
        "ANSIBLE_VAULT_PASSWORD|Ansible vault password|password"

    set -l envargs
    for s in $spec
        set -l parts (string split '|' -- $s)
        set -l val (printf '%s' $items | jq -r --arg n $parts[2] --arg f $parts[3] '[.[] | select(.name == $n)] | if length == 1 then .[0].login[$f] // "" else "" end')
        if test -z "$val"
            echo "tofu-env: missing, ambiguous or empty vault entry '$parts[2]' in '$folder' (for $parts[1])" >&2
            return 1
        end
        set -a envargs "$parts[1]=$val"
    end

    env $envargs $argv
end
