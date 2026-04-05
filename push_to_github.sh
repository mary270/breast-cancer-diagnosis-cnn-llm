#!/usr/bin/env bash
# =============================================================================
# push_to_github.sh
# Creates the repo on GitHub and pushes all project files.
#
# Usage:
#   chmod +x push_to_github.sh
#   ./push_to_github.sh
#
# You will be prompted for your GitHub Personal Access Token (PAT).
# To create one: GitHub → Settings → Developer settings →
#                Personal access tokens → Tokens (classic) → Generate new token
# Required scopes: repo (full control)
# =============================================================================

set -e

GITHUB_USER="mary270"
REPO_NAME="breast-cancer-diagnosis-cnn-llm"
REPO_DESC="End-to-end breast cancer diagnosis pipeline: DenseNet121 CNN classification on BreakHis dataset + Mistral-7B LLM medical report generation, evaluated with ROUGE and BERTScore."

echo ""
echo "=================================================="
echo "  GitHub Repo Setup — Breast Cancer Pipeline"
echo "=================================================="
echo ""
echo "Enter your GitHub Personal Access Token (PAT):"
echo "(Token is hidden — paste and press Enter)"
read -s GITHUB_TOKEN
echo ""

if [[ -z "$GITHUB_TOKEN" ]]; then
  echo "❌ No token provided. Exiting."
  exit 1
fi

# ── Step 1: Create repository via GitHub API ──────────────────────────────
echo "📡 Creating repository '${REPO_NAME}' on GitHub..."
HTTP_STATUS=$(curl -s -o /tmp/gh_create_response.json -w "%{http_code}" \
  -X POST \
  -H "Authorization: token ${GITHUB_TOKEN}" \
  -H "Accept: application/vnd.github.v3+json" \
  https://api.github.com/user/repos \
  -d "{
    \"name\": \"${REPO_NAME}\",
    \"description\": \"${REPO_DESC}\",
    \"private\": false,
    \"has_issues\": true,
    \"has_projects\": false,
    \"has_wiki\": false,
    \"auto_init\": false
  }")

if [[ "$HTTP_STATUS" == "201" ]]; then
  echo "✅ Repository created successfully."
elif [[ "$HTTP_STATUS" == "422" ]]; then
  echo "⚠️  Repository already exists — will push to existing repo."
else
  echo "❌ Failed to create repo (HTTP ${HTTP_STATUS})."
  cat /tmp/gh_create_response.json
  exit 1
fi

# ── Step 2: Initialise local git repo and push ────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

echo ""
echo "🔧 Initialising local git repository..."
git init -q
git config user.email "maryamrafaqat88@gmail.com"
git config user.name  "Maryam Rafaqat"

git add .
git commit -q -m "feat: initial commit — CNN + LLM breast cancer diagnosis pipeline

- DenseNet121 binary and multi-class classification (BreakHis dataset)
- CLAHE preprocessing, data augmentation, stratified splits
- Mistral-7B medical report generation with 4-bit quantization
- ROUGE and BERTScore evaluation
- Comprehensive README and architecture diagram"

git branch -M main

REMOTE_URL="https://${GITHUB_TOKEN}@github.com/${GITHUB_USER}/${REPO_NAME}.git"
git remote add origin "$REMOTE_URL" 2>/dev/null || git remote set-url origin "$REMOTE_URL"

echo ""
echo "🚀 Pushing to GitHub..."
git push -u origin main --force

echo ""
echo "=================================================="
echo "  ✅ Done! Your repo is live at:"
echo "  https://github.com/${GITHUB_USER}/${REPO_NAME}"
echo "=================================================="
