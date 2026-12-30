## Proforma of Type3821, which `src/proformas.nim` writes.

import ../../vendor/trncode

let proforma* = newProforma(
  name = "Minimum Operator",
  typeNumber = 3821,
  author = "Alex Lachance",
  organization = "Independent Developer",
  editor = "NA",
  creationDate = "Aug 01, 2025",
  modificationDate = "Dec 30, 2026",
  mode = "conventional",
  validation = @["qualitative", "in_assembly"],
  maxInstance = 9999,
  details =
    "Type3821 returns the smallest input:\n" &
    "MIN(Input-1, Input-2, ..., Input-n)")

proforma.add("input", "Input", valueType = "real", default = 0, definition = "Value to calculate with.")
proforma.addCycle("input", ["Input"], question = "Number of Inputs", min = some(2), max = some(1000))
proforma.add("output", "Output", valueType = "real", definition = "MIN(Input-1, Input-2, ..., Input-n)")
