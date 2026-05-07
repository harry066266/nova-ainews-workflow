---
name: nova-ship
description: Pre-deployment validation for Next.js monorepo projects. Runs comprehensive checks including full build, performance analysis, security scanning, and generates deployment report. Blocks deployment if critical issues found. Use this skill when the user mentions "deploy", "ship", "release", "pre-deployment check", or before deploying to production/staging. Also trigger when preparing for a release or when the user wants to ensure production readiness.
---

# Nova Ship - Pre-Deployment Validation

Performs comprehensive pre-deployment validation, including full build, performance checks, security scanning, and deployment readiness assessment. **Blocks deployment if critical issues are found.**

## When to use this skill

- User explicitly asks to prepare for deployment, ship, or release
- Before deploying to production or staging environments
- Before creating a release branch
- When the user wants to verify production readiness
- As part of CI/CD pipeline validation
- Before tagging a release version

## What this skill checks

This is the most comprehensive validation skill, combining all checks from other skills plus deployment-specific validations:

### 1. Environment Validation
Verify the environment is correctly set up using the same checks as `/nova-setup`:
- Node.js version
- pnpm version
- Git submodules
- Dependencies installed
- Turborepo available

### 2. Code Quality
- Linting
- TypeScript type checking
- Dependency integrity

### 3. Full Build
Build all apps in the monorepo for production:

```bash
pnpm turbo build
```

**Why this matters**: Development mode may hide build-time errors. Production builds:
- Enable optimizations (minification, tree-shaking)
- Generate static assets
- Validate import paths
- Check for build-time errors

**Expected output**: All apps build successfully without errors.

**Common build failures**:
- Missing environment variables
- Import errors (wrong paths, missing exports)
- Type errors not caught by check-types
- Asset loading failures
- Memory issues (OOM during build)

### 4. Build Output Validation
Verify build artifacts are generated correctly:

```bash
# Check that .next directories exist for each built app
ls -la apps/web/news/.next/
ls -la apps/h5/news/.next/
ls -la apps/nextWeb/news/.next/
```

**Check for**:
- `.next/` directory exists
- Static files generated
- Build manifest present
- No error logs in build output

### 5. Bundle Size Analysis
Analyze bundle sizes to catch performance regressions:

**How to check**:
```bash
# Build first, then use app-specific analyze support when available
pnpm turbo build
pnpm --dir apps/nextWeb/news analyze
```

**Thresholds** (warn if exceeded):
- First Load JS: > 200 KB (critical for performance)
- Total bundle size: > 1 MB
- Individual chunks: > 100 KB

**Report format**:
```
Bundle Size Analysis:
  apps/web:
    First Load JS: 185 KB ✓
    Total Size: 850 KB ✓
  
  apps/h5:
    First Load JS: 220 KB ⚠ (exceeds 200 KB threshold)
    Total Size: 920 KB ✓
```

### 6. Security Scanning
Run security checks by reviewing changed code and dependency risk directly:
- Dependency vulnerabilities (npm audit)
- Code security issues
- Authentication/authorization checks
- Input validation
- XSS/CSRF protection

**Critical security issues block deployment.**

### 7. Performance Checks
Validate performance-critical patterns:

**Check for**:
- Proper image optimization (next/image usage)
- Font optimization (next/font usage)
- Code splitting (dynamic imports where appropriate)
- Caching strategies
- No blocking scripts

**Run Lighthouse CI** only if the repository already provides it. If not configured, skip it and report that the check is unavailable in this workspace.

**Thresholds** (warn if below):
- Performance: < 90
- Accessibility: < 90
- Best Practices: < 90
- SEO: < 90

### 8. Environment Variables Check
Verify required environment variables are documented:

**Check for**:
- `.env.example` or `.env.template` exists
- All required env vars are documented
- No hardcoded secrets in code

**From turbo.json, required env vars**:
```
BUILD_ENV
NEXT_PUBLIC_BASE_URL
NEXT_PUBLIC_ENV
NEXT_PUBLIC_BASE_ASSET_PREFIX
[... all vars from globalEnv in turbo.json ...]
```

**How to check**:
```bash
# Find all process.env usage
rg -n "process\\.env" apps/ turbo.json
```

Compare against documented env vars.

### 9. Git Status Check
Verify git state is clean and ready for deployment:

**Check for**:
- No uncommitted changes (unless explicitly allowed)
- Current branch is up-to-date with remote
- No merge conflicts
- All submodules are at correct commits

```bash
git status --porcelain
git submodule status
```

**If uncommitted changes exist**: Block deployment and report what's uncommitted.

### 10. Deployment Checklist
Verify deployment prerequisites:

**Checklist**:
- [ ] All tests pass (if test suite exists)
- [ ] Build succeeds for all apps
- [ ] No critical security vulnerabilities
- [ ] Bundle sizes within acceptable range
- [ ] Environment variables documented
- [ ] Git state is clean
- [ ] Changelog updated (if applicable)
- [ ] Version bumped (if applicable)

## Execution Flow

Run checks in this order (stop at first critical failure):

1. **Environment validation** - Must pass before continuing
2. **Code quality** - Must pass before building
3. **Full build** - Must succeed before deployment
4. **Build output validation** - Verify artifacts exist
5. **Bundle size analysis** - Warn if thresholds exceeded
6. **Security scanning** - Block if critical issues found
7. **Performance checks** - Warn if below thresholds
8. **Environment variables check** - Warn if undocumented
9. **Git status check** - Block if uncommitted changes
10. **Generate deployment report** - Summary of all checks

## Blocking vs Warning

**Block deployment** (exit with error) if:
- Build fails
- Critical security vulnerabilities found
- Uncommitted changes in git (unless --allow-dirty flag)
- Missing required environment variables
- Type errors or lint errors

**Warn but allow** (show warning, continue) if:
- Bundle size exceeds threshold (performance regression)
- Performance score below threshold
- Non-critical security issues
- Missing documentation

## Output Format

Generate a comprehensive deployment report:

```
Pre-Deployment Validation Report
================================================
Generated: 2026-05-07 10:30:00 UTC
Branch: master
Commit: 45d44d91d

Environment: ✓ PASS
  ✓ Node.js v20.20.2
  ✓ pnpm 9.0.0
  ✓ Git submodules initialized
  ✓ Dependencies installed

Code Quality: ✓ PASS
  ✓ Linting passed
  ✓ TypeScript type checking passed
  ✓ Dependency integrity verified

Build: ✓ PASS
  ✓ apps/web/news built successfully (23.4s)
  ✓ apps/h5/news built successfully (18.2s)
  ✓ apps/nextWeb/news built successfully (21.7s)

Build Output: ✓ PASS
  ✓ All .next directories generated
  ✓ Static assets present
  ✓ Build manifests valid

Bundle Size: ⚠ WARNINGS (1)
  apps/web/news:
    First Load JS: 185 KB ✓
    Total Size: 850 KB ✓
  
  apps/h5/news:
    First Load JS: 220 KB ⚠ EXCEEDS THRESHOLD (200 KB)
    Total Size: 920 KB ✓
    
  apps/nextWeb/news:
    First Load JS: 195 KB ✓
    Total Size: 780 KB ✓

Security: ✓ PASS
  ✓ No critical vulnerabilities
  ✓ No high-severity issues
  ℹ 2 moderate vulnerabilities (non-blocking)

Performance: ⚠ WARNINGS (1)
  apps/web:
    Performance: 92 ✓
    Accessibility: 95 ✓
    Best Practices: 88 ⚠ BELOW THRESHOLD (90)
    SEO: 94 ✓

Environment Variables: ✓ PASS
  ✓ All required variables documented
  ✓ No hardcoded secrets detected

Git Status: ✓ PASS
  ✓ No uncommitted changes
  ✓ Branch up-to-date with remote
  ✓ Submodules at correct commits

Deployment Checklist: ✓ READY
  ✓ All tests pass
  ✓ Build succeeds
  ✓ No critical security issues
  ⚠ Bundle size warning (non-blocking)
  ✓ Environment variables documented
  ✓ Git state clean

Overall Status: ✓ READY TO DEPLOY

Warnings (2):
  1. apps/h5 bundle size exceeds 200 KB threshold
     Impact: May affect mobile performance
     Recommendation: Review and optimize bundle
  
  2. apps/web Best Practices score below 90
     Impact: May affect user experience
     Recommendation: Review Lighthouse report

Next Steps:
  1. Review warnings above (optional)
  2. Deploy to staging for final validation
  3. Deploy to production

Deployment command:
  # Add your deployment command here
  # e.g., pnpm deploy:production
```

If deployment is blocked:

```
Pre-Deployment Validation Report
================================================
Generated: 2026-05-07 10:30:00 UTC
Branch: master
Commit: 45d44d91d

[... checks as above ...]

Build: ✗ FAILED
  ✓ apps/web built successfully (23.4s)
  ✗ apps/h5 build failed
    Error: Type error: Property 'title' does not exist on type 'NewsItem'
    File: apps/h5/src/components/NewsCard.tsx:45
  ⊘ apps/nextWeb build skipped (previous failure)
  ⊘ apps/shared build skipped (previous failure)

Overall Status: ✗ DEPLOYMENT BLOCKED

Critical Issues (1):
  1. Build failure in apps/h5
     apps/h5/src/components/NewsCard.tsx:45
     Type error: Property 'title' does not exist on type 'NewsItem'

Required Actions:
  1. Fix build errors in apps/h5
  2. Re-run `/nova-ship` to verify fixes
  3. Do not deploy until all checks pass

DEPLOYMENT BLOCKED - Fix critical issues before deploying.
```

## Auto-fix Behavior

This skill should **NOT auto-fix issues** because we're at the deployment stage. Any changes at this point should be deliberate and reviewed.

**Report all issues and block deployment if critical.**

The user should:
1. Review the report
2. Fix issues manually or with other skills
3. Re-run `/nova-ship` to verify

## Deployment Report Artifact

Save the deployment report to a file for record-keeping:

```bash
# Save report to file
cat > deployment-report-$(date +%Y%m%d-%H%M%S).md << 'EOF'
[... report content ...]
EOF
```

This creates a timestamped report file that can be:
- Committed to git
- Attached to release notes
- Shared with team
- Used for audit trail

## Edge Cases

**Case 1: Staging vs Production**
If deploying to staging, some checks can be relaxed:
- Bundle size warnings can be ignored
- Performance thresholds can be lower
- Uncommitted changes might be allowed (with --allow-dirty flag)

Ask user: "Are you deploying to staging or production?"

**Case 2: Hotfix deployment**
For urgent hotfixes, some checks might be skipped:
- Bundle size analysis
- Performance checks
- Changelog updates

But **never skip**:
- Build validation
- Security scanning
- Git status check

**Case 3: Partial deployment**
If deploying only one app (e.g., only web):
```bash
pnpm turbo build --filter=web
```

Focus checks on that specific app.

**Case 4: Build cache issues**
If build seems stale or cached:
```bash
pnpm turbo build --force
```

**Case 5: Memory issues during build**
If build runs out of memory:
```bash
NODE_OPTIONS="--max-old-space-size=8192" pnpm turbo build
```

## Integration with CI/CD

This skill can be integrated into CI/CD pipelines:

**GitLab CI example**:
```yaml
deploy:
  stage: deploy
  script:
    - claude /nova-ship
    - if [ $? -eq 0 ]; then
        echo "Deployment checks passed"
        # Run deployment
      else
        echo "Deployment checks failed"
        exit 1
      fi
```

**GitHub Actions example**:
```yaml
- name: Pre-deployment validation
  run: claude /nova-ship
  
- name: Deploy
  if: success()
  run: npm run deploy
```

## Performance Optimization

For faster validation in CI/CD:

1. **Cache dependencies**:
   ```yaml
   cache:
     paths:
       - node_modules/
       - .next/cache/
   ```

2. **Parallel builds**:
   ```bash
   pnpm turbo build --concurrency=10
   ```

3. **Skip optional checks** (with flag):
   ```bash
   # Skip performance checks for faster validation
   /nova-ship --skip-performance
   ```

## Related Skills

- `/nova-setup` - Initial environment setup
- `/nova-dev` - Quick pre-development checks
- `/nova-review` - Comprehensive code review

## Rollback Plan

If deployment fails after passing validation:

1. **Check deployment logs** for runtime errors
2. **Rollback to previous version**:
   ```bash
   git revert HEAD
   pnpm turbo build
   # Deploy previous version
   ```
3. **Investigate what validation missed**
4. **Update validation checks** to catch similar issues

## Success Criteria

Deployment is ready when:
- ✓ All builds succeed
- ✓ No critical security issues
- ✓ Git state is clean
- ✓ All required checks pass
- ⚠ Warnings are reviewed and accepted

**Remember**: This skill is the last line of defense before production. When in doubt, block deployment and investigate.
