# Mermaid colours in this folder

This is the colour plan for the diagrams in `Operations/SINTRAN`. It uses the palette and meanings of
[MERMAID_COLOR_STANDARDS.md](../../MERMAID_COLOR_STANDARDS.md) and says which SINTRAN things get which colour.
The standard wins if the two ever disagree.

## Which colour means what

| Colour | Fill / stroke | Text | In these documents | Meaning in the standard |
|---|---|---|---|---|
| Teal | `#006978` / `#80DEEA` | white | Memory (ND-100 RAM, 5MPM, ND-500 RAM), page tables, segments, buffers, message buffers, files, bit fields and data words, DMA | Shared memory, buffers, data structures, DMA |
| Sky Blue | `#1565C0` / `#90CAF9` | white | CPUs, registers, interface cards (3022, 5015), IOX bus, TAG registers, devices, cables, modems, the clock | Hardware interfaces, I/O |
| Red | `#C62828` / `#EF9A9A` | white | Interrupt levels and interrupt sources, traps, page faults, errors, problems found while troubleshooting | Interrupts, critical paths, errors |
| Green | `#2E7D32` / `#A5D6A7` | white | Done, ready, OK, solved, returned | Success, completion |
| Amber | `#FFB300` / `#E65100` | **black** | Running, waiting, swapping, saving state, a check in progress, a warning or a cause still to be fixed | Active processing, warnings |
| Indigo | `#303F9F` / `#9FA8DA` | white | SINTRAN software: the kernel and its managers, RT programs (DUMMY, RTSLI, RWRTxx, BAKxx ...), the ND-500 monitor and swapper, handlers, user programs | Symbol resolution (see below) |
| Magenta | `#AD1457` / `#F48FB1` | white | Communication: XMSG, COSMOS, HDLC, TADs, routes, ports, frame types | Code generation (see below) |
| Purple | `#7B1FA2` / `#CE93D8` | white | Operator commands and command files (`@CREATE-USER`, `RT-PROGRAM-LOG`, `ADD-ROUTE` ...) | Pattern matching (see below) |

**Why Indigo, Magenta and Purple have their own meaning here.** The standard gives these three to
compiler work (symbol resolution, code generation, pattern matching). Nothing in these documents is
about that, but the documents have three things the five main colours do not cover: software
components, the network layer and the commands an operator types. These three colours are used for
them in this folder only.

## Lines to paste

```text
    classDef hw fill:#1565C0,stroke:#90CAF9,stroke-width:2px,color:#fff
    classDef mem fill:#006978,stroke:#80DEEA,stroke-width:2px,color:#fff
    classDef crit fill:#C62828,stroke:#EF9A9A,stroke-width:2px,color:#fff
    classDef ok fill:#2E7D32,stroke:#A5D6A7,stroke-width:2px,color:#fff
    classDef act fill:#FFB300,stroke:#E65100,stroke-width:2px,color:#000
    classDef sw fill:#303F9F,stroke:#9FA8DA,stroke-width:2px,color:#fff
    classDef net fill:#AD1457,stroke:#F48FB1,stroke-width:2px,color:#fff
    classDef cmd fill:#7B1FA2,stroke:#CE93D8,stroke-width:2px,color:#fff
```

Then name the nodes: `class MEM100,MPM mem` (or `NODE:::mem` on the node itself). Paste only the
`classDef` lines a diagram uses.

## Rules

- Colour only where it says something. Decisions (diamonds) and plain boxes stay uncoloured.
- Never say something by colour alone: the label must still say it, so the diagram reads the same
  without colour and for colour-blind readers.
- Every colour line has `fill`, `stroke`, `stroke-width:2px` and `color`. Black text on Amber, white
  on every other colour. No other colours, no pastels.
- No `%%{init}%%` theme lines: they break GitHub's dark mode.
- Sequence diagrams and the Gantt chart stay on the default theme.
- Quote a label (`A["..."]`) when it contains `(`, `)`, `[`, `]`, `;`, `"` or starts with `@`;
  otherwise current Mermaid fails to draw it. `<br/>`, hyphens and slashes are fine.
