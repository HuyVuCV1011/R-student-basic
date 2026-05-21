# R Teaching Materials

This repository contains curated R teaching materials for the MindX/APTECH data science lessons. It keeps reviewed lesson code, lesson summaries, and review notes under version control while excluding private slide decks, local datasets, generated output assets, and raw third-party reference folders.

## Structure

- `Lesson-XX/notes/lesson-summary.md`: polished lesson summaries.
- `Lesson-XX/code-original/*.R`: original lesson scripts kept for reference.
- `Lesson-XX/code-reviewed/*.R`: reviewed and cleaned R scripts.
- `Lesson-XX/code-reviewed/review_notes.md`: code review notes and fixes.
- `Lesson-Review/`: review lesson materials following the same structure.

## Privacy And Repository Hygiene

The repository intentionally excludes:

- Private slide PDFs in lesson folders and `consolidated-slides/`.
- Local datasets such as CSV, XLSX, RDS, and RData files.
- Generated plots, widgets, and other `assets/` outputs.
- R session files and OS-specific metadata.
- The raw external `Aptech-Data Science with R - Sourcecode_1/` folder.

Regenerate ignored assets by running the reviewed lesson scripts locally when needed.
