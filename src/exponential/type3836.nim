## TRNSYS Type3836: logarithm of each input in a chosen base.

{.used.} # Only adds TYPE3836 to the DLL exports; nothing imports a symbol from it.

import std/math

import ../../vendor/trnsys

proc TYPE3836() {.cdecl, exportc: "TYPE3836", dynlib.} =
  ## Logarithm: each output is log_base(input); parameter 1 is the base.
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
    let base = getParameterValue(1)
    if base <= 0.0 or base == 1.0:
      foundBadParameter(1, "Fatal", "Base must be greater than 0 and not equal to 1")

    for index in 1 .. getNumberOfInputs():
      setOutputValue(index, 0.0)
    return

  # ------------------------------------------------------------
  # MAIN CODE
  # ------------------------------------------------------------
  # Parameters are read on every call because a deck may hold several units of this Type.
  let base = getParameterValue(1)

  for index in 1 .. getNumberOfInputs():
    let value = getInputValue(index)
    # Checked first: TRNSYS crashes on the calculation itself, such as log(0).
    if value <= 0.0:
      foundBadInput(index, "Fatal", "Input must be greater than 0")
    else:
      # log10 is exact for powers of 10, such as 1000.
      setOutputValue(index, if base == 10.0: log10(value) else: log(value, base))
