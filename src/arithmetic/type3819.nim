## TRNSYS Type3819: power, exponents applied from right to left.

{.used.} # Only adds TYPE3819 to the DLL exports; nothing imports a symbol from it.

import std/math

import ../../vendor/trnsys

func isTooLarge(base, exponent: float): bool =
  ## Whether `base` ^ `exponent` is over the largest float, about 1.8e308; `base` is not 0.
  const MaxLog10 = 308.25
  let digits = log10(abs(base))
  if digits > 0.0: exponent > MaxLog10 / digits
  elif digits < 0.0: exponent < MaxLog10 / digits
  else: false

proc TYPE3819() {.cdecl, exportc: "TYPE3819", dynlib.} =
  ## Power: Input-1 ^ (Input-2 ^ (... ^ Input-n)).
  # ------------------------------------------------------------
  # VERSION
  # ------------------------------------------------------------
  if getIsVersionSigningTime() != 0:
    setTypeVersion(17)
    return

  # ------------------------------------------------------------
  # END OF TIMESTEP / END OF SIMULATION
  # ------------------------------------------------------------
  if getIsLastCallOfSimulation() != 0 or getIsEndOfTimestep() != 0:
    return

  # ------------------------------------------------------------
  # INITIALIZATION
  # ------------------------------------------------------------
  if getIsFirstCallOfSimulation() != 0:
    setNumberOfParameters(0)
    setNumberOfInputs(getNumberOfInputs())
    setNumberOfDerivatives(0)
    setNumberOfOutputs(1)
    setIterationMode(1)
    setNumberStoredVariables(0, 0)
    setNumberOfDiscreteControls(0)
    return

  # ------------------------------------------------------------
  # START OF SIMULATION
  # ------------------------------------------------------------
  if getIsStartTime() != 0:
    setOutputValue(1, 0.0)
    return

  # ------------------------------------------------------------
  # MAIN CODE
  # ------------------------------------------------------------
  let inputCount = getNumberOfInputs()
  var
    output = getInputValue(inputCount)
    badInput = false

  # Exponents are applied from right to left: the last input is the innermost exponent.
  for index in countdown(inputCount - 1, 1):
    let
      base = getInputValue(index)
      problem =
        if base == 0.0 and output == 0.0: "0^0 is undefined"
        elif base == 0.0 and output < 0.0: "0 cannot be raised to a negative power"
        elif base < 0.0 and output != trunc(output): "A negative input cannot be raised to a fractional power"
        elif base != 0.0 and isTooLarge(base, output): "The power is too large"
        else: ""
    # Checked first: TRNSYS crashes on the calculation itself, such as 0 ^ -1.
    if problem.len > 0:
      foundBadInput(index, "Fatal", problem)
      badInput = true
    else:
      output = pow(base, output)

  if not badInput:
    setOutputValue(1, output)
