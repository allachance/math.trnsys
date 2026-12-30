## TRNSYS Type3829: limits each input to a maximum, a minimum or both.

{.used.} # Only adds TYPE3829 to the DLL exports; nothing imports a symbol from it.

import ../../vendor/trnsys

proc TYPE3829() {.cdecl, exportc: "TYPE3829", dynlib.} =
  ## Limit: mode 1 caps at the maximum, mode 2 floors at the minimum, mode 3 clamps to both.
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
    setNumberOfParameters(3)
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
    if int(getParameterValue(1)) notin 1..3:
      foundBadParameter(1, "Fatal", "Mode must be 1 (maximum), 2 (minimum) or 3 (both)")
    if int(getParameterValue(1)) == 3 and getParameterValue(2) > getParameterValue(3):
      foundBadParameter(2, "Fatal", "Minimum limit cannot be greater than maximum limit")

    for index in 1 .. getNumberOfInputs():
      setOutputValue(index, 0.0)
    return

  # ------------------------------------------------------------
  # MAIN CODE
  # ------------------------------------------------------------
  # Parameters are read on every call because a deck may hold several units of this Type.
  let
    mode = int(getParameterValue(1))
    minLimit = getParameterValue(2)
    maxLimit = getParameterValue(3)

  for index in 1 .. getNumberOfInputs():
    let
      value = getInputValue(index)
      output =
        case mode
        of 1: min(value, maxLimit)
        of 2: max(value, minLimit)
        else: clamp(value, minLimit, maxLimit)
    setOutputValue(index, output)
