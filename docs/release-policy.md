# Release gate policy
An image is released only if ALL of these pass:
1. ruff lint and pytest
2. pip-audit: any known dependency vulnerability blocks (any severity)
3. gitleaks: any detected secret blocks
4. Trivy image scan: HIGH or CRITICAL with an available fix blocks

Unfixed vulnerabilities do not block (no patch exists to apply). Review them monthly.

## Exceptions
Add the CVE ID to `.trivyignore` with reason, approver and expiry date, through a reviewed pull request.
Current exceptions: none.

## Tags
Images are tagged with the full commit SHA. An existing tag is never overwritten. No `latest`.
