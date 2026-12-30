## TRNSYS Type3827: converts each input to an integer value.

{.used.} # Only adds TYPE3827 to the DLL exports; nothing imports a symbol from it.

import ../../vendor/trnsys
import std/math

proc TYPE3827() {.cdecl, exportc: "TYPE3827", dynlib.} =
  ## Integer: mode 1 truncates toward zero, mode 2 rounds half away from zero.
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
    setNumberOfParameters(1)
    setNumberOfInputs(getNumberOfInputs())
    setNumberOfDerivatives(0)
    setNumberOfOutputs(getNumberOfInputs())
    setIterationMode(1)
    setNumberStoredVariables(0, 0)
    setNumberOfDiscreteControls(0)
    return

  # ------------------------------------------------------------
  # START OF SIMULATION
  # ------------------------------------------------------------
  if getIsStartTime() != 0:
    if int(getParameterValue(1)) notin 1..2:
      foundBadParameter(1, "Fatal", "Mode must be 1 or 2")

    for index in 1 .. getNumberOfInputs():
      setOutputValue(index, 0.0)
    return

  # ------------------------------------------------------------
  # MAIN CODE
  # ------------------------------------------------------------
  # Parameters are read on every call because a deck may hold several units of this Type.
  let mode = int(getParameterValue(1))

  for index in 1 .. getNumberOfInputs():
    let
      value = getInputValue(index)
      output = if mode == 1: trunc(value) else: round(value)
    setOutputValue(index, output)
