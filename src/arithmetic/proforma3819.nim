## Proforma of Type3819, which `src/proformas.nim` writes.

import ../../vendor/trncode

let proforma* = newProforma(
  name = "Exponentiation Operator",
  typeNumber = 3819,
  author = "Alex Lachance",
  organization = "Independent Developer",
  editor = "NA",
  creationDate = "Aug 01, 2025",
  modificationDate = "Dec 30, 2026",
  mode = "conventional",
  validation = @["qualitative", "in_assembly"],
  maxInstance = 9999,
  details =
    "Type3819 returns the power of the inputs, with exponents applied from right to left:\n" &
    "Input-1 ** (Input-2 ** (... ** Input-n))\n" &
    "\n" &
    "These stop the simulation with an error:\n" &
    " - 0 ** 0\n" &
    " - 0 to a negative power\n" &
    " - A negative number to a fractional power\n" &
    " - A result over about 1.8e308")

proforma.add("input", "Input", valueType = "real", default = 1, definition = "Value to calculate with.")
proforma.addCycle("input", ["Input"], question = "Number of Inputs", min = some(2), max = some(1000))
proforma.add("output", "Output", valueType = "real", definition = "Input-1 ** (Input-2 ** (... ** Input-n))")
