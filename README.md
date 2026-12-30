# math.trnsys

TRNSYS components (Type3808–3836) for math: relational operators, arithmetic operators, rounding and limits, trigonometry, exponential and logarithms.

They do what equations and the calculator can do, but as components: connect inputs and outputs in TRNSYS Studio, without writing formulas. Equations are usually faster to simulate.

- [Relational Operators](#relational-operators)
  - [Type3808: Equal to operator](#type3808-equal-to-operator)
  - [Type3809: Not Equal to operator](#type3809-not-equal-to-operator)
  - [Type3810: Greater than operator](#type3810-greater-than-operator)
  - [Type3811: Greater than or equal operator](#type3811-greater-than-or-equal-operator)
  - [Type3812: Less than operator](#type3812-less-than-operator)
  - [Type3813: Less than or equal operator](#type3813-less-than-or-equal-operator)
- [Arithmetic Operators](#arithmetic-operators)
  - [Type3814: Constant](#type3814-constant)
  - [Type3815: Addition Operator](#type3815-addition-operator)
  - [Type3816: Subtraction Operator](#type3816-subtraction-operator)
  - [Type3817: Multiplication Operator](#type3817-multiplication-operator)
  - [Type3818: Division Operator](#type3818-division-operator)
  - [Type3819: Exponentiation Operator](#type3819-exponentiation-operator)
  - [Type3820: Modulo Operator](#type3820-modulo-operator)
  - [Type3821: Minimum Operator](#type3821-minimum-operator)
  - [Type3822: Maximum Operator](#type3822-maximum-operator)
  - [Type3823: Absolute Operator](#type3823-absolute-operator)
  - [Type3824: Negation Operator](#type3824-negation-operator)
  - [Type3825: Reciprocal Operator](#type3825-reciprocal-operator)
- [Rounding & Limits](#rounding--limits)
  - [Type3827: Integer](#type3827-integer)
  - [Type3828: Round](#type3828-round)
  - [Type3829: Limit](#type3829-limit)
- [Trigonometry](#trigonometry)
  - [Type3831: Sine](#type3831-sine)
  - [Type3832: Cosine](#type3832-cosine)
  - [Type3833: Tangent](#type3833-tangent)
- [Exponential & Logarithm](#exponential--logarithm)
  - [Type3834: Exponential](#type3834-exponential)
  - [Type3835: Natural Logarithm](#type3835-natural-logarithm)
  - [Type3836: Logarithm](#type3836-logarithm)

## Requirements

- TRNSYS 18 (64-bit)

## Installation

### With trn

Install with [trn](https://github.com/allachance/trn):

```powershell
trn install https://github.com/allachance/math.trnsys
```

It installs as `math`. To update it later:

```powershell
trn update math
```

It replaces the packages `relational-operators`, `arithmetic-operators` and `rounding-limits`, which hold the same Types. If you have them, uninstall them first:

```powershell
trn uninstall relational-operators
trn uninstall arithmetic-operators
trn uninstall rounding-limits
```

### Manually

1. Download the `.trnpkg` file from
   [GitHub Releases](https://github.com/allachance/math.trnsys/releases).
2. Change its extension to `.zip` and extract it.
3. Copy the `Studio` and `UserLib` folders into your TRNSYS directory.

### After installing

Restart TRNSYS Studio, then find the components under:

**Math (Addons)**.

## Usage

Add a component, set its number of inputs if it asks for one, and connect them.
See the [example deck](examples/math.dck), which limits a sine wave and flags when it is over the limit.

Except for the relational operators, each component takes a variable number of inputs, up to `1000`.

An input that cannot be calculated, such as a division by `0`, the logarithm of `0` or a result over about `1.8e308`, stops the simulation with an error that names the unit, the input and the values allowed.

At the start time, every output is `0`: the calculations start with the first timestep.

## Relational Operators

Compare two inputs. Differences below `1e-12` count as equal, to absorb floating-point error.

### Type3808: Equal to operator

Checks if `Input-x` is equal to `Input-y`.

**Inputs**

1. `Input-x` (real)\
   Left side of the comparison
2. `Input-y` (real)\
   Right side of the comparison

**Outputs**

1. `Output` (integer)\
   `1` if `Input-x == Input-y`, else `0`

### Type3809: Not Equal to operator

Checks if `Input-x` is not equal to `Input-y`.

**Inputs**

1. `Input-x` (real)\
   Left side of the comparison
2. `Input-y` (real)\
   Right side of the comparison

**Outputs**

1. `Output` (integer)\
   `1` if `Input-x != Input-y`, else `0`

### Type3810: Greater than operator

Checks if `Input-x` is greater than `Input-y`.

**Inputs**

1. `Input-x` (real)\
   Left side of the comparison
2. `Input-y` (real)\
   Right side of the comparison

**Outputs**

1. `Output` (integer)\
   `1` if `Input-x > Input-y`, else `0`

### Type3811: Greater than or equal operator

Checks if `Input-x` is greater than or equal to `Input-y`.

**Inputs**

1. `Input-x` (real)\
   Left side of the comparison
2. `Input-y` (real)\
   Right side of the comparison

**Outputs**

1. `Output` (integer)\
   `1` if `Input-x >= Input-y`, else `0`

### Type3812: Less than operator

Checks if `Input-x` is less than `Input-y`.

**Inputs**

1. `Input-x` (real)\
   Left side of the comparison
2. `Input-y` (real)\
   Right side of the comparison

**Outputs**

1. `Output` (integer)\
   `1` if `Input-x < Input-y`, else `0`

### Type3813: Less than or equal operator

Checks if `Input-x` is less than or equal to `Input-y`.

**Inputs**

1. `Input-x` (real)\
   Left side of the comparison
2. `Input-y` (real)\
   Right side of the comparison

**Outputs**

1. `Output` (integer)\
   `1` if `Input-x <= Input-y`, else `0`

## Arithmetic Operators

Type3815 to Type3822 combine all their inputs into one output. The others give one output per input.

### Type3814: Constant

Outputs each input, unchanged.

**Inputs**

- `Constant-1`, `Constant-2`, ... (real)\
  Constant values, `1` to `1000` inputs

**Outputs**

- `Constant-1`, `Constant-2`, ... (real)\
  The value of the input of the same number

### Type3815: Addition Operator

Adds all the inputs.

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Values to calculate with, `2` to `1000` inputs

**Outputs**

1. `Output` (real)\
   `Input-1 + Input-2 + ...`

### Type3816: Subtraction Operator

Subtracts each following input from the first one.

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Values to calculate with, `2` to `1000` inputs

**Outputs**

1. `Output` (real)\
   `Input-1 - Input-2 - ...`

### Type3817: Multiplication Operator

Multiplies all the inputs.

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Values to calculate with, `2` to `1000` inputs

**Outputs**

1. `Output` (real)\
   `Input-1 * Input-2 * ...`

### Type3818: Division Operator

Divides the first input by each following one.

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Values to calculate with, `2` to `1000` inputs

**Outputs**

1. `Output` (real)\
   `Input-1 / Input-2 / ...`

**Not allowed**

- `0` in any input after the first one

### Type3819: Exponentiation Operator

Raises the first input to the power of the following ones, from right to left.

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Values to calculate with, `2` to `1000` inputs

**Outputs**

1. `Output` (real)\
   `Input-1 ** (Input-2 ** ...)`

**Not allowed**

- `0 ** 0`
- `0` to a negative power
- A negative number to a fractional power

### Type3820: Modulo Operator

Calculates the remainder of the first input divided by each following one, from left to right.

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Values to calculate with, `2` to `1000` inputs

**Outputs**

1. `Output` (real)\
   `(Input-1 MOD Input-2) MOD ...`, with the sign of `Input-1`

**Not allowed**

- `0` in any input after the first one

### Type3821: Minimum Operator

Finds the smallest input.

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Values to calculate with, `2` to `1000` inputs

**Outputs**

1. `Output` (real)\
   `MIN(Input-1, Input-2, ...)`

### Type3822: Maximum Operator

Finds the largest input.

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Values to calculate with, `2` to `1000` inputs

**Outputs**

1. `Output` (real)\
   `MAX(Input-1, Input-2, ...)`

### Type3823: Absolute Operator

Calculates the absolute value of each input.

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Values to convert, `1` to `1000` inputs

**Outputs**

- `Output-1`, `Output-2`, ... (real)\
  The absolute value of the input of the same number

### Type3824: Negation Operator

Changes the sign of each input.

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Values to convert, `1` to `1000` inputs

**Outputs**

- `Output-1`, `Output-2`, ... (real)\
  `-x`, where `x` is the input of the same number

### Type3825: Reciprocal Operator

Calculates the reciprocal of each input.

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Values to convert, `1` to `1000` inputs

**Outputs**

- `Output-1`, `Output-2`, ... (real)\
  `1 / x`, where `x` is the input of the same number

**Not allowed**

- An input of `0`

## Rounding & Limits

One output per input.

### Type3827: Integer

Converts each input to an integer value.

**Parameters**

1. `Mode` (integer, default `1`)
   - `1`: truncate toward zero
   - `2`: round to the nearest integer, halves away from zero

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Values to convert, `1` to `1000` inputs

**Outputs**

- `Output-1`, `Output-2`, ... (real)\
  The integer value of the input of the same number

### Type3828: Round

Rounds each input to a number of decimal places.

**Parameters**

1. `Decimal` (integer, default `0`)\
   Number of decimal places, `-100` to `100`. Negative values round to tens, hundreds…
2. `Mode` (integer, default `1`)
   - `1`: round to nearest, halves away from zero (`2.5` to `3`, `-2.5` to `-3`)
   - `2`: floor, round down
   - `3`: ceiling, round up

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Values to round, `1` to `1000` inputs

**Outputs**

- `Output-1`, `Output-2`, ... (real)\
  The rounded value of the input of the same number

### Type3829: Limit

Limits each input to a maximum, a minimum or both.

**Parameters**

1. `Mode` (integer, default `3`)
   - `1`: limit to the maximum
   - `2`: limit to the minimum
   - `3`: limit to both
2. `Min Limit` (real, default `-999`)\
   Used in Modes 2 and 3. In Mode 3, cannot be greater than `Max Limit`
3. `Max Limit` (real, default `999`)\
   Used in Modes 1 and 3

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Values to limit, `1` to `1000` inputs

**Outputs**

- `Output-1`, `Output-2`, ... (real)\
  The limited value of the input of the same number

## Trigonometry

One output per input. In degrees, results at exact angles carry floating-point error.

### Type3831: Sine

Calculates the sine of each input, or its inverse, hyperbolic or inverse hyperbolic form.

**Parameters**

1. `Variation` (integer, default `1`)
   - `1`: `sin`
   - `2`: `arcsin`
   - `3`: `sinh`
   - `4`: `arcsinh`
2. `Angle unit` (integer, default `1`)\
   Unit of the inputs of `sin` and the outputs of `arcsin`. `sinh` and `arcsinh` do not use angles:
   - `0`: radians
   - `1`: degrees

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Values to evaluate, `1` to `1000` inputs

**Outputs**

- `Output-1`, `Output-2`, ... (real)\
  The chosen function of the input of the same number

**Not allowed**

- `arcsin`: inputs below `-1` or above `1`
- `sinh`: inputs below `-710` or above `710`

In degrees, `sin(180)` is about `1.2e-16`, not `0`.

### Type3832: Cosine

Calculates the cosine of each input, or its inverse, hyperbolic or inverse hyperbolic form.

**Parameters**

1. `Variation` (integer, default `1`)
   - `1`: `cos`
   - `2`: `arccos`
   - `3`: `cosh`
   - `4`: `arccosh`
2. `Angle unit` (integer, default `1`)\
   Unit of the inputs of `cos` and the outputs of `arccos`. `cosh` and `arccosh` do not use angles:
   - `0`: radians
   - `1`: degrees

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Values to evaluate, `1` to `1000` inputs

**Outputs**

- `Output-1`, `Output-2`, ... (real)\
  The chosen function of the input of the same number

**Not allowed**

- `arccos`: inputs below `-1` or above `1`
- `cosh`: inputs below `-710` or above `710`
- `arccosh`: inputs below `1`

In degrees, `cos(90)` is about `6.1e-17`, not `0`.

### Type3833: Tangent

Calculates the tangent of each input, or its inverse, hyperbolic or inverse hyperbolic form.

**Parameters**

1. `Variation` (integer, default `1`)
   - `1`: `tan`
   - `2`: `arctan`
   - `3`: `tanh`
   - `4`: `arctanh`
2. `Angle unit` (integer, default `1`)\
   Unit of the inputs of `tan` and the outputs of `arctan`. `tanh` and `arctanh` do not use angles:
   - `0`: radians
   - `1`: degrees

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Values to evaluate, `1` to `1000` inputs

**Outputs**

- `Output-1`, `Output-2`, ... (real)\
  The chosen function of the input of the same number

**Not allowed**

- `arctanh`: inputs of `-1` or less, or `1` or more

In degrees, `tan(90)` is a very large number, not an error.

## Exponential & Logarithm

One output per input.

### Type3834: Exponential

Calculates the exponential of each input.

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Values to evaluate, `1` to `1000` inputs

**Outputs**

- `Output-1`, `Output-2`, ... (real)\
  `exp(x)`, where `x` is the input of the same number

**Not allowed**

- An input above `709.78`

### Type3835: Natural Logarithm

Calculates the natural logarithm of each input.

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Values to evaluate, `1` to `1000` inputs

**Outputs**

- `Output-1`, `Output-2`, ... (real)\
  `ln(x)`, where `x` is the input of the same number

**Not allowed**

- An input of `0` or less

### Type3836: Logarithm

Calculates the logarithm of each input, in the base of your choice.

**Parameters**

1. `Base` (real, default `10`)\
   Greater than `0` and not `1`

**Inputs**

- `Input-1`, `Input-2`, ... (real)\
  Values to evaluate, `1` to `1000` inputs

**Outputs**

- `Output-1`, `Output-2`, ... (real)\
  The logarithm of the input of the same number

**Not allowed**

- An input of `0` or less

## License

math.trnsys is available under the [MIT License](LICENSE).
