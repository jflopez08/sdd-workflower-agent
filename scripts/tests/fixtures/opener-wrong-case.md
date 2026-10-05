# Fixture: opener-wrong-case

This fixture tests that a lowercase variant of the opener is rejected (case-sensitive match required).

```javascript
spawn_subagent({
  name: "general",
  description: `
    act as the sdd-snapshot-agent agent persona.

    Perform the snapshot operation.
  `
})
```
