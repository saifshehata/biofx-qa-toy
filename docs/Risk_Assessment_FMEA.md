# Risk Assessment (FMEA)

| Failure Mode       | Effect              | Severity | Occurrence | Detectability | RPN | Mitigation         |
|--------------------|---------------------|----------|------------|---------------|-----|-------------------|
| Wrong reference    | Miscalled variants  | 5        | 2          | 2             | 20  | Header check + pin |
| Missing index      | Pipeline fails      | 3        | 2          | 2             | 12  | Test for .tbi      |
| Tool not pinned    | Irreproducible run  | 4        | 3          | 2             | 24  | Conda pins + bats  |
