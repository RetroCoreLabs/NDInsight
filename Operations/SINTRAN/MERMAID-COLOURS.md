# Mermaid colours in this folder

This is the colour plan for the diagrams in `Operations/SINTRAN`. It uses the palette and meanings of
[MERMAID_COLOR_STANDARDS.md](../../MERMAID_COLOR_STANDARDS.md) and says which SINTRAN things get which colour.
The standard wins if the two ever disagree.

## Which colour means what

| Colour | Fill / stroke | Text | In these documents | Meaning in the standard |
|---|---|---|---|---|
| Teal | `#009688` / `#00695C` | white | Memory (ND-100 RAM, 5MPM, ND-500 RAM), page tables, segments, buffers, message buffers, files, bit fields and data words, DMA | Shared memory, buffers, data structures, DMA |
| Sky Blue | `#2196F3` / `#1565C0` | white | CPUs, registers, interface cards (3022, 5015), IOX bus, TAG registers, devices, cables, modems, the clock | Hardware interfaces, I/O |
| Red | `#F44336` / `#C62828` | white | Interrupt levels and interrupt sources, traps, page faults, errors, problems found while troubleshooting | Interrupts, critical paths, errors |
| Green | `#4CAF50` / `#2E7D32` | white | Done, ready, OK, solved, returned | Success, completion |
| Amber | `#FFA726` / `#F57C00` | **black** | Running, waiting, swapping, saving state, a check in progress, a warning or a cause still to be fixed | Active processing, warnings |
| Indigo | `#3F51B5` / `#283593` | white | SINTRAN software: the kernel and its managers, RT programs (DUMMY, RTSLI, RWRTxx, BAKxx ...), the ND-500 monitor and swapper, handlers, user programs | Symbol resolution (see below) |
| Magenta | `#E91E63` / `#AD1457` | white | Communication: XMSG, COSMOS, HDLC, TADs, routes, ports, frame types | Code generation (see below) |
| Purple | `#9C27B0` / `#7B1FA2` | white | Operator commands and command files (`@CREATE-USER`, `RT-PROGRAM-LOG`, `ADD-ROUTE` ...) | Pattern matching (see below) |

**Why Indigo, Magenta and Purple have their own meaning here.** The standard gives these three to
compiler work (symbol resolution, code generation, pattern matching). Nothing in these documents is
about that, but the documents have three things the five main colours do not cover: software
components, the network layer and the commands an operator types. These three colours are used for
them in this folder only.

## Lines to paste

```text
    classDef hw fill:#2196F3,stroke:#1565C0,stroke-width:2px,color:#fff
    classDef mem fill:#009688,stroke:#00695C,stroke-width:2px,color:#fff
    classDef crit fill:#F44336,stroke:#C62828,stroke-width:2px,color:#fff
    classDef ok fill:#4CAF50,stroke:#2E7D32,stroke-width:2px,color:#fff
    classDef act fill:#FFA726,stroke:#F57C00,stroke-width:2px,color:#000
    classDef sw fill:#3F51B5,stroke:#283593,stroke-width:2px,color:#fff
    classDef net fill:#E91E63,stroke:#AD1457,stroke-width:2px,color:#fff
    classDef cmd fill:#9C27B0,stroke:#7B1FA2,stroke-width:2px,color:#fff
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
