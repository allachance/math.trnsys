## TRNSYS Type3825: reciprocal (1/x) of each input.

{.used.} # Only adds TYPE3825 to the DLL exports; nothing imports a symbol from it.

import ../../vendor/trnsys

proc TYPE3825() {.cdecl, exportc: "TYPE3825", dynlib.} =
  ## Reciprocal: each output is 1 / input.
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
    setNumberOfOutputs(getNumberOfInputs())
    setIterationMode(1)
    setNumberStoredVariables(0, 0)
    setNumberOfDiscreteControls(0)
    return

  # ------------------------------------------------------------
  # START OF SIMULATION
  # ------------------------------------------------------------
  if getIsStartTime() != 0:
    for index in 1 .. getNumberOfInputs():
      setOutputValue(index, 0.0)
    return

  # ------------------------------------------------------------
  # MAIN CODE
  # ------------------------------------------------------------
  for index in 1 .. getNumberOfInputs():
    let value = getInputValue(index)
    if value == 0.0:
      foundBadInput(index, "Fatal", "Division by zero")
    elif abs(value) < 5.6e-309: # The reciprocal goes over the largest float, which crashes TRNSYS.
      foundBadInput(index, "Fatal", "The reciprocal is too large")
    else:
      setOutputValue(index, 1.0 / value)
