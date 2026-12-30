## TRNSYS Type3813: LE relational operator, 1 when X is less than or equal to Y.

{.used.} # Only adds TYPE3813 to the DLL exports; nothing imports a symbol from it.

import ../../vendor/trnsys

const tolerance = 1e-12 # Absorbs floating point noise, as in the original Fortran Type.

proc TYPE3813() {.cdecl, exportc: "TYPE3813", dynlib.} =
  ## LE: 1 when X is less than or equal to Y within the tolerance.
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
    setNumberOfInputs(2)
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
  let
    x = getInputValue(1)
    y = getInputValue(2)
    # Halved, or the difference of two huge inputs would overflow, which crashes TRNSYS.
    output = if 0.5 * y - 0.5 * x >= -0.5 * tolerance: 1.0 else: 0.0
  setOutputValue(1, output)
