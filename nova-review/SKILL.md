---
name: nova-review
description: Comprehensive code review for Next.js monorepo projects. Reviews changed files for code quality, security risks, Next.js best practices, SEO, and performance. Automatically fixes only safe mechanical issues. Use this skill when the user mentions "review code", "code review", "check quality", "review PR", or before creating a pull request. Also trigger when the user wants to ensure code follows best practices or needs a comprehensive quality check.
---

# Nova Review - Comprehensive Code Review

Performs a thorough code review, checking code quality, security, Next.js best practices, SEO optimization, and performance. Automatically fixes safe, mechanical issues.

## When to use this skill

- User explicitly asks for code review, quality check, or PR review
- Before creating a pull request
- After implementing a significant feature or refactor
- When the user wants to ensure code follows best practices
- When preparing code for team review
- After merging changes from another branch

## What this skill checks

This skill runs a Nova-specific review workflow across multiple dimensions:

### 1. Code Quality Review
Check directly for:
- Code structure and organization
- Naming conventions
- Code duplication
- Complexity and maintainability
- Error handling patterns
- Test coverage

### 2. Security Review
Check directly for:
- Authentication and authorization issues
- Input validation and sanitization
- SQL injection vulnerabilities
- XSS vulnerabilities
- CSRF protection
- Sensitive data exposure
- Dependency vulnerabilities

### 3. Next.js Best Practices
Checks Next.js 15-specific patterns:
- Server vs Client Components usage
- Data fetching patterns (Server Components, streaming)
- Image optimization (next/image)
- Font optimization (next/font)
- Metadata API usage for SEO
- Route handlers vs API routes
- Dynamic imports and code splitting
- Caching strategies

### 4. SEO Optimization
Checks SEO best practices for news application:
- Metadata completeness (title, description, OG tags)
- Structured data (JSON-LD for articles)
- Semantic HTML usage
- Image alt text
- Heading hierarchy (h1, h2, h3)
- Internal linking
- Sitemap and robots.txt
- Core Web Vitals impact

### 5. Performance Optimization
Checks performance patterns:
- Bundle size (check for large dependencies)
- Image optimization
- Font loading strategy
- JavaScript execution (avoid blocking scripts)
- CSS optimization
- Lazy loading
- Caching headers

### 6. Monorepo-Specific Checks
Checks turborepo and workspace patterns:
- Workspace dependency usage (workspace:*)
- Circular dependencies between packages
- Proper package boundaries
- Shared code organization
- Build order dependencies

## Execution Flow

Run checks in this order:

1. **Determine scope** - What files changed?
   ```bash
   git diff --name-only master...HEAD
   ```
   
2. **Code quality review** - Review changed files for structure, naming, duplication, maintainability, error handling, and test gaps

3. **Security review** - Review changed files for auth, validation, XSS, CSRF, sensitive data exposure, and risky dependencies

4. **Next.js best practices** - Check Next.js patterns in changed files

5. **SEO optimization** - Check SEO patterns (if pages or metadata changed)

6. **Performance optimization** - Check performance patterns (if components or assets changed)

7. **Monorepo checks** - Check workspace dependencies and boundaries

## Auto-fix Behavior

This skill should **automatically fix only safe, mechanical issues**:

**Auto-fix these**:
- Import organization and unused imports
- Formatting issues (via Prettier)
- Simple lint errors (via ESLint --fix)
- Missing alt text on images only when a clear, accurate description is obvious from nearby code or content
- Missing metadata fields (add TODO comments)
- Incorrect workspace dependency syntax

**Report but don't auto-fix**:
- Security vulnerabilities (require careful review)
- Architectural issues (require design decisions)
- Performance bottlenecks (require profiling)
- Complex refactoring opportunities

**Workflow**:
1. Run all checks and collect issues
2. Categorize issues into auto-fixable vs manual
3. Apply only low-risk edits that do not change behavior or content meaning
4. Re-run checks to verify fixes
5. Report remaining issues with fix suggestions

## Output Format

Generate a comprehensive review report:

```
Code Review Report
==================================

Scope: 12 files changed
  - apps/web/src/components/NewsCard.tsx
  - apps/web/src/app/news/[id]/page.tsx
  - packages/ui/src/Button.tsx
  [... remaining files ...]

Auto-Fixed Issues (8):
  ✓ Removed 3 unused imports
  ✓ Fixed 2 ESLint errors (no-console)
  ✓ Added alt text to 2 images
  ✓ Organized imports in 1 file

Code Quality: ✓ PASS
  - No major issues found
  - Code structure is clean and maintainable

Security: ⚠ WARNINGS (2)
  1. apps/web/src/app/api/news/route.ts:23
     Potential SQL injection risk - user input not sanitized
     Fix: Use parameterized queries or ORM
  
  2. apps/web/src/components/CommentForm.tsx:45
     Missing CSRF protection on form submission
     Fix: Add CSRF token validation

Next.js Best Practices: ⚠ WARNINGS (3)
  1. apps/web/src/components/NewsCard.tsx:12
     Using <img> instead of next/image
     Fix: Replace with <Image> from 'next/image' for automatic optimization
  
  2. apps/web/src/app/news/[id]/page.tsx:34
     Client Component could be Server Component
     Fix: Remove 'use client' directive - no client-side interactivity needed
  
  3. apps/web/src/app/layout.tsx:8
     Font loaded in Client Component, should be in layout
     Fix: Move font import to root layout for better caching

SEO: ⚠ WARNINGS (2)
  1. apps/web/src/app/news/[id]/page.tsx
     Missing structured data (JSON-LD) for article
     Fix: Add JSON-LD script with Article schema
  
  2. apps/web/src/app/news/[id]/page.tsx:15
     OG image URL is relative, should be absolute
     Fix: Use full URL with domain for social sharing

Performance: ✓ PASS
  - No major performance issues detected
  - Bundle size is reasonable
  - Images are optimized

Monorepo: ✓ PASS
  - Workspace dependencies correctly specified
  - No circular dependencies detected

Summary:
  - 8 issues auto-fixed
  - 7 warnings require manual review
  - 0 critical issues

Recommended next steps:
  1. Review and fix security warnings (high priority)
  2. Apply Next.js best practices improvements
  3. Add SEO structured data where the owning page already manages metadata
  4. Run `/nova-dev` to verify fixes
```

## Next.js 15 Specific Checks

### Server vs Client Components
Check if components are correctly marked:

**Should be Server Components** (default):
- Components that only fetch data
- Components with no interactivity
- Components that use server-only APIs

**Should be Client Components** ('use client'):
- Components using useState, useEffect, event handlers
- Components using browser APIs
- Components with interactivity

**How to check**:
```bash
# Find Client Components
grep -r "use client" apps/web/src/

# Check if they actually need client-side features
# Look for: useState, useEffect, onClick, browser APIs
```

### Image Optimization
Check that images use next/image:

**Pattern to find**:
```bash
# Find <img> tags (should use <Image>)
grep -r "<img" apps/web/src/
```

**Fix**: Replace with:
```tsx
import Image from 'next/image'

<Image 
  src="/path/to/image.jpg"
  alt="Descriptive alt text"
  width={800}
  height={600}
  priority={false} // true for above-fold images
/>
```

### Metadata API
Check that pages use Metadata API instead of Head:

**Pattern to find**:
```bash
# Find old Head usage (deprecated in Next.js 15)
grep -r "next/head" apps/web/src/
```

**Fix**: Use Metadata API:
```tsx
import { Metadata } from 'next'

export const metadata: Metadata = {
  title: 'Page Title',
  description: 'Page description',
  openGraph: {
    title: 'OG Title',
    description: 'OG Description',
    images: ['https://example.com/og-image.jpg'],
  },
}
```

## SEO Checks for News Application

News applications have specific SEO requirements:

### 1. Article Structured Data
Every news article should have JSON-LD structured data:

```tsx
<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@type": "NewsArticle",
  "headline": "Article Title",
  "image": "https://example.com/image.jpg",
  "datePublished": "2026-05-07T10:00:00Z",
  "dateModified": "2026-05-07T12:00:00Z",
  "author": {
    "@type": "Person",
    "name": "Author Name"
  },
  "publisher": {
    "@type": "Organization",
    "name": "Nova AI News",
    "logo": {
      "@type": "ImageObject",
      "url": "https://example.com/logo.jpg"
    }
  }
}
</script>
```

### 2. Open Graph Tags
Check that articles have complete OG tags:

```tsx
export const metadata: Metadata = {
  openGraph: {
    type: 'article',
    title: 'Article Title',
    description: 'Article description',
    images: ['https://example.com/og-image.jpg'], // Must be absolute URL
    publishedTime: '2026-05-07T10:00:00Z',
    authors: ['Author Name'],
  },
}
```

### 3. Semantic HTML
Check that articles use proper semantic structure:

```tsx
<article>
  <header>
    <h1>Article Title</h1>
    <time dateTime="2026-05-07">May 7, 2026</time>
  </header>
  <section>
    <p>Article content...</p>
  </section>
</article>
```

## Performance Checks

### Bundle Size
Check for large dependencies:

```bash
# Analyze bundle (if next.config.js has bundle analyzer)
pnpm build
# Check .next/analyze/ for bundle report
```

**Common issues**:
- Importing entire lodash instead of specific functions
- Including moment.js (use dayjs instead, already in dependencies)
- Large icon libraries (use selective imports)

### Image Optimization
Check image formats and sizes:

**Best practices**:
- Use WebP format when possible
- Provide multiple sizes for responsive images
- Use `priority` prop for above-fold images
- Use `loading="lazy"` for below-fold images

### Font Loading
Check font loading strategy:

**Best practice** (already using next/font):
```tsx
import { Inter } from 'next/font/google'

const inter = Inter({ subsets: ['latin'] })

export default function RootLayout({ children }) {
  return (
    <html lang="en" className={inter.className}>
      <body>{children}</body>
    </html>
  )
}
```

## Integration Notes

This skill should not assume any specific external review skill exists. Reuse environment capabilities when they are available, but keep the review workflow self-contained.

## Edge Cases

**Case 1: No files changed**
If `git diff` shows no changes:
```
No files changed since last commit.
Run this skill on specific files or after making changes.
```

**Case 2: Only config files changed**
If only config files changed (package.json, turbo.json, etc.):
- Skip component-level checks
- Focus on dependency and build config validation

**Case 3: Large changeset**
If more than 50 files changed:
- Ask user if they want to review all files or specific subset
- Suggest reviewing by app/package

**Case 4: Submodule changes**
If changes are in `business/` or `packages/` submodules:
- Note that these are shared packages
- Extra caution on breaking changes
- Check if version bump is needed

## Related Skills

- `/nova-dev` - Quick pre-development checks (faster, less comprehensive)
- `/nova-ship` - Full pre-deployment validation (includes build and tests)
