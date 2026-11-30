"""Device executor for dbq subtrees (CPU-GPU heterogeneous execution, phase D).

A `dbq-device-cut` pass (dbq/lib/Transforms/DeviceCut.cpp) exports every maximal subtree of operators that
carry `device = "gpu"` as a backend-neutral JSON plan and replaces it in the dbq module by a scan of an
external table. This package executes such plans on a backend (numpy on the CPU as the reference, MLX on
the Apple GPU; cuDF would be the CUDA backend) over dictionary-encoded columns, writes the result as an
Arrow IPC file, and `dbq-run --extern <name>=<file.arrow>` runs the remaining CPU plan with that table
registered in the catalog.
"""
