# PD polynomialization prototype

This folder contains a first Sage prototype of polynomialization for ODE systems.
It is intended as a bridge toward FDM: load FDM first, then load `pd.sage`.

For FDM integration, start Sage from `fdm-main/fdm-main`:

```sage
load('fdm.sage')
load('../../pd/pd.sage')

var('x t')
problem = Initial_problem(x, sin(x), 1, 1)

poly = polynomialize(problem, upper_bound=4, time_var=t)
poly.print()

poly_problem = poly.initial_problem()
```

Preferred FDM-style workflow:

```sage
load('fdm.sage')
load('../../pd/pd.sage')

var('x y t')

problem = Initial_problem(
    [x, y],
    [
        sin(exp(y)),
        exp(x),
    ],
    [1, 1],
    1
)

poly_problem, poly_system = pd_polynomialize_problem(
    problem,
    upper_bound=10,
    time_var=t,
    allow_laurent=True,
    print_result=True
)

# poly_problem is an FDM Initial_problem and can be used in FDM methods.
# poly_system contains substitutions and helper methods.
```

There is an editable example file:

```sage
load('../../pd/fdm_input_example.sage')
```

For polynomialization without loading FDM, from the project root:

```sage
load('pd/manual_input_example.sage')
```

You can also use a QBee-like list of pairs:

```sage
var('x a')
poly = polynomialize([(x, x*sin(a*x))], upper_bound=4, parameters=[a])
poly.print()
```

The implemented stage is polynomialization only. Quadratization can be added on
top of `PolynomializationSystem.rhs()` and `PolynomializationSystem.state_variables()`.

Run the polynomialization test suite from the repository root with Sage:

```sage
load('pd/tests_polynomialization.sage')
pd_run_tests()
```

To print every source system and the resulting polynomialized system, use one
command:

```sage
load('pd/run_tests.sage')
```

Or load the tests and call the printing function explicitly:

```sage
load('pd/tests_polynomialization.sage')
pd_show_tests()
```

To print the same output to the console and write it to a file:

```sage
load('pd/tests_polynomialization.sage')
pd_show_tests_to_file('pd_polynomialization_output.txt')
```

There is also a one-command runner with the same default filename:

```sage
load('pd/run_tests_to_file.sage')
```

To inspect only one case, for example `multi_5`:

```sage
load('pd/tests_polynomialization.sage')
pd_show_one_test('multi_5', 'multi_5_output.txt')
```

To debug a hanging case, run it alone with layer tracing:

```sage
load('pd/pd.sage')
load('pd/tests_polynomialization.sage')
pd_show_one_test('multi_6', 'pd/multi_6_output.txt', trace=True)
```

To run literature/internet systems, including known examples with published
expected forms and larger real-model stress tests:

```sage
load('pd/internet_systems.sage')
run_pd_internet_systems('pd/pd_internet_systems_output.txt')
```

The default `polynomialize(...)` mode is `search='worklist'`, which follows the
standard polynomialization closure algorithm: keep a queue of equations, rewrite
each right-hand side by known substitutions, introduce new variables for visible
non-polynomial terms, derive their equations, and continue until closure.
For small systems where you want the older exhaustive search, call:

```sage
polynomialize(system, search='branch')
```

The suite contains more than 150 cases: polynomial, Laurent, non-Laurent
negative powers, exponentials, trigonometric expressions, rational expressions,
symbolic powers, nested functions, multidimensional systems, input variables,
and additional elementary functions.

## Algorithm Notes

The default implementation follows the general polynomialization closure used
for elementary ODE systems:

1. find non-polynomial terms in the current right-hand sides;
2. introduce new variables for these terms;
3. derive equations for new variables by the chain rule;
4. rewrite all equations using known substitutions;
5. repeat until all right-hand sides are polynomial.

The implementation also adds companion variables for derivative cycles such as
`sin(g) <-> cos(g)` and `sinh(g) <-> cosh(g)`, and keeps Laurent mode available
for negative integer powers.

References used for the design:

- Hemery, Fages, Soliman, "A Polynomialization Algorithm for Elementary
  Functions and ODEs, and their Compilation into Chemical Reaction Networks",
  CASC 2021.
- QBee documentation, "Polynomialization", for practical examples of
  polynomialization, Laurent polynomialization, and downstream quadratization.
- Hemery, Fages, Soliman, "On the Complexity of Quadratization for Polynomial
  Differential Equations", CMSB 2020, for the reason why exhaustive optimal
  search should not be the default for large systems.
