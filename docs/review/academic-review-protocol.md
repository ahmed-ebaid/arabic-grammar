# Academic curriculum review

## Review unit

Review the exact curriculum export generated from `content/drafts/lesson_01.json`.
Each review copy records the source version and SHA-256 hash; keep that copy
unchanged and record its hash with the review. A correction produces a new
version and a new export rather than silently replacing the reviewed copy.

## Reviewer checklist

For each lesson and exercise, check:

- Accuracy of grammatical rules, terminology, and i'rab.
- Vocalization, spelling, examples, answer choices, answers, and feedback.
- Whether each explanation follows from the stated rule and sentence context.
- Attribution and wording of quoted poetry or other source material.
- Clarity, sequencing, and suitability for the intended learner.

Record each finding with the lesson and exercise ID, page or section, the
current wording, the proposed correction, and a short rationale or source
reference. Mark it as a blocking correction, a recommended improvement, or a
question for discussion.

## Approval record

Use one record per reviewed export:

| Field | Record |
| --- | --- |
| Reviewer name and qualifications | |
| Institutional affiliation, if applicable and authorized to publish | |
| Review date | |
| Curriculum version and SHA-256 | |
| Lessons reviewed | |
| Blocking findings remaining | |
| Decision: approved, revise and resubmit, or not approved | |
| Permission to identify the reviewer publicly | |

Approval applies only to the recorded content version and scope. Resolve every
blocking finding, regenerate the export, and obtain confirmation on the new hash
before marking changed content approved. Do not describe the app or curriculum
as Al-Azhar-approved, or imply institutional endorsement, without explicit
written authorization covering that claim.

## Release gate

Only content with a recorded approval for the exact shipped version may be
promoted into `assets/content/catalog.json` for production. Keep unresolved
lessons in the draft catalog, and require
`dart run tool/validate_content.dart --release` before App Store submission.

## Release confirmation recorded on 2026-11-13

The project owner confirmed that Sherif's approval includes the current revised
Arabic wording of Lessons 1 and 13 (lesson content version `1.0.1`), not only the
earlier Desktop Word document. The owner also directed that their aligned English
translations be included in the public release.

Both catalogs record this confirmation and the corresponding lesson snapshot
hashes in their review notes. `reviewedAt` records when the owner confirmed the
approval; it is not an independently verified date of Sherif's review. This record
does not claim a separate English-language academic review or institutional
endorsement.

## Question revision confirmation recorded on 2026-11-19

The project owner confirmed that the teacher reviewed and approved the revised
questions in lessons 01, 03, 07, 13, 15, 30, 35, 37, 40, 41, 43, 45, and
51–58. The revised Arabic draft was shared in the conversation; aligned English
wording is included, without claiming a separate English-language academic
review. The confirmation time recorded as `reviewedAt` is not an independently
verified review date. No institutional endorsement is claimed.

The approved draft catalog is version `1.0.1`; its UTF-8 file SHA-256 is
`0c9b62e6b4c2e6438c597fae614894afaa06ba6db407aeff03e034367c18544f`.
Each changed lesson also records a snapshot hash excluding review metadata.

## Full curriculum review confirmed on 2026-12-05

The owner confirmed that teacher Sherif reviewed and approved the current
59-lesson curriculum for release. The versioned Arabic review export is
`arabic-grammar-curriculum-review-2026-12-05.docx`; it records the SHA-256 of
the exact source JSON snapshot.

| Field | Record |
| --- | --- |
| Reviewer name and qualifications | Sherif, teacher; qualifications were not recorded in this project |
| Institutional affiliation, if applicable and authorized to publish | Not provided |
| Review date | Owner confirmation recorded on 2026-12-05; the teacher's independent review date is not verified |
| Curriculum version and SHA-256 | `1.2.0` — `438c7d9529e68f0ca5b9a6b0a453e174b1aa06a167f4682a94ba6666ec2a419e` |
| Lessons reviewed | All 59 lessons |
| Blocking findings remaining | None reported by the owner |
| Decision: approved, revise and resubmit, or not approved | Approved, per owner confirmation |
| Permission to identify the reviewer publicly | Not provided; no public identification or institutional endorsement is claimed |
