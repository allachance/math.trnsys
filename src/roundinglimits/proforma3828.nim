## Proforma of Type3828, which `src/proformas.nim` writes.

import ../../vendor/trncode

let proforma* = newProforma(
  name = "Round",
  typeNumber = 3828,
  author = "Alex Lachance",
  organization = "Independent Developer",
  editor = "NA",
  creationDate = "Sep 01, 2025",
  modificationDate = "Dec 30, 2026",
  mode = "conventional",
  validation = @["qualitative", "in_assembly"],
  maxInstance = 9999,
  details =
    "Type3828 rounds each input to a number of decimal places: to nearest, down or up.")

proforma.add("parameter", "Decimal", valueType = "integer", min = -100, max = 100, default = 0,
  definition =
    "Number of decimal places to round to. Negative values round to tens, hundreds, ...")
proforma.add("parameter", "Mode", valueType = "integer", min = 1, max = 3, default = 1,
  definition =
    "(1): Round to nearest, halves away from zero (2.5 -> 3, -2.5 -> -3).\n" &
    "(2): Floor, round down toward -Inf.\n" &
    "(3): Ceiling, round up toward +Inf.")
proforma.add("input", "Input", valueType = "real", default = 0, definition = "Value to round.")
proforma.addCycle("input", ["Input"], question = "Number of Inputs", min = some(1), max = some(1000))
proforma.add("output", "Output", valueType = "real", definition = "The rounded value of the input of the same number.")
proforma.addCycle("output", ["Output"], question = "Number of Inputs", min = some(1), max = some(1000))
