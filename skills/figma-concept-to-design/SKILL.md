---
name: figma-concept-to-design
description: >
  Turn an image, screenshot, or reference into a real Figma design — or upgrade an existing one.
  Always use this skill when the user wants to create a design in Figma, generate UI from a concept,
  translate an image or mockup into Figma frames, or improve/redesign something already in Figma.
  Triggers on: "design this in Figma", "create a Figma screen", "turn this image into a design",
  "upgrade my Figma design", "make a wireframe", "build this UI in Figma", "hi-fi", "lo-fi",
  or any time the user provides a visual reference and wants Figma output.
---

# Figma Concept to Design

Translate a user's image, concept, or reference into a real Figma design — or upgrade a design they already have. Always writes directly into Figma using the Plugin API.

---

## Step 1 — Check Figma Connection

Before anything else, call `whoami` to verify the Figma MCP is authenticated.

- If authenticated: greet the user with their name and move on.
- If not authenticated or error: tell the user:
  > "Your Figma connection isn't active. Make sure the Figma MCP server is running and you're logged in. You can check this in Claude Code settings under MCP servers."
  Then stop — don't proceed until they confirm it's connected.

---

## Step 2 — Gather Inputs

Ask the user these questions **in a single message** (don't ping-pong one at a time):

1. **What are you attaching?**
   - A hand-drawn sketch or photo of a rough mockup
   - A screenshot of an app or website
   - A reference/inspiration image (mood board, design you like)
   - Something else — describe it

2. **Describe your concept.** What should this design do? What's the feel, mood, or purpose? Name colors, personality, audience — anything that matters. Be as specific or as vague as you want; more detail = better output.

3. **What type of design?**
   - Mobile screen (iOS / Android)
   - Web page or landing page
   - Dashboard or data view
   - UI component (button, card, modal, etc.)
   - Other — describe it

4. **Fidelity:**
   - **Lo-Fi** — grayscale wireframe, shapes and layout only, no polish
   - **Hi-Fi** — real colors, typography, icons, spacing, polished output

5. **Where should it go?**
   - Paste an existing Figma file URL (the skill will add a new page to it)
   - Or say "new file" and the skill will create one

Wait for the user's answers before proceeding.

---

## Step 3 — File & Page Setup

### If creating a new file:
1. From the `whoami` response, find the `planKey` (if the user has multiple plans/teams, ask which one to use)
2. Call `create_new_file` with:
   - `fileName`: a descriptive name based on the concept (e.g. "Onboarding Flow — Mobile")
   - `editorType`: "design"
   - `planKey`: from whoami

### If using an existing file:
1. Extract the `fileKey` from the URL the user provided
2. If they also provided a `node-id`, call `get_design_context` first to understand the existing design — read the current layout, colors, and structure before making any changes

### Always — create a dedicated page:
Use `use_figma` to create a new page named after the concept (e.g. "Concept — Hi-Fi v1" or "Wireframe — Dashboard"). **Never place work on an existing page.** This keeps the user's current work untouched.

```javascript
// Example: create and switch to a new page
const page = figma.createPage();
page.name = "Concept — Hi-Fi v1";
await figma.setCurrentPageAsync(page);
```

---

## Step 4 — Design Execution

### Before drawing anything:
- Call `search_design_system` to check if the user's Figma file has existing components (buttons, text styles, color variables, etc.) that should be reused
- If variables/tokens exist, call `get_variable_defs` to understand the color and spacing system
- Import matching components via `importComponentByKeyAsync` rather than recreating them from scratch

### Lo-Fi wireframe approach:
- Use only rectangles, lines, and text
- Palette: white fills, `#E5E5E5` borders, `#999999` placeholder text, `#333333` headings
- Focus on layout, hierarchy, and content structure
- Label every region clearly (e.g. "Nav", "Hero Image", "CTA Button")
- Use auto-layout for rows and columns where natural
- Add a sticky note frame at the top explaining layout decisions

### Hi-Fi design approach:
- Extract the dominant colors and mood from the user's reference image or description
- Apply a coherent color system: primary, secondary, background, surface, text, error
- Use Inter or SF Pro for typography (available in all Figma accounts); set a clear type scale
- Apply proper spacing (8pt grid — use multiples of 8 for padding and gaps)
- Use rounded corners consistent with the design personality (e.g. 8px for neutral, 16px+ for friendly/playful, 0-4px for enterprise)
- Add realistic placeholder content — not "Lorem ipsum" but actual sample text that fits the context
- For icons: use rectangles with descriptive labels if no icon library is available; note this in a comment frame

### Writing the design:
Build the design using the Figma Plugin API via `use_figma`. Structure your code in logical chunks — don't write one massive block. Good patterns:

```javascript
// 1. Set up the frame
const frame = figma.createFrame();
frame.name = "Mobile — Home Screen";
frame.resize(390, 844); // iPhone 14 viewport
frame.fills = [{ type: 'SOLID', color: { r: 1, g: 1, b: 1 } }];

// 2. Load fonts before using them
await figma.loadFontAsync({ family: "Inter", style: "Regular" });
await figma.loadFontAsync({ family: "Inter", style: "Semi Bold" });

// 3. Build components, then assemble
```

If the design is complex (multiple screens, many components), break it into multiple `use_figma` calls — one per section or screen. This avoids hitting the 50k character code limit and makes debugging easier.

### Upgrading an existing design:
- Read the existing design first with `get_design_context`
- Identify what to preserve (structure, content, components) vs. what to improve (spacing, color, hierarchy, accessibility)
- Create the upgraded version on a new page — leave the original untouched
- Add a comment frame at the top of the new page summarizing what changed and why

---

## Step 5 — Wrap Up

After writing to Figma:
1. Tell the user the **file URL** and **page name** where the design was created
2. Give a 2–3 sentence summary of the design decisions made (color choices, layout logic, fidelity decisions)
3. Ask: "Want me to refine anything, add another screen, or push this to Hi-Fi?"

---

## Tips & Gotchas

- Font style "Inter Semi Bold" needs a space: `"Semi Bold"` not `"SemiBold"` — same for "Extra Bold"
- Use `await figma.setCurrentPageAsync(page)` — `figma.currentPage = page` is not supported
- Always `await figma.loadFontAsync(...)` before setting text content
- For images (from the user's reference), you cannot embed them directly via Plugin API — instead, create a placeholder frame with the image dimensions and a label like "📷 Reference image here"
- If the user's file has Code Connect mappings, respect them — don't recreate components that already exist
