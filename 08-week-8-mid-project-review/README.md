# 08-week-8-mid-project-review 
![alt text](image.png)
![alt text](image-1.png)
![alt text](image-2.png)
![alt text](image-3.png)
![alt text](image-4.png)

# Week 8 Review Checklist & Conventional Commits Audit

## Mid-Semester Readiness Checklist
- [x] Git Flow branches configured (`main`, `develop`, feature branch merged via Pull Request)
- [x] Conventional Commits (`type(scope): description`) used for new changes
- [x] Pull request CI workflow (`.github/workflows/ci.yml`) runs format, analyze, and test checks
- [x] Code review feedback documented with observation, impact, and concrete proposal
- [x] `flutter analyze` and `flutter test` verified in `07-week-7-clean-architecture/clean_artchitecture`

## Commit Message Rewrite Table (Before vs. After)
| Before (Existing Commit) | After (Conventional Commit) | Rationale |
| --- | --- | --- |
| `ugh` | `chore(week-1): record initial environment setup notes` | Replaces informal expression with clear type, scope, and intent. |
| `update` | `refactor(navigation): update route and state handling` | Specifies both the affected module (`navigation`) and change type. |
| `doneeeee` | `feat(storage): complete offline-first local persistence` | Replaces repeated characters with a clear feature summary and scope. |

## Peer Code Review Notes (Observation -> Impact -> Concrete Proposal)
- **Observation:** Pull request checks target `develop` and `main` inside `07-week-7-clean-architecture/clean_artchitecture`.
- **Impact:** Unformatted code, analyzer failures, or broken tests can be caught before merging into `develop`.
- **Concrete Proposal:** Keep `flutter analyze` and `flutter test` required on every PR and document clear test steps in the PR body.