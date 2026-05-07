---
name: nova-dev
description: Pre-development validation for Next.js monorepo projects. Runs linting, TypeScript type checking, and dependency integrity checks before starting development work. Use this skill when the user mentions "check before dev", "pre-dev validation", "ready to code", or when about to start implementing features. Also trigger when encountering lint errors, type errors, or dependency issues during development.
---

# Nova Dev - Pre-Development Validation

Validates code quality, type safety, and dependency integrity before starting development work.

## When to use this skill

- User explicitly asks to check code quality, run pre-dev checks, or validate before coding
- About to start implementing a new feature or fixing a bug
- After pulling latest changes from git (to ensure the codebase is healthy)
- When encountering lint errors, type errors, or dependency warnings during development
- Before creating a pull request (though `/nova-review` is more comprehensive for that)

## What this skill checks

### 1. Dependency Integrity
Verify that installed dependencies match the lockfile and no packages are missing.

**Why this matters**: Mismatched dependencies can cause runtime errors that are hard to debug. The `pnpm-lock.yaml` is the source of truth for exact versions.

**Preferred check order**:
1. Confirm `node_modules` exists and workspace links are present
2. Use `pnpm install --frozen-lockfile` only when the user explicitly wants a strict reinstall-style verification, or when dependencies are clearly missing/corrupted

**How to check**:
```bash
ls -la node_modules
```

**Strict verification**:
```bash
pnpm install --frozen-lockfile
```

**Expected output**:
- For the lightweight check: `node_modules` exists and expected workspace packages are linked
- For strict verification: completes without lockfile or registry errors

**If strict verification fails**:
- Error about lockfile being out of sync → someone modified `package.json` without updating the lockfile
- Missing packages → `node_modules` is incomplete or corrupted
- Registry/network failure → environment cannot reach the configured package registry, so the result is inconclusive as a dependency-health signal

**Fix**:
```bash
# If lockfile is out of sync (only do this if intentional)
pnpm install

# If node_modules is corrupted
rm -rf node_modules
pnpm install
```

### 2. Linting
Run ESLint across the monorepo to catch code quality issues, unused variables, and style violations.

**Why this matters**: Lint errors will block CI/CD and pre-commit hooks. Catching them early saves time.

**How to check**:
```bash
pnpm lint
```

This runs `turbo lint` which executes linting for all workspace packages in parallel.

**Expected output**: 
```
✓ lint completed successfully
```

**If it fails**: ESLint will report errors with file paths and line numbers. Common issues:
- Unused variables or imports
- Missing dependencies in useEffect
- Console.log statements (often disallowed in production code)
- Formatting issues (though Prettier should handle most of these)

**Auto-fix**: Only run a package-level fix command when the target package actually supports it. Do not assume `pnpm lint --fix` works at the monorepo root.

**Report format**: When reporting lint errors to the user, group by severity:
```
Lint Issues Found:
==================

Errors (must fix):
  - apps/web/src/components/Header.tsx:23 - 'userId' is defined but never used
  - apps/h5/src/pages/news.tsx:45 - React Hook useEffect has a missing dependency

Warnings (should fix):
  - apps/nextWeb/src/utils/format.ts:12 - Unexpected console statement
```

### 3. TypeScript Type Checking
Run TypeScript compiler in check mode to catch type errors without emitting files.

**Why this matters**: Type errors indicate potential runtime bugs. TypeScript's type system catches many classes of errors at compile time.

**How to check**:
```bash
pnpm turbo check-types
```

This runs the `check-types` task defined in `turbo.json`, which executes `tsc --noEmit` for each package.

**Expected output**:
```
✓ check-types completed successfully
```

**If it fails**: TypeScript will report errors with file paths, line numbers, and type mismatches. Common issues:
- Type mismatches (assigning wrong type to variable)
- Missing properties on objects
- Incorrect function signatures
- Implicit 'any' types (when strict mode is enabled)

**Report format**: When reporting type errors, include the error code and message:
```
Type Errors Found:
==================

apps/web/src/components/NewsCard.tsx:34:5
  Type 'string | undefined' is not assignable to type 'string'.
  Type 'undefined' is not assignable to type 'string'. (TS2322)

packages/ui/src/Button.tsx:12:18
  Property 'onClick' is missing in type '{ children: string; }' but required in type 'ButtonProps'. (TS2741)
```

### 4. Build Verification (Optional)
Optionally run a quick build check to ensure the code compiles successfully.

**When to run**: Only if the user explicitly asks for it, or if you suspect build issues. This is slower than type checking alone.

**How to check**:
```bash
pnpm turbo build --filter=@ainvest-nova/web-news-page
```

This builds the `@ainvest-nova/web-news-page` app as a smoke test. Full build is done in `/nova-ship`.

## Execution Flow

**IMPORTANT**: Execute these commands directly using the Bash tool. Do not bounce this work into unrelated setup, review, or deployment workflows.

Run checks in this order (continue even if earlier checks fail, to give complete picture):

1. **Dependency presence** - Run: `ls -la node_modules`
2. **Linting** - Run: `pnpm lint`
3. **Type checking** - Run: `pnpm turbo check-types`
4. **Strict dependency verification** (optional) - Only if user explicitly wants reinstall-level validation: `pnpm install --frozen-lockfile`
5. **Build verification** (optional) - Only if user requests: `pnpm turbo build --filter=@ainvest-nova/web-news-page`

Run all checks even if some fail, so the user gets a complete picture of all issues at once.

**Example execution**:
```bash
# Step 1: Check dependency presence
ls -la node_modules

# Step 2: Run linting
pnpm lint

# Step 3: Check types
pnpm turbo check-types
```

## Output Format

Generate a validation report:

```
Pre-Development Validation
==========================================

✓ Dependencies present
✓ Linting passed (0 errors, 0 warnings)
✓ TypeScript type checking passed
✓ Build verification passed (web app)

All checks passed! Ready to start development.

Tip: Run `pnpm dev` to start the development server.
```

If checks fail:

```
Pre-Development Validation
==========================================

✓ Dependencies present
✗ Linting failed (3 errors, 2 warnings)
✗ TypeScript type checking failed (5 errors)
⊘ Strict dependency verification skipped
⊘ Build verification skipped (type errors present)

Issues found:

Lint Errors (3):
  1. apps/web/src/components/Header.tsx:23
     'userId' is defined but never used (no-unused-vars)
  
  2. apps/h5/src/pages/news.tsx:45
     React Hook useEffect has a missing dependency: 'fetchNews' (react-hooks/exhaustive-deps)
  
  3. apps/nextWeb/src/utils/format.ts:12
     Unexpected console statement (no-console)

Lint Warnings (2):
  1. apps/web/src/pages/index.tsx:67
     Fast refresh only works when a file only exports components (react-refresh/only-export-components)
  
  2. packages/ui/src/Button.tsx:8
     Component definition is missing display name (react/display-name)

Type Errors (5):
  1. apps/web/src/components/NewsCard.tsx:34:5
     Type 'string | undefined' is not assignable to type 'string' (TS2322)
  
  2. packages/ui/src/Button.tsx:12:18
     Property 'onClick' is missing in type '{ children: string; }' (TS2741)
  
  [... remaining errors ...]

Recommended actions:
  1. Auto-fix only package-scoped lint issues when a safe fix command exists for the affected package
  2. Review and fix type errors manually
  3. Re-run `/nova-dev` to verify fixes
```

## Auto-fix Behavior

This skill should **attempt auto-fixes for safe, mechanical issues**:

1. **Lint errors**: Auto-fix only if the affected workspace exposes a safe package-level fix path; otherwise report the errors and edit only the clear mechanical cases
2. **Type errors**: Report only, do not auto-fix (requires human judgment)
3. **Dependency issues**: Report only, do not auto-fix (could break things)
4. **Registry/network failures during strict verification**: Report as environment limitations, not as proof that dependencies are broken

After auto-fixing lint issues, re-run the checks to show updated status.

**Workflow**:
```
1. Run dependency presence, lint, and type checks
2. If lint errors found and a safe package-level fix path exists → run that fix command
3. Re-run lint check
4. Run strict dependency verification only when explicitly needed
5. Report final status
```

## Edge Cases

**Case 1: Turbo cache issues**
If you see stale results or "cached" output that doesn't match reality:
```bash
pnpm turbo lint --force
pnpm turbo check-types --force
```

**Case 2: Workspace dependency errors**
If you see errors like "Cannot find module '@ainvest-nova/ui'":
- This usually means workspace packages aren't built
- Run `pnpm turbo build` to build all packages
- Or check that git submodules are initialized (see `/nova-setup`)

**Case 3: ESLint config not found**
If ESLint complains about missing config:
- Check that `@ainvest-nova/eslint-config` package exists in `packages/`
- This is a workspace dependency, might be in a git submodule
- Run `/nova-setup` to verify submodules

**Case 4: Memory issues during type checking**
If TypeScript runs out of memory:
```bash
NODE_OPTIONS="--max-old-space-size=4096" pnpm turbo check-types
```

## Performance Optimization

For large monorepos, these checks can be slow. Optimize by:

1. **Scope to changed files**: If user is working on specific app, check only that app:
   ```bash
   pnpm turbo lint --filter=web
   pnpm turbo check-types --filter=web
   ```

2. **Parallel execution**: Turbo runs tasks in parallel by default, but you can increase concurrency:
   ```bash
   pnpm turbo lint --concurrency=10
   ```

3. **Skip cache**: If you suspect cache issues, force fresh run:
   ```bash
   pnpm turbo lint --force
   ```

## Integration with Git Hooks

This project uses Husky for git hooks. The pre-commit hook likely runs similar checks automatically. If the user is about to commit, mention:

```
Note: These checks will also run automatically on git commit via Husky hooks.
If you want to skip hooks (not recommended), use `git commit --no-verify`.
```

## Related Skills

- `/nova-setup` - Run this first if environment isn't set up
- `/nova-review` - More comprehensive code review including security and best practices
- `/nova-ship` - Full pre-deployment validation including build and tests
