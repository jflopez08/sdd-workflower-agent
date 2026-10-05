# Fixture: opener-wrong-persona

This fixture tests that an opener referencing a persona absent from agent_personas/ is rejected.

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the sdd-docs-agent agent persona.**

    Perform the operation.
  `
})
```
