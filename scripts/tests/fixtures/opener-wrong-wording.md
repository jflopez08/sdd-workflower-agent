# Fixture: opener-wrong-wording

This fixture tests that non-canonical opener wording is rejected.

```javascript
spawn_subagent({
  name: "general",
  description: `
    You are the sdd-snapshot-agent.

    Perform the snapshot operation.
  `
})
```
