## Writes `math.dck`, the example deck, with TRNCode, then runs it in TRNSYS with TRNRun: `nimble example`.
##
## Run it after `nimble deploy`, and commit the deck: both use the Types installed in TRNSYS.
## The results are in `math.out`, beside the deck.

import std/[os, strutils]

import trnrun

import ../vendor/trncode

let deck = newDeck("math example: a daily sine wave, limited and compared")
deck.addControlCards()
deck["START"] = 0
deck["STOP"] = 48
deck["STEP"] = 0.25

# One turn a day.
deck.addEquations("Angle", {"Angle": "15 * TIME"})

let sine = deck.addComponent("Type3831", name = "Sine")
sine.parameters["Variation"] = 1
sine.parameters["Angle unit"] = 1
sine.inputs[0].value = "Angle"

let limit = deck.addComponent("Type3829", name = "Limit")
limit.parameters["Mode"] = 3
limit.parameters["Min Limit"] = -0.5
limit.parameters["Max Limit"] = 0.5
limit.inputs[0] = sine.outputs[0]

# 1 while the wave is over the limit.
let greater = deck.addComponent("Type3810", name = "Greater than")
greater.inputs["Input-x"] = sine.outputs[0]
greater.inputs["Input-y"] = limit.outputs[0]

# The part of the wave that the limit cuts off.
let subtraction = deck.addComponent("Type3816", name = "Subtraction")
subtraction.inputs[0] = sine.outputs[0]
subtraction.inputs[1] = limit.outputs[0]

let printer = deck.addComponent("Type25c", name = "Printer")
printer.externalFiles[0] = "***.out"
deck.resize(printer, "Input to be printed", 4)
for i, (column, output) in [("Sine", sine.outputs[0]), ("Limited", limit.outputs[0]),
    ("IsOverLimit", greater.outputs["Output"]), ("CutOff", subtraction.outputs[0])]:
  printer.inputs[i] = output
  printer.inputs[i].initialValue = column

let problems = deck.check()
if problems.len > 0:
  quit("math.dck: " & problems.join("\n"))

let deckFile = deck.toDck(currentSourcePath().parentDir / "math.dck")
echo "wrote ", deckFile

let manager = newSimulationManager(workers = 1, stopOnError = true)
discard manager.add(deckFile)
manager.wait()
manager.close()
