# Husky + Prettier Setup Script

Interactive setup for **Husky** and **Prettier** with pre-commit formatting. **Supports npm, yarn, and pnpm!**

## 🚀 Usage

1. **Download the script** to your project folder:
   ```bash
   curl -O https://raw.githubusercontent.com/your-repo/husky-prettier-setup-script/main/setup-husky-prettier.sh
   ```

2. **Make it executable and run**:
   ```bash
   chmod +x setup-husky-prettier.sh
   ./setup-husky-prettier.sh
   ```

3. **Choose your package manager** when prompted:
   - The script will detect existing lock files (package-lock.json, yarn.lock, pnpm-lock.yaml)
   - Or ask you to choose: npm, yarn, or pnpm

4. **Done!** Your project now has:
   - Prettier formatting on every commit
   - Consistent code style across your team
   - Works with your preferred package manager

## What It Sets Up

- **Husky** - Git hooks
- **Prettier** - Code formatter  
- **lint-staged** - Format only changed files
- **Pre-commit hook** - Auto-format before commits

## Package Manager Support

- **npm** - Uses `npm install`, `npx husky`
- **yarn** - Uses `yarn add`, `yarn husky` 
- **pnpm** - Uses `pnpm add`, `pnpm exec husky`

## Requirements

- Node.js & your preferred package manager (npm/yarn/pnpm)
- Git repository

That's it! Download, run, choose your package manager, and get automatic code formatting. ✨
