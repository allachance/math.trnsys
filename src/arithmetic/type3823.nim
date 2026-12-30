## TRNSYS Type3823: absolute value of each input.

{.used.} # Only adds TYPE3823 to the DLL exports; nothing imports a symbol from it.

import ../../vendor/trnsys

proc TYPE3823() {.cdecl, exportc: "TYPE3823", dynlib.} =
  ## Absolute: each output is |input|.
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
    setOutputValue(index, abs(getInputValue(index)))
