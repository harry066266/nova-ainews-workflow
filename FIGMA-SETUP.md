# Figma API Integration Guide

## Overview

The `/nova-ui-from-design` skill supports two modes:

1. **Figma API Mode** (recommended) - Extracts precise design data from Figma files
2. **Image Analysis Mode** (fallback) - Analyzes design screenshots without API access

## Setup for Figma API Mode

### Step 1: Get Figma Personal Access Token

1. Visit https://www.figma.com/settings
2. Scroll to "Personal access tokens" section
3. Click "Create new token"
4. Enter a token name (e.g., "Claude Code Development")
5. Copy the generated token (shown only once)

### Step 2: Configure Environment Variable

Add the token to your project's Claude Code settings:

```json
// .claude-plugin/settings.json
{
  "env": {
    "FIGMA_ACCESS_TOKEN": "your_token_here"
  }
}
```

**Alternative**: Add to `.env.local` file (don't commit to git):
```bash
FIGMA_ACCESS_TOKEN=your_token_here
```

### Step 3: Use the Skill

**With Figma API** (requires token):
```bash
/nova-ui-from-design https://www.figma.com/file/ABC123/Design-File
```

**With Image Analysis** (no token needed):
```bash
/nova-ui-from-design [upload design screenshot]
```

## Figma API Benefits

When using Figma API mode, the skill can:
- Extract precise color values (RGBA)
- Read exact font specifications (family, size, weight, line-height)
- Get accurate spacing and layout properties
- Identify reusable components
- Access design tokens and styles

## API Endpoints Used

- `GET /v1/files/:file_key` - Fetch file data
- `GET /v1/files/:file_key/nodes` - Get specific nodes
- `GET /v1/images/:file_key` - Export images

## Security Notes

⚠️ **Important**:
- Never commit tokens to git
- Add `.env.local` to `.gitignore`
- Tokens have read access to all your Figma files
- Rotate tokens periodically

## Troubleshooting

**Token not working?**
- Verify token is correctly set in settings.json
- Check token hasn't expired
- Ensure you have access to the Figma file

**Prefer not to use API?**
- Use image analysis mode instead
- Export design as PNG/JPG from Figma
- Upload the image when invoking the skill
