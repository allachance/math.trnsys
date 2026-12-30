## TRNSYS Type3821: minimum of all inputs.

{.used.} # Only adds TYPE3821 to the DLL exports; nothing imports a symbol from it.

import ../../vendor/trnsys

proc TYPE3821() {.cdecl, exportc: "TYPE3821", dynlib.} =
  ## Minimum: smallest input.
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
  var output = getInputValue(1)
  for index in 2 .. getNumberOfInputs():
    output = min(output, getInputValue(index))
  setOutputValue(1, output)
