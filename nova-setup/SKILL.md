---
name: nova-setup
description: Validates Next.js monorepo project initialization and environment setup. Use this skill when the user mentions "setup", "initialize", "check environment", "verify installation", or when starting work on the project for the first time. Also trigger when encountering dependency errors, submodule issues, or version mismatches.
---

# Nova Setup - Project Initialization Checker

Validates that the Next.js monorepo project environment is correctly configured and ready for development.

**IMPORTANT**: This skill requires Bash tool access to execute validation commands. You must directly run commands like `node --version`, `pnpm --version`, `git submodule status`, etc. Do NOT just suggest commands to the user - execute them yourself using the Bash tool.

## When to use this skill

- User explicitly asks to check setup, verify environment, or validate installation
- Starting work on the project for the first time in a session
- Encountering errors related to missing dependencies, wrong versions, or submodule issues
- After cloning the repository
- When switching between branches that might have different dependency requirements

## What this skill checks

### 1. Package Manager (pnpm)
Check that pnpm is installed and matches the required version.

**Required version**: `9.0.0` (specified in package.json `packageManager` field)

**How to check**:
```bash
pnpm --version
```

**Expected output**: `9.0.0`

**If wrong version**: Report the current version and required version. Suggest:
```bash
npm install -g pnpm@9.0.0
```

**If not installed**: Suggest:
```bash
npm install -g pnpm@9.0.0
```

### 2. Node.js Version
Check that Node.js meets the minimum version requirement.

**Required version**: `>=18` (specified in package.json `engines` field)

**How to check**:
```bash
node --version
```

**Expected output**: v18.x.x or higher (e.g., v20.20.2)

**If wrong version**: Report the current version and required version. Suggest using nvm:
```bash
nvm install 18
nvm use 18
```

### 3. Git Submodules
This project uses git submodules for `business/` and `packages/` directories. These must be initialized and up-to-date.

**How to check**:
```bash
git submodule status
```

**Expected output**:
- `-` prefix means uninitialized and should be treated as a setup failure
- `+` prefix means the checked out submodule commit differs from the superproject reference; in local development this is often a warning, not an automatic failure
- no prefix means aligned with the superproject reference

**If not initialized**:
```bash
git submodule update --init --recursive
```

**If out of date** (showing `+` prefix):
```bash
git submodule update --recursive
```

When `+` appears, report it as:
- **Warning** if the user may intentionally be working on a different submodule commit locally
- **Failure** only if the goal is strict release parity with the superproject

### 4. Turborepo Installation
Check that turbo CLI is available (either globally or via pnpm).

**How to check**:
```bash
pnpm turbo --version
```

**Expected output**: Version number (e.g., 2.4.2)

**If not available**: This usually means dependencies aren't installed yet. Proceed to dependency check.

### 5. Dependencies Installation
Check that node_modules exists and dependencies are installed.

**How to check**:
```bash
ls -la node_modules | head -5
```

**If node_modules doesn't exist or is empty**:
```bash
pnpm install
```

**Important**: After running `pnpm install`, the `prepare` script will automatically run, which:
- Installs husky hooks
- Sets up submodule hooks via `bash/setup-submodule-hooks.js`

### 6. Husky Git Hooks
Check that husky hooks are installed.

**How to check**:
```bash
ls -la .husky/
```

**Expected**: Should see hook files like `pre-commit`

**If missing**: Run:
```bash
pnpm prepare
```

## Execution Flow

**IMPORTANT**: Execute these checks directly using the Bash tool. Run the actual commands (`node --version`, `pnpm --version`, `git submodule status`, etc.) and report the results.

Run checks in this order (stop at first failure and fix before continuing):

1. **Node.js version** - Run: `node --version`
2. **pnpm version** - Run: `pnpm --version`
3. **Git submodules** - Run: `git submodule status`
4. **Dependencies** - Run: `ls -la node_modules | head -5`
5. **Turborepo** - Run: `pnpm turbo --version`
6. **Husky hooks** - Run: `ls -la .husky/`

**Example execution**:
```bash
# Step 1: Check Node.js
node --version

# Step 2: Check pnpm
pnpm --version

# Step 3: Check submodules
git submodule status

# Step 4: Check dependencies
ls -la node_modules | head -5

# Step 5: Check turbo
pnpm turbo --version

# Step 6: Check husky
ls -la .husky/
```

## Output Format

Generate a checklist report:

```
Project Setup Validation
================================

✓ Node.js v20.20.2 (required: >=18)
✓ pnpm 9.0.0 (required: 9.0.0)
✓ Git submodules initialized (2/2)
  - business/
  - packages/
✓ Dependencies installed
✓ Turborepo 2.4.2
✓ Husky hooks configured

All checks passed! Environment is ready for development.

Next steps:
- Run `pnpm dev` to start development server
- Run `pnpm lint` to check code quality
- Run `pnpm build` to verify build works
```

If any check fails, show ✗ instead of ✓ and include the fix command:

```
✗ pnpm 8.15.0 (required: 9.0.0)
  Fix: npm install -g pnpm@9.0.0
```

## Auto-fix behavior

This skill should **report issues and suggest fixes**, but **not automatically execute fixes** unless the user explicitly requests it. The reason is that version changes and dependency installations can take time and the user may want to review before proceeding.

After reporting issues, ask: "Would you like me to run these fixes automatically?"

## Edge Cases

**Case 1: Submodule commit mismatch**
If `git submodule status` shows `+` prefix (submodule has different commit than expected), this means the submodule is ahead or behind. Treat this as a warning by default in local development, and suggest:
```bash
git submodule update --recursive
```

**Case 2: pnpm lockfile out of sync**
If you see warnings about lockfile during `pnpm install`, suggest:
```bash
pnpm install --frozen-lockfile=false
```

**Case 3: Node version managed by nvm**
If `.nvmrc` file exists (check for it), mention that the user can run:
```bash
nvm use
```

**Case 4: Workspace dependency errors**
If you see errors like "workspace:* not found", this usually means submodules aren't initialized. Prioritize fixing submodules first.

## Why these checks matter

- **pnpm version**: Different pnpm versions can generate incompatible lockfiles, causing "phantom" dependency issues
- **Node version**: Older Node versions may not support features used by Next.js 15 or other dependencies
- **Git submodules**: The `business/` and `packages/` directories contain shared code. Without them, workspace dependencies fail
- **Turborepo**: Required for running monorepo tasks like `pnpm build` or `pnpm lint`
- **Husky hooks**: Ensures code quality checks run before commits (linting, formatting)

## Related Skills

After setup is validated, users typically want to:
- `/nova-dev` - Run pre-development checks (lint, types)
- `/nova-review` - Review code quality
- `/nova-ship` - Prepare for deployment
