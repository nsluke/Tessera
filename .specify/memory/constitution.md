<!--
SYNC IMPACT REPORT
==================
Version Change: 0.0.0 → 1.0.0 (MAJOR - initial ratification)

Modified Principles: N/A (initial version)

Added Sections:
  - Core Principles (3 principles: Gameplay Discovery, Rapid Iteration, Playable Simplicity)
  - Technical Constraints (GDScript, Godot 4.x, Seedable RNG)
  - Development Workflow (Branch per feature, prototype-first)
  - Governance

Removed Sections: N/A (template placeholders replaced)

Templates Requiring Updates:
  ✅ plan-template.md - Constitution Check section will reference these principles
  ✅ spec-template.md - No changes needed (already generic)
  ✅ tasks-template.md - No changes needed (already generic)

Follow-up TODOs: None
-->

# Tessera Constitution

## Core Principles

### I. Gameplay Discovery First

The game design is exploratory. We do not have a finalized design—we are actively discovering what makes Tessera fun through building and playing.

- Every feature MUST be evaluated by how it feels to play, not how elegant the code is
- When in doubt, build a rough playable version and test it before debating design
- Mechanics that don't feel good get cut or reworked, regardless of implementation effort
- Player feedback (even from yourself playtesting) trumps theoretical game design

**Rationale**: Tessera is a dice roguelike with unproven core mechanics. The "lowest die as multiplier" concept needs validation. We cannot design in a vacuum—we must play to learn.

### II. Rapid Iteration

Ship rough demos fast. Refine only what proves worth keeping.

- Working code that can be played beats polished code that can't
- Prototype ugly, then clean up IF the mechanic survives playtesting
- Features SHOULD be playable within a single work session when possible
- Do not over-engineer systems for hypothetical future needs (YAGNI)
- Commit frequently to preserve working states

**Rationale**: With loose game design, we need many iterations to find the fun. Speed of learning matters more than code quality at this stage.

### III. Playable Simplicity

The game MUST always be in a playable state. Complexity is the enemy.

- The main branch MUST always run and be playable
- Prefer simple, direct solutions over architectural patterns
- State machines are the primary tool for managing game flow—keep them readable
- Avoid abstractions until they solve a real, present problem (not a future one)
- When adding features, the question is: "Can I play this in 5 minutes?"

**Rationale**: A playable game teaches us more than a well-architected non-game. Simplicity enables speed.

## Technical Constraints

These constraints are non-negotiable for the project:

- **Engine**: Godot 4.x (stable releases only—no betas or RCs)
- **Language**: GDScript exclusively (typed GDScript preferred for clarity)
- **Randomness**: All RNG MUST use seedable `RandomNumberGenerator` instances to support future seeded runs and replay systems
- **Resolution**: Target 1920x1080 (16:9), UI must remain functional
- **Architecture**: Use SignalBus autoload for cross-component communication; GameManager state machine for game flow

## Development Workflow

- **Branching**: Use feature branches for non-trivial changes; merge to main when playable
- **Prototyping**: Get it working first, make it good later (if it survives playtesting)
- **Testing**: Manual playtesting is the primary validation method—no automated test suite required
- **Commits**: Commit after reaching playable milestones; prefer small, working increments
- **Documentation**: Keep spec files updated when mechanics change significantly; don't over-document exploratory work

## Governance

This constitution guides all development decisions for Tessera. When in conflict:

1. **Playability** beats code quality
2. **Speed of iteration** beats architectural purity
3. **Proven fun** beats theoretical design

**Amendment Process**:
- Propose changes when the current principles actively hinder development
- Document the problem the amendment solves
- Update version number according to semantic versioning:
  - MAJOR: Principle removed or fundamentally redefined
  - MINOR: New principle added or significant expansion
  - PATCH: Clarifications and wording improvements

**Compliance**: All spec-kit artifacts (specs, plans, tasks) SHOULD align with these principles. Use the Constitution Check in `plan-template.md` to verify.

**Version**: 1.0.0 | **Ratified**: 2026-01-26 | **Last Amended**: 2026-01-26
