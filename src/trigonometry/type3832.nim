## TRNSYS Type3832: cosine of each input, or its inverse, hyperbolic or inverse hyperbolic form.

{.used.} # Only adds TYPE3832 to the DLL exports; nothing imports a symbol from it.

import std/math

import ../../vendor/trnsys

proc TYPE3832() {.cdecl, exportc: "TYPE3832", dynlib.} =
  ## Cosine: variation 1 cos, 2 arccos, 3 cosh, 4 arccosh; angles in radians (0) or degrees (1).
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
    setNumberOfParameters(2)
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
    if getParameterValue(1) notin [1.0, 2.0, 3.0, 4.0]:
      foundBadParameter(1, "Fatal", "Variation must be 1 (cos), 2 (arccos), 3 (cosh) or 4 (arccosh)")
    if getParameterValue(2) notin [0.0, 1.0]:
      foundBadParameter(2, "Fatal", "Angle unit must be 0 (radians) or 1 (degrees)")

    for index in 1 .. getNumberOfInputs():
      setOutputValue(index, 0.0)
    return

  # ------------------------------------------------------------
  # MAIN CODE
  # ------------------------------------------------------------
  # Parameters are read on every call because a deck may hold several units of this Type.
  let
    variation = int(getParameterValue(1))
    degrees = getParameterValue(2) == 1.0

  for index in 1 .. getNumberOfInputs():
    let value = getInputValue(index)
    # Checked first: TRNSYS crashes on the calculation itself, such as arccos(2).
    if variation == 2 and abs(value) > 1.0:
      foundBadInput(index, "Fatal", "Input of arccos must be between -1 and 1")
    elif variation == 3 and abs(value) > 710.0:
      foundBadInput(index, "Fatal", "Input of cosh must be between -710 and 710")
    elif variation == 4 and value < 1.0:
      foundBadInput(index, "Fatal", "Input of arccosh must be 1 or more")
    else:
      let output =
        case variation
        of 1: cos(if degrees: degToRad(value) else: value)
        of 2: (if degrees: radToDeg(arccos(value)) else: arccos(value))
        of 3: cosh(value)
        else: arccosh(value)
      setOutputValue(index, output)
