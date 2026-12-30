## Writes the proformas of Type3808-3836 for TRNSYS 18 with TRNCode; `nimble dist` runs it with the folder to write in.
##
## Each Type has its proforma beside it, in its group folder. It is written in the subfolder of its Studio category,
## with its icon from `assets`, where Studio looks.

import std/[os, strformat]

import ../vendor/trncode
import relational/[proforma3808, proforma3809, proforma3810, proforma3811, proforma3812, proforma3813]
import arithmetic/[proforma3814, proforma3815, proforma3816, proforma3817, proforma3818, proforma3819,
  proforma3820, proforma3821, proforma3822, proforma3823, proforma3824, proforma3825]
import roundinglimits/[proforma3827, proforma3828, proforma3829]
import trigonometry/[proforma3831, proforma3832, proforma3833]
import exponential/[proforma3834, proforma3835, proforma3836]

const Assets = currentSourcePath().parentDir.parentDir / "assets"

proc write(category: string, proformas: openArray[(int, Proforma)]) =
  let dir = paramStr(1) / "Math (Addons)" / category
  createDir dir
  for (typeNumber, proforma) in proformas:
    copyFileToDir(Assets / &"Type{typeNumber}.bmp", dir)
    echo "wrote ", proforma.toXmltmf(dir / &"Type{typeNumber}.xmltmf")

write("Relational Operators", {
  3808: proforma3808.proforma,
  3809: proforma3809.proforma,
  3810: proforma3810.proforma,
  3811: proforma3811.proforma,
  3812: proforma3812.proforma,
  3813: proforma3813.proforma,
})
write("Arithmetic Operators", {
  3814: proforma3814.proforma,
  3815: proforma3815.proforma,
  3816: proforma3816.proforma,
  3817: proforma3817.proforma,
  3818: proforma3818.proforma,
  3819: proforma3819.proforma,
  3820: proforma3820.proforma,
  3821: proforma3821.proforma,
  3822: proforma3822.proforma,
  3823: proforma3823.proforma,
  3824: proforma3824.proforma,
  3825: proforma3825.proforma,
})
write("Rounding & Limits", {
  3827: proforma3827.proforma,
  3828: proforma3828.proforma,
  3829: proforma3829.proforma,
})
write("Trigonometry", {
  3831: proforma3831.proforma,
  3832: proforma3832.proforma,
  3833: proforma3833.proforma,
})
write("Exponential & Logarithm", {
  3834: proforma3834.proforma,
  3835: proforma3835.proforma,
  3836: proforma3836.proforma,
})
