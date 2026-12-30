## Proforma of Type3835, which `src/proformas.nim` writes.

import ../../vendor/trncode

let proforma* = newProforma(
  name = "Natural Logarithm",
  typeNumber = 3835,
  author = "Alex Lachance",
  organization = "Independent Developer",
  editor = "NA",
  creationDate = "Aug 01, 2025",
  modificationDate = "Dec 30, 2026",
  mode = "conventional",
  validation = @["qualitative", "in_assembly"],
  maxInstance = 9999,
  details =
    "Type3835 returns the natural logarithm (ln) of each input.\n" &
    "\n" &
    "An input of 0 or less stops the simulation with an error.")

proforma.add("input", "Input", valueType = "real", default = 0, definition = "Value to evaluate.")
proforma.addCycle("input", ["Input"], question = "Number of Inputs", min = some(1), max = some(1000))
proforma.add("output", "Output", valueType = "real",
  definition =
    "The natural logarithm of the input of the same number.")
proforma.addCycle("output", ["Output"], question = "Number of Inputs", min = some(1), max = some(1000))
