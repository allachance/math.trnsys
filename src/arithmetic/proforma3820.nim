## Proforma of Type3820, which `src/proformas.nim` writes.

import ../../vendor/trncode

let proforma* = newProforma(
  name = "Modulo Operator",
  typeNumber = 3820,
  author = "Alex Lachance",
  organization = "Independent Developer",
  editor = "NA",
  creationDate = "Aug 01, 2025",
  modificationDate = "Dec 30, 2026",
  mode = "conventional",
  validation = @["qualitative", "in_assembly"],
  maxInstance = 9999,
  details =
    "Type3820 returns the remainder of the first input divided by each following input, from left to " &
    "right:\n" &
    "((Input-1 MOD Input-2) MOD ...) MOD Input-n\n" &
    "\n" &
    "The result has the sign of Input-1.\n" &
    "\n" &
    "An input of 0 after the first one stops the simulation with an error.")

proforma.add("input", "Input", valueType = "real", default = 1, definition = "Value to calculate with.")
proforma.addCycle("input", ["Input"], question = "Number of Inputs", min = some(2), max = some(1000))
proforma.add("output", "Output", valueType = "real", definition = "((Input-1 MOD Input-2) MOD ...) MOD Input-n")
