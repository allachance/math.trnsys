## Proforma of Type3814, which `src/proformas.nim` writes.

import ../../vendor/trncode

let proforma* = newProforma(
  name = "Constant",
  typeNumber = 3814,
  author = "Alex Lachance",
  organization = "Independent Developer",
  editor = "NA",
  creationDate = "Aug 01, 2025",
  modificationDate = "Dec 30, 2026",
  mode = "conventional",
  validation = @["qualitative", "in_assembly"],
  maxInstance = 9999,
  details =
    "Type3814 generates constant values: each output is its input, unchanged.")

proforma.add("input", "Constant", valueType = "real", default = 0, definition = "Constant value.")
proforma.addCycle("input", ["Constant"], question = "Number of Inputs", min = some(1), max = some(1000))
proforma.add("output", "Constant", valueType = "real", definition = "The value of the input of the same number.")
proforma.addCycle("output", ["Constant"], question = "Number of Inputs", min = some(1), max = some(1000))
