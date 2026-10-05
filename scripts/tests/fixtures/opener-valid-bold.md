# Fixture: opener-valid-bold

This fixture tests that the bold opener form is accepted.

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the sdd-snapshot-agent agent persona.**

    Perform the snapshot operation.
  `
})
```
