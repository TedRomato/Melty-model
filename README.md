# Meltybrain SCAD - Parametric Melty Brain Battlebot

A parametric OpenSCAD model for a melty brain battlebot design.

## Project Structure

```
meltybrain_scad/
├── README.md           # This file
├── config.scad         # All parameters and constants (single source of truth)
├── assembly.scad       # Main assembly file (positions all parts)
├── bottom.scad         # Bottom part geometry
├── top.scad            # Top part geometry
└── lib/
    └── helpers.scad    # Generic reusable helper functions/modules
```

## File Relationships

- **config.scad**: Contains all dimensional parameters, material settings, and derived constants. This is the single source of truth for all measurements.
- **lib/helpers.scad**: Generic utility functions and modules (math helpers, symmetry operators, coordinate utilities). Contains NO meltybrain-specific geometry.
- **bottom.scad** and **top.scad**: Define the actual part geometry. Each includes config.scad and helpers.scad, and exports a main module (bottom() and top()).
- **assembly.scad**: The master file that includes bottom.scad and top.scad, positions them relative to each other, and shows the complete assembly.

## OpenSCAD Workflow

### Preview and Render
- **F5** (Preview): Fast preview with approximated curves. Use for rapid iteration.
- **F6** (Render): Full CGAL render with exact geometry. Slower but accurate. Required before export.
- **F7** (STL Export): After F6 render, exports to STL file for 3D printing.

### Recommended Settings
- In Preferences → Advanced: Set "Turn off rendering at N elements" to high value (100000+) for complex models
- For faster preview: Lower `$fn` values in config.scad (e.g., 32)
- For final render: Higher `$fn` values (e.g., 128-256)

### Export Workflow
1. Open the part file you want to export (bottom.scad or top.scad)
2. Press F5 to preview
3. Press F6 to render (wait for completion)
4. File → Export → Export as STL
5. Choose filename and save location

## Incremental AI Development Workflow

### Phase 1: Parameters First
When working with AI to develop features:
1. **Start with config.scad**: Define all dimensions and parameters first
2. Paste the entire config.scad to AI for context
3. Get AI to suggest parameter additions/changes before implementing geometry

### Phase 2: Helpers if Needed
1. If new math or positioning logic is needed, update lib/helpers.scad
2. Keep helpers GENERIC (no meltybrain-specific shapes)
3. Paste helpers.scad to AI along with config.scad for context

### Phase 3: Geometry Implementation
1. Work on one part at a time (bottom.scad or top.scad)
2. Paste to AI:
   - The full config.scad
   - The full lib/helpers.scad
   - The specific part file (bottom.scad or top.scad)
3. Implement features incrementally (base, then walls, then holes, etc.)
4. Test each feature with F5 before moving to the next

### Phase 4: Assembly
1. Once parts are complete, work on assembly.scad
2. Focus only on positioning and orientation
3. Never add geometry in assembly.scad - all features belong in part files

### Best Practices for AI Collaboration
- **Be specific**: "Add M3 mounting holes at ±X positions" rather than "add holes"
- **Reference config**: Always say "use the parameter from config.scad" rather than hardcoding
- **One change at a time**: Request one feature addition per iteration
- **Validate early**: Test with F5 after each change
- **Provide full context**: Paste complete files, not snippets, to avoid confusion

## Naming Conventions

### Variables (in config.scad)
- Use lowercase with underscores: `base_diameter`, `wall_thickness`
- Prefix derived values with calc_ if helpful: `calc_inner_radius`
- Use descriptive names: `motor_shaft_diameter` not `msd`

### Modules (in .scad files)
- Use lowercase with underscores: `place_motor_holes()`
- Main part modules match filename: `bottom()`, `top()`
- Helper modules should be verb phrases: `mirror_on_x()`, `clamp_value()`

### Constants
- Use uppercase for true constants: `PI`, `MM_TO_INCH`
- Keep in config.scad

## Organization Rules

1. **Single Source of Truth**: All dimensions live in config.scad only
2. **No Magic Numbers**: Never hardcode dimensions in geometry files
3. **Generic Helpers**: lib/helpers.scad must work for any project, not just meltybrain
4. **Part Isolation**: bottom.scad and top.scad should be independently previewable
5. **Assembly Only Positions**: assembly.scad arranges parts, never defines features
6. **Comments Over Cleverness**: Prefer clear, commented code over compact tricks
7. **Parameterization**: Every dimension should be adjustable via config.scad

## Current Status

**Phase**: Scaffolding complete, awaiting geometry implementation

**Next Steps**:
1. Define all parameters in config.scad
2. Implement helper functions in lib/helpers.scad if needed
3. Implement bottom part geometry in bottom.scad
4. Implement top part geometry in top.scad
5. Position parts in assembly.scad
6. Iterate and refine

---

*This project follows a strict separation of concerns: parameters, helpers, geometry, and assembly are kept in separate files for maintainability and AI-assisted development.*
