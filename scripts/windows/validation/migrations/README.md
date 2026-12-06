# Permanent regression migration fixtures

These SQL resources are byte-for-byte copies of the 0024 Image catalogue and 0025 ImageFragment completed feature migration sources as supplied in the 6 December 2026 change-control archive. The 0024 SQL test runner and constraints fixture are copied too. They support the three Windows validation entry points without requiring the independent change-control directory. Historical migration wrappers and production evidence are not included.

These are historical schema transitions for disposable regression databases, not a new production migration procedure. Do not run them against production or assume they alone advance a database to the current schema. Review later schema requirements separately when running the full regression gate.
