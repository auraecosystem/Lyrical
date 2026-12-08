#!/usr/bin/env bash
set -Eeuo pipefail

# Build the ROS 2 packages already present in this repository.
# No clone step is needed: this script operates on its own checkout.

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
build_root="${LYRICAL_BUILD_ROOT:-${XDG_CACHE_HOME:-$HOME/.cache}/lyrical/ros2}"

# Source the ROS 2 underlay when the caller has not already sourced one.
if [[ -z "${AMENT_PREFIX_PATH:-}" ]]; then
  if [[ -z "${ROS_DISTRO:-}" ]]; then
    echo "ERROR: ROS_DISTRO is unset and no ROS 2 underlay is sourced." >&2
    echo "Source /opt/ros/<distro>/setup.bash, then rerun this script." >&2
    exit 2
  fi

  ros_setup="/opt/ros/${ROS_DISTRO}/setup.bash"
  if [[ ! -f "$ros_setup" ]]; then
    echo "ERROR: ROS 2 setup file not found: $ros_setup" >&2
    exit 2
  fi
  # shellcheck disable=SC1090
  source "$ros_setup"
fi

if ! command -v colcon >/dev/null 2>&1; then
  echo "ERROR: colcon is not installed or not on PATH." >&2
  exit 2
fi

packages=(
  navmap_core
  navmap_ros_interfaces
  navmap_ros
  navmap_rviz_plugin
  navmap_tools
  navmap_examples
)

package_paths=()
for package in "${packages[@]}"; do
  package_path="$repo_root/$package"
  if [[ ! -f "$package_path/package.xml" ]]; then
    echo "ERROR: expected ROS 2 package manifest not found: $package_path/package.xml" >&2
    exit 2
  fi
  package_paths+=("$package_path")
done

mkdir -p "$build_root"

colcon build \
  --base-paths "${package_paths[@]}" \
  --build-base "$build_root/build" \
  --install-base "$build_root/install" \
  --log-base "$build_root/log" \
  "$@"

printf '\nBuild completed. Source the overlay with:\n'
printf '  source "%s/install/setup.bash"\n' "$build_root"
