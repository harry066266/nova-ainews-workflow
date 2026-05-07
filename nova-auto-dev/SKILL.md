---
name: nova-auto-dev
description: Automated development workflow for Next.js monorepo projects. Takes a feature requirement, implements it, automatically reviews with nova-review, fixes issues, and iterates until all checks pass. Use this skill when the user provides a feature requirement and wants automatic implementation with quality assurance. Triggers on phrases like "implement and review", "auto-develop", "build with auto-review", or when user wants hands-off feature development with built-in quality checks.
---

# Nova Auto-Dev - Automated Development Workflow

Implements a complete automated development cycle: requirement → implementation → review → fix → iterate until quality checks pass.

## When to use this skill

- User provides a feature requirement and wants automatic implementation with quality assurance
- User says "implement and review automatically", "auto-develop this feature", "build with auto-review"
- User wants hands-off development with built-in quality checks
- User wants to iterate on a feature until it passes all quality gates

## What this skill does

This skill orchestrates a complete development cycle:

1. **Understand requirement** - Parse and clarify the feature request
2. **Implement feature** - Write the code to fulfill the requirement
3. **Auto-review** - Run `/nova-review` to check code quality, security, Next.js best practices, SEO
4. **Auto-fix** - Automatically fix issues found in review
5. **Verify fixes** - Re-run review to confirm fixes worked
6. **Iterate** - Repeat steps 3-5 until all checks pass or max iterations reached

## Workflow

### Phase 1: Requirement Analysis

**Goal**: Understand what needs to be built

**Actions**:
1. Read the user's requirement
2. Identify key components:
   - What feature/functionality is needed?
   - Which files will be affected?
   - What are the acceptance criteria?
3. Ask clarifying questions if requirement is ambiguous
4. Confirm understanding with user before proceeding

**Output**: Clear implementation plan

### Phase 2: Implementation

**Goal**: Build the feature

**Actions**:
1. Identify files to create or modify
2. Implement the feature following project patterns:
   - Use existing components and utilities
   - Follow TypeScript strict mode
   - Use Next.js 15 patterns (Server/Client components)
   - Follow project code style (see CLAUDE.md)
3. Write clean, maintainable code
4. Add necessary imports and dependencies

**Output**: Working implementation

### Phase 3: Automated Review

**Goal**: Check code quality automatically

**Actions**:
1. Invoke `/nova-review` skill on changed files
2. Collect review results:
   - Code quality issues
   - Security vulnerabilities
   - Next.js best practices violations
   - SEO issues
   - Performance concerns

**Output**: Review report with categorized issues

### Phase 4: Automated Fix

**Goal**: Fix issues found in review

**IMPORTANT**: This phase should be conservative. The goal is to fix as many clearly mechanical issues as possible without guessing about product behavior, architecture, wording, analytics, or SEO intent.

**Actions**:
1. Analyze review results
2. Categorize issues into three tiers:
   - **Tier 1 - Always auto-fix**: Mechanical, zero-risk fixes
   - **Tier 2 - Auto-fix with best practices**: Fixes that follow established patterns
   - **Tier 3 - Manual review only**: Requires architectural decisions or security judgment

3. **Tier 1 fixes** (always apply):
   - Import organization and unused imports
   - Code formatting (Prettier/ESLint --fix)
   - Replace `<img>` with `<Image>` from next/image
   - Add missing alt text to images
   - Fix simple type errors (add type annotations, fix obvious mismatches)
   - Add missing metadata fields with sensible defaults

4. **Tier 2 fixes** (apply only when the codebase already shows the exact pattern and the change is low-risk):
   - **Performance optimizations**:
     - Replace multiple regex operations with single-pass algorithms
     - Apply an existing local optimization pattern only when nearby code already uses it for the same reason
     - Optimize loops and iterations
   
   - **Configuration improvements**:
     - Extract magic numbers to constants with descriptive names
     - Make hardcoded values configurable
     - Add sensible defaults only when the same feature area already uses them
   
   - **Code quality refactors**:
     - Extract complex logic into helper functions
     - Simplify nested conditionals
     - Reduce code duplication
   
   - **Styling consistency**:
     - Align with existing local styling tokens or utility patterns
   
   - **Accessibility improvements**:
     - Add semantic HTML elements when the intent is unambiguous
     - Add ARIA labels only when the control purpose is explicit from surrounding code
     - Ensure keyboard navigation
   
   - **SEO enhancements**:
     - Improve semantic markup only when the page already owns metadata or structured data nearby
   
   - **Internationalization**:
     - Reuse existing i18n hooks or message keys only when the feature already participates in i18n

5. **Tier 3 - Document only** (do NOT auto-fix):
   - Security vulnerabilities (SQL injection, XSS, CSRF)
   - Architectural changes (state management, data flow)
   - Breaking API changes
   - Database schema modifications

**How to apply fixes**:
- Read the affected files
- Apply fixes using the environment's normal file editing capability
- Only create new files when the implementation already requires them
- Make multiple fixes in parallel when possible
- Document what was fixed and why

**Output**: Fixed code + list of Tier 3 issues requiring manual review

### Phase 5: Verification

**Goal**: Confirm fixes worked

**Actions**:
1. Re-run `/nova-review` on fixed files
2. Compare results with previous iteration
3. Check if issues were resolved
4. Identify any new issues introduced by fixes

**Output**: Updated review report

### Phase 6: Iteration Decision

**Goal**: Decide whether to continue iterating

**Decision criteria**:
- **Continue iterating** if:
  - Auto-fixable issues remain
  - Iteration count < max iterations (default: 3)
  - Progress is being made (issue count decreasing)
  
- **Stop iterating** if:
  - All auto-fixable issues resolved
  - Max iterations reached
  - No progress (same issues persist)
  - Only manual-review issues remain

**Output**: Decision to continue or stop

## Execution Flow

```
User provides requirement
         ↓
   Analyze requirement
         ↓
   Implement feature
         ↓
   ┌─────────────────┐
   │  Review Loop    │
   │  (max 3 times)  │
   ├─────────────────┤
   │ 1. Run review   │
   │ 2. Auto-fix     │
   │ 3. Verify       │
   │ 4. Check exit   │
   └─────────────────┘
         ↓
   Report results
```

## Configuration

**Max iterations**: 3 (configurable)

**Tier 1 - Always auto-fix** (zero-risk):
- Import organization and unused imports
- Code formatting (Prettier/ESLint)
- Image optimization (img → Image)
- Missing alt text
- Simple type annotations

**Tier 2 - Auto-fix with best practices** (follow established patterns):
- Performance optimizations (regex, memoization, loops)
- Configuration improvements (extract magic numbers, add defaults)
- Code quality refactors (extract helpers, simplify conditionals)
- Styling consistency (unify colors, spacing)
- Accessibility improvements (semantic HTML, ARIA labels)
- SEO enhancements (structured data, meta tags)
- Internationalization (add language support)

**Tier 3 - Manual review only** (requires judgment):
- Security vulnerabilities (SQL injection, XSS, CSRF)
- Architectural changes (state management, data flow)
- Breaking API changes
- Database schema modifications

## Output Format

Generate a comprehensive report at the end:

```
Nova Auto-Dev - Development Report
===================================

Feature: [Feature name]
Status: [COMPLETED / NEEDS MANUAL REVIEW / FAILED]
Iterations: [X/3]

Implementation Summary:
  Files created: [count]
    - path/to/file1.tsx
    - path/to/file2.ts
  
  Files modified: [count]
    - path/to/file3.tsx
    - path/to/file4.ts

Review Iterations:

Iteration 1:
  Issues found: 12
  Auto-fixed: 8
    ✓ Organized imports in 3 files
    ✓ Replaced <img> with <Image> in 2 files
    ✓ Added alt text to 3 images
  Remaining: 4

Iteration 2:
  Issues found: 4
  Auto-fixed: 2
    ✓ Fixed type errors in 2 files
  Remaining: 2

Iteration 3:
  Issues found: 2
  Auto-fixed: 0
  Remaining: 2 (manual review needed)

Final Status: NEEDS MANUAL REVIEW

Remaining Issues (Manual Review Required):
  1. Security: Potential SQL injection in api/comments/route.ts:45
     Recommendation: Use parameterized queries
  
  2. Performance: Large bundle size in NewsCard component
     Recommendation: Implement code splitting

Next Steps:
  1. Review and fix security issue in api/comments/route.ts
  2. Optimize NewsCard component bundle size
  3. Run `/nova-ship` before deployment
```

## Integration with Other Skills

This skill orchestrates other skills:

1. **Implementation phase**: May use `feature-dev` skill or implement directly
2. **Review phase**: Always uses `/nova-review` skill
3. **Verification phase**: May use `/nova-dev` for quick checks

## Best Practices

### When to use this skill

**Good use cases**:
- Implementing new components with quality assurance
- Adding new features with automatic review
- Refactoring with safety checks
- Building features that need to pass quality gates

**Not suitable for**:
- Quick fixes or trivial changes (use direct implementation)
- Exploratory coding (use regular development)
- Complex features requiring frequent user input (use interactive development)

### Handling edge cases

**Case 1: Requirement is ambiguous**
- Ask clarifying questions before implementation
- Don't proceed until requirement is clear

**Case 2: Review finds critical security issues**
- Stop iteration immediately
- Report to user with high priority
- Don't attempt auto-fix for security issues

**Case 3: Fixes introduce new issues**
- Detect regression (new issues > old issues)
- Revert problematic fixes
- Report to user

**Case 4: Max iterations reached with issues remaining**
- Report final status honestly
- List remaining issues clearly
- Provide recommendations for manual fixes

## Example Usage

**User**: "Implement a comment system for news articles with auto-review"

**Skill execution**:
1. Analyze: Need CommentForm component, API route, database integration
2. Implement: Create components and API routes
3. Review iteration 1: Find 15 issues (imports, types, security)
4. Auto-fix: Fix 12 issues (imports, types, formatting)
5. Review iteration 2: Find 3 issues (security, validation)
6. Auto-fix: Fix 1 issue (add input validation)
7. Review iteration 3: Find 2 issues (SQL injection, CSRF)
8. Stop: Security issues need manual review
9. Report: Feature implemented, 2 security issues need attention

## Limitations

- Cannot fix complex architectural issues automatically
- Cannot make design decisions (requires user input)
- Cannot fix security vulnerabilities automatically (too risky)
- Limited to 3 iterations by default (prevents infinite loops)
- Requires `/nova-review` skill to be available

## Success Criteria

**Fully successful** (COMPLETED):
- Feature implemented
- All auto-fixable issues resolved
- No manual-review issues remaining
- All quality checks pass

**Partially successful** (NEEDS MANUAL REVIEW):
- Feature implemented
- Auto-fixable issues resolved
- Some manual-review issues remain
- User intervention needed

**Failed**:
- Implementation failed
- Critical errors prevent review
- Max iterations reached with no progress

## Related Skills

- `/nova-review` - Code review (used internally)
- `/nova-dev` - Pre-development checks
- `/nova-ship` - Pre-deployment validation
- `/feature-dev` - Feature implementation (may be used internally)
