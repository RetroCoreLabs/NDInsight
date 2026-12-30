# Mermaid Diagram Color Standards

**Document Purpose**: Define color standards for all Mermaid diagrams in the PCC-ND500 project to ensure accessibility, readability, and professional appearance.

**Target Compliance**: WCAG 2.1 Level AA (European Accessibility Act 2025)

**Last Updated**: 2026-12-30

---

## Table of Contents

1. [Color Standards Overview](#color-standards-overview)
2. [WCAG Compliance Requirements](#wcag-compliance-requirements)
3. [Approved Color Palette](#approved-color-palette)
4. [Usage Guidelines](#usage-guidelines)
5. [Colorblind Accessibility](#colorblind-accessibility)
6. [Testing Requirements](#testing-requirements)
7. [Examples](#examples)
8. [References](#references)

---

## Color Standards Overview

### Why We Need Color Standards

**Previous Issues:**
- ❌ Washed-out pastel colors (#e1f5ff, #ffe1f5, etc.)
- ❌ Poor contrast - text hard to read
- ❌ Gray, boring appearance
- ❌ Not WCAG compliant
- ❌ Difficult for colorblind users

**Goals:**
- ✅ WCAG 2.1 AA compliance (4.5:1 contrast ratio minimum)
- ✅ Professional, vibrant appearance
- ✅ Accessibility for colorblind users
- ✅ Works in both light and dark modes
- ✅ Consistent across all documentation

### Design Principles

1. **Accessibility First**: All colors must meet WCAG AA standards
2. **Semantic Meaning**: Colors should convey purpose (green=success, red=error, blue=process)
3. **Colorblind Safe**: Distinguishable by users with color vision deficiencies
4. **Professional**: Modern, vibrant colors matching tech industry standards
5. **Consistent**: Same colors for same purposes across all diagrams

---

## WCAG Compliance Requirements

### WCAG 2.1 Level AA Standards (2025)

**Contrast Ratios Required:**
- **Normal text**: Minimum 4.5:1 contrast ratio
- **Large text** (18pt+): Minimum 3.0:1 contrast ratio
- **UI Components**: Minimum 3.0:1 contrast ratio
- **Graphics**: Minimum 3.0:1 contrast against adjacent colors

**Why This Matters:**
- European Accessibility Act compliance deadline: **June 28, 2025**
- WCAG 2.1 AA is the technical benchmark for web content
- Ensures readability for users with visual impairments
- Legal requirement in many jurisdictions

### Contrast Testing Tools

**Recommended Tools:**
1. **WebAIM Contrast Checker**: https://webaim.org/resources/contrastchecker/
2. **Firefox DevTools**: Accessibility section shows contrast ratios
3. **Chrome DevTools**: Elements → Accessibility pane
4. **Terrific Tools Contrast Checker**: https://www.terrific.tools/color/contrast-checker

**Test Against:**
- White background (#FFFFFF)
- Light gray background (#F5F5F5) - GitHub light mode
- Dark background (#0D1117) - GitHub dark mode

---

## Approved Color Palette

### Primary Colors (WCAG AA Compliant)

The contrast column is the **text on the fill**, calculated with the WCAG formula. The minimum is 4.5:1.

The lighter fills used before 2026-12-30 (`#2196F3`, `#009688`, `#4CAF50`, `#F44336`, `#E91E63`) gave only 2.8 to 4.4 with white text. Change them when you work on a diagram that still has them.

**Core Palette** - Most commonly used in NDInsight diagrams:

| Color Name | Fill | Stroke | Text | Contrast | Primary Use Case |
|------------|------|--------|------|----------|------------------|
| **Sky Blue** | `#1565C0` | `#90CAF9` | `#fff` | 5.75:1 ✓ | Hardware interfaces, ports, I/O components |
| **Teal** | `#006978` | `#80DEEA` | `#fff` | 6.38:1 ✓ | Shared memory (5MPM), buffers, data structures |
| **Red** | `#C62828` | `#EF9A9A` | `#fff` | 5.62:1 ✓ | Critical paths, interrupts, error states |
| **Green** | `#2E7D32` | `#A5D6A7` | `#fff` | 5.13:1 ✓ | Success states, completion, optimization |
| **Amber** | `#FFB300` | `#E65100` | `#000` | 11.70:1 ✓ | Active states, processing, warnings |

**Extended Palette** - For specialized diagrams:

| Color Name | Fill | Stroke | Text | Contrast | Specialized Use Case |
|------------|------|--------|------|----------|---------------------|
| **Indigo** | `#303F9F` | `#9FA8DA` | `#fff` | 8.98:1 ✓ | Symbol resolution, grammar, syntax trees |
| **Magenta** | `#AD1457` | `#F48FB1` | `#fff` | 6.97:1 ✓ | Code generation, relocation, backend |
| **Purple** | `#7B1FA2` | `#CE93D8` | `#fff` | 8.20:1 ✓ | Template matching, pattern matching |

**Note:**
- ✓ = Passes WCAG AA for normal text (4.5:1+)
- All colors include **fill**, **stroke** (border), and **text** color specifications
- Stroke colors are light shades (Material Design 200 series), so the dark boxes stand out on a dark page. Amber has a dark orange stroke

### Color Palette Source

**Based on**: Material Design Color Palette (Google)
- Industry-standard colors
- Widely recognized in tech documentation

**Alternative Palettes Considered:**
- IBM Design Language colors (also WCAG AA compliant)
- Tableau 10 colorblind-safe palette
- Okabe-Ito colorblind-safe palette

---

## Usage Guidelines

### Semantic Color Assignment

Use colors consistently to convey meaning across all diagrams:

#### 1. ND-500/ND-100 System Architecture (Primary Use)

| Component Type | Color | Fill/Stroke | Rationale |
|----------------|-------|-------------|-----------|
| **Shared Memory (5MPM)** | Teal | `#006978` / `#80DEEA` | Central data structure, accessed by both systems |
| **Hardware Interfaces** | Sky Blue | `#1565C0` / `#90CAF9` | I/O ports, TAG registers, interface cards |
| **Interrupt Handlers** | Red | `#C62828` / `#EF9A9A` | Critical paths, Level 12/14 handlers |
| **Message Buffers** | Teal | `#006978` / `#80DEEA` | Data structures in 5MPM |
| **Success/Completion** | Green | `#2E7D32` / `#A5D6A7` | Successful operations, loaded pages |
| **Active Processing** | Amber | `#FFB300` / `#E65100` | Current state, MMU setup, segment mapping |

#### 2. Compilation and Linking (Specialized Use)

| Stage | Color | Fill/Stroke | Rationale |
|-------|-------|-------------|-----------|
| **Symbol Resolution** | Indigo | `#303F9F` / `#9FA8DA` | Grammar, syntax trees, linking |
| **Code Generation** | Magenta | `#AD1457` / `#F48FB1` | Backend, relocation, code emission |
| **Optimization** | Green | `#2E7D32` / `#A5D6A7` | Improvements, successful passes |
| **Frontend/Parsing** | Sky Blue | `#1565C0` / `#90CAF9` | Initial analysis, parsing phase |
| **Template Matching** | Purple | `#7B1FA2` / `#CE93D8` | Pattern matching operations |

#### 3. State and Flow Indicators

| Concept | Color | Fill/Stroke | Rationale |
|---------|-------|-------------|-----------|
| **Success/Complete** | Green | `#2E7D32` / `#A5D6A7` | Universal success indicator |
| **Error/Failure** | Red | `#C62828` / `#EF9A9A` | Universal error indicator |
| **Warning/Caution** | Amber | `#FFB300` / `#E65100` | Warning states, busy states |
| **Active/Processing** | Amber | `#FFB300` / `#E65100` | Currently executing, queued |
| **Data Transfer** | Teal | `#006978` / `#80DEEA` | Memory operations, DMA |

### Mermaid Syntax

**Basic Node Styling (Complete Specification):**
```mermaid
flowchart TB
    A[5MPM Shared Memory]
    style A fill:#006978,stroke:#80DEEA,stroke-width:2px,color:#fff
```

**Multiple Nodes with Different Colors:**
```mermaid
flowchart TB
    MPM[5MPM Memory]
    TAG[TAG Registers]
    INT[Level 12 Handler]

    style MPM fill:#006978,stroke:#80DEEA,stroke-width:2px,color:#fff
    style TAG fill:#1565C0,stroke:#90CAF9,stroke-width:2px,color:#fff
    style INT fill:#C62828,stroke:#EF9A9A,stroke-width:2px,color:#fff
```

**Class-Based Styling (Recommended for Multiple Nodes):**
```mermaid
flowchart TB
    MPM1[Message Buffer]
    MPM2[Data Buffer]
    TAG1[LTAG5]
    TAG2[RTAG5]

    classDef memory fill:#006978,stroke:#80DEEA,stroke-width:2px,color:#fff
    classDef interface fill:#1565C0,stroke:#90CAF9,stroke-width:2px,color:#fff

    class MPM1,MPM2 memory
    class TAG1,TAG2 interface
```

**State Diagram with Classes:**
```mermaid
stateDiagram-v2
    [*] --> Queued
    Queued --> Processing
    Processing --> Completed
    Completed --> [*]

    classDef activeState fill:#FFB300,stroke:#E65100,stroke-width:2px,color:#000
    class Queued,Processing activeState
```

### Text Color Guidelines

**On the palette colors:**
- Use **white text** (#FFFFFF) on every palette color except Amber; Amber (`#FFB300`) takes **black text** (`#000`)
- Example: `fill:#1565C0,color:#fff`

**Dark Text Alternative:**
For extremely light backgrounds (not our standard palette):
- Use **dark gray text** (#212121) instead of pure black
- Provides slightly softer contrast while maintaining readability

### Stroke (Border) Colors

**Recommended Stroke Strategy:**
- Use the **light shade** of the fill color for borders (dark orange on Amber)
- Stroke width: `2px` for emphasis, `1px` for subtle
- Example: If fill is `#1565C0`, stroke should be `#90CAF9` (Blue 200, from the table below)

**Stroke Color Reference:**

| Fill Color | Fill Hex | Stroke Color | Stroke Hex | Usage Example |
|------------|----------|--------------|------------|---------------|
| Sky Blue | `#1565C0` | Blue 200 | `#90CAF9` | Hardware interfaces, I/O ports |
| Indigo | `#303F9F` | Indigo 200 | `#9FA8DA` | Symbol tables, linking |
| Purple | `#7B1FA2` | Purple 200 | `#CE93D8` | Pattern matching |
| Magenta | `#AD1457` | Pink 200 | `#F48FB1` | Code generation, relocation |
| Red | `#C62828` | Red 200 | `#EF9A9A` | Interrupts, critical paths |
| Amber | `#FFB300` | Orange 900 | `#E65100` | Active states, MMU setup |
| Green | `#2E7D32` | Green 200 | `#A5D6A7` | Success, completion |
| Teal | `#006978` | Cyan 200 | `#80DEEA` | Shared memory, buffers |

### VS Code Mermaid 9.x Compatibility

**Applies only to old VS Code previews** that still bundle Mermaid 9.x. GitHub and current Mermaid (10 and later) accept `<br/>`, hyphens and slashes in labels: do not strip them from diagrams for that reason. What current Mermaid does need: put a label in double quotes (`A["..."]`) when it contains `(`, `)`, `[`, `]`, `;` or starts with `@`.

The rules below are only for diagrams that must also render in such an old preview.

**Rules to Avoid "Unsupported markdown: list" Errors:**

1. **❌ NO Hyphens in Node Labels or Subgraph Titles**
   ```mermaid
   ❌ WRONG: [ND-100 CPU]
   ✅ CORRECT: [ND100 CPU]

   ❌ WRONG: subgraph ND100 ["ND-100 System"]
   ✅ CORRECT: subgraph ND100 [ND100 System]
   ```

2. **❌ NO Slashes or Colons in Labels**
   ```mermaid
   ❌ WRONG: [I/O Proxy]
   ✅ CORRECT: [IO Proxy]

   ❌ WRONG: [TAG-IN / TAG-OUT]
   ✅ CORRECT: [TAG IN TAG OUT]
   ```

3. **❌ NO HTML Tags (like `<br/>`)**
   ```mermaid
   ❌ WRONG: [Message Buffer<br/>in 5MPM]
   ✅ CORRECT: [Message Buffer in 5MPM]
   ```

4. **❌ NO Parentheses in Subgraph Titles**
   ```mermaid
   ❌ WRONG: subgraph MPM ["Memory (5MPM)"]
   ✅ CORRECT: subgraph MPM [Memory 5MPM]
   ```

5. **✅ Use Quoted Arrow Labels (Avoid List Syntax)**
   ```mermaid
   ❌ WRONG: A -->|1. First step| B
   ✅ CORRECT: A -->|"1 First step"| B

   ❌ WRONG: A -->|Step-by-step| B
   ✅ CORRECT: A -->|"Step by step"| B
   ```

**Why This Matters:**
- Older parsers interpret hyphens (`-`) as potential markdown list markers
- Slashes (`/`) and colons (`:`) are special characters
- HTML tags trigger markdown parsing
- Using only **alphanumeric text and spaces** ensures compatibility

**Testing Your Diagrams:**
- Preview in VS Code (Ctrl+Shift+V or Cmd+Shift+V)
- Check for "Unsupported markdown: list" errors
- Ensure diagrams render on GitHub

---

## Colorblind Accessibility

### Types of Color Blindness

**Common Forms:**
1. **Deuteranopia** (Red-Green, ~6% of males): Cannot distinguish red from green
2. **Protanopia** (Red-Green, ~2% of males): Reduced red sensitivity
3. **Tritanopia** (Blue-Yellow, <1%): Cannot distinguish blue from yellow
4. **Achromatopsia** (Complete, <0.01%): No color vision (monochrome)

### Our Palette's Colorblind Safety

**Deuteranopia/Protanopia (Red-Green Blindness):**
✅ **Safe combinations** (distinguishable):
- Blue + Red (Blue appears blue, Red appears brownish)
- Blue + Green (Both distinguishable by brightness)
- Purple + Orange (Different brightness and hue)

⚠️ **Avoid adjacent use**:
- Red + Green (appear similar brownish tones)
- Red + Amber (similar brightness)

**Best Practice**: Use **different shapes or patterns** in addition to color when distinguishing between Red and Green concepts.

**Tritanopia (Blue-Yellow Blindness):**
✅ **Safe combinations**:
- Red + Blue (Red appears pinkish, Blue appears greenish)
- Green + Purple (Distinguishable by brightness)

⚠️ **Avoid adjacent use**:
- Blue + Cyan (appear similar)
- Amber + Green (similar appearance)

### Colorblind-Safe Design Patterns

**Pattern 1: Use Shape + Color**
```mermaid
graph LR
    A[Rectangle: Success]
    B{Diamond: Decision}
    C((Circle: Process))

    style A fill:#2E7D32,stroke:#A5D6A7,stroke-width:2px,color:#fff
    style B fill:#FFB300,stroke:#E65100,stroke-width:2px,color:#000
    style C fill:#1565C0,stroke:#90CAF9,stroke-width:2px,color:#fff
```

**Pattern 2: Use Labels + Color**
- Always label nodes clearly
- Don't rely solely on color to convey information
- Example: "[PASS] Test" in green vs "[FAIL] Test" in red

**Pattern 3: Use Brightness Contrast**
- Ensure adjacent nodes have different brightness levels
- Example: Indigo (#303F9F) next to Amber (#FFB300)

### Accessibility Testing Tools

**Colorblind Simulators:**
1. **Coblis**: Color Blindness Simulator - https://www.color-blindness.com/coblis-color-blindness-simulator/
2. **Chrome DevTools**: Rendering → Emulate vision deficiencies
3. **Stark Plugin**: Figma/Sketch plugin for accessibility

**Test All Diagrams With:**
- Deuteranopia filter
- Tritanopia filter
- Grayscale (complete color blindness)

---

## Testing Requirements

### Pre-Commit Checklist

Before committing any new or modified Mermaid diagram:

- [ ] **Contrast Test**: All colors meet 4.5:1 ratio (WebAIM tool)
- [ ] **Dark Mode Test**: Verify on GitHub with dark mode enabled
- [ ] **Light Mode Test**: Verify on GitHub with light mode enabled
- [ ] **Colorblind Test**: Check with Coblis or Chrome DevTools
- [ ] **Grayscale Test**: Ensure diagram is understandable in grayscale
- [ ] **Label Clarity**: All nodes have clear text labels (not color-only)
- [ ] **Semantic Consistency**: Colors match usage guidelines above

### Browser Testing

**Required Browsers:**
- Chrome/Edge (latest)
- Firefox (latest)
- Safari (latest, if possible)

**Test Modes:**
- Default (system theme)
- Light mode
- Dark mode
- High contrast mode (Windows)

### GitHub Rendering

**Important Note**: GitHub's Mermaid integration automatically adjusts for dark mode.

**DO NOT** specify a theme in Mermaid diagrams:
```mermaid
%%{init: {'theme':'dark'}}%%  ← DO NOT DO THIS
graph TD
    A[Node]
```

**Reason**: Specifying a theme overrides GitHub's automatic dark mode adjustment and makes diagrams unreadable in one mode or the other.

**Instead**: Use inline styles with our approved colors:
```mermaid
graph TD
    A[Node]
    style A fill:#1565C0,stroke:#90CAF9,stroke-width:2px,color:#fff
```

---

## Examples

### Example 1: Compilation Pipeline

**Good - Using Approved Palette:**
```mermaid
graph LR
    A[C Source] --> B[cpp<br/>Preprocessor]
    B --> C[Preprocessed<br/>Source]
    C --> D[cc1<br/>Front-End]
    D --> E[Intermediate<br/>Code]
    E --> F[cc2<br/>Back-End]
    F --> G[Assembly]

    style B fill:#FFB300,stroke:#E65100,stroke-width:2px,color:#000
    style D fill:#1565C0,stroke:#90CAF9,stroke-width:2px,color:#fff
    style F fill:#AD1457,stroke:#F48FB1,stroke-width:2px,color:#fff
```

**Rationale:**
- Amber for preprocessor (initial stage)
- Blue for frontend (analysis/parsing)
- Magenta for backend (code generation)
- High contrast, WCAG AA compliant
- Distinct colors for colorblind users

### Example 2: Tree Structure with Semantic Colors

**Good - Different Node Types:**
```mermaid
graph TD
    A["a = b + c"] --> B[ASSIGN]:::assign
    B --> C[NAME: a]:::name
    B --> D[PLUS]:::operation
    D --> E[NAME: b]:::name
    D --> F[NAME: c]:::name

    classDef assign fill:#C62828,stroke:#EF9A9A,stroke-width:2px,color:#fff
    classDef operation fill:#2E7D32,stroke:#A5D6A7,stroke-width:2px,color:#fff
    classDef name fill:#303F9F,stroke:#9FA8DA,stroke-width:2px,color:#fff
```

**Rationale:**
- Red for assignment (output/modification)
- Green for operations (processing)
- Indigo for identifiers (data)
- Clear visual hierarchy
- Distinguishable for colorblind users (shape + color + labels)

### Example 3: State Machine

**Good - State Colors:**
```mermaid
stateDiagram-v2
    [*] --> Request
    Request --> Available: Register free?
    Available --> Allocate
    Request --> Busy: All busy
    Busy --> Spill: Save to stack
    Spill --> Allocate
    Allocate --> InUse
    InUse --> Free: Release
    Free --> [*]

    style Allocate fill:#2E7D32,stroke:#A5D6A7,stroke-width:2px,color:#fff
    style Busy fill:#FFB300,stroke:#E65100,stroke-width:2px,color:#000
    style Spill fill:#C62828,stroke:#EF9A9A,stroke-width:2px,color:#fff
```

**Rationale:**
- Green for success state (Allocate)
- Amber for warning state (Busy)
- Red for problem state (Spill - forced memory save)
- Universal color semantics

---

## Migration Guide

### Replacing Old Colors

**Find and Replace Mapping:**

| Old Color (Bad) | New Color (Good) | Name | Use Case |
|-----------------|------------------|------|----------|
| `#e1f5ff` | `#1565C0` | Sky Blue | Frontend/Pass 1 |
| `#ffe1f5` | `#AD1457` | Magenta | Backend/Pass 2 |
| `#fff5e1` | `#FFB300` | Amber | Preprocessor |
| `#e1ffe1` | `#2E7D32` | Green | Optimization |
| `#ffe1e1` | `#C62828` | Red | Errors/Output |
| `#e1e1ff` | `#303F9F` | Indigo | Parsing |
| `#f5e1ff` | `#7B1FA2` | Purple | Matching |
| `#e1f5e1` | `#006978` | Teal | Registers |

### Step-by-Step Migration

1. **Identify diagram type** (pipeline, tree, state machine, etc.)
2. **Map semantic meaning** (what does each node represent?)
3. **Choose colors** from approved palette based on meaning
4. **Update syntax** to include stroke and text colors
5. **Test contrast** using WebAIM tool
6. **Test dark mode** on GitHub preview
7. **Test colorblind** using simulator

### Example Migration

**Before (Poor Contrast):**
```mermaid
graph TD
    A[Frontend]
    style A fill:#e1f5ff
```

**After (WCAG AA Compliant):**
```mermaid
graph TD
    A[Frontend]
    style A fill:#1565C0,stroke:#90CAF9,stroke-width:2px,color:#fff
```

---

## References

### Standards and Guidelines

1. **WCAG 2.1 Specification**: https://www.w3.org/WAI/WCAG21/quickref/
2. **European Accessibility Act (EAA)**: https://ec.europa.eu/social/main.jsp?catId=1202
3. **Mermaid Accessibility Options**: https://mermaid.js.org/config/accessibility.html
4. **Princeton University - Accessible Mermaid**: https://pulibrary.github.io/2023-03-29-accessible-mermaid

### Color Resources

1. **Material Design Color System**: https://material.io/design/color/
2. **WebAIM Contrast Checker**: https://webaim.org/resources/contrastchecker/
3. **Color Blindness Simulator (Coblis)**: https://www.color-blindness.com/coblis-color-blindness-simulator/
4. **IBM Design Language Colors**: https://www.ibm.com/design/language/color

### Mermaid Documentation

1. **Mermaid Theme Configuration**: https://mermaid.js.org/config/theming.html
2. **Mermaid Syntax Reference**: https://mermaid.js.org/intro/
3. **GitHub Issue - WCAG Compliance**: https://github.com/mermaid-js/mermaid/issues/3691

### Testing Tools

1. **Terrific Tools Contrast Checker**: https://www.terrific.tools/color/contrast-checker
2. **Firefox Accessibility DevTools**: Built-in browser tools
3. **Chrome DevTools Accessibility**: Built-in browser tools
4. **Stark Accessibility Plugin**: https://www.getstark.co/

---

## Approval and Maintenance

**Document Owner**: PCC-ND500 Documentation Team
**Review Cycle**: Annually or when WCAG standards update
**Next Review Date**: 2026-01-01

**Change Log:**
- 2026-12-30: Stronger fills and light borders. The contrast numbers were wrong for five colors and are calculated now
- 2025-10-23: Updated with real-world usage patterns from NDInsight diagrams
  - Reorganized color palette into Core and Extended sections
  - Added complete fill/stroke/text color specifications
  - Added VS Code Mermaid 9.x compatibility section
  - Updated stroke color hex codes to match Material Design 700 series
  - Revised semantic assignments based on ND-500/ND-100 documentation
  - Added practical examples from actual diagrams
- 2025-10-10: Initial version - Defined WCAG AA compliant color palette

---

**Related Documentation:**
- `README.md` - Project overview
- `Introduction.md` - Contains primary Mermaid diagrams
- `CONTRIBUTING.md` - Contribution guidelines (should reference this document)

---

*This document ensures all Mermaid diagrams in the PCC-ND500 project meet accessibility standards and provide a professional, consistent visual experience.*
