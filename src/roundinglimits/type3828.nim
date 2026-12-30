## TRNSYS Type3828: rounds each input to nearest, floor or ceiling.

{.used.} # Only adds TYPE3828 to the DLL exports; nothing imports a symbol from it.

import std/math

import ../../vendor/trnsys

proc TYPE3828() {.cdecl, exportc: "TYPE3828", dynlib.} =
  ## Rounds to parameter 1 decimal places; parameter 2 is the mode (1 nearest, 2 floor, 3 ceiling).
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
    # Checked first: TRNSYS crashes on the calculation itself, which overflows or divides by 0.
    if abs(getParameterValue(1)) > 100.0:
      foundBadParameter(1, "Fatal", "Decimal must be between -100 and 100")
    if int(getParameterValue(2)) notin 1..3:
      foundBadParameter(2, "Fatal", "Mode must be 1, 2 or 3")

    for index in 1 .. getNumberOfInputs():
      setOutputValue(index, 0.0)
    return

  # ------------------------------------------------------------
  # MAIN CODE
  # ------------------------------------------------------------
  # Parameters are read on every call because a deck may hold several units of this Type.
  let
    decimals = int(getParameterValue(1))
    mode = int(getParameterValue(2))
    scale = pow(10.0, float(decimals))

  for index in 1 .. getNumberOfInputs():
    let value = getInputValue(index)
    # A value this large has no decimals to round, and scaling it could overflow, which crashes TRNSYS.
    if decimals > 0 and abs(value) > 1e100:
      setOutputValue(index, value)
      continue

    let
      scaled = value * scale
      nearest = round(scaled)
      # Float noise (1.1 * 10 = 11.000000000000002) would otherwise make floor/ceiling jump a whole step.
      snapped = if abs(scaled - nearest) < 1e-9 * max(1.0, abs(scaled)): nearest else: scaled
      whole =
        case mode
        of 2: floor(snapped)
        of 3: ceil(snapped)
        else: nearest
    setOutputValue(index, whole / scale)
