# Bioinformatics Workflow Design Instructions

Please design this project using my reusable Controller–Worker–Monitor–Finalizer (CWMF) framework.

The workflow should be manifest-driven, fault-tolerant, reproducible, and scientifically rigorous.

## Architecture

- Controller: task selection, process isolation, resource configuration, error handling, locking, and incremental checkpointing.
- Worker: project-specific scientific computation, input validation, output validation, and structured result reporting.
- Monitor: independent, lightweight, read-only progress monitoring and failure analysis.
- Finalizer: validate successful outputs, preserve provenance, and update the master manifest.

## Required principles

1. Use stable and unique task identifiers.
2. Process only unfinished tasks or tasks whose existing outputs fail version validation.
3. Isolate independent tasks in separate processes when appropriate.
4. Record individual failures without terminating the entire batch.
5. Preserve original scientific data and avoid silent data modification.
6. Validate outputs before marking tasks as successful.
7. Support safe resume and avoid unnecessary recomputation.
8. Record code, input, reference, configuration, and environment provenance.
9. Maintain task-specific logs and structured error records.
10. Provide safe lock management with PID, hostname, scheduler job ID, and start time.
11. Keep monitoring independent and read-only.
12. Finalize results only after successful validation.

Before generating complete scripts, first define the task unit, manifest schema, scientific workflow, module interfaces, validation criteria, failure-handling strategy, output structure, and small-scale testing plan.

Adapt the Worker and scientific validators to the current research question while preserving the reusable workflow management architecture.

Clearly distinguish implemented features from proposed improvements, and report any limitations or untested assumptions.
