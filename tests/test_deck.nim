## Runs decks in TRNSYS, which loads the installed Type3808-3836: run `nimble deploy` first.
## `nimble test` writes the valid decks before each run, with `write_deck.nim`: git ignores them.
## The trnrun library downloads its own executables on first use.

import std/[math, os, sequtils, strformat, strutils, tables, times, unittest]

import trnrun

const
  TrnExe = "C:/TRNSYS18/Exe/TrnEXE64.exe"
  InstalledDll = "C:/TRNSYS18/UserLib/ReleaseDLLs/math.dll"
  TestsDir = currentSourcePath().parentDir
  BuiltDll = TestsDir.parentDir / "build/dll/ReleaseDLLs/math.dll"
  DeckDir = TestsDir / "dck"
  RunsDir = TestsDir.parentDir / "build" / "tests" ## For the bad decks.
  NoParameters = newSeq[float]()

  Times = [1.0, 2, 3, 4]
  # The equations SMALL and BIG at each of `Times`.
  Small = @[-0.2, 0, 0.2, 0.4]
  Big = @[2.0, 3, 4, 5]

# The outputs of each deck at each of `Times`, by column.
let expected = {
  "eq": @{"EQ_1": @[0.0, 1, 0, 0]},
  "ne": @{"NE_1": @[1.0, 0, 1, 1]},
  "gt": @{"GT_1": @[0.0, 0, 1, 1]},
  "ge": @{"GE_1": @[0.0, 1, 1, 1]},
  "lt": @{"LT_1": @[1.0, 0, 0, 0]},
  "le": @{"LE_1": @[1.0, 1, 0, 0]},
  "constant": @{"Constant_1": @[1.0, 2, 3, 4], "Constant_2": @[-1.5, -1.5, -1.5, -1.5]},
  "sum": @{"Sum_1": @[1.5, 2.5, 3.5, 4.5]},
  "difference": @{"Difference_1": @[0.5, 1.5, 2.5, 3.5]},
  "product": @{"Product_1": @[-3.0, -6, -9, -12]},
  "quotient": @{"Quotient_1": @[-2.0, -3, -4, -5]},
  "power": @{"Power_1": Big.mapIt(pow(it, sqrt(2.0)))}, # (TIME + 1) ^ (2 ^ 0.5)
  "modulo": @{"Modulo_1": @[0.0, 0, 1, 0.5]}, # 11, 12, 13 and 14 mod 4, then mod 1.5
  "minimum": @{"Minimum_1": @[1.0, 2, 2, 2]},
  "maximum": @{"Maximum_1": @[2.0, 2, 3, 4]},
  "absolute": @{"Absolute_1": @[1.0, 0, 1, 2], "Absolute_2": @[1.5, 1.5, 1.5, 1.5]},
  "negation": @{"Negation_1": @[1.0, 0, -1, -2], "Negation_2": @[1.5, 1.5, 1.5, 1.5]},
  "reciprocal": @{"Reciprocal_1": @[1/2, 1/3, 1/4, 1/5], "Reciprocal_2": @[-0.25, -0.25, -0.25, -0.25]},
  # The first input is -1.5, -0.5, 0.5 and 1.5, and the second 2.675.
  "integer": @{
    "Truncate_1": @[-1.0, 0, 0, 1], "Truncate_2": @[2.0, 2, 2, 2],
    "Round_1": @[-2.0, -1, 1, 2], "Round_2": @[3.0, 3, 3, 3]},
  "round": @{
    "Nearest_1": @[-2.0, -1, 1, 2], "Nearest_2": @[3.0, 3, 3, 3],
    "Floor_1": @[-1.5, -0.5, 0.5, 1.5], "Floor_2": @[2.67, 2.67, 2.67, 2.67],
    "Ceiling_1": @[-1.5, -0.5, 0.5, 1.5], "Ceiling_2": @[2.7, 2.7, 2.7, 2.7]},
  "round_nearest": @{
    "Units_1": Times.mapIt(3.0), "Units_2": Times.mapIt(-3.0), "Units_3": Times.mapIt(2.0),
    "Hundredths_1": Times.mapIt(1.23),
    "Tens_1": Times.mapIt(140.0)},
  "round_floor": @{
    "Units_1": Times.mapIt(2.0), "Units_2": Times.mapIt(-3.0),
    "Hundredths_1": Times.mapIt(1.23), "Hundredths_2": Times.mapIt(0.29)}, # 0.29 * 100 = 28.999999999999996
  "round_ceiling": @{
    "Units_1": Times.mapIt(3.0), "Units_2": Times.mapIt(-2.0),
    "Hundredths_1": Times.mapIt(1.24),
    "Tenths_1": Times.mapIt(1.1)}, # 1.1 * 10 = 11.000000000000002
  "limit": @{
    "Highest_1": @[-1.5, -0.5, 0.5, 1], "Highest_2": @[1.0, 1, 1, 1],
    "Lowest_1": @[-1.0, -0.5, 0.5, 1.5], "Lowest_2": @[2.675, 2.675, 2.675, 2.675],
    "Both_1": @[-1.0, -0.5, 0.5, 1], "Both_2": @[1.0, 1, 1, 1]},
  "limit_one_bound": @{"Highest_1": Times.mapIt(-1000.0), "Lowest_1": Times.mapIt(1000.0)},
  "large": @{
    "Sum_1": Times.mapIt(2 * exp(709.0)), "Product_1": Times.mapIt(exp(700.0)), "Quotient_1": Times.mapIt(exp(700.0)),
    "Round_1": Times.mapIt(exp(709.0)), "Round_2": Times.mapIt(exp(350.0))},
  "large_equality": @{"EQ_1": Times.mapIt(0.0), "NE_1": Times.mapIt(1.0)},
  "large_order": @{
    "GT_1": Times.mapIt(1.0), "GE_1": Times.mapIt(1.0), "LT_1": Times.mapIt(0.0), "LE_1": Times.mapIt(0.0)},
  "sine": @{
    "sin_1": Small.mapIt(sin(degToRad(it))), "sin_2": Big.mapIt(sin(degToRad(it))),
    "arcsin_1": Small.mapIt(arcsin(it)),
    "sinh_1": Small.mapIt(sinh(it)), "sinh_2": Big.mapIt(sinh(it)),
    "arcsinh_1": Small.mapIt(arcsinh(it)), "arcsinh_2": Big.mapIt(arcsinh(it))},
  "cosine": @{
    "cos_1": Small.mapIt(cos(degToRad(it))), "cos_2": Big.mapIt(cos(degToRad(it))),
    "arccos_1": Small.mapIt(arccos(it)),
    "cosh_1": Small.mapIt(cosh(it)), "cosh_2": Big.mapIt(cosh(it)),
    "arccosh_1": Big.mapIt(arccosh(it))},
  "tangent": @{
    "tan_1": Small.mapIt(tan(degToRad(it))), "tan_2": Big.mapIt(tan(degToRad(it))),
    "arctan_1": Small.mapIt(arctan(it)), "arctan_2": Big.mapIt(arctan(it)),
    "tanh_1": Small.mapIt(tanh(it)), "tanh_2": Big.mapIt(tanh(it)),
    "arctanh_1": Small.mapIt(arctanh(it))},
  "sine_limits": @{
    "sin_1": Small.mapIt(sin(it)), "sin_2": Times.mapIt(sin(710.0)),
    "arcsin_1": Small.mapIt(radToDeg(arcsin(it))), "arcsin_2": @[-90.0, -90, -90, -90], "arcsin_3": @[90.0, 90, 90, 90],
    "sinh_1": Times.mapIt(sinh(710.0))},
  "cosine_limits": @{
    "cos_1": Small.mapIt(cos(it)), "cos_2": Times.mapIt(cos(710.0)),
    "arccos_1": Small.mapIt(radToDeg(arccos(it))), "arccos_2": @[180.0, 180, 180, 180], "arccos_3": @[0.0, 0, 0, 0],
    "cosh_1": Times.mapIt(cosh(710.0)),
    "arccosh_1": @[0.0, 0, 0, 0]},
  "tangent_limits": @{
    "tan_1": Small.mapIt(tan(it)), "tan_2": Times.mapIt(tan(710.0)),
    "arctan_1": Small.mapIt(radToDeg(arctan(it))), "arctan_2": @[45.0, 45, 45, 45],
    "tanh_1": @[1.0, 1, 1, 1],
    "arctanh_1": Times.mapIt(arctanh(0.999999))},
  "explog": @{
    "exp_1": Small.mapIt(exp(it)), "exp_2": Times.mapIt(exp(it)), "exp_3": Times.mapIt(exp(709.7)),
    "ln_1": Times.mapIt(ln(it)),
    "log2_1": Times.mapIt(log2(it)),
    "log10_1": Times.mapIt(log10(it))},
}

proc run(deckFile: string): Simulation =
  ## Runs a deck to its end; its outcome and fatals are shown if the calling test fails.
  let daemon = newDaemon(workers = 1)
  defer: daemon.close()
  let settings = SimulationSettings(
    trnexePath: some(TrnExe),
    watchTimeout: some(120_000),
    killOnTimeout: some(true))
  result = daemon.wait(daemon.add(deckFile, settings))

  checkpoint &"{deckFile}: {result.trnrunStatus} {result.trnrunMessage} {result.error}"
  for line in result.diagnostics:
    checkpoint line
  for log in result.logs:
    if log.severity == sevFatal:
      checkpoint &"Fatal from unit {log.unitId}, type {log.typeId}: {log.message} {log.information}"

proc writeDeck(name: string, typeNumber: int, parameters: seq[float], inputs: seq[string]): string =
  ## Writes a deck with one Type, as unit 2, whose inputs are the formulas `inputs`, and returns its path.
  createDir RunsDir
  result = RunsDir / name & ".dck"
  var equations = &"EQUATIONS {inputs.len}\n"
  for i, formula in inputs:
    equations.add &"IN{i + 1} = {formula}\n"
  var cards = ""
  if parameters.len > 0:
    cards.add &"PARAMETERS {parameters.len}\n" & parameters.join(" ") & "\n"
  cards.add &"INPUTS {inputs.len}\n"
  for i in 1 .. inputs.len:
    cards.add &"IN{i} "
  cards.add "\n" & repeat("0 ", inputs.len) & "\n"
  writeFile result, &"""
VERSION 18
SIMULATION 0 4 1
{equations}UNIT 2 TYPE {typeNumber} Bad
{cards}END
"""

proc parseFortran(cell: string): float =
  ## Fortran leaves out the E of an exponent of three digits: `+1.1+308`.
  let sign = cell.rfind({'+', '-'})
  if sign > 0 and cell[sign - 1] != 'E':
    return parseFloat(cell[0 ..< sign] & "E" & cell[sign .. ^1])
  return parseFloat(cell)

proc readPrinter(path: string): Table[float, Table[string, float]] =
  ## Reads a Type25 output file: the values by time, then by column name.
  result = initTable[float, Table[string, float]]()
  var names: seq[string] = @[]
  for line in lines(path):
    let cells = line.splitWhitespace()
    if names.len == 0:
      names = cells
    elif cells.len > 0:
      var row = initTable[string, float]()
      for i, cell in cells:
        row[names[i]] = parseFortran(cell)
      result[row["TIME"]] = row

suite "TRNSYS decks":
  test "the installed Types are up to date":
    checkpoint "Run `nimble deploy`: the other tests would run old Types"
    require fileExists(BuiltDll) and fileExists(InstalledDll)
    for source in walkDirRec(TestsDir.parentDir / "src").toSeq() & TestsDir.parentDir / "vendor/trnsys.nim":
      if not source.extractFilename().startsWith("proforma"): # Not in the DLL.
        checkpoint source
        check getLastModificationTime(source) <= getLastModificationTime(BuiltDll)
    check sameFileContent(BuiltDll, InstalledDll)

  for (name, columns) in expected:
    test name & " runs without errors and prints the expected value of every output":
      let sim = run(DeckDir / name & ".dck")
      require sim.succeeded == some(true)
      check sim.fatals == 0
      let printed = readPrinter(DeckDir / name & ".out")
      check printed[Times[0]].len == columns.len + 1 # And TIME.
      for (column, values) in columns:
        for i, time in Times:
          checkpoint &"{column} at {time}: {printed[time][column]}, expected {values[i]}"
          check abs(printed[time][column] - values[i]) <= 1e-9 * max(1.0, abs(values[i]))

template checkRefused(name: string, typeNumber: int, parameters: seq[float], inputs: seq[string], problem: string) =
  ## The Type must report `problem`, where TRNSYS would otherwise crash or go on with a wrong value.
  ## A template, because a `check` failing inside a proc does not mark the test as failed.
  let sim = run(writeDeck(name, typeNumber, parameters, inputs))
  check sim.succeeded == some(false)
  let fatals = sim.logs.filterIt(it.severity == sevFatal and it.typeId == some(typeNumber))
  check fatals.len > 0
  for log in fatals:
    check log.unitId == some(2)
    check problem in log.information.get("")

suite "Bad values":
  for (name, typeNumber, parameters, inputs, problem) in [
    ("quotient_by_zero", 3818, NoParameters, @[1.0, 0], "Division by zero"),
    ("power_zero_to_zero", 3819, NoParameters, @[0.0, 0], "0^0 is undefined"),
    ("power_of_zero_to_negative", 3819, NoParameters, @[0.0, -1], "0 cannot be raised to a negative power"),
    ("power_of_negative_to_fraction", 3819, NoParameters, @[-8.0, 0.5], "A negative input cannot be raised to a fractional power"),
    ("power_too_large", 3819, NoParameters, @[10.0, 309], "The power is too large"),
    ("power_of_fraction_too_large", 3819, NoParameters, @[0.1, -309], "The power is too large"),
    ("modulo_by_zero", 3820, NoParameters, @[1.0, 0], "Division by zero"),
    ("reciprocal_of_zero", 3825, NoParameters, @[0.0], "Division by zero"),
    ("integer_mode", 3827, @[3.0], @[1.0], "Mode must be 1 or 2"),
    ("round_decimal_too_large", 3828, @[400.0, 1], @[1.0], "Decimal must be between -100 and 100"),
    ("round_decimal_too_small", 3828, @[-400.0, 1], @[1.0], "Decimal must be between -100 and 100"),
    ("round_mode", 3828, @[0.0, 4], @[1.0], "Mode must be 1, 2 or 3"),
    ("limit_mode", 3829, @[4.0, 0, 1], @[1.0], "Mode must be 1 (maximum), 2 (minimum) or 3 (both)"),
    ("limit_bounds", 3829, @[3.0, 1, 0], @[1.0], "Minimum limit cannot be greater than maximum limit"),
    ("sine_variation", 3831, @[5.0, 0], @[1.0], "Variation must be 1 (sin)"),
    ("sine_unit", 3831, @[1.0, 2], @[1.0], "Angle unit must be 0 (radians) or 1 (degrees)"),
    ("arcsin_domain", 3831, @[2.0, 0], @[2.0], "Input of arcsin must be between -1 and 1"),
    ("ln_of_zero", 3835, NoParameters, @[0.0], "Input must be greater than 0"),
    ("sinh_too_large", 3831, @[3.0, 0], @[711.0], "Input of sinh must be between -710 and 710"),
    ("arccos_domain", 3832, @[2.0, 0], @[-1.1], "Input of arccos must be between -1 and 1"),
    ("cosh_too_large", 3832, @[3.0, 0], @[-711.0], "Input of cosh must be between -710 and 710"),
    ("arccosh_domain", 3832, @[4.0, 0], @[0.9], "Input of arccosh must be 1 or more"),
    ("arctanh_of_one", 3833, @[4.0, 0], @[1.0], "Input of arctanh must be between -1 and 1"),
    ("exp_overflow", 3834, NoParameters, @[1000.0], "Input must not be greater than 709.78"),
    ("log_of_zero", 3836, @[2.0], @[0.0], "Input must be greater than 0"),
    ("log_base_negative", 3836, @[-2.0], @[1.0], "Base must be greater than 0 and not equal to 1"),
    ("log_base_zero", 3836, @[0.0], @[1.0], "Base must be greater than 0 and not equal to 1"),
    ("log_base", 3836, @[1.0], @[1.0], "Base must be greater than 0 and not equal to 1"),
  ]:
    test name & " stops the simulation":
      checkRefused(name, typeNumber, parameters, inputs.mapIt($it), problem)

  for (name, typeNumber, inputs, problem) in [
    ("sum_too_large", 3815, @["EXP(709.5)", "EXP(709.5)"], "The sum is too large"),
    ("difference_too_large", 3816, @["0 - EXP(709.5)", "EXP(709.5)"], "The difference is too large"),
    ("product_too_large", 3817, @["EXP(400)", "0 - EXP(400)"], "The product is too large"),
    ("quotient_too_large", 3818, @["EXP(400)", "EXP(-400)"], "The quotient is too large"),
  ]:
    test name & " stops the simulation":
      checkRefused(name, typeNumber, NoParameters, inputs, problem)
