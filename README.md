# Nova AI News Workflow Plugin

Comprehensive workflow automation for Next.js monorepo projects using pnpm workspaces and Turborepo.

## Features

This plugin provides 6 workflow skills for modern Next.js development:

- **`/nova-setup`** - Environment validation (Node.js, pnpm, git submodules, dependencies)
- **`/nova-dev`** - Pre-development checks (linting, type checking, dependency integrity)
- **`/nova-review`** - Comprehensive code review (quality, security, Next.js best practices, SEO)
- **`/nova-ship`** - Pre-deployment validation (full build, bundle analysis, security scanning)
- **`/nova-auto-dev`** - Automated development workflow (implement → review → fix → iterate)
- **`/nova-ui-from-design`** - Design-to-code generation (Figma API or image analysis)

## Installation

1. Download this plugin to your project's `.claude-plugin/` directory
2. Claude Code will automatically detect and load the skills
3. Use skills by typing `/nova-setup`, `/nova-dev`, etc.

## Quick Start

### First Time Setup
```bash
/nova-setup
```
Validates your environment and ensures all dependencies are correctly installed.

### Before Development
```bash
/nova-dev
```
Runs linting, type checking, and dependency validation before you start coding.

### Code Review
```bash
/nova-review
```
Comprehensive review of your changes including security, performance, and best practices.

### Pre-Deployment
```bash
/nova-ship
```
Full production readiness check including builds, bundle analysis, and security scanning.

### Automated Development
```bash
/nova-auto-dev
```
Implements features with automatic quality checks and iterative fixes.

### Design to Code
```bash
/nova-ui-from-design
```
Converts Figma designs or screenshots into production-ready React components.

## Configuration

### Figma Integration (Optional)

To enable Figma API support for `/nova-ui-from-design`:

1. Get a Figma Personal Access Token from https://www.figma.com/settings
2. Add to your project's `.claude-plugin/settings.json`:
   ```json
   {
     "env": {
       "FIGMA_ACCESS_TOKEN": "your_token_here"
     }
   }
   ```

See [FIGMA-SETUP.md](./FIGMA-SETUP.md) for detailed instructions.

### Permission Settings

These skills execute commands like `pnpm lint`, `git status`, etc. Configure Claude Code permissions in `.claude-plugin/settings.json` to reduce permission prompts.

## Project Requirements

This plugin is designed for projects with:
- **Package Manager**: pnpm (workspace support)
- **Monorepo Tool**: Turborepo
- **Framework**: Next.js 15+
- **Language**: TypeScript
- **Git**: Submodules support (optional)

## Workflow Recommendations

1. **Initial Setup**: `/nova-setup` (first time or after clone)
2. **Before Coding**: `/nova-dev` (after pulling changes)
3. **During Development**: `/nova-ui-from-design` or manual implementation
4. **Before PR**: `/nova-review` (comprehensive quality check)
5. **Before Deploy**: `/nova-ship` (production readiness)

## Customization

Each skill can be customized by editing the corresponding `SKILL.md` file:
- `nova-setup/SKILL.md` - Environment validation rules
- `nova-dev/SKILL.md` - Pre-development checks
- `nova-review/SKILL.md` - Code review criteria
- `nova-ship/SKILL.md` - Deployment validation rules
- `nova-auto-dev/SKILL.md` - Auto-fix behavior
- `nova-ui-from-design/SKILL.md` - Design conversion patterns

## Support

For issues or questions:
- Check skill documentation in each `SKILL.md` file
- Review [FIGMA-SETUP.md](./FIGMA-SETUP.md) for Figma integration
- Open an issue in your project repository
