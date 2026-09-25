#!/usr/bin/env bash

# Remove old AlmaLinux kernel versions from /boot when disk space is low.
# Keep the running kernel and the latest kernel installed.

boot_dir="${BOOT_DIR:-/boot}"

echo '============'
echo 'AlmaLinux Version Remover'
echo '============'

curr_vers=$(uname -r)
echo "Your currently used version is:"
echo "$curr_vers"
echo

mapfile -t VERSIONS < <(
  find "$boot_dir" -maxdepth 1 -type f -name 'vmlinuz-*' -printf '%f\n' \
    | sed 's/^vmlinuz-//' | sort -V
)

if [[ ${#VERSIONS[@]} -eq 0 ]]; then
  echo "There are no installed kernel versions in $boot_dir"
  exit 1
fi

echo 'Installed versions found:'
echo
for version in "${VERSIONS[@]}"; do
  echo "$version"
done

echo

latest_vers="${VERSIONS[-1]}"

echo 'The current latest version is:'
echo "$latest_vers"
echo

if [[ "$curr_vers" == "$latest_vers" ]]; then
  echo 'The currently running version is the latest'
  echo 'So nothing will be deleted'
else
  echo 'Important Message'
  echo 'The current running version is not the latest but will be saved'
fi

remove_vers=()
for version in "${VERSIONS[@]}"; do
  if [[ "$version" == "$latest_vers" ]]; then
    continue
  fi

  if [[ "$version" == "$curr_vers" ]]; then
    echo "Protecting current running version: $version"
    continue
  fi

  remove_vers+=("$version")
done

if [[ ${#remove_vers[@]} -eq 0 ]]; then
  echo 'No files to be removed'
  exit 0
fi

echo 'Files queued for removal:'
for file in "${remove_vers[@]}"; do
  echo "$file"
done

echo

echo '============'
echo "Now let's start a test"
echo '============'
echo
echo 'Nothing will be deleted'
echo

read -rp "Do you want to start the deletion process (yes/no)? " confirm
if [[ "${confirm,,}" == "yes" ]]; then
  echo 'Starting cleanup process!!!'
else
  echo
  echo 'Stopping cleanup process and exiting program'
  exit 0
fi

for version in "${remove_vers[@]}"; do
  echo "Removing file version: $version"

  rm -f \
    "$boot_dir/vmlinuz-$version" \
    "$boot_dir/initramfs-$version.img" \
    "$boot_dir/initramfs-$version-kdump.img" \
    "$boot_dir/System.map-$version" \
    "$boot_dir/config-$version"

  if [[ $? -eq 0 ]]; then
    echo '============'
    echo 'Cleanup process is complete'
    echo '============'
  else
    echo "There was an issue deleting: $version"
  fi
done

echo '============'
echo 'Finished'
echo '============'
echo
echo "Saving latest version:"
echo "$latest_vers"
echo
echo "Current running version is:"
echo "$curr_vers"
