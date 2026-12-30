## TRNSYS Type3835: natural logarithm of each input.

{.used.} # Only adds TYPE3835 to the DLL exports; nothing imports a symbol from it.

import std/math

import ../../vendor/trnsys

proc TYPE3835() {.cdecl, exportc: "TYPE3835", dynlib.} =
  ## Natural logarithm: each output is ln(input).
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
    # Checked first: TRNSYS crashes on the calculation itself, such as ln(0).
    if value <= 0.0:
      foundBadInput(index, "Fatal", "Input must be greater than 0")
    else:
      setOutputValue(index, ln(value))
