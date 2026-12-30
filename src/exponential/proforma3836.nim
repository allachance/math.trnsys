## Proforma of Type3836, which `src/proformas.nim` writes.

import ../../vendor/trncode

let proforma* = newProforma(
  name = "Logarithm",
  typeNumber = 3836,
  author = "Alex Lachance",
  organization = "Independent Developer",
  editor = "NA",
  creationDate = "Aug 01, 2025",
  modificationDate = "Dec 30, 2026",
  mode = "conventional",
  validation = @["qualitative", "in_assembly"],
  maxInstance = 9999,
  details =
    "Type3836 returns the logarithm of each input, in the base set by the Base parameter.\n" &
    "\n" &
    "An input of 0 or less stops the simulation with an error.")

proforma.add("parameter", "Base", valueType = "real", min = 0, default = 10,
  definition =
    "Base of the logarithm, greater than 0 and not 1.")
proforma.add("input", "Input", valueType = "real", default = 0, definition = "Value to evaluate.")
proforma.addCycle("input", ["Input"], question = "Number of Inputs", min = some(1), max = some(1000))
proforma.add("output", "Output", valueType = "real", definition = "The logarithm of the input of the same number.")
proforma.addCycle("output", ["Output"], question = "Number of Inputs", min = some(1), max = some(1000))
