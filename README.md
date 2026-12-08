# Controller–Worker–Monitor–Finalizer (CWMF) Framework

A reusable, manifest-driven workflow design framework for reliable, reproducible, and scalable bioinformatics and scientific data analyses.

[![CWMF Framework — Scalable, Fault-Tolerant, and Reproducible Bioinformatics Workflows](pics/high_resolution.png)](pics/high_resolution.png)

*Figure 1. Overview of the Controller–Worker–Monitor–Finalizer (CWMF) workflow design framework.*

**Version 0.1.4 | Workflow Design Framework Edition**

The primary contribution is a practical design methodology, not a new analytical algorithm, standalone software package, or general-purpose workflow engine. The framework separates scientific computation from task management, read-only monitoring, and validated result registration. The accompanying R scripts are illustrative reference implementations for independent batch tasks on Linux/HPC; their runtime validation remains pending.

Start with the [architecture](docs/ARCHITECTURE.md), [reuse guide](docs/REUSE_GUIDE.md), and [AI prompt](docs/AI_prompt.md). These documents can be used independently of the example code.

```mermaid
flowchart LR
 M[Manifest] --> C[Controller] --> W[Isolated worker]
 W --> O[Validated output]
 W --> S[Run summary]
 S --> N[Read-only monitor]
 O --> F[Finalizer]
 S --> F --> U[New manifest snapshot]
```

## Repository

https://github.com/JiahuaQu/my-controller-worker-monitor-finalizer-framework

## Optional demonstration (R)
From repository root, with R installed (base R only):

```bash
Rscript R/controller.R examples/demo
Rscript R/monitor.R examples/demo
Rscript R/finalizer.R examples/demo "examples/demo/runs/RUN_ID"
Rscript tests/smoke.R
```

Replace `RUN_ID` with the actual printed directory name. Expected demo behavior: task b fails and execution continues to c; re-running verifies a and c without recomputing. Finalizer creates a new manifest snapshot rather than overwriting the source. Excluded d is not processed. These are intended behaviors, not reported test results. Run the optional smoke test and project-specific validation before using the scripts with real data.

## Adaptation
Read [reuse guide](docs/REUSE_GUIDE.md) and [architecture](docs/ARCHITECTURE.md). Replace the demo worker and payload validator together; update fingerprint inputs to cover all scientific dependencies. Do not use this prototype unmodified for clinical data. No real patient data, institutional paths or proprietary references are included.

## Documentation

- [Architecture](docs/ARCHITECTURE.md): module contracts and operational safeguards.
- [Reuse guide](docs/REUSE_GUIDE.md): adapting the framework to new projects.
- [AI prompt](docs/AI_prompt.md): reusable instructions for AI-assisted workflow design.
- [Real-world applications](examples/application/README.md): practical lessons and application references.
- [Changelog](CHANGELOG.md): revision history.

For a new project, share the AI prompt together with the architecture and reuse guide, then specify your scientific task, inputs, expected outputs and validation criteria. The prompt describes design requirements, not a claim that every feature is implemented.

## Citation and acknowledgment

If you use, adapt, or draw inspiration from this framework in research or workflow development, please acknowledge or cite this work. [CITATION.cff](CITATION.cff) provides machine-readable citation metadata.

Suggested citation:

> Qu, J.-H. (2026). *Controller–Worker–Monitor–Finalizer (CWMF): A Reusable Bioinformatics Workflow Design Framework* (Version 0.1.4) [Workflow design framework]. GitHub. https://github.com/JiahuaQu/my-controller-worker-monitor-finalizer-framework

For reproducibility, cite the specific version or commit used when possible.

Suggested acknowledgment: "The computational workflow architecture was adapted from the Controller–Worker–Monitor–Finalizer (CWMF) framework developed by Jia-Hua Qu."

**Author:** Jia-Hua Qu  
**ORCID:** [https://orcid.org/0000-0003-3912-656X](https://orcid.org/0000-0003-3912-656X)

Citation and acknowledgment are encouraged as scholarly practice, not additional license conditions. No DOI is required to cite this repository.

## License

Copyright (c) 2026 Jia-Hua Qu. Distributed under the [MIT License](LICENSE).
