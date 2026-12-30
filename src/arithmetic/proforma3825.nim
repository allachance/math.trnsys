## Proforma of Type3825, which `src/proformas.nim` writes.

import ../../vendor/trncode

let proforma* = newProforma(
  name = "Reciprocal Operator",
  typeNumber = 3825,
  author = "Alex Lachance",
  organization = "Independent Developer",
  editor = "NA",
  creationDate = "Aug 01, 2025",
  modificationDate = "Dec 30, 2026",
  mode = "conventional",
  validation = @["qualitative", "in_assembly"],
  maxInstance = 9999,
  details =
    "Type3825 returns the reciprocal (1/x) of each input.\n" &
    "\n" &
    "An input of 0 stops the simulation with an error.")

proforma.add("input", "Input", valueType = "real", default = 1, definition = "Value to convert.")
proforma.addCycle("input", ["Input"], question = "Number of Inputs", min = some(1), max = some(1000))
proforma.add("output", "Output", valueType = "real",
  definition =
    "The reciprocal (1/x) of the input of the same number.")
proforma.addCycle("output", ["Output"], question = "Number of Inputs", min = some(1), max = some(1000))
