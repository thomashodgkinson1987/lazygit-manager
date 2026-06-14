#!/bin/bash

# Define colors for nice terminal output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

BIN_DIR="$HOME/.local/bin"
BIN_PATH="$BIN_DIR/lazygit"

# ==========================================
# FUNCTION: Install or Update Lazygit
# ==========================================
install_or_update() {
    echo -e "${BLUE}>>>${NC} Fetching the latest Lazygit version from GitHub API..."

    # Fetch the latest version number
    LATEST_VERSION=$(curl -s "https://api.github.com/repos/jesseduffield/lazygit/releases/latest" | grep -Po '"tag_name": "v\K[^"]*')

    if [ -z "$LATEST_VERSION" ]; then
        echo -e "${RED}[ERROR]${NC} Failed to fetch the latest version. Please check your internet connection."
        exit 1
    fi

    echo -e "${BLUE}>>>${NC} Latest release available: ${GREEN}v${LATEST_VERSION}${NC}"

    # Check if Lazygit is already installed
    if [ -f "$BIN_PATH" ]; then
        # Extract the version number
        LOCAL_VERSION=$($BIN_PATH -v | grep -oP '[0-9]+\.[0-9]+\.[0-9]+' | head -n 1)

        if [ -n "$LOCAL_VERSION" ]; then
            echo -e "${BLUE}>>>${NC} Currently installed version: ${YELLOW}v${LOCAL_VERSION}${NC}"

            if [ "$LOCAL_VERSION" == "$LATEST_VERSION" ]; then
                echo -e "${GREEN}[SUCCESS]${NC} Lazygit is already up to date! Nothing to do."
                exit 0
            else
                echo -e "${BLUE}>>>${NC} Versions differ. Preparing to update..."
            fi
        else
            echo -e "${YELLOW}[WARNING]${NC} Lazygit is installed but the version could not be determined. Proceeding..."
        fi
    else
        echo -e "${BLUE}>>>${NC} Lazygit is not currently installed. Proceeding with installation..."
    fi

    # Download
    echo -e "${BLUE}>>>${NC} Downloading Lazygit v${LATEST_VERSION}..."
    curl -# -Lo /tmp/lazygit.tar.gz "https://github.com/jesseduffield/lazygit/releases/latest/download/lazygit_${LATEST_VERSION}_Linux_x86_64.tar.gz"

    if [ $? -ne 0 ]; then
        echo -e "${RED}[ERROR]${NC} Download failed!"
        exit 1
    fi

    # Extract
    echo -e "${BLUE}>>>${NC} Extracting the binary..."
    tar xf /tmp/lazygit.tar.gz -C /tmp lazygit

    if [ ! -f "/tmp/lazygit" ]; then
        echo -e "${RED}[ERROR]${NC} Extraction failed! Binary not found in tarball."
        exit 1
    fi

    # Install
    echo -e "${BLUE}>>>${NC} Installing to $BIN_DIR..."
    mkdir -p "$BIN_DIR"
    install /tmp/lazygit "$BIN_DIR/"

    # Clean up
    echo -e "${BLUE}>>>${NC} Cleaning up temporary files..."
    rm /tmp/lazygit /tmp/lazygit.tar.gz

    echo -e "${GREEN}[SUCCESS]${NC} Lazygit v${LATEST_VERSION} has been successfully installed!"
}

# ==========================================
# FUNCTION: Check for Updates
# ==========================================
check_updates() {
    echo -e "${BLUE}>>>${NC} Checking for updates..."

    if [ ! -f "$BIN_PATH" ]; then
        echo -e "${YELLOW}[INFO]${NC} Lazygit is not installed. Run '$(basename "$0") install' to install it."
        exit 0
    fi

    LOCAL_VERSION=$($BIN_PATH -v | grep -oP '[0-9]+\.[0-9]+\.[0-9]+' | head -n 1)
    if [ -z "$LOCAL_VERSION" ]; then
        echo -e "${RED}[ERROR]${NC} Lazygit is installed, but couldn't determine the local version."
        exit 1
    fi

    LATEST_VERSION=$(curl -s "https://api.github.com/repos/jesseduffield/lazygit/releases/latest" | grep -Po '"tag_name": "v\K[^"]*')
    if [ -z "$LATEST_VERSION" ]; then
        echo -e "${RED}[ERROR]${NC} Failed to fetch the latest version from GitHub API."
        exit 1
    fi

    echo -e "Local version:  ${YELLOW}v${LOCAL_VERSION}${NC}"
    echo -e "Latest version: ${GREEN}v${LATEST_VERSION}${NC}"

    if [ "$LOCAL_VERSION" == "$LATEST_VERSION" ]; then
        echo -e "${GREEN}[SUCCESS]${NC} You are on the latest version!"
    else
        echo -e "${BLUE}>>>${NC} An update is available! Run '${YELLOW}$(basename "$0") update${NC}' to install it."
    fi
}

# ==========================================
# FUNCTION: Uninstall Lazygit
# ==========================================
uninstall() {
    if [ -f "$BIN_PATH" ]; then
        echo -e "${BLUE}>>>${NC} Removing Lazygit from $BIN_PATH..."
        rm "$BIN_PATH"
        echo -e "${GREEN}[SUCCESS]${NC} Lazygit has been uninstalled."
    else
        echo -e "${YELLOW}[INFO]${NC} Lazygit is not installed. Nothing to remove."
    fi
}

# ==========================================
# FUNCTION: Check Status
# ==========================================
status() {
    if [ -f "$BIN_PATH" ]; then
        LOCAL_VERSION=$($BIN_PATH -v | grep -oP '[0-9]+\.[0-9]+\.[0-9]+' | head -n 1)
        echo -e "${GREEN}Lazygit is installed.${NC} (Version: v${LOCAL_VERSION})"
        echo -e "Location: $BIN_PATH"
    else
        echo -e "${YELLOW}Lazygit is NOT installed.${NC}"
    fi
}

# ==========================================
# MAIN ROUTING LOGIC
# ==========================================
case "$1" in
    install|update)
        install_or_update
        ;;
    check)
        check_updates
        ;;
    remove|uninstall)
        uninstall
        ;;
    status|info)
        status
        ;;
    *)
        echo -e "Usage: $(basename "$0") {install|update|check|remove|uninstall|status}"
        echo ""
        echo "Commands:"
        echo "  install / update   - Downloads and installs the latest Lazygit binary"
        echo "  check              - Checks if a newer version of Lazygit is available online"
        echo "  remove / uninstall - Removes the Lazygit binary from your system"
        echo "  status / info      - Shows if Lazygit is installed and its current local version"
        exit 1
        ;;
esac
