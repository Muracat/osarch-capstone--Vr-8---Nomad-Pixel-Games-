#!/usr/bin/env bash
# Nomad Pixel Games - Linux employee onboarding
# Usage: sudo bash scripts/bash/onboard-linux.sh [path/to/employees.csv]

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CSV_PATH="${1:-"$SCRIPT_DIR/../../data/employees.csv"}"
SHARE_ROOT="/srv/assets"
STAFF_GROUP="nomad"
SMB_CONF="/etc/samba/smb.conf"

if [[ "$EUID" -ne 0 ]]; then
    echo "ERROR: Run this script with sudo/root." >&2
    exit 1
fi
if [[ ! -f "$CSV_PATH" ]]; then
    echo "ERROR: CSV file not found: $CSV_PATH" >&2
    exit 1
fi
if ! command -v smbpasswd >/dev/null; then
    echo "ERROR: Samba is not installed. Run: sudo apt install samba" >&2
    exit 1
fi

# Read "username group" pairs, skipping the header and blank lines.
users=()
groups_of=()
while IFS=, read -r username _ _ _ group_name extra || [[ -n "${username:-}" ]]; do
    username="${username//$'\r'/}"
    username="${username#$'\xef\xbb\xbf'}"
    group_name="${group_name//$'\r'/}"
    [[ -z "$username" || "$username" == "username" ]] && continue

    if [[ -n "${extra:-}" ||
          ! "$username" =~ ^[a-z_][a-z0-9_-]*$ ||
          ! "$group_name" =~ ^[a-z_][a-z0-9_-]*$ ]]; then
        echo "ERROR: Invalid CSV row: $username,$group_name" >&2
        exit 1
    fi
    users+=("$username")
    groups_of+=("$group_name")
done < "$CSV_PATH"

# Ask for one temporary password, only if somebody has no Samba account yet.
password=""
for username in "${users[@]}"; do
    if ! pdbedit -u "$username" >/dev/null 2>&1; then
        read -rsp "Temporary Samba password for new accounts: " password; echo
        read -rsp "Repeat the password: " password_again; echo
        if [[ -z "$password" || "$password" != "$password_again" ]]; then
            echo "ERROR: Passwords are empty or do not match." >&2
            exit 1
        fi
        break
    fi
done

# Common folders: the share root and one folder for the whole studio.
getent group "$STAFF_GROUP" >/dev/null || groupadd "$STAFF_GROUP"
install -d -m 750 -o root -g "$STAFF_GROUP" "$SHARE_ROOT"
install -d -m 2770 -o root -g "$STAFF_GROUP" "$SHARE_ROOT/shared"

for i in "${!users[@]}"; do
    username="${users[$i]}"
    group_name="${groups_of[$i]}"
    echo "Processing $username ($group_name)..."

    if getent group "$group_name" >/dev/null; then
        echo "  Group already exists: $group_name"
    else
        groupadd "$group_name"
        echo "  Created group: $group_name"
    fi

    if id "$username" >/dev/null 2>&1; then
        echo "  User already exists: $username"
    else
        useradd --create-home --shell /bin/bash --gid "$group_name" "$username"
        echo "  Created user: $username"
    fi
    usermod -aG "$group_name,$STAFF_GROUP" "$username"

    # 2770: owner and team can write; new files keep the team group.
    install -d -m 2770 -o "$username" -g "$group_name" "$SHARE_ROOT/$username"
    echo "  Folder ready: $SHARE_ROOT/$username"

    if pdbedit -u "$username" >/dev/null 2>&1; then
        echo "  Samba account already exists: $username"
    else
        printf '%s\n%s\n' "$password" "$password" | smbpasswd -s -a "$username" >/dev/null
        echo "  Created Samba account: $username"
    fi
done

# Add the [assets] share once.
if grep -q '^\[assets\]' "$SMB_CONF"; then
    echo "Share [assets] already configured."
else
    cat >> "$SMB_CONF" <<SHARE

[assets]
   path = $SHARE_ROOT
   read only = no
   valid users = @$STAFF_GROUP
   create mask = 0660
   force create mode = 0660
   directory mask = 2770
   force directory mode = 2770
SHARE
    echo "Share [assets] added to $SMB_CONF."
fi

testparm -s "$SMB_CONF" >/dev/null 2>&1 || { echo "ERROR: smb.conf is invalid." >&2; exit 1; }
systemctl enable --now smbd >/dev/null 2>&1
systemctl reload smbd

echo "Linux onboarding completed: ${#users[@]} employees."
