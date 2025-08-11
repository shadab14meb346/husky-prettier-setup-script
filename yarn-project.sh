#!/bin/bash
set -e

echo "🔧 Initializing project..."
yarn init -y

echo "📦 Installing Husky, lint-staged & Prettier..."
yarn add -D husky lint-staged prettier

echo "⚙️ Setting up Husky..."
yarn husky install
npm pkg set scripts.prepare="husky install"

echo "🪝 Creating pre-commit hook..."
mkdir -p .husky
cat <<'EOF' > .husky/pre-commit
#!/bin/sh
. "$(dirname "$0")/_/husky.sh"

yarn lint-staged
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

echo "✅ Setup complete! Husky + Prettier + lint-staged are ready."
