## Writes the decks in `tests/dck`, which `test_deck.nim` runs, with TRNCode: `nimble test` runs it first.
##
## Git ignores the decks. Run `nimble deploy` first: TRNCode reads the proformas installed in TRNSYS Studio.
## Its name does not start with `t`, or `nimble test` would run it as a test.
## Each deck keeps to the five components of the TRNSYS Demo, with its printer.

import std/[os, sequtils, strformat, strutils]

import ../vendor/trncode

type
  Equation = (string, string) ## A name and its formula.
  Unit = tuple[proforma, name: string, parameters: seq[float], inputs: seq[string]]
    ## A component to test; its inputs are names of equations.

const
  DeckDir = currentSourcePath().parentDir / "dck"
  NoParameters = newSeq[float]()
  Compared = @[("X", "TIME"), ("Y", "2")] ## X goes from below to above Y.
  Rounded = @[("IN1", "TIME - 2.5"), ("IN2", "2.675")]
  Limits = @[("SMALL", "TIME / 5 - 0.4"), ("LOW", "-1"), ("ONE", "1"), ("HIGH", "710"), ("NEARLY", "0.999999")]
  Evaluated = @[("SMALL", "TIME / 5 - 0.4"), ("BIG", "TIME + 1")] ## Keeps each function inside its domain.

proc len(values: Values): int =
  result = 0
  for _ in values:
    inc result

proc writeDeck(name: string, equations: seq[Equation], units: seq[Unit]) =
  ## Writes a deck that prints every output of `units`, in columns named such as `Sum_1`, which `test_deck.nim` reads.
  let deck = newDeck(&"Type3808-3836 test: {name}")
  deck.addControlCards()
  deck["START"] = 0
  deck["STOP"] = 4
  deck["STEP"] = 1
  deck.addEquations("Inputs", equations)

  var columns: seq[(string, Value)] = @[]
  for unit in units:
    let component = deck.addComponent(unit.proforma, name = unit.name)
    for i, parameter in unit.parameters:
      component.parameters[i] = parameter
    if component.inputs.len != unit.inputs.len:
      deck.resize(component, (if unit.proforma == "Type3814": "Constant" else: "Input"), unit.inputs.len)
    for i, input in unit.inputs:
      component.inputs[i].value = input
    for i in 0 ..< component.outputs.len:
      columns.add (&"{unit.name}_{i + 1}", component.outputs[i])

  let printer = deck.addComponent("Type25c", name = "Printer")
  printer.externalFiles[0] = "***.out"
  if columns.len > 1:
    deck.resize(printer, "Input to be printed", columns.len)
  for i, (column, output) in columns:
    printer.inputs[i] = output
    printer.inputs[i].initialValue = column

  let problems = deck.check()
  if problems.len > 0:
    quit(name & ".dck: " & problems.join("\n"))
  echo "wrote ", deck.toDck(DeckDir / name & ".dck")

createDir DeckDir

for (name, proforma) in [("EQ", "Type3808"), ("NE", "Type3809"), ("GT", "Type3810"), ("GE", "Type3811"),
    ("LT", "Type3812"), ("LE", "Type3813")]:
  writeDeck(name.toLowerAscii(), Compared, @[(proforma, name, NoParameters, @["X", "Y"])])

for (name, proforma, formulas) in [
  ("Constant", "Type3814", @["TIME", "-1.5"]),
  ("Sum", "Type3815", @["TIME", "2", "-1.5"]),
  ("Difference", "Type3816", @["TIME", "2", "-1.5"]),
  ("Product", "Type3817", @["TIME", "2", "-1.5"]),
  ("Quotient", "Type3818", @["TIME + 1", "2", "-0.5"]),
  ("Power", "Type3819", @["TIME + 1", "2", "0.5"]),
  ("Modulo", "Type3820", @["TIME + 10", "4", "1.5"]),
  ("Minimum", "Type3821", @["TIME", "2", "3.5"]),
  ("Maximum", "Type3822", @["TIME", "2", "-1.5"]),
  ("Absolute", "Type3823", @["TIME - 2", "-1.5"]),
  ("Negation", "Type3824", @["TIME - 2", "-1.5"]),
  ("Reciprocal", "Type3825", @["TIME + 1", "-4"]),
]:
  var equations: seq[Equation] = @[]
  for i, formula in formulas:
    equations.add (&"IN{i + 1}", formula)
  writeDeck(name.toLowerAscii(), equations, @[(proforma, name, NoParameters, equations.mapIt(it[0]))])

writeDeck("integer", Rounded, @[
  ("Type3827", "Truncate", @[1.0], @["IN1", "IN2"]),
  ("Type3827", "Round", @[2.0], @["IN1", "IN2"])])
writeDeck("round", Rounded, @[
  ("Type3828", "Nearest", @[0.0, 1], @["IN1", "IN2"]),
  ("Type3828", "Floor", @[2.0, 2], @["IN1", "IN2"]),
  ("Type3828", "Ceiling", @[1.0, 3], @["IN1", "IN2"])])
writeDeck("round_nearest", @[("IN1", "2.5"), ("IN2", "-2.5"), ("IN3", "2.4"), ("IN4", "1.2345"), ("IN5", "135")], @[
  ("Type3828", "Units", @[0.0, 1], @["IN1", "IN2", "IN3"]),
  ("Type3828", "Hundredths", @[2.0, 1], @["IN4"]),
  ("Type3828", "Tens", @[-1.0, 1], @["IN5"])])
writeDeck("round_floor", @[("IN1", "2.9"), ("IN2", "-2.1"), ("IN3", "1.239"), ("IN4", "0.29")], @[
  ("Type3828", "Units", @[0.0, 2], @["IN1", "IN2"]),
  ("Type3828", "Hundredths", @[2.0, 2], @["IN3", "IN4"])])
writeDeck("round_ceiling", @[("IN1", "2.1"), ("IN2", "-2.9"), ("IN3", "1.231"), ("IN4", "1.1")], @[
  ("Type3828", "Units", @[0.0, 3], @["IN1", "IN2"]),
  ("Type3828", "Hundredths", @[2.0, 3], @["IN3"]),
  ("Type3828", "Tenths", @[1.0, 3], @["IN4"])])
writeDeck("limit", Rounded, @[
  ("Type3829", "Highest", @[1.0, -1, 1], @["IN1", "IN2"]),
  ("Type3829", "Lowest", @[2.0, -1, 1], @["IN1", "IN2"]),
  ("Type3829", "Both", @[3.0, -1, 1], @["IN1", "IN2"])])

writeDeck("limit_one_bound", Rounded, @[
  ("Type3829", "Highest", @[1.0, -999, -1000], @["IN1"]),
  ("Type3829", "Lowest", @[2.0, 1000, 999], @["IN1"])])

# Results just under the largest float, and huge inputs whose difference is over it.
# Calculated with EXP: TRNSYS itself crashes on a number over 3.4e38 written in a deck.
writeDeck("large", @[("IN1", "EXP(709)"), ("IN2", "EXP(350)"), ("IN3", "EXP(-350)")], @[
  ("Type3815", "Sum", NoParameters, @["IN1", "IN1"]),
  ("Type3817", "Product", NoParameters, @["IN2", "IN2"]),
  ("Type3818", "Quotient", NoParameters, @["IN2", "IN3"]),
  ("Type3828", "Round", @[100.0, 1], @["IN1", "IN2"])])
writeDeck("large_equality", @[("X", "EXP(709.5)"), ("Y", "0 - EXP(709.5)")], @[
  ("Type3808", "EQ", NoParameters, @["X", "Y"]),
  ("Type3809", "NE", NoParameters, @["X", "Y"])])
writeDeck("large_order", @[("X", "EXP(709.5)"), ("Y", "0 - EXP(709.5)")], @[
  ("Type3810", "GT", NoParameters, @["X", "Y"]),
  ("Type3811", "GE", NoParameters, @["X", "Y"]),
  ("Type3812", "LT", NoParameters, @["X", "Y"]),
  ("Type3813", "LE", NoParameters, @["X", "Y"])])

# The function is in degrees and its inverse in radians, then the other way around in the `_limits` decks.
writeDeck("sine", Evaluated, @[
  ("Type3831", "sin", @[1.0, 1], @["SMALL", "BIG"]),
  ("Type3831", "arcsin", @[2.0, 0], @["SMALL"]),
  ("Type3831", "sinh", @[3.0, 0], @["SMALL", "BIG"]),
  ("Type3831", "arcsinh", @[4.0, 0], @["SMALL", "BIG"])])
writeDeck("cosine", Evaluated, @[
  ("Type3832", "cos", @[1.0, 1], @["SMALL", "BIG"]),
  ("Type3832", "arccos", @[2.0, 0], @["SMALL"]),
  ("Type3832", "cosh", @[3.0, 0], @["SMALL", "BIG"]),
  ("Type3832", "arccosh", @[4.0, 0], @["BIG"])])
writeDeck("tangent", Evaluated, @[
  ("Type3833", "tan", @[1.0, 1], @["SMALL", "BIG"]),
  ("Type3833", "arctan", @[2.0, 0], @["SMALL", "BIG"]),
  ("Type3833", "tanh", @[3.0, 0], @["SMALL", "BIG"]),
  ("Type3833", "arctanh", @[4.0, 0], @["SMALL"])])

writeDeck("sine_limits", Limits, @[
  ("Type3831", "sin", @[1.0, 0], @["SMALL", "HIGH"]),
  ("Type3831", "arcsin", @[2.0, 1], @["SMALL", "LOW", "ONE"]),
  ("Type3831", "sinh", @[3.0, 1], @["HIGH"])])
writeDeck("cosine_limits", Limits, @[
  ("Type3832", "cos", @[1.0, 0], @["SMALL", "HIGH"]),
  ("Type3832", "arccos", @[2.0, 1], @["SMALL", "LOW", "ONE"]),
  ("Type3832", "cosh", @[3.0, 1], @["HIGH"]),
  ("Type3832", "arccosh", @[4.0, 1], @["ONE"])])
writeDeck("tangent_limits", Limits, @[
  ("Type3833", "tan", @[1.0, 0], @["SMALL", "HIGH"]),
  ("Type3833", "arctan", @[2.0, 1], @["SMALL", "ONE"]),
  ("Type3833", "tanh", @[3.0, 1], @["HIGH"]),
  ("Type3833", "arctanh", @[4.0, 1], @["NEARLY"])])

writeDeck("explog", @[("SMALL", "TIME / 5 - 0.4"), ("POS", "TIME"), ("HIGH", "709.7")], @[
  ("Type3834", "exp", NoParameters, @["SMALL", "POS", "HIGH"]),
  ("Type3835", "ln", NoParameters, @["POS"]),
  ("Type3836", "log2", @[2.0], @["POS"]),
  ("Type3836", "log10", @[10.0], @["POS"])])
