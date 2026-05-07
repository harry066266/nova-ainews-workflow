---
name: nova-ui-from-design
description: Generate frontend UI code from Figma designs for Next.js projects. Use this skill when the user provides a Figma link, design screenshot, or design specifications and wants to implement the UI. Triggers on phrases like "implement this design", "build UI from Figma", "convert design to code", or when user shares Figma links or design images.
---

# Nova UI From Design - Design-to-Code Generator

Converts Figma designs, screenshots, or design specifications into production-ready React/Next.js code.

## When to use this skill

- User provides a Figma link or design URL
- User shares a screenshot or image of a design
- User describes a UI design they want implemented
- User says "implement this design", "build from Figma", "convert design to code"
- User wants to create a new component based on visual design

## What this skill does

This skill bridges the gap between design and code by:

1. **Analyzing the design** - Understanding layout, components, styling, interactions
2. **Planning the implementation** - Breaking down into React components
3. **Generating code** - Creating production-ready components
4. **Applying project patterns** - Following project conventions
5. **Auto-reviewing** - Running quality checks via `/nova-review`
6. **Iterating** - Refining based on feedback

## Supported Input Formats

### 1. Figma Links (with API)
```
https://www.figma.com/file/ABC123/Design-File
https://www.figma.com/design/ABC123/Design-File
```

**How to handle**:
- Extract file key from URL (e.g., ABC123)
- Use Figma API to fetch design data
- Parse JSON response for nodes, styles, and assets
- Generate code from structured data

**Requirements**:
- FIGMA_ACCESS_TOKEN environment variable must be set
- See FIGMA-SETUP.md for configuration instructions

**API workflow**:
1. Extract file key from Figma URL
2. Run `bash nova-ui-from-design/scripts/fetch-figma.sh <file_key>` from the plugin directory to get design data
3. Parse JSON response:
   - `document.children` - page nodes
   - `styles` - color/text styles
   - `components` - reusable components
4. Extract precise values (colors, fonts, spacing)
5. Generate code with exact design specifications

### 2. Design Screenshots
- PNG, JPG, or other image formats
- Can be uploaded or referenced by path
- Inspect the image with the environment's supported image viewing capability

### 3. Design Specifications
- Written descriptions of the UI
- Component requirements
- Layout specifications
- Styling guidelines

## Workflow

### Phase 1: Design Analysis

**Goal**: Understand what needs to be built

**Actions**:
1. **View the design**:
   - If Figma link with API token: Extract file key and fetch via API
   - If Figma link without token: Ask user to export as image
   - If image file: inspect it with the environment's supported image viewing capability
   - If description: Parse the requirements

2. **For Figma API mode**:
   - Extract file key from URL (e.g., `ABC123` from `https://www.figma.com/file/ABC123/...`)
   - Run: `bash nova-ui-from-design/scripts/fetch-figma.sh <file_key>` from the plugin directory
   - Parse JSON response to extract:
     - **Nodes**: `document.children` (pages) → `children` (frames/components)
     - **Styles**: Color styles, text styles, effect styles
     - **Components**: Reusable component definitions
     - **Layout**: Auto-layout properties (direction, spacing, padding)
     - **Typography**: Font family, size, weight, line height
     - **Colors**: Fill colors, stroke colors (RGBA values)
   - Extract precise design tokens instead of visual estimation

2. **Analyze components**:
   - Identify distinct UI components (buttons, cards, forms, etc.)
   - Note layout structure (grid, flex, positioning)
   - Identify typography (fonts, sizes, weights)
   - Note colors and spacing
   - Identify interactive elements (hover states, animations)

3. **Map to existing patterns**:
   - Check if similar components exist in the project
   - Identify reusable components from `@ainvest-nova/ui` or `@oversea/*`
   - Note which parts need custom implementation

**Output**: Component breakdown and implementation plan

### Phase 2: Component Planning

**Goal**: Design the component architecture

**Actions**:
1. **Break down into components**:
   ```
   Example for a news card design:
   - NewsCard (container)
     - NewsImage (with next/image)
     - NewsTitle
     - NewsMeta (author, date, reading time)
     - NewsExcerpt
     - NewsCategory (tag)
   ```

2. **Determine component types**:
   - Server Component or Client Component?
   - Needs state management?
   - Needs interactivity?

3. **Plan file structure**:
   ```
   apps/web/news/components/NewsCard/
   ├── index.tsx
   ├── index.module.css
   └── types.ts
   ```

4. **Identify dependencies**:
   - Next.js Image for images
   - Existing UI components
   - Icons from lucide-react or @ainvest/icons
   - Utility functions

**Output**: Component architecture plan

### Phase 3: Code Generation

**Goal**: Generate production-ready code

**Actions**:
1. **Create component files**:
   - TypeScript with strict types
   - Props interface
   - Component implementation
   - CSS modules for styling

2. **Follow project patterns**:
   - Use existing component patterns (check similar components)
   - Follow naming conventions (PascalCase for components)
   - Use CSS modules (`.module.css`)
   - TypeScript strict mode
   - Proper imports organization

3. **Implement responsive design**:
   - Mobile-first approach
   - Tailwind CSS classes or CSS modules
   - Breakpoints: sm (640px), md (768px), lg (1024px), xl (1280px)

4. **Optimize for Next.js 15**:
   - Use Server Components by default
   - Add 'use client' only when needed (interactivity, hooks)
   - Use next/image for images
   - Use next/font for fonts
   - Proper metadata for SEO

5. **Ensure accessibility**:
   - Semantic HTML (article, nav, button, etc.)
   - ARIA labels where needed
   - Keyboard navigation
   - Alt text for images

**Output**: Complete component code

### Phase 4: Integration

**Goal**: Integrate the component into the project

**Actions**:
1. **Create/update files**:
   - Component files
   - Type definitions
   - Styles
   - Export from index

2. **Add to parent component** (if specified):
   - Import the new component
   - Use it in the appropriate location
   - Pass required props

3. **Update types** (if needed):
   - Add to project types
   - Export from types/index.ts

**Output**: Integrated component

### Phase 5: Auto-Review & Refinement

**Goal**: Ensure code quality

**Actions**:
1. **Run `/nova-review`** on generated code
2. **Auto-fix issues**:
   - Type errors
   - Import organization
   - Accessibility issues
   - SEO improvements
3. **Verify**:
   - Re-run review
   - Check for regressions

**Output**: Production-ready, reviewed code

## Design-to-Code Mapping

### Layout Patterns

**Figma → CSS**:
- Auto Layout (Horizontal) → `display: flex; flex-direction: row`
- Auto Layout (Vertical) → `display: flex; flex-direction: column`
- Grid → `display: grid; grid-template-columns: ...`
- Absolute positioning → `position: absolute; top: X; left: Y`

**Spacing**:
- Figma padding → CSS `padding`
- Figma gap → CSS `gap`
- Figma margin → CSS `margin`

### Typography

**Figma → CSS**:
- Font family → `font-family`
- Font size → `font-size` (convert px to rem: px/16)
- Font weight → `font-weight`
- Line height → `line-height`
- Letter spacing → `letter-spacing`

**Nova AI News typography classes**:
- Titles: `font-title-text`
- Body: `font-serif-text`
- Check existing classes in global CSS

### Colors

**Figma → Tailwind/CSS**:
- Extract hex colors from design
- Map to Tailwind colors if possible (gray-600, blue-500, etc.)
- Use CSS variables for custom colors
- Ensure sufficient contrast (WCAG AA: 4.5:1 for text)

### Components

**Common mappings**:
- Button → Use `@ainvest/button` or `@oversea/button`
- Input → Use `@oversea/input`
- Card → Custom component with proper structure
- Icon → Use `lucide-react` or `@ainvest/icons`
- Image → Always use `next/image`

## Example Workflow

**User**: "Implement this news card design from Figma: [shares screenshot]"

**Skill execution**:

1. **Analyze design** (view screenshot):
   - Card with image on left, content on right
   - Title, excerpt, author, date, category tag
   - Hover effect (shadow increase)
   - Responsive: stacks vertically on mobile

2. **Plan components**:
   ```
   NewsCard/
   ├── index.tsx (main component)
   ├── index.module.css (styles)
   └── types.ts (NewsCardProps)
   ```

3. **Generate code**:
   ```tsx
   // apps/web/news/components/NewsCard/index.tsx
   import Image from 'next/image';
   import Link from 'next/link';
   import type { NewsCardProps } from './types';
   import styles from './index.module.css';

   export default function NewsCard({ article }: NewsCardProps) {
     return (
       <Link href={`/news/${article.id}`} className={styles.card}>
         <div className={styles.imageWrapper}>
           <Image
             src={article.image}
             alt={article.title}
             width={300}
             height={200}
             className={styles.image}
           />
         </div>
         <div className={styles.content}>
           <span className={styles.category}>{article.category}</span>
           <h3 className={styles.title}>{article.title}</h3>
           <p className={styles.excerpt}>{article.excerpt}</p>
           <div className={styles.meta}>
             <span>{article.author}</span>
             <span>{article.date}</span>
           </div>
         </div>
       </Link>
     );
   }
   ```

4. **Create styles**:
   ```css
   /* index.module.css */
   .card {
     display: flex;
     gap: 1rem;
     padding: 1rem;
     border-radius: 0.5rem;
     transition: box-shadow 0.2s;
   }

   .card:hover {
     box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
   }

   @media (max-width: 640px) {
     .card {
       flex-direction: column;
     }
   }
   ```

5. **Run `/nova-review`** and auto-fix issues

6. **Report completion** with file paths and usage example

## Best Practices

### Do's
- ✓ Use existing project components when possible
- ✓ Follow mobile-first responsive design
- ✓ Use next/image for all images
- ✓ Add proper TypeScript types
- ✓ Use semantic HTML
- ✓ Add accessibility attributes
- ✓ Use CSS modules for scoped styles
- ✓ Follow project naming conventions
- ✓ Run auto-review after generation

### Don'ts
- ✗ Don't use inline styles
- ✗ Don't use `<img>` tags (use next/image)
- ✗ Don't hardcode colors (use Tailwind or CSS variables)
- ✗ Don't skip TypeScript types
- ✗ Don't ignore accessibility
- ✗ Don't create duplicate components (check existing first)
- ✗ Don't use Client Components unnecessarily

## Integration with Other Skills

- **After generation**: Automatically runs `/nova-review` for quality check
- **Can be combined with**: `/nova-auto-dev` for full feature implementation
- **Before deployment**: Run `/nova-ship` to verify production readiness

## Limitations

- Cannot directly access Figma API (requires user to export designs)
- Design analysis is based on visual inspection, not Figma layers
- May need user clarification for complex interactions or animations
- Responsive breakpoints are inferred, may need adjustment

## Tips for Users

**For best results**:
1. Export designs at 2x resolution for clarity
2. Provide multiple views (desktop, mobile, hover states)
3. Share design specs (colors, fonts, spacing) if available
4. Mention any existing components to reuse
5. Specify interactive behaviors explicitly

## Output Format

After completion, provide:

```
Nova UI From Design - Implementation Complete
=============================================

Design: [design name/description]
Status: ✓ COMPLETED

Files Created:
  - apps/web/news/components/NewsCard/index.tsx
  - apps/web/news/components/NewsCard/index.module.css
  - apps/web/news/components/NewsCard/types.ts

Components:
  - NewsCard (Server Component)
    Props: { article: Article }
    Usage: <NewsCard article={article} />

Review Results:
  ✓ Code quality: PASS
  ✓ Accessibility: PASS
  ✓ Next.js best practices: PASS
  ✓ SEO: PASS

Next Steps:
  1. Import and use the component in your page
  2. Adjust styling if needed
  3. Test on different screen sizes
  4. Run `/nova-ship` before deployment
```

## Related Skills

- `/nova-auto-dev` - Full feature development with auto-review
- `/nova-review` - Code review and quality checks
- `/nova-dev` - Pre-development validation
- `/nova-ship` - Pre-deployment checks
