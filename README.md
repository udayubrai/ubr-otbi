# OTBI Training Materials (Oracle Fusion Cloud 26A)

Training material for an advanced Oracle Transactional Business Intelligence (OTBI) program for Compass, delivered by Automus.

> Client confidential. Keep this repository private.

## Fusion SQL Library (`fusion-sql-library/`)

A reusable library of 3,189 Oracle Fusion SQL queries, organised by business process
(record-to-report, order-to-cash, procure-to-pay, …), with families of variants grouped under a master query,
a searchable catalog, and Claude Code skills (`/find-sql`, `/review-fusion-sql`, `/new-bip-report`).
See [`fusion-sql-library/README.md`](fusion-sql-library/README.md).

## Documents (`docs/`)

| File | What it is |
|---|---|
| `OTBI_Training_Manual_26A_Beyond_the_Basics.pdf` | Main training manual (v2.0, 30 pages, intermediate level) |
| `OTBI_Trainer_Practice_Workbook_26A.pdf` | 13 hands-on labs for the trainer, mapped to the 5 sessions, including deep links |
| `OTBI_Financials_Report_Workbook_26A.pdf` | 15 ready-to-build reports for GL, AP, AR, Fixed Assets and Cash Management |
| `Advanced_OTBI_Training_Manual_26A_Expert_v1.pdf` | Earlier expert-level manual (v1.0, 80 pages), kept for reference |

## Decks (`decks/`)

| File | What it is |
|---|---|
| `OTBI_Training_Outline_V7.pptx` | Current training outline: 10 lessons, recommended plan of 5 sessions (8 h 40 min), prerequisites |
| `Advanced_OTBI_Training_Deck_26A_Expert.pptx` | 15-slide companion deck for the expert-level manual (v1.0) |
| `outline-history/` | Earlier outline versions (V3 original, V4 to V6) |

## Source (`source/`)

The PDFs and decks are generated with Python. Requirements: Python 3, `reportlab`, `pypdf`, `python-pptx`, and Calibri and Consolas fonts (Windows).

| Folder | Builds | Command (run inside the folder) |
|---|---|---|
| `source/manual` | Training manual | `python build.py tmp.pdf OTBI_Training_Manual_26A_Beyond_the_Basics.pdf` |
| `source/manual` | Trainer practice workbook | `python build_practice.py tmp.pdf OTBI_Trainer_Practice_Workbook_26A.pdf` |
| `source/manual` | Financials report workbook | `python build_fin.py tmp.pdf OTBI_Financials_Report_Workbook_26A.pdf` |
| `source/manual` | Quality checks on a built PDF (contents page numbers, links, markers) | `python qa.py <file.pdf>` |
| `source/outline` | Outline deck from the V3 original | `python build_outline.py ../../decks/outline-history/V3.pptx OTBI_Training_Outline_V7.pptx` |
| `source/deck` | Expert companion deck | `python deck.py Advanced_OTBI_Training_Deck_26A_Expert.pptx` |

Facts are taken from Oracle's 26A documentation (OTBI user and administrator guides, 26A subject-area guides). Items marked "Validate in your pod" must be confirmed in the client's training environment.
