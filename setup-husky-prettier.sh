#!/bin/bash
set -e

# Function to detect existing package manager
detect_package_manager() {
    if [ -f "package-lock.json" ]; then
        echo "npm"
    elif [ -f "yarn.lock" ]; then
        echo "yarn"
    elif [ -f "pnpm-lock.yaml" ]; then
        echo "pnpm"
    else
        echo ""
    fi
}

# Function to prompt user for package manager
prompt_package_manager() {
    echo "📦 Which package manager do you want to use?"
    echo "1) npm"
    echo "2) yarn"
    echo "3) pnpm"
    
    while true; do
        read -p "Enter your choice (1-3): " choice
        case $choice in
            1) echo "npm"; break;;
            2) echo "yarn"; break;;
            3) echo "pnpm"; break;;
            *) echo "❌ Invalid choice. Please enter 1, 2, or 3.";;
        esac
    done
}

# Function to prompt for branch protection
prompt_branch_protection() {
    echo ""
    echo "🛡️  Do you want to prevent direct pushes to main/master branches?"
    echo "   This adds a pre-push hook that blocks pushes to protected branches."
    echo "   You'll need to use pull requests instead."
    echo ""
    read -p "Add branch protection? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "yes"
    else
        echo "no"
    fi
}

# Detect or ask for package manager
DETECTED_PM=$(detect_package_manager)
if [ -n "$DETECTED_PM" ]; then
    echo "🔍 Detected existing package manager: $DETECTED_PM"
    read -p "Use $DETECTED_PM? (y/n): " use_detected
    if [[ $use_detected =~ ^[Yy]$ ]]; then
        PACKAGE_MANAGER=$DETECTED_PM
    else
        PACKAGE_MANAGER=$(prompt_package_manager)
    fi
else
    PACKAGE_MANAGER=$(prompt_package_manager)
fi

echo "✅ Using $PACKAGE_MANAGER as package manager"

# Ask about branch protection
BRANCH_PROTECTION=$(prompt_branch_protection)

# Initialize project based on package manager
echo "🔧 Initializing project..."
case $PACKAGE_MANAGER in
    "npm")
        npm init -y
        INSTALL_CMD="npm install -D"
        RUN_CMD="npm run"
        ;;
    "yarn")
        yarn init -y
        INSTALL_CMD="yarn add -D"
        RUN_CMD="yarn"
        ;;
    "pnpm")
        pnpm init
        INSTALL_CMD="pnpm add -D"
        RUN_CMD="pnpm"
        ;;
esac

echo "📦 Installing Husky, lint-staged & Prettier..."
$INSTALL_CMD husky lint-staged prettier

echo "⚙️ Setting up Husky..."
case $PACKAGE_MANAGER in
    "npm")
        npx husky install
        npm pkg set scripts.prepare="husky install"
        ;;
    "yarn")
        yarn husky install
        npm pkg set scripts.prepare="husky install"
        ;;
    "pnpm")
        pnpm exec husky install
        npm pkg set scripts.prepare="husky install"
        ;;
esac

echo "🪝 Creating pre-commit hook..."
mkdir -p .husky
cat <<EOF > .husky/pre-commit
#!/bin/sh
. "\$(dirname "\$0")/_/husky.sh"

$RUN_CMD lint-staged
EOF
chmod +x .husky/pre-commit

echo "📋 Adding lint-staged config to package.json..."
npx json -I -f package.json -e '
  this["lint-staged"] = {
    "*.{js,jsx,ts,tsx,css,scss,md,json}": [
      "prettier --write"
    ]
  }
'

echo "📝 Creating Prettier config..."
cat <<'EOF' > .prettierrc
{
  "semi": true,
  "singleQuote": true,
  "printWidth": 100,
  "tabWidth": 2,
  "trailingComma": "all",
  "arrowParens": "always",
  "endOfLine": "lf",
  "bracketSpacing": true,
  "plugins": []
}
EOF

# Create pre-push hook for branch protection if requested
if [ "$BRANCH_PROTECTION" = "yes" ]; then
    echo "🛡️  Creating pre-push hook for branch protection..."
    cat <<EOF > .husky/pre-push
#!/bin/sh
. "\$(dirname "\$0")/_/husky.sh"

# Get the current branch name
branch=\$(git rev-parse --abbrev-ref HEAD)

# Check if trying to push to protected branches
if [ "\$branch" = "main" ] || [ "\$branch" = "master" ]; then
    echo "❌ Direct pushes to \$branch branch are not allowed!"
    echo "💡 Please create a feature branch and use a pull request instead."
    echo ""
    echo "Example:"
    echo "  git checkout -b feature/your-feature-name"
    echo "  git push origin feature/your-feature-name"
    exit 1
fi
EOF
    chmod +x .husky/pre-push
    echo "✅ Branch protection enabled for main/master branches"
fi

echo "✅ Setup complete! Husky + Prettier + lint-staged are ready."
