## TRNSYS Type3818: quotient, the first input divided by each following input.

{.used.} # Only adds TYPE3818 to the DLL exports; nothing imports a symbol from it.

import ../../vendor/trnsys

const maxResult = 1.79e308 # Just under the largest float: TRNSYS crashes on a calculation that goes over it.

proc TYPE3818() {.cdecl, exportc: "TYPE3818", dynlib.} =
  ## Quotient: Input-1 / Input-2 / ... / Input-n.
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
    elif abs(divisor) < 1.0 and abs(output) > maxResult * abs(divisor):
      foundBadInput(index, "Fatal", "The quotient is too large")
      badInput = true
    else:
      output = output / divisor

  if not badInput:
    setOutputValue(1, output)
