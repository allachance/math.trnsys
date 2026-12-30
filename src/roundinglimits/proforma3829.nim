## Proforma of Type3829, which `src/proformas.nim` writes.

import ../../vendor/trncode

let proforma* = newProforma(
  name = "Limit",
  typeNumber = 3829,
  author = "Alex Lachance",
  organization = "Independent Developer",
  editor = "NA",
  creationDate = "Sep 01, 2025",
  modificationDate = "Dec 30, 2026",
  mode = "conventional",
  validation = @["qualitative", "in_assembly"],
  maxInstance = 9999,
  details =
    "Type3829 limits each input to a maximum, a minimum or both.")

proforma.add("parameter", "Mode", valueType = "integer", min = 1, max = 3, default = 3,
  definition =
    "(1): Limit the inputs to the maximum.\n" &
    "(2): Limit the inputs to the minimum.\n" &
    "(3): Clamp the inputs between the minimum and the maximum.")
proforma.add("parameter", "Min Limit", valueType = "real", default = -999,
  definition =
    "Lower bound, used in Modes 2 and 3. In Mode 3, cannot be greater than Max Limit.")
proforma.add("parameter", "Max Limit", valueType = "real", default = 999,
  definition =
    "Upper bound, used in Modes 1 and 3.")
proforma.add("input", "Input", valueType = "real", default = 0, definition = "Value to limit.")
proforma.addCycle("input", ["Input"], question = "Number of Inputs", min = some(1), max = some(1000))
proforma.add("output", "Output", valueType = "real", definition = "The limited value of the input of the same number.")
proforma.addCycle("output", ["Output"], question = "Number of Inputs", min = some(1), max = some(1000))
