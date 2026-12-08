# Real-World Applications

This directory documents practical applications of the Controller–Worker–Monitor–Finalizer (CWMF) framework in scientific research. The goal is to refine the design through real-world experience, not to distribute private research data or project-specific code.

## Application 01 — Library-wise Single-Cell Annotation

**Scientific application:** Large-scale library-wise single-cell RNA-seq annotation using SingleR and starCAT.

**Status:** Project-specific implementation in use; a single-library end-to-end test and data integrity checks passed. This does not establish that all libraries or the generic reference implementation have passed runtime testing.

### Implemented design principles

- Manifest-driven task selection and independent worker processes.
- Task-level fault isolation, structured failure reporting and incremental checkpoints.
- Validated resume and avoidance of redundant computation.
- Cell identity standardization and input/output integrity validation.
- Controller locking and independent, read-only progress monitoring.
- Separate result registration in a master manifest as a finalization step.

### Lessons learned

- Historical datasets may contain heterogeneous cell barcode formats; preserve original identifiers and check uniqueness after standardization.
- Multiple expression matrix layers must be compared before removing duplicates; do not blindly merge or discard them.
- Scientific data integrity takes priority over automatic error recovery.
- Process isolation helps contain task-level failures but cannot guarantee survival of an entire HPC job failure.
- Small-scale end-to-end validation is essential before production execution.

### Implementation reference

The project-specific implementation is maintained in a private research repository. No private repository URL, research data, confidential metadata or project-specific source code is published here.

For personal reference, maintain a local `private_links.md` in this directory. It is excluded by `.gitignore`. Do not commit it or `link.txt`. If either file was already tracked, remove it from the Git index; previously published history may still contain the link.

## Future applications

For each new application, document the scientific objective, task unit, module design, challenges, solutions, validation results, lessons learned and proposed framework improvements. Distinguish observed results from planned work.
