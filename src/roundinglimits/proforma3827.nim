## Proforma of Type3827, which `src/proformas.nim` writes.

import ../../vendor/trncode

let proforma* = newProforma(
  name = "Integer",
  typeNumber = 3827,
  author = "Alex Lachance",
  organization = "Independent Developer",
  editor = "NA",
  creationDate = "Sep 01, 2025",
  modificationDate = "Dec 30, 2026",
  mode = "conventional",
  validation = @["qualitative", "in_assembly"],
  maxInstance = 9999,
  details =
    "Type3827 converts each input to an integer value, by truncating or rounding it.")

proforma.add("parameter", "Mode", valueType = "integer", min = 1, max = 2, default = 1,
  definition =
    "(1): Truncate toward zero.\n" &
    "(2): Round to the nearest integer, halves away from zero.")
proforma.add("input", "Input", valueType = "real", default = 0, definition = "Value to convert.")
proforma.addCycle("input", ["Input"], question = "Number of Inputs", min = some(1), max = some(1000))
proforma.add("output", "Output", valueType = "real", definition = "The integer value of the input of the same number.")
proforma.addCycle("output", ["Output"], question = "Number of Inputs", min = some(1), max = some(1000))
