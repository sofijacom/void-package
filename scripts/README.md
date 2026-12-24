# Repository scripts

## `cleanup-old-artifacts.sh`

Deletes GitHub Actions artifacts older than 5 days from one repository.

Requirements:

- Bash
- GitHub CLI (`gh`) authenticated with `gh auth login`
- `jq`
- GNU `date` (used to calculate artifact age)

Usage:

```bash
./scripts/cleanup-old-artifacts.sh sofijacom/void-package
```

The script requires permission to read and delete Actions artifacts for the
target repository. It handles the GitHub API's paginated artifact response and
prints each artifact it skips or deletes.
