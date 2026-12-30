## Proforma of Type3816, which `src/proformas.nim` writes.

import ../../vendor/trncode

let proforma* = newProforma(
  name = "Subtraction Operator",
  typeNumber = 3816,
  author = "Alex Lachance",
  organization = "Independent Developer",
  editor = "NA",
  creationDate = "Aug 01, 2025",
  modificationDate = "Dec 30, 2026",
  mode = "conventional",
  validation = @["qualitative", "in_assembly"],
  maxInstance = 9999,
  details =
    "Type3816 returns the first input minus each following input:\n" &
    "Input-1 - Input-2 - ... - Input-n")

proforma.add("input", "Input", valueType = "real", default = 0, definition = "Value to calculate with.")
proforma.addCycle("input", ["Input"], question = "Number of Inputs", min = some(2), max = some(1000))
proforma.add("output", "Output", valueType = "real", definition = "Input-1 - Input-2 - ... - Input-n")
