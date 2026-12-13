import 'agent_context_native_skill_template.dart';

/// `.claude/skills/sync-native-changes/SKILL.md`: Claude Code reads skills
/// from `.claude/skills/`, so this points it at the shared skill in
/// `.agents/skills/`.
String claudeNativeSkillPointerTemplate() =>
    '''
---
name: $nativeSkillName
description: "$nativeSkillDescription"
---

Follow `.agents/skills/$nativeSkillName/SKILL.md`.
''';
