# Publishing to Claude Code Marketplace

This guide explains how to publish the nova-ainews-workflow plugin to the Claude Code marketplace.

## Pre-Publication Checklist

Before publishing, ensure:

- [ ] All SKILL.md files are tested and working
- [ ] README.md is clear and comprehensive
- [ ] plugin.json has accurate metadata
- [ ] No hardcoded paths or project-specific references
- [ ] FIGMA-SETUP.md instructions are clear
- [ ] All documentation uses English
- [ ] Version number is updated in plugin.json

## File Structure

Your plugin should have this structure:

```
nova-ainews-workflow/
├── plugin.json                    # Plugin metadata
├── README.md                      # Main documentation
├── FIGMA-SETUP.md                # Figma integration guide
├── MARKETPLACE.md                # This file (optional, can be removed)
├── nova-setup/
│   └── SKILL.md
├── nova-dev/
│   └── SKILL.md
├── nova-review/
│   └── SKILL.md
├── nova-ship/
│   └── SKILL.md
├── nova-auto-dev/
│   └── SKILL.md
└── nova-ui-from-design/
    ├── SKILL.md
    └── scripts/
        └── fetch-figma.sh
```

## Publishing Steps

### 1. Prepare the Plugin

```bash
# Navigate to your plugin directory
cd .claude-plugin/nova-ainews-workflow

# Verify all files are present
ls -la

# Test each skill locally
/nova-setup
/nova-dev
/nova-review
```

### 2. Create a Distribution Package

```bash
# Create a zip file of the plugin
cd ..
zip -r nova-ainews-workflow-v1.0.0.zip nova-ainews-workflow/ \
  -x "*.DS_Store" \
  -x "*MARKETPLACE.md"
```

### 3. Submit to Marketplace

Visit the Claude Code marketplace submission page:
- https://claude.ai/code/marketplace/submit

Provide:
- **Plugin Name**: nova-ainews-workflow
- **Version**: 1.0.0
- **Description**: Comprehensive workflow automation for Next.js monorepo projects
- **Category**: Development Tools / Workflow Automation
- **Package**: Upload the zip file
- **Documentation**: Link to README.md
- **License**: Specify your license (MIT recommended)

### 4. Marketplace Listing Details

**Short Description** (for search results):
```
Workflow automation for Next.js monorepo: setup validation, pre-dev checks, code review, deployment validation, and design-to-code generation.
```

**Long Description**:
```
Nova AI News Workflow provides 6 comprehensive skills for Next.js monorepo development:

• /nova-setup - Environment validation (Node.js, pnpm, git submodules)
• /nova-dev - Pre-development checks (linting, type checking)
• /nova-review - Code review (quality, security, Next.js best practices, SEO)
• /nova-ship - Pre-deployment validation (builds, bundle analysis, security)
• /nova-auto-dev - Automated development workflow with quality assurance
• /nova-ui-from-design - Convert Figma designs to React components

Perfect for teams using pnpm workspaces, Turborepo, and Next.js 15+.
```

**Tags**:
- nextjs
- monorepo
- turborepo
- pnpm
- workflow
- automation
- code-review
- deployment
- figma
- typescript

**Screenshots** (recommended):
- Screenshot of `/nova-setup` output
- Screenshot of `/nova-review` report
- Screenshot of `/nova-ship` validation

### 5. Post-Publication

After approval:
- Update your project's README to link to the marketplace listing
- Share the plugin with your team
- Monitor for user feedback and issues
- Plan updates based on user requests

## Updating the Plugin

When releasing updates:

1. Update version in `plugin.json`
2. Document changes in a CHANGELOG.md (create if needed)
3. Test all skills thoroughly
4. Create new distribution package
5. Submit update to marketplace

## Version Numbering

Follow semantic versioning (semver):
- **Major** (1.0.0 → 2.0.0): Breaking changes
- **Minor** (1.0.0 → 1.1.0): New features, backwards compatible
- **Patch** (1.0.0 → 1.0.1): Bug fixes, backwards compatible

## Support

After publishing, users may have questions. Consider:
- Creating a GitHub repository for issues
- Adding a support email to plugin.json
- Monitoring marketplace reviews
- Providing example projects

## License

Choose an appropriate license:
- **MIT**: Permissive, allows commercial use
- **Apache 2.0**: Permissive with patent grant
- **GPL**: Copyleft, requires derivatives to be open source

Add a LICENSE file to your plugin directory before publishing.
