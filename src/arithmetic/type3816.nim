## TRNSYS Type3816: difference, the first input minus each following input.

{.used.} # Only adds TYPE3816 to the DLL exports; nothing imports a symbol from it.

import ../../vendor/trnsys

const maxResult = 1.79e308 # Just under the largest float: TRNSYS crashes on a calculation that goes over it.

proc TYPE3816() {.cdecl, exportc: "TYPE3816", dynlib.} =
  ## Difference: Input-1 - Input-2 - ... - Input-n.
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
    let value = getInputValue(index)
    if abs(0.5 * output - 0.5 * value) > 0.5 * maxResult:
      foundBadInput(index, "Fatal", "The difference is too large")
      badInput = true
    else:
      output -= value

  if not badInput:
    setOutputValue(1, output)
