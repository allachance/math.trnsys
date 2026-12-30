## TRNSYS Type3820: modulo, the first input modulo each following input.

{.used.} # Only adds TYPE3820 to the DLL exports; nothing imports a symbol from it.

import ../../vendor/trnsys
import std/math

proc TYPE3820() {.cdecl, exportc: "TYPE3820", dynlib.} =
  ## Modulo: ((Input-1 mod Input-2) mod ...) mod Input-n, with the sign of the dividend like Fortran MOD.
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
  var
    output = getInputValue(1)
    badInput = false
  for index in 2 .. getNumberOfInputs():
    let divisor = getInputValue(index)
    if divisor == 0.0:
      foundBadInput(index, "Fatal", "Division by zero")
      badInput = true
    else:
      output = output mod divisor

  if not badInput:
    setOutputValue(1, output)
