# Third-party notices

`catalog/` contains general (stack-agnostic) agent definitions, skills and rules imported from the projects
below with `tools/import_catalog.py` (selection and deduplication: `tools/agents_map.tsv`, `tools/skills_map.tsv`).
Each file records its origin: agents in the `source:` frontmatter field, skills and rules in a
`<!-- source: repo license path@commit -->` comment (repository, license, path and commit).

**Modifications**
- Agents (`catalog/agents/<category>/`): the frontmatter was rewritten to a provider-neutral format (`name`,
  `description`, `tier`, `access`, `category`, `source`; provider-specific `model`/`tools` fields removed),
  example blocks were removed from descriptions/bodies, and a one-line adaptation note was prepended to the body.
- Skills (`catalog/skills/<name>/`): copied whole; a source comment and a short adaptation note were inserted after
  the frontmatter (optional steps that need MCP servers, plugins or `.beads` are skipped; helper agents are
  spawned through the toolkit's headless CLI runner). Some were renamed to avoid clashes; one metaswarm skill
  (`self-reflect`) was created from a command file. Bundled scripts were not imported.
- Rules (`catalog/rules/`): copied whole with a source comment.

The instructions themselves are unchanged.

| Project | License | Full text |
|---|---|---|
| [affaan-m/everything-claude-code](https://github.com/affaan-m/everything-claude-code) | MIT | `catalog/licenses/affaan-m__everything-claude-code.LICENSE` |
| [josstei/maestro-orchestrate](https://github.com/josstei/maestro-orchestrate) | Apache-2.0 | `catalog/licenses/josstei__maestro-orchestrate.LICENSE` |
| [dsifry/metaswarm](https://github.com/dsifry/metaswarm) | MIT | `catalog/licenses/dsifry__metaswarm.LICENSE` |
| [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) | MIT | `catalog/licenses/DietrichGebert__ponytail.LICENSE` |
| [JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman) | Apache-2.0 (earlier parts MIT, see NOTICE) | `catalog/licenses/JuliusBrussee__caveman.{LICENSE,LICENSE-MIT,NOTICE}` |

`docs/RESEARCH.md` also references, without copying content: 0xfurai/claude-code-subagents, mco-org/mco,
graphify, ccg-workflow and others.

Everything else in this repository is covered by its own LICENSE.
