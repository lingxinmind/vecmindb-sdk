# Security Policy

This repository is the public home of the VecminDB client SDKs and of the distributed VecminDB server artifacts. It covers two things:

- **SDK client libraries** (Python, TypeScript, Rust) — open source under the [MIT License](LICENSE).
- **VecminDB server distribution** — container images (`ghcr.io/lingxinmind/vecmindb`) and pre-compiled binary bundles published from this repository's Releases. The server itself is proprietary software; its source code is not public.

Security reports about **any** of these — the SDKs, the server, the images, the binary bundles, or this repository's scripts and docs — are welcome here.

## Supported versions

| Version | Supported |
| ------- | --------- |
| 1.3.x   | ✅ Yes |
| 1.2.x   | ⚠️ Critical fixes only |
| < 1.2   | ❌ No |

## Reporting a vulnerability

Please **do not open a public issue, pull request, or discussion for a security problem**. Use one of these two private channels:

1. **GitHub private vulnerability reporting** — use the *Report a vulnerability* button under the repository's **Security** tab (GitHub Security Advisories).
2. **Email** — **security@lingxinmind.com**.

Include:

- the affected component and version (SDK package version; for the server also the Docker image digest or binary bundle name, e.g. `vecmindb-offline-linux-amd64.tar.gz`),
- a description of the issue and its impact,
- steps to reproduce, or a proof of concept / exploit script,
- any suggested remediation, if you have one.

We will acknowledge your report within **48 hours** and give you a timeline for a fix.

## Disclosure process

1. We confirm the report and agree a severity and remediation timeline with you.
2. Once a fix is verified, we ship a patched release (SDK package, container image, and/or binary bundle as applicable) and publish a GitHub Security Advisory with the affected versions and remediation steps.
3. We credit the reporter in the advisory, with permission.

We follow coordinated disclosure. Please give us reasonable time to remediate before publishing details; we will agree the timeline with you and will not ask you to stay silent indefinitely.

## What is in scope

- **SDK packages** (`vecmindb` on PyPI / npm, Rust crate): injection or unsafe deserialization in client code, credential/secret leakage, dependency confusion, unsafe defaults in examples.
- **Server API and MCP interface**: remote code execution, injection through API or MCP tool arguments, authentication/authorization bypass (API keys, viewer key, sovereignty tokens, cluster internal endpoints), cross-tenant data access or leakage, privilege escalation.
- **Availability**: denial of service that circumvents the built-in resource manager.
- **Cryptography**: weaknesses in data-at-rest encryption, the audit log HMAC seal, transport security (TLS), or cluster mTLS.
- **Release artifacts and distribution**: tampered or unsigned artifacts served from our release channels, vulnerable bundled dependencies, supply-chain issues in `bootstrap.sh` / `docker-compose*.yml` / release scripts, or credentials accidentally committed to this repository.

## Out of scope

- Findings that require a compromised host, administrator/root access, or a modified binary or client.
- Automated scanner output without a demonstrated, reachable impact.
- Social engineering, phishing, or physical attacks.
- Volumetric or denial-of-service testing against production deployments, or any test against systems you do not own or lack permission to test.
- Vulnerabilities in third-party dependencies that have no reachable path in VecminDB.
- Reports that only say "the server source is not public" — that is by design; the SDKs are MIT and the server is proprietary. We do not offer a source-code audit of the server.

## Release integrity

- **Container images** are published as `ghcr.io/lingxinmind/vecmindb`. Pin by digest (`@sha256:...`) in production.
- **Binary bundles** are attached to releases in this repository.
- **Checksums** (SHA-256) are published alongside the artifacts where available.
- **Not yet in place**: artifact signing (cosign / minisign), a published SBOM, and reproducible builds. We will update this section when that changes rather than claim it earlier.

## No bug bounty

We do not currently run a paid bug bounty program. We are happy to credit reporters and to send a thank-you note for valid reports.

## Further reading

- [Security & Trust](https://lingxinmind.com/security) — public trust page: architecture posture, data flow, what we do and do not claim.
- [/.well-known/security.txt](https://lingxinmind.com/.well-known/security.txt) — machine-readable pointer to this policy.
- [Data Processing Addendum](https://lingxinmind.com/legal/dpa) · [Subprocessors](https://lingxinmind.com/legal/subprocessors)
