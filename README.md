# Controller–Worker–Monitor–Finalizer (CWMF)

A manifest-driven, fault-tolerant workflow starter for independent scientific batch tasks. R reference implementation, Linux/HPC oriented. Version 0.1.0 (prototype; runtime validation pending).

```mermaid
flowchart LR
 M[Manifest] --> C[Controller] --> W[Isolated worker]
 W --> O[Validated output]
 W --> S[Run summary]
 S --> N[Read-only monitor]
 O --> F[Finalizer]
 S --> F --> U[New manifest snapshot]
```

## Quick start
From repository root, with R installed (base R only):

```bash
Rscript R/controller.R examples/demo
Rscript R/monitor.R examples/demo
Rscript R/finalizer.R examples/demo examples/demo/runs/<RUN_ID>
Rscript tests/smoke.R
```

Replace `<RUN_ID>` with the actual printed directory name. Demo intentionally fails task b and continues to c. Re-running verifies a and c without recomputing. Finalizer creates a new manifest snapshot, never overwrites source. Excluded d is not processed. Run the smoke test before adapting to real data.

## Adaptation
Read [reuse guide](docs/REUSE_GUIDE.md) and [architecture](docs/ARCHITECTURE.md). Replace the demo worker and payload validator together; update fingerprint inputs to cover all scientific dependencies. Do not use this prototype unmodified for clinical data. No real patient data, institutional paths or proprietary references are included.

## License
No license selected yet. Repository owner should select a license and confirm institutional/IP permissions before public release. Until then, no general reuse license is granted.
