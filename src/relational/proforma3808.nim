## Proforma of Type3808, which `src/proformas.nim` writes.

import ../../vendor/trncode

let proforma* = newProforma(
  name = "Equal to operator",
  typeNumber = 3808,
  author = "Alex Lachance",
  organization = "Independent Developer",
  editor = "NA",
  creationDate = "Aug 01, 2025",
  modificationDate = "Dec 30, 2026",
  mode = "conventional",
  validation = @["qualitative", "in_assembly"],
  maxInstance = 9999,
  details =
    "Type3808 compares two inputs and returns 1 if Input-x is equal to Input-y, else 0.\n" &
    "\n" &
    "Differences below 1e-12 count as equal, to absorb floating-point error.")

proforma.add("input", "Input-x", valueType = "real", definition = "Left side of the comparison.")
proforma.add("input", "Input-y", valueType = "real", definition = "Right side of the comparison.")
proforma.add("output", "Output", valueType = "integer", min = 0, max = 1,
  definition =
    "1 if Input-x == Input-y, else 0.")
