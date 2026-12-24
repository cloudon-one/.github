# CloudOn One repository defaults

Every public repository should use [CloudOn Git Security Scanner](https://github.com/marketplace/actions/git-security-scanner).
The standard workflow uses read-only checkout, verifies the scanner release, and runs Gitleaks
and Trivy once per pull request. Secrets, critical findings and tool failures block the job.
Reports stay on the runner. Manual dispatch can include full history.

## New repositories

1. Start from an updated CloudOn template repository to inherit the workflow.
2. For an empty or imported repository, select **Actions → New workflow → CloudOn Git Security Scanner**
   or copy [the starter](workflow-templates/cloudon-security.yml) to `.github/workflows/cloudon-security.yml`.
   GitHub does not attach starter workflows automatically.
3. If an existing workflow already invokes the action, keep a single invocation and preserve stricter policies.
4. Verify the first PR run. Require the passing status in branch protection where applicable.

## Maintenance

Run `bash scripts/check-scanner-coverage.sh` with GitHub CLI to list public default branches
missing a scanner reference. The check is read-only and flags disabled repos separately.
It checks declarations, not workflow execution or repository Actions permissions.
Keep the starter and this repository's workflow in sync. Review new releases and pin
the full commit SHA before updating consumers.
