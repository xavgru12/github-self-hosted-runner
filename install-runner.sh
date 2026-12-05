#!/bin/bash

SCRIPT_DIRECTORY="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"
source "$SCRIPT_DIRECTORY/define"

RUNNER_DIRECTORY="$CURRENT_DIRECTORY/actions-runner"

# Skip if the runner is already installed
if [[ -f "$RUNNER_DIRECTORY/run.sh" ]]; then
  echo "✅ Runner already installed at $RUNNER_DIRECTORY"
  exit 0
fi

# Map local architecture to the runner package architecture
case "$(uname -m)" in
  x86_64|amd64) ARCH="x64" ;;
  aarch64|arm64) ARCH="arm64" ;;
  armv7l|armv6l) ARCH="arm" ;;
  *)
    echo "❌ Unsupported architecture: $(uname -m)"
    exit 1
    ;;
esac

echo "⬇️  Fetching download URL for linux $ARCH runner ..."
DOWNLOAD_URL=$(curl -sL \
  -H "Authorization: Bearer $TOKEN" \
  "$REPOSITORY_API_URL/actions/runners/downloads" \
  | jq -r ".[] | select(.os==\"linux\" and .architecture==\"$ARCH\") | .download_url")

if [[ -z "$DOWNLOAD_URL" || "$DOWNLOAD_URL" == "null" ]]; then
  echo "❌ Failed to get download URL. Check your token and repository URL."
  exit 1
fi

mkdir -p "$RUNNER_DIRECTORY"

echo "⬇️  Downloading runner tarball ..."
curl -sL -o "$RUNNER_DIRECTORY/runner.tar.gz" "$DOWNLOAD_URL"

echo "📦 Extracting runner to $RUNNER_DIRECTORY ..."
tar xzf "$RUNNER_DIRECTORY/runner.tar.gz" -C "$RUNNER_DIRECTORY"
rm "$RUNNER_DIRECTORY/runner.tar.gz"

echo "✅ Runner installed at $RUNNER_DIRECTORY"
