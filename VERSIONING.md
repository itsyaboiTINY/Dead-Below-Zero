# Versioning and releases

Use 0.1 for the initial public alpha, 0.1.1 for fixes and minor patches, and 0.2 for substantial gameplay or content changes. All 0.x releases are pre-releases. Reserve 1.0 for the full release. The earlier internal identifier 0.142069 is historical only.

1. Set `application/config/version` in project.godot without a leading v. Menus read this setting. Leave both version fields empty in export_presets.cfg so Godot inherits the project version. Use 0.1.0 where three components are mandatory. Windows expands it to 0.1.0.0.
2. Update the README, changelog and player notes. Review asset provenance, scan staged changes for secrets and run the tests in AGENTS.md.
3. Export from a clean checkout as described in README.md. Verify Windows file and product versions. Package DeadBelowZero.exe, PLAYER.txt, LICENSE, ASSET-LICENSES.md and Godot-licenses.txt at the ZIP root. Regenerate engine notices if the engine changes.
4. Name the archive `DeadBelowZero-v<VERSION>-Windows-x64.zip`. Write its SHA-256 in lowercase, two spaces and the filename to a sibling .zip.sha256 file. Extract, verify and launch the extracted game. Block publication on critical gameplay, launch or licensing failures.
5. Fetch main and tags, reconcile changes without force, commit and push main. Create an annotated v<VERSION> tag at the tested commit and push that tag once. Never move a published tag. Use gh release create with --verify-tag and --prerelease for 0.x. Attach both files, verify anonymous access and compare the downloaded hash.
