## Proforma of Type3831, which `src/proformas.nim` writes.

import ../../vendor/trncode

let proforma* = newProforma(
  name = "Sine",
  typeNumber = 3831,
  author = "Alex Lachance",
  organization = "Independent Developer",
  editor = "NA",
  creationDate = "Dec 13, 2026",
  modificationDate = "Dec 30, 2026",
  mode = "conventional",
  validation = @["qualitative", "in_assembly"],
  maxInstance = 9999,
  details =
    "Type3831 returns the sine of each input, or its inverse, hyperbolic or inverse hyperbolic form.\n" &
    "\n" &
    "An input outside the domain of the chosen form stops the simulation with an error.")

proforma.add("parameter", "Variation", valueType = "integer", min = 1, max = 4, default = 1,
  definition =
    "(1): sin\n" &
    "(2): arcsin\n" &
    "(3): sinh\n" &
    "(4): arcsinh")
proforma.add("parameter", "Angle unit", valueType = "integer", min = 0, max = 1, default = 1,
  definition =
    "(0): Radians\n" &
    "(1): Degrees\n" &
    "\n" &
    "Applies to the inputs of sin and the outputs of arcsin. sinh and arcsinh do not use angles.")
proforma.add("input", "Input", valueType = "real", default = 0, definition = "Value to evaluate.")
proforma.addCycle("input", ["Input"], question = "Number of Inputs", min = some(1), max = some(1000))
proforma.add("output", "Output", valueType = "real", definition = "The chosen form of the input of the same number.")
proforma.addCycle("output", ["Output"], question = "Number of Inputs", min = some(1), max = some(1000))
