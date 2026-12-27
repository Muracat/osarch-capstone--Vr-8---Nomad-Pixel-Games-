#!/bin/bash
#Nomad Pixel Games - Linux Onboarding
set -e
SCRIPT_DIR="(cd "(dirname "$0")" && pwd)"
CSV_PATH="$SCRIPT_DIR/../data/employees.csv"
if [[ ! -f "$CSV_PATH" ]]; then
echo "Error: employees.csv not found!"
exit 1
fi
if [[ $EUID -ne 0 ]]; then
echo "Please run with sudo."
exit 1
fi
while IFS=, read -r username fullname department role group
do
[[ "$username" == "username" ]] && continue
group="{group//'\r'/}"
[[ -z "$username" ]] && continue
echo "Processing: $username"

if ! getent group "$group" > /dev/null; then
    groupadd "$group"
    echo "Created group: $group"
else
    echo "Group already exists: $group"
fi

if ! id "$username" &>/dev/null; then
    useradd -m -g "$group" -s /bin/bash "$username"
    echo "Created user: $username"
else
    echo "User already exists: $username"
    usermod -aG "$group" "$username"
fi

mkdir -p "/home/$username"
chown "$username":"$group" "/home/$username"
chmod 700 "/home/$username"

echo "Folder ready: /home/$username"
done < "$CSV_PATH"
echo "Linux onboarding completed!"
