#!/usr/bin/env bash

install_linux_base_deps() {
  sudo apt-get update
  sudo apt-get install -y curl python3 python3-pip ca-certificates git
}

install_playwright_linux_deps() {
  npx playwright install-deps
}