#!/bin/bash
set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Repository URL
SERVER_REPO="https://github.com/indifferentbroccoli/hytale-server-docker.git"
SERVER_DIR="hytale-server-docker"

echo -e "${BLUE}================================${NC}"
echo -e "${BLUE}Hytale Mod Harness Setup${NC}"
echo -e "${BLUE}================================${NC}"
echo ""

# Check if server directory exists
if [ -d "$SERVER_DIR" ]; then
    echo -e "${GREEN}✓${NC} Server docker directory already exists"

    # Check if it's a git repository
    if [ -d "$SERVER_DIR/.git" ]; then
        echo -e "${YELLOW}→${NC} Checking for updates..."
        cd "$SERVER_DIR"
        git fetch

        LOCAL=$(git rev-parse @)
        REMOTE=$(git rev-parse @{u})

        if [ "$LOCAL" = "$REMOTE" ]; then
            echo -e "${GREEN}✓${NC} Server docker is up to date"
        else
            echo -e "${YELLOW}→${NC} Updates available. Pulling latest changes..."
            git pull
            echo -e "${GREEN}✓${NC} Server docker updated"
        fi
        cd ..
    fi
else
    echo -e "${YELLOW}→${NC} Cloning server docker repository..."
    git clone "$SERVER_REPO" "$SERVER_DIR"
    echo -e "${GREEN}✓${NC} Server docker cloned successfully"
fi

echo ""

# Check if .env exists
if [ ! -f "$SERVER_DIR/.env" ]; then
    if [ -f "$SERVER_DIR/.env.example" ]; then
        echo -e "${YELLOW}→${NC} Creating .env from .env.example..."
        cp "$SERVER_DIR/.env.example" "$SERVER_DIR/.env"
        echo -e "${GREEN}✓${NC} Created .env file"
        echo -e "${YELLOW}!${NC} Please edit ${SERVER_DIR}/.env to configure your server"
    fi
else
    echo -e "${GREEN}✓${NC} .env file exists"
fi

echo ""

# Check if mod-project directory exists
if [ ! -d "mod-project" ]; then
    echo -e "${YELLOW}→${NC} Creating mod-project directory..."
    mkdir -p mod-project
    echo -e "${GREEN}✓${NC} Created mod-project directory"
else
    echo -e "${GREEN}✓${NC} mod-project directory exists"
fi

echo ""
echo -e "${BLUE}================================${NC}"
echo -e "${GREEN}✓ Setup complete!${NC}"
echo -e "${BLUE}================================${NC}"
echo ""
echo "Next steps:"
echo "1. Edit ${SERVER_DIR}/.env to configure your server"
echo "2. Start the server: cd ${SERVER_DIR} && docker-compose up -d"
echo "3. Develop mods in the mod-project/ directory"
echo "4. Link/copy mods to ${SERVER_DIR}/server-files/mods/"
echo ""
