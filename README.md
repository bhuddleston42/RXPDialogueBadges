# RXP Dialogue Badges

Small guide badges on Dialogue UI quest offers help you recognize the quests relevant to your active RestedXP guide step.

![Appearance preview of a RestedXP dialogue badge](https://media.forgecdn.net/attachments/2316/22/rxp-dialogue-preview-png.png)

- Follows the current guide step and marks relevant quest offers.
- Keeps Dialogue UI’s existing appearance and controls.
- Does not accept quests or choose dialogue options for you.

## Requirements

For WoW Forever. Enable this companion with [RestedXP Guides](https://www.curseforge.com/wow/addons/restedxp-guide) and [Dialogue UI](https://www.curseforge.com/wow/addons/dialogueui). It works with Dialogue UI’s quest offers; it does not replace the default game dialogue window.

No guide content is included.

[Source code](https://github.com/bhuddleston42/RXPDialogueBadges) · [Report an issue](https://github.com/bhuddleston42/RXPDialogueBadges/issues)

## Publishing

Push a stable annotated version tag matching the TOC, such as `v1.0.1`, to publish. GitHub Actions validates the source and packages a GitHub release; the connected CurseForge native packager handles the CurseForge Release file through its push webhook. No CurseForge publishing token belongs in this repository or its Actions secrets.

## Feedback

[Report an issue](https://github.com/bhuddleston42/RXPDialogueBadges/issues) with the addon version, expected behavior and Lua error if available.

## Testing

Release packaging and Lua syntax are checked automatically. Included regression tests use simulated game APIs. Real gameplay and combinations of third-party addons can expose additional issues; please report them.
