## Proforma of Type3833, which `src/proformas.nim` writes.

import ../../vendor/trncode

let proforma* = newProforma(
  name = "Tangent",
  typeNumber = 3833,
  author = "Alex Lachance",
  organization = "Independent Developer",
  editor = "NA",
  creationDate = "Dec 13, 2026",
  modificationDate = "Dec 30, 2026",
  mode = "conventional",
  validation = @["qualitative", "in_assembly"],
  maxInstance = 9999,
  details =
    "Type3833 returns the tangent of each input, or its inverse, hyperbolic or inverse hyperbolic form.\n" &
    "\n" &
    "An input outside the domain of the chosen form stops the simulation with an error.")

proforma.add("parameter", "Variation", valueType = "integer", min = 1, max = 4, default = 1,
  definition =
    "(1): tan\n" &
    "(2): arctan\n" &
    "(3): tanh\n" &
    "(4): arctanh")
proforma.add("parameter", "Angle unit", valueType = "integer", min = 0, max = 1, default = 1,
  definition =
    "(0): Radians\n" &
    "(1): Degrees\n" &
    "\n" &
    "Applies to the inputs of tan and the outputs of arctan. tanh and arctanh do not use angles.")
proforma.add("input", "Input", valueType = "real", default = 0, definition = "Value to evaluate.")
proforma.addCycle("input", ["Input"], question = "Number of Inputs", min = some(1), max = some(1000))
proforma.add("output", "Output", valueType = "real", definition = "The chosen form of the input of the same number.")
proforma.addCycle("output", ["Output"], question = "Number of Inputs", min = some(1), max = some(1000))
