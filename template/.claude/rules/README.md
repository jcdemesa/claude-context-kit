# Path-scoped rules

Add one file per area, with frontmatter so it only loads when Claude touches matching files:

```md
---
paths:
  - "src/api/**"
---
- Rule that applies only to the API layer
```

Delete this file once you add a real rule.
