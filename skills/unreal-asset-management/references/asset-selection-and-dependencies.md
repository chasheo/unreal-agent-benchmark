# Asset selection and dependencies

## Candidate checks

Record object path, class, source/licence, dimensions and units, pivot, collision, LOD/Nanite state, skeleton/animation compatibility, material slots, texture/audio formats, plugins, referenced maps/classes, and cook relevance.

## Operation checks

- Use `/Game/...` object/package paths where the live schema requires them; do not substitute filesystem paths.
- Read references before move/rename/delete. Treat redirectors as temporary migration aids, not delivery proof.
- Preserve source files and attribution required by the licence.
- After import, re-query the Asset Registry, open or inspect the asset, save it, and test the consuming runtime path.
- For bulk edits, work in small batches and keep the asset plan updated.

## Rejection conditions

Reject or block assets with unclear redistribution rights, missing required plugins/files, incompatible rig, unusable collision, broken parent materials, corrupt imports, or dependencies that cannot ship with the project.
